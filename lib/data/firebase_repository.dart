import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_messaging/firebase_messaging.dart';

import 'models.dart';
import 'repository.dart';
import 'scheduling.dart';
import 'seed.dart';

/// Firebase-backed implementation.
///
/// Collections:
/// - `pros/{proId}` with sub-collection `reviews`
/// - `bookings/{bookingId}` (field `userId` for ownership)
/// - `users/{uid}` with sub-collection `addresses` and field `fcmTokens`
///
/// See `firestore.rules` for the matching security rules. Status changes are
/// pushed to the customer by the Cloud Function in `functions/`.
class FirebaseRepository implements OstaRepository {
  FirebaseRepository({
    fb.FirebaseAuth? auth,
    FirebaseFirestore? db,
  })  : _auth = auth ?? fb.FirebaseAuth.instance,
        _db = db ?? FirebaseFirestore.instance;

  final fb.FirebaseAuth _auth;
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _pros => _db.collection('pros');
  CollectionReference<Map<String, dynamic>> get _bookings =>
      _db.collection('bookings');

  AppUser? _map(fb.User? u) => u == null
      ? null
      : AppUser(
          uid: u.uid,
          name: u.displayName ?? (u.email ?? '').split('@').first,
          email: u.email ?? '',
          phone: u.phoneNumber ?? '',
        );

  AuthFailure _failure(fb.FirebaseAuthException e) =>
      AuthFailure(switch (e.code) {
        'user-not-found' ||
        'wrong-password' ||
        'invalid-credential' ||
        'invalid-login-credentials' =>
          'invalid-credentials',
        'email-already-in-use' => 'email-in-use',
        'weak-password' => 'weak-password',
        'invalid-email' => 'invalid-email',
        'network-request-failed' => 'network',
        _ => 'unknown',
      });

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(_map);

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<AppUser> signIn(String email, String password) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
          email: email.trim(), password: password);
      return _map(cred.user)!;
    } on fb.FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<AppUser> signUp(String name, String email, String password) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email.trim(), password: password);
      await cred.user?.updateDisplayName(name.trim());
      await _db.collection('users').doc(cred.user!.uid).set({
        'name': name.trim(),
        'email': email.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return AppUser(
          uid: cred.user!.uid, name: name.trim(), email: email.trim());
    } on fb.FirebaseAuthException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  /// Writes the demo catalogue when the `pros` collection is empty.
  Future<void> seedIfEmpty() async {
    final existing = await _pros.limit(1).get();
    if (existing.docs.isNotEmpty) return;
    final batch = _db.batch();
    final now = DateTime.now();
    for (final p in seedPros) {
      batch.set(_pros.doc(p.id), p.toMap());
      for (final r in seedReviewsFor(p, now)) {
        batch.set(_pros.doc(p.id).collection('reviews').doc(r.id), r.toMap());
      }
    }
    await batch.commit();
  }

  @override
  Future<List<Pro>> fetchPros({ServiceCategory? category}) async {
    Query<Map<String, dynamic>> q = _pros;
    if (category != null) q = q.where('category', isEqualTo: category.name);
    final snap = await q.get();
    final list = snap.docs.map((d) => Pro.fromMap(d.id, d.data())).toList()
      ..sort((a, b) {
        if (a.topPro != b.topPro) return a.topPro ? -1 : 1;
        return b.rating.compareTo(a.rating);
      });
    return list;
  }

  @override
  Future<Pro?> fetchPro(String id) async {
    final d = await _pros.doc(id).get();
    final data = d.data();
    return data == null ? null : Pro.fromMap(d.id, data);
  }

  @override
  Future<List<Review>> fetchReviews(String proId) async {
    final snap = await _pros
        .doc(proId)
        .collection('reviews')
        .orderBy('date', descending: true)
        .limit(30)
        .get();
    return snap.docs.map((d) => Review.fromMap(d.id, d.data())).toList();
  }

  @override
  Stream<List<Booking>> watchBookings(String userId) => _bookings
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((s) => s.docs.map((d) => Booking.fromMap(d.id, d.data())).toList()
        ..sort((a, b) => b.startsAt.compareTo(a.startsAt)));

  @override
  Future<Set<String>> takenSlots(String proId) async {
    final snap =
        await _db.collection('slots').where('proId', isEqualTo: proId).get();
    return snap.docs.map((d) => d.data()['key'] as String).toSet();
  }

  @override
  Future<Booking> createBooking(String userId, BookingRequest r) async {
    final key = slotKey(r.day, r.slot);
    final slotDoc = _db.collection('slots').doc('${r.pro.id}_$key');
    final bookingDoc = _bookings.doc();
    final booking = Booking(
      id: bookingDoc.id,
      userId: userId,
      proId: r.pro.id,
      proName: r.pro.name,
      proNameAr: r.pro.nameAr,
      category: r.pro.category,
      serviceTitle: r.service.title,
      serviceTitleAr: r.service.titleAr,
      estimate: quoteFor(r.service).total,
      day: dateOnly(r.day),
      slot: r.slot,
      address: r.address,
      notes: r.notes,
      status: BookingStatus.requested,
      createdAt: DateTime.now(),
    );
    await _db.runTransaction((tx) async {
      final s = await tx.get(slotDoc);
      if (s.exists) throw StateError('slot-taken');
      tx.set(
          slotDoc, {'proId': r.pro.id, 'key': key, 'bookingId': bookingDoc.id});
      tx.set(bookingDoc, booking.toMap());
    });
    return booking;
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    final doc = await _bookings.doc(bookingId).get();
    final data = doc.data();
    if (data == null) throw StateError('not-found');
    final b = Booking.fromMap(doc.id, data);
    if (!b.canCancel) throw StateError('cannot-cancel');
    final batch = _db.batch()
      ..update(doc.reference, {'status': BookingStatus.cancelled.name})
      ..delete(
          _db.collection('slots').doc('${b.proId}_${slotKey(b.day, b.slot)}'));
    await batch.commit();
  }

  @override
  Future<void> rateBooking(
    String bookingId, {
    required int rating,
    required List<String> tags,
    required String comment,
    required String author,
  }) async {
    final doc = await _bookings.doc(bookingId).get();
    final data = doc.data();
    if (data == null) throw StateError('not-found');
    final b = Booking.fromMap(doc.id, data);
    if (!b.canRate) throw StateError('cannot-rate');
    final review = Review(
      id: '',
      proId: b.proId,
      author: author,
      rating: rating,
      comment: comment,
      date: DateTime.now(),
      tags: tags,
    );
    final batch = _db.batch()
      ..update(doc.reference, {'rating': rating})
      ..set(_pros.doc(b.proId).collection('reviews').doc(), review.toMap());
    await batch.commit();
  }

  @override
  Future<List<SavedAddress>> fetchAddresses(String userId) async {
    final snap =
        await _db.collection('users').doc(userId).collection('addresses').get();
    return snap.docs
        .map((d) => SavedAddress(
              id: d.id,
              label: d.data()['label'] as String? ?? '',
              line: d.data()['line'] as String? ?? '',
            ))
        .toList();
  }

  @override
  Future<SavedAddress> addAddress(
      String userId, String label, String line) async {
    final ref = await _db
        .collection('users')
        .doc(userId)
        .collection('addresses')
        .add({'label': label, 'line': line});
    return SavedAddress(id: ref.id, label: label, line: line);
  }

  @override
  Future<void> registerForPush(String userId) async {
    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token == null) return;
      await _db.collection('users').doc(userId).set({
        'fcmTokens': FieldValue.arrayUnion([token]),
      }, SetOptions(merge: true));
    } catch (_) {
      // Push is a nice-to-have; never block the app on it.
    }
  }
}
