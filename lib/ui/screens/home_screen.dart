import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../widgets/domain.dart';
import '../widgets/feedback.dart';
import '../widgets/primitives.dart';
import 'booking_detail_screen.dart';
import 'common.dart';
import 'pro_screen.dart';
import 'pros_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final c = context.osta;
    final now = ref.watch(clockProvider)();
    final user = ref.watch(currentUserProvider);
    final pros = ref.watch(prosProvider(null));
    final bookings =
        ref.watch(bookingsProvider).valueOrNull ?? const <Booking>[];
    final active = bookings.where((b) => b.status.isActive).toList()
      ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 700 ? 6 : 3;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        color: c.brand,
        backgroundColor: c.surface,
        onRefresh: () async {
          ref.invalidate(prosProvider(null));
          await ref.read(prosProvider(null).future);
        },
        child: ContentWidth(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics()),
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.gutter, Space.lg, Space.gutter, 0),
                sliver: SliverList.list(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                t.greeting(user?.firstName ?? '', now.hour),
                                style: context.text.bodyMedium!
                                    .copyWith(color: c.inkMuted),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(Icons.location_on_rounded,
                                      size: 18, color: c.accent),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      t.ar
                                          ? 'مدينة نصر، القاهرة'
                                          : 'Nasr City, Cairo',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: context.text.titleSmall,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        OstaLogo(
                            size: 40, showWordmark: false, label: t.appName),
                      ],
                    ),
                    const SizedBox(height: Space.xl),
                    Semantics(
                      header: true,
                      child: Text(t.homeQuestion,
                          style: context.text.displaySmall),
                    ),
                    const SizedBox(height: Space.lg),
                    _SearchBar(
                      hint: t.searchHint,
                      onTap: () => pushScreen<void>(context,
                          const ProsScreen(category: null, searchFirst: true)),
                    ),
                    if (active.isNotEmpty) ...[
                      const SizedBox(height: Space.section),
                      SectionHeader(t.upcomingVisit),
                      FadeSlideIn(
                        child: BookingCard(
                          booking: active.first,
                          now: now,
                          highlight: true,
                          onTap: () => pushScreen<void>(context,
                              BookingDetailScreen(bookingId: active.first.id)),
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.section),
                    SectionHeader(t.services),
                  ],
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: Space.gutter),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: Space.md,
                    crossAxisSpacing: Space.md,
                    // Icon + padding + two lines of title, scaled with text size.
                    mainAxisExtent: 84 +
                        2 *
                            MediaQuery.textScalerOf(context)
                                .scale(t.ar ? 24 : 21),
                  ),
                  delegate: SliverChildListDelegate([
                    for (final cat in ServiceCategory.values)
                      FadeSlideIn(
                        index: cat.index,
                        child: CategoryTile(
                          category: cat,
                          onTap: () => pushScreen<void>(
                              context, ProsScreen(category: cat)),
                        ),
                      ),
                  ]),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.gutter, Space.xl, Space.gutter, 0),
                sliver: SliverToBoxAdapter(
                    child: _GuaranteeBanner(text: t.guarantee)),
              ),
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.gutter, Space.section, Space.gutter, Space.xxl),
                sliver: SliverList.list(
                  children: [
                    SectionHeader(
                      t.topPros,
                      action: t.seeAll,
                      onAction: () => pushScreen<void>(
                          context, const ProsScreen(category: null)),
                    ),
                    pros.when(
                      loading: () => const SkeletonList(count: 3),
                      error: (_, __) => ErrorState(
                          onRetry: () => ref.invalidate(prosProvider(null))),
                      data: (list) {
                        final top =
                            list.where((p) => p.topPro).take(4).toList();
                        return Column(
                          children: [
                            for (var i = 0; i < top.length; i++) ...[
                              FadeSlideIn(
                                index: i,
                                child: ProTile(
                                  pro: top[i],
                                  onTap: () => pushScreen<void>(
                                      context,
                                      ProScreen(
                                          proId: top[i].id, initial: top[i])),
                                ),
                              ),
                              const SizedBox(height: Space.md),
                            ],
                          ],
                        );
                      },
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

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.hint, required this.onTap});

  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Semantics(
      textField: true,
      button: true,
      label: hint,
      child: ExcludeSemantics(
        child: Pressable(
          onTap: onTap,
          scale: 0.99,
          button: false,
          child: Container(
            height: 56,
            padding:
                const EdgeInsetsDirectional.symmetric(horizontal: Space.lg),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: Radii.pillAll,
              border: Border.all(color: c.line),
              boxShadow: [
                BoxShadow(
                    color: c.shadow,
                    blurRadius: 24,
                    offset: const Offset(0, 8)),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: c.ink),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Text(
                    hint,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium!.copyWith(color: c.inkMuted),
                  ),
                ),
                Container(
                  width: 36,
                  height: 36,
                  decoration:
                      BoxDecoration(color: c.ink, shape: BoxShape.circle),
                  child: Icon(Icons.tune_rounded, size: 18, color: c.canvas),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuaranteeBanner extends StatelessWidget {
  const _GuaranteeBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return ClipRRect(
      borderRadius: Radii.mdAll,
      child: Container(
        color: c.isDark ? c.brandSoft : c.brand,
        child: Stack(
          children: [
            PositionedDirectional(
              end: -18,
              top: -18,
              child: Transform.rotate(
                angle: 0.5,
                child: Icon(Icons.hexagon_outlined,
                    size: 120,
                    color: (c.isDark ? c.brand : c.onBrand)
                        .withValues(alpha: 0.10)),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                      Space.lg, Space.lg, Space.xxxl, Space.lg),
                  child: Row(
                    children: [
                      Icon(Icons.verified_user_rounded,
                          color: c.isDark ? c.brand : c.onBrand),
                      const SizedBox(width: Space.md),
                      Expanded(
                        child: Text(
                          text,
                          style: context.text.titleSmall!.copyWith(
                            color: c.isDark ? c.ink : c.onBrand,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 6, color: c.accent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
