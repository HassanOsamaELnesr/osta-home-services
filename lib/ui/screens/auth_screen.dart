import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config.dart';
import '../../core/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../data/repository.dart';
import '../../state/providers.dart';
import '../widgets/primitives.dart';
import 'common.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _busy = true);
    final repo = ref.read(repositoryProvider);
    try {
      if (_signUp) {
        await repo.signUp(_name.text, _email.text, _password.text);
      } else {
        await repo.signIn(_email.text, _password.text);
      }
      HapticFeedback.mediumImpact();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = L10n.of(context).authError(e.code));
    } catch (_) {
      if (mounted)
        setState(() => _error = L10n.of(context).authError('unknown'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _fillDemo() {
    setState(() {
      _signUp = false;
      _email.text = AppConfig.demoEmail;
      _password.text = AppConfig.demoPassword;
    });
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final t = L10n.of(context);
    final c = context.osta;
    return Scaffold(
      body: SafeArea(
        child: ContentWidth(
          maxWidth: 520,
          child: Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                  Space.gutter, Space.sm, Space.gutter, Space.xl),
              children: [
                Row(
                  children: [
                    OstaLogo(size: 36, label: t.appName),
                    const Spacer(),
                    const LanguageToggle(),
                  ],
                ),
                const SizedBox(height: Space.xxl),
                AnimatedSwitcher(
                  duration: Motion.of(context, Motion.short),
                  child: Column(
                    key: ValueKey(_signUp),
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          _signUp ? t.createAccount : t.welcomeBack,
                          style: context.text.displayMedium,
                        ),
                      ),
                      const SizedBox(height: Space.sm),
                      Text(
                        _signUp ? t.signUpSubtitle : t.signInSubtitle,
                        style:
                            context.text.bodyLarge!.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.xl),
                AnimatedSize(
                  duration: Motion.of(context, Motion.medium),
                  curve: Motion.standard,
                  child: _signUp
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(
                              bottom: Space.md),
                          child: TextFormField(
                            key: const Key('auth.name'),
                            controller: _name,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.name],
                            textCapitalization: TextCapitalization.words,
                            decoration: ostaInput(context,
                                label: t.fullName,
                                icon: Icons.person_outline_rounded),
                            validator: (v) =>
                                (v ?? '').trim().isEmpty ? t.errRequired : null,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                TextFormField(
                  key: const Key('auth.email'),
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  textDirection: TextDirection.ltr,
                  decoration: ostaInput(context,
                      label: t.email, icon: Icons.alternate_email_rounded),
                  validator: (v) {
                    final s = (v ?? '').trim();
                    if (s.isEmpty) return t.errRequired;
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
                      return t.errEmail;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: Space.md),
                TextFormField(
                  key: const Key('auth.password'),
                  controller: _password,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  textDirection: TextDirection.ltr,
                  onFieldSubmitted: (_) => _submit(),
                  decoration: ostaInput(
                    context,
                    label: t.password,
                    icon: Icons.lock_outline_rounded,
                    suffix: IconButton(
                      tooltip: _obscure ? t.showPassword : t.hidePassword,
                      onPressed: () => setState(() => _obscure = !_obscure),
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_rounded,
                        color: c.inkMuted,
                      ),
                    ),
                  ),
                  validator: (v) {
                    final s = v ?? '';
                    if (s.isEmpty) return t.errRequired;
                    if (_signUp && s.length < 8) return t.errPasswordShort;
                    return null;
                  },
                ),
                AnimatedSize(
                  duration: Motion.of(context, Motion.short),
                  child: _error == null
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding:
                              const EdgeInsetsDirectional.only(top: Space.md),
                          child: Semantics(
                            liveRegion: true,
                            child: Container(
                              padding:
                                  const EdgeInsetsDirectional.all(Space.md),
                              decoration: BoxDecoration(
                                color: c.danger.withValues(alpha: 0.08),
                                borderRadius: Radii.smAll,
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.error_outline_rounded,
                                      color: c.danger, size: 20),
                                  const SizedBox(width: Space.sm),
                                  Expanded(
                                    child: Text(
                                      _error!,
                                      style: context.text.bodyMedium!
                                          .copyWith(color: c.danger),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: Space.xl),
                OstaButton(
                  key: const Key('auth.submit'),
                  label: _signUp ? t.signUp : t.signIn,
                  loading: _busy,
                  onPressed: _submit,
                ),
                const SizedBox(height: Space.md),
                if (!_signUp)
                  OstaButton(
                    key: const Key('auth.demo'),
                    label: t.useDemo,
                    icon: Icons.bolt_rounded,
                    kind: OstaButtonKind.secondary,
                    onPressed: _busy ? null : _fillDemo,
                  ),
                const SizedBox(height: Space.lg),
                Center(
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(_signUp ? t.haveAccount : t.noAccount,
                          style: context.text.bodyMedium!
                              .copyWith(color: c.inkMuted)),
                      TextButton(
                        onPressed: () => setState(() {
                          _signUp = !_signUp;
                          _error = null;
                        }),
                        style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48)),
                        child: Text(
                          _signUp ? t.signIn : t.signUp,
                          style:
                              context.text.labelLarge!.copyWith(color: c.brand),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.sm),
                Center(
                  child: Text(
                    t.demoHint,
                    style: context.text.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
