import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/money.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../products/item_composer.dart';
import '../products/item_sheet.dart';
import '../review/review_prompt.dart';
import '../sharing/changed_by.dart';
import 'category_label.dart';
import 'product_category.dart';

/// Everything to buy across every meal in one flat, aisle-ordered checklist —
/// the view you actually want while walking around a shop, one-handed.
class ShoppingModeScreen extends ConsumerWidget {
  final ShoppingList list;

  const ShoppingModeScreen({super.key, required this.list});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(_shopProductsProvider(list.id));
    final meals =
        ref.watch(_shopMealsProvider(list.id)).valueOrNull ?? const [];
    final mealNames = {for (final meal in meals) meal.id: meal.name};

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(
          title: context.l10n.shoppingTitle,
          subtitle: list.name,
          back: true,
          backGlyph: AppGlyph.close,
        ),
        // The composer stays reachable while shopping: remembering something
        // mid-aisle should not mean backing out of the view you are using.
        body: Column(
          children: [
            Expanded(child: _body(context, ref, productsAsync, mealNames)),
            ItemComposer(
              listId: list.id,
              hintText: context.l10n.shopComposerHint,
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Product>> productsAsync,
    Map<String, String> mealNames,
  ) {
    final palette = context.palette;
    final l10n = context.l10n;

    return productsAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(Insets.lg),
        child: SkeletonRows(count: 4),
      ),
      error: (_, __) => ErrorState(
        title: l10n.shopListError,
        details: l10n.shopListErrorDetail,
        onRetry: () => ref.invalidate(_shopProductsProvider(list.id)),
      ),
      data: (products) {
        if (products.isEmpty) {
          return EmptyState(
            icon: FontAwesomeIcons.cartShopping,
            art: Art.bag,
            title: l10n.shopEmptyTitle,
            message: l10n.shopEmptyMessage,
            actionLabel: l10n.shopEmptyAction,
            onAction: () => Navigator.pop(context),
          );
        }

        final remaining = products.where((p) => !p.isChecked).toList();
        final picked = products.where((p) => p.isChecked).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(
            Insets.lg,
            0,
            Insets.lg,
            Insets.xxl,
          ),
          children: [
            _ProgressHero(
              picked: picked.length,
              total: products.length,
              pickedSpend: _sum(picked),
              listSpend: _sum(products),
              unpriced: products.where((p) => p.price == null).length,
            ),
            // Everything still to buy, and the celebration that replaces it,
            // resize as one block. Ticking the last item swaps an aisle for
            // the done card; without this the basket below jumped to its
            // new place at once, leaving a gap the card then faded into.
            _Resizing(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (remaining.isEmpty) ...[
                    const SizedBox(height: Insets.xl),
                    _DonePeak(
                      total: products.length,
                      // Only the list's own items clear; a meal's
                      // ingredients go with the meal once it is cooked.
                      onClear: picked.any((p) => p.mealId == null)
                          ? () async {
                              await _clearTicked(context, ref);
                              await shopFinished(ref);
                            }
                          : null,
                    ),
                  ],
                  // The user's own aisle order, so the list matches the shop
                  // they actually walk rather than the enum's declaration
                  // order.
                  for (final category in ref.watch(aisleOrderProvider))
                    ..._aisle(context, ref, category, remaining, mealNames),
                ],
              ),
            ),
            if (picked.isNotEmpty) ...[
              const SizedBox(height: Insets.xl),
              ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 6),
                minTileHeight: 54,
                shape: const Border(),
                collapsedShape: const Border(),
                leading: const Illustration(Art.basket, size: 34),
                title: Text(
                  l10n.shopInBasket,
                  style: AppText.title.copyWith(color: palette.inkMuted),
                ),
                subtitle: Text(
                  '${picked.length}',
                  style: AppText.caption.copyWith(color: palette.inkFaint),
                ),
                trailing: AppIcon(AppGlyph.down, color: palette.inkFaint),
                children: [
                  _ItemGroup(
                    tint: palette.ink,
                    products: picked,
                    mealNames: mealNames,
                    onToggle: (product, value) => _toggle(ref, product, value),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  /// Header plus grouped rows for one aisle, or nothing when it is empty.
  List<Widget> _aisle(
    BuildContext context,
    WidgetRef ref,
    ProductCategory category,
    List<Product> remaining,
    Map<String, String> mealNames,
  ) {
    final items = remaining
        .where((p) => ShoppingListRepository.aisleOf(p) == category)
        .toList();
    if (items.isEmpty) return const [];

    final tint = context.palette.aisle(category);
    return [
      const SizedBox(height: 20),
      SectionLabel(
        icon: category.icon,
        art: Art.of(category),
        label: category.label(context.l10n),
        countLabel: context.l10n.shopLeftCount(items.length),
        tile: context.palette.aisleTile(category),
        color: tint,
      ),
      const SizedBox(height: 20),
      _ItemGroup(
        tint: tint,
        products: items,
        mealNames: mealNames,
        onToggle: (product, value) => _toggle(ref, product, value),
      ),
    ];
  }

  /// Total of the priced rows only. Unpriced items are not zero — they are
  /// unknown — which is why the hero also says how many are missing.
  static double _sum(List<Product> products) =>
      products.fold(0, (total, product) => total + (product.price ?? 0));

  /// Takes the bought items off the list once the shop is done, so the
  /// list starts the next week empty, with an undo.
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

  void _toggle(WidgetRef ref, Product product, bool value) {
    ref
        .read(shoppingListRepositoryProvider)
        .toggleProductChecked(product.id, value);
  }
}

/// The one number that matters, sized so it reads at arm's length.
class _ProgressHero extends StatelessWidget {
  final int picked;
  final int total;
  final double pickedSpend;
  final double listSpend;
  final int unpriced;

  const _ProgressHero({
    required this.picked,
    required this.total,
    required this.pickedSpend,
    required this.listSpend,
    required this.unpriced,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final fill = palette.isDark ? palette.hero : palette.accent;
    final ink = palette.isDark ? palette.onHero : palette.onAccent;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(Radii.hero),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text('$picked', style: AppText.number.copyWith(color: ink)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.shopBasketTotal(total),
                      style: AppText.body.copyWith(
                        fontWeight: FontWeight.w600,
                        color: ink,
                      ),
                    ),
                    if (listSpend > 0)
                      Tooltip(
                        message: [
                          l10n.priceSoFar(context.money(listSpend)),
                          if (unpriced > 0) l10n.priceUnpriced(unpriced),
                        ].join(' · '),
                        child: Text(
                          l10n.priceSoFar(context.money(pickedSpend)),
                          style: AppText.caption.copyWith(
                            color: ink.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.saffron,
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Text(
                    l10n.shopFindCount(total - picked),
                    style: AppText.caption.copyWith(
                      color: palette.onSaffron,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          AppProgressBar(
            done: picked,
            total: total,
            color: palette.saffron,
            track: ink,
          ),
        ],
      ),
    );
  }
}

/// Lets its child change height over a moment rather than at once, so what
/// sits below glides to its new place. Movement, so it is skipped when the
/// phone asks for less.
class _Resizing extends StatelessWidget {
  final Widget child;

  const _Resizing({required this.child});

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;

    return AnimatedSize(
      duration: Motion.base,
      curve: Motion.enter,
      alignment: Alignment.topCenter,
      child: child,
    );
  }
}

/// The peak: the moment the last item goes in the basket.
class _DonePeak extends StatelessWidget {
  final int total;

  /// Clears the bought items off the list; null when there are none to
  /// clear.
  final VoidCallback? onClear;

  const _DonePeak({required this.total, this.onClear});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: Motion.slow,
      curve: Motion.emphasis,
      // The one celebration in the app, so it may overshoot. It fades in
      // over the first part of the scale, so it arrives rather than pops;
      // with motion reduced it only fades.
      builder: (context, scale, child) => Opacity(
        opacity: ((scale - 0.92) / 0.06).clamp(0.0, 1.0),
        child: Transform.scale(
          scale: context.reduceMotion ? 1 : scale,
          child: child,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: Insets.xl,
          vertical: Insets.xxl,
        ),
        decoration: BoxDecoration(
          // The tint laid over the solid surface, not over whatever is
          // behind: the backdrop's pattern must not run under the message.
          color: palette.wash(palette.accent, palette.isDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(Radii.card),
          border: Border.all(
            color: palette.accent.withValues(
              alpha: palette.isDark ? 0.28 : 0.16,
            ),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(Insets.lg),
              decoration: BoxDecoration(
                color: palette.accent.withValues(
                  alpha: palette.isDark ? 0.22 : 0.14,
                ),
                shape: BoxShape.circle,
              ),
              child: FaIcon(
                FontAwesomeIcons.check,
                size: 32,
                color: palette.accent,
              ),
            ),
            const SizedBox(height: Insets.lg),
            Text(
              context.l10n.shopDoneTitle,
              style: AppText.title.copyWith(color: palette.ink),
            ),
            const SizedBox(height: Insets.sm),
            Text(
              context.l10n.shopDoneMessage(total),
              textAlign: TextAlign.center,
              style: AppText.body.copyWith(color: palette.inkMuted),
            ),
            if (onClear != null) ...[
              const SizedBox(height: Insets.lg),
              PressScale(
                child: FilledButton.icon(
                  onPressed: onClear,
                  icon: const FaIcon(FontAwesomeIcons.broom, size: 14),
                  label: Text(context.l10n.listClearTicked),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Rows for one aisle, grouped into a single card so the list has rhythm.
class _ItemGroup extends ConsumerWidget {
  final Color tint;
  final List<Product> products;
  final Map<String, String> mealNames;
  final void Function(Product product, bool value) onToggle;

  const _ItemGroup({
    required this.tint,
    required this.products,
    required this.mealNames,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCardList(
      tint: tint,
      showDividers: false,
      children: [
        for (final product in products)
          ProductRow(
            key: ValueKey(product.id),
            name: product.name,
            // Why it's on the list: how much, which meal wants it, what it
            // cost.
            amount: '${product.quantity} ${product.unit}'.trim(),
            details: [
              if (product.price != null) context.money(product.price!),
              ?changedByLabel(
                context,
                product,
                names:
                    ref
                        .watch(memberNamesProvider(product.listId))
                        .valueOrNull ??
                    const {},
                me: ref.watch(currentUserIdProvider),
              ),
              if (product.mealId != null) mealNames[product.mealId] ?? '',
            ].where((part) => part.isNotEmpty).join(' · '),
            checked: product.isChecked,
            onToggle: (value) => onToggle(product, value),
            onLongPress: () => showItemSheet(context, ref, product),
          ),
      ],
    );
  }
}

final _shopProductsProvider = StreamProvider.family<List<Product>, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId);
});

final _shopMealsProvider = StreamProvider.family<List<Meal>, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchMeals(listId);
});
