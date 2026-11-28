import 'dart:math' as math;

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
import '../../data/repositories/recipe_repository.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../cooking/scale_ingredients.dart';
import '../recipes/recipe_thumbnail.dart';
import 'week_shop.dart';

/// Weekly meal plan screen matching Figma Screen 05 (`05 · План (седмица)`):
/// Large date-range + Display header, 7-day interactive week strip with dot
/// indicators, soft mint plan summary banner with "Add" CTA, day sections with
/// rich meal cards and dashed "Add meal" invite slots.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key});

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  int? _selectedOffset;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ShoppingListRepository.dayOf(DateTime.now());
    // Monday-based 7-day week containing today.
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - 1),
    );
    final weekDays = [
      for (var i = 0; i < 7; i++)
        DateTime(weekStart.year, weekStart.month, weekStart.day + i),
    ];
    final todayIndex = today.weekday - 1;
    final selectedIndex = _selectedOffset ?? todayIndex;

    final plannedAsync = ref.watch(plannedMealsProvider);
    final unplanned = ref.watch(unplannedMealsProvider).valueOrNull ?? const [];
    final cooked = ref.watch(cookedMealsProvider).valueOrNull ?? const [];

    final weekRange = _formatWeekRange(weekDays.first, weekDays.last, locale);

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(
          large: true,
          subtitle: weekRange,
          title: l10n.navPlan,
          trailing: [
            RoundIconButton(
              materialIcon: Icons.auto_awesome_outlined,
              foregroundColor: palette.tomato,
              tooltip: l10n.planShopWeek,
              onPressed: () => shopForTheWeek(context, ref),
            ),
          ],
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
              if (meal.plannedFor == null) continue;
              final day = ShoppingListRepository.dayOf(meal.plannedFor!);
              byDay.putIfAbsent(day, () => []).add(meal);
            }

            if (planned.isEmpty && unplanned.isEmpty && cooked.isEmpty) {
              return EmptyState(
                art: Art.cooking,
                icon: FontAwesomeIcons.calendarDays,
                title: l10n.planEmptyTitle,
                message: l10n.planEmptyMessage,
                actionLabel: l10n.planEmptyAction,
                actionIcon: FontAwesomeIcons.rectangleList,
                onAction: () => context.go('/lists'),
              );
            }

            // Order day sections starting from the selected day so tapping a
            // day in the strip brings it immediately into focus.
            final orderedDays = [
              for (var i = selectedIndex; i < 7; i++) weekDays[i],
              for (var i = 0; i < selectedIndex; i++) weekDays[i],
            ];

            final activePlanned = [
              for (final m in planned)
                if (m.cookedAt == null) m,
            ];

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                Insets.lg,
                Insets.sm,
                Insets.lg,
                120,
              ),
              children: [
                _WeekStrip(
                  days: weekDays,
                  selectedIndex: selectedIndex,
                  byDay: byDay,
                  locale: locale,
                  onSelect: (index) => setState(() => _selectedOffset = index),
                ),
                const SizedBox(height: Insets.lg2),
                _PlanSummaryCard(
                  activeMeals: activePlanned,
                  onAdd: () => shopForTheWeek(context, ref),
                ),
                const SizedBox(height: Insets.lg2),
                for (var i = 0; i < orderedDays.length; i++) ...[
                  if (i > 0) const SizedBox(height: Insets.lg2),
                  _DaySection(
                    day: orderedDays[i],
                    isToday: orderedDays[i] == today,
                    meals: byDay[orderedDays[i]] ?? const [],
                    showEmptyInvite:
                        i < 2 || (byDay[orderedDays[i]]?.isNotEmpty ?? false),
                  ),
                ],
                if (unplanned.isNotEmpty) ...[
                  const SizedBox(height: Insets.xl),
                  SectionLabel(
                    icon: FontAwesomeIcons.lightbulb,
                    label: l10n.planUnplanned,
                    count: unplanned.length,
                    color: palette.inkMuted,
                  ),
                  const SizedBox(height: Insets.md),
                  for (var i = 0; i < unplanned.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _MealCard(meal: unplanned[i], showDay: false),
                  ],
                ],
                if (cooked.isNotEmpty) ...[
                  const SizedBox(height: Insets.xl),
                  SectionLabel(
                    icon: FontAwesomeIcons.circleCheck,
                    label: l10n.planRecentlyCooked,
                    color: palette.inkMuted,
                  ),
                  const SizedBox(height: Insets.md),
                  for (var i = 0; i < cooked.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    _MealCard(meal: cooked[i], showDay: false),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  static String _formatWeekRange(DateTime start, DateTime end, String locale) {
    if (start.month == end.month) {
      return '${start.day} – ${DateFormat('d MMMM', locale).format(end)}';
    }
    return '${DateFormat('d MMM', locale).format(start)} – ${DateFormat('d MMM', locale).format(end)}';
  }
}

/// 7-day horizontal strip matching Figma Screen 05 (`Week strip`, node `6:573`).
class _WeekStrip extends StatelessWidget {
  final List<DateTime> days;
  final int selectedIndex;
  final Map<DateTime, List<Meal>> byDay;
  final String locale;
  final ValueChanged<int> onSelect;

  const _WeekStrip({
    required this.days,
    required this.selectedIndex,
    required this.byDay,
    required this.locale,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        for (var i = 0; i < days.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _DayPill(
              day: days[i],
              selected: i == selectedIndex,
              mealCount: byDay[days[i]]?.length ?? 0,
              locale: locale,
              palette: palette,
              onTap: () => onSelect(i),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayPill extends StatelessWidget {
  final DateTime day;
  final bool selected;
  final int mealCount;
  final String locale;
  final AppPalette palette;
  final VoidCallback onTap;

  const _DayPill({
    required this.day,
    required this.selected,
    required this.mealCount,
    required this.locale,
    required this.palette,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final rawWeekday = DateFormat('E', locale).format(day).replaceAll('.', '');
    final weekday = rawWeekday.isEmpty
        ? ''
        : '${rawWeekday[0].toUpperCase()}${rawWeekday.substring(1, math.min(rawWeekday.length, 2))}';
    final dotCount = mealCount > 0 ? math.min(mealCount, 3) : 1;
    final dotColor = selected
        ? Colors.white.withValues(alpha: mealCount > 0 ? 1.0 : 0.4)
        : (mealCount > 0 ? palette.tomato : palette.divider);

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.reduceMotion ? Duration.zero : Motion.fast,
        curve: Motion.enter,
        height: 72,
        padding: const EdgeInsets.only(top: 10, bottom: 8),
        decoration: BoxDecoration(
          color: selected ? palette.accent : palette.card,
          borderRadius: BorderRadius.circular(Radii.card),
          border: selected ? null : Border.all(color: palette.divider),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              weekday,
              maxLines: 1,
              style: AppText.caption.copyWith(
                color: selected ? palette.onAccent : palette.inkMuted,
              ),
            ),
            Text(
              '${day.day}',
              style: AppText.headline.copyWith(
                color: selected ? palette.onAccent : palette.ink,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var d = 0; d < dotCount; d++) ...[
                  if (d > 0) const SizedBox(width: 3),
                  Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: dotColor,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft mint summary banner matching Figma Screen 05 (`Plan summary`, node `6:610`).
class _PlanSummaryCard extends ConsumerWidget {
  final List<Meal> activeMeals;
  final VoidCallback onAdd;

  const _PlanSummaryCard({required this.activeMeals, required this.onAdd});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;

    var totalIngredients = 0;
    var unchecked = 0;
    for (final meal in activeMeals) {
      final products =
          ref.watch(mealProductsProvider(meal.id)).valueOrNull ?? const [];
      totalIngredients += products.length;
      unchecked += products.where((p) => !p.isChecked).length;
    }

    return Container(
      padding: const EdgeInsets.all(Insets.lg),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(
              Icons.shopping_cart_outlined,
              size: 22,
              color: palette.accent,
            ),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.planSummaryHeader(activeMeals.length, totalIngredients),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(color: palette.ink),
                ),
                Text(
                  l10n.planSummaryMissing(unchecked),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: palette.accentPressed),
                ),
              ],
            ),
          ),
          const SizedBox(width: Insets.sm),
          PressScale(
            child: FilledButton(
              onPressed: onAdd,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
                textStyle: AppText.bodyStrong.copyWith(fontFamily: 'Manrope'),
              ),
              child: Text(l10n.actionAdd),
            ),
          ),
        ],
      ),
    );
  }
}

/// One day section with its planned meals and dashed "Add meal" invite slot.
class _DaySection extends ConsumerWidget {
  final DateTime day;
  final bool isToday;
  final List<Meal> meals;
  final bool showEmptyInvite;

  const _DaySection({
    required this.day,
    required this.isToday,
    required this.meals,
    required this.showEmptyInvite,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final rawDate = DateFormat('EEEE, d MMM', locale).format(day);
    final heading = rawDate.isEmpty
        ? ''
        : '${rawDate[0].toUpperCase()}${rawDate.substring(1)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(heading, style: AppText.headline.copyWith(color: palette.ink)),
            if (isToday) ...[
              const SizedBox(width: Insets.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: palette.tomatoSoft,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
                child: Text(
                  l10n.planToday,
                  style: AppText.caption.copyWith(color: palette.tomato),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        for (var i = 0; i < meals.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _MealCard(meal: meals[i], showDay: true),
        ],
        if (meals.isEmpty || (showEmptyInvite && meals.length < 2)) ...[
          if (meals.isNotEmpty) const SizedBox(height: 10),
          _EmptyMealSlot(onTap: () => _assignOrCreate(context, ref)),
        ],
      ],
    );
  }

  Future<void> _assignOrCreate(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final repo = ref.read(shoppingListRepositoryProvider);
    final ideas = await repo.watchUnplannedMeals(userId).first;
    if (!context.mounted) return;

    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateText = DateFormat('EEEE d MMM', locale).format(day);

    if (ideas.isNotEmpty) {
      final mealId = await showAppSheet<String>(
        context: context,
        title: l10n.planCookOnDay(dateText),
        subtitle: l10n.planPickMeal,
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
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.add_rounded, size: 20),
                title: Text(l10n.mealNewTitle),
                onTap: () => Navigator.pop(context, '__new__'),
              ),
            ],
          ),
        ),
      );

      if (mealId == null || !context.mounted) return;
      if (mealId != '__new__') {
        await repo.planMeal(mealId, day);
        return;
      }
    }

    // Create a new meal on the active/newest list and plan it straight onto [day].
    final lists = await repo.watchLists(userId).first;
    if (!context.mounted) return;
    if (lists.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).replaceSnackBar(SnackBar(content: Text(l10n.shareNoLists)));
      return;
    }

    final name = await promptForText(
      context,
      title: l10n.mealNewTitle,
      hint: l10n.mealNewHint,
      confirmLabel: l10n.actionCreate,
    );
    if (name == null || name.trim().isEmpty) return;

    final createdId = await repo.createMeal(lists.first.id, name.trim());
    await repo.planMeal(createdId, day);
  }
}

/// Dashed invite card ("Добави ястие") matching Figma Screen 05 (node `6:674`).
class _EmptyMealSlot extends StatelessWidget {
  final VoidCallback onTap;

  const _EmptyMealSlot({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return CustomPaint(
      painter: _DashedRRectPainter(
        color: palette.divider,
        radius: Radii.card,
        strokeWidth: 1.5,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.card),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(Insets.md),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.sunken,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  child: Icon(
                    Icons.add_rounded,
                    size: 20,
                    color: palette.inkMuted,
                  ),
                ),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.planSlotMeal,
                        style: AppText.caption.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                      Text(
                        l10n.planAddMealSlot,
                        style: AppText.bodyStrong.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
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

class _DashedRRectPainter extends CustomPainter {
  final Color color;
  final double radius;
  final double strokeWidth;

  const _DashedRRectPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset(strokeWidth / 2, strokeWidth / 2) &
          Size(size.width - strokeWidth, size.height - strokeWidth),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 6.0;
    const gap = 5.0;

    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color ||
      old.radius != radius ||
      old.strokeWidth != strokeWidth;
}

/// Planned meal card matching Figma Screen 05 (`Meal/Обяд`, node `6:629`).
class _MealCard extends ConsumerWidget {
  final Meal meal;
  final bool showDay;

  const _MealCard({required this.meal, required this.showDay});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final products =
        ref.watch(mealProductsProvider(meal.id)).valueOrNull ?? const [];
    final recipes =
        ref.watch(_mealRecipesProvider(meal.id)).valueOrNull ?? const [];
    final firstRecipe = recipes.firstOrNull;
    final details = firstRecipe == null
        ? null
        : RecipeRepository.decodeDetails(firstRecipe.details);

    final checked = products.where((p) => p.isChecked).length;
    final cookedAt = meal.cookedAt;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final detailParts = <String>[];
    if (cookedAt != null) {
      detailParts.add(
        l10n.planCookedOn(DateFormat('EEEE d MMM', locale).format(cookedAt)),
      );
    } else {
      if (details != null && details.minutes > 0) {
        detailParts.add(l10n.cookModeMinutes(details.minutes));
      }
      final srv = details == null ? null : baseServings(details.servings);
      if (srv != null) {
        detailParts.add(l10n.cookModeServingsCount(srv));
      }
      if (detailParts.isEmpty) {
        detailParts.add(
          products.isEmpty
              ? l10n.planNoIngredients
              : l10n.planBought(checked, products.length),
        );
      }
    }

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      onTap: () =>
          context.push('/list/${meal.listId}/meal/${meal.id}', extra: meal),
      child: Row(
        children: [
          RecipeThumbnail(
            url: firstRecipe?.thumbnailUrl ?? '',
            isVideo: firstRecipe?.sourceType == RecipeSourceType.video,
            width: 48,
            height: 48,
            radius: Radii.md,
            seed: meal.id,
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.planSlotMeal,
                  maxLines: 1,
                  style: AppText.caption.copyWith(color: palette.inkMuted),
                ),
                Text(
                  meal.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(color: palette.ink),
                ),
                Text(
                  detailParts.join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: palette.inkMuted),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.more_vert_rounded,
              size: 20,
              color: palette.inkFaint,
            ),
            tooltip: l10n.mealActions,
            onPressed: () => _actions(context, ref),
          ),
        ],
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
  final today = ShoppingListRepository.dayOf(DateTime.now());
  final weekStart = DateTime(
    today.year,
    today.month,
    today.day - (today.weekday - 1),
  );
  return ref
      .watch(shoppingListRepositoryProvider)
      .watchPlannedMeals(userId, weekStart);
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

final _mealRecipesProvider = StreamProvider.family<List<Recipe>, String>((
  ref,
  mealId,
) {
  return ref.watch(recipeRepositoryProvider).watchRecipesForMeal(mealId);
});
