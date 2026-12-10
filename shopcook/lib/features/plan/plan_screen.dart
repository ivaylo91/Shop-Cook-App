import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import 'week_shop.dart';

/// The week ahead: which meal is cooked on which day.
///
/// The app is called ShopCook and until now it only shopped. Meals already
/// existed as a first-class thing with their own ingredients and recipe, so
/// this is mostly a second view of data that was already there — what it adds
/// is a reason to open the app on a day you are not in a supermarket.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  int _selectedDay = 0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ShoppingListRepository.dayOf(DateTime.now());
    final dates = List.generate(
      7,
      (i) => DateTime(today.year, today.month, today.day + i),
    );
    final last = dates.last;
    final startLabel = DateFormat(
      today.month == last.month ? 'd' : 'd MMM',
      locale,
    ).format(today);
    final range = '$startLabel – ${DateFormat('d MMMM', locale).format(last)}';
    final plannedAsync = ref.watch(plannedMealsProvider);
    final unplanned = ref.watch(unplannedMealsProvider).valueOrNull ?? const [];
    final cooked = ref.watch(cookedMealsProvider).valueOrNull ?? const [];

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _WeekHeader(
          range: range,
          canShop:
              plannedAsync.valueOrNull?.any((m) => m.cookedAt == null) ?? false,
          onShop: () => shopForTheWeek(context, ref),
        ),
        body: plannedAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(Insets.lg),
            child: SkeletonRows(count: 4),
          ),
          error: (_, __) => ErrorState(
            title: l10n.planError,
            onRetry: () => ref.invalidate(plannedMealsProvider),
          ),
          data: (planned) {
            final byDay = <DateTime, List<Meal>>{};
            for (final meal in planned) {
              final day = ShoppingListRepository.dayOf(meal.plannedFor!);
              byDay.putIfAbsent(day, () => []).add(meal);
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      for (final (i, date) in dates.indexed) ...[
                        if (i > 0) const SizedBox(width: 5),
                        Expanded(
                          child: _DayButton(
                            day: date,
                            locale: locale,
                            selected: i == _selectedDay,
                            hasMeal: byDay.containsKey(date),
                            onTap: () {
                              setState(() => _selectedDay = i);
                            },
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),
                  for (final (i, date) in dates.indexed)
                    if (i == _selectedDay || byDay.containsKey(date))
                      _DaySection(
                        day: date,
                        isToday: i == 0,
                        meals: byDay[date] ?? const [],
                        hasIdeas: unplanned.isNotEmpty,
                      ),
                  if (unplanned.isNotEmpty) ...[
                    const SizedBox(height: Insets.xl),
                    SectionLabel(
                      icon: FontAwesomeIcons.lightbulb,
                      label: l10n.planUnplanned,
                      count: unplanned.length,
                      color: palette.inkMuted,
                    ),
                    const SizedBox(height: Insets.md),
                    AppCardList(
                      tint: palette.inkMuted,
                      dividerIndent: Insets.lg,
                      children: [
                        for (final meal in unplanned)
                          _MealRow(meal: meal, showDay: false),
                      ],
                    ),
                  ],
                  if (cooked.isNotEmpty) ...[
                    const SizedBox(height: Insets.xl),
                    SectionLabel(
                      icon: FontAwesomeIcons.circleCheck,
                      label: l10n.planRecentlyCooked,
                      color: palette.inkMuted,
                    ),
                    const SizedBox(height: Insets.md),
                    AppCardList(
                      tint: palette.inkMuted,
                      dividerIndent: Insets.lg,
                      children: [
                        for (final meal in cooked)
                          _MealRow(meal: meal, showDay: false),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _WeekHeader extends StatelessWidget implements PreferredSizeWidget {
  final String range;
  final bool canShop;
  final VoidCallback onShop;

  const _WeekHeader({
    required this.range,
    required this.canShop,
    required this.onShop,
  });

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    range,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: palette.inkFaint),
                  ),
                  Text(
                    context.l10n.planThisWeek,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.displayMedium.copyWith(color: palette.ink),
                  ),
                ],
              ),
            ),
            if (canShop)
              FilledButton.tonalIcon(
                onPressed: onShop,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accentSoft,
                  foregroundColor: palette.onAccentSoft,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                ),
                icon: AppIcon(AppGlyph.cart, color: palette.onAccentSoft),
                label: Text(context.l10n.planShopWeekShort),
              ),
          ],
        ),
      ),
    );
  }
}

class _DayButton extends StatelessWidget {
  final DateTime day;
  final String locale;
  final bool selected;
  final bool hasMeal;
  final VoidCallback onTap;

  const _DayButton({
    required this.day,
    required this.locale,
    required this.selected,
    required this.hasMeal,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: selected,
      label: DateFormat('EEEE d MMMM', locale).format(day),
      excludeSemantics: true,
      button: true,
      child: Material(
        color: selected ? palette.hero : palette.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? palette.hero : palette.divider),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: Column(
              children: [
                Text(
                  DateFormat('EEE', locale).format(day),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(
                    color: selected ? palette.onHero : palette.inkFaint,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  DateFormat('d', locale).format(day),
                  style: AppText.title.copyWith(
                    color: selected ? palette.onHero : palette.ink,
                  ),
                ),
                const SizedBox(height: 4),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: hasMeal
                        ? (selected ? palette.saffron : palette.accent)
                        : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox.square(dimension: 6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One day, with whatever is cooked on it.
class _DaySection extends ConsumerWidget {
  final DateTime day;
  final bool isToday;
  final List<Meal> meals;

  /// Whether there is anything to assign; without ideas the "plan a meal"
  /// affordance would open an empty sheet.
  final bool hasIdeas;

  const _DaySection({
    required this.day,
    required this.isToday,
    required this.meals,
    required this.hasIdeas,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final tint = isToday ? palette.accent : palette.ink;

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                // Locale-aware: the day names are the most visible thing on
                // this screen, and DateFormat defaults to en_US otherwise.
                isToday
                    ? l10n.planToday
                    : DateFormat('EEEE', locale).format(day),
                style: AppText.title.copyWith(color: tint),
              ),
              const SizedBox(width: Insets.sm),
              Text(
                DateFormat(isToday ? 'EEE d' : 'd MMM', locale).format(day),
                style: AppText.caption.copyWith(color: palette.inkFaint),
              ),
              const Spacer(),
              if (hasIdeas && meals.isNotEmpty)
                IconButton(
                  icon: const FaIcon(FontAwesomeIcons.plus, size: 14),
                  tooltip: l10n.planAddForDay,
                  onPressed: () => _assign(context, ref),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (meals.isEmpty)
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: hasIdeas
                    ? () => _assign(context, ref)
                    : () => context.go('/lists'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.accent,
                  alignment: AlignmentDirectional.centerStart,
                  minimumSize: const Size.fromHeight(54),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                icon: AppIcon(AppGlyph.plus, color: palette.accent),
                label: Text(
                  hasIdeas ? l10n.planAddForDay : l10n.planEmptyAction,
                ),
              ),
            )
          else
            AppCardList(
              showDividers: false,
              children: [
                for (final meal in meals) _MealRow(meal: meal, showDay: true),
              ],
            ),
        ],
      ),
    );
  }

  Future<void> _assign(BuildContext context, WidgetRef ref) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final ideas = await ref
        .read(shoppingListRepositoryProvider)
        .watchUnplannedMeals(userId)
        .first;
    if (!context.mounted || ideas.isEmpty) return;

    final locale = Localizations.localeOf(context).toLanguageTag();
    final mealId = await showAppSheet<String>(
      context: context,
      title: context.l10n.planCookOnDay(
        DateFormat('EEEE d MMM', locale).format(day),
      ),
      subtitle: context.l10n.planPickMeal,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final meal in ideas)
              ListTile(
                leading: const FaIcon(FontAwesomeIcons.utensils, size: 17),
                title: Text(meal.name),
                onTap: () => Navigator.pop(context, meal.id),
              ),
          ],
        ),
      ),
    );

    if (mealId == null) return;
    await ref.read(shoppingListRepositoryProvider).planMeal(mealId, day);
  }
}

/// A planned meal, with how far through its shopping you are.
class _MealRow extends ConsumerWidget {
  final Meal meal;
  final bool showDay;

  const _MealRow({required this.meal, required this.showDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final picture = dishArt(meal.name, palette);
    final products =
        ref.watch(mealProductsProvider(meal.id)).valueOrNull ?? const [];
    final checked = products.where((p) => p.isChecked).length;

    final l10n = context.l10n;
    final cookedAt = meal.cookedAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final detail = cookedAt != null
        ? l10n.planCookedOn(DateFormat('EEEE d MMM', locale).format(cookedAt))
        : products.isEmpty
        ? l10n.planNoIngredients
        : l10n.planBought(checked, products.length);

    return InkWell(
      onTap: () =>
          context.push('/list/${meal.listId}/meal/${meal.id}', extra: meal),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            IllustrationTile(
              picture.art,
              size: 56,
              imageSize: 48,
              color: picture.tile,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.title,
                  ),
                  Text(
                    detail,
                    style: AppText.caption.copyWith(color: palette.inkFaint),
                  ),
                  if (products.isNotEmpty && cookedAt == null) ...[
                    const SizedBox(height: 5),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 180),
                      child: AppProgressBar(
                        done: checked,
                        total: products.length,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: AppIcon(AppGlyph.more, color: palette.inkFaint),
              tooltip: l10n.mealActions,
              onPressed: () => _actions(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final action = await showAppSheet<String>(
      context: context,
      title: meal.name,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (meal.cookedAt == null)
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.circleCheck, size: 16),
              title: Text(l10n.mealMarkCooked),
              onTap: () => Navigator.pop(context, 'cooked'),
            )
          else
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.rotateLeft, size: 16),
              title: Text(l10n.mealUnmarkCooked),
              onTap: () => Navigator.pop(context, 'uncooked'),
            ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.calendarDay, size: 16),
            title: Text(showDay ? l10n.mealMoveDay : l10n.mealGiveDay),
            onTap: () => Navigator.pop(context, 'pick'),
          ),
          if (showDay)
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.calendarXmark, size: 16),
              title: Text(l10n.mealClearDay),
              onTap: () => Navigator.pop(context, 'clear'),
            ),
        ],
      ),
    );

    if (action == null || !context.mounted) return;
    final repository = ref.read(shoppingListRepositoryProvider);

    if (action == 'cooked') {
      await markMealCooked(context, ref, meal);
      return;
    }
    if (action == 'uncooked') {
      // Back on its list. Its ingredients stay cleared: they were bought.
      await repository.undoCooked(CookedMeal(mealId: meal.id, productIds: []));
      return;
    }
    if (action == 'clear') {
      await repository.planMeal(meal.id, null);
      return;
    }

    final today = ShoppingListRepository.dayOf(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: meal.plannedFor ?? today,
      firstDate: DateTime(today.year, today.month, today.day - 30),
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: l10n.mealCookOn(meal.name),
    );

    if (picked == null) return;
    await repository.planMeal(meal.id, picked);
  }
}

/// Marks [meal] cooked, with an undo. Shared by every screen that offers
/// the action on a meal.
Future<void> markMealCooked(
  BuildContext context,
  WidgetRef ref,
  Meal meal,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final repository = ref.read(shoppingListRepositoryProvider);

  final cooked = await repository.markCooked(meal.id);
  messenger.replaceSnackBar(
    SnackBar(
      content: Text(l10n.mealCooked(meal.name)),
      action: SnackBarAction(
        label: l10n.actionUndo,
        onPressed: () => repository.undoCooked(cooked),
      ),
    ),
  );
}

final plannedMealsProvider = StreamProvider<List<Meal>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref
      .watch(shoppingListRepositoryProvider)
      .watchPlannedMeals(userId, DateTime.now());
});

final unplannedMealsProvider = StreamProvider<List<Meal>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(shoppingListRepositoryProvider).watchUnplannedMeals(userId);
});

final cookedMealsProvider = StreamProvider<List<Meal>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(shoppingListRepositoryProvider).watchCookedMeals(userId);
});

final mealProductsProvider = StreamProvider.family<List<Product>, String>((
  ref,
  mealId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchProductsForMeal(mealId);
});
