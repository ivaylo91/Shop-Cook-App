import 'dart:math' show max;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import 'menu_catalog.dart';

const menuAssets = 'assets/menu_planner';

class MenuColors {
  const MenuColors(this.dark);

  factory MenuColors.of(BuildContext context) =>
      MenuColors(context.palette.isDark);

  static const primary = Color(0xFF22774E);
  static const gold = Color(0xFFE0A33A);
  final bool dark;
  Color get ground => dark ? const Color(0xFF181818) : const Color(0xFFFAF8F4);
  Color get card => dark ? const Color(0xFF272727) : Colors.white;
  Color get line => dark ? const Color(0xFF313131) : const Color(0xFFE9E4DA);
  Color get well => dark ? const Color(0xFF4F4D48) : const Color(0xFFE9E4DA);
  Color get text => dark ? const Color(0xFFFAF8F4) : const Color(0xFF0A0A0A);
  Color get sub => dark ? const Color(0xFFDCD6CA) : const Color(0xFF3B3A37);
  Color get muted => dark ? const Color(0xFFA8A49B) : const Color(0xFF67645D);
  Color get link => dark ? const Color(0xFF90BBA6) : const Color(0xFF1D6542);
  Color get selected =>
      dark ? const Color(0xFF0A2417) : const Color(0xFFEDF4F1);
  Color get selectedBorder => dark ? const Color(0xFF64A083) : primary;
  Color get brand => dark ? const Color(0xFF185337) : primary;
  Color get secondaryBorder =>
      dark ? const Color(0xFF67645D) : const Color(0xFF8F8B82);
  Color get danger => dark ? const Color(0xFFFF9C89) : const Color(0xFFC53920);
  Color get dangerSoft =>
      dark ? const Color(0xFF3D211A) : const Color(0xFFFAF0ED);

  (Color, Color) meal(MenuSlot slot) => switch ((dark, slot)) {
    (false, MenuSlot.breakfast) => (
      const Color(0xFFFAF1E1),
      const Color(0xFF65491A),
    ),
    (false, MenuSlot.lunch) => (
      const Color(0xFFE2F2E7),
      const Color(0xFF1C4C2C),
    ),
    (false, MenuSlot.dinner) => (
      const Color(0xFFF6E8E2),
      const Color(0xFF6B3720),
    ),
    (true, MenuSlot.breakfast) => (
      const Color(0xFF433111),
      const Color(0xFFEFD19C),
    ),
    (true, MenuSlot.lunch) => (
      const Color(0xFF13321D),
      const Color(0xFF9FD3B0),
    ),
    (true, MenuSlot.dinner) => (
      const Color(0xFF3A1E12),
      const Color(0xFFE0B19D),
    ),
  };
}

TextStyle menuText(
  Color color,
  double size,
  double line, [
  FontWeight weight = FontWeight.w400,
]) => AppText.body.copyWith(
  fontSize: size,
  height: line / size,
  color: color,
  fontWeight: weight,
);

extension MenuLocale on BuildContext {
  String get menuLocale => Localizations.localeOf(this).toLanguageTag();
  String menuName(String en, String bg) =>
      Localizations.localeOf(this).languageCode == 'bg' ? bg : en;

  String menuMoney(int cents, {bool decimals = false}) {
    final formatter = NumberFormat.currency(
      locale: menuLocale,
      name: 'EUR',
      symbol: '€',
      decimalDigits: decimals || cents % 100 != 0 ? 2 : 0,
    );
    return formatter.format(cents / 100);
  }

  String menuCost(int cents) => menuMoney(cents, decimals: true);

  String menuRange(DateTime start, DateTime end) {
    final sameMonth = start.month == end.month && start.year == end.year;
    final differentYear = start.year != end.year;
    final first = DateFormat(
      sameMonth
          ? 'd'
          : differentYear
          ? 'd MMM y'
          : 'd MMM',
      menuLocale,
    );
    final last = DateFormat(differentYear ? 'd MMM y' : 'd MMMM', menuLocale);
    return menuName(
      '${first.format(start)} to ${last.format(end)}',
      '${first.format(start)} – ${last.format(end)}',
    );
  }

  String menuQuantity(MenuProduct product, int amount) {
    if (product.byPiece) return l10n.menuPieces(amount);
    final format = NumberFormat.decimalPattern(menuLocale);
    return amount >= 1000
        ? l10n.menuKilograms(format.format(amount / 1000))
        : l10n.menuGrams(format.format(amount));
  }
}

class MenuIcon extends StatelessWidget {
  const MenuIcon(this.name, {super.key, this.color});

  final String name;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    '$menuAssets/$name.svg',
    colorFilter: color == null
        ? null
        : ColorFilter.mode(color!, BlendMode.srcIn),
    excludeFromSemantics: true,
  );
}

class MenuIconButton extends StatelessWidget {
  const MenuIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final String icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return IconButton(
      tooltip: label,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(44),
        backgroundColor: colors.card,
        side: BorderSide(color: colors.line),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: MenuIcon(icon, color: colors.text),
    );
  }
}

class MenuButton extends StatelessWidget {
  const MenuButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.icon,
    this.secondary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final bool secondary;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final foreground = secondary ? colors.text : Colors.white;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          MenuIcon(icon!, color: foreground),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    final textStyle = menuText(foreground, 16, 24, FontWeight.w600);
    return secondary
        ? OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              shape: shape,
              minimumSize: const Size.fromHeight(50),
              side: BorderSide(color: colors.secondaryBorder),
              foregroundColor: foreground,
              textStyle: textStyle,
            ),
            child: child,
          )
        : FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              shape: shape,
              minimumSize: const Size.fromHeight(48),
              backgroundColor: MenuColors.primary,
              foregroundColor: foreground,
              textStyle: textStyle,
            ),
            child: child,
          );
  }
}

class MenuCard extends StatelessWidget {
  const MenuCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected = false,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return Material(
      color: selected ? colors.selected : colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? colors.selectedBorder : colors.line,
          width: selected ? 2 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class MenuPhoto extends StatelessWidget {
  const MenuPhoto(this.sheet, this.index, {super.key, this.radius = 8});

  final String sheet;
  final int index;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final (columns, rows) = switch (sheet) {
      'cuisines' => (4, 3),
      'appliances' => (3, 2),
      _ => (3, 3),
    };
    // The Figma components crop a 93-unit square from each 100-unit cell.
    const tile = 93.0;
    final column = index % columns;
    final row = index ~/ columns;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LayoutBuilder(
        builder: (context, box) {
          final side = max(box.maxWidth, box.maxHeight);
          final left = (box.maxWidth - side) / 2;
          final top = (box.maxHeight - side) / 2;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                left: left - side * (3.5 + 100 * column) / tile,
                top: top - side * (3.5 + 100 * row) / tile,
                width: side * columns * 100 / tile,
                height: side * rows * 100 / tile,
                child: Image.asset(
                  '$menuAssets/$sheet.png',
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class MenuHero extends StatelessWidget {
  const MenuHero({super.key, required this.height, this.overlay});

  final double height;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: height * 2.0833,
          child: Image.asset(
            '$menuAssets/hero.png',
            fit: BoxFit.fill,
            excludeFromSemantics: true,
          ),
        ),
        if (overlay != null) overlay!,
      ],
    ),
  );
}

class MenuStoreLogo extends StatelessWidget {
  const MenuStoreLogo(this.store, {super.key, this.size = 48});

  final MenuStore store;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: switch (store) {
          MenuStore.billa => const Color(0xFFE3000F),
          MenuStore.metro => const Color(0xFF014171),
          _ => Colors.white,
        },
        borderRadius: BorderRadius.circular(size / 4),
        border: Border.all(color: colors.line),
      ),
      child: Center(
        child: store.asset.endsWith('.png')
            ? Image.asset(
                '$menuAssets/${store.asset}',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              )
            : SvgPicture.asset(
                '$menuAssets/${store.asset}',
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
      ),
    );
  }
}

class MenuHeader extends StatelessWidget {
  const MenuHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: menuText(colors.text, 24, 32)),
                Text(subtitle, style: menuText(colors.sub, 14, 20)),
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 12), action],
        ],
      ),
    );
  }
}

class MenuChip extends StatelessWidget {
  const MenuChip(
    this.label, {
    super.key,
    required this.onTap,
    this.selected = false,
    this.destructive = false,
    this.leading,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final bool selected;
  final bool destructive;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final fore = destructive
        ? colors.danger
        : selected
        ? colors.link
        : colors.text;
    return Semantics(
      selected: selected,
      child: Material(
        color: destructive
            ? colors.dangerSoft
            : selected
            ? colors.selected
            : colors.card,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: BorderSide(
            color: destructive
                ? colors.danger
                : selected
                ? colors.selectedBorder
                : colors.line,
            width: destructive || selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 46),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: leading == null ? 16 : 9,
                vertical: 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (leading != null) ...[leading!, const SizedBox(width: 8)],
                  Flexible(
                    child: Text(
                      label,
                      style: menuText(fore, 14, 20, FontWeight.w500),
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ] else if (selected) ...[
                    const SizedBox(width: 8),
                    MenuIcon('check', color: fore),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
