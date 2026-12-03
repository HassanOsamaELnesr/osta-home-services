import 'package:flutter/material.dart';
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

class ProScreen extends ConsumerWidget {
  const ProScreen({super.key, required this.proId, this.initial});

  final String proId;

  /// Shown immediately (from the list) while the full profile loads.
  final Pro? initial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(proProvider(proId));
    final pro = async.valueOrNull ?? initial;
    final t = L10n.of(context);
    if (pro == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const ScreenHeader(),
              Expanded(
                child: async.hasError
                    ? Center(
                        child: ErrorState(
                            onRetry: () => ref.invalidate(proProvider(proId))))
                    : const Padding(
                        padding: EdgeInsetsDirectional.all(Space.gutter),
                        child: SkeletonList(count: 3),
                      ),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ContentWidth(
          child: Column(
            children: [
              const ScreenHeader(),
              Expanded(child: _Body(pro: pro)),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _BookBar(
        label: t.book,
        price: t.fromPrice(pro.startingPrice),
        onBook: () => pushScreen<void>(context, BookingScreen(pro: pro)),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.pro});

  final Pro pro;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final c = context.osta;
    final reviews = ref.watch(reviewsProvider(pro.id));
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.gutter, Space.sm, Space.gutter, Space.xxl),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            ProAvatar(pro: pro, size: 88, heroTag: 'pro-${pro.id}'),
            const SizedBox(width: Space.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(pro.localName(t.ar),
                        style: context.text.headlineMedium),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${t.category(pro.category)} · ${pro.localArea(t.ar)}',
                    style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
                  ),
                  const SizedBox(height: Space.sm),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    children: [
                      if (pro.verified)
                        OstaBadge(
                          label: t.verified,
                          icon: Icons.verified_rounded,
                          background: c.brandSoft,
                          foreground: c.brand,
                        ),
                      if (pro.topPro)
                        OstaBadge(
                          label: t.topPro,
                          icon: Icons.workspace_premium_rounded,
                          background: c.accentSoft,
                          foreground: c.accentInk,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.xl),
        _Stats(pro: pro),
        const SizedBox(height: Space.section),
        SectionHeader(t.about),
        Text(pro.localBio(t.ar), style: context.text.bodyLarge),
        const SizedBox(height: Space.section),
        SectionHeader(t.servicesAndPrices),
        OstaCard(
          padding: EdgeInsetsDirectional.zero,
          child: Column(
            children: [
              for (var i = 0; i < pro.services.length; i++) ...[
                if (i > 0) const Divider(),
                Pressable(
                  scale: 0.99,
                  semanticLabel:
                      '${pro.services[i].localTitle(t.ar)}, ${t.fromPrice(pro.services[i].fromPrice)}',
                  onTap: () => pushScreen<void>(context,
                      BookingScreen(pro: pro, initialService: pro.services[i])),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                        Space.lg, Space.md, Space.md, Space.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pro.services[i].localTitle(t.ar),
                                  style: context.text.titleSmall),
                              const SizedBox(height: 2),
                              Text(t.durationLabel(pro.services[i].durationMin),
                                  style: context.text.bodySmall),
                            ],
                          ),
                        ),
                        Text(t.fromPrice(pro.services[i].fromPrice),
                            style: context.text.labelLarge),
                        const SizedBox(width: Space.xs),
                        Icon(Icons.chevron_right_rounded, color: c.inkMuted),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: Space.section),
        SectionHeader(t.whatNeighboursSay),
        reviews.when(
          loading: () => const Shimmer(
            child: Column(children: [
              SkeletonBox(height: 96, radius: Radii.mdAll),
              SizedBox(height: Space.md),
              SkeletonBox(height: 96, radius: Radii.mdAll),
            ]),
          ),
          error: (_, __) => ErrorState(
              onRetry: () => ref.invalidate(reviewsProvider(pro.id))),
          data: (list) => Column(
            children: [
              for (var i = 0; i < list.length; i++) ...[
                FadeSlideIn(index: i, child: _ReviewCard(review: list[i])),
                const SizedBox(height: Space.md),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.pro});

  final Pro pro;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    Widget cell(String value, String label, {IconData? icon}) => Expanded(
          child: Semantics(
            label: '$value $label',
            child: ExcludeSemantics(
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[
                          Icon(icon, size: 18, color: c.accent),
                          const SizedBox(width: 2),
                        ],
                        Text(value, style: context.text.titleLarge),
                      ],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: context.text.bodySmall),
                ],
              ),
            ),
          ),
        );
    Widget sep() => Container(width: 1, height: 36, color: c.line);
    return OstaCard(
      padding: const EdgeInsetsDirectional.symmetric(
          vertical: Space.lg, horizontal: Space.sm),
      child: Row(
        children: [
          cell(pro.rating.toStringAsFixed(1), t.reviews(pro.reviewCount),
              icon: Icons.star_rounded),
          sep(),
          cell('${pro.jobsDone}', t.jobsShort),
          sep(),
          cell('${pro.yearsExperience}', t.yearsShort),
          sep(),
          cell(t.minutes(pro.responseMinutes), t.replyShort),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    return OstaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: c.sunken,
                child: Text(review.author.characters.first,
                    style: context.text.labelLarge),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                  child: Text(review.author, style: context.text.titleSmall)),
              RatingStars(rating: review.rating.toDouble(), size: 15),
            ],
          ),
          if (review.comment.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            Text(review.comment, style: context.text.bodyMedium),
          ],
          if (review.tags.isNotEmpty) ...[
            const SizedBox(height: Space.sm),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final tag in review.tags)
                  OstaBadge(
                    label: t.tagLabel(tag),
                    background: c.sunken,
                    foreground: c.ink,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _BookBar extends StatelessWidget {
  const _BookBar(
      {required this.label, required this.price, required this.onBook});

  final String label;
  final String price;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: ContentWidth(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
                Space.gutter, Space.md, Space.gutter, Space.md),
            child: Row(
              children: [
                Expanded(
                  child: Text(price, style: context.text.titleMedium),
                ),
                OstaButton(
                  key: const Key('pro.book'),
                  label: label,
                  icon: Icons.calendar_month_rounded,
                  expand: false,
                  onPressed: onBook,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
