import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../widgets/domain.dart';
import '../widgets/feedback.dart';
import '../widgets/primitives.dart';
import 'common.dart';
import 'pro_screen.dart';

/// Pure filter used by the list and covered by unit tests.
List<Pro> filterPros(
  List<Pro> pros, {
  required String query,
  required bool todayOnly,
  required bool topRated,
  required bool verifiedOnly,
  required L10n t,
}) {
  final q = query.trim().toLowerCase();
  return pros.where((p) {
    if (todayOnly && !p.availableToday) return false;
    if (topRated && p.rating < 4.8) return false;
    if (verifiedOnly && !p.verified) return false;
    if (q.isEmpty) return true;
    final hay = [
      p.name,
      p.nameAr,
      p.area,
      p.areaAr,
      const L10n(false).category(p.category),
      const L10n(true).category(p.category),
      ...p.services.map((s) => s.title),
      ...p.services.map((s) => s.titleAr),
    ].join(' ').toLowerCase();
    return q.split(RegExp(r'\s+')).every(hay.contains);
  }).toList();
}

class ProsScreen extends ConsumerStatefulWidget {
  const ProsScreen(
      {super.key, required this.category, this.searchFirst = false});

  final ServiceCategory? category;
  final bool searchFirst;

  @override
  ConsumerState<ProsScreen> createState() => _ProsScreenState();
}

class _ProsScreenState extends ConsumerState<ProsScreen> {
  final _query = TextEditingController();
  bool _today = false;
  bool _top = false;
  bool _verified = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    final async = ref.watch(prosProvider(widget.category));
    final title =
        widget.category == null ? t.topPros : t.category(widget.category!);

    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ScreenHeader(title: title),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: Space.gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.category != null) ...[
                      Text(
                        t.categoryBlurb(widget.category!),
                        style: context.text.bodyMedium!
                            .copyWith(color: c.inkMuted),
                      ),
                      const SizedBox(height: Space.md),
                    ],
                    TextField(
                      key: const Key('pros.search'),
                      controller: _query,
                      autofocus: widget.searchFirst,
                      textInputAction: TextInputAction.search,
                      onChanged: (_) => setState(() {}),
                      decoration: ostaInput(
                        context,
                        label: t.searchHint,
                        icon: Icons.search_rounded,
                        suffix: _query.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: t.clearFilters,
                                icon: Icon(Icons.close_rounded,
                                    color: c.inkMuted),
                                onPressed: () => setState(_query.clear),
                              ),
                      ).copyWith(
                          floatingLabelBehavior: FloatingLabelBehavior.never),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: Space.gutter),
                  children: [
                    OstaChip(
                      label: t.filterToday,
                      icon: Icons.bolt_rounded,
                      selected: _today,
                      onTap: () => setState(() => _today = !_today),
                    ),
                    const SizedBox(width: Space.sm),
                    OstaChip(
                      label: t.filterTopRated,
                      icon: Icons.star_rounded,
                      selected: _top,
                      onTap: () => setState(() => _top = !_top),
                    ),
                    const SizedBox(width: Space.sm),
                    OstaChip(
                      label: t.filterVerified,
                      icon: Icons.verified_rounded,
                      selected: _verified,
                      onTap: () => setState(() => _verified = !_verified),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Space.md),
              Expanded(
                child: async.when(
                  loading: () => const SingleChildScrollView(
                    padding: EdgeInsetsDirectional.symmetric(
                        horizontal: Space.gutter),
                    child: SkeletonList(count: 5),
                  ),
                  error: (_, __) => Center(
                    child: ErrorState(
                        onRetry: () =>
                            ref.invalidate(prosProvider(widget.category))),
                  ),
                  data: (all) {
                    final list = filterPros(
                      all,
                      query: _query.text,
                      todayOnly: _today,
                      topRated: _top,
                      verifiedOnly: _verified,
                      t: t,
                    );
                    if (list.isEmpty) {
                      final filtered = _today || _top || _verified;
                      return SingleChildScrollView(
                        child: EmptyState(
                          icon: Icons.search_off_rounded,
                          title: filtered ? t.noProsTitle : t.noResults,
                          body: filtered
                              ? t.noProsBody
                              : t.noResultsFor(_query.text),
                          action: t.clearFilters,
                          onAction: () => setState(() {
                            _today = _top = _verified = false;
                            _query.clear();
                          }),
                        ),
                      );
                    }
                    return ListView.separated(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                          Space.gutter, 0, Space.gutter, Space.xxl),
                      itemCount: list.length + 1,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: Space.md),
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Semantics(
                            liveRegion: true,
                            child: Text(t.prosCount(list.length),
                                style: context.text.labelMedium!
                                    .copyWith(color: c.inkMuted)),
                          );
                        }
                        final p = list[i - 1];
                        return FadeSlideIn(
                          index: i,
                          child: ProTile(
                            pro: p,
                            onTap: () => pushScreen<void>(
                                context, ProScreen(proId: p.id, initial: p)),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
