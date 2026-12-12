import 'package:flutter/material.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../plan/menu_ui.dart';

class AppNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const AppNavBar({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    final destinations = [
      ('home', l10n.navHome),
      ('calendar', l10n.navPlan),
      ('recipes', l10n.navRecipes),
      ('shopping', l10n.menuShopping),
    ];
    return Material(
      color: colors.card,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 19),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: colors.line)),
          ),
          child: Row(
            children: [
              for (final (index, (icon, label)) in destinations.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: currentIndex == index,
                    label: label,
                    excludeSemantics: true,
                    onTap: () => onSelect(index),
                    child: InkWell(
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 11,
                          horizontal: 3,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AnimatedContainer(
                              duration: context.reduceMotion
                                  ? Duration.zero
                                  : Motion.fast,
                              width: 56,
                              height: 28,
                              decoration: BoxDecoration(
                                color: currentIndex == index
                                    ? colors.selected
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(Radii.pill),
                              ),
                              child: Center(
                                child: MenuIcon(
                                  icon,
                                  color: currentIndex == index
                                      ? (index == 3 ? colors.link : colors.text)
                                      : colors.sub,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: menuText(
                                currentIndex == index
                                    ? colors.link
                                    : colors.sub,
                                12,
                                16,
                                FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
