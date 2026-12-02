import 'models.dart';

/// Typed failure for auth problems, mapped to friendly copy in the UI.
class AuthFailure implements Exception {
  const AuthFailure(this.code);

  /// One of: `invalid-credentials`, `email-in-use`, `weak-password`,
  /// `invalid-email`, `network`, `unknown`.
  final String code;

  @override
  String toString() => 'AuthFailure($code)';
}

/// Everything the UI needs from a backend. Implemented by
/// [DemoRepository] (in-memory, seeded) and [FirebaseRepository].
abstract class OstaRepository {
  // Auth
  Stream<AppUser?> authStateChanges();
  AppUser? get currentUser;
  Future<AppUser> signIn(String email, String password);
  Future<AppUser> signUp(String name, String email, String password);
  Future<void> signOut();

  // Catalogue
  Future<List<Pro>> fetchPros({ServiceCategory? category});
  Future<Pro?> fetchPro(String id);
  Future<List<Review>> fetchReviews(String proId);

  // Bookings
  Stream<List<Booking>> watchBookings(String userId);
  Future<Set<String>> takenSlots(String proId);
  Future<Booking> createBooking(String userId, BookingRequest request);
  Future<void> cancelBooking(String bookingId);
  Future<void> rateBooking(
    String bookingId, {
    required int rating,
    required List<String> tags,
    required String comment,
    required String author,
  });

  // Profile
  Future<List<SavedAddress>> fetchAddresses(String userId);
  Future<SavedAddress> addAddress(String userId, String label, String line);

  /// Registers this device for push notifications (no-op in demo mode).
  Future<void> registerForPush(String userId);
}
