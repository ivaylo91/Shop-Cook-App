import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../plan/plan_screen.dart';
import '../home_widget/home_widget_sync.dart';
import 'list_detail_screen.dart';

/// Screens at least this wide show the lists and the open list side by side.
/// Below it — every phone, and a tablet held upright — a list opens as a page
/// of its own.
const twoPaneMinWidth = 900.0;

class ListsScreen extends ConsumerStatefulWidget {
  const ListsScreen({super.key});

  @override
  ConsumerState<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends ConsumerState<ListsScreen> {
  /// The list open in the right-hand pane, when there is one.
  String? _selectedId;

  static const _listPaneWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < twoPaneMinWidth) {
      return _listsPane(context, ref, onOpen: null);
    }

    final palette = context.palette;
    final lists = ref.watch(_listsStreamProvider).valueOrNull ?? const [];
    // Follows the stream rather than a stored copy, so a rename shows in
    // the right-hand pane too; falls back to the newest when the chosen
    // list is deleted, or before anything has been chosen.
    final selected =
        lists.where((l) => l.id == _selectedId).firstOrNull ??
        lists.firstOrNull;

    return Row(
      children: [
        SizedBox(
          width: _listPaneWidth,
          child: _listsPane(
            context,
            ref,
            onOpen: (list) => setState(() => _selectedId = list.id),
            selectedId: selected?.id,
          ),
        ),
        VerticalDivider(width: 1, color: palette.divider),
        Expanded(
          child: selected == null
              ? const Backdrop(
                  child: Scaffold(
                    backgroundColor: Colors.transparent,
                    body: SizedBox.shrink(),
                  ),
                )
              : ListDetailScreen(key: ValueKey(selected.id), list: selected),
        ),
      ],
    );
  }

  /// The lists themselves. [onOpen] replaces pushing a page when the list
  /// opens beside them instead.
  Widget _listsPane(
    BuildContext context,
    WidgetRef ref, {
    required void Function(ShoppingList list)? onOpen,
    String? selectedId,
  }) {
    final l10n = context.l10n;
    final listsAsync = ref.watch(_listsStreamProvider);

    final shared = ref.watch(sharedListsProvider).valueOrNull ?? const {};

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const _HomeHeader(),
        body: listsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(Insets.lg),
            child: SkeletonRows(count: 3),
          ),
          error: (_, __) => ErrorState(
            title: l10n.listsLoadError,
            details: l10n.listsLoadErrorDetail,
            onRetry: () => ref.invalidate(_listsStreamProvider),
          ),
          data: (lists) {
            if (lists.isEmpty) {
              return EmptyState(
                icon: FontAwesomeIcons.rectangleList,
                art: Art.basket,
                title: l10n.listsEmptyTitle,
                message: l10n.listsEmptyMessage,
                actionLabel: l10n.listsEmptyAction,
                onAction: () => _createList(context, ref),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                Insets.lg,
                Insets.sm,
                Insets.lg,
                Insets.xl,
              ),
              itemCount: lists.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 20),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _ShopHero(),
                      const _TonightCard(),
                      const SizedBox(height: 12),
                      _HomeHeading(
                        title: l10n.homeYourLists,
                        action: '+ ${l10n.listsNewTitle}',
                        onAction: () => _createList(context, ref),
                      ),
                    ],
                  );
                }
                final list = lists[index - 1];
                return Dismissible(
                  key: ValueKey(list.id),
                  direction: DismissDirection.endToStart,
                  background: const _DeleteBackground(),
                  // Deleting a list cascades to every meal, product and recipe
                  // under it, so it both asks first and offers an undo.
                  confirmDismiss: (_) => confirmAction(
                    context,
                    title: l10n.listsDeleteTitle(list.name),
                    message: shared.containsKey(list.id)
                        ? l10n.listsDeleteSharedMessage
                        : l10n.listsDeleteMessage,
                    confirmLabel: l10n.actionDelete,
                    destructive: true,
                  ),
                  onDismissed: (_) => _deleteWithUndo(context, ref, list),
                  child: _ListCard(
                    list: list,
                    shared: shared.containsKey(list.id),
                    selected: list.id == selectedId,
                    onOpen: onOpen == null ? null : () => onOpen(list),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final name = await promptForText(
      context,
      title: context.l10n.listsNewTitle,
      hint: context.l10n.listsNewHint,
      confirmLabel: context.l10n.actionCreate,
    );
    if (name == null) return;

    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    await ref
        .read(shoppingListRepositoryProvider)
        .createList(name, userId: userId);
  }
}

class _ShopHero extends ConsumerWidget {
  const _ShopHero();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final snapshot = ref.watch(widgetSnapshotProvider);
    final list = snapshot?.list;
    if (list == null) return const SizedBox.shrink();

    final products =
        ref.watch(_listProductsProvider(list.id)).valueOrNull ?? const [];
    final left = products.where((p) => !p.isChecked).length;
    final aisles = products
        .where((p) => !p.isChecked)
        .map(ShoppingListRepository.aisleOf)
        .toSet()
        .length;
    final meals =
        ref.watch(_homeMealsProvider(list.id)).valueOrNull?.length ?? 0;
    final details = [
      l10n.shopLeftCount(left),
      l10n.homeShopAisles(aisles),
      l10n.homeShopMeals(meals),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.hero,
        borderRadius: BorderRadius.circular(Radii.hero),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeNextShop.toUpperCase(),
                        style: AppText.overline.copyWith(
                          color: palette.saffron,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        list.name,
                        style: AppText.displayMedium.copyWith(
                          color: palette.onHero,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        details.join(' · '),
                        style: AppText.body.copyWith(
                          color: palette.onHero.withValues(alpha: 0.80),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Illustration(Art.basket, size: 88),
              ],
            ),
            const SizedBox(height: 14),
            AppProgressBar(
              done: products.length - left,
              total: products.length,
              color: palette.saffron,
              track: palette.onHero,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.progressPickedUp(products.length - left, products.length),
              style: AppText.caption.copyWith(
                color: palette.onHero.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: palette.saffron,
                foregroundColor: palette.onSaffron,
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () => left > 0
                  ? context.push('/list/${list.id}/shop', extra: list)
                  : context.push('/list/${list.id}', extra: list),
              icon: AppIcon(AppGlyph.cart, color: palette.onSaffron),
              label: Text(
                left > 0 ? l10n.heroStartShopping : l10n.heroOpenList,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TonightCard extends ConsumerWidget {
  const _TonightCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateUtils.dateOnly(DateTime.now());
    final meal = ref
        .watch(plannedMealsProvider)
        .valueOrNull
        ?.where(
          (meal) =>
              meal.cookedAt == null &&
              DateUtils.isSameDay(meal.plannedFor, today),
        )
        .firstOrNull;
    if (meal == null) return const SizedBox.shrink();
    final palette = context.palette;
    final l10n = context.l10n;
    final products =
        ref.watch(mealProductsProvider(meal.id)).valueOrNull ?? const [];
    final recipe = ref
        .watch(_tonightRecipesProvider(meal.id))
        .valueOrNull
        ?.firstOrNull;
    void openMeal() =>
        context.push('/list/${meal.listId}/meal/${meal.id}', extra: meal);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: AppCard(
        padding: const EdgeInsets.all(12),
        onTap: openMeal,
        child: Row(
          children: [
            const IllustrationTile(
              Art.cooking,
              size: 72,
              imageSize: 60,
              radius: 18,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeTonight.toUpperCase(),
                    style: AppText.overline.copyWith(color: palette.accent),
                  ),
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.title,
                  ),
                  Text(
                    l10n.planBought(
                      products.where((p) => p.isChecked).length,
                      products.length,
                    ),
                    style: AppText.caption.copyWith(color: palette.inkFaint),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                backgroundColor: palette.accentSoft,
                foregroundColor: palette.onAccentSoft,
                padding: const EdgeInsets.symmetric(horizontal: 14),
              ),
              icon: AppIcon(AppGlyph.flame, color: palette.onAccentSoft),
              onPressed: recipe == null
                  ? openMeal
                  : () => context.push('/cook', extra: recipe),
              label: Text(l10n.homeCook),
            ),
          ],
        ),
      ),
    );
  }
}

final _homeMealsProvider = StreamProvider.family<List<Meal>, String>(
  (ref, id) => ref.watch(shoppingListRepositoryProvider).watchMeals(id),
);

final _tonightRecipesProvider = StreamProvider.family<List<Recipe>, String>(
  (ref, id) => ref.watch(recipeRepositoryProvider).watchRecipesForMeal(id),
);

class _HomeHeader extends ConsumerWidget implements PreferredSizeWidget {
  const _HomeHeader();

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final now = DateTime.now();
    final name = ref.watch(displayNameProvider).trim();
    final email = ref.watch(authRepositoryProvider).currentUser?.email ?? '';
    final initial = (name.isEmpty ? email : name).characters.firstOrNull;
    final greeting = switch (now.hour) {
      < 12 => l10n.homeGoodMorning,
      < 18 => l10n.homeGoodAfternoon,
      _ => l10n.homeGoodEvening,
    };

    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat(
                      'EEEE, d MMMM',
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(now),
                    style: AppText.caption.copyWith(color: palette.inkFaint),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    name.isEmpty ? greeting : '$greeting, $name',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.displaySmall.copyWith(color: palette.ink),
                  ),
                ],
              ),
            ),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => context.push('/settings'),
              child: Tooltip(
                message: l10n.navSettings,
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: palette.accentSoft,
                  foregroundColor: palette.onAccentSoft,
                  child: initial == null
                      ? AppIcon(AppGlyph.user, color: palette.onAccentSoft)
                      : Text(initial.toUpperCase(), style: AppText.title),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A heading on the home, with an optional link at the far end.
class _HomeHeading extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;

  const _HomeHeading({required this.title, this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 2),
            child: Text(
              title,
              style: AppText.title.copyWith(
                fontWeight: FontWeight.w800,
                color: palette.ink,
              ),
            ),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 36),
              padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
              textStyle: AppText.caption.copyWith(
                fontFamily: 'Onest',
                fontWeight: FontWeight.w700,
              ),
            ),
            child: Text(action!),
          ),
      ],
    );
  }
}

/// Deletes the list but keeps its rows in hand, so the snackbar can put the
/// whole subtree back rather than only the list itself.
Future<void> _deleteWithUndo(
  BuildContext context,
  WidgetRef ref,
  ShoppingList list,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final repository = ref.read(shoppingListRepositoryProvider);

  // A shared list is taken out of sharing first. Best effort: offline, the
  // phone still forgets it, and the server copy stays with the others.
  final userId = ref.read(currentUserIdProvider);
  if (userId != null &&
      (ref.read(sharedListsProvider).valueOrNull?.containsKey(list.id) ??
          false)) {
    try {
      await ref.read(listSyncProvider).stopSharing(list.id, userId: userId);
    } catch (_) {}
  }

  final deleted = await repository.deleteListWithUndo(list.id);

  messenger.replaceSnackBar(
    SnackBar(
      content: Text(l10n.listsDeleted(list.name)),
      duration: const Duration(seconds: 6),
      action: SnackBarAction(
        label: l10n.actionUndo,
        onPressed: () => repository.undoDelete(deleted),
      ),
    ),
  );
}

/// One list, with how far through it you are.
class _ListCard extends ConsumerWidget {
  final ShoppingList list;

  /// Whether this is the list open beside the lists on a wide screen.
  final bool selected;

  /// Whether the list is shared with other people.
  final bool shared;

  /// Opens the list beside the lists; null pushes it as a page instead.
  final VoidCallback? onOpen;

  const _ListCard({
    required this.list,
    this.selected = false,
    this.shared = false,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = _card(context, ref);
    if (!selected) return card;

    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: context.palette.accent, width: 2),
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      child: card,
    );
  }

  Widget _card(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final products =
        ref.watch(_listProductsProvider(list.id)).valueOrNull ?? const [];
    final checked = products.where((p) => p.isChecked).length;
    final done = products.isNotEmpty && checked == products.length;

    return AppCard(
      padding: const EdgeInsets.all(Insets.lg),
      shadowOpacity: 0.07,
      onTap: onOpen ?? () => context.push('/list/${list.id}', extra: list),
      onLongPress: () => _actions(context, ref),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  list.name,
                  style: AppText.title.copyWith(color: palette.ink),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (shared) ...[
                CountPill(label: context.l10n.listShared),
                const SizedBox(width: 8),
              ],
              AppIcon(AppGlyph.chevron, color: palette.inkFaint),
            ],
          ),
          const SizedBox(height: Insets.md),
          Text(
            products.isEmpty
                ? context.l10n.listCardEmpty
                : done
                ? context.l10n.listCardAllPicked
                : context.l10n.listCardLeftToBuy(products.length - checked),
            style: AppText.body.copyWith(
              color: done ? palette.accent : palette.inkMuted,
            ),
          ),
          if (products.isNotEmpty && !done) ...[
            const SizedBox(height: Insets.sm),
            AppProgressBar(done: checked, total: products.length),
          ],
        ],
      ),
    );
  }

  /// Rename, duplicate or delete, in a sheet — the same shape as a meal's.
  Future<void> _actions(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final error = Theme.of(context).colorScheme.error;

    final action = await showAppSheet<String>(
      context: context,
      title: list.name,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.pen, size: 16),
            title: Text(l10n.actionRename),
            onTap: () => Navigator.pop(context, 'rename'),
          ),
          ListTile(
            leading: const FaIcon(FontAwesomeIcons.copy, size: 16),
            title: Text(l10n.listsDuplicate),
            subtitle: Text(l10n.listsDuplicateSubtitle),
            onTap: () => Navigator.pop(context, 'duplicate'),
          ),
          ListTile(
            leading: FaIcon(FontAwesomeIcons.trashCan, size: 16, color: error),
            title: Text(l10n.actionDelete, style: TextStyle(color: error)),
            onTap: () => Navigator.pop(context, 'delete'),
          ),
        ],
      ),
    );

    if (action == null || !context.mounted) return;
    switch (action) {
      case 'rename':
        await _rename(context, ref);
      case 'duplicate':
        await _duplicate(context, ref);
      case 'delete':
        final confirmed = await confirmAction(
          context,
          title: l10n.listsDeleteTitle(list.name),
          message: shared
              ? l10n.listsDeleteSharedMessage
              : l10n.listsDeleteMessage,
          confirmLabel: l10n.actionDelete,
          destructive: true,
        );
        if (confirmed && context.mounted) {
          await _deleteWithUndo(context, ref, list);
        }
    }
  }

  /// Copies the list under a new name, for next week's shop or a
  /// recurring occasion.
  Future<void> _duplicate(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;

    final name = await promptForText(
      context,
      title: l10n.listsDuplicateTitle,
      initialValue: l10n.listsCopyName(list.name),
      confirmLabel: l10n.actionCreate,
    );
    if (name == null || name.trim().isEmpty) return;

    await ref
        .read(shoppingListRepositoryProvider)
        .duplicateList(list.id, name: name.trim(), userId: userId);
    messenger.replaceSnackBar(
      SnackBar(content: Text(l10n.listsDuplicated(name.trim()))),
    );
  }

  Future<void> _rename(BuildContext context, WidgetRef ref) async {
    final name = await promptForText(
      context,
      title: context.l10n.listsRenameTitle,
      initialValue: list.name,
    );
    if (name == null) return;

    await ref.read(shoppingListRepositoryProvider).renameList(list.id, name);
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      color: scheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.l10n.actionDelete,
            style: AppText.caption.copyWith(
              color: scheme.onErrorContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(width: Insets.sm),
          FaIcon(
            FontAwesomeIcons.trashCan,
            size: 17,
            color: scheme.onErrorContainer,
          ),
        ],
      ),
    );
  }
}

final _listsStreamProvider = StreamProvider<List<ShoppingList>>((ref) async* {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    yield const [];
    return;
  }

  final repository = ref.watch(shoppingListRepositoryProvider);
  // Claim before reading, so a device upgrading from an ownerless schema
  // shows its existing lists rather than looking wiped.
  if (userId != deviceOnlyUserId) await repository.claimUnownedLists(userId);
  yield* repository.watchLists(userId);
});

final _listProductsProvider = StreamProvider.family<List<Product>, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId);
});
