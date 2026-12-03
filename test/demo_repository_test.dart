import 'package:flutter_test/flutter_test.dart';
import 'package:osta/core/config.dart';
import 'package:osta/core/l10n.dart';
import 'package:osta/data/demo_repository.dart';
import 'package:osta/data/models.dart';
import 'package:osta/data/repository.dart';
import 'package:osta/data/scheduling.dart';
import 'package:osta/data/seed.dart';
import 'package:osta/ui/screens/pros_screen.dart';

void main() {
  final now = DateTime(2026, 12, 3, 8);
  late DemoRepository repo;

  setUp(() {
    repo = DemoRepository(
      simulateProgress: false,
      latency: Duration.zero,
      clock: () => now,
    );
  });

  tearDown(() => repo.dispose());

  group('auth', () {
    test('demo credentials sign in', () async {
      final u = await repo.signIn(AppConfig.demoEmail, AppConfig.demoPassword);
      expect(u.email, AppConfig.demoEmail);
      expect(repo.currentUser?.uid, u.uid);
    });

    test('wrong password fails with invalid-credentials', () async {
      expect(
        () => repo.signIn(AppConfig.demoEmail, 'nope'),
        throwsA(isA<AuthFailure>()
            .having((e) => e.code, 'code', 'invalid-credentials')),
      );
    });

    test('sign up validates and rejects duplicates', () async {
      expect(
          () => repo.signUp('A', 'bad', '12345678'),
          throwsA(isA<AuthFailure>()
              .having((e) => e.code, 'code', 'invalid-email')));
      expect(
          () => repo.signUp('A', 'a@b.co', '123'),
          throwsA(isA<AuthFailure>()
              .having((e) => e.code, 'code', 'weak-password')));
      final u = await repo.signUp('Nada Ali', 'nada@example.com', 'password1');
      expect(u.firstName, 'Nada');
      expect(
          () => repo.signUp('X', 'nada@example.com', 'password1'),
          throwsA(isA<AuthFailure>()
              .having((e) => e.code, 'code', 'email-in-use')));
    });
  });

  group('bookings', () {
    late AppUser user;
    final pro = seedPros.first;
    final day = DateTime(2026, 12, 6);
    late String slot;

    setUp(() async {
      user = await repo.signIn(AppConfig.demoEmail, AppConfig.demoPassword);
      slot = kDailySlots.firstWhere(
          (s) => isSlotAvailable(proId: pro.id, day: day, slot: s, now: now));
    });

    BookingRequest request() => BookingRequest(
          pro: pro,
          service: pro.services.first,
          day: day,
          slot: slot,
          address: 'Home',
        );

    test('demo account comes with a seeded history', () async {
      final list = await repo.watchBookings(user.uid).first;
      expect(list.length, 4);
      expect(list.where((b) => b.canRate).length, 1);
    });

    test('creating a booking emits it with the quoted total', () async {
      final b = await repo.createBooking(user.uid, request());
      expect(b.status, BookingStatus.requested);
      expect(b.estimate, quoteFor(pro.services.first).total);
      final list = await repo.watchBookings(user.uid).first;
      expect(list.any((x) => x.id == b.id), isTrue);
    });

    test('the same slot cannot be booked twice', () async {
      await repo.createBooking(user.uid, request());
      expect(() => repo.createBooking(user.uid, request()), throwsStateError);
    });

    test('cancel frees the slot; completed visits cannot be cancelled',
        () async {
      final b = await repo.createBooking(user.uid, request());
      await repo.cancelBooking(b.id);
      final taken = await repo.takenSlots(pro.id);
      expect(taken.contains(slotKey(day, slot)), isFalse);
      expect(() => repo.cancelBooking('b-0994'), throwsStateError);
    });

    test('rating a completed visit stores it and adds a review', () async {
      await repo.rateBooking('b-0994',
          rating: 5, tags: ['On time'], comment: 'Great', author: 'Laila');
      final list = await repo.watchBookings(user.uid).first;
      expect(list.firstWhere((b) => b.id == 'b-0994').rating, 5);
      final reviews = await repo.fetchReviews('p-nour-crew');
      expect(reviews.first.comment, 'Great');
      expect(
          () => repo.rateBooking('b-0994',
              rating: 4, tags: const [], comment: '', author: 'L'),
          throwsStateError);
    });

    test('simulation walks a booking to completed', () async {
      final sim = DemoRepository(
        latency: Duration.zero,
        clock: () => now,
        stepInterval: const Duration(milliseconds: 5),
      );
      final u = await sim.signIn(AppConfig.demoEmail, AppConfig.demoPassword);
      final b = await sim.createBooking(u.uid, request());
      await Future<void>.delayed(const Duration(milliseconds: 80));
      final list = await sim.watchBookings(u.uid).first;
      expect(
          list.firstWhere((x) => x.id == b.id).status, BookingStatus.completed);
      sim.dispose();
    });
  });

  group('catalogue', () {
    test('category filter and top-pro ordering', () async {
      final list = await repo.fetchPros(category: ServiceCategory.plumbing);
      expect(list, isNotEmpty);
      expect(list.every((p) => p.category == ServiceCategory.plumbing), isTrue);
      expect(list.first.topPro, isTrue);
    });

    test('search matches English and Arabic, filters combine', () async {
      final all = await repo.fetchPros();
      List<Pro> run(String q,
              {bool today = false, bool top = false, bool verified = false}) =>
          filterPros(all,
              query: q,
              todayOnly: today,
              topRated: top,
              verifiedOnly: verified,
              t: const L10n(false));
      expect(run('heater').map((p) => p.id), contains('p-mahmoud-saber'));
      expect(
          run('تكييف').every((p) => p.category == ServiceCategory.ac), isTrue);
      expect(run('', top: true).every((p) => p.rating >= 4.8), isTrue);
      expect(
          run('', today: true, verified: true)
              .every((p) => p.availableToday && p.verified),
          isTrue);
      expect(run('zzzz'), isEmpty);
    });
  });
}
