// Renders every key screen (phone + tablet, light + dark, EN + AR) to PNG.
//
//   flutter test --tags screenshots --update-goldens
//
// Output lands in test/screenshots/. CI copies it to docs/screenshots and
// frames it into the README gallery (tool/frame_screenshots.py).
@Tags(['screenshots'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osta/core/theme/app_theme.dart';
import 'package:osta/data/models.dart';
import 'package:osta/data/scheduling.dart';
import 'package:osta/data/seed.dart';
import 'package:osta/state/providers.dart';
import 'package:osta/ui/screens/auth_screen.dart';
import 'package:osta/ui/screens/booking_detail_screen.dart';
import 'package:osta/ui/screens/booking_screen.dart';
import 'package:osta/ui/screens/booking_success_screen.dart';
import 'package:osta/ui/screens/onboarding_screen.dart';
import 'package:osta/ui/screens/pro_screen.dart';
import 'package:osta/ui/screens/pros_screen.dart';
import 'package:osta/ui/screens/shell.dart';
import 'package:osta/ui/widgets/domain.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_harness.dart';

const _shotKey = ValueKey('shot');

/// Same MaterialApp config as OstaApp, but starting on [child].
class _Host extends ConsumerWidget {
  const _Host({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    return RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: s.locale,
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        themeMode: s.themeMode,
        theme: AppTheme.light(arabic: s.arabic),
        darkTheme: AppTheme.dark(arabic: s.arabic),
        home: child,
      ),
    );
  }
}

Booking _seedBooking(String id) =>
    seedBookingsFor('demo-user', testNow).firstWhere((b) => b.id == id);

final _mahmoud = seedPros.firstWhere((p) => p.id == 'p-mahmoud-saber');

Map<String, Widget Function()> _phoneScreens() => {
      '01_onboarding': () => const OnboardingScreen(),
      '02_auth': () => const AuthScreen(),
      '03_home': () => const Shell(),
      '04_pros': () => const ProsScreen(category: ServiceCategory.plumbing),
      '05_pro': () => ProScreen(proId: _mahmoud.id, initial: _mahmoud),
      '06_booking': () => BookingScreen(pro: _mahmoud),
      '07_success': () => BookingSuccessScreen(booking: _seedBooking('b-1001')),
      '08_bookings': () => const _Tab(index: 1),
      '09_detail': () => const BookingDetailScreen(bookingId: 'b-1001'),
      '10_profile': () => const _Tab(index: 2),
    };

class _Tab extends ConsumerStatefulWidget {
  const _Tab({required this.index});

  final int index;

  @override
  ConsumerState<_Tab> createState() => _TabState();
}

class _TabState extends ConsumerState<_Tab> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => ref.read(shellTabProvider.notifier).state = widget.index);
  }

  @override
  Widget build(BuildContext context) => const Shell();
}

Future<void> _shoot(
  WidgetTester tester,
  String name,
  Widget Function() screen, {
  required String locale,
  required ThemeMode theme,
  required Size size,
}) async {
  await pumpOsta(
    tester,
    signedIn: true,
    locale: locale,
    theme: theme,
    size: size,
    home: _Host(child: screen()),
  );
  await settle(tester);
  await expectLater(
      find.byKey(_shotKey), matchesGoldenFile('screenshots/$name.png'));
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const phone = Size(390, 844);
  const tablet = Size(834, 1194);

  for (final locale in ['en', 'ar']) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      final tag = '${locale}_${theme == ThemeMode.light ? 'light' : 'dark'}';
      _phoneScreens().forEach((name, screen) {
        testWidgets('phone $name $tag', (tester) async {
          await _shoot(tester, 'phone/${name}_$tag', screen,
              locale: locale, theme: theme, size: phone);
        });
      });
      for (final name in ['03_home', '05_pro', '06_booking']) {
        testWidgets('tablet $name $tag', (tester) async {
          await _shoot(tester, 'tablet/${name}_$tag', _phoneScreens()[name]!,
              locale: locale, theme: theme, size: tablet);
        });
      }
    }
  }

  // Frames for the README GIF: home → pros → pro → booking → success → tracker.
  testWidgets('flow frames', (tester) async {
    await pumpOsta(tester, signedIn: true, home: const _Host(child: Shell()));
    var frame = 0;
    Future<void> snap() async {
      await settle(tester);
      frame++;
      await expectLater(
          find.byKey(_shotKey),
          matchesGoldenFile(
              'screenshots/flow/${frame.toString().padLeft(2, '0')}.png'));
    }

    await snap();
    await tester.tap(find.text('Plumbing'));
    await snap();
    await tester.tap(find.widgetWithText(ProTile, _mahmoud.name).first);
    await snap();
    await tester.tap(find.byKey(const Key('pro.book')));
    await snap();
    final day = upcomingDays(testNow).firstWhere((d) => kDailySlots.any((s) =>
        isSlotAvailable(proId: _mahmoud.id, day: d, slot: s, now: testNow)));
    final slot = kDailySlots.firstWhere((s) =>
        isSlotAvailable(proId: _mahmoud.id, day: day, slot: s, now: testNow));
    final h = int.parse(slot.split(':').first);
    String clock(int h) =>
        '${h % 12 == 0 ? 12 : h % 12} ${h < 12 ? 'AM' : 'PM'}';
    final f = find.text('${clock(h)} – ${clock(h + 2)}').first;
    await tester.scrollUntilVisible(
      f,
      250,
      scrollable: find
          .descendant(
              of: find.byType(BookingScreen), matching: find.byType(Scrollable))
          .first,
    );
    await tester.tap(f);
    await snap();
    await tester.tap(find.byKey(const Key('booking.confirm')));
    await snap();
    await tester.tap(find.byKey(const Key('success.track')));
    await snap();
  });
}
