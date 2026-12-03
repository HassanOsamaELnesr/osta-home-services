import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/tokens.dart';

/// Scale-on-press wrapper with a light haptic. The base of every tappable
/// surface in Osta (no ink splashes).
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.scale = 0.97,
    this.semanticLabel,
    this.haptic = true,
    this.button = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;
  final String? semanticLabel;
  final bool haptic;
  final bool button;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool v) {
    if (widget.onTap == null) return;
    setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final reduced = Motion.reduced(context);
    return Semantics(
      button: widget.button && widget.onTap != null,
      label: widget.semanticLabel,
      enabled: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapUp: (_) => _set(false),
        onTapCancel: () => _set(false),
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              },
        child: AnimatedScale(
          scale: _down && !reduced ? widget.scale : 1,
          duration: _down ? Motion.press : Motion.release,
          curve: Motion.standard,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Bordered surface card. No Material elevation.
class OstaCard extends StatelessWidget {
  const OstaCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(Space.lg),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = Radii.mdAll,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final BorderRadius radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: radius,
        border: Border.all(color: borderColor ?? c.line),
      ),
      child: child,
    );
    if (onTap == null) return box;
    return Pressable(onTap: onTap, semanticLabel: semanticLabel, child: box);
  }
}

enum OstaButtonKind { primary, secondary, ghost, danger }

class OstaButton extends StatelessWidget {
  const OstaButton({
    super.key,
    required this.label,
    this.onPressed,
    this.kind = OstaButtonKind.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.dense = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final OstaButtonKind kind;
  final IconData? icon;
  final bool loading;
  final bool expand;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final enabled = onPressed != null && !loading;
    final (Color bg, Color fg, Color? border) = switch (kind) {
      OstaButtonKind.primary => (c.brand, c.onBrand, null),
      OstaButtonKind.secondary => (c.surface, c.ink, c.line),
      OstaButtonKind.ghost => (Colors.transparent, c.brand, null),
      OstaButtonKind.danger => (c.surface, c.danger, c.line),
    };
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        else ...[
          if (icon != null) ...[
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: Space.sm),
          ],
          Flexible(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: context.text.labelLarge!.copyWith(color: fg),
            ),
          ),
        ],
      ],
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? label : null,
      excludeSemantics: loading,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        button: false,
        child: AnimatedOpacity(
          opacity: enabled || loading ? 1 : 0.45,
          duration: Motion.short,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: dense ? 48 : 56),
            child: Container(
              alignment: Alignment.center,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: dense ? Space.lg : Space.xl,
                vertical: Space.sm,
              ),
              decoration: BoxDecoration(
                color: bg,
                borderRadius: Radii.pillAll,
                border: border == null ? null : Border.all(color: border),
                boxShadow:
                    kind == OstaButtonKind.primary && !c.isDark && enabled
                        ? [
                            BoxShadow(
                              color: c.brand.withValues(alpha: 0.22),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ]
                        : null,
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}

/// Square 48dp icon button with a semantic label.
class OstaIconButton extends StatelessWidget {
  const OstaIconButton({
    super.key,
    required this.icon,
    required this.label,
    this.onPressed,
    this.filled = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Tooltip(
      message: label,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: label,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: filled ? c.surface : Colors.transparent,
            shape: BoxShape.circle,
            border: filled ? Border.all(color: c.line) : null,
          ),
          child: Icon(icon, color: c.ink, size: 22),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: Space.md),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: context.text.titleMedium),
            ),
          ),
          if (action != null)
            Pressable(
              onTap: onAction,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  widthFactor: 1,
                  child: Text(
                    action!,
                    style: context.text.labelLarge!
                        .copyWith(color: context.osta.brand),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Selectable pill chip (filters, tags, days).
class OstaChip extends StatelessWidget {
  const OstaChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Semantics(
      selected: selected,
      button: true,
      child: Pressable(
        onTap: onTap,
        button: false,
        child: AnimatedContainer(
          duration: Motion.of(context, Motion.short),
          curve: Motion.standard,
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: Space.lg),
          decoration: BoxDecoration(
            color: selected ? c.ink : c.surface,
            borderRadius: Radii.pillAll,
            border: Border.all(color: selected ? c.ink : c.line),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: selected ? c.canvas : c.inkMuted),
                const SizedBox(width: Space.xs + 2),
              ],
              Text(
                label,
                style: context.text.labelMedium!.copyWith(
                  color: selected ? c.canvas : c.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small rounded badge (Verified, Top pro, Today).
class OstaBadge extends StatelessWidget {
  const OstaBadge({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 9, 3),
      decoration: BoxDecoration(color: background, borderRadius: Radii.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall!.copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

/// Text-field decoration in the Osta style.
InputDecoration ostaInput(
  BuildContext context, {
  required String label,
  String? hint,
  IconData? icon,
  Widget? suffix,
}) {
  final c = context.osta;
  OutlineInputBorder b(Color color, [double w = 1]) => OutlineInputBorder(
        borderRadius: Radii.smAll,
        borderSide: BorderSide(color: color, width: w),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    filled: true,
    fillColor: c.surface,
    prefixIcon: icon == null ? null : Icon(icon, color: c.inkMuted, size: 22),
    suffixIcon: suffix,
    labelStyle: context.text.bodyMedium!.copyWith(color: c.inkMuted),
    floatingLabelStyle: context.text.labelMedium!.copyWith(color: c.brand),
    hintStyle: context.text.bodyMedium!.copyWith(color: c.inkMuted),
    errorStyle: context.text.labelSmall!.copyWith(color: c.danger),
    contentPadding: const EdgeInsetsDirectional.symmetric(
        horizontal: Space.lg, vertical: 18),
    border: b(c.line),
    enabledBorder: b(c.line),
    focusedBorder: b(c.brand, 2),
    errorBorder: b(c.danger),
    focusedErrorBorder: b(c.danger, 2),
  );
}

/// The Osta mark + wordmark.
class OstaLogo extends StatelessWidget {
  const OstaLogo(
      {super.key,
      this.size = 40,
      this.showWordmark = true,
      this.label = 'Osta'});

  final double size;
  final bool showWordmark;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomPaint(
                size: Size.square(size), painter: const OstaMarkPainter()),
            if (showWordmark) ...[
              SizedBox(width: size * 0.28),
              Text(
                label,
                style: context.text.headlineSmall!.copyWith(
                  fontSize: size * 0.62,
                  height: 1,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Constrains content on tablets/desktop web so lines stay readable.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child, this.maxWidth = 760});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Paints the Osta mark (same geometry as assets/brand/logo.svg): a bottle-green
/// rounded square, a paper-coloured hex nut and the tangerine tool-tape strip.
class OstaMarkPainter extends CustomPainter {
  const OstaMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1024;
    final rrect =
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(232 * s));
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(
        Offset.zero & size, Paint()..color = const Color(0xFF0E5A47));
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = math.pi / 6 + i * math.pi / 3;
      final p = Offset(
          512 * s + math.cos(a) * 268 * s, 452 * s + math.sin(a) * 268 * s);
      if (i == 0) {
        hex.moveTo(p.dx, p.dy);
      } else {
        hex.lineTo(p.dx, p.dy);
      }
    }
    hex.close();
    canvas.drawPath(hex, Paint()..color = const Color(0xFFF5F1E8));
    canvas.drawCircle(Offset(512 * s, 452 * s), 112 * s,
        Paint()..color = const Color(0xFF0E5A47));
    canvas.drawRect(Rect.fromLTWH(0, 806 * s, size.width, 88 * s),
        Paint()..color = const Color(0xFFE8601C));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant OstaMarkPainter oldDelegate) => false;
}
