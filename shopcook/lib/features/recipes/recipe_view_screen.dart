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
import 'ingredient_parser.dart';

/// Native Recipe Detail screen matching Figma Screen 04 (`04 · Рецепта (детайл)`):
/// Full-bleed hero image with floating back/heart/share & watch-video pill,
/// overlapping rounded content sheet, stats row, Ingredients / Preparation
/// segmented control, live servings scaler, smart ingredient statuses (already
/// in list / selected to add / have at home), and sticky bottom CTA bar.
class RecipeViewScreen extends ConsumerStatefulWidget {
  final Recipe recipe;

  const RecipeViewScreen({super.key, required this.recipe});

  @override
  ConsumerState<RecipeViewScreen> createState() => _RecipeViewScreenState();
}

class _RecipeViewScreenState extends ConsumerState<RecipeViewScreen> {
  int _tab = 0; // 0 = Ingredients, 1 = Steps
  double _factor = 1.0;
  bool _favourite = false;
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
    final sourceHost = _sourceLabel(l10n, widget.recipe);

    return Scaffold(
      backgroundColor: palette.surface,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _HeroHeader(
                  recipe: widget.recipe,
                  favourite: _favourite,
                  onBack: () => Navigator.maybePop(context),
                  onToggleFavourite: () {
                    HapticFeedback.selectionClick();
                    setState(() => _favourite = !_favourite);
                  },
                  onShare: () => SharePlus.instance.share(
                    ShareParams(text: '$title\n${widget.recipe.sourceUrl}'),
                  ),
                  onOpenSource: () => _openSourceViewer(context),
                ),
              ),
              SliverToBoxAdapter(
                child: Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    decoration: BoxDecoration(
                      color: palette.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(Radii.sheet),
                      ),
                    ),
                    padding: const EdgeInsets.fromLTRB(
                      Insets.lg,
                      Insets.xl,
                      Insets.lg,
                      120,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isVideo
                                  ? Icons.play_arrow_outlined
                                  : Icons.language_rounded,
                              size: 14,
                              color: palette.tomato,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                sourceHost,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.caption.copyWith(
                                  color: palette.inkMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          title,
                          style: AppText.titleLarge.copyWith(color: palette.ink),
                        ),
                        const SizedBox(height: Insets.lg2),
                        _StatsRow(loaded: loaded),
                        const SizedBox(height: Insets.lg2),
                        _SegmentedTabs(
                          selectedIndex: _tab,
                          ingredientsLabel: l10n.recipeTabIngredients(
                            rawIngredients.length,
                          ),
                          stepsLabel: l10n.recipeTabSteps(steps.length),
                          onChanged: (idx) => setState(() => _tab = idx),
                        ),
                        const SizedBox(height: Insets.lg2),
                        detailsAsync.when(
                          loading: () => const SkeletonRows(count: 4),
                          error: (_, __) => InlineNote(
                            message: l10n.cookModeUnavailableMessage,
                          ),
                          data: (recipeData) {
                            if (_tab == 1) {
                              return _StepsSection(
                                steps: steps,
                                onStartCookMode: () => context.push(
                                  '/cook',
                                  extra: widget.recipe,
                                ),
                                onOpenSource: () => _openSourceViewer(context),
                              );
                            }
                            if (!recipeData.hasIngredients) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  InlineNote(
                                    message: l10n.cookModeUnavailableMessage,
                                  ),
                                  const SizedBox(height: Insets.md),
                                  OutlinedButton.icon(
                                    onPressed: () => _openSourceViewer(context),
                                    icon: const Icon(
                                      Icons.open_in_new_rounded,
                                      size: 18,
                                    ),
                                    label: Text(l10n.recipeOpenSource),
                                  ),
                                ],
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
                                const SizedBox(height: Insets.lg2),
                                AppCard(
                                  padding: EdgeInsets.zero,
                                  child: Column(
                                    children: [
                                      for (
                                        var i = 0;
                                        i < parsedIngredients.length;
                                        i++
                                      ) ...[
                                        if (i > 0)
                                          Divider(
                                            height: 1,
                                            thickness: 1,
                                            indent: 56,
                                            color: palette.divider,
                                          ),
                                        _IngredientRow(
                                          parsed: parsedIngredients[i],
                                          state: states[i],
                                          activeListName: activeList?.name,
                                          onTap:
                                              states[i] ==
                                                  _IngredientState.inList
                                              ? null
                                              : () {
                                                  HapticFeedback.selectionClick();
                                                  setState(() {
                                                    _overrides[i] =
                                                        states[i] !=
                                                        _IngredientState
                                                            .selected;
                                                  });
                                                },
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _StickyBottomBar(
              selectedCount: selectedIndices.length,
              totalCount: parsedIngredients.length,
              adding: _adding,
              onPlan: () => _addToMeal(context),
              onAddToList: selectedIndices.isEmpty
                  ? null
                  : () => _addSelectedToList(
                      context,
                      [for (final i in selectedIndices) parsedIngredients[i]],
                      activeList,
                    ),
            ),
          ),
        ],
      ),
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

class _HeroHeader extends StatelessWidget {
  final Recipe recipe;
  final bool favourite;
  final VoidCallback onBack;
  final VoidCallback onToggleFavourite;
  final VoidCallback onShare;
  final VoidCallback onOpenSource;

  const _HeroHeader({
    required this.recipe,
    required this.favourite,
    required this.onBack,
    required this.onToggleFavourite,
    required this.onShare,
    required this.onOpenSource,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final isVideo = recipe.sourceType == RecipeSourceType.video;
    final hasPhoto = recipe.thumbnailUrl.isNotEmpty;

    final fallback = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.7, -1),
          end: Alignment(0.7, 1),
          colors: [Color(0xFFF2A86B), Color(0xFFB24D33)],
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant_rounded,
        size: 96,
        color: Colors.white.withValues(alpha: 0.35),
      ),
    );

    return SizedBox(
      height: 280,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasPhoto)
            Image.network(
              recipe.thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => fallback,
            )
          else
            fallback,
          // Top readability scrim
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 110,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.32),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Top floating circular actions
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Insets.lg,
                  Insets.sm,
                  Insets.lg,
                  0,
                ),
                child: Row(
                  children: [
                    RoundIconButton(
                      materialIcon: Icons.arrow_back_rounded,
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                      backgroundColor: palette.card,
                      foregroundColor: palette.ink,
                      borderColor: Colors.transparent,
                      onPressed: onBack,
                    ),
                    const Spacer(),
                    RoundIconButton(
                      materialIcon: favourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      tooltip: l10n.navRecipes,
                      backgroundColor: palette.card,
                      foregroundColor: favourite ? palette.tomato : palette.ink,
                      borderColor: Colors.transparent,
                      onPressed: onToggleFavourite,
                    ),
                    const SizedBox(width: Insets.sm),
                    RoundIconButton(
                      materialIcon: Icons.share_outlined,
                      tooltip: l10n.recipeShareTooltip,
                      backgroundColor: palette.card,
                      foregroundColor: palette.ink,
                      borderColor: Colors.transparent,
                      onPressed: onShare,
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Watch video / Open source pill
          Positioned(
            left: Insets.lg,
            bottom: 44,
            child: Material(
              color: Colors.black.withValues(alpha: 0.48),
              borderRadius: BorderRadius.circular(Radii.pill),
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.pill),
                onTap: onOpenSource,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isVideo
                            ? Icons.play_arrow_outlined
                            : Icons.language_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        isVideo ? l10n.recipeWatchVideo : l10n.recipeOpenSource,
                        style: AppText.caption.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final RecipeImport? loaded;

  const _StatsRow({required this.loaded});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final minutes = loaded?.minutes ?? 0;
    final servings = loaded == null ? null : baseServings(loaded!.servings);
    final stepsCount = loaded?.steps.length ?? 0;

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.schedule_rounded,
            value: minutes > 0 ? l10n.cookModeMinutes(minutes) : '—',
            label: l10n.recipeStatTime,
          ),
        ),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department_outlined,
            value: servings != null ? '$servings' : '—',
            label: l10n.recipeStatServings,
          ),
        ),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: _StatCard(
            icon: Icons.restaurant_rounded,
            value: stepsCount > 0 ? '$stepsCount' : '—',
            label: l10n.recipeStatSteps,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.sm,
        vertical: Insets.md,
      ),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(Radii.md),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: palette.tomato),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.bodyStrong.copyWith(color: palette.ink),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(color: palette.inkMuted),
          ),
        ],
      ),
    );
  }
}

class _SegmentedTabs extends StatelessWidget {
  final int selectedIndex;
  final String ingredientsLabel;
  final String stepsLabel;
  final ValueChanged<int> onChanged;

  const _SegmentedTabs({
    required this.selectedIndex,
    required this.ingredientsLabel,
    required this.stepsLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    Widget segment(int index, String label) {
      final active = selectedIndex == index;
      return Expanded(
        child: GestureDetector(
          onTap: () => onChanged(index),
          child: AnimatedContainer(
            duration: context.reduceMotion ? Duration.zero : Motion.fast,
            curve: Motion.enter,
            height: 40,
            decoration: BoxDecoration(
              color: active ? palette.card : Colors.transparent,
              borderRadius: BorderRadius.circular(Radii.pill),
              boxShadow: active ? palette.cardShadow : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.label.copyWith(
                color: active ? palette.ink : palette.inkMuted,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 48,
      padding: const EdgeInsets.all(Insets.xs),
      decoration: BoxDecoration(
        color: palette.sunken,
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Row(
        children: [
          segment(0, ingredientsLabel),
          const SizedBox(width: Insets.xs),
          segment(1, stepsLabel),
        ],
      ),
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
                style: AppText.bodyStrong.copyWith(color: palette.ink),
              ),
              Text(
                l10n.recipeServingsHint,
                style: AppText.caption.copyWith(color: palette.inkMuted),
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
              _StepperCircle(
                icon: Icons.remove_rounded,
                backgroundColor: palette.sunken,
                foregroundColor: less == null ? palette.inkFaint : palette.ink,
                onTap: less,
              ),
              SizedBox(
                width: 36,
                child: Text(
                  display,
                  textAlign: TextAlign.center,
                  style: AppText.headline.copyWith(color: palette.ink),
                ),
              ),
              _StepperCircle(
                icon: Icons.add_rounded,
                backgroundColor: palette.accentSoft,
                foregroundColor: more == null
                    ? palette.inkFaint
                    : palette.accent,
                onTap: more,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepperCircle extends StatelessWidget {
  final IconData icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback? onTap;

  const _StepperCircle({
    required this.icon,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(child: Icon(icon, size: 20, color: foregroundColor)),
        ),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final ParsedIngredient parsed;
  final _IngredientState state;
  final String? activeListName;
  final VoidCallback? onTap;

  const _IngredientRow({
    required this.parsed,
    required this.state,
    required this.activeListName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final amount = '${parsed.quantity} ${parsed.unit}'.trim();

    final Widget indicator = switch (state) {
      _IngredientState.inList => Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.accentSoft,
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        child: Icon(
          Icons.shopping_cart_outlined,
          size: 16,
          color: palette.accent,
        ),
      ),
      _IngredientState.selected => Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.accent,
          borderRadius: BorderRadius.circular(Radii.sm),
        ),
        child: Icon(Icons.check_rounded, size: 16, color: palette.onAccent),
      ),
      _IngredientState.atHome => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.sm),
          border: Border.all(color: palette.inkFaint, width: 2),
        ),
      ),
    };

    final String? subtitle = switch (state) {
      _IngredientState.inList when activeListName != null =>
        l10n.recipeAlreadyInList(activeListName!),
      _IngredientState.atHome => l10n.recipeHaveAtHome,
      _ => null,
    };

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Insets.lg,
            vertical: Insets.md,
          ),
          child: Row(
            children: [
              indicator,
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      parsed.name,
                      style: AppText.bodyStrong.copyWith(
                        color: state == _IngredientState.atHome
                            ? palette.inkMuted
                            : palette.ink,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: AppText.caption.copyWith(
                          color: state == _IngredientState.inList
                              ? palette.accent
                              : palette.inkFaint,
                        ),
                      ),
                  ],
                ),
              ),
              if (amount.isNotEmpty) ...[
                const SizedBox(width: Insets.md),
                Text(
                  amount,
                  style: AppText.label.copyWith(color: palette.inkMuted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepsSection extends StatelessWidget {
  final List<String> steps;
  final VoidCallback onStartCookMode;
  final VoidCallback onOpenSource;

  const _StepsSection({
    required this.steps,
    required this.onStartCookMode,
    required this.onOpenSource,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    if (steps.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InlineNote(message: l10n.recipeStepsEmpty),
          const SizedBox(height: Insets.md),
          OutlinedButton.icon(
            onPressed: onOpenSource,
            icon: const Icon(Icons.open_in_new_rounded, size: 18),
            label: Text(l10n.recipeOpenSource),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          if (i > 0) const SizedBox(height: Insets.md),
          AppCard(
            padding: const EdgeInsets.all(Insets.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: palette.accentSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${i + 1}',
                    style: AppText.label.copyWith(
                      fontWeight: FontWeight.w600,
                      color: palette.accentPressed,
                    ),
                  ),
                ),
                const SizedBox(width: Insets.md),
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
        const SizedBox(height: Insets.lg),
        OutlinedButton.icon(
          onPressed: onStartCookMode,
          icon: const FaIcon(FontAwesomeIcons.kitchenSet, size: 15),
          label: Text(l10n.cookModeStartCooking),
        ),
      ],
    );
  }
}

class _StickyBottomBar extends StatelessWidget {
  final int selectedCount;
  final int totalCount;
  final bool adding;
  final VoidCallback onPlan;
  final VoidCallback? onAddToList;

  const _StickyBottomBar({
    required this.selectedCount,
    required this.totalCount,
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
        color: palette.card,
        boxShadow: palette.cardShadow,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Insets.lg,
          14,
          Insets.lg,
          bottom > 0 ? bottom + Insets.sm : 18,
        ),
        child: Row(
          children: [
            RoundIconButton(
              size: 52,
              materialIcon: Icons.calendar_today_outlined,
              tooltip: l10n.libraryAddToPlan,
              onPressed: onPlan,
            ),
            const SizedBox(width: Insets.md),
            Expanded(
              child: PressScale(
                child: FilledButton.icon(
                  onPressed: adding ? null : onAddToList,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: adding
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: palette.onAccent,
                          ),
                        )
                      : Icon(
                          selectedCount > 0
                              ? Icons.add_rounded
                              : Icons.check_rounded,
                          size: 20,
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

final _activeListProductsProvider = StreamProvider.family<List<Product>, String>(
  (ref, listId) {
    return ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId);
  },
);
