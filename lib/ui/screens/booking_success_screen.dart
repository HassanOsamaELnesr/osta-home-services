import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../widgets/primitives.dart';
import 'booking_detail_screen.dart';
import 'shell.dart';

class BookingSuccessScreen extends ConsumerStatefulWidget {
  const BookingSuccessScreen({super.key, required this.booking});

  final Booking booking;

  @override
  ConsumerState<BookingSuccessScreen> createState() =>
      _BookingSuccessScreenState();
}

class _BookingSuccessScreenState extends ConsumerState<BookingSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: Motion.long);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.reduced(context)) {
      _c.value = 1;
    } else if (_c.value == 0 && !_c.isAnimating) {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    final now = ref.watch(clockProvider)();
    final b = widget.booking;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 520,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(Space.gutter),
            child: Column(
              children: [
                const Spacer(),
                Semantics(
                  label: t.bookedTitle,
                  child: SizedBox.square(
                    dimension: 160,
                    child: AnimatedBuilder(
                      animation: _c,
                      builder: (context, _) => CustomPaint(
                        painter: _CheckPainter(
                          progress: _c.value,
                          ring: c.brandSoft,
                          fill: c.brand,
                          check: c.onBrand,
                          tape: c.accent,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: Space.xl),
                Text(t.bookedTitle,
                    textAlign: TextAlign.center,
                    style: context.text.displaySmall),
                const SizedBox(height: Space.md),
                Text(
                  t.bookedBody(b.localProName(t.ar), t.whenLine(b, now)),
                  textAlign: TextAlign.center,
                  style: context.text.bodyLarge!.copyWith(color: c.inkMuted),
                ),
                const Spacer(),
                OstaButton(
                  key: const Key('success.track'),
                  label: t.viewBooking,
                  icon: Icons.near_me_rounded,
                  onPressed: () {
                    ref.read(shellTabProvider.notifier).state = 1;
                    Navigator.of(context)
                        .pushReplacement(MaterialPageRoute<void>(
                      builder: (_) => BookingDetailScreen(bookingId: b.id),
                    ));
                  },
                ),
                const SizedBox(height: Space.md),
                OstaButton(
                  label: t.backHome,
                  kind: OstaButtonKind.secondary,
                  onPressed: () {
                    ref.read(shellTabProvider.notifier).state = 0;
                    Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.progress,
    required this.ring,
    required this.fill,
    required this.check,
    required this.tape,
  });

  final double progress;
  final Color ring;
  final Color fill;
  final Color check;
  final Color tape;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2;
    // Ring pulses outward once.
    final pulse = Curves.easeOut.transform((progress * 1.4).clamp(0.0, 1.0));
    canvas.drawCircle(center, r * (0.7 + 0.3 * pulse),
        Paint()..color = ring.withValues(alpha: 1 - 0.5 * pulse));
    // Hexagon badge pops in.
    final pop = Curves.elasticOut.transform((progress * 1.6).clamp(0.0, 1.0));
    final hr = r * 0.62 * pop;
    final hex = Path();
    for (var i = 0; i < 6; i++) {
      final a = math.pi / 6 + i * math.pi / 3;
      final p = center + Offset(math.cos(a) * hr, math.sin(a) * hr);
      if (i == 0) {
        hex.moveTo(p.dx, p.dy);
      } else {
        hex.lineTo(p.dx, p.dy);
      }
    }
    hex.close();
    canvas.drawPath(hex, Paint()..color = fill);
    // Tape strip under the badge.
    final tw = r * 0.9 * pop;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
            center: center + Offset(0, r * 0.78), width: tw, height: 8),
        const Radius.circular(4),
      ),
      Paint()..color = tape,
    );
    // Check draws in.
    final t = ((progress - 0.35) / 0.55).clamp(0.0, 1.0);
    if (t <= 0) return;
    final a = center + Offset(-r * 0.24, r * 0.02);
    final b = center + Offset(-r * 0.06, r * 0.2);
    final c = center + Offset(r * 0.26, -r * 0.18);
    final path = Path()..moveTo(a.dx, a.dy);
    final first = (t * 2).clamp(0.0, 1.0);
    final ab = Offset.lerp(a, b, first)!;
    path.lineTo(ab.dx, ab.dy);
    if (t > 0.5) {
      final bc = Offset.lerp(b, c, (t - 0.5) * 2)!;
      path.lineTo(bc.dx, bc.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = check
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckPainter old) =>
      old.progress != progress || old.fill != fill;
}
