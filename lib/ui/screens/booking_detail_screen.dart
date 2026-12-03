import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../widgets/domain.dart';
import '../widgets/feedback.dart';
import '../widgets/primitives.dart';
import 'booking_screen.dart';
import 'common.dart';

class BookingDetailScreen extends ConsumerWidget {
  const BookingDetailScreen({super.key, required this.bookingId});

  final String bookingId;

  Future<void> _cancel(BuildContext context, WidgetRef ref, Booking b) async {
    final t = L10n.of(context);
    final ok = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => _ConfirmSheet(
        title: t.cancelConfirmTitle,
        body: t.cancelConfirmBody,
        confirm: t.yesCancel,
        dismiss: t.keepIt,
      ),
    );
    if (ok != true || !context.mounted) return;
    final repo = ref.read(repositoryProvider);
    try {
      await repo.cancelBooking(b.id);
      HapticFeedback.mediumImpact();
      if (context.mounted)
        showOstaSnack(context, t.cancelled, icon: Icons.check_rounded);
    } catch (_) {
      if (context.mounted) showOstaSnack(context, t.authError('unknown'));
    }
  }

  Future<void> _rate(BuildContext context, WidgetRef ref, Booking b) async {
    final t = L10n.of(context);
    final user = ref.read(currentUserProvider);
    final result = await showModalBottomSheet<(int, List<String>, String)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RateSheet(proName: b.localProName(t.ar)),
    );
    if (result == null || !context.mounted) return;
    final repo = ref.read(repositoryProvider);
    try {
      await repo.rateBooking(
        b.id,
        rating: result.$1,
        tags: result.$2,
        comment: result.$3,
        author: user?.name ?? 'Osta user',
      );
      HapticFeedback.mediumImpact();
      if (!context.mounted) return;
      ref.invalidate(reviewsProvider(b.proId));
      showOstaSnack(context, t.thanksRating, icon: Icons.favorite_rounded);
    } catch (_) {
      if (context.mounted) showOstaSnack(context, t.authError('unknown'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final c = context.osta;
    final now = ref.watch(clockProvider)();
    final b = ref.watch(bookingProvider(bookingId));
    final loading = ref.watch(bookingsProvider).isLoading;

    if (b == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenHeader(title: t.bookingDetails),
              Expanded(
                child: loading
                    ? const Padding(
                        padding: EdgeInsetsDirectional.all(Space.gutter),
                        child: SkeletonList(count: 2),
                      )
                    : Center(
                        child: ErrorState(
                            onRetry: () => ref.invalidate(bookingsProvider))),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            children: [
              ScreenHeader(title: t.bookingDetails),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      Space.gutter, Space.sm, Space.gutter, Space.xxl),
                  children: [
                    // Hero status block.
                    AnimatedSwitcher(
                      duration: Motion.of(context, Motion.medium),
                      child: Container(
                        key: ValueKey(b.status),
                        padding: const EdgeInsetsDirectional.all(Space.lg),
                        decoration: BoxDecoration(
                          color: statusColor(c, b.status)
                              .withValues(alpha: c.isDark ? 0.14 : 0.08),
                          borderRadius: Radii.lgAll,
                        ),
                        child: Semantics(
                          liveRegion: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StatusPill(status: b.status),
                              const SizedBox(height: Space.md),
                              Text(t.statusDetail(b.status),
                                  style: context.text.headlineSmall),
                              const SizedBox(height: Space.xs),
                              Text(t.whenLine(b, now),
                                  style: context.text.bodyMedium!
                                      .copyWith(color: c.inkMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (b.status != BookingStatus.cancelled) ...[
                      const SizedBox(height: Space.xl),
                      StatusTimeline(status: b.status),
                    ],
                    const SizedBox(height: Space.lg),
                    OstaCard(
                      child: Column(
                        children: [
                          _Row(
                              icon: categoryIcon(b.category),
                              label: t.service,
                              value: b.localService(t.ar)),
                          _Row(
                              icon: Icons.person_rounded,
                              label: t.ar ? 'الأسطى' : 'Osta',
                              value: b.localProName(t.ar)),
                          _Row(
                              icon: Icons.schedule_rounded,
                              label: t.when,
                              value: t.whenLine(b, now)),
                          _Row(
                              icon: Icons.location_on_rounded,
                              label: t.where,
                              value: b.address),
                          if (b.notes.isNotEmpty)
                            _Row(
                                icon: Icons.edit_note_rounded,
                                label: t.notes,
                                value: b.notes),
                          _Row(
                            icon: Icons.receipt_long_rounded,
                            label: t.total,
                            value: t.money(b.estimate),
                            last: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    if (b.canRate)
                      OstaButton(
                        key: const Key('detail.rate'),
                        label: t.rateVisit,
                        icon: Icons.star_rounded,
                        onPressed: () => _rate(context, ref, b),
                      ),
                    if (b.rating != null)
                      OstaCard(
                        color: c.accentSoft,
                        borderColor: Colors.transparent,
                        child: Row(
                          children: [
                            RatingStars(rating: b.rating!.toDouble(), size: 20),
                            const SizedBox(width: Space.md),
                            Text(t.youRated(b.rating!),
                                style: context.text.titleSmall),
                          ],
                        ),
                      ),
                    if (!b.status.isActive) ...[
                      const SizedBox(height: Space.md),
                      OstaButton(
                        label: t.bookAgain,
                        icon: Icons.refresh_rounded,
                        kind: OstaButtonKind.secondary,
                        onPressed: () async {
                          final pro =
                              await ref.read(proProvider(b.proId).future);
                          if (pro != null && context.mounted) {
                            await pushScreen<void>(
                                context, BookingScreen(pro: pro));
                          }
                        },
                      ),
                    ],
                    if (b.canCancel)
                      OstaButton(
                        key: const Key('detail.cancel'),
                        label: t.cancelBooking,
                        kind: OstaButtonKind.danger,
                        onPressed: () => _cancel(context, ref, b),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
      {required this.icon,
      required this.label,
      required this.value,
      this.last = false});

  final IconData icon;
  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: last ? 0 : Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: c.inkMuted),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: context.text.bodySmall),
                Text(value, style: context.text.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.body,
    required this.confirm,
    required this.dismiss,
  });

  final String title;
  final String body;
  final String confirm;
  final String dismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
            Space.gutter, 0, Space.gutter, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: context.text.titleLarge),
            const SizedBox(height: Space.sm),
            Text(body,
                style: context.text.bodyMedium!.copyWith(color: c.inkMuted)),
            const SizedBox(height: Space.xl),
            OstaButton(
              key: const Key('sheet.confirm'),
              label: confirm,
              kind: OstaButtonKind.danger,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: Space.sm),
            OstaButton(
              label: dismiss,
              kind: OstaButtonKind.ghost,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// Stars (48dp targets) + quick tags + optional comment.
class RateSheet extends StatefulWidget {
  const RateSheet({super.key, required this.proName});

  final String proName;

  @override
  State<RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<RateSheet> {
  int _rating = 0;
  final _tags = <String>{};
  final _comment = TextEditingController();

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(Space.gutter, 0, Space.gutter,
          MediaQuery.viewInsetsOf(context).bottom + Space.xl),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.rateHow(widget.proName), style: context.text.titleLarge),
            const SizedBox(height: Space.lg),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 5; i++)
                  Semantics(
                    button: true,
                    selected: _rating >= i,
                    label: '$i / 5',
                    child: ExcludeSemantics(
                      child: Pressable(
                        key: Key('rate.star$i'),
                        onTap: () => setState(() => _rating = i),
                        scale: 0.85,
                        button: false,
                        child: SizedBox.square(
                          dimension: 56,
                          child: AnimatedScale(
                            scale: _rating >= i ? 1.08 : 1,
                            duration: Motion.of(context, Motion.short),
                            child: Icon(
                              _rating >= i
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 44,
                              color: _rating >= i ? c.accent : c.line,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Space.lg),
            Text(t.rateTagsTitle, style: context.text.titleSmall),
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final tag in t.rateTags)
                  OstaChip(
                    label: t.tagLabel(tag),
                    selected: _tags.contains(tag),
                    onTap: () => setState(() {
                      if (!_tags.remove(tag)) _tags.add(tag);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: Space.lg),
            TextField(
              controller: _comment,
              minLines: 2,
              maxLines: 4,
              decoration: ostaInput(context, label: t.commentHint),
            ),
            const SizedBox(height: Space.xl),
            OstaButton(
              key: const Key('rate.submit'),
              label: t.submitRating,
              onPressed: _rating == 0
                  ? null
                  : () => Navigator.of(context)
                      .pop((_rating, _tags.toList(), _comment.text.trim())),
            ),
          ],
        ),
      ),
    );
  }
}
