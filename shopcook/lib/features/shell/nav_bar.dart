import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/ui/ui.dart';
import '../home_widget/home_widget_sync.dart';

/// Primary bottom navigation matching Figma `Bottom Nav` (node `4:2`):
/// Full-width white dock with 24px top corners, soft pill active tab
/// indicator (`56×32` `brand/primary-soft`), and a raised 64px centre emerald
/// Shopping Mode FAB with 4px white ring.
class AppNavBar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const AppNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    final tabs = [
      (Icons.format_list_bulleted_rounded, l10n.navLists),
      (Icons.calendar_today_outlined, l10n.navPlan),
      (Icons.menu_book_outlined, l10n.navRecipes),
      (Icons.tune_rounded, l10n.navSettings),
    ];

    Widget tab(int index) => Expanded(
      child: _Tab(
        icon: tabs[index].$1,
        label: tabs[index].$2,
        selected: currentIndex == index,
        onTap: () => onSelect(index),
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.hero),
        ),
        boxShadow: palette.cardShadow,
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          Insets.md,
          10,
          Insets.md,
          bottom > 0 ? bottom : 12,
        ),
        child: SizedBox(
          height: 56,
          child: Row(
            children: [tab(0), tab(1), const _ShopFab(), tab(2), tab(3)],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _Tab({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = selected ? palette.accent : palette.inkMuted;

    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: onTap,
        radius: 34,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: context.reduceMotion ? Duration.zero : Motion.fast,
              curve: Motion.enter,
              width: 56,
              height: 32,
              decoration: BoxDecoration(
                color: selected ? palette.accentSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(Radii.card),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 22, color: color),
            ),
            const SizedBox(height: Insets.xs),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                color: color,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The raised centre FAB: opens Shopping Mode for the active list.
class _ShopFab extends ConsumerWidget {
  const _ShopFab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final snapshot = ref.watch(widgetSnapshotProvider);
    final list = snapshot?.list;

    return SizedBox(
      width: 72,
      child: OverflowBox(
        maxHeight: 92,
        alignment: Alignment.topCenter,
        child: Transform.translate(
          offset: const Offset(0, -32),
          child: Semantics(
            button: true,
            label: context.l10n.navShop,
            excludeSemantics: true,
            child: PressScale(
              child: GestureDetector(
                onTap: () => list == null
                    ? context.go('/lists')
                    : context.push('/list/${list.id}/shop', extra: list),
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: palette.accent,
                    border: Border.all(color: palette.card, width: 4),
                    boxShadow: palette.floatingShadow,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.shopping_cart_outlined,
                    size: 26,
                    color: palette.onAccent,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
