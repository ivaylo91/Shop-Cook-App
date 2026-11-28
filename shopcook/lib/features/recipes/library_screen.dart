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
import '../cooking/scale_ingredients.dart';
import 'library_search.dart';
import 'recipe_link_dialog.dart';
import 'recipe_thumbnail.dart';

/// Every saved recipe in the library, matching Figma Screen 03 (`03 · Рецепти`).
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

enum _Filter { all, inMeal, noMeal }

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  String _query = '';
  bool _searching = false;
  _Filter _filter = _Filter.all;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final libraryAsync = ref.watch(libraryProvider);
    final libraryData = libraryAsync.valueOrNull ?? const <LibraryRecipe>[];
    final inPlanCount = libraryData.where((e) => e.mealCount > 0).length;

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
          large: true,
          subtitle: l10n.librarySubtitle(libraryData.length, inPlanCount),
          title: l10n.navRecipes,
          trailing: [
            RoundIconButton(
              materialIcon: _searching
                  ? Icons.close_rounded
                  : Icons.search_rounded,
              tooltip: l10n.librarySearchHint,
              onPressed: () => setState(() {
                _searching = !_searching;
                if (!_searching) _query = '';
              }),
            ),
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
                Insets.sm,
                Insets.lg,
                120,
              ),
              children: [
                if (_searching) ...[
                  TextField(
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value),
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.librarySearchHint,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Radii.pill),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(Radii.pill),
                        borderSide: BorderSide(color: context.palette.divider),
                      ),
                    ),
                  ),
                  const SizedBox(height: Insets.lg2),
                ],
                const _ImportCard(),
                if (library.isEmpty)
                  EmptyState(
                    art: Art.cooking,
                    icon: FontAwesomeIcons.bookOpen,
                    title: l10n.libraryEmptyTitle,
                    message: l10n.libraryEmptyMessage,
                  )
                else ...[
                  const SizedBox(height: Insets.lg2),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      children: [
                        for (final (filter, label, count) in [
                          (
                            _Filter.all,
                            l10n.libraryFilterAllLabel,
                            library.length,
                          ),
                          (
                            _Filter.inMeal,
                            l10n.libraryFilterInPlanLabel,
                            inMeal,
                          ),
                          (
                            _Filter.noMeal,
                            l10n.libraryFilterNotInPlanLabel,
                            library.length - inMeal,
                          ),
                        ]) ...[
                          _FilterChip(
                            label: label,
                            count: count,
                            selected: _filter == filter,
                            onTap: () => setState(() => _filter = filter),
                          ),
                          const SizedBox(width: Insets.sm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: Insets.lg2),
                  if (shown.isEmpty)
                    InlineNote(message: l10n.libraryNoMatch(_query.trim())),
                  for (final (index, entry) in shown.indexed) ...[
                    if (index > 0) const SizedBox(height: Insets.lg2),
                    _LibraryCard(entry: entry),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Gradient import banner matching Figma Screen 03 (`Import card`, node `5:386`).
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
      padding: const EdgeInsets.all(Insets.lg2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Radii.hero),
        gradient: LinearGradient(
          begin: const Alignment(-0.8, -0.7),
          end: const Alignment(0.8, 0.7),
          colors: palette.isDark
              ? const [Color(0xFF2D251A), Color(0xFF182E24)]
              : const [Color(0xFFFFF2E0), Color(0xFFE3F2EB)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.libraryImportTitle,
                      style: AppText.headline.copyWith(color: palette.ink),
                    ),
                    const SizedBox(height: Insets.xs),
                    Text(
                      l10n.libraryImportSubtitle,
                      style: AppText.label.copyWith(color: palette.inkMuted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Insets.md),
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: palette.card,
                  borderRadius: BorderRadius.circular(Radii.card),
                ),
                child: Icon(
                  Icons.auto_awesome_outlined,
                  size: 24,
                  color: palette.tomato,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 56,
            padding: const EdgeInsets.only(left: Insets.lg, right: 6),
            decoration: BoxDecoration(
              color: palette.card,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Row(
              children: [
                Icon(Icons.link_rounded, size: 20, color: palette.inkFaint),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _link,
                    keyboardType: TextInputType.url,
                    autocorrect: false,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _save(),
                    style: AppText.body.copyWith(color: palette.ink),
                    decoration: InputDecoration(
                      hintText: l10n.libraryPasteLink,
                      hintStyle: AppText.body.copyWith(color: palette.inkFaint),
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: Insets.md,
                      ),
                    ),
                  ),
                ),
                PressScale(
                  child: FilledButton(
                    onPressed: _busy ? null : _save,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Insets.xl,
                      ),
                      textStyle: AppText.bodyStrong.copyWith(
                        fontFamily: 'Manrope',
                      ),
                    ),
                    child: _busy
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: palette.onAccent,
                            ),
                          )
                        : Text(l10n.libraryImportAction),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: Insets.lg,
            runSpacing: Insets.xs,
            children: [
              _SourceHint(
                icon: Icons.play_arrow_outlined,
                label: l10n.recipeSourceVideo,
              ),
              _SourceHint(
                icon: Icons.language_rounded,
                label: l10n.librarySourceSites,
              ),
              const _SourceHint(
                icon: Icons.auto_awesome_outlined,
                label: 'TikTok',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SourceHint extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SourceHint({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: palette.inkMuted),
        const SizedBox(width: 6),
        Text(label, style: AppText.caption.copyWith(color: palette.inkMuted)),
      ],
    );
  }
}

/// Pill filter chip matching Figma `Chip` component (node `3:24`).
class _FilterChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? palette.accent : palette.card,
        shape: StadiumBorder(
          side: selected
              ? BorderSide.none
              : BorderSide(color: palette.divider),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 40,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: AppText.label.copyWith(
                      color: selected ? palette.onAccent : palette.ink,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '$count',
                    style: AppText.label.copyWith(
                      color: selected
                          ? palette.onAccent.withValues(alpha: 0.8)
                          : palette.inkFaint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for a link and saves it to the library.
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

  const _LibraryCard({required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final recipe = entry.recipe;
    final isVideo = recipe.sourceType == RecipeSourceType.video;
    final inMeal = entry.mealCount > 0;
    final details = RecipeRepository.decodeDetails(recipe.details);
    final servingsNum = details == null ? null : baseServings(details.servings);

    return AppCard(
      padding: const EdgeInsets.all(Insets.md),
      onTap: () => context.push('/recipe', extra: recipe),
      onLongPress: () => _actions(context, ref),
      child: Row(
        children: [
          RecipeThumbnail(
            url: recipe.thumbnailUrl,
            isVideo: isVideo,
            width: 88,
            height: 88,
            radius: 14,
            seed: recipe.id,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recipe.title,
                  style: AppText.bodyStrong.copyWith(color: palette.ink),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: Insets.md,
                  runSpacing: Insets.xs,
                  children: [
                    if (details != null && details.minutes > 0)
                      _MetaItem(
                        icon: Icons.schedule_rounded,
                        label: l10n.cookModeMinutes(details.minutes),
                      ),
                    if (servingsNum != null)
                      _MetaItem(
                        icon: Icons.group_outlined,
                        label: l10n.libraryServingsShort('$servingsNum'),
                      ),
                    _MetaItem(
                      icon: isVideo
                          ? Icons.play_arrow_outlined
                          : Icons.language_rounded,
                      label: isVideo
                          ? l10n.recipeSourceVideo
                          : l10n.librarySourceSiteShort,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (inMeal)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: Insets.xs,
                    ),
                    decoration: BoxDecoration(
                      color: palette.accentSoft,
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: palette.accentPressed,
                        ),
                        const SizedBox(width: Insets.xs),
                        Text(
                          l10n.libraryInPlan,
                          style: AppText.caption.copyWith(
                            color: palette.accentPressed,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Material(
                    color: Colors.transparent,
                    shape: StadiumBorder(
                      side: BorderSide(color: palette.divider),
                    ),
                    child: InkWell(
                      customBorder: const StadiumBorder(),
                      onTap: () => _addToMeal(context, ref),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: Insets.xs,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_rounded,
                              size: 14,
                              color: palette.inkMuted,
                            ),
                            const SizedBox(width: Insets.xs),
                            Text(
                              l10n.libraryAddToPlan,
                              style: AppText.caption.copyWith(
                                color: palette.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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
            tooltip: l10n.itemActions,
            onPressed: () => _actions(context, ref),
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

class _MetaItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MetaItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: palette.inkMuted),
        const SizedBox(width: Insets.xs),
        Text(label, style: AppText.caption.copyWith(color: palette.inkMuted)),
      ],
    );
  }
}

final libraryProvider = StreamProvider<List<LibraryRecipe>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(recipeRepositoryProvider).watchLibrary(userId);
});
