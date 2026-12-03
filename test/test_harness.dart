import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:osta/app.dart';
import 'package:osta/data/demo_repository.dart';
import 'package:osta/state/providers.dart';

/// Fixed "now" so slots, greetings and dates are stable in tests.
final testNow = DateTime(2026, 12, 3, 8, 30);

DemoRepository makeRepo({bool signedIn = false}) {
  final repo = DemoRepository(
    simulateProgress: false,
    latency: Duration.zero,
    clock: () => testNow,
  );
  if (signedIn) repo.signInDemoNow();
  return repo;
}

/// Pumps the full app with deterministic state.
Future<DemoRepository> pumpOsta(
  WidgetTester tester, {
  bool signedIn = false,
  bool onboarded = true,
  String locale = 'en',
  ThemeMode theme = ThemeMode.light,
  Size size = const Size(390, 844),
  Widget? home,
}) async {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final repo = makeRepo(signedIn: signedIn);
  addTearDown(repo.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        repositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => testNow),
        initialSettingsProvider.overrideWithValue(
          Settings(
              locale: Locale(locale), themeMode: theme, onboarded: onboarded),
        ),
      ],
      child: home ?? const OstaApp(),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return repo;
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}
