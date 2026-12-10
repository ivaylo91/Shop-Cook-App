import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../products/item_composer.dart' show productSuggestionsProvider;
import '../shopping/category_label.dart';
import '../shopping/product_category.dart';

/// A horizontal row of aisle tiles: tap one and the things you usually buy
/// from that aisle come up, each one tap from the list.
class QuickAddAisles extends StatelessWidget {
  final String listId;

  const QuickAddAisles({super.key, required this.listId});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: ProductCategory.values.length,
        separatorBuilder: (_, __) => const SizedBox(width: Insets.sm),
        itemBuilder: (context, index) {
          final category = ProductCategory.values[index];
          return AisleTile(
            category: category,
            width: 80,
            maxLines: 2,
            onTap: () => showQuickAdd(context, listId: listId, aisle: category),
          );
        },
      ),
    );
  }
}

/// The aisles as a grid of four across on the Home screen.
///
/// By default shows the 4 primary supermarket aisles (matching Figma Screen 01);
/// tapping "All" toggles [showAll] to reveal all 8 aisles.
class AisleGrid extends StatelessWidget {
  final String listId;
  final bool showAll;

  const AisleGrid({super.key, required this.listId, this.showAll = false});

  @override
  Widget build(BuildContext context) {
    final all = [
      for (final category in ProductCategory.values)
        if (category != ProductCategory.other) category,
    ];
    final aisles = showAll ? all : all.take(4).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 4;
        final width = constraints.maxWidth / columns;
        return Wrap(
          runSpacing: Insets.md,
          children: [
            for (final category in aisles)
              SizedBox(
                width: width,
                child: Center(
                  child: AisleTile(
                    category: category,
                    width: width,
                    maxLines: 2,
                    onTap: () =>
                        showQuickAdd(context, listId: listId, aisle: category),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One aisle: a `64×64` rounded-16 pastel tile with a clean line icon, and its
/// label underneath — matching Figma `Category Tile` (node `3:50`).
class AisleTile extends StatelessWidget {
  final ProductCategory category;
  final VoidCallback onTap;
  final double width;
  final int maxLines;

  const AisleTile({
    super.key,
    required this.category,
    required this.onTap,
    this.width = 80,
    this.maxLines = 2,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = category.label(context.l10n);

    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: PressScale(
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: width,
            child: Column(
              children: [
                AisleBadge.tile(category: category),
                const SizedBox(height: Insets.sm),
                Text(
                  label,
                  maxLines: maxLines,
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: palette.ink),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The sheet for one aisle: what you have bought from it before, most used
/// first, then a few common things, each a chip that adds it to the list.
Future<void> showQuickAdd(
  BuildContext context, {
  required String listId,
  required ProductCategory aisle,
}) {
  return showAppSheet<void>(
    context: context,
    title: aisle.label(context.l10n),
    builder: (context) => _QuickAddSheet(listId: listId, aisle: aisle),
  );
}

/// The names offered for [aisle]: the user's own first, by how often they
/// were bought, then [starters] they have not bought yet. Compared without
/// case, so "milk" in the history hides the starter "Milk".
List<String> quickAddNames({
  required ProductCategory aisle,
  required List<({String name, int uses})> history,
  required List<String> starters,
  int limit = 24,
}) {
  final seen = <String>{};
  final names = <String>[];
  final own = [...history.where((h) => categorize(h.name) == aisle)]
    ..sort((a, b) => b.uses.compareTo(a.uses));
  for (final name in [for (final h in own) h.name, ...starters]) {
    if (seen.add(name.trim().toLowerCase())) names.add(name.trim());
    if (names.length == limit) break;
  }
  return names;
}

class _QuickAddSheet extends ConsumerStatefulWidget {
  final String listId;
  final ProductCategory aisle;

  const _QuickAddSheet({required this.listId, required this.aisle});

  @override
  ConsumerState<_QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends ConsumerState<_QuickAddSheet> {
  final _added = <String>{};
  List<String>? _names;

  Future<void> _add(String name) async {
    if (_added.contains(name)) return;
    HapticFeedback.selectionClick();
    setState(() => _added.add(name));
    await ref
        .read(shoppingListRepositoryProvider)
        .addOrMergeProduct(listId: widget.listId, name: name);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final suggestionsAsync = ref.watch(productSuggestionsProvider);
    final suggestions = suggestionsAsync.valueOrNull ?? const [];
    final computed = quickAddNames(
      aisle: widget.aisle,
      history: [for (final s in suggestions) (name: s.name, uses: s.uses)],
      starters: starterItems(widget.aisle, language),
    );
    if (suggestionsAsync.hasValue) _names ??= computed;
    final names = _names ?? computed;

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: AisleBadge.tile(category: widget.aisle)),
          const SizedBox(height: Insets.md),
          Text(
            l10n.quickAddHint,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(color: palette.inkMuted),
          ),
          const SizedBox(height: Insets.lg),
          Wrap(
            spacing: Insets.sm,
            runSpacing: Insets.sm,
            alignment: WrapAlignment.center,
            children: [
              for (final name in names)
                _added.contains(name)
                    ? InputChip(
                        avatar: FaIcon(
                          FontAwesomeIcons.check,
                          size: 12,
                          color: palette.onAccent,
                        ),
                        label: Text(
                          name,
                          style: TextStyle(color: palette.onAccent),
                        ),
                        backgroundColor: palette.accent,
                        side: BorderSide.none,
                        shape: const StadiumBorder(),
                        onPressed: () {},
                      )
                    : ActionChip(
                        avatar: FaIcon(
                          FontAwesomeIcons.plus,
                          size: 11,
                          color: palette.accent,
                        ),
                        label: Text(name),
                        backgroundColor: palette.card,
                        side: BorderSide(color: palette.divider),
                        shape: const StadiumBorder(),
                        onPressed: () => _add(name),
                      ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A few common things from each aisle, for someone whose history does not
/// cover it yet. In the app's language: Bulgarian, or English otherwise.
List<String> starterItems(ProductCategory aisle, String language) {
  final bg = language == 'bg';
  return switch (aisle) {
    ProductCategory.produce =>
      bg
          ? [
              'Домати',
              'Краставици',
              'Картофи',
              'Лук',
              'Чесън',
              'Моркови',
              'Банани',
              'Ябълки',
              'Лимони',
            ]
          : [
              'Tomatoes',
              'Cucumbers',
              'Potatoes',
              'Onions',
              'Garlic',
              'Carrots',
              'Bananas',
              'Apples',
              'Lemons',
            ],
    ProductCategory.bakery =>
      bg
          ? ['Хляб', 'Питка', 'Багета', 'Кифли', 'Кори за баница']
          : ['Bread', 'Baguette', 'Rolls', 'Croissants', 'Tortillas'],
    ProductCategory.meatAndFish =>
      bg
          ? ['Пилешко филе', 'Кайма', 'Свинско', 'Наденица', 'Шунка', 'Сьомга']
          : [
              'Chicken breast',
              'Minced meat',
              'Pork',
              'Sausages',
              'Ham',
              'Salmon',
            ],
    ProductCategory.dairyAndEggs =>
      bg
          ? [
              'Прясно мляко',
              'Кисело мляко',
              'Сирене',
              'Кашкавал',
              'Масло',
              'Яйца',
            ]
          : ['Milk', 'Yoghurt', 'Cheese', 'Butter', 'Eggs', 'Cream'],
    ProductCategory.frozen =>
      bg
          ? ['Замразен грах', 'Сладолед', 'Замразени зеленчуци', 'Пица']
          : ['Frozen peas', 'Ice cream', 'Frozen vegetables', 'Pizza'],
    ProductCategory.pantry =>
      bg
          ? [
              'Олио',
              'Зехтин',
              'Ориз',
              'Макарони',
              'Брашно',
              'Захар',
              'Сол',
              'Боб',
            ]
          : [
              'Olive oil',
              'Rice',
              'Pasta',
              'Flour',
              'Sugar',
              'Salt',
              'Beans',
              'Tomato paste',
            ],
    ProductCategory.drinks =>
      bg
          ? ['Вода', 'Кафе', 'Чай', 'Портокалов сок', 'Бира']
          : ['Water', 'Coffee', 'Tea', 'Orange juice', 'Beer'],
    ProductCategory.household =>
      bg
          ? [
              'Тоалетна хартия',
              'Препарат за съдове',
              'Прах за пране',
              'Торби за боклук',
              'Сапун',
            ]
          : [
              'Toilet paper',
              'Dish soap',
              'Laundry detergent',
              'Bin bags',
              'Soap',
            ],
    ProductCategory.other => const [],
  };
}
