import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/money.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../plan/plan_screen.dart' show markMealCooked;
import '../products/item_composer.dart';
import '../products/item_sheet.dart';
import '../sharing/changed_by.dart';
import '../sharing/share_actions.dart';
import '../shopping/category_label.dart';
import '../shopping/product_category.dart';

/// List detail screen matching Figma Screen 02 (`02 · Списък (детайл)`):
/// App bar with progress & sharing subtitle, progress bar, linked recipe/meal
/// banner, products grouped by aisle with quantity pills, "In the cart"
/// section, and sticky bottom composer with "Frequently bought" chips.
class ListDetailScreen extends ConsumerWidget {
  final ShoppingList list;

  const ListDetailScreen({super.key, required this.list});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final mealsAsync = ref.watch(_mealsProvider(list.id));
    final allProductsAsync = ref.watch(_allProductsProvider(list.id));
    final meals = mealsAsync.valueOrNull ?? const <Meal>[];
    final allProducts = allProductsAsync.valueOrNull ?? const <Product>[];

    final checkedProducts = [
      for (final p in allProducts)
        if (p.isChecked) p,
    ];
    final uncheckedProducts = [
      for (final p in allProducts)
        if (!p.isChecked) p,
    ];
    final mealNames = {for (final meal in meals) meal.id: meal.name};
    final mealCounts = <String, int>{};
    for (final p in allProducts) {
      if (p.mealId != null) {
        mealCounts[p.mealId!] = (mealCounts[p.mealId!] ?? 0) + 1;
      }
    }

    final shared =
        ref.watch(sharedListsProvider).valueOrNull?.containsKey(list.id) ??
        false;
    final members = shared
        ? (ref.watch(memberNamesProvider(list.id)).valueOrNull ?? const {})
        : const <String, String>{};
    final me = ref.watch(currentUserIdProvider);
    final otherNames = [
      for (final entry in members.entries)
        if (entry.key != me && entry.value.trim().isNotEmpty)
          entry.value.trim(),
    ];

    final name =
        ref.watch(_listProvider(list.id)).valueOrNull?.name ?? list.name;

    final subtitleParts = <String>[
      if (allProducts.isNotEmpty)
        l10n.listDetailProgress(checkedProducts.length, allProducts.length),
      if (shared)
        otherNames.isNotEmpty
            ? l10n.listCardSharedWith(otherNames.take(2).join(', '))
            : l10n.listShared,
    ];

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: _ListAppBar(
          title: name,
          subtitle: subtitleParts.join(' · '),
          onShare: () => showShareActions(context, ref, list),
          onMore: () => _showListOptions(
            context,
            ref,
            hasTicked: checkedProducts.isNotEmpty,
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: allProductsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(Insets.lg),
                  child: SkeletonRows(count: 4),
                ),
                error: (_, __) => ErrorState(
                  title: l10n.listDetailItemsError,
                  onRetry: () => ref.invalidate(_allProductsProvider(list.id)),
                ),
                data: (_) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    Insets.lg,
                    Insets.sm,
                    Insets.lg,
                    Insets.xl,
                  ),
                  children: [
                    AppProgressBar(
                      done: checkedProducts.length,
                      total: allProducts.length,
                      height: 6,
                    ),
                    if (meals.isNotEmpty) ...[
                      const SizedBox(height: Insets.lg2),
                      for (var i = 0; i < meals.length; i++) ...[
                        if (i > 0) const SizedBox(height: Insets.sm),
                        _LinkedMealCard(
                          list: list,
                          meal: meals[i],
                          ingredientCount: mealCounts[meals[i].id] ?? 0,
                        ),
                      ],
                    ],
                    if (allProducts.isEmpty && meals.isEmpty) ...[
                      const SizedBox(height: Insets.xl),
                      InlineNote(message: l10n.listDetailUnassignedNote),
                    ],
                    for (final category in ref.watch(aisleOrderProvider))
                      ..._aisleGroup(
                        context,
                        ref,
                        category: category,
                        items: [
                          for (final p in uncheckedProducts)
                            if (ShoppingListRepository.aisleOf(p) == category) p,
                        ],
                        mealNames: mealNames,
                        meals: meals,
                        memberNames: members,
                        me: me,
                      ),
                    if (checkedProducts.isNotEmpty) ...[
                      const SizedBox(height: Insets.lg2),
                      _CartGroupHeader(
                        label: l10n.listDetailInCart,
                        count: checkedProducts.length,
                      ),
                      const SizedBox(height: Insets.sm),
                      AppCardList(
                        dividerIndent: ProductRow.defaultIndent,
                        children: [
                          for (final product in checkedProducts)
                            _buildProductRow(
                              context,
                              ref,
                              product: product,
                              mealNames: mealNames,
                              meals: meals,
                              memberNames: members,
                              me: me,
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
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

  List<Widget> _aisleGroup(
    BuildContext context,
    WidgetRef ref, {
    required ProductCategory category,
    required List<Product> items,
    required Map<String, String> mealNames,
    required List<Meal> meals,
    required Map<String, String> memberNames,
    required String? me,
  }) {
    if (items.isEmpty) return const [];
    final palette = context.palette;

    return [
      const SizedBox(height: Insets.lg2),
      Row(
        children: [
          AisleBadge.compact(category: category),
          const SizedBox(width: Insets.sm),
          Expanded(
            child: Text(
              category.label(context.l10n),
              style: AppText.label.copyWith(
                fontWeight: FontWeight.w600,
                color: palette.inkMuted,
              ),
            ),
          ),
          Text(
            '${items.length}',
            style: AppText.label.copyWith(color: palette.inkFaint),
          ),
        ],
      ),
      const SizedBox(height: Insets.sm),
      AppCardList(
        dividerIndent: ProductRow.defaultIndent,
        children: [
          for (final product in items)
            _buildProductRow(
              context,
              ref,
              product: product,
              mealNames: mealNames,
              meals: meals,
              memberNames: memberNames,
              me: me,
            ),
        ],
      ),
    ];
  }

  ProductRow _buildProductRow(
    BuildContext context,
    WidgetRef ref, {
    required Product product,
    required Map<String, String> mealNames,
    required List<Meal> meals,
    required Map<String, String> memberNames,
    required String? me,
  }) {
    final palette = context.palette;
    final l10n = context.l10n;
    final qty = '${product.quantity} ${product.unit}'.trim();
    final mealName = product.mealId != null ? mealNames[product.mealId] : null;

    final metaParts = <String>[
      if (mealName != null && mealName.isNotEmpty)
        l10n.listDetailForMeal(mealName),
      if (product.price != null) context.money(product.price!),
      ?changedByLabel(context, product, names: memberNames, me: me),
    ];

    return ProductRow(
      key: ValueKey(product.id),
      name: product.name,
      details: metaParts.join(' · '),
      quantityBadge: qty.isNotEmpty ? qty : null,
      checked: product.isChecked,
      onToggle: (value) => ref
          .read(shoppingListRepositoryProvider)
          .toggleProductChecked(product.id, value),
      onLongPress: () => _openItemSheet(context, ref, product, meals),
      trailing: IconButton(
        icon: Icon(
          Icons.more_vert_rounded,
          size: 20,
          color: palette.inkFaint,
        ),
        tooltip: l10n.itemActions,
        onPressed: () => _openItemSheet(context, ref, product, meals),
      ),
    );
  }

  Future<void> _showListOptions(
    BuildContext context,
    WidgetRef ref, {
    required bool hasTicked,
  }) async {
    final l10n = context.l10n;
    final action = await showAppSheet<String>(
      context: context,
      title: l10n.listDetailListActions,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.shopping_cart_outlined, size: 20),
            title: Text(l10n.listDetailShoppingMode),
            onTap: () => Navigator.pop(context, 'shop'),
          ),
          ListTile(
            leading: const Icon(Icons.restaurant_rounded, size: 20),
            title: Text(l10n.mealNewTitle),
            onTap: () => Navigator.pop(context, 'meal'),
          ),
          ListTile(
            leading: const Icon(Icons.star_outline_rounded, size: 20),
            title: Text(l10n.staplesRestock),
            onTap: () => Navigator.pop(context, 'staples'),
          ),
          if (hasTicked)
            ListTile(
              leading: const Icon(Icons.cleaning_services_outlined, size: 20),
              title: Text(l10n.listClearTicked),
              onTap: () => Navigator.pop(context, 'clear'),
            ),
        ],
      ),
    );

    if (action == null || !context.mounted) return;
    switch (action) {
      case 'shop':
        await context.push('/list/${list.id}/shop', extra: list);
      case 'meal':
        await _createMeal(context, ref);
      case 'staples':
        await _restock(context, ref);
      case 'clear':
        await _clearTicked(context, ref);
    }
  }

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

class _ListAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final VoidCallback onShare;
  final VoidCallback onMore;

  const _ListAppBar({
    required this.title,
    required this.subtitle,
    required this.onShare,
    required this.onMore,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final canPop = Navigator.canPop(context);

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Insets.sm,
          vertical: Insets.xs,
        ),
        child: Row(
          children: [
            if (canPop)
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: Icon(
                  Icons.arrow_back_rounded,
                  size: 22,
                  color: palette.ink,
                ),
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              )
            else
              const SizedBox(width: Insets.sm),
            const SizedBox(width: Insets.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.headline.copyWith(color: palette.ink),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: palette.inkMuted),
                    ),
                ],
              ),
            ),
            IconButton(
              onPressed: onShare,
              icon: Icon(Icons.share_outlined, size: 22, color: palette.ink),
              tooltip: l10n.shareList,
            ),
            IconButton(
              onPressed: onMore,
              icon: Icon(Icons.more_vert_rounded, size: 22, color: palette.ink),
              tooltip: l10n.listDetailListActions,
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft tomato banner linking the list to a meal/recipe (Figma Screen 02).
class _LinkedMealCard extends ConsumerWidget {
  final ShoppingList list;
  final Meal meal;
  final int ingredientCount;

  const _LinkedMealCard({
    required this.list,
    required this.meal,
    required this.ingredientCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Material(
      color: palette.tomatoSoft,
      borderRadius: BorderRadius.circular(Radii.card),
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.card),
        onTap: () =>
            context.push('/list/${list.id}/meal/${meal.id}', extra: meal),
        onLongPress: () => _mealActions(context, ref),
        child: Padding(
          padding: const EdgeInsets.all(Insets.md),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(Radii.md),
                ),
                child: Icon(
                  Icons.restaurant_rounded,
                  size: 20,
                  color: palette.tomato,
                ),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meal.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.bodyStrong.copyWith(color: palette.ink),
                    ),
                    Text(
                      ingredientCount == 0
                          ? l10n.mealCardNoIngredients
                          : l10n.listDetailMealIngredientsInList(
                              ingredientCount,
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: palette.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.sm),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: palette.inkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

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

class _CartGroupHeader extends StatelessWidget {
  final String label;
  final int count;

  const _CartGroupHeader({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: palette.aisleTile(ProductCategory.produce),
            borderRadius: BorderRadius.circular(Radii.sm),
          ),
          child: Icon(Icons.check_rounded, size: 16, color: palette.accent),
        ),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Text(
            label,
            style: AppText.label.copyWith(
              fontWeight: FontWeight.w600,
              color: palette.inkMuted,
            ),
          ),
        ),
        Text(
          '$count',
          style: AppText.label.copyWith(color: palette.inkFaint),
        ),
      ],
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

final _allProductsProvider = StreamProvider.family<List<Product>, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId);
});
