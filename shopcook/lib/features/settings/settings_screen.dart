import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/local_notifications.dart';
import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home_widget/home_widget_sync.dart';
import '../notifications/push.dart';
import '../onboarding/intro.dart';
import '../pantry/use_by_reminders.dart';
import '../plan/weekly_menu.dart';
import '../sharing/share_actions.dart';
import '../shopping/category_label.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final deviceOnly = ref.watch(accountUserIdProvider) == null;
    final reminder = TimeOfDay.fromDateTime(
      reminderTime(DateTime.now()),
    ).format(context);

    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 12),
      child: Text(
        text.toUpperCase(),
        style: AppText.overline.copyWith(color: palette.inkFaint),
      ),
    );

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(title: l10n.navSettings, back: true),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            const _ProfileCard(),
            heading(l10n.settingsAppearance),
            DecoratedBox(
              decoration: BoxDecoration(
                color: palette.sunken,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Row(
                  children: [
                    for (final option in [
                      ThemeMode.light,
                      ThemeMode.dark,
                      ThemeMode.system,
                    ])
                      Expanded(
                        child: _ThemeTile(
                          label: _themeLabel(l10n, option),
                          selected: mode == option,
                          onTap: () =>
                              ref.read(themeModeProvider.notifier).set(option),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            heading(l10n.settingsPreferences),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  _LinkRow(
                    icon: AppGlyph.globe,
                    title: l10n.settingsLanguage,
                    value: locale == null
                        ? l10n.languageSystem
                        : localeEndonym(locale),
                    onTap: () => showAppSheet<void>(
                      context: context,
                      title: l10n.settingsLanguage,
                      builder: (context) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final option in <Locale?>[
                            null,
                            ...supportedAppLocales,
                          ])
                            _ChoiceRow(
                              title: option == null
                                  ? l10n.languageSystem
                                  : localeEndonym(option),
                              selected: locale == option,
                              onTap: () {
                                ref.read(localeProvider.notifier).set(option);
                                Navigator.pop(context);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  _LinkRow(
                    icon: AppGlyph.sliders,
                    title: l10n.settingsAisleOrder,
                    value: l10n.settingsAisleOrderSubtitle,
                    onTap: () => showAppSheet<void>(
                      context: context,
                      title: l10n.settingsAisleOrder,
                      subtitle: l10n.settingsAisleOrderNote,
                      builder: (_) => const _AisleOrderCard(),
                    ),
                  ),
                  _LinkRow(
                    icon: AppGlyph.bell,
                    title: l10n.settingsReminders,
                    value: reminder,
                    onTap: () => showAppSheet<void>(
                      context: context,
                      title: l10n.settingsReminders,
                      subtitle: l10n.useByReminderBody,
                      builder: (sheetContext) => Padding(
                        padding: const EdgeInsets.all(16),
                        child: FilledButton(
                          onPressed: () async {
                            await LocalNotifications.askPermission();
                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext);
                            }
                          },
                          child: Text(l10n.settingsEnableReminders),
                        ),
                      ),
                    ),
                  ),
                  _LinkRow(
                    icon: AppGlyph.fridge,
                    title: l10n.pantryTitle,
                    onTap: () => context.push('/pantry'),
                  ),
                  _LinkRow(
                    icon: AppGlyph.chart,
                    title: l10n.spendingTitle,
                    onTap: () => context.push('/spending'),
                  ),
                  _LinkRow(
                    icon: AppGlyph.sparkles,
                    title: l10n.settingsShowIntro,
                    onTap: () => showIntro(context),
                  ),
                ],
              ),
            ),
            heading(l10n.settingsAccount),
            AppCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  if (!deviceOnly)
                    _LinkRow(
                      icon: AppGlyph.users,
                      title: l10n.joinAction,
                      onTap: () => joinSharedList(context, ref),
                    ),
                  ListTile(
                    leading: const AppIcon(AppGlyph.user),
                    title: Text(
                      deviceOnly ? l10n.loginSubmit : l10n.settingsSignOut,
                    ),
                    onTap: deviceOnly
                        ? () async {
                            await clearHomeWidget();
                            await ref
                                .read(deviceOnlyProvider.notifier)
                                .set(false);
                          }
                        : () => _signOut(context, ref),
                  ),
                  if (!deviceOnly) const _DeleteAccountButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(AppLocalizations l10n, ThemeMode mode) => switch (mode) {
    ThemeMode.system => l10n.themeSystem,
    ThemeMode.light => l10n.themeLight,
    ThemeMode.dark => l10n.themeDark,
  };

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final email = ref.read(authRepositoryProvider).currentUser?.email;

    final confirmed = await confirmAction(
      context,
      title: l10n.settingsSignOutTitle,
      message: email == null
          ? l10n.settingsSignOutMessage
          : l10n.settingsSignOutMessageEmail(email),
      confirmLabel: l10n.settingsSignOut,
    );

    if (confirmed) {
      await clearHomeWidget();
      // While still signed in: the server lets an account remove only its
      // own phone.
      await unregisterPush();
      await ref.read(authRepositoryProvider).signOut();
      // The router redirect takes it from here.
    }
  }
}

/// Who is signed in, the name others see in shared lists, and where the
/// lists are kept.
class _ProfileCard extends ConsumerWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final name = ref.watch(displayNameProvider).trim();
    final email = ref.watch(authRepositoryProvider).currentUser?.email ?? '';
    final initial = (name.isNotEmpty ? name : email).characters.firstOrNull;

    final deviceOnly = ref.watch(accountUserIdProvider) == null;
    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: palette.accentSoft,
            foregroundColor: palette.onAccentSoft,
            child: initial == null
                ? AppIcon(AppGlyph.user, color: palette.onAccentSoft)
                : Text(
                    initial.toUpperCase(),
                    style: AppText.title.copyWith(fontSize: 22),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty
                      ? (email.isEmpty ? l10n.settingsYourNameNotSet : email)
                      : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.title,
                ),
                Text(
                  deviceOnly ? l10n.authUseLocally : l10n.settingsSignedIn,
                  style: AppText.caption.copyWith(color: palette.inkFaint),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => askDisplayName(context, ref),
            child: Text(l10n.settingsEdit),
          ),
        ],
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: selected,
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          backgroundColor: selected ? palette.card : Colors.transparent,
          foregroundColor: selected ? palette.ink : palette.inkMuted,
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 3),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: AppText.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

/// A round green tick: the chosen one.
class _Tick extends StatelessWidget {
  final double size;

  const _Tick({required this.size});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: palette.accent),
      child: FaIcon(
        FontAwesomeIcons.check,
        size: size * 0.5,
        color: palette.onAccent,
      ),
    );
  }
}

/// A row in a single-choice list, with a round tick at its end.
class _ChoiceRow extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceRow({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.chip),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: AppText.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: palette.ink,
                    ),
                  ),
                ),
                const SizedBox(width: Insets.md),
                if (selected)
                  const _Tick(size: 24)
                else
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: palette.divider, width: 2),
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

class _LinkRow extends StatelessWidget {
  final AppGlyph icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  const _LinkRow({
    required this.icon,
    required this.title,
    this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.sunken,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: AppIcon(icon, color: palette.ink),
              ),
              const SizedBox(width: 14),
              Expanded(child: Text(title, style: AppText.bodyLarge)),
              if (value != null) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    value!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: AppText.caption.copyWith(color: palette.inkFaint),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              AppIcon(AppGlyph.chevron, color: palette.inkFaint),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeleteAccountButton extends ConsumerStatefulWidget {
  const _DeleteAccountButton();

  @override
  ConsumerState<_DeleteAccountButton> createState() =>
      _DeleteAccountButtonState();
}

class _DeleteAccountButtonState extends ConsumerState<_DeleteAccountButton> {
  bool _busy = false;

  Future<void> _delete() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final auth = ref.read(authRepositoryProvider);
    final database = ref.read(databaseProvider);
    final preferences = ref.read(sharedPreferencesProvider);
    final userId = auth.currentUser?.id;
    if (userId == null) return;

    final confirmed = await confirmAction(
      context,
      title: l10n.settingsDeleteAccountTitle,
      message: l10n.settingsDeleteAccountMessage,
      confirmLabel: l10n.settingsDeleteAccountConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _busy = true);
    // The server first: if it fails, nothing on the phone has been touched.
    final deleted = await auth.deleteAccount();
    if (deleted) {
      await database.deleteUserData(userId);
      await preferences.remove(weeklyMenuStorageKey(userId));
      await clearHomeWidget();
    } else if (mounted) {
      setState(() => _busy = false);
    }
    messenger.replaceSnackBar(
      SnackBar(
        content: Text(
          deleted ? l10n.settingsAccountDeleted : l10n.settingsDeleteFailed,
        ),
      ),
    );
    // On success the session is gone and the router returns to login, which
    // takes this screen with it — so there is no state left to reset.
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;

    return ListTile(
      leading: _busy
          ? SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2, color: error),
            )
          : AppIcon(AppGlyph.trash, color: error),
      title: Text(
        context.l10n.settingsDeleteAccount,
        style: TextStyle(color: error),
      ),
      onTap: _busy ? null : _delete,
    );
  }
}

/// The nine aisles, draggable into the order of the reader's own shop.
class _AisleOrderCard extends ConsumerWidget {
  const _AisleOrderCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final palette = context.palette;
    final order = ref.watch(aisleOrderProvider);

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ReorderableListView(
            shrinkWrap: true,
            // The card scrolls with the page; a nested scroll view would
            // fight it for the drag.
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            // onReorderItem rather than the deprecated onReorder: it hands
            // back a newIndex already adjusted for the removed item, so the
            // controller must not adjust it a second time.
            onReorderItem: (oldIndex, newIndex) => ref
                .read(aisleOrderProvider.notifier)
                .reorder(oldIndex, newIndex),
            children: [
              for (final (index, category) in order.indexed)
                ListTile(
                  key: ValueKey(category.name),
                  leading: Illustration(Art.of(category), size: 34),
                  title: Text(category.label(l10n)),
                  trailing: ReorderableDragStartListener(
                    index: index,
                    child: FaIcon(
                      FontAwesomeIcons.gripLines,
                      size: 15,
                      color: palette.inkFaint,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Insets.lg,
                  ),
                ),
            ],
          ),
          const Divider(height: 1),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: Insets.sm, top: Insets.xs),
              child: TextButton(
                onPressed: () => ref.read(aisleOrderProvider.notifier).reset(),
                child: Text(l10n.settingsAisleOrderReset),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
