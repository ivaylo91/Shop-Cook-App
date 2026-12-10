import 'package:flutter/material.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/ui/ui.dart';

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
    final palette = context.palette;
    final l10n = context.l10n;
    final destinations = [
      (AppGlyph.home, l10n.navHome),
      (AppGlyph.calendar, l10n.navPlan),
      (AppGlyph.book, l10n.navRecipes),
      (AppGlyph.fridge, l10n.pantryTitle),
    ];
    return Material(
      color: palette.card,
      child: SafeArea(
        top: false,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: palette.divider)),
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
                    child: InkWell(
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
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
                              height: 32,
                              decoration: BoxDecoration(
                                color: currentIndex == index
                                    ? palette.accentSoft
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(Radii.pill),
                              ),
                              child: Center(
                                child: AppIcon(
                                  icon,
                                  color: currentIndex == index
                                      ? palette.onAccentSoft
                                      : palette.inkMuted,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(
                                color: currentIndex == index
                                    ? palette.ink
                                    : palette.inkMuted,
                                fontWeight: currentIndex == index
                                    ? FontWeight.w600
                                    : FontWeight.w500,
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
