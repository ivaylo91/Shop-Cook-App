import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../features/shopping/product_category.dart';
import '../local/database.dart';

const _uuid = Uuid();

class ShoppingListRepository {
  final AppDatabase _db;

  ShoppingListRepository(this._db);

  Stream<List<ShoppingList>> watchLists(String userId) =>
      _db.watchLists(userId);

  /// Hands any list written before lists had owners to [userId].
  ///
  /// Returns how many were claimed, which is only interesting the first time.
  Future<int> claimUnownedLists(String userId) => _db.claimUnownedLists(userId);

  Future<void> createList(String name, {required String userId}) {
    return _db.insertList(
      ShoppingListsCompanion.insert(
        id: _uuid.v4(),
        name: name,
        userId: Value(userId),
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Copies [listId] under [name]; see [AppDatabase.copyList] for what
  /// comes along. Returns the new list's id.
  Future<String> duplicateList(
    String listId, {
    required String name,
    required String userId,
  }) async {
    final id = _uuid.v4();
    await _db.copyList(
      fromId: listId,
      toId: id,
      name: name,
      userId: userId,
      newId: _uuid.v4,
    );
    return id;
  }

  Future<void> renameList(String id, String name) =>
      _db.renameList(id, name.trim());

  Future<void> deleteList(String id) => _db.deleteList(id);

  /// Deletes a list and hands back everything it took with it.
  ///
  /// Deleting a list cascades through its meals, products and recipe links,
  /// so an undo has to put the whole subtree back. Reading it first is what
  /// makes the undo possible without a soft-delete column. Recipes themselves
  /// live in the library and are not deleted, so only their links are kept.
  Future<DeletedTree> deleteListWithUndo(String id) async {
    final list = await _db.listById(id);
    final meals = await _db.mealsForList(id);
    final products = await _db.productsForList(id);
    final links = await _db.linksForMeals([for (final m in meals) m.id]);

    await _db.deleteList(id);

    return DeletedTree(
      list: list,
      meals: meals,
      products: products,
      links: links,
    );
  }

  /// Deletes a meal, keeping its ingredients and recipe links for an undo.
  Future<DeletedTree> deleteMealWithUndo(String id) async {
    final meal = await _db.mealById(id);
    final products = await _db.watchProductsForMeal(id).first;
    final links = await _db.linksForMeals([id]);

    await _db.deleteMeal(id);

    return DeletedTree(
      meals: meal == null ? const [] : [meal],
      products: products,
      links: links,
    );
  }

  Future<DeletedTree> deleteProductWithUndo(String id) async {
    final product = await _db.productById(id);
    await _db.deleteProduct(id);
    return DeletedTree(products: product == null ? const [] : [product]);
  }

  Future<void> undoDelete(DeletedTree tree) => _db.restoreTree(
    list: tree.list,
    meals: tree.meals,
    products: tree.products,
    links: tree.links,
  );

  Stream<List<Meal>> watchMeals(String listId) => _db.watchMealsForList(listId);

  Future<String> createMeal(String listId, String name) async {
    final id = _uuid.v4();
    await _db.insertMeal(
      MealsCompanion.insert(
        id: id,
        listId: listId,
        name: name,
        createdAt: DateTime.now(),
      ),
    );
    return id;
  }

  Future<void> deleteMeal(String id) => _db.deleteMeal(id);

  Future<void> renameMeal(String id, String name) =>
      _db.renameMeal(id, name.trim());

  /// Names this user has added before, most-used first.
  Stream<List<ProductSuggestion>> watchSuggestions(String userId) =>
      _db.watchProductSuggestions(userId);

  /// Midnight on the given day, which is how planned days are stored so that
  /// two meals on the same date compare equal.
  static DateTime dayOf(DateTime moment) =>
      DateTime(moment.year, moment.month, moment.day);

  /// Planned meals for [days] days starting at [from], across every list.
  ///
  /// The range is built with calendar arithmetic rather than by adding a
  /// Duration, so a clock change during the week does not shift the last day
  /// out of the window.
  Stream<List<Meal>> watchPlannedMeals(
    String userId,
    DateTime from, {
    int days = 7,
  }) {
    final start = dayOf(from);
    final end = DateTime(start.year, start.month, start.day + days);
    return _db.watchMealsPlannedBetween(userId, start, end);
  }

  /// Meals with no day yet — ideas waiting to be scheduled.
  Stream<List<Meal>> watchUnplannedMeals(String userId) =>
      _db.watchUnplannedMeals(userId);

  Stream<List<Meal>> watchCookedMeals(String userId) =>
      _db.watchCookedMeals(userId);

  /// Marks a meal cooked: it leaves its list and the ideas pile, and its
  /// ingredients are cleared off the shopping list with it. Returns what an
  /// undo needs to put back.
  Future<CookedMeal> markCooked(String mealId) async {
    final products = await _db.visibleProductsForMeal(mealId);
    final ids = [for (final p in products) p.id];
    await _db.transaction(() async {
      final now = DateTime.now();
      await _db.setMealCooked(mealId, now);
      if (ids.isNotEmpty) await _db.setProductsCleared(ids, now);
    });
    return CookedMeal(mealId: mealId, productIds: ids);
  }

  Future<void> undoCooked(CookedMeal cooked) => _db.transaction(() async {
    await _db.setMealCooked(cooked.mealId, null);
    if (cooked.productIds.isNotEmpty) {
      await _db.setProductsCleared(cooked.productIds, null);
    }
  });

  /// Puts a meal on a day, or back in the ideas pile when [day] is null.
  Future<void> planMeal(String mealId, DateTime? day) =>
      _db.setMealPlannedFor(mealId, day == null ? null : dayOf(day));

  Stream<List<Product>> watchUnassignedProducts(String listId) =>
      _db.watchUnassignedProducts(listId);

  /// Every product in the list, whether or not it belongs to a meal.
  Stream<List<Product>> watchAllProducts(String listId) =>
      _db.watchProductsForList(listId);

  Stream<List<Product>> watchProductsForMeal(String mealId) =>
      _db.watchProductsForMeal(mealId);

  /// Adds an item and returns its id.
  Future<String> addProduct({
    required String listId,
    String? mealId,
    required String name,
    String quantity = '',
    String unit = '',

    /// When given, a previous hand-filed aisle for this name is carried over,
    /// so a correction made last week still holds this week.
    String? userId,
  }) async {
    final remembered = userId == null
        ? null
        : await _db.rememberedCategory(userId: userId, name: name);

    final id = _uuid.v4();
    await _db.insertProduct(
      ProductsCompanion.insert(
        id: id,
        listId: listId,
        mealId: Value(mealId),
        name: name,
        quantity: Value(quantity),
        unit: Value(unit),
        categoryOverride: Value(remembered),
        createdAt: DateTime.now(),
      ),
    );
    return id;
  }

  /// Adds several products at once, as when importing a recipe.
  Future<void> addProducts({
    required String listId,
    String? mealId,
    required List<({String name, String quantity, String unit})> items,
  }) {
    final now = DateTime.now();
    return _db.insertProducts([
      for (final (index, item) in items.indexed)
        ProductsCompanion.insert(
          id: _uuid.v4(),
          listId: listId,
          mealId: Value(mealId),
          name: item.name,
          quantity: Value(item.quantity),
          unit: Value(item.unit),
          // Nudge each timestamp so the list keeps the recipe's own order.
          createdAt: now.add(Duration(milliseconds: index)),
        ),
    ]);
  }

  /// Adds an item, or tops up the matching one already on the list.
  ///
  /// Two recipes both wanting onions used to produce two rows, and shopping
  /// mode showed both. Returns what happened so the caller can say so.
  Future<AddOutcome> addOrMergeProduct({
    required String listId,
    String? mealId,
    required String name,
    String quantity = '',
    String unit = '',
    String? userId,
  }) async {
    final existing = await _db.findMergeTarget(
      listId: listId,
      mealId: mealId,
      name: name,
    );

    if (existing == null) {
      final id = await addProduct(
        listId: listId,
        mealId: mealId,
        name: name,
        quantity: quantity,
        unit: unit,
        userId: userId,
      );
      return AddOutcome.added(id);
    }

    final merged = _mergeQuantities(
      existingQuantity: existing.quantity,
      existingUnit: existing.unit,
      addedQuantity: quantity,
      addedUnit: unit,
    );

    if (merged == null) {
      // Units that cannot be added up (2 tbsp onto 500 g) are better left as
      // two honest rows than silently combined into a wrong number.
      final id = await addProduct(
        listId: listId,
        mealId: mealId,
        name: name,
        quantity: quantity,
        unit: unit,
        userId: userId,
      );
      return AddOutcome.added(id);
    }

    await _db.setProductQuantity(existing.id, merged);
    return AddOutcome.merged(
      productId: existing.id,
      name: existing.name,
      quantity: merged,
      unit: existing.unit,
      previousQuantity: existing.quantity,
    );
  }

  /// Takes back an [addOrMergeProduct]: removes the row it made, or puts
  /// back the amount it topped up.
  Future<void> undoAdd(AddOutcome outcome) => outcome.didMerge
      ? _db.setProductQuantity(outcome.productId, outcome.previousQuantity!)
      : _db.deleteProduct(outcome.productId);

  /// Sums two amounts when that is unambiguous, else null.
  ///
  /// Only numeric amounts in the same unit are added. Anything else — a range
  /// ("2-3"), a pack multiplier ("2 × 400g"), a fraction, mismatched units —
  /// returns null so the caller keeps them apart.
  static String? _mergeQuantities({
    required String existingQuantity,
    required String existingUnit,
    required String addedQuantity,
    required String addedUnit,
  }) {
    if (existingUnit.trim().toLowerCase() != addedUnit.trim().toLowerCase()) {
      return null;
    }

    final a = _plainNumber(existingQuantity);
    final b = _plainNumber(addedQuantity);

    // An empty amount means "just get some", which stays that way.
    if (existingQuantity.trim().isEmpty && addedQuantity.trim().isEmpty) {
      return '';
    }
    if (a == null || b == null) return null;

    final sum = a + b;
    return sum == sum.roundToDouble()
        ? sum.round().toString()
        : sum
              .toStringAsFixed(2)
              .replaceFirst(RegExp(r'0+$'), '')
              .replaceFirst(RegExp(r'\.$'), '');
  }

  static double? _plainNumber(String raw) {
    final text = raw.trim().replaceAll(',', '.');
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(text)) return null;
    return double.tryParse(text);
  }

  Future<void> toggleProductChecked(String id, bool value) =>
      _db.toggleChecked(id, value);

  Future<void> setPrice(String id, double? price) =>
      _db.setProductPrice(id, price);

  Future<void> setStaple(String id, bool value) =>
      _db.setProductStaple(id, value);

  Stream<List<StapleName>> watchStaples(String userId) =>
      _db.watchStaples(userId);

  /// Files [name] in [category] everywhere, or clears the override so the
  /// keyword guess applies again.
  Future<void> setAisle({
    required String userId,
    required String name,
    required ProductCategory? category,
  }) {
    return _db.setCategoryOverrideByName(
      userId: userId,
      name: name,
      category: category?.name,
    );
  }

  /// Adds every staple that is not already on the list unchecked.
  ///
  /// Returns how many were added; zero means they were all there, which is
  /// worth saying rather than leaving the tap looking broken.
  Future<int> restockStaples({
    required String listId,
    required String userId,
  }) async {
    final staples = await _db.watchStaples(userId).first;
    var added = 0;

    for (final staple in staples) {
      final existing = await _db.findMergeTarget(
        listId: listId,
        mealId: null,
        name: staple.name,
      );
      if (existing != null) continue;

      await addProduct(listId: listId, name: staple.name);
      added++;
    }

    return added;
  }

  /// The aisle a product belongs in: the user's correction if there is one,
  /// otherwise the keyword guess.
  ///
  /// Reads the stored name rather than the index, so reordering the enum
  /// cannot re-file anyone's groceries.
  static ProductCategory aisleOf(Product product) {
    final override = product.categoryOverride;
    if (override != null) {
      for (final candidate in ProductCategory.values) {
        if (candidate.name == override) return candidate;
      }
    }
    return categorize(product.name);
  }

  /// Clears the ticked items off the list itself, and returns their ids so
  /// an undo can put them back.
  ///
  /// Meal ingredients stay: a meal is still to be cooked after the shop, and
  /// what it needed goes when the meal does.
  Future<List<String>> clearChecked(String listId) async {
    final ids = [
      for (final product in await _db.checkedLooseProducts(listId)) product.id,
    ];
    if (ids.isNotEmpty) await _db.setProductsCleared(ids, DateTime.now());
    return ids;
  }

  Future<void> restoreCleared(List<String> ids) =>
      _db.setProductsCleared(ids, null);

  /// Changes an item's name and amount.
  ///
  /// A new name takes the aisle the user last filed that name in, if any —
  /// the old name's hand-filed aisle belonged to the old name.
  Future<void> editProduct(
    Product product, {
    required String userId,
    required String name,
    required String quantity,
    required String unit,
  }) async {
    final renamed = foldName(name) != foldName(product.name);
    await _db.editProduct(
      product.id,
      name: name,
      quantity: quantity,
      unit: unit,
      categoryOverride: renamed
          ? await _db.rememberedCategory(userId: userId, name: name)
          : product.categoryOverride,
    );
  }

  Future<void> moveProductToMeal(String productId, String? mealId) =>
      _db.setProductMeal(productId, mealId);

  Future<void> deleteProduct(String id) => _db.deleteProduct(id);
}

/// Rows removed by a delete, kept in memory just long enough for the undo
/// snackbar to be able to put them back.
class DeletedTree {
  final ShoppingList? list;
  final List<Meal> meals;
  final List<Product> products;

  /// Which library recipes the deleted meals used. The recipes are not part
  /// of the delete; these are what reattach them on undo.
  final List<MealRecipe> links;

  const DeletedTree({
    this.list,
    this.meals = const [],
    this.products = const [],
    this.links = const [],
  });

  bool get isEmpty =>
      list == null && meals.isEmpty && products.isEmpty && links.isEmpty;
}

/// A meal just marked cooked, with the ingredients cleared alongside it.
class CookedMeal {
  final String mealId;
  final List<String> productIds;

  const CookedMeal({required this.mealId, required this.productIds});
}

/// Whether an add created a row or topped up an existing one.
class AddOutcome {
  final bool didMerge;

  /// The row added, or the one topped up.
  final String productId;
  final String? name;
  final String? quantity;
  final String? unit;

  /// The topped-up row's amount before, for an undo.
  final String? previousQuantity;

  const AddOutcome.added(this.productId)
    : didMerge = false,
      name = null,
      quantity = null,
      unit = null,
      previousQuantity = null;

  const AddOutcome.merged({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.previousQuantity,
  }) : didMerge = true;

  /// The combined amount, e.g. "3" or "500 g"; empty when there is none.
  ///
  /// The sentence around it is built by the UI, which has the locale.
  String get amount => '${quantity ?? ''} ${unit ?? ''}'.trim();
}
