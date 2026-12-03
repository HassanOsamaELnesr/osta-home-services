import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../state/providers.dart';
import '../widgets/primitives.dart';
import 'bookings_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

final shellTabProvider = StateProvider<int>((ref) => 0);

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key});

  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null && ref.read(settingsProvider).pushEnabled) {
        ref.read(repositoryProvider).registerForPush(user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(shellTabProvider);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const pages = [HomeScreen(), BookingsScreen(), ProfileScreen()];
    final body = IndexedStack(index: index, children: pages);
    if (wide) {
      return Scaffold(
        body: Row(
          children: [
            _Rail(index: index, onSelect: _select),
            VerticalDivider(width: 1, color: context.osta.line),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: _BottomBar(index: index, onSelect: _select),
    );
  }

  void _select(int i) => ref.read(shellTabProvider.notifier).state = i;
}

List<(IconData, IconData, String)> _items(L10n t) => [
      (Icons.home_outlined, Icons.home_rounded, t.tabHome),
      (
        Icons.calendar_month_outlined,
        Icons.calendar_month_rounded,
        t.tabBookings
      ),
      (Icons.person_outline_rounded, Icons.person_rounded, t.tabProfile),
    ];

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    final items = _items(t);
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
              horizontal: Space.md, vertical: Space.sm),
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].$3,
                    child: ExcludeSemantics(
                      child: Pressable(
                        onTap: () => onSelect(i),
                        button: false,
                        child: SizedBox(
                          height: 56,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedContainer(
                                duration: Motion.of(context, Motion.short),
                                curve: Motion.standard,
                                width: i == index ? 56 : 40,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: i == index
                                      ? c.brandSoft
                                      : Colors.transparent,
                                  borderRadius: Radii.pillAll,
                                ),
                                child: Icon(
                                  i == index ? items[i].$2 : items[i].$1,
                                  size: 22,
                                  color: i == index ? c.brand : c.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                items[i].$3,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: context.text.labelSmall!.copyWith(
                                  color: i == index ? c.ink : c.inkMuted,
                                  fontWeight: i == index
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Rail extends StatelessWidget {
  const _Rail({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final t = L10n.of(context);
    final items = _items(t);
    return Container(
      width: 220,
      color: c.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OstaLogo(size: 34, label: t.appName),
              const SizedBox(height: Space.xxl),
              for (var i = 0; i < items.length; i++)
                Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: Space.xs),
                  child: Semantics(
                    selected: i == index,
                    button: true,
                    label: items[i].$3,
                    child: ExcludeSemantics(
                      child: Pressable(
                        onTap: () => onSelect(i),
                        button: false,
                        child: AnimatedContainer(
                          duration: Motion.of(context, Motion.short),
                          height: 48,
                          padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: Space.md),
                          decoration: BoxDecoration(
                            color:
                                i == index ? c.brandSoft : Colors.transparent,
                            borderRadius: Radii.pillAll,
                          ),
                          child: Row(
                            children: [
                              Icon(i == index ? items[i].$2 : items[i].$1,
                                  color: i == index ? c.brand : c.inkMuted),
                              const SizedBox(width: Space.md),
                              Text(items[i].$3, style: context.text.titleSmall),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
