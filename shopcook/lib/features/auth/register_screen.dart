import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/repositories/auth_repository.dart';
import '../plan/menu_ui.dart';
import 'auth_scaffold.dart';

/// Supabase rejects anything shorter, so say it up front rather than
/// bouncing the user off the server.
const _minPasswordLength = 6;

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  bool _showPassword = false;
  String? _nameError;
  String? _emailError;
  String? _passwordError;
  String? _formError;
  String? _notice;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  bool _validate() {
    final l10n = context.l10n;
    final email = _email.text.trim();
    final password = _password.text;

    setState(() {
      _nameError = _name.text.trim().isEmpty ? l10n.menuAuthNameMissing : null;
      _emailError = email.isEmpty
          ? l10n.authEnterEmail
          : (!email.contains('@') || !email.contains('.'))
          ? l10n.authInvalidEmail
          : null;
      _passwordError = password.isEmpty
          ? l10n.authChoosePassword
          : password.length < _minPasswordLength
          ? l10n.authPasswordTooShort(_minPasswordLength)
          : null;
      _formError = null;
    });

    return _nameError == null && _emailError == null && _passwordError == null;
  }

  /// Clear a stale error as soon as the user starts correcting it.
  void _clearErrors() {
    if (_nameError == null &&
        _emailError == null &&
        _passwordError == null &&
        _formError == null) {
      return;
    }
    setState(() {
      _nameError = null;
      _emailError = null;
      _passwordError = null;
      _formError = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_validate()) return;
    setState(() {
      _busy = true;
      _notice = null;
    });

    final result = await ref
        .read(authRepositoryProvider)
        .signUp(
          email: _email.text,
          password: _password.text,
          displayName: _name.text.trim(),
        );

    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _busy = false;
      _formError = switch (result.outcome) {
        AuthOutcome.offline => l10n.authNetworkError,
        AuthOutcome.rejected => result.serverMessage,
        _ => null,
      };
      _notice = result.needsEmailConfirmation ? l10n.authCheckInbox : null;
    });
    // A successful sign-up with a session is picked up by the router.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = MenuColors.of(context);

    return AuthScaffold(
      title: l10n.registerTitle,
      subtitle: l10n.menuAuthRegisterSubtitle,
      heroHeight: 160,
      form: [
        AuthField(
          controller: _name,
          label: l10n.menuAuthName,
          icon: AppGlyph.user,
          plannerIcon: 'person',
          autofillHints: const [AutofillHints.name],
          errorText: _nameError,
          onChanged: _clearErrors,
          maxLength: 40,
        ),
        AuthField(
          controller: _email,
          label: l10n.authEmail,
          icon: AppGlyph.email,
          plannerIcon: 'email',
          autofillHints: const [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
          errorText: _emailError,
          onChanged: _clearErrors,
        ),
        AuthField(
          controller: _password,
          label: l10n.authPassword,
          icon: AppGlyph.lock,
          plannerIcon: 'lock',
          autofillHints: const [AutofillHints.newPassword],
          obscure: !_showPassword,
          errorText: _passwordError,
          textInputAction: TextInputAction.done,
          onSubmitted: _submit,
          onChanged: () {
            _clearErrors();
            setState(() {});
          },
          suffix: IconButton(
            icon: MenuIcon(
              _showPassword ? 'eye-off' : 'eye',
              color: colors.text,
            ),
            tooltip: _showPassword
                ? l10n.authHidePassword
                : l10n.authShowPassword,
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
        ),
        _PasswordMeter(password: _password.text),
        const SizedBox(height: 24),
        if (_formError != null) ...[
          _Banner(
            message: _formError!,
            color: Theme.of(context).colorScheme.error,
            icon: FontAwesomeIcons.circleExclamation,
          ),
          const SizedBox(height: Insets.lg),
        ],
        if (_notice != null) ...[
          _Banner(
            message: _notice!,
            color: context.palette.accent,
            icon: FontAwesomeIcons.envelopeCircleCheck,
          ),
          const SizedBox(height: Insets.lg),
        ],
        AuthSubmitButton(
          label: l10n.registerSubmit,
          busy: _busy,
          onPressed: _submit,
          plannerStyle: true,
        ),
        const SizedBox(height: 12),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: colors.link),
          onPressed: () => launchUrl(
            Uri.https('ivaylo91.github.io', '/Shop-Cook-App/privacy.html'),
            mode: LaunchMode.externalApplication,
          ),
          child: Text(l10n.menuAuthPrivacy),
        ),
      ],
      below: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l10n.registerHaveAccount, style: menuText(colors.sub, 14, 20)),
            TextButton(
              onPressed: _busy
                  ? null
                  : () =>
                        context.canPop() ? context.pop() : context.go('/login'),
              style: TextButton.styleFrom(
                foregroundColor: colors.link,
                padding: const EdgeInsets.symmetric(horizontal: 4),
              ),
              child: Text(l10n.loginSubmit),
            ),
          ],
        ),
      ],
    );
  }
}

class _PasswordMeter extends StatelessWidget {
  const _PasswordMeter({required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final count = password.length;
    final score = [
      count >= _minPasswordLength,
      count >= 10,
      count >= 14 && RegExp(r'[0-9]').hasMatch(password),
      count >= 16 &&
          RegExp(r'[^\p{L}\p{N}\s]', unicode: true).hasMatch(password),
    ].where((passed) => passed).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (count > 0) ...[
          Row(
            children: [
              if (count >= _minPasswordLength) ...[
                MenuIcon('check-circle', color: colors.link),
                const SizedBox(width: 4),
              ],
              Text(
                context.l10n.menuAuthPasswordMeter(count),
                style: menuText(colors.sub, 12, 16),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            for (var index = 0; index < 4; index++) ...[
              if (index > 0) const SizedBox(width: 4),
              Expanded(
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: index < score
                        ? const Color(0xFF3FA862)
                        : colors.well,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _Banner extends StatelessWidget {
  final String message;
  final Color color;
  final FaIconData icon;

  const _Banner({
    required this.message,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Insets.md),
      decoration: BoxDecoration(
        color: context.palette.wash(color, 0.08),
        borderRadius: BorderRadius.circular(Radii.chip),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FaIcon(icon, size: 15, color: color),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Text(message, style: AppText.caption.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
