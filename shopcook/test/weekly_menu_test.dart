import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shopcook/features/plan/menu_catalog.dart';
import 'package:shopcook/features/plan/weekly_menu.dart';

void main() {
  final start = DateTime(2026, 12, 12);

  test('matches the 21 meal slots, exclusions and shopping totals', () {
    const choices = MenuChoices(
      budget: 4500,
      exclusions: ['Nuts', 'мляко', 'EGGS', 'fish'],
      appliances: {MenuAppliance.hob},
      stores: {MenuStore.lidl, MenuStore.kaufland},
    );
    final menu = buildWeeklyMenu(choices, start, seed: 12).menu!;
    expect(menu.meals, hasLength(21));
    for (var day = 0; day < 7; day++) {
      expect(menu.day(day).map((recipe) => recipe.slot), MenuSlot.values);
    }
    expect(
      menu.meals.map((recipe) => recipe.appliance),
      everyElement(isIn([null, MenuAppliance.hob])),
    );
    expect(
      menu.groceries.map((grocery) => grocery.product),
      isNot(
        contains(
          anyOf(
            MenuProduct.walnuts,
            MenuProduct.yogurt,
            MenuProduct.feta,
            MenuProduct.egg,
            MenuProduct.fish,
          ),
        ),
      ),
    );
    expect(menu.cost, lessThanOrEqualTo(choices.budget));
    expect(
      menu.cost,
      menu.meals.fold(
        0,
        (total, recipe) => total + menuRecipeCost(recipe, choices),
      ),
    );
    expect(
      menu.groceries.map((grocery) => grocery.store),
      everyElement(isIn(choices.stores)),
    );
  });

  test('reports the exact minimum to recover from a low budget', () {
    const choices = MenuChoices(budget: 100);
    final failed = buildWeeklyMenu(choices, start, seed: 12);
    final minimum = failed.minimumBudget!;
    expect(failed.menu, isNull);
    expect(
      buildWeeklyMenu(
        choices.copyWith(budget: minimum - 1),
        start,
        seed: 12,
      ).menu,
      isNull,
    );
    expect(
      buildWeeklyMenu(choices.copyWith(budget: minimum), start, seed: 12).menu,
      isNotNull,
    );
  });

  test('sets no minimum when an entire meal slot has no eligible recipes', () {
    const choices = MenuChoices(appliances: {}, exclusions: ['Oats', 'Bread']);
    final failed = buildWeeklyMenu(choices, start, seed: 12);
    expect(failed.menu, isNull);
    expect(failed.minimumBudget, isNull);
  });

  test('round trips the generated meals and shopping checks', () {
    final plan = buildWeeklyMenu(const MenuChoices(), start, seed: 12).menu!;
    final product = plan.groceries.first.product;
    final checked = plan.withChecked({product});
    final restored = WeeklyMenu.fromJson(
      jsonDecode(jsonEncode(checked.toJson())) as Map<String, dynamic>,
    );
    expect(restored.meals, plan.meals);
    expect(restored.start, start);
    expect(restored.cost, plan.cost);
    expect(restored.checked, {product});
  });
}
