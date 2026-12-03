import 'package:flutter/material.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../data/scheduling.dart';
import 'primitives.dart';

IconData categoryIcon(ServiceCategory c) => switch (c) {
      ServiceCategory.plumbing => Icons.plumbing_rounded,
      ServiceCategory.electrical => Icons.electrical_services_rounded,
      ServiceCategory.cleaning => Icons.cleaning_services_rounded,
      ServiceCategory.ac => Icons.ac_unit_rounded,
      ServiceCategory.carpentry => Icons.carpenter_rounded,
      ServiceCategory.painting => Icons.format_paint_rounded,
    };

class CategoryTile extends StatelessWidget {
  const CategoryTile({super.key, required this.category, required this.onTap});

  final ServiceCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    final tone = c.tones[category.index % 2];
    return OstaCard(
      onTap: onTap,
      semanticLabel: t.category(category),
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.md, Space.md, Space.md, Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration:
                BoxDecoration(color: tone.$1, borderRadius: Radii.smAll),
            child: Icon(categoryIcon(category), color: tone.$2, size: 24),
          ),
          const SizedBox(height: Space.md),
          Flexible(
            child: Text(
              t.category(category),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// Initials on a two-tone tile; no stock photography.
class ProAvatar extends StatelessWidget {
  const ProAvatar({super.key, required this.pro, this.size = 56, this.heroTag});

  final Pro pro;
  final double size;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final ar = L10n.of(context).ar;
    final seed = pro.id.codeUnits.fold<int>(0, (a, b) => a + b);
    final tone = c.tones[seed % c.tones.length];
    final tile = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.$1,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PositionedDirectional(
            bottom: size * 0.14,
            start: size * 0.22,
            end: size * 0.22,
            child: Container(
              height: size * 0.06,
              decoration: BoxDecoration(
                color: tone.$2.withValues(alpha: 0.25),
                borderRadius: Radii.pillAll,
              ),
            ),
          ),
          Center(
            child: Text(
              pro.initials(ar),
              style: context.text.titleLarge!.copyWith(
                color: tone.$2,
                fontSize: size * 0.36,
                height: 1,
              ),
            ),
          ),
        ],
      ),
    );
    final child = ExcludeSemantics(child: tile);
    if (heroTag == null) return child;
    return Hero(tag: heroTag!, child: child);
  }
}

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 16});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Semantics(
      label: L10n.of(context).ratedOutOf(rating),
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                rating >= i - 0.25
                    ? Icons.star_rounded
                    : rating >= i - 0.75
                        ? Icons.star_half_rounded
                        : Icons.star_outline_rounded,
                size: size,
                color: c.accent,
              ),
          ],
        ),
      ),
    );
  }
}

/// Compact "★ 4.9 (312)" line.
class RatingLine extends StatelessWidget {
  const RatingLine({super.key, required this.pro});

  final Pro pro;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    return Semantics(
      label: '${t.ratedOutOf(pro.rating)}, ${t.reviews(pro.reviewCount)}',
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.star_rounded, size: 17, color: c.accent),
              const SizedBox(width: 3),
              Text(pro.rating.toStringAsFixed(1),
                  style: context.text.labelLarge),
              const SizedBox(width: 4),
              Text('(${pro.reviewCount})', style: context.text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class ProTile extends StatelessWidget {
  const ProTile({super.key, required this.pro, required this.onTap});

  final Pro pro;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    return OstaCard(
      onTap: onTap,
      semanticLabel: '${pro.localName(t.ar)}, ${t.category(pro.category)}',
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProAvatar(pro: pro, heroTag: 'pro-${pro.id}'),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        pro.localName(t.ar),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleMedium,
                      ),
                    ),
                    if (pro.verified) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.verified_rounded,
                          size: 18, color: c.brand, semanticLabel: t.verified),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${t.category(pro.category)} · ${pro.localArea(t.ar)} · ${t.km(pro.distanceKm)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
                const SizedBox(height: Space.sm),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    RatingLine(pro: pro),
                    if (pro.topPro)
                      OstaBadge(
                        label: t.topPro,
                        icon: Icons.workspace_premium_rounded,
                        background: c.accentSoft,
                        foreground: c.accentInk,
                      ),
                    if (pro.availableToday)
                      OstaBadge(
                        label: t.availableToday,
                        icon: Icons.bolt_rounded,
                        background: c.brandSoft,
                        foreground: c.isDark ? c.brand : c.brand,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                t.fromPrice(pro.startingPrice),
                style: context.text.labelMedium!.copyWith(color: c.inkMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color statusColor(OstaColors c, BookingStatus s) => switch (s) {
      BookingStatus.requested => c.warning,
      BookingStatus.confirmed => c.brand,
      BookingStatus.onTheWay => c.accentInk,
      BookingStatus.inProgress => c.accentInk,
      BookingStatus.completed => c.success,
      BookingStatus.cancelled => c.inkMuted,
    };

class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final color = statusColor(c, status);
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 10, 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: c.isDark ? 0.16 : 0.10),
        borderRadius: Radii.pillAll,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Dot(
              color: color,
              live: status.isActive && status != BookingStatus.requested),
          const SizedBox(width: 6),
          Text(
            L10n.of(context).status(status),
            style: context.text.labelSmall!.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatefulWidget {
  const _Dot({required this.color, this.live = false});

  final Color color;
  final bool live;

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Dot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.live && !Motion.reduced(context)) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
      _c.value = 0;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.45).animate(_c),
      child: Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    );
  }
}

/// Five-step visit timeline.
class StatusTimeline extends StatelessWidget {
  const StatusTimeline({super.key, required this.status});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    const steps = [
      BookingStatus.requested,
      BookingStatus.confirmed,
      BookingStatus.onTheWay,
      BookingStatus.inProgress,
      BookingStatus.completed,
    ];
    const icons = [
      Icons.receipt_long_rounded,
      Icons.task_alt_rounded,
      Icons.near_me_rounded,
      Icons.handyman_rounded,
      Icons.verified_rounded,
    ];
    final current = status.step;
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          Semantics(
            label:
                '${t.status(steps[i])}${i < current ? ', done' : i == current ? ', current' : ''}',
            child: ExcludeSemantics(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 40,
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: Motion.of(context, Motion.medium),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: i < current
                                  ? c.brand
                                  : i == current
                                      ? c.accent
                                      : c.sunken,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              i < current ? Icons.check_rounded : icons[i],
                              size: 18,
                              color: i < current
                                  ? c.onBrand
                                  : i == current
                                      ? (c.isDark ? c.canvas : c.ink)
                                      : c.inkMuted,
                            ),
                          ),
                          if (i < steps.length - 1)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                color: i < current ? c.brand : c.line,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(
                            top: 6, bottom: Space.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.status(steps[i]),
                              style: context.text.titleSmall!.copyWith(
                                color: i <= current ? c.ink : c.inkMuted,
                              ),
                            ),
                            if (i == current) ...[
                              const SizedBox(height: 2),
                              Text(t.statusDetail(steps[i]),
                                  style: context.text.bodySmall),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class BookingCard extends StatelessWidget {
  const BookingCard({
    super.key,
    required this.booking,
    required this.now,
    required this.onTap,
    this.highlight = false,
  });

  final Booking booking;
  final DateTime now;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    final tone = c.tones[booking.category.index % 2];
    return OstaCard(
      onTap: onTap,
      semanticLabel:
          '${booking.localService(t.ar)}, ${booking.localProName(t.ar)}, ${t.status(booking.status)}',
      borderColor: highlight ? c.brand.withValues(alpha: 0.5) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration:
                    BoxDecoration(color: tone.$1, borderRadius: Radii.smAll),
                child: Icon(categoryIcon(booking.category), color: tone.$2),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.localService(t.ar),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      booking.localProName(t.ar),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              StatusPill(status: booking.status),
            ],
          ),
          const SizedBox(height: Space.md),
          const Divider(),
          const SizedBox(height: Space.md),
          Row(
            children: [
              Icon(Icons.schedule_rounded, size: 18, color: c.inkMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  t.whenLine(booking, now),
                  style: context.text.labelMedium,
                ),
              ),
              Text(
                t.money(booking.estimate),
                style: context.text.labelLarge,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Horizontal strip of the next 14 days.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.days,
    required this.selected,
    required this.onSelect,
    required this.now,
  });

  final List<DateTime> days;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding:
            const EdgeInsetsDirectional.symmetric(horizontal: Space.gutter),
        itemCount: days.length,
        separatorBuilder: (_, __) => const SizedBox(width: Space.sm),
        itemBuilder: (context, i) {
          final d = days[i];
          final sel = dateOnly(d) == dateOnly(selected);
          final label = i == 0 ? t.today : t.weekdayShort(d);
          return Semantics(
            selected: sel,
            button: true,
            label: t.relativeDay(d, now),
            child: ExcludeSemantics(
              child: Pressable(
                onTap: () => onSelect(d),
                button: false,
                child: AnimatedContainer(
                  duration: Motion.of(context, Motion.short),
                  width: 64,
                  decoration: BoxDecoration(
                    color: sel ? c.brand : c.surface,
                    borderRadius: Radii.mdAll,
                    border: Border.all(color: sel ? c.brand : c.line),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.fade,
                        softWrap: false,
                        style: context.text.labelSmall!.copyWith(
                          color: sel ? c.onBrand : c.inkMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${d.day}',
                        style: context.text.headlineSmall!.copyWith(
                          color: sel ? c.onBrand : c.ink,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Two-hour arrival windows.
class SlotGrid extends StatelessWidget {
  const SlotGrid({
    super.key,
    required this.slots,
    required this.isAvailable,
    required this.selected,
    required this.onSelect,
  });

  final List<String> slots;
  final bool Function(String slot) isAvailable;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    return LayoutBuilder(builder: (context, box) {
      final cols = box.maxWidth > 520 ? 3 : 2;
      final w = (box.maxWidth - Space.sm * (cols - 1)) / cols;
      return Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final s in slots)
            Builder(builder: (context) {
              final ok = isAvailable(s);
              final sel = s == selected;
              return SizedBox(
                width: w,
                child: Semantics(
                  button: true,
                  selected: sel,
                  enabled: ok,
                  label:
                      ok ? t.slotRange(s) : '${t.slotRange(s)}, ${t.slotTaken}',
                  child: ExcludeSemantics(
                    child: Pressable(
                      onTap: ok ? () => onSelect(s) : null,
                      button: false,
                      child: AnimatedContainer(
                        duration: Motion.of(context, Motion.short),
                        constraints: const BoxConstraints(minHeight: 52),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: sel
                              ? c.brandSoft
                              : ok
                                  ? c.surface
                                  : c.sunken,
                          borderRadius: Radii.smAll,
                          border: Border.all(
                            color: sel ? c.brand : c.line,
                            width: sel ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          ok ? t.slotRange(s) : t.slotTaken,
                          style: context.text.labelLarge!.copyWith(
                            color: ok ? c.ink : c.inkMuted,
                            decoration: ok ? null : TextDecoration.lineThrough,
                            fontWeight: sel ? FontWeight.w700 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      );
    });
  }
}
