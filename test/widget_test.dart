import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osta/data/models.dart';
import 'package:osta/data/scheduling.dart';
import 'package:osta/data/seed.dart';
import 'package:osta/core/l10n.dart';
import 'package:osta/ui/screens/booking_detail_screen.dart';
import 'package:osta/ui/screens/booking_screen.dart';
import 'package:osta/ui/widgets/domain.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_harness.dart';

/// Scrolls the main list of [screen] until [target] is built and on screen.
/// (Lists build lazily, so off-screen items don't exist until scrolled to.)
Future<void> reveal(WidgetTester tester, Finder target, Type screen) async {
  await tester.scrollUntilVisible(
    target,
    250,
    scrollable: find
        .descendant(of: find.byType(screen), matching: find.byType(Scrollable))
        .first,
  );
  await tester.pump();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('onboarding leads to sign in', (tester) async {
    await pumpOsta(tester, onboarded: false);
    expect(find.text('Vetted pros, not phone numbers on a sticker'),
        findsOneWidget);
    await tester.tap(find.text('Skip'));
    await settle(tester);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('wrong password shows a friendly error', (tester) async {
    await pumpOsta(tester);
    await tester.enterText(
        find.byKey(const Key('auth.email')), 'demo@demo.com');
    await tester.enterText(find.byKey(const Key('auth.password')), 'wrong');
    await tester.tap(find.byKey(const Key('auth.submit')));
    await settle(tester);
    expect(find.text("That email and password don't match."), findsOneWidget);
  });

  testWidgets('demo login → book a plumber → track → cancel', (tester) async {
    final repo = await pumpOsta(tester);

    // Sign in with the demo account.
    await tester.tap(find.byKey(const Key('auth.demo')));
    await settle(tester);
    expect(find.text('What needs fixing today?'), findsOneWidget);

    // Category → pro.
    await tester.tap(find.text('Plumbing'));
    await settle(tester);
    final pro = seedPros.firstWhere((p) => p.id == 'p-mahmoud-saber');
    await tester.tap(find.widgetWithText(ProTile, pro.name).first);
    await settle(tester);
    expect(find.byKey(const Key('pro.book')), findsOneWidget);

    // Book.
    await tester.tap(find.byKey(const Key('pro.book')));
    await settle(tester);
    expect(find.text('Book a visit'), findsOneWidget);

    // Pick the first open slot on the pre-selected day.
    final day = upcomingDays(testNow).firstWhere((d) => kDailySlots.any(
        (s) => isSlotAvailable(proId: pro.id, day: d, slot: s, now: testNow)));
    final slot = kDailySlots.firstWhere(
        (s) => isSlotAvailable(proId: pro.id, day: day, slot: s, now: testNow));
    final slotFinder = find.text(const L10n(false).slotRange(slot));
    await reveal(tester, slotFinder.first, BookingScreen);
    await tester.tap(slotFinder.first);
    await settle(tester);

    await tester.tap(find.byKey(const Key('booking.confirm')));
    await settle(tester);
    expect(find.text('You’re booked'), findsOneWidget);

    final bookings = await repo.watchBookings('demo-user').first;
    final created = bookings.firstWhere(
        (b) => b.proId == pro.id && b.status == BookingStatus.requested);
    expect(created.slot, slot);

    // Track it, then cancel.
    await tester.tap(find.byKey(const Key('success.track')));
    await settle(tester);
    expect(find.text('Visit details'), findsOneWidget);
    expect(find.text('Waiting for the osta to accept.'), findsWidgets);

    await reveal(
        tester, find.byKey(const Key('detail.cancel')), BookingDetailScreen);
    await tester.tap(find.byKey(const Key('detail.cancel')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('sheet.confirm')));
    await settle(tester);
    expect(find.text('This visit was cancelled.'), findsOneWidget);
  });

  testWidgets('Arabic renders right-to-left', (tester) async {
    await pumpOsta(tester, signedIn: true, locale: 'ar');
    await settle(tester);
    expect(find.text('إيه اللي محتاج يتصلّح النهارده؟'), findsOneWidget);
    final dir = Directionality.of(tester.element(find.text('سباكة')));
    expect(dir, TextDirection.rtl);
  });

  testWidgets('rating a finished visit', (tester) async {
    await pumpOsta(tester, signedIn: true);
    await settle(tester);
    await tester.tap(find.text('Bookings'));
    await settle(tester);
    await tester.tap(find.text('Past'));
    await settle(tester);
    await tester.tap(find.widgetWithText(BookingCard, 'Regular clean'));
    await settle(tester);
    await reveal(
        tester, find.byKey(const Key('detail.rate')), BookingDetailScreen);
    await tester.tap(find.byKey(const Key('detail.rate')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('rate.star5')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('rate.submit')));
    await settle(tester);
    expect(find.text('You rated 5/5'), findsOneWidget);
  });
}
