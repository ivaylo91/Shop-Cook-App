import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/localization.dart';
import 'menu_catalog.dart';
import 'menu_ui.dart';
import 'weekly_menu.dart';

class MenuShoppingScreen extends ConsumerStatefulWidget {
  const MenuShoppingScreen({super.key});

  @override
  ConsumerState<MenuShoppingScreen> createState() => _MenuShoppingScreenState();
}

class _MenuShoppingScreenState extends ConsumerState<MenuShoppingScreen> {
  bool _saving = false;

  Future<void> _toggle(WeeklyMenu menu, MenuProduct product) async {
    if (_saving) return;
    final checked = {...menu.checked};
    if (!checked.add(product)) checked.remove(product);
    setState(() => _saving = true);
    try {
      await ref
          .read(weeklyMenuProvider.notifier)
          .save(menu.withChecked(checked));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.menuSaveError)));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    final menu = ref.watch(weeklyMenuProvider);
    if (menu == null || menu.expired) {
      return Scaffold(
        backgroundColor: colors.ground,
        body: SafeArea(
          bottom: false,
          minimum: const EdgeInsets.only(top: 44),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                l10n.menuShoppingTitle,
                style: menuText(colors.text, 24, 32),
              ),
              const SizedBox(height: 8),
              Text(l10n.menuShoppingEmpty, style: menuText(colors.sub, 16, 24)),
              const SizedBox(height: 24),
              MenuButton(
                l10n.menuStart,
                icon: 'sparkles',
                onPressed: () => context.go('/plan'),
              ),
              const SizedBox(height: 12),
              MenuButton(
                l10n.pantryTitle,
                secondary: true,
                onPressed: () => context.push('/pantry'),
              ),
            ],
          ),
        ),
      );
    }
    final items = menu.groceries
      ..sort((a, b) {
        int rank(MenuProduct product) => switch (product) {
          MenuProduct.chicken => 0,
          MenuProduct.tomatoes => 1,
          MenuProduct.yogurt => 2,
          MenuProduct.cucumbers => 3,
          MenuProduct.feta => 4,
          MenuProduct.orzo => 5,
          _ => 6 + product.index,
        };
        return rank(a.product).compareTo(rank(b.product));
      });
    final grouped = <MenuStore?, List<MenuGrocery>>{};
    for (final item in items) {
      grouped.putIfAbsent(item.store, () => []).add(item);
    }
    final groups = grouped.entries.toList()
      ..sort((a, b) => (a.key?.index ?? -1).compareTo(b.key?.index ?? -1));
    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 44),
        child: Column(
          children: [
            MenuHeader(
              title: l10n.menuShoppingTitle,
              subtitle:
                  '${context.menuRange(menu.start, menuDate(menu.start, 6))}  ·  ${l10n.menuItems(items.length)}',
              actions: [
                MenuIconButton(
                  icon: 'sparkles',
                  label: l10n.menuStoreOffers,
                  onPressed: () => context.push('/weekly-shopping/offers'),
                ),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  _StoreSummary(menu: menu, groups: groups),
                  const SizedBox(height: 24),
                  for (final (index, group) in groups.indexed) ...[
                    if (index > 0) const SizedBox(height: 24),
                    _StoreHeader(store: group.key, items: group.value),
                    const SizedBox(height: 8),
                    for (final item in group.value)
                      _GroceryRow(
                        item: item,
                        checked: menu.checked.contains(item.product),
                        onTap: _saving
                            ? null
                            : () => _toggle(menu, item.product),
                      ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    l10n.menuEstimateNotice,
                    style: menuText(colors.muted, 12, 16),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: colors.link),
                    onPressed: () => context.push('/pantry'),
                    child: Text(l10n.pantryTitle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _storeColors = [MenuColors.gold, Color(0xFF13231B), Color(0xFF9FD3B0)];

int _total(Iterable<MenuGrocery> items) =>
    items.fold(0, (total, item) => total + item.cost);
int _savings(Iterable<MenuGrocery> items) =>
    items.fold(0, (total, item) => total + item.savings);

class _StoreSummary extends StatelessWidget {
  const _StoreSummary({required this.menu, required this.groups});

  final WeeklyMenu menu;
  final List<MapEntry<MenuStore?, List<MenuGrocery>>> groups;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    final totals = groups.map((group) => _total(group.value)).toList();
    final amount = context.menuCost(menu.cost);
    final hasStores = groups.first.key != null;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.brand,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  hasStores
                      ? l10n.menuShoppingFromStores(amount, groups.length)
                      : amount,
                  style: menuText(Colors.white, 18, 24, FontWeight.w500),
                ),
              ),
              if (menu.savings > 0) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.menuSaveAmount(context.menuCost(menu.savings)),
                    textAlign: TextAlign.end,
                    style: menuText(
                      const Color(0xFFDEEBE4),
                      12,
                      16,
                      FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (index, total) in totals.indexed) ...[
                if (index > 0) const SizedBox(width: 4),
                Expanded(
                  flex: total,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: _storeColors[index],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final (index, group) in groups.indexed)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: _storeColors[index],
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        '${_store(context, group.key)}  ${context.menuCost(totals[index])}',
                        style: menuText(Colors.white, 12, 16, FontWeight.w500),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

String _store(BuildContext context, MenuStore? store) => store == null
    ? context.l10n.menuAnyStore
    : context.menuName(store.en, store.bg);

class _StoreHeader extends StatelessWidget {
  const _StoreHeader({required this.store, required this.items});

  final MenuStore? store;
  final List<MenuGrocery> items;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return Row(
      children: [
        if (store != null) ...[
          MenuStoreLogo(store!, size: 32),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Text(
            _store(context, store),
            style: menuText(colors.text, 16, 24, FontWeight.w500),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '${context.l10n.menuItems(items.length)}  ·  ${context.menuCost(_total(items))}',
            textAlign: TextAlign.end,
            style: menuText(colors.sub, 14, 20),
          ),
        ),
      ],
    );
  }
}

class _GroceryRow extends StatelessWidget {
  const _GroceryRow({required this.item, required this.checked, this.onTap});

  final MenuGrocery item;
  final bool checked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return Semantics(
      checked: checked,
      enabled: onTap != null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: checked ? MenuColors.primary : colors.card,
                  border: Border.all(
                    color: checked
                        ? MenuColors.primary
                        : colors.secondaryBorder,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: checked
                    ? const Center(
                        child: MenuIcon('check', color: Colors.white),
                      )
                    : null,
              ),
              const SizedBox(width: 12),
              Opacity(
                opacity: checked ? 0.6 : 1,
                child: _GroceryPhoto(item.product, 40),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.menuName(item.product.en, item.product.bg),
                      style: menuText(
                        checked ? colors.muted : colors.text,
                        14,
                        20,
                        FontWeight.w500,
                      ),
                    ),
                    Text(
                      context.menuQuantity(item.product, item.quantity),
                      style: menuText(colors.sub, 12, 16),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    context.menuCost(item.cost),
                    style: menuText(
                      checked ? colors.muted : colors.text,
                      14,
                      20,
                      FontWeight.w600,
                    ),
                  ),
                  if (item.savings > 0)
                    _Badge(
                      slot: MenuSlot.lunch,
                      label: context.l10n.menuOfferBadge,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MenuOffersScreen extends ConsumerStatefulWidget {
  const MenuOffersScreen({super.key});

  @override
  ConsumerState<MenuOffersScreen> createState() => _MenuOffersScreenState();
}

class _MenuOffersScreenState extends ConsumerState<MenuOffersScreen> {
  MenuStore? _storeFilter;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    final menu = ref.watch(weeklyMenuProvider);
    final active = menu != null && !menu.expired ? menu : null;
    final stores = active?.choices.stores ?? const <MenuStore>{};
    final selected = stores.contains(_storeFilter) ? _storeFilter : null;
    final discounted = [
      for (final item in active?.groceries ?? const <MenuGrocery>[])
        if (item.savings > 0 && (selected == null || item.store == selected))
          item,
    ]..sort((a, b) => b.savings.compareTo(a.savings));
    return Scaffold(
      backgroundColor: colors.ground,
      body: SafeArea(
        bottom: false,
        minimum: const EdgeInsets.only(top: 44),
        child: Column(
          children: [
            MenuHeader(
              title: l10n.menuOfferTitle,
              subtitle: active == null
                  ? l10n.menuReferencePrices
                  : '${context.menuRange(active.start, menuDate(active.start, 6))}  ·  ${l10n.menuReferencePrices}',
              leading: MenuIconButton(
                icon: 'back',
                label: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => context.canPop()
                    ? context.pop()
                    : context.go('/weekly-shopping'),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      MenuChip(
                        l10n.menuAllStores,
                        selected: selected == null,
                        onTap: () => setState(() => _storeFilter = null),
                      ),
                      for (final store in stores)
                        MenuChip(
                          _store(context, store),
                          selected: selected == store,
                          onTap: () => setState(() => _storeFilter = store),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.menuForMenu,
                          style: menuText(colors.text, 18, 24, FontWeight.w500),
                        ),
                      ),
                      if (discounted.isNotEmpty)
                        Text(
                          l10n.menuSaveAmount(
                            context.menuCost(_savings(discounted)),
                          ),
                          style: menuText(colors.link, 12, 16, FontWeight.w600),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (discounted.isEmpty)
                    Text(
                      l10n.menuOfferEmpty,
                      style: menuText(colors.sub, 16, 24),
                    )
                  else
                    for (final item in discounted)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OfferCard(item: item, menu: active!),
                      ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.menuEstimateNotice,
                    style: menuText(colors.muted, 12, 16),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.item, required this.menu});

  final MenuGrocery item;
  final WeeklyMenu menu;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final product = item.product;
    final meals = [
      for (final meal in menu.meals.toSet())
        if (meal.ingredients.containsKey(product))
          context.menuName(meal.en, meal.bg),
    ];
    final percentage =
        ((product.regular - product.reference) * 100 / product.regular).round();
    final unit = context.menuQuantity(product, product.offerQuantity);
    final packageFactor = product.byPiece ? 1 : product.offerQuantity / 1000;
    return MenuCard(
      child: Row(
        children: [
          _GroceryPhoto(product, 72),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.menuName(product.en, product.bg)}, $unit',
                  style: menuText(colors.text, 14, 20, FontWeight.w500),
                ),
                Text(
                  context.l10n.menuForDishes(meals.take(2).join(', ')),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: menuText(colors.sub, 12, 16),
                ),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      context.menuMoney(
                        (product.reference * packageFactor).round(),
                        decimals: true,
                      ),
                      style: menuText(colors.text, 16, 24, FontWeight.w600),
                    ),
                    Text(
                      context.menuMoney(
                        (product.regular * packageFactor).round(),
                        decimals: true,
                      ),
                      style: menuText(colors.muted, 12, 16),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Badge(slot: MenuSlot.dinner, label: '−$percentage%'),
              const SizedBox(height: 4),
              Text(
                _store(context, item.store),
                style: menuText(colors.sub, 12, 16),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.slot, required this.label});

  final MenuSlot slot;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final (background, foreground) = colors.meal(slot);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label, style: menuText(foreground, 12, 16, FontWeight.w600)),
    );
  }
}

class _GroceryPhoto extends StatelessWidget {
  const _GroceryPhoto(this.product, this.size);

  final MenuProduct product;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final photo = product.photo;
    return SizedBox.square(
      dimension: size,
      child: photo == null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: ColoredBox(
                color: colors.selected,
                child: Center(child: MenuIcon('leaf', color: colors.link)),
              ),
            )
          : MenuPhoto('groceries', photo),
    );
  }
}
