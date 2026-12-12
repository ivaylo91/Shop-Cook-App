import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/localization.dart';
import '../../core/ui/ui.dart';
import 'menu_catalog.dart';
import 'menu_setup_screen.dart';
import 'menu_ui.dart';
import 'weekly_menu.dart';

class WeeklyMenuScreen extends ConsumerStatefulWidget {
  const WeeklyMenuScreen({super.key});

  @override
  ConsumerState<WeeklyMenuScreen> createState() => _WeeklyMenuScreenState();
}

class _WeeklyMenuScreenState extends ConsumerState<WeeklyMenuScreen> {
  int _day = 0;

  Future<void> _setup(MenuChoices choices, {bool rebuild = false}) async {
    final old = ref.read(weeklyMenuProvider);
    await Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        builder: (_) => MenuSetupScreen(initial: choices, rebuild: rebuild),
      ),
    );
    if (mounted && old != ref.read(weeklyMenuProvider)) {
      setState(() => _day = 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    final menu = ref.watch(weeklyMenuProvider);
    if (menu == null || menu.expired) {
      return Scaffold(
        backgroundColor: colors.ground,
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            const MenuHero(height: 260),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.menuEmptyTitle,
                    style: menuText(colors.text, 30, 36),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.menuEmptyIntro,
                    style: menuText(colors.sub, 16, 24),
                  ),
                  const SizedBox(height: 24),
                  _feature(
                    colors,
                    MenuSlot.breakfast,
                    'wallet',
                    l10n.menuFeatureBudget,
                    l10n.menuFeatureBudgetInfo,
                  ),
                  _feature(
                    colors,
                    MenuSlot.lunch,
                    'leaf',
                    l10n.menuFeatureSkip,
                    l10n.menuFeatureSkipInfo,
                  ),
                  _feature(
                    colors,
                    MenuSlot.dinner,
                    'cart',
                    l10n.menuFeatureList,
                    l10n.menuFeatureListInfo,
                  ),
                  const SizedBox(height: 12),
                  MenuButton(
                    l10n.menuStart,
                    icon: 'sparkles',
                    onPressed: () =>
                        _setup(menu?.choices ?? const MenuChoices()),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: colors.link),
                    onPressed: () => context.push('/plan/manual'),
                    child: Text(l10n.menuManual),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final date = menuDate(menu.start, _day);
    final meals = menu.day(_day);
    final cost = meals.fold(
      0,
      (total, meal) => total + menuRecipeCost(meal, menu.choices),
    );
    final savings = menu.savings;
    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 44),
        child: Column(
          children: [
            MenuHeader(
              title: l10n.menuYourWeek,
              subtitle:
                  '${context.menuRange(menu.start, menuDate(menu.start, 6))}  ·  ${l10n.menuPeopleCount(menu.choices.people)}',
              actions: [
                MenuIconButton(
                  icon: 'refresh',
                  label: l10n.menuRebuild,
                  onPressed: () => _setup(menu.choices, rebuild: true),
                ),
                MenuIconButton(
                  icon: 'cart',
                  label: l10n.menuShoppingTitle,
                  onPressed: () => context.go('/weekly-shopping'),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  _BudgetSummary(menu: menu),
                  const SizedBox(height: 16),
                  _DayTabs(
                    menu: menu,
                    day: _day,
                    onSelect: (day) => setState(() => _day = day),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          DateFormat('EEEE', context.menuLocale).format(date),
                          style: menuText(colors.text, 18, 24, FontWeight.w500),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${l10n.menuMealCount(meals.length)}  ·  ${context.menuCost(cost)}',
                          textAlign: TextAlign.end,
                          style: menuText(colors.sub, 14, 20),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (final meal in meals)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _MealCard(meal: meal, choices: menu.choices),
                    ),
                  const SizedBox(height: 4),
                  _MenuLink(
                    icon: 'sparkles',
                    label: savings > 0
                        ? l10n.menuOffersSummary(context.menuCost(savings))
                        : l10n.menuStoreOffers,
                    onTap: () => context.go('/weekly-shopping/offers'),
                    tinted: true,
                  ),
                  const SizedBox(height: 12),
                  _MenuLink(
                    icon: 'calendar',
                    label: l10n.menuOverview,
                    onTap: () => context.push('/plan/overview'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: colors.link),
                    onPressed: () => context.push('/plan/manual'),
                    child: Text(l10n.menuManual),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _feature(
    MenuColors colors,
    MenuSlot slot,
    String icon,
    String title,
    String subtitle,
  ) {
    final (background, foreground) = colors.meal(slot);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(child: MenuIcon(icon, color: foreground)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: menuText(colors.text, 14, 20, FontWeight.w500),
                ),
                Text(subtitle, style: menuText(colors.sub, 12, 16)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuLink extends StatelessWidget {
  const _MenuLink({
    required this.icon,
    required this.label,
    required this.onTap,
    this.tinted = false,
  });

  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final (background, foreground) = colors.meal(MenuSlot.lunch);
    final ink = tinted ? foreground : colors.sub;
    return Material(
      color: tinted ? background : colors.card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              MenuIcon(icon, color: ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: menuText(ink, 14, 20, FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              MenuIcon('chevron', color: ink),
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetSummary extends StatelessWidget {
  const _BudgetSummary({required this.menu});

  final WeeklyMenu menu;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final budget = menu.choices.budget;
    final total = menu.cost;
    final l10n = context.l10n;
    return Container(
      decoration: BoxDecoration(
        color: colors.brand,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              const MenuIcon('wallet', color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l10n.menuBudgetSummary(
                    context.menuCost(total),
                    context.menuMoney(budget),
                  ),
                  style: menuText(Colors.white, 18, 24, FontWeight.w500),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                flex: 0,
                child: Text(
                  l10n.menuBudgetLeft(context.menuCost(budget - total)),
                  style: menuText(
                    const Color(0xFFDEEBE4),
                    12,
                    16,
                    FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: (total / budget).clamp(0, 1),
            minHeight: 8,
            borderRadius: BorderRadius.circular(12),
            backgroundColor: const Color(0xFF1D6542),
            color: MenuColors.gold,
          ),
        ],
      ),
    );
  }
}

class _DayTabs extends StatelessWidget {
  const _DayTabs({
    required this.menu,
    required this.day,
    required this.onSelect,
  });

  final WeeklyMenu menu;
  final int day;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return Row(
      children: [
        for (var index = 0; index < 7; index++) ...[
          if (index > 0) const SizedBox(width: 5.67),
          Expanded(
            child: Semantics(
              selected: day == index,
              button: true,
              label: DateFormat(
                'EEEE d MMMM',
                context.menuLocale,
              ).format(menuDate(menu.start, index)),
              excludeSemantics: true,
              onTap: () => onSelect(index),
              child: Material(
                color: day == index ? MenuColors.primary : colors.card,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: day == index ? MenuColors.primary : colors.line,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          DateFormat(
                            'EEE',
                            context.menuLocale,
                          ).format(menuDate(menu.start, index)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: menuText(
                            day == index ? Colors.white : colors.sub,
                            12,
                            16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${menuDate(menu.start, index).day}',
                          style: menuText(
                            day == index ? Colors.white : colors.text,
                            18,
                            24,
                            FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({required this.meal, required this.choices});

  final MenuRecipe meal;
  final MenuChoices choices;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final (background, foreground) = colors.meal(meal.slot);
    return MenuCard(
      onTap: () => showMenuRecipe(context, meal, choices),
      child: Row(
        children: [
          _MealPhoto(meal, 80),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          MenuIcon(meal.slot.name, color: foreground),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              context.menuName(meal.slot.en, meal.slot.bg),
                              style: menuText(
                                foreground,
                                12,
                                16,
                                FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      context.l10n.cookModeMinutes(meal.minutes),
                      style: menuText(colors.sub, 12, 16),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  context.menuName(meal.en, meal.bg),
                  style: menuText(colors.text, 16, 24, FontWeight.w500),
                ),
                const SizedBox(height: 4),
                Text(
                  '${context.l10n.menuServings(choices.people)}  ·  ${context.menuCost(menuRecipeCost(meal, choices))}',
                  style: menuText(colors.muted, 12, 16),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          MenuIcon('chevron', color: colors.muted),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _MealPhoto extends StatelessWidget {
  const _MealPhoto(this.meal, this.size);

  final MenuRecipe meal;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final photo = meal.photo;
    return SizedBox.square(
      dimension: size,
      child: photo == null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColoredBox(
                color: colors.meal(meal.slot).$1,
                child: Center(
                  child: MenuIcon(
                    meal.slot.name,
                    color: colors.meal(meal.slot).$2,
                  ),
                ),
              ),
            )
          : MenuPhoto('meals', photo),
    );
  }
}

class WeeklyOverviewScreen extends ConsumerWidget {
  const WeeklyOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(weeklyMenuProvider);
    if (menu == null || menu.expired) return const WeeklyMenuScreen();
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 44),
        child: Column(
          children: [
            MenuHeader(
              title: l10n.menuOverview,
              subtitle:
                  '${l10n.menuMealCount(menu.meals.length)}  ·  ${context.menuCost(menu.cost)}',
              actions: [
                MenuIconButton(
                  icon: 'cart',
                  label: l10n.menuShoppingTitle,
                  onPressed: () => context.go('/weekly-shopping'),
                ),
              ],
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                itemCount: 7,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final date = menuDate(menu.start, index);
                  final meals = menu.day(index);
                  final cost = meals.fold(
                    0,
                    (total, recipe) =>
                        total + menuRecipeCost(recipe, menu.choices),
                  );
                  return MenuCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 44,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat(
                                  'EEE',
                                  context.menuLocale,
                                ).format(date),
                                style: menuText(
                                  colors.sub,
                                  12,
                                  16,
                                  FontWeight.w600,
                                ),
                              ),
                              Text(
                                '${date.day}',
                                style: menuText(
                                  colors.text,
                                  18,
                                  24,
                                  FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            children: [
                              for (final (i, meal) in meals.indexed)
                                Padding(
                                  padding: EdgeInsets.only(top: i == 0 ? 0 : 6),
                                  child: InkWell(
                                    onTap: () => showMenuRecipe(
                                      context,
                                      meal,
                                      menu.choices,
                                    ),
                                    child: Row(
                                      children: [
                                        _MealPhoto(meal, 36),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                context.menuName(
                                                  meal.slot.en,
                                                  meal.slot.bg,
                                                ),
                                                style: menuText(
                                                  colors.meal(meal.slot).$2,
                                                  12,
                                                  16,
                                                  FontWeight.w600,
                                                ),
                                              ),
                                              Text(
                                                context.menuName(
                                                  meal.en,
                                                  meal.bg,
                                                ),
                                                style: menuText(
                                                  colors.text,
                                                  14,
                                                  20,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          context.menuCost(cost),
                          style: menuText(colors.sub, 12, 16, FontWeight.w600),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showMenuRecipe(
  BuildContext context,
  MenuRecipe meal,
  MenuChoices choices,
) {
  final l10n = context.l10n;
  return showAppSheet<void>(
    context: context,
    title: context.menuName(meal.en, meal.bg),
    subtitle:
        '${l10n.menuServings(choices.people)}  ·  ${l10n.cookModeMinutes(meal.minutes)}  ·  ${context.menuCost(menuRecipeCost(meal, choices))}',
    builder: (context) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final ingredient in meal.ingredients.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${context.menuQuantity(ingredient.key, ingredient.value * choices.people)} · ${context.menuName(ingredient.key.en, ingredient.key.bg)}',
              ),
            ),
          const SizedBox(height: 12),
          Text(
            l10n.menuDishMethod,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(context.menuName(meal.methodEn, meal.methodBg)),
        ],
      ),
    ),
  );
}
