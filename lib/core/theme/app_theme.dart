import 'package:flutter/material.dart';

import 'tokens.dart';

/// Builds the Osta [ThemeData]. Material 3 is used only as plumbing: every
/// visible default is overridden by brand tokens (see DESIGN.md).
abstract final class AppTheme {
  static const String bodyFamily = 'Plex';
  static const String displayFamily = 'Bricolage';

  static ThemeData light({bool arabic = false}) =>
      _build(OstaColors.light, Brightness.light, arabic);
  static ThemeData dark({bool arabic = false}) =>
      _build(OstaColors.dark, Brightness.dark, arabic);

  /// Arabic is cursive: tracking must stay 0 or the joins break, and it
  /// needs a little more line height for marks.
  static TextTheme textTheme(OstaColors c, {bool arabic = false}) {
    final lh = arabic ? 1.12 : 1.0;
    const display = [
      FontVariation('wght', 700),
      FontVariation('opsz', 48),
      FontVariation('wdth', 100),
    ];
    TextStyle disp(double size, double height, {double tracking = -0.4}) =>
        TextStyle(
          fontFamily: displayFamily,
          fontFamilyFallback: const [bodyFamily],
          fontVariations: display,
          fontWeight: FontWeight.w700,
          fontSize: size,
          height: height * lh / size,
          letterSpacing: arabic ? 0 : tracking,
          color: c.ink,
        );
    TextStyle body(double size, double height, FontWeight w,
            {Color? color, double tracking = 0}) =>
        TextStyle(
          fontWeight: w,
          fontSize: size,
          height: height * lh / size,
          letterSpacing: arabic ? 0 : tracking,
          color: color ?? c.ink,
        );
    return TextTheme(
      displayLarge: disp(40, 46, tracking: -0.8),
      displayMedium: disp(34, 40, tracking: -0.6),
      displaySmall: disp(30, 36),
      headlineLarge: disp(28, 34),
      headlineMedium: disp(26, 32),
      headlineSmall: disp(22, 28, tracking: -0.2),
      titleLarge: body(20, 26, FontWeight.w600),
      titleMedium: body(17, 22, FontWeight.w600),
      titleSmall: body(15, 20, FontWeight.w600),
      bodyLarge: body(16, 24, FontWeight.w400),
      bodyMedium: body(15, 22, FontWeight.w400),
      bodySmall: body(13, 18, FontWeight.w400, color: c.inkMuted),
      labelLarge: body(15, 20, FontWeight.w600),
      labelMedium: body(13, 18, FontWeight.w500),
      labelSmall: body(12, 16, FontWeight.w500, tracking: 0.2),
    );
  }

  static ThemeData _build(OstaColors c, Brightness b, bool arabic) {
    final scheme = ColorScheme(
      brightness: b,
      primary: c.brand,
      onPrimary: c.onBrand,
      primaryContainer: c.brandSoft,
      onPrimaryContainer: c.ink,
      secondary: c.accent,
      onSecondary: c.ink,
      secondaryContainer: c.accentSoft,
      onSecondaryContainer: c.ink,
      error: c.danger,
      onError: c.surface,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerHighest: c.sunken,
      outline: c.line,
      outlineVariant: c.line,
      shadow: c.shadow,
      surfaceTint: Colors.transparent,
    );
    final text = textTheme(c, arabic: arabic);
    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      canvasColor: c.canvas,
      textTheme: text,
      extensions: [c],
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: c.ink.withValues(alpha: 0.04),
      focusColor: c.brand.withValues(alpha: 0.12),
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.brand,
        linearTrackColor: c.sunken,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.brand,
        selectionColor: c.brand.withValues(alpha: 0.25),
        selectionHandleColor: c.brand,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.ink,
        contentTextStyle: text.bodyMedium!.copyWith(color: c.canvas),
        actionTextColor: c.isDark ? c.brand : const Color(0xFF8FE0C3),
        shape: const RoundedRectangleBorder(borderRadius: Radii.mdAll),
        elevation: 0,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.surface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: c.surface,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: c.line,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg)),
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.iOS: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.macOS: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.linux: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.windows: SharedAxisPageTransitionsBuilder(),
          TargetPlatform.fuchsia: SharedAxisPageTransitionsBuilder(),
        },
      ),
    );
  }
}

/// Horizontal shared-axis transition: 24 dp slide + fade, mirrored in RTL,
/// instant when reduced motion is on.
class SharedAxisPageTransitionsBuilder extends PageTransitionsBuilder {
  const SharedAxisPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) {
      return FadeTransition(opacity: animation, child: child);
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dir = rtl ? -1.0 : 1.0;
    final inCurve =
        CurvedAnimation(parent: animation, curve: Motion.emphasized);
    final outCurve =
        CurvedAnimation(parent: secondaryAnimation, curve: Motion.emphasized);
    return AnimatedBuilder(
      animation: Listenable.merge([inCurve, outCurve]),
      child: child,
      builder: (context, child) {
        final inDx = (1 - inCurve.value) * 24 * dir;
        final outDx = -outCurve.value * 24 * dir;
        return Transform.translate(
          offset: Offset(inDx + outDx, 0),
          child: Opacity(
            opacity:
                (inCurve.value * (1 - outCurve.value * 0.6)).clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
    );
  }
}
