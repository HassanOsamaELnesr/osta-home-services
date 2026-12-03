import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../state/providers.dart';
import '../widgets/primitives.dart';

Future<T?> pushScreen<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(MaterialPageRoute<T>(builder: (_) => screen));

/// "EN | ع" switch used on onboarding, auth and settings.
class LanguageToggle extends ConsumerWidget {
  const LanguageToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ar = ref.watch(settingsProvider.select((s) => s.arabic));
    final c = context.osta;
    return Semantics(
      button: true,
      label: ar ? 'Switch to English' : 'التبديل إلى العربية',
      child: ExcludeSemantics(
        child: Pressable(
          onTap: () => ref
              .read(settingsProvider.notifier)
              .setLocale(Locale(ar ? 'en' : 'ar')),
          button: false,
          child: Container(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            alignment: Alignment.center,
            padding:
                const EdgeInsetsDirectional.symmetric(horizontal: Space.md),
            child: Container(
              padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: Radii.pillAll,
                border: Border.all(color: c.line),
                color: c.surface,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.translate_rounded, size: 16, color: c.inkMuted),
                  const SizedBox(width: 6),
                  Text(
                    ar ? 'English' : 'العربية',
                    style: context.text.labelMedium!.copyWith(
                      fontFamily: 'Plex',
                      letterSpacing: 0,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Custom top bar: back button + title, no Material AppBar look.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader(
      {super.key, this.title, this.trailing, this.showBack = true});

  final String? title;
  final Widget? trailing;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
          Space.md, Space.sm, Space.md, Space.sm),
      child: Row(
        children: [
          if (showBack && Navigator.of(context).canPop())
            OstaIconButton(
              icon: Icons.arrow_back_rounded,
              label: t.back,
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          if (title != null) ...[
            const SizedBox(width: Space.md),
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleLarge,
                ),
              ),
            ),
          ] else
            const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

void showOstaSnack(BuildContext context, String message, {IconData? icon}) {
  final c = context.osta;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: c.canvas, size: 20),
              const SizedBox(width: Space.sm),
            ],
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
}
