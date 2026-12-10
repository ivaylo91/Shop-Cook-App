import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/recipe_repository.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../../core/money.dart';
import '../products/item_composer.dart';
import '../products/item_sheet.dart';
import '../recipes/import_ingredients_sheet.dart';
import '../recipes/recipe_thumbnail.dart';
import '../shopping/product_category.dart';
import '../sharing/changed_by.dart';

class MealDetailScreen extends ConsumerWidget {
  final String listId;
  final Meal meal;

  const MealDetailScreen({super.key, required this.listId, required this.meal});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    // The live row rather than the snapshot the route was handed, so a
    // day planned from here shows on the badge straight away.
    final meal =
        ref
            .watch(_mealsOfListProvider(listId))
            .valueOrNull
            ?.where((m) => m.id == this.meal.id)
            .firstOrNull ??
        this.meal;
    final productsAsync = ref.watch(_mealProductsProvider(meal.id));
    final recipesAsync = ref.watch(_mealRecipesProvider(meal.id));

    final recipes = recipesAsync.valueOrNull ?? const <Recipe>[];
    final first = recipes.firstOrNull;
    final products = productsAsync.valueOrNull;
    final details = RecipeRepository.decodeDetails(first?.details);
    final listName = ref.watch(_mealListNameProvider(listId)).valueOrNull;
    final host = first == null
        ? ''
        : (Uri.tryParse(first.sourceUrl)?.host ?? '');

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ColoredBox(
                    color: palette.saffronSoft,
                    child: SafeArea(
                      bottom: false,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _MealPicture(recipe: first),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 18,
                              decoration: BoxDecoration(
                                color: palette.surface,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(Radii.hero),
                                ),
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            start: 16,
                            top: 8,
                            child: RoundIconButton(
                              glyph: AppGlyph.back,
                              size: 48,
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).backButtonTooltip,
                              onPressed: () => Navigator.maybePop(context),
                            ),
                          ),
                          PositionedDirectional(
                            end: 16,
                            top: 8,
                            child: Material(
                              shape: const CircleBorder(),
                              color: palette.card,
                              child: PopupMenuButton<String>(
                                icon: AppIcon(
                                  AppGlyph.more,
                                  color: palette.ink,
                                ),
                                onSelected: (action) {
                                  switch (action) {
                                    case 'find':
                                      context.push(
                                        '/list/$listId/meal/${meal.id}/search',
                                        extra: meal,
                                      );
                                    case 'plan':
                                      _plan(context, ref, meal);
                                    case 'import':
                                      importIngredients(
                                        context,
                                        ref,
                                        recipeUrl: first!.sourceUrl,
                                        listId: listId,
                                        mealId: meal.id,
                                      );
                                    case 'photo':
                                      importIngredientsFromPhoto(
                                        context,
                                        ref,
                                        listId: listId,
                                        mealId: meal.id,
                                      );
                                  }
                                },
                                itemBuilder: (_) => [
                                  PopupMenuItem(
                                    value: 'find',
                                    child: Text(l10n.mealFindRecipe),
                                  ),
                                  PopupMenuItem(
                                    value: 'plan',
                                    child: Text(l10n.mealPlanDay),
                                  ),
                                  if (first != null)
                                    PopupMenuItem(
                                      value: 'import',
                                      child: Text(l10n.recipeImport),
                                    ),
                                  if (photoImportEnabled)
                                    PopupMenuItem(
                                      value: 'photo',
                                      child: Text(l10n.mealFromPhoto),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            if (meal.plannedFor case final day?)
                              ActionChip(
                                avatar: AppIcon(
                                  AppGlyph.calendar,
                                  color: palette.onAccentSoft,
                                ),
                                label: Text(
                                  DateFormat('EEE d MMM', locale).format(day),
                                ),
                                onPressed: () => _plan(context, ref, meal),
                                side: BorderSide.none,
                                backgroundColor: palette.accentSoft,
                                labelStyle: AppText.caption.copyWith(
                                  color: palette.onAccentSoft,
                                ),
                              ),
                            if (listName != null)
                              Text(
                                listName,
                                style: AppText.caption.copyWith(
                                  color: palette.inkFaint,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          meal.name,
                          style: AppText.display.copyWith(color: palette.ink),
                        ),
                        if (first != null) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 14,
                            runSpacing: 4,
                            children: [
                              if (details != null && details.minutes > 0)
                                _MealFact(
                                  icon: AppGlyph.clock,
                                  label: l10n.cookModeMinutes(details.minutes),
                                ),
                              if (details != null &&
                                  details.servings.isNotEmpty)
                                _MealFact(
                                  icon: AppGlyph.users,
                                  label: l10n.cookModeServings(
                                    details.servings,
                                  ),
                                ),
                              if (host.isNotEmpty)
                                _MealFact(icon: AppGlyph.link, label: host),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  onPressed: () =>
                                      context.push('/cook', extra: first),
                                  style: FilledButton.styleFrom(
                                    minimumSize: const Size.fromHeight(56),
                                  ),
                                  icon: AppIcon(
                                    AppGlyph.flame,
                                    color: palette.onAccent,
                                  ),
                                  label: Text(
                                    l10n.cookModeStartCooking,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              OutlinedButton(
                                onPressed: () =>
                                    context.push('/recipe', extra: first),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size(0, 56),
                                ),
                                child: Text(l10n.mealRecipe),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(height: 18),
                        Text(
                          [
                            l10n.mealIngredients,
                            if (products != null) '${products.length}',
                          ].join(' · '),
                          style: AppText.title.copyWith(fontSize: 22),
                        ),
                        Text(
                          l10n.mealTickWhatYouHave,
                          style: AppText.caption.copyWith(
                            color: palette.inkFaint,
                          ),
                        ),
                        const SizedBox(height: 16),
                        productsAsync.when(
                          loading: () => const SkeletonRows(count: 3),
                          error: (_, __) => ErrorState(
                            title: l10n.mealIngredientsError,
                            onRetry: () =>
                                ref.invalidate(_mealProductsProvider(meal.id)),
                          ),
                          data: (products) {
                            if (products.isEmpty) {
                              return InlineNote(
                                message: l10n.mealIngredientsEmpty,
                              );
                            }
                            return AppCardList(
                              showDividers: false,
                              children: [
                                for (final product in products)
                                  ProductRow(
                                    key: ValueKey(product.id),
                                    name: product.name,
                                    amount:
                                        '${product.quantity} ${product.unit}'
                                            .trim(),
                                    details: [
                                      product.isChecked
                                          ? l10n.pantryTitle
                                          : l10n.mealOnList,
                                      if (product.price != null)
                                        context.money(product.price!),
                                      ?changedByLabel(
                                        context,
                                        product,
                                        names:
                                            ref
                                                .watch(
                                                  memberNamesProvider(
                                                    product.listId,
                                                  ),
                                                )
                                                .valueOrNull ??
                                            const {},
                                        me: ref.watch(currentUserIdProvider),
                                      ),
                                    ].join(' · '),
                                    onToggle: (value) => ref
                                        .read(shoppingListRepositoryProvider)
                                        .toggleProductChecked(
                                          product.id,
                                          value,
                                        ),
                                    checked: product.isChecked,
                                    onLongPress: () =>
                                        _openItemSheet(context, ref, product),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        ItemComposer(
                          listId: listId,
                          mealId: meal.id,
                          hintText: l10n.mealComposerHint,
                          inline: true,
                        ),
                        const SizedBox(height: Insets.lg),
                        SectionLabel(
                          icon: FontAwesomeIcons.bookOpen,
                          label: l10n.mealRecipe,
                          color: palette.aisle(_recipeSectionHue),
                          trailing: TextButton.icon(
                            onPressed: () =>
                                _addFromLibrary(context, ref, recipes),
                            icon: const FaIcon(
                              FontAwesomeIcons.bookOpen,
                              size: 13,
                            ),
                            label: Text(l10n.mealFromLibrary),
                          ),
                        ),
                        const SizedBox(height: Insets.md),
                        recipesAsync.when(
                          loading: () => const SkeletonRows(count: 1),
                          error: (_, __) => ErrorState(
                            title: l10n.mealRecipeError,
                            onRetry: () =>
                                ref.invalidate(_mealRecipesProvider(meal.id)),
                          ),
                          data: (recipes) {
                            if (recipes.isEmpty) {
                              return InlineNote(message: l10n.mealRecipeEmpty);
                            }
                            return Column(
                              children: [
                                for (final (i, recipe) in recipes.indexed) ...[
                                  _RecipeCard(
                                    recipe: recipe,
                                    listId: listId,
                                    mealId: meal.id,
                                    showImport: i > 0,
                                  ),
                                  const SizedBox(height: Insets.md),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Puts an already-saved recipe on this meal.
  Future<void> _addFromLibrary(
    BuildContext context,
    WidgetRef ref,
    List<Recipe> onMeal,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(recipeRepositoryProvider);
    final attached = {for (final r in onMeal) r.id};
    final candidates = [
      for (final entry in await repository.watchLibrary(userId).first)
        if (!attached.contains(entry.recipe.id)) entry.recipe,
    ];
    if (!context.mounted) return;

    if (candidates.isEmpty) {
      messenger.replaceSnackBar(
        SnackBar(content: Text(l10n.mealFromLibraryNone)),
      );
      return;
    }

    final picked = await showAppSheet<Recipe>(
      context: context,
      title: l10n.mealFromLibrary,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final recipe in candidates)
              ListTile(
                leading: RecipeThumbnail(
                  url: recipe.thumbnailUrl,
                  isVideo: recipe.sourceType == RecipeSourceType.video,
                  width: 56,
                  height: 42,
                ),
                title: Text(
                  recipe.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () => Navigator.pop(context, recipe),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;

    await repository.linkToMeal(mealId: meal.id, recipeId: picked.id);
  }

  /// Gives the meal a day, or takes it off the plan.
  ///
  /// Takes the live [meal], so moving or clearing starts from the day it
  /// has now rather than the one it had when the screen opened.
  Future<void> _plan(BuildContext context, WidgetRef ref, Meal meal) async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final today = ShoppingListRepository.dayOf(DateTime.now());
    final repository = ref.read(shoppingListRepositoryProvider);

    if (meal.plannedFor != null) {
      final action = await showAppSheet<String>(
        context: context,
        title: meal.name,
        subtitle: l10n.mealPlannedFor(
          DateFormat('EEEE d MMM', locale).format(meal.plannedFor!),
        ),
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.calendarDay, size: 16),
              title: Text(l10n.mealMoveDay),
              onTap: () => Navigator.pop(context, 'pick'),
            ),
            ListTile(
              leading: const FaIcon(FontAwesomeIcons.calendarXmark, size: 16),
              title: Text(l10n.mealClearDay),
              onTap: () => Navigator.pop(context, 'clear'),
            ),
          ],
        ),
      );

      if (action == null || !context.mounted) return;
      if (action == 'clear') {
        await repository.planMeal(meal.id, null);
        return;
      }
    }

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

  /// The shared item sheet. From a meal there is no other meal to move to,
  /// so only recipes and delete are offered alongside the item-level actions.
  void _openItemSheet(BuildContext context, WidgetRef ref, Product product) {
    showItemSheet(
      context,
      ref,
      product,
      onFindRecipes: () => context.push(
        '/ingredient-recipes',
        extra: (
          name: product.name,
          mealId: product.mealId,
          mealName: meal.name,
        ),
      ),
      onDelete: () => _deleteItemWithUndo(context, ref, product),
    );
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
}

/// The attached recipe, with the thumbnail it has been storing all along.
///
/// `Recipes.thumbnailUrl` is populated whenever a recipe is attached from a
/// search result, and until now nothing rendered it — the recipe showed as a
/// list row with a play icon.
class _RecipeCard extends ConsumerWidget {
  final Recipe recipe;
  final String listId;
  final String mealId;
  final bool showImport;

  const _RecipeCard({
    required this.recipe,
    required this.listId,
    required this.mealId,
    this.showImport = true,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final isVideo = recipe.sourceType == RecipeSourceType.video;

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      tint: palette.ink,
      shadowOpacity: 0.07,
      onTap: () => context.push('/recipe', extra: recipe),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RecipeThumbnail(url: recipe.thumbnailUrl, isVideo: isVideo),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: AppText.body.copyWith(
                        color: palette.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: Insets.xs),
                    Text(
                      isVideo
                          ? context.l10n.recipeSourceVideo
                          : context.l10n.recipeSourceWeb,
                      style: AppText.caption.copyWith(color: palette.inkMuted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (showImport) ...[
            const SizedBox(height: Insets.md),
            // Import gets a row of its own: "Внеси съставките" does not fit
            // in half a card beside a second button, and wrapped badly.
            // A video's ingredients come from its description, or from the
            // recipe page it links to; see the import-recipe function.
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => importIngredients(
                  context,
                  ref,
                  recipeUrl: recipe.sourceUrl,
                  listId: listId,
                  mealId: mealId,
                ),
                icon: const FaIcon(FontAwesomeIcons.fileImport, size: 14),
                label: Text(
                  context.l10n.recipeImport,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          const SizedBox(height: Insets.sm),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/cook', extra: recipe),
                  icon: const FaIcon(FontAwesomeIcons.kitchenSet, size: 14),
                  label: Text(context.l10n.cookModeStart),
                ),
              ),
              const SizedBox(width: Insets.sm),
              IconButton(
                icon: const FaIcon(FontAwesomeIcons.trashCan, size: 15),
                tooltip: context.l10n.recipeRemoveTooltip,
                onPressed: () async {
                  final l10n = context.l10n;
                  final messenger = ScaffoldMessenger.of(context);
                  // Taking it off the meal, not deleting it: the recipe
                  // stays in the library for the next time.
                  final confirmed = await confirmAction(
                    context,
                    title: l10n.recipeDetachTitle,
                    message: l10n.recipeDetachMessage,
                    confirmLabel: l10n.actionRemove,
                  );
                  if (!confirmed) return;
                  await ref
                      .read(recipeRepositoryProvider)
                      .detachFromMeal(mealId: mealId, recipeId: recipe.id);
                  messenger.replaceSnackBar(
                    SnackBar(content: Text(l10n.recipeDetached)),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MealPicture extends StatelessWidget {
  final Recipe? recipe;

  const _MealPicture({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final recipe = this.recipe;
    return SizedBox(
      height: 226,
      width: double.infinity,
      child: Center(
        child: recipe == null || recipe.thumbnailUrl.isEmpty
            ? const Illustration(Art.cooking, size: 220)
            : RecipeThumbnail(
                url: recipe.thumbnailUrl,
                isVideo: recipe.sourceType == RecipeSourceType.video,
                width: 250,
                height: 188,
                radius: Radii.card,
                fallbackArt: Art.cooking,
                fallbackColor: context.palette.saffronSoft,
              ),
      ),
    );
  }
}

class _MealFact extends StatelessWidget {
  final AppGlyph icon;
  final String label;

  const _MealFact({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = context.palette.inkMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(icon, color: color),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            label,
            style: AppText.caption.copyWith(color: color),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

final _mealListNameProvider = StreamProvider.family<String?, String>(
  (ref, id) =>
      ref.watch(databaseProvider).watchList(id).map((list) => list?.name),
);

/// Recipes borrow the pantry hue: warm, and distinct from the green the
/// ingredient list already uses.
const _recipeSectionHue = ProductCategory.pantry;

final _mealProductsProvider = StreamProvider.family<List<Product>, String>((
  ref,
  mealId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchProductsForMeal(mealId);
});

final _mealsOfListProvider = StreamProvider.family<List<Meal>, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchMeals(listId);
});

final _mealRecipesProvider = StreamProvider.family<List<Recipe>, String>((
  ref,
  mealId,
) {
  return ref.watch(recipeRepositoryProvider).watchRecipesForMeal(mealId);
});
