import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/recipe_repository.dart';
import 'library_search.dart';
import 'recipe_link_dialog.dart';
import 'recipe_thumbnail.dart';

/// Every recipe the user has kept, independent of any meal.
///
/// Recipes used to belong to exactly one meal and vanish with it, so the
/// bolognese found last month had to be found again this month. Here it
/// stays, and goes onto as many meals as it is cooked for.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

/// Which recipes the chips at the top of the library let through.
enum _Filter { all, inMeal, noMeal }

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String _query = '';
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final libraryAsync = ref.watch(libraryProvider);
    ref.listen(libraryProvider, (_, next) {
      final library = next.valueOrNull;
      if (library == null) return;
      ref
          .read(recipeRepositoryProvider)
          .fillMissingDetails(library.map((e) => e.recipe));
    });

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(
          title: l10n.navRecipes,
          display: true,
          trailing: [
            IconButton.filled(
              icon: AppIcon(AppGlyph.plus, color: context.palette.onAccent),
              tooltip: l10n.libraryImportAction,
              onPressed: () => addLinkToLibrary(context, ref),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: libraryAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(Insets.lg),
            child: SkeletonRows(count: 3),
          ),
          error: (_, __) =>
              ErrorState(onRetry: () => ref.invalidate(libraryProvider)),
          data: (library) {
            final inMeal = library.where((e) => e.mealCount > 0).length;
            final shown = [
              for (final entry in library)
                if (recipeMatches(entry.recipe, _query) &&
                    switch (_filter) {
                      _Filter.all => true,
                      _Filter.inMeal => entry.mealCount > 0,
                      _Filter.noMeal => entry.mealCount == 0,
                    })
                  entry,
            ];

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                Insets.lg,
                4,
                Insets.lg,
                Insets.xl,
              ),
              children: [
                TextField(
                  onChanged: (value) => setState(() => _query = value),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.librarySearchHint,
                    prefixIcon: const Center(
                      widthFactor: 1,
                      child: AppIcon(AppGlyph.search),
                    ),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(
                        Radius.circular(Radii.pill),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Radii.pill),
                      borderSide: BorderSide(color: context.palette.divider),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(Radii.pill),
                      borderSide: BorderSide(color: context.palette.accent),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const _ImportCard(),
                if (library.isEmpty)
                  EmptyState(
                    art: Art.cooking,
                    icon: FontAwesomeIcons.bookOpen,
                    title: l10n.libraryEmptyTitle,
                    message: l10n.libraryEmptyMessage,
                  )
                else ...[
                  const SizedBox(height: Insets.lg),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        for (final (filter, label) in [
                          (_Filter.all, l10n.libraryFilterAll(library.length)),
                          (_Filter.inMeal, l10n.libraryFilterInMeal(inMeal)),
                          (
                            _Filter.noMeal,
                            l10n.libraryFilterNoMeal(library.length - inMeal),
                          ),
                        ]) ...[
                          SelectionPill(
                            label: label,
                            selected: _filter == filter,
                            onTap: () => setState(() => _filter = filter),
                          ),
                          const SizedBox(width: Insets.sm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: Insets.lg),
                  if (shown.isEmpty)
                    InlineNote(message: l10n.libraryNoMatch(_query.trim())),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth < 300 ? 1 : 2;
                      final width =
                          (constraints.maxWidth - 12 * (columns - 1)) / columns;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 16,
                        children: [
                          for (final entry in shown)
                            SizedBox(
                              width: width,
                              child: _LibraryCard(
                                key: ValueKey(entry.recipe.id),
                                entry: entry,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The banner at the top of the library: paste a link, and the recipe is
/// kept, its ingredients ready to go onto a list.
class _ImportCard extends ConsumerStatefulWidget {
  const _ImportCard();

  @override
  ConsumerState<_ImportCard> createState() => _ImportCardState();
}

class _ImportCardState extends ConsumerState<_ImportCard> {
  final _link = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null || _busy) return;

    final url = normaliseRecipeUrl(_link.text);
    if (url == null) {
      // Nothing typed: the full dialog, which also takes a title.
      if (_link.text.trim().isEmpty) {
        await addLinkToLibrary(context, ref);
      } else {
        messenger.replaceSnackBar(
          SnackBar(content: Text(l10n.libraryLinkInvalid)),
        );
      }
      return;
    }

    setState(() => _busy = true);
    await ref
        .read(recipeRepositoryProvider)
        .saveRecipe(
          userId: userId,
          title: '',
          sourceUrl: url,
          sourceType: RecipeRepository.typeOfUrl(url),
        );
    if (!mounted) return;
    setState(() => _busy = false);
    _link.clear();
    FocusScope.of(context).unfocus();
    messenger.replaceSnackBar(SnackBar(content: Text(l10n.librarySaved)));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.accentSoft,
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: palette.accent,
                child: AppIcon(AppGlyph.link, color: palette.onAccent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.libraryImportTitle,
                      style: AppText.body.copyWith(
                        color: palette.onAccentSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      l10n.libraryImportSubtitle,
                      style: AppText.caption.copyWith(
                        color: palette.onAccentSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 4, 3),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _link,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    decoration: InputDecoration(
                      hintText: l10n.libraryPasteLink,
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                  ),
                  child: _busy
                      ? const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.libraryImportAction),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Asks for a link and saves it to the library. Public so the share-sheet
/// intake can land a shared link in the same place.
Future<void> addLinkToLibrary(
  BuildContext context,
  WidgetRef ref, {
  String initialUrl = '',
  String initialTitle = '',
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final userId = ref.read(currentUserIdProvider);
  if (userId == null) return;

  final link = await promptForRecipeLink(
    context,
    initialUrl: initialUrl,
    title: initialTitle,
  );
  if (link == null) return;

  await ref
      .read(recipeRepositoryProvider)
      .saveRecipe(
        userId: userId,
        title: link.title,
        sourceUrl: link.url,
        sourceType: RecipeRepository.typeOfUrl(link.url),
      );

  messenger.replaceSnackBar(SnackBar(content: Text(l10n.librarySaved)));
}

class _LibraryCard extends ConsumerWidget {
  final LibraryRecipe entry;

  const _LibraryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final recipe = entry.recipe;
    final isVideo = recipe.sourceType == RecipeSourceType.video;

    final picture = dishArt(recipe.title, palette);
    final minutes =
        RecipeRepository.decodeDetails(recipe.details)?.minutes ?? 0;

    return AppCard(
      padding: const EdgeInsets.all(8),
      onTap: () => context.push('/recipe', extra: recipe),
      onLongPress: () => _actions(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RecipeThumbnail(
            url: recipe.thumbnailUrl,
            isVideo: isVideo,
            width: double.infinity,
            height: 112,
            radius: 14,
            fallbackArt: picture.art,
            fallbackColor: picture.tile,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 6, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: AppText.body.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    AppIcon(
                      isVideo ? AppGlyph.play : AppGlyph.link,
                      color: palette.inkFaint,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        [
                          isVideo
                              ? l10n.recipeSourceVideo
                              : l10n.recipeSourceWeb,
                          if (minutes > 0) l10n.cookModeMinutes(minutes),
                        ].join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(
                          color: palette.inkFaint,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _actions(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;

    final action = await showAppSheet<String>(
      context: context,
      title: entry.recipe.title,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.kitchenSet, size: 16),
            title: Text(l10n.cookModeStart),
            onTap: () => Navigator.pop(context, 'cook'),
          ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.utensils, size: 16),
            title: Text(l10n.libraryAddToMeal),
            onTap: () => Navigator.pop(context, 'meal'),
          ),
          ListTile(
            leading: FaIcon(FontAwesomeIcons.trashCan, size: 16, color: error),
            title: Text(
              l10n.libraryDeleteForGood,
              style: TextStyle(color: error),
            ),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );

    if (action == null || !context.mounted) return;
    switch (action) {
      case 'cook':
        await context.push('/cook', extra: entry.recipe);
      case 'meal':
        await _addToMeal(context, ref);
      case 'delete':
        await _delete(context, ref);
    }
  }

  Future<void> _addToMeal(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final repository = ref.read(recipeRepositoryProvider);
    final meals = await repository.mealsForUser(userId);
    if (!context.mounted) return;

    if (meals.isEmpty) {
      messenger.replaceSnackBar(SnackBar(content: Text(l10n.libraryNoMeals)));
      return;
    }

    final picked = await showAppSheet<Meal>(
      context: context,
      title: l10n.libraryPickMeal,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in meals)
              ListTile(
                leading: const FaIcon(FontAwesomeIcons.utensils, size: 16),
                title: Text(option.meal.name),
                // Meal names repeat across weeks; the list says which one.
                subtitle: Text(option.listName),
                onTap: () => Navigator.pop(context, option.meal),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;

    await repository.linkToMeal(mealId: picked.id, recipeId: entry.recipe.id);
    messenger.replaceSnackBar(
      SnackBar(content: Text(l10n.libraryAdded(picked.name))),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await confirmAction(
      context,
      title: l10n.libraryDeleteTitle,
      message: l10n.libraryDeleteMessage,
      confirmLabel: l10n.actionDelete,
      destructive: true,
    );
    if (!confirmed) return;

    await ref.read(recipeRepositoryProvider).deleteRecipe(entry.recipe.id);
    messenger.replaceSnackBar(SnackBar(content: Text(l10n.libraryDeleted)));
  }
}

final libraryProvider = StreamProvider<List<LibraryRecipe>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(recipeRepositoryProvider).watchLibrary(userId);
});
