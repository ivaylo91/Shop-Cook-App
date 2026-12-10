import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import 'quick_add.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../../data/local/database.dart';
import '../../core/money.dart';
import '../products/item_composer.dart';
import '../plan/plan_screen.dart' show markMealCooked;
import '../products/item_sheet.dart';
import '../sharing/share_actions.dart';
import '../sharing/changed_by.dart';
import '../shopping/category_label.dart';
import '../shopping/product_category.dart';

class ListDetailScreen extends ConsumerWidget {
  final ShoppingList list;

  const ListDetailScreen({super.key, required this.list});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final mealsAsync = ref.watch(_mealsProvider(list.id));
    final meals = mealsAsync.valueOrNull ?? const [];
    final productsAsync = ref.watch(_productsProvider(list.id));
    final grouping = ref.watch(_groupingProvider(list.id));
    final shared =
        ref.watch(sharedListsProvider).valueOrNull?.containsKey(list.id) ??
        false;
    final me = ref.watch(currentUserIdProvider);
    final memberNames = shared
        ? ref.watch(memberNamesProvider(list.id)).valueOrNull ??
              const <String, String>{}
        : const <String, String>{};
    final otherMember = memberNames.entries
        .where((e) => e.key != me && e.value.trim().isNotEmpty)
        .firstOrNull
        ?.value;
    final name =
        ref.watch(_listProvider(list.id)).valueOrNull?.name ?? list.name;
    final aisleOrder = ref.watch(aisleOrderProvider);

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(
          title: name,
          subtitle: shared
              ? (otherMember == null
                    ? l10n.listShared
                    : l10n.listSharedWith(otherMember))
              : null,
          back: Navigator.of(context).canPop(),
          trailing: [
            IconButton(
              icon: AppIcon(AppGlyph.users, color: palette.ink),
              tooltip: l10n.shareList,
              onPressed: () => showShareActions(context, ref, list),
            ),
            PopupMenuButton<String>(
              icon: AppIcon(AppGlyph.more, color: palette.ink),
              onSelected: (action) {
                switch (action) {
                  case 'restock':
                    _restock(context, ref);
                  case 'meal':
                    _createMeal(context, ref);
                  case 'clear':
                    _clearTicked(context, ref);
                  case 'quick':
                    showAppSheet<void>(
                      context: context,
                      title: l10n.homeAisles,
                      builder: (_) => QuickAddAisles(listId: list.id),
                    );
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'meal', child: Text(l10n.mealNewTitle)),
                PopupMenuItem(value: 'quick', child: Text(l10n.homeAisles)),
                PopupMenuItem(
                  value: 'restock',
                  child: Text(l10n.staplesRestock),
                ),
                if (productsAsync.valueOrNull?.any(
                      (p) => p.mealId == null && p.isChecked,
                    ) ??
                    false)
                  PopupMenuItem(
                    value: 'clear',
                    child: Text(l10n.listClearTicked),
                  ),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: productsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(16),
                  child: SkeletonRows(count: 3),
                ),
                error: (_, __) => ErrorState(
                  title: l10n.listDetailItemsError,
                  onRetry: () => ref.invalidate(_productsProvider(list.id)),
                ),
                data: (products) {
                  final picked = products.where((p) => p.isChecked).length;
                  final estimated = products.fold<double>(
                    0,
                    (total, product) => total + (product.price ?? 0),
                  );
                  final mealNames = {
                    for (final meal in meals) meal.id: meal.name,
                  };
                  final byAisle = <ProductCategory, List<Product>>{};
                  final byMeal = <String?, List<Product>>{};
                  for (final product in products) {
                    byAisle
                        .putIfAbsent(
                          ShoppingListRepository.aisleOf(product),
                          () => [],
                        )
                        .add(product);
                    byMeal.putIfAbsent(product.mealId, () => []).add(product);
                  }

                  Widget rows(List<Product> entries) => AppCardList(
                    showDividers: false,
                    children: [
                      for (final product in entries)
                        ProductRow(
                          key: ValueKey(product.id),
                          name: product.name,
                          amount: '${product.quantity} ${product.unit}'.trim(),
                          details: [
                            if (grouping != _ListGrouping.meal)
                              ?mealNames[product.mealId],
                            if (product.price case final price?)
                              context.money(price),
                            ?changedByLabel(
                              context,
                              product,
                              names: memberNames,
                              me: me,
                            ),
                          ].join(' · '),
                          checked: product.isChecked,
                          onToggle: (value) => ref
                              .read(shoppingListRepositoryProvider)
                              .toggleProductChecked(product.id, value),
                          onLongPress: () =>
                              _openItemSheet(context, ref, product, meals),
                          trailing: IconButton(
                            icon: AppIcon(
                              AppGlyph.more,
                              color: palette.inkFaint,
                            ),
                            tooltip: l10n.itemActions,
                            onPressed: () =>
                                _openItemSheet(context, ref, product, meals),
                          ),
                        ),
                    ],
                  );

                  final alphabetic = grouping == _ListGrouping.name
                      ? (products.toList()..sort(
                          (a, b) => a.name.toLowerCase().compareTo(
                            b.name.toLowerCase(),
                          ),
                        ))
                      : const <Product>[];

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    children: [
                      AppCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.progressPickedUp(
                                      picked,
                                      products.length,
                                    ),
                                    style: AppText.body.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                if (estimated > 0)
                                  Text(
                                    '≈ ${context.money(estimated)}',
                                    style: AppText.caption.copyWith(
                                      color: palette.inkFaint,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            AppProgressBar(
                              done: picked,
                              total: products.length,
                            ),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () => context.push(
                                '/list/${list.id}/shop',
                                extra: list,
                              ),
                              icon: AppIcon(
                                AppGlyph.cart,
                                color: palette.onAccent,
                              ),
                              label: Text(l10n.heroStartShopping),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final (option, label) in [
                            (_ListGrouping.aisle, l10n.listGroupAisle),
                            (_ListGrouping.meal, l10n.listGroupMeal),
                            (_ListGrouping.name, l10n.listGroupName),
                          ])
                            SelectionPill(
                              label: label,
                              selected: grouping == option,
                              onTap: () =>
                                  ref
                                          .read(
                                            _groupingProvider(list.id).notifier,
                                          )
                                          .state =
                                      option,
                            ),
                        ],
                      ),
                      if (mealsAsync.hasError)
                        ErrorState(
                          title: l10n.listDetailMealsError,
                          onRetry: () =>
                              ref.invalidate(_mealsProvider(list.id)),
                        ),
                      if (meals.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              for (final meal in meals)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    end: 10,
                                  ),
                                  child: _MealCard(
                                    list: list,
                                    meal: meal,
                                    products: byMeal[meal.id] ?? const [],
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (products.isEmpty) ...[
                        const SizedBox(height: 20),
                        InlineNote(message: l10n.listDetailUnassignedNote),
                      ],
                      if (grouping == _ListGrouping.aisle)
                        for (final category in aisleOrder)
                          if (byAisle[category] case final entries?) ...[
                            const SizedBox(height: 20),
                            SectionLabel(
                              icon: category.icon,
                              art: Art.of(category),
                              tile: palette.aisleTile(category),
                              label: category.label(l10n),
                              color: palette.aisle(category),
                              countLabel: l10n.shopLeftCount(
                                entries.where((p) => !p.isChecked).length,
                              ),
                            ),
                            const SizedBox(height: 20),
                            rows(entries),
                          ],
                      if (grouping == _ListGrouping.meal)
                        for (final entry in byMeal.entries) ...[
                          const SizedBox(height: 20),
                          Text(
                            mealNames[entry.key] ?? l10n.listDetailOtherItems,
                            style: AppText.title,
                          ),
                          const SizedBox(height: 12),
                          rows(entry.value),
                        ],
                      if (alphabetic.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        rows(alphabetic),
                      ],
                    ],
                  );
                },
              ),
            ),
            ItemComposer(
              listId: list.id,
              hintText: l10n.listDetailComposerHint,
            ),
          ],
        ),
      ),
    );
  }

  /// The shared item sheet, plus the three actions that only make sense from
  /// a list: finding a recipe, moving into a meal, and deleting.
  void _openItemSheet(
    BuildContext context,
    WidgetRef ref,
    Product product,
    List<Meal> meals,
  ) {
    showItemSheet(
      context,
      ref,
      product,
      onFindRecipes: () => context.push(
        '/ingredient-recipes',
        extra: (name: product.name, mealId: product.mealId, mealName: null),
      ),
      onMoveToMeal: () => _moveToMeal(context, ref, product, meals),
      onDelete: () => _deleteItemWithUndo(context, ref, product),
    );
  }

  /// Takes what has been bought off the list, with an undo.
  ///
  /// No confirmation first: the undo covers a mis-tap, and a dialog in front
  /// of something done after every shop would soon be dismissed unread.
  Future<void> _clearTicked(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(shoppingListRepositoryProvider);

    final cleared = await repository.clearChecked(list.id);
    if (cleared.isEmpty) return;

    messenger.replaceSnackBar(
      SnackBar(
        content: Text(l10n.listClearedTicked(cleared.length)),
        action: SnackBarAction(
          label: l10n.actionUndo,
          onPressed: () => repository.restoreCleared(cleared),
        ),
      ),
    );
  }

  /// Adds every staple that is not already on the list.
  Future<void> _restock(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(shoppingListRepositoryProvider);
    final staples = await repository.watchStaples(userId).first;

    if (staples.isEmpty) {
      messenger.replaceSnackBar(SnackBar(content: Text(l10n.staplesNone)));
      return;
    }

    final added = await repository.restockStaples(
      listId: list.id,
      userId: userId,
    );

    messenger.replaceSnackBar(
      SnackBar(
        content: Text(
          added == 0 ? l10n.staplesAllPresent : l10n.staplesAdded(added),
        ),
      ),
    );
  }

  Future<void> _createMeal(BuildContext context, WidgetRef ref) async {
    final name = await promptForText(
      context,
      title: context.l10n.mealNewTitle,
      hint: context.l10n.mealNewHint,
      confirmLabel: context.l10n.actionCreate,
    );
    if (name == null) return;

    await ref.read(shoppingListRepositoryProvider).createMeal(list.id, name);
  }

  Future<void> _deleteItemWithUndo(
    BuildContext context,
    WidgetRef ref,
    Product product,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(shoppingListRepositoryProvider);
    final deleted = await repository.deleteProductWithUndo(product.id);

    messenger.replaceSnackBar(
      SnackBar(
        content: Text(l10n.itemRemoved(product.name)),
        action: SnackBarAction(
          label: l10n.actionUndo,
          onPressed: () => repository.undoDelete(deleted),
        ),
      ),
    );
  }

  Future<void> _moveToMeal(
    BuildContext context,
    WidgetRef ref,
    Product product,
    List<Meal> meals,
  ) async {
    if (meals.isEmpty) {
      ScaffoldMessenger.of(context).replaceSnackBar(
        SnackBar(content: Text(context.l10n.itemMoveNeedsMeal)),
      );
      return;
    }

    final mealId = await showAppSheet<String>(
      context: context,
      title: context.l10n.itemMoveTitle(product.name),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final meal in meals)
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.utensils, size: 17),
              title: Text(meal.name),
              onTap: () => Navigator.pop(context, meal.id),
            ),
        ],
      ),
    );

    if (mealId == null) return;

    await ref
        .read(shoppingListRepositoryProvider)
        .moveProductToMeal(product.id, mealId);
  }
}

class _MealCard extends ConsumerWidget {
  final ShoppingList list;
  final Meal meal;
  final List<Product> products;

  const _MealCard({
    required this.list,
    required this.meal,
    required this.products,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final picture = dishArt(meal.name, palette);
    final checked = products.where((p) => p.isChecked).length;

    return Material(
      color: palette.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: palette.divider),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () =>
            context.push('/list/${list.id}/meal/${meal.id}', extra: meal),
        onLongPress: () => _mealActions(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              IllustrationTile(
                picture.art,
                size: 40,
                imageSize: 34,
                radius: 10,
                color: picture.tile,
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '$checked / ${products.length}',
                      style: AppText.caption.copyWith(color: palette.inkFaint),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }

  /// Rename or delete, in a sheet — a long-press with only one outcome is
  /// hard to discover and easy to trigger by accident.
  Future<void> _mealActions(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final action = await showAppSheet<String>(
      context: context,
      title: meal.name,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.circleCheck, size: 16),
            title: Text(l10n.mealMarkCooked),
            onTap: () => Navigator.pop(context, 'cooked'),
          ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.pen, size: 16),
            title: Text(l10n.actionRename),
            onTap: () => Navigator.pop(context, 'rename'),
          ),
          ListTile(
            leading: FaIcon(
              FontAwesomeIcons.trashCan,
              size: 17,
              color: Theme.of(context).colorScheme.error,
            ),
            title: Text(
              l10n.mealDelete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );

    if (action == null || !context.mounted) return;

    if (action == 'cooked') {
      await markMealCooked(context, ref, meal);
      return;
    }

    if (action == 'rename') {
      final name = await promptForText(
        context,
        title: l10n.mealRenameTitle,
        initialValue: meal.name,
      );
      if (name == null) return;
      await ref.read(shoppingListRepositoryProvider).renameMeal(meal.id, name);
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(shoppingListRepositoryProvider);
    final deleted = await repository.deleteMealWithUndo(meal.id);

    messenger.replaceSnackBar(
      SnackBar(
        content: Text(l10n.mealDeleted(meal.name)),
        duration: const Duration(seconds: 6),
        action: SnackBarAction(
          label: l10n.actionUndo,
          onPressed: () => repository.undoDelete(deleted),
        ),
      ),
    );
  }
}

final _listProvider = StreamProvider.family<ShoppingList?, String>((
  ref,
  listId,
) {
  return ref.watch(databaseProvider).watchList(listId);
});

final _mealsProvider = StreamProvider.family<List<Meal>, String>((ref, listId) {
  return ref.watch(shoppingListRepositoryProvider).watchMeals(listId);
});

final _productsProvider = StreamProvider.family<List<Product>, String>(
  (ref, listId) =>
      ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId),
);

enum _ListGrouping { aisle, meal, name }

final _groupingProvider = StateProvider.autoDispose
    .family<_ListGrouping, String>((ref, listId) => _ListGrouping.aisle);
