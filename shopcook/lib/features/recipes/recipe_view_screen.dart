import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/remote/recipe_import_api.dart';
import '../../l10n/app_localizations.dart';
import '../cooking/cooking_mode_screen.dart' show recipeDetailsProvider;
import '../cooking/scale_ingredients.dart';
import '../home_widget/home_widget_sync.dart';
import '../pantry/pantry_match.dart';
import '../pantry/pantry_screen.dart' show pantryProvider;
import 'recipe_thumbnail.dart';
import 'ingredient_parser.dart';

/// A saved recipe: its picture on the saffron band, the title, and its
/// ingredients as a list to tick off against what is already at home — the
/// same page language as a meal.
///
/// What is left unticked goes on the active list from the bar at the bottom.
/// An ingredient already on that list says so and cannot be added twice.
class RecipeViewScreen extends ConsumerStatefulWidget {
  final Recipe recipe;

  const RecipeViewScreen({super.key, required this.recipe});

  @override
  ConsumerState<RecipeViewScreen> createState() => _RecipeViewScreenState();
}

class _RecipeViewScreenState extends ConsumerState<RecipeViewScreen> {
  int _tab = 0; // 0 = Ingredients, 1 = Steps
  double _factor = 1.0;
  bool _adding = false;

  /// Manual overrides by ingredient index (true = include in list, false = have at home).
  final Map<int, bool> _overrides = {};

  static const _multiples = [0.5, 1.0, 1.5, 2.0, 3.0, 4.0];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final detailsAsync = ref.watch(recipeDetailsProvider(widget.recipe));
    final loaded = detailsAsync.valueOrNull;
    final isVideo = widget.recipe.sourceType == RecipeSourceType.video;

    final activeList = ref.watch(widgetSnapshotProvider)?.list;
    final listProducts = activeList == null
        ? const <Product>[]
        : (ref.watch(_activeListProductsProvider(activeList.id)).valueOrNull ??
              const <Product>[]);
    final inListKeys = {
      for (final p in listProducts)
        if (!p.isChecked) foldName(p.name),
    };
    final pantryItems =
        ref.watch(pantryProvider).valueOrNull ?? const <PantryItem>[];
    final pantryKeys = [for (final item in pantryItems) item.key];

    final rawIngredients = loaded?.ingredients ?? const <String>[];
    final scaledIngredients = [
      for (final line in rawIngredients) scaleIngredientLine(line, _factor),
    ];
    final parsedIngredients = [
      for (final line in scaledIngredients) parseIngredient(line),
    ];

    final states = <_IngredientState>[];
    for (var i = 0; i < parsedIngredients.length; i++) {
      final parsed = parsedIngredients[i];
      final alreadyInList =
          parsed.name.isNotEmpty && inListKeys.contains(foldName(parsed.name));
      if (alreadyInList) {
        states.add(_IngredientState.inList);
      } else {
        final defaultSelected = !isAtHome(parsed.name, pantryKeys);
        final selected = _overrides[i] ?? defaultSelected;
        states.add(
          selected ? _IngredientState.selected : _IngredientState.atHome,
        );
      }
    }

    final selectedIndices = [
      for (var i = 0; i < states.length; i++)
        if (states[i] == _IngredientState.selected) i,
    ];

    final steps = loaded?.steps ?? const <String>[];
    final title = _displayTitle(loaded);
    final minutes = loaded?.minutes ?? 0;
    final servings = loaded?.servings ?? '';

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _Hero(
                    recipe: widget.recipe,
                    onOpenSource: () => _openSourceViewer(context),
                    onShare: () => SharePlus.instance.share(
                      ShareParams(text: '$title\n${widget.recipe.sourceUrl}'),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          title,
                          style: AppText.displayMedium.copyWith(
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 14,
                          runSpacing: 4,
                          children: [
                            if (minutes > 0)
                              _Fact(
                                icon: AppGlyph.clock,
                                label: l10n.cookModeMinutes(minutes),
                              ),
                            if (servings.isNotEmpty)
                              _Fact(
                                icon: AppGlyph.users,
                                label: l10n.cookModeServings(servings),
                              ),
                            _Fact(
                              icon: isVideo ? AppGlyph.play : AppGlyph.link,
                              label: _sourceLabel(l10n, widget.recipe),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () =>
                                    context.push('/cook', extra: widget.recipe),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(56),
                                  backgroundColor: palette.accentSoft,
                                  foregroundColor: palette.onAccentSoft,
                                ),
                                icon: AppIcon(
                                  AppGlyph.flame,
                                  color: palette.onAccentSoft,
                                ),
                                label: Text(
                                  l10n.cookModeStartCooking,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () => _openSourceViewer(context),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(0, 56),
                              ),
                              child: Text(
                                isVideo
                                    ? l10n.recipeSourceVideo
                                    : l10n.mealRecipe,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.none,
                          child: Row(
                            children: [
                              SelectionPill(
                                label: l10n.recipeTabIngredients(
                                  rawIngredients.length,
                                ),
                                selected: _tab == 0,
                                onTap: () => setState(() => _tab = 0),
                              ),
                              const SizedBox(width: Insets.sm),
                              SelectionPill(
                                label: l10n.recipeTabSteps(steps.length),
                                selected: _tab == 1,
                                onTap: () => setState(() => _tab = 1),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        detailsAsync.when(
                          loading: () => const SkeletonRows(count: 4),
                          error: (_, __) => InlineNote(
                            message: l10n.cookModeUnavailableMessage,
                          ),
                          data: (recipeData) {
                            if (_tab == 1) {
                              return _StepsSection(
                                steps: steps,
                                onOpenSource: () => _openSourceViewer(context),
                              );
                            }
                            if (!recipeData.hasIngredients) {
                              return _OpenSourceNote(
                                message: l10n.cookModeUnavailableMessage,
                                onOpenSource: () => _openSourceViewer(context),
                              );
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _ServingsStepper(
                                  base: baseServings(recipeData.servings),
                                  factor: _factor,
                                  multiples: _multiples,
                                  onChanged: (f) => setState(() => _factor = f),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  l10n.mealTickWhatYouHave,
                                  style: AppText.caption.copyWith(
                                    color: palette.inkFaint,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                AppCardList(
                                  showDividers: false,
                                  children: [
                                    for (
                                      var i = 0;
                                      i < parsedIngredients.length;
                                      i++
                                    )
                                      _ingredientRow(
                                        i,
                                        parsedIngredients[i],
                                        states[i],
                                        activeList?.name,
                                      ),
                                  ],
                                ),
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
            _BottomBar(
              selectedCount: selectedIndices.length,
              hasIngredients: parsedIngredients.isNotEmpty,
              adding: _adding,
              onPlan: () => _addToMeal(context),
              onAddToList: selectedIndices.isEmpty
                  ? null
                  : () => _addSelectedToList(context, [
                      for (final i in selectedIndices) parsedIngredients[i],
                    ], activeList),
            ),
          ],
        ),
      ),
    );
  }

  /// A ticked row is one already at home; an unticked one goes on the list.
  /// One that is on the list already has nothing to decide.
  Widget _ingredientRow(
    int index,
    ParsedIngredient parsed,
    _IngredientState state,
    String? listName,
  ) {
    final l10n = context.l10n;
    final amount = '${parsed.quantity} ${parsed.unit}'.trim();

    if (state == _IngredientState.inList) {
      return _InListRow(
        name: parsed.name,
        amount: amount,
        detail: listName == null ? null : l10n.recipeAlreadyInList(listName),
      );
    }

    final atHome = state == _IngredientState.atHome;
    return ProductRow(
      name: parsed.name,
      amount: amount,
      details: atHome ? l10n.recipeHaveAtHome : null,
      checked: atHome,
      onToggle: (ticked) => setState(() => _overrides[index] = !ticked),
    );
  }

  String _displayTitle(RecipeImport? loaded) =>
      widget.recipe.title == widget.recipe.sourceUrl &&
          loaded?.title.isNotEmpty == true
      ? loaded!.title
      : widget.recipe.title;

  static String _sourceLabel(AppLocalizations l10n, Recipe recipe) {
    if (recipe.sourceType == RecipeSourceType.video) {
      return l10n.recipeSourceVideo;
    }
    final host = Uri.tryParse(recipe.sourceUrl)?.host ?? '';
    return host.replaceFirst(RegExp(r'^www\.'), '').isNotEmpty
        ? host.replaceFirst(RegExp(r'^www\.'), '')
        : l10n.recipeSourceWeb;
  }

  Future<void> _addSelectedToList(
    BuildContext context,
    List<ParsedIngredient> items,
    ShoppingList? activeList,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null || _adding) return;

    final repo = ref.read(shoppingListRepositoryProvider);
    var target = activeList;
    if (target == null) {
      final lists = await repo.watchLists(userId).first;
      if (!context.mounted) return;
      if (lists.isEmpty) {
        messenger.replaceSnackBar(SnackBar(content: Text(l10n.shareNoLists)));
        return;
      }
      target = lists.first;
    }

    setState(() => _adding = true);
    for (final item in items) {
      if (item.name.isEmpty) continue;
      await repo.addOrMergeProduct(
        listId: target.id,
        name: item.name,
        quantity: item.quantity,
        unit: item.unit,
        userId: userId,
      );
    }
    if (!mounted) return;
    setState(() => _adding = false);
    HapticFeedback.selectionClick();
    messenger.replaceSnackBar(
      SnackBar(
        content: Text(l10n.shareItemsAdded(items.length, target.name)),
        action: SnackBarAction(
          label: l10n.shareOpenList,
          onPressed: () => context.push('/list/${target!.id}', extra: target),
        ),
      ),
    );
  }

  Future<void> _addToMeal(BuildContext context) async {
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

    await repository.linkToMeal(mealId: picked.id, recipeId: widget.recipe.id);
    messenger.replaceSnackBar(
      SnackBar(content: Text(l10n.libraryAdded(picked.name))),
    );
  }

  void _openSourceViewer(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SourceViewerScreen(recipe: widget.recipe),
      ),
    );
  }
}

enum _IngredientState { inList, selected, atHome }

/// The saffron band with the recipe's picture framed in it, as on a meal.
/// Tapping the picture opens the recipe where it came from; a video says so
/// with a play mark.
class _Hero extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onOpenSource;
  final VoidCallback onShare;

  const _Hero({
    required this.recipe,
    required this.onOpenSource,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final isVideo = recipe.sourceType == RecipeSourceType.video;

    return ColoredBox(
      color: palette.saffronSoft,
      child: SafeArea(
        bottom: false,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                height: 226,
                width: double.infinity,
                child: Center(
                  child: Semantics(
                    button: true,
                    label: isVideo
                        ? l10n.recipeWatchVideo
                        : l10n.recipeOpenSource,
                    child: GestureDetector(
                      onTap: onOpenSource,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          RecipeThumbnail(
                            url: recipe.thumbnailUrl,
                            isVideo: isVideo,
                            width: 250,
                            height: 188,
                            radius: Radii.card,
                            fallbackArt: Art.cooking,
                            fallbackColor: palette.saffronSoft,
                          ),
                          if (isVideo)
                            Container(
                              width: 52,
                              height: 52,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: palette.card,
                                shape: BoxShape.circle,
                                boxShadow: palette.shadow(palette.ink),
                              ),
                              child: AppIcon(AppGlyph.play, color: palette.ink),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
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
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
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
                  icon: AppIcon(AppGlyph.more, color: palette.ink),
                  onSelected: (action) =>
                      action == 'share' ? onShare() : onOpenSource(),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'share',
                      child: Text(l10n.recipeShareTooltip),
                    ),
                    PopupMenuItem(
                      value: 'source',
                      child: Text(
                        isVideo ? l10n.recipeWatchVideo : l10n.recipeOpenSource,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final AppGlyph icon;
  final String label;

  const _Fact({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final color = context.palette.inkMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // A fixed box: the icon files are not drawn to one size, and the
        // facts should read as one row.
        SizedBox.square(dimension: 16, child: AppIcon(icon, color: color)),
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

class _ServingsStepper extends StatelessWidget {
  final int? base;
  final double factor;
  final List<double> multiples;
  final ValueChanged<double> onChanged;

  const _ServingsStepper({
    required this.base,
    required this.factor,
    required this.multiples,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final baseVal = base;

    final String display;
    final VoidCallback? less;
    final VoidCallback? more;
    if (baseVal != null) {
      final servings = (baseVal * factor).round();
      display = '$servings';
      less = servings > 1 ? () => onChanged((servings - 1) / baseVal) : null;
      more = servings < 99 ? () => onChanged((servings + 1) / baseVal) : null;
    } else {
      final idx = multiples.indexOf(factor);
      display = '×${formatAmount(factor)}';
      less = idx > 0 ? () => onChanged(multiples[idx - 1]) : null;
      more = idx >= 0 && idx < multiples.length - 1
          ? () => onChanged(multiples[idx + 1])
          : null;
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.recipeServingsTitle,
                style: AppText.title.copyWith(color: palette.ink),
              ),
              Text(
                l10n.recipeServingsHint,
                style: AppText.caption.copyWith(color: palette.inkFaint),
              ),
            ],
          ),
        ),
        const SizedBox(width: Insets.md),
        Container(
          padding: const EdgeInsets.all(Insets.xs),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(Radii.pill),
            border: Border.all(color: palette.divider),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _StepperButton(icon: FontAwesomeIcons.minus, onTap: less),
              SizedBox(
                width: 44,
                child: Text(
                  display,
                  textAlign: TextAlign.center,
                  style: AppText.title.copyWith(
                    color: palette.ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              _StepperButton(icon: FontAwesomeIcons.plus, onTap: more),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepperButton extends StatelessWidget {
  final FaIconData icon;
  final VoidCallback? onTap;

  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onTap != null;
    return Material(
      color: enabled ? palette.accentSoft : palette.sunken,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap!();
              },
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: FaIcon(
              icon,
              size: 14,
              color: enabled ? palette.onAccentSoft : palette.inkFaint,
            ),
          ),
        ),
      ),
    );
  }
}

/// An ingredient already waiting on the active list: the same shape as a
/// [ProductRow], with a basket in place of the tick, since there is nothing
/// to decide about it.
class _InListRow extends StatelessWidget {
  final String name;
  final String amount;
  final String? detail;

  const _InListRow({
    required this.name,
    required this.amount,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            height: 44,
            child: Center(
              child: Container(
                width: 28,
                height: 28,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: palette.accentSoft,
                  shape: BoxShape.circle,
                ),
                child: AppIcon(AppGlyph.cart, color: palette.onAccentSoft),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: AppText.bodyLarge.copyWith(color: palette.ink),
                ),
                if (detail != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    detail!,
                    style: AppText.caption.copyWith(
                      color: palette.onAccentSoft,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (amount.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 8, end: 2),
              child: Text(
                amount,
                style: AppText.caption.copyWith(
                  color: palette.inkMuted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(width: Insets.sm),
        ],
      ),
    );
  }
}

/// Steps as one card, numbered in the heading face like a written recipe.
class _StepsSection extends StatelessWidget {
  final List<String> steps;
  final VoidCallback onOpenSource;

  const _StepsSection({required this.steps, required this.onOpenSource});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    if (steps.isEmpty) {
      return _OpenSourceNote(
        message: l10n.recipeStepsEmpty,
        onOpenSource: onOpenSource,
      );
    }

    return AppCardList(
      dividerIndent: 56,
      children: [
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 20, 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${i + 1}',
                    style: AppText.displaySmall.copyWith(
                      color: palette.accent,
                      height: 1.1,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    steps[i],
                    style: AppText.body.copyWith(color: palette.ink),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Nothing to show here: say so, and point to where the recipe came from.
class _OpenSourceNote extends StatelessWidget {
  final String message;
  final VoidCallback onOpenSource;

  const _OpenSourceNote({required this.message, required this.onOpenSource});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InlineNote(message: message),
        const SizedBox(height: Insets.md),
        OutlinedButton.icon(
          onPressed: onOpenSource,
          icon: AppIcon(AppGlyph.link, color: context.palette.ink),
          label: Text(context.l10n.recipeOpenSource),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  final int selectedCount;
  final bool hasIngredients;
  final bool adding;
  final VoidCallback onPlan;
  final VoidCallback? onAddToList;

  const _BottomBar({
    required this.selectedCount,
    required this.hasIngredients,
    required this.adding,
    required this.onPlan,
    required this.onAddToList,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.divider)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          bottom > 0 ? bottom + Insets.sm : 16,
        ),
        // With no ingredients read there is nothing to add, so planning is
        // the one thing left to do here, rather than a disabled button
        // claiming everything is on the list.
        child: !hasIngredients
            ? FilledButton.icon(
                onPressed: onPlan,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: AppIcon(AppGlyph.calendar, color: palette.onAccent),
                label: Text(l10n.libraryAddToPlan),
              )
            : Row(
                children: [
                  RoundIconButton(
                    glyph: AppGlyph.calendar,
                    size: 56,
                    tooltip: l10n.libraryAddToPlan,
                    onPressed: onPlan,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: adding ? null : onAddToList,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      icon: adding
                          ? SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: palette.inkFaint,
                              ),
                            )
                          : AppIcon(
                              selectedCount > 0
                                  ? AppGlyph.plus
                                  : AppGlyph.check,
                              color: selectedCount > 0
                                  ? palette.onAccent
                                  : palette.inkFaint,
                            ),
                      label: Text(
                        selectedCount > 0
                            ? l10n.recipeAddItemsToList(selectedCount)
                            : l10n.recipeAllInList,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

/// Embedded YouTube / WebView viewer opened from the hero pill.
class _SourceViewerScreen extends StatefulWidget {
  final Recipe recipe;

  const _SourceViewerScreen({required this.recipe});

  @override
  State<_SourceViewerScreen> createState() => _SourceViewerScreenState();
}

class _SourceViewerScreenState extends State<_SourceViewerScreen> {
  YoutubePlayerController? _ytController;
  WebViewController? _webController;

  @override
  void initState() {
    super.initState();
    if (widget.recipe.sourceType == RecipeSourceType.video) {
      final videoId = YoutubePlayer.convertUrlToId(widget.recipe.sourceUrl);
      if (videoId != null) {
        _ytController = YoutubePlayerController(
          initialVideoId: videoId,
          flags: const YoutubePlayerFlags(autoPlay: false),
        );
      }
    } else {
      _webController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadRequest(Uri.parse(widget.recipe.sourceUrl));
    }
  }

  @override
  void dispose() {
    _ytController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.recipe.title),
        actions: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.kitchenSet, size: 18),
            tooltip: context.l10n.cookModeStart,
            onPressed: () =>
                context.pushReplacement('/cook', extra: widget.recipe),
          ),
          IconButton(
            icon: const FaIcon(
              FontAwesomeIcons.arrowUpRightFromSquare,
              size: 18,
            ),
            tooltip: context.l10n.recipeViewOpenExternally,
            onPressed: () => launchUrl(
              Uri.parse(widget.recipe.sourceUrl),
              mode: LaunchMode.externalApplication,
            ),
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_ytController != null) {
      return YoutubePlayer(controller: _ytController!);
    }
    if (widget.recipe.sourceType == RecipeSourceType.video) {
      return Center(child: Text(context.l10n.recipeViewBadLink));
    }
    if (_webController != null) {
      return WebViewWidget(controller: _webController!);
    }
    return const SizedBox.shrink();
  }
}

final _activeListProductsProvider =
    StreamProvider.family<List<Product>, String>((ref, listId) {
      return ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId);
    });
