import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';

class AuthScaffold extends ConsumerWidget {
  final String title;
  final String? subtitle;
  final List<Widget> form;
  final List<Widget> below;
  final VoidCallback? onBack;

  const AuthScaffold({
    super.key,
    required this.title,
    this.subtitle,
    required this.form,
    this.below = const [],
    this.onBack,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: 420,
                    minHeight: (constraints.maxHeight - 18).clamp(
                      0,
                      double.infinity,
                    ),
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (onBack != null)
                              IconButton(
                                icon: const AppIcon(AppGlyph.back),
                                tooltip: MaterialLocalizations.of(
                                  context,
                                ).backButtonTooltip,
                                onPressed: onBack,
                              )
                            else
                              const SizedBox(height: 48),
                            PopupMenuButton<Locale>(
                              icon: const AppIcon(AppGlyph.globe),
                              tooltip: context.l10n.settingsLanguage,
                              onSelected: (locale) =>
                                  ref.read(localeProvider.notifier).set(locale),
                              itemBuilder: (_) => [
                                for (final locale in supportedAppLocales)
                                  PopupMenuItem(
                                    value: locale,
                                    child: Text(localeEndonym(locale)),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          title,
                          style: AppText.display.copyWith(color: palette.ink),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            subtitle!,
                            style: AppText.bodyLarge.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        AutofillGroup(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: form,
                          ),
                        ),
                        const Spacer(),
                        if (below.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          ...below,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthSubmitButton extends StatelessWidget {
  final String label;
  final bool busy;
  final VoidCallback onPressed;

  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: busy ? null : onPressed,
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
    child: busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}

/// Email and password fields share enough behaviour to be worth one widget.
class AuthField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final AppGlyph icon;
  final Iterable<String>? autofillHints;
  final bool obscure;
  final TextInputType keyboardType;
  final String? errorText;
  final TextInputAction textInputAction;
  final VoidCallback? onSubmitted;

  /// Lets the screen clear a stale error the moment the user starts fixing
  /// it, rather than leaving "Enter your email" under a filled-in field.
  final VoidCallback? onChanged;
  final Widget? suffix;

  const AuthField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.autofillHints,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.errorText,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
    this.onChanged,
    this.suffix,
  });

  static OutlineInputBorder _well(Color ring, {double width = 1}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: ring, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: AppText.caption.copyWith(
              color: palette.inkMuted,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            autocorrect: false,
            enableSuggestions: !obscure,
            onChanged: (_) => onChanged?.call(),
            onSubmitted: (_) => onSubmitted?.call(),
            style: AppText.bodyLarge.copyWith(color: palette.ink),
            decoration: InputDecoration(
              labelText: label,
              floatingLabelBehavior: FloatingLabelBehavior.never,
              labelStyle: const TextStyle(color: Colors.transparent),
              filled: true,
              fillColor: palette.card,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: _well(palette.divider),
              enabledBorder: _well(palette.divider),
              focusedBorder: _well(palette.accent, width: 2),
              errorBorder: _well(palette.danger, width: 2),
              focusedErrorBorder: _well(palette.danger, width: 2),
              error: errorText == null
                  ? null
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppIcon(AppGlyph.alert, color: palette.danger),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            errorText!,
                            style: AppText.caption.copyWith(
                              color: palette.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
              prefixIcon: Center(
                widthFactor: 1.5,
                child: AppIcon(
                  icon,
                  color: errorText == null ? palette.inkMuted : palette.danger,
                ),
              ),
              suffixIcon: suffix == null ? null : ExcludeFocus(child: suffix!),
            ),
          ),
        ],
      ),
    );
  }
}
