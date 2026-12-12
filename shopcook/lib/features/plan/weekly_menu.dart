import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/settings.dart';
import 'menu_catalog.dart';

class MenuChoices {
  const MenuChoices({
    this.budget = 4500,
    this.people = 4,
    this.cuisines = const {},
    this.exclusions = const [],
    this.appliances = const {MenuAppliance.hob, MenuAppliance.oven},
    this.stores = const {},
  });

  final int budget;
  final int people;
  final Set<MenuCuisine> cuisines;
  final List<String> exclusions;
  final Set<MenuAppliance> appliances;
  final Set<MenuStore> stores;

  MenuChoices copyWith({
    int? budget,
    int? people,
    Set<MenuCuisine>? cuisines,
    List<String>? exclusions,
    Set<MenuAppliance>? appliances,
    Set<MenuStore>? stores,
  }) => MenuChoices(
    budget: budget ?? this.budget,
    people: people ?? this.people,
    cuisines: cuisines ?? this.cuisines,
    exclusions: exclusions ?? this.exclusions,
    appliances: appliances ?? this.appliances,
    stores: stores ?? this.stores,
  );

  factory MenuChoices.fromJson(Map<String, dynamic> json) => MenuChoices(
    budget: (json['budget'] as int).clamp(1, 10000000),
    people: (json['people'] as int).clamp(1, 20),
    cuisines: _selected(MenuCuisine.values, json['cuisines']),
    appliances: _selected(MenuAppliance.values, json['appliances']),
    stores: _selected(MenuStore.values, json['stores']),
    exclusions: List<String>.from(json['exclusions'] as List),
  );

  static Set<T> _selected<T extends Enum>(List<T> values, Object? names) => {
    for (final value in values)
      if (names is List && names.contains(value.name)) value,
  };

  Map<String, Object> toJson() => {
    'budget': budget,
    'people': people,
    'cuisines': cuisines.map((value) => value.name).toList(),
    'exclusions': exclusions,
    'appliances': appliances.map((value) => value.name).toList(),
    'stores': stores.map((value) => value.name).toList(),
  };

  MenuStore? storeFor(MenuProduct product) {
    final preferred = MenuStore.values[product.store];
    if (stores.contains(preferred)) return preferred;
    return stores.isEmpty ? null : stores.first;
  }

  int rate(MenuProduct product) =>
      stores.contains(MenuStore.values[product.store])
      ? product.reference
      : product.regular;
}

class MenuGrocery {
  const MenuGrocery(
    this.product,
    this.store,
    this.quantity,
    this.cost,
    this.savings,
  );

  final MenuProduct product;
  final MenuStore? store;
  final int quantity;
  final int cost;
  final int savings;
}

// Round each scaled ingredient to cents so meals and shopping totals agree.
int _price(MenuProduct product, int quantity, int rate) =>
    product.byPiece ? quantity * rate : (quantity * rate + 500) ~/ 1000;

int menuRecipeCost(MenuRecipe recipe, MenuChoices choices) =>
    recipe.ingredients.entries.fold(
      0,
      (total, entry) =>
          total +
          _price(
            entry.key,
            entry.value * choices.people,
            choices.rate(entry.key),
          ),
    );

DateTime menuDate(DateTime date, [int offset = 0]) =>
    DateTime(date.year, date.month, date.day + offset);

class WeeklyMenu {
  const WeeklyMenu({
    required this.start,
    required this.choices,
    required this.meals,
    this.checked = const {},
  });

  final DateTime start;
  final MenuChoices choices;
  final List<MenuRecipe> meals;
  final Set<MenuProduct> checked;

  bool get expired => menuDate(DateTime.now()).isAfter(menuDate(start, 6));

  List<MenuRecipe> day(int index) => meals.sublist(
    index * MenuSlot.values.length,
    (index + 1) * MenuSlot.values.length,
  );

  List<MenuGrocery> get groceries {
    final amounts = <MenuProduct, ({int quantity, int cost, int savings})>{};
    for (final meal in meals) {
      for (final entry in meal.ingredients.entries) {
        final product = entry.key;
        final quantity = entry.value * choices.people;
        final cost = _price(product, quantity, choices.rate(product));
        final savings = _price(product, quantity, product.regular) - cost;
        final previous = amounts[product];
        amounts[product] = (
          quantity: quantity + (previous?.quantity ?? 0),
          cost: cost + (previous?.cost ?? 0),
          savings: savings + (previous?.savings ?? 0),
        );
      }
    }
    return [
      for (final entry in amounts.entries)
        MenuGrocery(
          entry.key,
          choices.storeFor(entry.key),
          entry.value.quantity,
          entry.value.cost,
          entry.value.savings,
        ),
    ];
  }

  int get cost => groceries.fold(0, (total, item) => total + item.cost);
  int get savings => groceries.fold(0, (total, item) => total + item.savings);

  WeeklyMenu withChecked(Set<MenuProduct> checked) => WeeklyMenu(
    start: start,
    choices: choices,
    meals: meals,
    checked: checked,
  );

  factory WeeklyMenu.fromJson(Map<String, dynamic> json) {
    final names = List<String>.from(json['meals'] as List);
    if (names.length != 7 * MenuSlot.values.length) {
      throw const FormatException('Incomplete weekly menu');
    }
    return WeeklyMenu(
      start: DateTime.parse(json['start'] as String),
      choices: MenuChoices.fromJson(json['choices'] as Map<String, dynamic>),
      meals: [
        for (final name in names)
          menuRecipes.firstWhere((recipe) => recipe.en == name),
      ],
      checked: MenuChoices._selected(MenuProduct.values, json['checked']),
    );
  }

  Map<String, Object> toJson() => {
    'start': start.toIso8601String(),
    'choices': choices.toJson(),
    'meals': meals.map((meal) => meal.en).toList(),
    'checked': checked.map((product) => product.name).toList(),
  };
}

String _normalized(String input) =>
    input.toLowerCase().replaceAll(RegExp(r'[^a-zа-яѝ0-9]+'), ' ').trim();

bool _skips(MenuProduct product, Set<String> exclusions) {
  final terms =
      ' ${_normalized('${product.en} ${product.bg} ${product.aliases}')} ';
  return exclusions.any((word) => terms.contains(' $word '));
}

/// Picks each meal while reserving enough money for the remaining slots.
/// The cheapest eligible options also establish the exact minimum budget.
({WeeklyMenu? menu, int? minimumBudget}) buildWeeklyMenu(
  MenuChoices choices,
  DateTime start, {
  required int seed,
}) {
  final exclusions = choices.exclusions
      .map(_normalized)
      .where((word) => word.isNotEmpty)
      .toSet();
  final costs = <MenuRecipe, int>{};
  final slots = {for (final slot in MenuSlot.values) slot: <MenuRecipe>[]};
  for (final recipe in menuRecipes) {
    if (recipe.appliance != null &&
        !choices.appliances.contains(recipe.appliance)) {
      continue;
    }
    if (recipe.ingredients.keys.any((product) => _skips(product, exclusions))) {
      continue;
    }
    costs[recipe] = menuRecipeCost(recipe, choices);
    slots[recipe.slot]!.add(recipe);
  }
  if (slots.values.any((recipes) => recipes.isEmpty)) {
    return (menu: null, minimumBudget: null);
  }
  final lowest = {
    for (final entry in slots.entries)
      entry.key: entry.value.map((recipe) => costs[recipe]!).reduce(min),
  };
  final minimum = lowest.values.reduce((a, b) => a + b) * 7;
  final budget = choices.budget;
  if (minimum > budget) {
    return (menu: null, minimumBudget: minimum);
  }

  final random = Random(seed);
  final used = <MenuRecipe, int>{};
  final last = <MenuSlot, MenuRecipe>{};
  final meals = <MenuRecipe>[];
  var remaining = budget;
  var reserved = minimum;
  for (var day = 0; day < 7; day++) {
    for (final slot in MenuSlot.values) {
      reserved -= lowest[slot]!;
      final affordable =
          slots[slot]!
              .where((recipe) => costs[recipe]! <= remaining - reserved)
              .toList()
            ..shuffle(random);
      double score(MenuRecipe recipe) =>
          (choices.cuisines.contains(recipe.cuisine) ? 2 : 0) +
          (recipe.photo != null ? 0.4 : 0) -
          (used[recipe] ?? 0) * 1.7 -
          (last[slot] == recipe ? 4 : 0);
      final pick = affordable.reduce((a, b) => score(a) >= score(b) ? a : b);
      used.update(pick, (count) => count + 1, ifAbsent: () => 1);
      last[slot] = pick;
      meals.add(pick);
      remaining -= costs[pick]!;
    }
  }
  return (
    menu: WeeklyMenu(start: menuDate(start), choices: choices, meals: meals),
    minimumBudget: null,
  );
}

String weeklyMenuStorageKey(String owner) => 'weeklyMenu.$owner';

final weeklyMenuProvider = NotifierProvider<WeeklyMenuController, WeeklyMenu?>(
  WeeklyMenuController.new,
);

class WeeklyMenuController extends Notifier<WeeklyMenu?> {
  @override
  WeeklyMenu? build() {
    final owner = ref.watch(currentUserIdProvider);
    if (owner == null) return null;
    final raw = ref
        .watch(sharedPreferencesProvider)
        .getString(weeklyMenuStorageKey(owner));
    if (raw == null) return null;
    try {
      return WeeklyMenu.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on StateError {
      return null;
    } on ArgumentError {
      return null;
    }
  }

  Future<void> save(WeeklyMenu menu) async {
    final owner = ref.read(currentUserIdProvider);
    if (owner == null) return;
    final saved = await ref
        .read(sharedPreferencesProvider)
        .setString(weeklyMenuStorageKey(owner), jsonEncode(menu.toJson()));
    if (!saved) throw StateError('Could not save the weekly menu');
    if (ref.read(currentUserIdProvider) == owner) state = menu;
  }
}
