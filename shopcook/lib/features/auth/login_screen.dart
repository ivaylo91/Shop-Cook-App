import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _busy = false;
  bool _showPassword = false;
  String? _emailError;
  String? _passwordError;
  String? _formError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Catch the obvious mistakes locally rather than spending a round trip
  /// to be told the email is blank.
  bool _validate() {
    final l10n = context.l10n;
    final email = _email.text.trim();
    final password = _password.text;

    setState(() {
      _emailError = email.isEmpty
          ? l10n.authEnterEmail
          : (!email.contains('@') || !email.contains('.'))
          ? l10n.authInvalidEmail
          : null;
      _passwordError = password.isEmpty ? l10n.authEnterPassword : null;
      _formError = null;
    });

    return _emailError == null && _passwordError == null;
  }

  /// Clear a stale error as soon as the user starts correcting it.
  void _clearErrors() {
    if (_emailError == null && _passwordError == null && _formError == null) {
      return;
    }
    setState(() {
      _emailError = null;
      _passwordError = null;
      _formError = null;
    });
  }

  Future<void> _submit() async {
    if (_busy || !_validate()) return;
    setState(() => _busy = true);

    final result = await ref
        .read(authRepositoryProvider)
        .signIn(email: _email.text, password: _password.text);

    if (!mounted) return;
    final l10n = context.l10n;
    setState(() {
      _busy = false;
      _formError = switch (result.outcome) {
        AuthOutcome.offline => l10n.authNetworkError,
        // Supabase answers in English whatever the phone's language is;
        // showing its wording beats inventing a vaguer local one.
        AuthOutcome.rejected => result.serverMessage,
        _ => null,
      };
    });
    // On success the router's redirect moves us to the lists screen.
  }

  Future<void> _resetPassword() async {
    if (_busy) return;
    final l10n = context.l10n;
    if (!_email.text.trim().contains('@') ||
        !_email.text.trim().contains('.')) {
      setState(
        () => _emailError = _email.text.trim().isEmpty
            ? l10n.authEnterEmail
            : l10n.authInvalidEmail,
      );
      return;
    }
    setState(() {
      _busy = true;
      _formError = null;
    });
    final result = await ref
        .read(authRepositoryProvider)
        .sendPasswordReset(_email.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (!result.success) {
        _formError = result.serverMessage ?? l10n.authNetworkError;
      }
    });
    if (result.success) {
      ScaffoldMessenger.of(
        context,
      ).replaceSnackBar(SnackBar(content: Text(l10n.authResetSent)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return AuthScaffold(
      title: l10n.authWelcome,
      subtitle: l10n.loginSubtitle,
      onBack: () => context.go('/intro'),
      form: [
        AuthField(
          controller: _email,
          label: l10n.authEmail,
          icon: AppGlyph.email,
          autofillHints: const [AutofillHints.email],
          keyboardType: TextInputType.emailAddress,
          errorText: _emailError,
          onChanged: _clearErrors,
        ),
        AuthField(
          controller: _password,
          label: l10n.authPassword,
          icon: AppGlyph.lock,
          autofillHints: const [AutofillHints.password],
          obscure: !_showPassword,
          errorText: _passwordError,
          textInputAction: TextInputAction.done,
          onSubmitted: _submit,
          onChanged: _clearErrors,
          suffix: IconButton(
            icon: AppIcon(_showPassword ? AppGlyph.eyeOff : AppGlyph.eye),
            tooltip: _showPassword
                ? l10n.authHidePassword
                : l10n.authShowPassword,
            onPressed: () => setState(() => _showPassword = !_showPassword),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: _busy ? null : _resetPassword,
            child: Text(l10n.authForgotPassword),
          ),
        ),
        if (_formError != null) ...[
          _FormError(message: _formError!),
          const SizedBox(height: Insets.lg),
        ],
        AuthSubmitButton(
          label: l10n.loginSubmit,
          busy: _busy,
          onPressed: _submit,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              const Expanded(child: Divider()),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  l10n.authOr,
                  style: AppText.caption.copyWith(
                    color: context.palette.inkFaint,
                  ),
                ),
              ),
              const Expanded(child: Divider()),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: _busy
              ? null
              : () => ref.read(deviceOnlyProvider.notifier).set(true),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
          ),
          child: Text(l10n.authUseLocally),
        ),
      ],
      below: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              l10n.loginNoAccount,
              style: AppText.body.copyWith(color: context.palette.inkMuted),
            ),
            TextButton(
              onPressed: _busy ? null : () => context.push('/register'),
              child: Text(l10n.loginCreateOne),
            ),
          ],
        ),
      ],
    );
  }
}

class _FormError extends StatelessWidget {
  final String message;

  const _FormError({required this.message});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.error;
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
          FaIcon(FontAwesomeIcons.circleExclamation, size: 15, color: color),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Text(message, style: AppText.caption.copyWith(color: color)),
          ),
        ],
      ),
    );
  }
}
