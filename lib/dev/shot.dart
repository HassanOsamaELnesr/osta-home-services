import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/config.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../ui/screens/auth_screen.dart';
import '../ui/screens/booking_detail_screen.dart';
import '../ui/screens/booking_screen.dart';
import '../ui/screens/booking_success_screen.dart';
import '../ui/screens/onboarding_screen.dart';
import '../ui/screens/pro_screen.dart';
import '../ui/screens/pros_screen.dart';
import '../ui/screens/shell.dart';

/// Screenshot mode: lets the README/store screenshots be captured from the
/// real web build (real fonts, real rendering) by opening e.g.
/// `?shot=pro&lang=ar&theme=dark`. Only active in demo web builds.
@immutable
class ShotConfig {
  const ShotConfig(this.screen, this.lang, this.theme);

  final String screen;
  final String lang;
  final ThemeMode theme;
}

ShotConfig? readShotConfig() {
  if (!kIsWeb || AppConfig.useFirebase) return null;
  final q = Uri.base.queryParameters;
  final screen = q['shot'];
  if (screen == null || screen.isEmpty) return null;
  return ShotConfig(
    screen,
    q['lang'] == 'ar' ? 'ar' : 'en',
    q['theme'] == 'dark' ? ThemeMode.dark : ThemeMode.light,
  );
}

Widget shotScreen(String name) {
  final pro = seedPros.firstWhere((p) => p.id == 'p-mahmoud-saber');
  return switch (name) {
    'onboarding' => const OnboardingScreen(),
    'auth' => const AuthScreen(),
    'pros' => const ProsScreen(category: ServiceCategory.plumbing),
    'pro' => ProScreen(proId: pro.id, initial: pro),
    'booking' => BookingScreen(pro: pro),
    'success' => BookingSuccessScreen(
        booking: seedBookingsFor('demo-user', DateTime.now())
            .firstWhere((b) => b.id == 'b-1001'),
      ),
    'bookings' => const _ShellAt(1),
    'detail' => const BookingDetailScreen(bookingId: 'b-1001'),
    'profile' => const _ShellAt(2),
    _ => const Shell(),
  };
}

class _ShellAt extends ConsumerStatefulWidget {
  const _ShellAt(this.index);

  final int index;

  @override
  ConsumerState<_ShellAt> createState() => _ShellAtState();
}

class _ShellAtState extends ConsumerState<_ShellAt> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => ref.read(shellTabProvider.notifier).state = widget.index);
  }

  @override
  Widget build(BuildContext context) => const Shell();
}
