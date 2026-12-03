import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/models.dart';
import '../../state/providers.dart';
import '../widgets/primitives.dart';
import 'common.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == 2) {
      ref.read(settingsProvider.notifier).completeOnboarding();
      return;
    }
    _page.nextPage(
      duration: Motion.of(context, Motion.medium),
      curve: Motion.emphasized,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    final pages = [
      (t.onb1Title, t.onb1Body, const _Art(kind: 0)),
      (t.onb2Title, t.onb2Body, const _Art(kind: 1)),
      (t.onb3Title, t.onb3Body, const _Art(kind: 2)),
    ];
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 560,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.gutter, Space.sm, Space.sm, 0),
                child: Row(
                  children: [
                    Flexible(
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: OstaLogo(size: 32, label: t.appName),
                        ),
                      ),
                    ),
                    const LanguageToggle(),
                    AnimatedOpacity(
                      opacity: _index < 2 ? 1 : 0,
                      duration: Motion.short,
                      child: TextButton(
                        onPressed: _index < 2
                            ? () => ref
                                .read(settingsProvider.notifier)
                                .completeOnboarding()
                            : null,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(48, 48),
                          foregroundColor: c.inkMuted,
                        ),
                        child: Text(t.skip,
                            style: context.text.labelLarge!
                                .copyWith(color: c.inkMuted)),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _page,
                  itemCount: pages.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final p = pages[i];
                    return SingleChildScrollView(
                      padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: Space.gutter),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: Space.lg),
                          AspectRatio(aspectRatio: 1.05, child: p.$3),
                          const SizedBox(height: Space.xxl),
                          Semantics(
                            header: true,
                            child:
                                Text(p.$1, style: context.text.headlineMedium),
                          ),
                          const SizedBox(height: Space.md),
                          Text(
                            p.$2,
                            style: context.text.bodyLarge!
                                .copyWith(color: c.inkMuted),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                    Space.gutter, Space.md, Space.gutter, Space.lg),
                child: Row(
                  children: [
                    Semantics(
                      label: '${_index + 1} / 3',
                      child: Row(
                        children: [
                          for (var i = 0; i < 3; i++)
                            AnimatedContainer(
                              duration: Motion.of(context, Motion.medium),
                              curve: Motion.standard,
                              margin: const EdgeInsetsDirectional.only(end: 6),
                              width: i == _index ? 28 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: i == _index ? c.accent : c.line,
                                borderRadius: Radii.pillAll,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    OstaButton(
                      label: _index == 2 ? t.getStarted : t.next,
                      icon: _index == 2 ? null : Icons.arrow_forward_rounded,
                      expand: false,
                      onPressed: _next,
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

/// Onboarding illustrations composed from brand shapes (no stock art).
class _Art extends StatelessWidget {
  const _Art({required this.kind});

  final int kind;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    final bg = [c.brandSoft, c.accentSoft, c.brandSoft][kind];
    final fg = [c.brand, c.accentInk, c.brand][kind];
    final icon = [
      Icons.verified_user_rounded,
      Icons.receipt_long_rounded,
      Icons.near_me_rounded,
    ][kind];

    Widget floating(Widget child) => Container(
          padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 16, 10),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: Radii.mdAll,
            border: Border.all(color: c.line),
            boxShadow: [
              BoxShadow(
                  color: c.shadow, blurRadius: 24, offset: const Offset(0, 8)),
            ],
          ),
          child: child,
        );

    final chip = switch (kind) {
      0 => Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.star_rounded, color: c.accent, size: 22),
          const SizedBox(width: 6),
          Text('4.9', style: context.text.titleMedium),
          const SizedBox(width: 6),
          Text(t.reviews(312), style: context.text.bodySmall),
        ]),
      1 => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.total, style: context.text.bodySmall),
            Text(t.money(315), style: context.text.titleLarge),
          ],
        ),
      _ => Row(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(t.status(BookingStatus.onTheWay),
              style: context.text.titleSmall),
        ]),
    };

    return ExcludeSemantics(
      child: LayoutBuilder(builder: (context, box) {
        final s = box.maxWidth;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(Radii.lg + 8),
                ),
              ),
            ),
            // Tool-tape strip.
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: s * 0.14,
              child: Container(
                  height: s * 0.06,
                  color: c.accent.withValues(alpha: kind == 1 ? 0.9 : 0.85)),
            ),
            Center(
              child: Container(
                width: s * 0.42,
                height: s * 0.42,
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(s * 0.12),
                  border: Border.all(color: c.line),
                ),
                child: Icon(icon, size: s * 0.2, color: fg),
              ),
            ),
            PositionedDirectional(
              top: s * 0.1,
              end: s * 0.06,
              child: floating(chip),
            ),
          ],
        );
      }),
    );
  }
}
