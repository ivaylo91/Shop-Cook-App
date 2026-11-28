import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/money.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../products/item_sheet.dart';
import '../review/review_prompt.dart';
import '../sharing/changed_by.dart';
import 'category_label.dart';
import 'product_category.dart';

/// In-store Shopping Mode matching Figma Screen 06 (`06 · Режим пазаруване`):
/// Curved emerald header with wakelock badge, oversized 48px counter, aisle
/// groups with "You're here" pill, large 72px swipeable cards with emerald
/// focus border on the next item, and a sticky "Finish shopping" footer.
class ShoppingModeScreen extends ConsumerStatefulWidget {
  final ShoppingList list;

  const ShoppingModeScreen({super.key, required this.list});

  @override
  ConsumerState<ShoppingModeScreen> createState() => _ShoppingModeScreenState();
}

class _ShoppingModeScreenState extends ConsumerState<ShoppingModeScreen> {
  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final productsAsync = ref.watch(_shopProductsProvider(widget.list.id));
    final meals =
        ref.watch(_shopMealsProvider(widget.list.id)).valueOrNull ?? const [];
    final mealNames = {for (final meal in meals) meal.id: meal.name};

    final products = productsAsync.valueOrNull ?? const <Product>[];
    final remaining = products.where((p) => !p.isChecked).toList();
    final picked = products.where((p) => p.isChecked).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: palette.surface,
        body: Column(
          children: [
            _ShoppingHeader(
              listName: widget.list.name,
              picked: picked.length,
              total: products.length,
              pickedSpend: _sum(picked),
              listSpend: _sum(products),
              onBack: () => Navigator.maybePop(context),
            ),
            Expanded(
              child: productsAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(Insets.lg),
                  child: SkeletonRows(count: 4),
                ),
                error: (_, __) => ErrorState(
                  title: l10n.shopListError,
                  details: l10n.shopListErrorDetail,
                  onRetry: () =>
                      ref.invalidate(_shopProductsProvider(widget.list.id)),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return EmptyState(
                      icon: FontAwesomeIcons.cartShopping,
                      art: Art.bag,
                      title: l10n.shopEmptyTitle,
                      message: l10n.shopEmptyMessage,
                      actionLabel: l10n.shopEmptyAction,
                      onAction: () => Navigator.pop(context),
                    );
                  }

                  final aisleOrder = ref.watch(aisleOrderProvider);
                  final activeAisles = <({
                    ProductCategory category,
                    List<Product> items,
                  })>[];
                  for (final category in aisleOrder) {
                    final group = [
                      for (final p in remaining)
                        if (ShoppingListRepository.aisleOf(p) == category) p,
                    ];
                    if (group.isNotEmpty) {
                      activeAisles.add((category: category, items: group));
                    }
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      Insets.lg,
                      Insets.lg2,
                      Insets.lg,
                      Insets.xl,
                    ),
                    children: [
                      Text(
                        l10n.shopAisleHint,
                        style: AppText.caption.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                      const SizedBox(height: Insets.lg),
                      _Resizing(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (remaining.isEmpty)
                              _DonePeak(
                                total: items.length,
                                onClear: picked.any((p) => p.mealId == null)
                                    ? () async {
                                        await _clearTicked(context);
                                        await shopFinished(ref);
                                      }
                                    : null,
                              ),
                            for (var a = 0; a < activeAisles.length; a++) ...[
                              if (a > 0) const SizedBox(height: Insets.lg),
                              _AisleHeader(
                                category: activeAisles[a].category,
                                count: activeAisles[a].items.length,
                                isCurrent: a == 0,
                              ),
                              const SizedBox(height: 10),
                              for (
                                var i = 0;
                                i < activeAisles[a].items.length;
                                i++
                              ) ...[
                                if (i > 0) const SizedBox(height: 10),
                                _ShopRowCard(
                                  key: ValueKey(activeAisles[a].items[i].id),
                                  product: activeAisles[a].items[i],
                                  mealNames: mealNames,
                                  highlighted: a == 0 && i == 0,
                                  onToggle: (v) =>
                                      _toggle(activeAisles[a].items[i], v),
                                  onLongPress: () => showItemSheet(
                                    context,
                                    ref,
                                    activeAisles[a].items[i],
                                  ),
                                ),
                              ],
                            ],
                          ],
                        ),
                      ),
                      if (picked.isNotEmpty) ...[
                        const SizedBox(height: Insets.xl),
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: palette.aisleTile(
                                  ProductCategory.produce,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                size: 18,
                                color: palette.accent,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                l10n.listDetailInCart,
                                style: AppText.bodyStrong.copyWith(
                                  color: palette.inkMuted,
                                ),
                              ),
                            ),
                            Text(
                              '${picked.length}',
                              style: AppText.label.copyWith(
                                color: palette.inkFaint,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        AppCardList(
                          dividerIndent: ProductRow.defaultIndent,
                          children: [
                            for (final product in picked)
                              ProductRow(
                                key: ValueKey('picked-${product.id}'),
                                name: product.name,
                                quantityBadge:
                                    '${product.quantity} ${product.unit}'
                                        .trim(),
                                checked: true,
                                onToggle: (v) => _toggle(product, v),
                                onLongPress: () =>
                                    showItemSheet(context, ref, product),
                              ),
                          ],
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
            if (products.isNotEmpty)
              _BottomFinishBar(
                remainingCount: remaining.length,
                onFinish: () => _finishShopping(context, picked),
              ),
          ],
        ),
      ),
    );
  }

  static double _sum(List<Product> products) =>
      products.fold(0, (total, product) => total + (product.price ?? 0));

  Future<void> _finishShopping(
    BuildContext context,
    List<Product> picked,
  ) async {
    final hasClearable = picked.any((p) => p.mealId == null);
    if (hasClearable) {
      await _clearTicked(context);
    }
    await shopFinished(ref);
    if (context.mounted) {
      Navigator.maybePop(context);
    }
  }

  Future<void> _clearTicked(BuildContext context) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(shoppingListRepositoryProvider);

    final cleared = await repository.clearChecked(widget.list.id);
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

  void _toggle(Product product, bool value) {
    HapticFeedback.selectionClick();
    ref
        .read(shoppingListRepositoryProvider)
        .toggleProductChecked(product.id, value);
  }
}

/// Curved deep emerald header matching Figma Screen 06 (node `6:743`).
class _ShoppingHeader extends StatelessWidget {
  final String listName;
  final int picked;
  final int total;
  final double pickedSpend;
  final double listSpend;
  final VoidCallback onBack;

  const _ShoppingHeader({
    required this.listName,
    required this.picked,
    required this.total,
    required this.pickedSpend,
    required this.listSpend,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Container(
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Radii.sheet),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Insets.lg,
            Insets.sm,
            Insets.lg,
            Insets.xl,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  RoundIconButton(
                    materialIcon: Icons.arrow_back_rounded,
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    foregroundColor: Colors.white,
                    borderColor: Colors.transparent,
                    onPressed: onBack,
                  ),
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.shopTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.headline.copyWith(color: Colors.white),
                        ),
                        Text(
                          listName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Insets.sm),
                  Container(
                    padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.auto_awesome_outlined,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.shopScreenAwake,
                          style: AppText.caption.copyWith(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$picked',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w700,
                      height: 52 / 48,
                      letterSpacing: -0.5,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Text(
                      l10n.shopOfTotalInCart(total),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Insets.lg),
              AppProgressBar(
                done: picked,
                total: total,
                height: 8,
                color: Colors.white,
                trackColor: Colors.white.withValues(alpha: 0.22),
              ),
              if (listSpend > 0) ...[
                const SizedBox(height: Insets.sm),
                Row(
                  children: [
                    Text(
                      l10n.priceInBasket(context.money(pickedSpend)),
                      style: AppText.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      l10n.priceSoFar(context.money(listSpend)),
                      style: AppText.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AisleHeader extends StatelessWidget {
  final ProductCategory category;
  final int count;
  final bool isCurrent;

  const _AisleHeader({
    required this.category,
    required this.count,
    required this.isCurrent,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;

    return Row(
      children: [
        AisleBadge.shop(category: category),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            category.label(l10n),
            style: AppText.bodyStrong.copyWith(color: palette.ink),
          ),
        ),
        if (isCurrent)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: Insets.xs,
            ),
            decoration: BoxDecoration(
              color: palette.accentSoft,
              borderRadius: BorderRadius.circular(Radii.pill),
            ),
            child: Text(
              l10n.shopHereNow,
              style: AppText.caption.copyWith(color: palette.accentPressed),
            ),
          )
        else
          Text(
            '$count',
            style: AppText.label.copyWith(color: palette.inkFaint),
          ),
      ],
    );
  }
}

/// Large 72px tactile card for Shopping Mode, with swipe-right to check off
/// and optional emerald focus border on the next item (Figma Screen 06).
class _ShopRowCard extends ConsumerWidget {
  final Product product;
  final Map<String, String> mealNames;
  final bool highlighted;
  final ValueChanged<bool> onToggle;
  final VoidCallback onLongPress;

  const _ShopRowCard({
    super.key,
    required this.product,
    required this.mealNames,
    required this.highlighted,
    required this.onToggle,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final qty = '${product.quantity} ${product.unit}'.trim();
    final mealName = product.mealId != null ? mealNames[product.mealId] : null;
    final metaParts = <String>[
      if (mealName != null && mealName.isNotEmpty)
        l10n.listDetailForMeal(mealName),
      if (product.price != null) context.money(product.price!),
      ?changedByLabel(
        context,
        product,
        names:
            ref.watch(memberNamesProvider(product.listId)).valueOrNull ??
            const {},
        me: ref.watch(currentUserIdProvider),
      ),
    ];
    final meta = metaParts.join(' · ');

    final card = DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(Radii.card),
        border: highlighted
            ? Border.all(color: palette.accent, width: 2)
            : null,
        boxShadow: palette.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(Radii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(Radii.card),
          onTap: () => onToggle(!product.isChecked),
          onLongPress: onLongPress,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: Row(
                children: [
                  CheckDot(
                    checked: product.isChecked,
                    size: 32,
                    compact: true,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.headline.copyWith(color: palette.ink),
                        ),
                        if (meta.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(
                              color: palette.inkMuted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (qty.isNotEmpty) ...[
                    const SizedBox(width: Insets.md),
                    Text(
                      qty,
                      style: AppText.bodyStrong.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Dismissible(
      key: ValueKey('swipe-${product.id}'),
      direction: DismissDirection.startToEnd,
      background: Container(
        decoration: BoxDecoration(
          color: palette.accentSoft,
          borderRadius: BorderRadius.circular(Radii.card),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: Insets.xl),
        child: Icon(Icons.check_rounded, size: 26, color: palette.accent),
      ),
      confirmDismiss: (_) async {
        onToggle(true);
        return false;
      },
      child: card,
    );
  }
}

/// Sticky bottom bar with primary "Finish shopping" button (Figma Screen 06).
class _BottomFinishBar extends StatelessWidget {
  final int remainingCount;
  final VoidCallback onFinish;

  const _BottomFinishBar({
    required this.remainingCount,
    required this.onFinish,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: PressScale(
                child: FilledButton(
                  onPressed: onFinish,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  child: Text(l10n.shopFinishAction),
                ),
              ),
            ),
            const SizedBox(height: Insets.sm),
            Text(
              remainingCount > 0
                  ? l10n.shopFinishRemaining(remainingCount)
                  : l10n.shopFinishAllDone,
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(color: palette.inkMuted),
            ),
          ],
        ),
      ),
    );
  }
}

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

class _DonePeak extends StatelessWidget {
  final int total;
  final VoidCallback? onClear;

  const _DonePeak({required this.total, this.onClear});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.92, end: 1),
      duration: Motion.slow,
      curve: Motion.emphasis,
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
          color: palette.accentSoft,
          borderRadius: BorderRadius.circular(Radii.hero),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(Insets.lg),
              decoration: BoxDecoration(
                color: palette.card,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_rounded,
                size: 32,
                color: palette.accent,
              ),
            ),
            const SizedBox(height: Insets.lg),
            Text(
              context.l10n.shopDoneTitle,
              style: AppText.titleLarge.copyWith(color: palette.ink),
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
