import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/repositories/shopping_list_repository.dart';
import '../../l10n/app_localizations.dart';
import '../home_widget/home_widget_sync.dart';
import '../products/item_composer.dart';
import '../sharing/share_actions.dart';
import '../shopping/product_category.dart';
import 'list_detail_screen.dart';
import 'quick_add.dart';

/// Screens at least this wide show the lists and the open list side by side.
const twoPaneMinWidth = 900.0;

class ListsScreen extends ConsumerStatefulWidget {
  const ListsScreen({super.key});

  @override
  ConsumerState<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends ConsumerState<ListsScreen> {
  String? _selectedId;
  bool _showAllAisles = false;

  static const _listPaneWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < twoPaneMinWidth) {
      return _listsPane(context, ref, onOpen: null);
    }

    final palette = context.palette;
    final lists = ref.watch(_listsStreamProvider).valueOrNull ?? const [];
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
            final hero = ref.watch(widgetSnapshotProvider)?.list ?? lists.first;
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                Insets.lg,
                Insets.sm,
                Insets.lg,
                120,
              ),
              itemCount: lists.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ItemComposer(
                        key: ValueKey('home-composer-${hero.id}'),
                        listId: hero.id,
                        hintText: l10n.homeAddHint,
                        inline: true,
                      ),
                      const SizedBox(height: Insets.xl),
                      _ActiveListCard(
                        list: hero,
                        shared: shared.containsKey(hero.id),
                        onOpen: onOpen == null ? null : () => onOpen(hero),
                      ),
                      const SizedBox(height: Insets.xl),
                      _HomeHeading(
                        title: l10n.homeAddByAisle,
                        action: _showAllAisles
                            ? l10n.homeLessAisles
                            : l10n.homeAllAisles,
                        onAction: () =>
                            setState(() => _showAllAisles = !_showAllAisles),
                      ),
                      const SizedBox(height: Insets.md),
                      AisleGrid(listId: hero.id, showAll: _showAllAisles),
                      const SizedBox(height: Insets.xl),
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
                    index: index - 1,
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

/// Top of Screen 01: greeting + 28px Display title + two 48px circular buttons.
class _HomeHeader extends ConsumerWidget implements PreferredSizeWidget {
  const _HomeHeader();

  @override
  Size get preferredSize => const Size.fromHeight(76);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final name = ref.watch(displayNameProvider).trim();

    return ScreenHeader(
      large: true,
      subtitle: name.isEmpty ? l10n.homeGreetingNoName : l10n.homeGreeting(name),
      title: l10n.navLists,
      trailing: [
        RoundIconButton(
          materialIcon: Icons.bar_chart_rounded,
          tooltip: l10n.spendingTitle,
          onPressed: () => context.push('/spending'),
        ),
        RoundIconButton(
          materialIcon: Icons.person_add_outlined,
          tooltip: l10n.joinAction,
          onPressed: () => joinSharedList(context, ref),
        ),
      ],
    );
  }
}

/// Deep emerald active list hero card matching Figma Screen 01 (node `4:133`).
class _ActiveListCard extends ConsumerWidget {
  final ShoppingList list;
  final bool shared;
  final VoidCallback? onOpen;

  const _ActiveListCard({
    required this.list,
    required this.shared,
    this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final products =
        ref.watch(_listProductsProvider(list.id)).valueOrNull ?? const [];
    final checked = products.where((p) => p.isChecked).length;
    final remainingAisles = {
      for (final p in products)
        if (!p.isChecked) ShoppingListRepository.aisleOf(p),
    }.length;

    final members = shared
        ? (ref.watch(memberNamesProvider(list.id)).valueOrNull ?? const {})
        : const <String, String>{};
    final myName = ref.watch(displayNameProvider).trim();
    final initials = <String>[
      if (myName.isNotEmpty) myName.characters.first.toUpperCase(),
      for (final entry in members.entries)
        if (entry.value.trim().isNotEmpty &&
            entry.value.trim().toLowerCase() != myName.toLowerCase())
          entry.value.trim().characters.first.toUpperCase(),
    ].take(3).toList();

    return Container(
      padding: const EdgeInsets.all(Insets.lg2),
      decoration: BoxDecoration(
        gradient: palette.heroGradient,
        borderRadius: BorderRadius.circular(Radii.hero),
        boxShadow: palette.floatingShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: Insets.xs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(Radii.pill),
                ),
                child: Text(
                  l10n.activeListBadge,
                  style: AppText.caption.copyWith(color: Colors.white),
                ),
              ),
              const Spacer(),
              if (shared && initials.isNotEmpty)
                _AvatarStack(initials: initials),
            ],
          ),
          const SizedBox(height: Insets.lg),
          Text(
            list.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppText.titleLarge.copyWith(color: Colors.white),
          ),
          const SizedBox(height: Insets.sm),
          Text(
            products.isEmpty
                ? l10n.listCardEmpty
                : l10n.activeListProgress(
                    checked,
                    products.length,
                    remainingAisles,
                  ),
            style: AppText.label.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: Insets.lg),
          AppProgressBar(
            done: checked,
            total: products.length,
            height: 6,
            color: Colors.white,
            trackColor: Colors.white.withValues(alpha: 0.22),
          ),
          const SizedBox(height: Insets.lg),
          Row(
            children: [
              Expanded(
                child: PressScale(
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.pill),
                      onTap: () =>
                          context.push('/list/${list.id}/shop', extra: list),
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.shopping_cart_outlined,
                              size: 20,
                              color: Color(0xFF1A7A57),
                            ),
                            const SizedBox(width: Insets.sm),
                            Text(
                              l10n.navShop,
                              style: AppText.bodyStrong.copyWith(
                                color: const Color(0xFF1A7A57),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: Insets.md),
              Expanded(
                child: PressScale(
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(Radii.pill),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.pill),
                      onTap:
                          onOpen ??
                          () => context.push('/list/${list.id}', extra: list),
                      child: SizedBox(
                        height: 48,
                        child: Center(
                          child: Text(
                            l10n.homeOpenAction,
                            style: AppText.bodyStrong.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  final List<String> initials;

  const _AvatarStack({required this.initials});

  static const _fills = [
    Color(0xFFFAD999),
    Color(0xFFCCE0FA),
    Color(0xFFE6F4DD),
  ];

  @override
  Widget build(BuildContext context) {
    final width = 28.0 + (initials.length - 1) * 20.0;
    return SizedBox(
      width: width,
      height: 28,
      child: Stack(
        children: [
          for (var i = initials.length - 1; i >= 0; i--)
            Positioned(
              left: i * 20.0,
              child: Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _fills[i % _fills.length],
                  border: Border.all(
                    color: const Color(0xFF1A7354),
                    width: 2,
                  ),
                ),
                child: Text(
                  initials[i],
                  style: AppText.caption.copyWith(
                    color: const Color(0xFF15201B),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A section heading on the home screen, with an optional emerald link action.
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
          child: Text(
            title,
            style: AppText.headline.copyWith(color: palette.ink),
          ),
        ),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Insets.xs,
                vertical: Insets.xs,
              ),
              child: Text(
                action!,
                style: AppText.label.copyWith(color: palette.accent),
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> _deleteWithUndo(
  BuildContext context,
  WidgetRef ref,
  ShoppingList list,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final repository = ref.read(shoppingListRepositoryProvider);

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

/// One list card matching Figma Screen 01 (`List card`).
class _ListCard extends ConsumerWidget {
  final ShoppingList list;
  final int index;
  final bool selected;
  final bool shared;
  final VoidCallback? onOpen;

  const _ListCard({
    required this.list,
    required this.index,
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
    final l10n = context.l10n;
    final products =
        ref.watch(_listProductsProvider(list.id)).valueOrNull ?? const [];
    final checked = products.where((p) => p.isChecked).length;
    final done = products.isNotEmpty && checked == products.length;

    final members = shared
        ? (ref.watch(memberNamesProvider(list.id)).valueOrNull ?? const {})
        : const <String, String>{};
    final me = ref.watch(currentUserIdProvider);
    final otherNames = [
      for (final entry in members.entries)
        if (entry.key != me && entry.value.trim().isNotEmpty)
          entry.value.trim(),
    ];

    final badgeStyle = _badgeFor(palette, index, done);
    final meta = _metaLine(
      l10n: l10n,
      checked: checked,
      total: products.length,
      done: done,
      shared: shared,
      otherNames: otherNames,
    );

    return AppCard(
      padding: const EdgeInsets.all(Insets.lg),
      onTap: onOpen ?? () => context.push('/list/${list.id}', extra: list),
      onLongPress: () => _actions(context, ref),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: badgeStyle.$1,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Icon(badgeStyle.$2, size: 22, color: badgeStyle.$3),
          ),
          const SizedBox(width: Insets.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  list.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.bodyStrong.copyWith(color: palette.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.caption.copyWith(color: palette.inkMuted),
                ),
                if (products.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  AppProgressBar(
                    done: checked,
                    total: products.length,
                    height: 6,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: Insets.md),
          Icon(Icons.chevron_right_rounded, size: 20, color: palette.inkFaint),
        ],
      ),
    );
  }

  static (Color, IconData, Color) _badgeFor(
    AppPalette palette,
    int index,
    bool done,
  ) {
    if (done) {
      return (
        palette.aisleTile(ProductCategory.household),
        Icons.water_drop_outlined,
        palette.isDark ? palette.aisle(ProductCategory.household) : palette.ink,
      );
    }
    return switch (index % 3) {
      0 => (
        palette.aisleTile(ProductCategory.produce),
        Icons.shopping_cart_outlined,
        palette.isDark ? palette.aisle(ProductCategory.produce) : palette.ink,
      ),
      1 => (
        palette.aisleTile(ProductCategory.pantry),
        Icons.auto_awesome_outlined,
        palette.isDark ? palette.aisle(ProductCategory.pantry) : palette.ink,
      ),
      _ => (
        palette.aisleTile(ProductCategory.household),
        Icons.water_drop_outlined,
        palette.isDark ? palette.aisle(ProductCategory.household) : palette.ink,
      ),
    };
  }

  static String _metaLine({
    required AppLocalizations l10n,
    required int checked,
    required int total,
    required bool done,
    required bool shared,
    required List<String> otherNames,
  }) {
    if (total == 0) return l10n.listCardEmpty;
    if (done) return l10n.listCardAllBought;
    final parts = <String>['$checked/$total'];
    if (shared) {
      if (otherNames.isNotEmpty) {
        parts.add(l10n.listCardSharedWith(otherNames.take(2).join(', ')));
      } else {
        parts.add(l10n.listShared);
      }
    } else {
      parts.add(l10n.listCardLeftToBuy(total - checked));
    }
    return parts.join(' · ');
  }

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
    final error = Theme.of(context).colorScheme.error;
    return Container(
      decoration: BoxDecoration(
        color: error.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(Radii.card),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: Insets.xl),
      child: FaIcon(FontAwesomeIcons.trashCan, size: 18, color: error),
    );
  }
}

final _listsStreamProvider = StreamProvider<List<ShoppingList>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Stream.value(const []);
  return ref.watch(shoppingListRepositoryProvider).watchLists(userId);
});

final _listProductsProvider = StreamProvider.family<List<Product>, String>((
  ref,
  listId,
) {
  return ref.watch(shoppingListRepositoryProvider).watchAllProducts(listId);
});
