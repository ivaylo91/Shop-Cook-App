import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/design.dart';
import '../../core/local_notifications.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../core/settings.dart';
import '../shopping/category_label.dart';
import '../shopping/product_category.dart';
import '../voice/voice_capture.dart';

/// Things the user has at home. Recipe imports and the week's shop leave
/// these off, so the olive oil in the cupboard is not bought again because
/// a recipe mentioned it.
///
/// Anything can carry a use-by date. Dated things come first, soonest at
/// the top, with a reminder the morning before (use_by_reminders.dart) and
/// recipe ideas one tap away: the yoghurt gets used, not thrown out.
class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _controller.text.trim();
    final userId = ref.read(currentUserIdProvider);
    if (name.isEmpty || userId == null) return;
    await ref.read(databaseProvider).addToPantry(userId, name);
    if (!mounted) return;
    _controller.clear();
    _focus.requestFocus();
  }

  Future<void> _actions(PantryItem item) async {
    // Otherwise the add field takes focus back, and the keyboard with it,
    // once the sheet and the date picker close.
    _focus.unfocus();
    final l10n = context.l10n;
    final action = await showAppSheet<String>(
      context: context,
      title: item.name,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.calendarDay, size: 16),
            title: Text(item.useBy == null ? l10n.useBySet : l10n.useByChange),
            onTap: () => Navigator.pop(context, 'date'),
          ),
          if (item.useBy != null)
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.calendarXmark, size: 16),
              title: Text(l10n.useByClear),
              onTap: () => Navigator.pop(context, 'clear'),
            ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.utensils, size: 16),
            title: Text(l10n.cookWith(item.name)),
            onTap: () => Navigator.pop(context, 'ideas'),
          ),
          ListTile(
            leading: const AppIcon(AppGlyph.trash),
            title: Text(l10n.actionRemove),
            onTap: () => Navigator.pop(context, 'remove'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    final db = ref.read(databaseProvider);
    switch (action) {
      case 'date':
        await _pickDate(item);
      case 'clear':
        await db.setPantryUseBy(item.userId, item.key, null);
      case 'ideas':
        _ideas(item);
      case 'remove':
        await db.removeFromPantry(item.userId, item.key);
    }
  }

  Future<void> _pickDate(PantryItem item) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final last = today.add(const Duration(days: 730));
    final saved = item.useBy;
    final initial = saved == null
        ? today.add(const Duration(days: 3))
        : saved.isBefore(today)
        ? today
        : saved.isAfter(last)
        ? last
        : saved;
    final day = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: last,
      helpText: context.l10n.useByPickerTitle,
    );
    if (day == null || !mounted) return;
    await ref.read(databaseProvider).setPantryUseBy(item.userId, item.key, day);
    // The reminder is what the date is for; asked when the first is set.
    await LocalNotifications.askPermission();
  }

  void _ideas(PantryItem item) {
    context.push(
      '/ingredient-recipes',
      extra: (name: item.name, mealId: null, mealName: null),
    );
  }

  void _cookWithSoon(List<PantryItem> items) {
    final name = items.take(3).map((item) => item.name).join(', ');
    context.push(
      '/ingredient-recipes',
      extra: (name: name, mealId: null, mealName: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final items = [...?ref.watch(pantryProvider).valueOrNull]
      ..sort(_soonestFirst);
    final tomorrow = DateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 1)),
    );
    final soon = items
        .where(
          (item) =>
              item.useBy != null &&
              !DateUtils.dateOnly(item.useBy!).isAfter(tomorrow),
        )
        .toList();
    final aisles = <ProductCategory, List<PantryItem>>{};
    for (final item in items) {
      aisles.putIfAbsent(categorize(item.name), () => []).add(item);
    }
    final order = ref.watch(aisleOrderProvider);

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Text(
                l10n.pantryTitle,
                style: AppText.displayMedium.copyWith(color: palette.ink),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.pantryDescription,
                style: AppText.body.copyWith(color: palette.inkMuted),
              ),
              if (soon.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: palette.dangerSoft,
                    borderRadius: BorderRadius.circular(Radii.card),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          AppIcon(AppGlyph.bell, color: palette.danger),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l10n.pantryUseSoon,
                              style: AppText.title,
                            ),
                          ),
                          Text(
                            '${soon.length}',
                            style: AppText.caption.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      for (final item in soon.take(3))
                        InkWell(
                          onTap: () => _actions(item),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 7),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    item.name,
                                    style: AppText.bodyLarge,
                                  ),
                                ),
                                _UseByLabel(day: item.useBy!, locale: locale),
                              ],
                            ),
                          ),
                        ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: () => _cookWithSoon(soon),
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.danger,
                          foregroundColor: palette.onDanger,
                        ),
                        icon: AppIcon(
                          AppGlyph.sparkles,
                          color: palette.onDanger,
                        ),
                        label: Text(l10n.pantryCookWithThese),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(Radii.pill),
                  border: Border.all(color: palette.divider),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _add,
                      tooltip: l10n.actionAdd,
                      icon: const AppIcon(AppGlyph.plus),
                    ),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        focusNode: _focus,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _add(),
                        decoration: InputDecoration(
                          hintText: l10n.pantryAddHint,
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: () async {
                        final spoken = await captureSpeech(context);
                        if (!mounted ||
                            spoken == null ||
                            spoken.trim().isEmpty) {
                          return;
                        }
                        _controller.text = spoken.trim();
                        _focus.requestFocus();
                      },
                      tooltip: l10n.voiceTooltip,
                      style: IconButton.styleFrom(
                        backgroundColor: palette.sunken,
                        foregroundColor: palette.ink,
                      ),
                      icon: const AppIcon(AppGlyph.mic),
                    ),
                  ],
                ),
              ),
              if (items.isEmpty) ...[
                const SizedBox(height: 16),
                InlineNote(message: l10n.pantryEmptyMessage),
              ],
              for (final category in order)
                if (aisles[category] case final group?) ...[
                  const SizedBox(height: 20),
                  SectionLabel(
                    icon: category.icon,
                    art: Art.of(category),
                    tile: palette.aisleTile(category),
                    label: category.label(l10n),
                    color: palette.aisle(category),
                    count: group.length,
                  ),
                  const SizedBox(height: 20),
                  AppCardList(
                    showDividers: false,
                    children: [
                      for (final item in group)
                        ListTile(
                          key: ValueKey(item.key),
                          title: Text(item.name),
                          onTap: () => _actions(item),
                          trailing: item.useBy == null
                              ? OutlinedButton(
                                  onPressed: () => _pickDate(item),
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size(0, 30),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    side: BorderSide(color: palette.divider),
                                    textStyle: AppText.caption,
                                  ),
                                  child: Text(l10n.useBySet),
                                )
                              : CountPill(
                                  label: _useByText(
                                    context,
                                    item.useBy!,
                                    locale,
                                  ),
                                  color: soon.contains(item)
                                      ? palette.danger
                                      : null,
                                ),
                        ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Dated things first, soonest at the top; the rest by name.
int _soonestFirst(PantryItem a, PantryItem b) {
  final (x, y) = (a.useBy, b.useBy);
  if (x != null && y != null) return x.compareTo(y);
  if (x != null) return -1;
  if (y != null) return 1;
  return a.name.toLowerCase().compareTo(b.name.toLowerCase());
}

/// "Use by tomorrow", in red from the day before.
class _UseByLabel extends StatelessWidget {
  final DateTime day;
  final String locale;

  const _UseByLabel({required this.day, required this.locale});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final tomorrow = DateUtils.dateOnly(
      DateTime.now().add(const Duration(days: 1)),
    );
    final soon = !DateUtils.dateOnly(day).isAfter(tomorrow);
    final text = _useByText(context, day, locale);
    return Text(
      text,
      style: AppText.caption.copyWith(
        color: soon ? Theme.of(context).colorScheme.error : palette.inkMuted,
        fontWeight: soon ? FontWeight.w600 : null,
      ),
    );
  }
}

String _useByText(BuildContext context, DateTime day, String locale) {
  final l10n = context.l10n;
  final today = DateUtils.dateOnly(DateTime.now());
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  if (day.isBefore(today)) return l10n.useByPast;
  if (DateUtils.isSameDay(day, today)) return l10n.useByToday;
  if (DateUtils.isSameDay(day, tomorrow)) return l10n.useByTomorrow;
  return l10n.useByOn(DateFormat('EEE d MMM', locale).format(day));
}

/// What the signed-in user has at home.
final pantryProvider = StreamProvider<List<PantryItem>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(databaseProvider).watchPantry(userId);
});
