import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/repository.dart';

/// Overridden in `main()` with the demo or Firebase implementation.
final repositoryProvider = Provider<OstaRepository>(
  (ref) => throw UnimplementedError('repositoryProvider must be overridden'),
);

/// Overridable clock so tests and screenshots are deterministic.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

// ── Settings ──

@immutable
class Settings {
  const Settings({
    this.locale = const Locale('en'),
    this.themeMode = ThemeMode.system,
    this.onboarded = false,
    this.pushEnabled = true,
  });

  final Locale locale;
  final ThemeMode themeMode;
  final bool onboarded;
  final bool pushEnabled;

  bool get arabic => locale.languageCode == 'ar';

  Settings copyWith({
    Locale? locale,
    ThemeMode? themeMode,
    bool? onboarded,
    bool? pushEnabled,
  }) =>
      Settings(
        locale: locale ?? this.locale,
        themeMode: themeMode ?? this.themeMode,
        onboarded: onboarded ?? this.onboarded,
        pushEnabled: pushEnabled ?? this.pushEnabled,
      );
}

/// Initial settings, loaded before `runApp` (overridden in main/tests).
final initialSettingsProvider = Provider<Settings>((ref) => const Settings());

final settingsProvider =
    NotifierProvider<SettingsNotifier, Settings>(SettingsNotifier.new);

class SettingsNotifier extends Notifier<Settings> {
  static const _kLocale = 'osta.locale';
  static const _kTheme = 'osta.theme';
  static const _kOnboarded = 'osta.onboarded';
  static const _kPush = 'osta.push';

  @override
  Settings build() => ref.watch(initialSettingsProvider);

  static Future<Settings> load({Locale? deviceLocale}) async {
    try {
      final p = await SharedPreferences.getInstance();
      final code = p.getString(_kLocale) ??
          (deviceLocale?.languageCode == 'ar' ? 'ar' : 'en');
      return Settings(
        locale: Locale(code),
        themeMode:
            ThemeMode.values[p.getInt(_kTheme) ?? ThemeMode.system.index],
        onboarded: p.getBool(_kOnboarded) ?? false,
        pushEnabled: p.getBool(_kPush) ?? true,
      );
    } catch (_) {
      return const Settings();
    }
  }

  Future<void> _persist(Future<void> Function(SharedPreferences p) f) async {
    try {
      await f(await SharedPreferences.getInstance());
    } catch (_) {
      // Preferences are a convenience; the in-memory state still applies.
    }
  }

  void setLocale(Locale l) {
    state = state.copyWith(locale: l);
    _persist((p) => p.setString(_kLocale, l.languageCode));
  }

  void setThemeMode(ThemeMode m) {
    state = state.copyWith(themeMode: m);
    _persist((p) => p.setInt(_kTheme, m.index));
  }

  void completeOnboarding() {
    state = state.copyWith(onboarded: true);
    _persist((p) => p.setBool(_kOnboarded, true));
  }

  void setPush(bool on) {
    state = state.copyWith(pushEnabled: on);
    _persist((p) => p.setBool(_kPush, on));
  }
}

// ── Auth ──

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(repositoryProvider).authStateChanges(),
);

final currentUserProvider = Provider<AppUser?>(
  (ref) => ref.watch(authStateProvider).valueOrNull,
);

// ── Catalogue ──

final prosProvider =
    FutureProvider.family<List<Pro>, ServiceCategory?>((ref, category) {
  return ref.watch(repositoryProvider).fetchPros(category: category);
});

final proProvider = FutureProvider.family<Pro?, String>((ref, id) {
  return ref.watch(repositoryProvider).fetchPro(id);
});

final reviewsProvider = FutureProvider.family<List<Review>, String>((ref, id) {
  return ref.watch(repositoryProvider).fetchReviews(id);
});

final takenSlotsProvider =
    FutureProvider.family<Set<String>, String>((ref, id) {
  return ref.watch(repositoryProvider).takenSlots(id);
});

// ── Bookings ──

final bookingsProvider = StreamProvider<List<Booking>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value(const <Booking>[]);
  return ref.watch(repositoryProvider).watchBookings(user.uid);
});

final bookingProvider = Provider.family<Booking?, String>((ref, id) {
  final list = ref.watch(bookingsProvider).valueOrNull ?? const <Booking>[];
  for (final b in list) {
    if (b.id == id) return b;
  }
  return null;
});

final addressesProvider = FutureProvider<List<SavedAddress>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Future.value(const <SavedAddress>[]);
  return ref.watch(repositoryProvider).fetchAddresses(user.uid);
});
