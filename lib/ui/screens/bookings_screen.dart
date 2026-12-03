import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../state/providers.dart';
import '../widgets/domain.dart';
import '../widgets/feedback.dart';
import '../widgets/primitives.dart';
import 'booking_detail_screen.dart';
import 'common.dart';
import 'shell.dart';

class BookingsScreen extends ConsumerStatefulWidget {
  const BookingsScreen({super.key});

  @override
  ConsumerState<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends ConsumerState<BookingsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    final now = ref.watch(clockProvider)();
    final async = ref.watch(bookingsProvider);

    return SafeArea(
      bottom: false,
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  Space.gutter, Space.lg, Space.gutter, Space.lg),
              child: Semantics(
                header: true,
                child: Text(t.tabBookings, style: context.text.displaySmall),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: Space.gutter),
              child: _Segmented(
                labels: [t.upcoming, t.past],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            const SizedBox(height: Space.lg),
            Expanded(
              child: async.when(
                loading: () => const SingleChildScrollView(
                  padding:
                      EdgeInsetsDirectional.symmetric(horizontal: Space.gutter),
                  child: SkeletonList(count: 3),
                ),
                error: (_, __) => Center(
                    child: ErrorState(
                        onRetry: () => ref.invalidate(bookingsProvider))),
                data: (all) {
                  final upcoming = all.where((b) => b.status.isActive).toList()
                    ..sort((a, b) => a.startsAt.compareTo(b.startsAt));
                  final past = all.where((b) => !b.status.isActive).toList();
                  final list = _tab == 0 ? upcoming : past;
                  if (list.isEmpty) {
                    return SingleChildScrollView(
                      child: _tab == 0
                          ? EmptyState(
                              icon: Icons.event_available_rounded,
                              title: t.noUpcomingTitle,
                              body: t.noUpcomingBody,
                              action: t.findPro,
                              onAction: () =>
                                  ref.read(shellTabProvider.notifier).state = 0,
                            )
                          : EmptyState(
                              icon: Icons.history_rounded,
                              title: t.noPastTitle,
                              body: t.noPastBody,
                            ),
                    );
                  }
                  return RefreshIndicator(
                    color: c.brand,
                    onRefresh: () async => ref.invalidate(bookingsProvider),
                    child: ListView.separated(
                      key: PageStorageKey('bookings-$_tab'),
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          Space.gutter, 0, Space.gutter, Space.xxl),
                      itemCount: list.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: Space.md),
                      itemBuilder: (context, i) => FadeSlideIn(
                        index: i,
                        child: BookingCard(
                          booking: list[i],
                          now: now,
                          onTap: () => pushScreen<void>(context,
                              BookingDetailScreen(bookingId: list[i].id)),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented(
      {required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Container(
      height: 52,
      padding: const EdgeInsetsDirectional.all(4),
      decoration: BoxDecoration(color: c.sunken, borderRadius: Radii.pillAll),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / labels.length;
        return Stack(
          children: [
            AnimatedPositionedDirectional(
              duration: Motion.of(context, Motion.medium),
              curve: Motion.emphasized,
              start: w * index,
              top: 0,
              bottom: 0,
              width: w,
              child: Container(
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: Radii.pillAll,
                  boxShadow: [
                    BoxShadow(
                        color: c.shadow,
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == index,
                      button: true,
                      label: labels[i],
                      child: ExcludeSemantics(
                        child: Pressable(
                          onTap: () => onChanged(i),
                          button: false,
                          scale: 1,
                          child: Center(
                            child: Text(
                              labels[i],
                              style: context.text.labelLarge!.copyWith(
                                color: i == index ? c.ink : c.inkMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
