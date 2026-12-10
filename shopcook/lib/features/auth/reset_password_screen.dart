import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import 'auth_scaffold.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  final VoidCallback onSaved;

  const ResetPasswordScreen({super.key, required this.onSaved});

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l10n = context.l10n;
    if (_password.text.length < 6) {
      setState(() => _error = l10n.authPasswordTooShort(6));
      return;
    }
    if (_password.text != _confirm.text) {
      setState(() => _error = l10n.authPasswordsDiffer);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref
        .read(authRepositoryProvider)
        .updatePassword(_password.text);
    if (!mounted) return;
    if (result.success) {
      widget.onSaved();
      return;
    }
    setState(() {
      _busy = false;
      _error = result.serverMessage ?? l10n.authNetworkError;
    });
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: context.l10n.authResetTitle,
    form: [
      AuthField(
        controller: _password,
        label: context.l10n.authPassword,
        icon: AppGlyph.lock,
        autofillHints: const [AutofillHints.newPassword],
        obscure: true,
      ),
      AuthField(
        controller: _confirm,
        label: context.l10n.authConfirmPassword,
        icon: AppGlyph.lock,
        autofillHints: const [AutofillHints.newPassword],
        obscure: true,
        textInputAction: TextInputAction.done,
        onSubmitted: _save,
      ),
      if (_error case final error?)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      AuthSubmitButton(
        label: context.l10n.authResetSave,
        busy: _busy,
        onPressed: _save,
      ),
    ],
  );
}
