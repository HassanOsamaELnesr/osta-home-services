import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../state/providers.dart';
import '../widgets/primitives.dart';
import 'common.dart';
import 'shell.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = L10n.of(context);
    final c = context.osta;
    final user = ref.watch(currentUserProvider);
    final settings = ref.watch(settingsProvider);
    final addresses = ref.watch(addressesProvider).valueOrNull ?? const [];
    final bookings = ref.watch(bookingsProvider).valueOrNull ?? const [];
    final done =
        bookings.where((b) => b.rating != null || !b.status.isActive).length;

    return SafeArea(
      bottom: false,
      child: ContentWidth(
        child: ListView(
          padding: const EdgeInsetsDirectional.fromSTEB(
              Space.gutter, Space.lg, Space.gutter, Space.xxl),
          children: [
            Semantics(
              header: true,
              child: Text(t.tabProfile, style: context.text.displaySmall),
            ),
            const SizedBox(height: Space.xl),
            OstaCard(
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        color: c.ink, borderRadius: BorderRadius.circular(20)),
                    child: Text(
                      (user?.name.isNotEmpty ?? false)
                          ? user!.name.characters.first
                          : '·',
                      style:
                          context.text.headlineSmall!.copyWith(color: c.canvas),
                    ),
                  ),
                  const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? '', style: context.text.titleLarge),
                        Text(user?.email ?? '',
                            textDirection: TextDirection.ltr,
                            style: context.text.bodySmall),
                        if (user?.phone.isNotEmpty ?? false)
                          Text(user!.phone,
                              textDirection: TextDirection.ltr,
                              style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Text('$done', style: context.text.titleLarge),
                      Text(t.ar ? 'زيارات' : 'visits',
                          style: context.text.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.lg),
            _PlusCard(
                onTap: () => showOstaSnack(context, t.plusSoon,
                    icon: Icons.schedule_rounded)),
            const SizedBox(height: Space.section),
            SectionHeader(t.addresses),
            OstaCard(
              padding: EdgeInsetsDirectional.zero,
              child: Column(
                children: [
                  for (var i = 0; i < addresses.length; i++) ...[
                    if (i > 0) const Divider(),
                    _Tile(
                      icon: Icons.location_on_rounded,
                      iconColor: c.accent,
                      title: t.addressName(addresses[i]),
                      subtitle: addresses[i].line,
                    ),
                  ],
                  if (addresses.isEmpty)
                    _Tile(
                        icon: Icons.add_location_alt_rounded,
                        title: t.noAddresses),
                ],
              ),
            ),
            const SizedBox(height: Space.section),
            SectionHeader(t.ar ? 'الإعدادات' : 'Settings'),
            OstaCard(
              padding: EdgeInsetsDirectional.zero,
              child: Column(
                children: [
                  _Tile(
                    icon: Icons.translate_rounded,
                    title: t.language,
                    trailing: _Choice(
                      options: const ['English', 'العربية'],
                      index: settings.arabic ? 1 : 0,
                      onChanged: (i) => ref
                          .read(settingsProvider.notifier)
                          .setLocale(Locale(i == 1 ? 'ar' : 'en')),
                    ),
                  ),
                  const Divider(),
                  _Tile(
                    icon: Icons.dark_mode_rounded,
                    title: t.appearance,
                    trailing: _Choice(
                      options: [t.themeSystem, t.themeLight, t.themeDark],
                      index: settings.themeMode.index,
                      onChanged: (i) => ref
                          .read(settingsProvider.notifier)
                          .setThemeMode(ThemeMode.values[i]),
                    ),
                  ),
                  const Divider(),
                  MergeSemantics(
                    child: _Tile(
                      icon: Icons.notifications_rounded,
                      title: t.notifications,
                      subtitle: t.notificationsBody,
                      trailing: Switch.adaptive(
                        value: settings.pushEnabled,
                        activeTrackColor: c.brand,
                        onChanged: (v) =>
                            ref.read(settingsProvider.notifier).setPush(v),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Space.lg),
            OstaCard(
              padding: EdgeInsetsDirectional.zero,
              child: Column(
                children: [
                  _Tile(
                    icon: Icons.info_outline_rounded,
                    title: t.aboutOsta,
                    onTap: () => pushScreen<void>(context, const AboutScreen()),
                    chevron: true,
                  ),
                  const Divider(),
                  _Tile(
                    icon: Icons.logout_rounded,
                    iconColor: c.danger,
                    title: t.signOut,
                    titleColor: c.danger,
                    onTap: () {
                      ref.read(shellTabProvider.notifier).state = 0;
                      ref.read(repositoryProvider).signOut();
                    },
                  ),
                ],
              ),
            ),
            if (!AppConfig.useFirebase) ...[
              const SizedBox(height: Space.lg),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.science_outlined, size: 16, color: c.inkMuted),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text('${t.demoMode} · ${t.demoModeBody}',
                        textAlign: TextAlign.center,
                        style: context.text.bodySmall),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PlusCard extends StatelessWidget {
  const _PlusCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    final fg = c.isDark ? c.ink : c.onBrand;
    return Pressable(
      onTap: onTap,
      semanticLabel: '${t.plusTitle}. ${t.plusBody}',
      child: ClipRRect(
        borderRadius: Radii.mdAll,
        child: Container(
          color: c.isDark ? c.brandSoft : c.brand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.all(Space.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.workspace_premium_rounded,
                                  color: c.accent, size: 22),
                              const SizedBox(width: 6),
                              Text(t.plusTitle,
                                  style: context.text.headlineSmall!
                                      .copyWith(color: fg)),
                            ],
                          ),
                          const SizedBox(height: Space.xs),
                          Text(t.plusBody,
                              style: context.text.bodyMedium!
                                  .copyWith(color: fg.withValues(alpha: 0.85))),
                          const SizedBox(height: Space.md),
                          Text(t.plusCta,
                              style: context.text.labelLarge!.copyWith(
                                color: fg,
                                decoration: TextDecoration.underline,
                                decorationColor: c.accent,
                                decorationThickness: 2,
                              )),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(height: 6, color: c.accent),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.titleColor,
    this.chevron = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? titleColor;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
            Space.lg, Space.md, Space.md, Space.md),
        child: Row(
          children: [
            Icon(icon, color: iconColor ?? c.ink, size: 22),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style:
                          context.text.titleSmall!.copyWith(color: titleColor)),
                  if (subtitle != null)
                    Text(subtitle!, style: context.text.bodySmall),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: Space.sm),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: trailing,
                ),
              ),
            ],
            if (chevron) Icon(Icons.chevron_right_rounded, color: c.inkMuted),
          ],
        ),
      ),
    );
    if (onTap == null) return row;
    return Pressable(
        onTap: onTap, scale: 0.99, semanticLabel: title, child: row);
  }
}

/// Compact segmented choice for settings rows.
class _Choice extends StatelessWidget {
  const _Choice(
      {required this.options, required this.index, required this.onChanged});

  final List<String> options;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.osta;
    return Container(
      padding: const EdgeInsetsDirectional.all(3),
      decoration: BoxDecoration(color: c.sunken, borderRadius: Radii.pillAll),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            Semantics(
              selected: i == index,
              button: true,
              label: options[i],
              child: ExcludeSemantics(
                child: Pressable(
                  onTap: () => onChanged(i),
                  button: false,
                  child: AnimatedContainer(
                    duration: Motion.of(context, Motion.short),
                    constraints:
                        const BoxConstraints(minHeight: 42, minWidth: 48),
                    alignment: Alignment.center,
                    padding:
                        const EdgeInsetsDirectional.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: i == index ? c.surface : Colors.transparent,
                      borderRadius: Radii.pillAll,
                    ),
                    child: Text(
                      options[i],
                      style: context.text.labelMedium!.copyWith(
                        color: i == index ? c.ink : c.inkMuted,
                        fontWeight:
                            i == index ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: 0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 560,
          child: ListView(
            padding: const EdgeInsetsDirectional.only(bottom: Space.xxl),
            children: [
              ScreenHeader(title: t.aboutOsta),
              Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: Space.gutter),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: Space.lg),
                    OstaLogo(size: 64, label: t.appName),
                    const SizedBox(height: Space.lg),
                    Text(t.tagline, style: context.text.headlineSmall),
                    const SizedBox(height: Space.md),
                    Text(t.aboutBody,
                        style: context.text.bodyLarge!
                            .copyWith(color: c.inkMuted)),
                    const SizedBox(height: Space.xl),
                    OstaCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.madeBy, style: context.text.bodySmall),
                          const SizedBox(height: 2),
                          Text('Hassan Osama Elnesr — Elevate',
                              textDirection: TextDirection.ltr,
                              style: context.text.titleMedium),
                          Text('elevate.gt.tc',
                              textDirection: TextDirection.ltr,
                              style: context.text.bodyMedium!
                                  .copyWith(color: c.brand)),
                          const SizedBox(height: Space.md),
                          Text('${t.version} 1.0.0',
                              style: context.text.bodySmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    OstaButton(
                      label: t.licenses,
                      kind: OstaButtonKind.secondary,
                      onPressed: () => showLicensePage(
                        context: context,
                        applicationName: 'Osta',
                        applicationVersion: '1.0.0',
                        applicationLegalese:
                            '© 2026 Hassan Osama Elnesr — Elevate',
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    Center(
                      child: Text(
                        '© 2026 Hassan Osama Elnesr — Elevate',
                        textDirection: TextDirection.ltr,
                        style: context.text.bodySmall,
                      ),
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
