import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import 'primitives.dart';

/// Shimmer sweep that follows reading direction. Static under reduced motion.
class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _c,
          child: widget.child,
          builder: (context, child) {
            final t = rtl ? 1 - _c.value : _c.value;
            return ShaderMask(
              blendMode: BlendMode.srcATop,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment(-1 + 3 * t - 1, 0),
                end: Alignment(-1 + 3 * t, 0),
                colors: [
                  c.sunken,
                  c.isDark ? c.line : c.canvas,
                  c.sunken,
                ],
              ).createShader(rect),
              child: child,
            );
          },
        ),
      ),
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = Radii.smAll,
  });

  final double? width;
  final double height;
  final BorderRadius radius;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration:
            BoxDecoration(color: context.osta.sunken, borderRadius: radius),
      );
}

/// Skeleton matching the pro card layout.
class ProCardSkeleton extends StatelessWidget {
  const ProCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return OstaCard(
      child: Row(
        children: [
          const SkeletonBox(width: 56, height: 56, radius: Radii.mdAll),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SkeletonBox(width: 140, height: 14),
                const SizedBox(height: Space.sm),
                SkeletonBox(
                    width: MediaQuery.sizeOf(context).width * .3, height: 12),
                const SizedBox(height: Space.sm),
                const SkeletonBox(width: 90, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 4});

  final int count;

  @override
  Widget build(BuildContext context) => Shimmer(
        child: Column(
          children: [
            for (var i = 0; i < count; i++) ...[
              const ProCardSkeleton(),
              const SizedBox(height: Space.md),
            ],
          ],
        ),
      );
}

/// Friendly empty state with an illustration built from brand shapes.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
          horizontal: Space.xl, vertical: Space.xxl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 112,
            height: 112,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: c.brandSoft,
                    borderRadius: BorderRadius.circular(36),
                  ),
                ),
                PositionedDirectional(
                  bottom: 14,
                  start: 18,
                  end: 18,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.accent,
                      borderRadius: Radii.pillAll,
                    ),
                  ),
                ),
                Icon(icon, size: 44, color: c.brand),
              ],
            ),
          ),
          const SizedBox(height: Space.xl),
          Text(title,
              textAlign: TextAlign.center, style: context.text.titleLarge),
          const SizedBox(height: Space.sm),
          Text(
            body,
            textAlign: TextAlign.center,
            style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
          ),
          if (action != null) ...[
            const SizedBox(height: Space.xl),
            OstaButton(
              label: action!,
              onPressed: onAction,
              expand: false,
              kind: OstaButtonKind.secondary,
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return EmptyState(
      icon: Icons.wifi_off_rounded,
      title: t.errorTitle,
      body: t.errorBody,
      action: t.retry,
      onAction: onRetry,
    );
  }
}

/// Fade + 12dp rise, delayed by [index] × 40 ms. Used for list stagger.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Motion.medium);
  late final Animation<double> _a =
      CurvedAnimation(parent: _c, curve: Motion.standard);
  bool _started = false;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else {
      _timer = Timer(
        Duration(milliseconds: 40 * widget.index.clamp(0, 10)),
        () {
          if (mounted) _c.forward();
        },
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _a.value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - _a.value)),
          child: child,
        ),
      ),
    );
  }
}
