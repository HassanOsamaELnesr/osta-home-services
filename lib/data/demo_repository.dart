import 'dart:async';

import '../core/config.dart';
import 'models.dart';
import 'repository.dart';
import 'scheduling.dart';
import 'seed.dart';

/// Fully working in-memory backend with seeded data.
///
/// When [simulateProgress] is on, a new booking moves through
/// requested → confirmed → on the way → in progress → completed on a timer so
/// the live tracker can be demoed end to end.
class DemoRepository implements OstaRepository {
  DemoRepository({
    this.simulateProgress = true,
    this.latency = const Duration(milliseconds: 450),
    DateTime Function()? clock,
    this.stepInterval = const Duration(seconds: 6),
  }) : _clock = clock ?? DateTime.now;

  final bool simulateProgress;
  final Duration latency;
  final Duration stepInterval;
  final DateTime Function() _clock;

  final _users = <String, ({AppUser user, String password})>{
    AppConfig.demoEmail: (
      user: const AppUser(
        uid: 'demo-user',
        name: 'Laila Hassan',
        email: AppConfig.demoEmail,
        phone: '+20 100 555 0142',
      ),
      password: AppConfig.demoPassword,
    ),
  };

  AppUser? _current;
  final _authController = StreamController<AppUser?>.broadcast();
  final _bookings = <Booking>[];
  final _bookingsController = StreamController<List<Booking>>.broadcast();
  final _reviews = <String, List<Review>>{};
  final _addresses = <String, List<SavedAddress>>{};
  final _seededUsers = <String>{};
  final _timers = <Timer>[];
  int _idCounter = 1100;

  Future<void> _wait() => latency == Duration.zero
      ? Future<void>.value()
      : Future<void>.delayed(latency);

  void _ensureSeeded(String uid) {
    if (_seededUsers.add(uid) && uid == 'demo-user') {
      _bookings.addAll(seedBookingsFor(uid, _clock()));
      _addresses[uid] = List.of(seedAddresses);
    }
    _addresses.putIfAbsent(uid, () => <SavedAddress>[]);
  }

  void _emitBookings() {
    if (!_bookingsController.isClosed) {
      _bookingsController.add(List.unmodifiable(_bookings));
    }
  }

  // ── Auth ──
  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _current;
    yield* _authController.stream;
  }

  @override
  AppUser? get currentUser => _current;

  /// Signs the demo user in synchronously (used by tests and screenshots).
  void signInDemoNow() {
    _current = _users[AppConfig.demoEmail]!.user;
    _ensureSeeded(_current!.uid);
    _authController.add(_current);
  }

  @override
  Future<AppUser> signIn(String email, String password) async {
    await _wait();
    final entry = _users[email.trim().toLowerCase()];
    if (entry == null || entry.password != password) {
      throw const AuthFailure('invalid-credentials');
    }
    _current = entry.user;
    _ensureSeeded(entry.user.uid);
    _authController.add(_current);
    return entry.user;
  }

  @override
  Future<AppUser> signUp(String name, String email, String password) async {
    await _wait();
    final key = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(key)) {
      throw const AuthFailure('invalid-email');
    }
    if (password.length < 8) throw const AuthFailure('weak-password');
    if (_users.containsKey(key)) throw const AuthFailure('email-in-use');
    final user =
        AppUser(uid: 'u-${key.hashCode.abs()}', name: name.trim(), email: key);
    _users[key] = (user: user, password: password);
    _current = user;
    _ensureSeeded(user.uid);
    _authController.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    _current = null;
    _authController.add(null);
  }

  // ── Catalogue ──
  @override
  Future<List<Pro>> fetchPros({ServiceCategory? category}) async {
    await _wait();
    final list = category == null
        ? List.of(seedPros)
        : seedPros.where((p) => p.category == category).toList();
    list.sort((a, b) {
      if (a.topPro != b.topPro) return a.topPro ? -1 : 1;
      return b.rating.compareTo(a.rating);
    });
    return list;
  }

  @override
  Future<Pro?> fetchPro(String id) async {
    await _wait();
    for (final p in seedPros) {
      if (p.id == id) return p;
    }
    return null;
  }

  @override
  Future<List<Review>> fetchReviews(String proId) async {
    await _wait();
    final pro = seedPros.where((p) => p.id == proId);
    if (pro.isEmpty) return const [];
    final added = _reviews[proId] ?? const <Review>[];
    return [...added, ...seedReviewsFor(pro.first, _clock())];
  }

  // ── Bookings ──
  @override
  Stream<List<Booking>> watchBookings(String userId) async* {
    _ensureSeeded(userId);
    List<Booking> mine(List<Booking> all) {
      final list = all.where((b) => b.userId == userId).toList()
        ..sort((a, b) => b.startsAt.compareTo(a.startsAt));
      return list;
    }

    yield mine(_bookings);
    yield* _bookingsController.stream.map(mine);
  }

  @override
  Future<Set<String>> takenSlots(String proId) async {
    return _bookings
        .where((b) => b.proId == proId && b.status != BookingStatus.cancelled)
        .map((b) => slotKey(b.day, b.slot))
        .toSet();
  }

  @override
  Future<Booking> createBooking(String userId, BookingRequest r) async {
    await _wait();
    final taken = await takenSlots(r.pro.id);
    if (taken.contains(slotKey(r.day, r.slot))) {
      throw StateError('slot-taken');
    }
    final booking = Booking(
      id: 'b-${_idCounter++}',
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
      createdAt: _clock(),
    );
    _bookings.add(booking);
    _emitBookings();
    if (simulateProgress) _simulate(booking.id);
    return booking;
  }

  void _simulate(String id) {
    const steps = [
      BookingStatus.confirmed,
      BookingStatus.onTheWay,
      BookingStatus.inProgress,
      BookingStatus.completed,
    ];
    for (var i = 0; i < steps.length; i++) {
      _timers.add(Timer(stepInterval * (i + 1), () {
        final idx = _bookings.indexWhere((b) => b.id == id);
        if (idx < 0 || _bookings[idx].status == BookingStatus.cancelled) return;
        _bookings[idx] = _bookings[idx].copyWith(status: steps[i]);
        _emitBookings();
      }));
    }
  }

  @override
  Future<void> cancelBooking(String bookingId) async {
    await _wait();
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('not-found');
    if (!_bookings[idx].canCancel) throw StateError('cannot-cancel');
    _bookings[idx] = _bookings[idx].copyWith(status: BookingStatus.cancelled);
    _emitBookings();
  }

  @override
  Future<void> rateBooking(
    String bookingId, {
    required int rating,
    required List<String> tags,
    required String comment,
    required String author,
  }) async {
    await _wait();
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx < 0) throw StateError('not-found');
    final b = _bookings[idx];
    if (!b.canRate) throw StateError('cannot-rate');
    _bookings[idx] = b.copyWith(rating: rating);
    _reviews.putIfAbsent(b.proId, () => <Review>[]).insert(
          0,
          Review(
            id: 'r-${_idCounter++}',
            proId: b.proId,
            author: author,
            rating: rating,
            comment: comment,
            date: _clock(),
            tags: tags,
          ),
        );
    _emitBookings();
  }

  // ── Profile ──
  @override
  Future<List<SavedAddress>> fetchAddresses(String userId) async {
    _ensureSeeded(userId);
    return List.unmodifiable(_addresses[userId]!);
  }

  @override
  Future<SavedAddress> addAddress(
      String userId, String label, String line) async {
    _ensureSeeded(userId);
    final a = SavedAddress(id: 'a-${_idCounter++}', label: label, line: line);
    _addresses[userId]!.add(a);
    return a;
  }

  @override
  Future<void> registerForPush(String userId) async {}

  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _authController.close();
    _bookingsController.close();
  }
}
