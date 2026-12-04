import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'state/providers.dart';
import 'ui/screens/auth_screen.dart';
import 'ui/screens/onboarding_screen.dart';
import 'ui/screens/shell.dart';

class OstaApp extends ConsumerWidget {
  const OstaApp({super.key, this.home});

  /// Overrides the start screen (used by screenshot mode).
  final Widget? home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final ar = settings.arabic;
    return MaterialApp(
      title: 'Osta',
      debugShowCheckedModeBanner: false,
      locale: settings.locale,
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      themeMode: settings.themeMode,
      theme: AppTheme.light(arabic: ar),
      darkTheme: AppTheme.dark(arabic: ar),
      home: home ?? const RootGate(),
    );
  }
}

/// Onboarding → auth → app, with a soft cross-fade between them.
class RootGate extends ConsumerWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarded = ref.watch(settingsProvider.select((s) => s.onboarded));
    final auth = ref.watch(authStateProvider);
    final Widget child;
    if (!onboarded) {
      child = const OnboardingScreen(key: ValueKey('onboarding'));
    } else if (auth.isLoading && !auth.hasValue) {
      child =
          const ColoredBox(color: Colors.transparent, key: ValueKey('wait'));
    } else if (auth.valueOrNull == null) {
      child = const AuthScreen(key: ValueKey('auth'));
    } else {
      child = const Shell(key: ValueKey('shell'));
    }
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 280),
      child: child,
    );
  }
}
