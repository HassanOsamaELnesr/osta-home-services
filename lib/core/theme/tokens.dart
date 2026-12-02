import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Spacing scale (4-pt grid). See DESIGN.md.
abstract final class Space {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double gutter = 20;
  static const double section = 28;
}

abstract final class Radii {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 24;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

/// Brand color tokens, available via `context.osta`.
@immutable
class OstaColors extends ThemeExtension<OstaColors> {
  const OstaColors({
    required this.canvas,
    required this.surface,
    required this.sunken,
    required this.line,
    required this.ink,
    required this.inkMuted,
    required this.brand,
    required this.onBrand,
    required this.brandSoft,
    required this.accent,
    required this.accentInk,
    required this.accentSoft,
    required this.success,
    required this.warning,
    required this.danger,
    required this.shadow,
    required this.isDark,
  });

  final Color canvas;
  final Color surface;
  final Color sunken;
  final Color line;
  final Color ink;
  final Color inkMuted;
  final Color brand;
  final Color onBrand;
  final Color brandSoft;
  final Color accent;
  final Color accentInk;
  final Color accentSoft;
  final Color success;
  final Color warning;
  final Color danger;
  final Color shadow;
  final bool isDark;

  static const light = OstaColors(
    canvas: Color(0xFFF5F1E8),
    surface: Color(0xFFFFFFFF),
    sunken: Color(0xFFECE6DA),
    line: Color(0xFFDDD5C6),
    ink: Color(0xFF14211D),
    inkMuted: Color(0xFF5A6661),
    brand: Color(0xFF0E5A47),
    onBrand: Color(0xFFFFFFFF),
    brandSoft: Color(0xFFD7EBE3),
    accent: Color(0xFFE8601C),
    accentInk: Color(0xFFB4470F),
    accentSoft: Color(0xFFFBE3D3),
    success: Color(0xFF1B6E45),
    warning: Color(0xFF9A5B00),
    danger: Color(0xFFB3261E),
    shadow: Color(0x1414211D),
    isDark: false,
  );

  static const dark = OstaColors(
    canvas: Color(0xFF0D1412),
    surface: Color(0xFF151E1B),
    sunken: Color(0xFF1C2724),
    line: Color(0xFF2A3632),
    ink: Color(0xFFEEF2EE),
    inkMuted: Color(0xFF9AA8A2),
    brand: Color(0xFF5CCBA6),
    onBrand: Color(0xFF06231A),
    brandSoft: Color(0xFF173A30),
    accent: Color(0xFFFF8F4F),
    accentInk: Color(0xFFFF8F4F),
    accentSoft: Color(0xFF3A2316),
    success: Color(0xFF6FD39B),
    warning: Color(0xFFF2B661),
    danger: Color(0xFFFF8A80),
    shadow: Color(0x00000000),
    isDark: true,
  );

  /// Two-tone palettes for initials avatars and category tiles.
  List<(Color, Color)> get tones => isDark
      ? const [
          (Color(0xFF173A30), Color(0xFF8FE0C3)),
          (Color(0xFF3A2316), Color(0xFFFFB487)),
          (Color(0xFF2B2A1A), Color(0xFFE9D98B)),
          (Color(0xFF1B2B3A), Color(0xFF9CC7F0)),
        ]
      : const [
          (Color(0xFFD7EBE3), Color(0xFF0E5A47)),
          (Color(0xFFFBE3D3), Color(0xFFA2400D)),
          (Color(0xFFF1E7C4), Color(0xFF6B5300)),
          (Color(0xFFDCE7F1), Color(0xFF1D4C73)),
        ];

  @override
  OstaColors copyWith() => this;

  @override
  OstaColors lerp(covariant ThemeExtension<OstaColors>? other, double t) {
    if (other is! OstaColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return OstaColors(
      canvas: c(canvas, other.canvas),
      surface: c(surface, other.surface),
      sunken: c(sunken, other.sunken),
      line: c(line, other.line),
      ink: c(ink, other.ink),
      inkMuted: c(inkMuted, other.inkMuted),
      brand: c(brand, other.brand),
      onBrand: c(onBrand, other.onBrand),
      brandSoft: c(brandSoft, other.brandSoft),
      accent: c(accent, other.accent),
      accentInk: c(accentInk, other.accentInk),
      accentSoft: c(accentSoft, other.accentSoft),
      success: c(success, other.success),
      warning: c(warning, other.warning),
      danger: c(danger, other.danger),
      shadow: c(shadow, other.shadow),
      isDark: (lerpDouble(isDark ? 1 : 0, other.isDark ? 1 : 0, t) ?? 0) >= .5,
    );
  }
}

/// Motion tokens. Durations collapse when the OS asks for reduced motion.
abstract final class Motion {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration release = Duration(milliseconds: 160);
  static const Duration short = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 320);
  static const Duration long = Duration(milliseconds: 700);
  static const Curve standard = Curves.easeOutCubic;
  static const Curve emphasized = Curves.fastOutSlowIn;

  static bool reduced(BuildContext context) =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  static Duration of(BuildContext context, Duration d) =>
      reduced(context) ? const Duration(milliseconds: 1) : d;
}

extension OstaThemeX on BuildContext {
  OstaColors get osta => Theme.of(this).extension<OstaColors>()!;
  TextTheme get text => Theme.of(this).textTheme;
}
