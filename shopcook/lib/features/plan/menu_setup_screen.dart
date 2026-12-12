import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization.dart';
import '../../core/money.dart';
import 'menu_catalog.dart';
import 'menu_ui.dart';
import 'weekly_menu.dart';

class MenuSetupScreen extends ConsumerStatefulWidget {
  const MenuSetupScreen({
    super.key,
    required this.initial,
    this.rebuild = false,
  });

  final MenuChoices initial;
  final bool rebuild;

  @override
  ConsumerState<MenuSetupScreen> createState() => _MenuSetupScreenState();
}

class _MenuSetupScreenState extends ConsumerState<MenuSetupScreen> {
  late MenuChoices _choices = widget.initial;
  late int _step = widget.rebuild ? 5 : 0;
  late final _budget = TextEditingController(
    text: _formatBudget(_choices.budget),
  );
  final _query = TextEditingController();
  bool _editing = false;
  bool _budgetError = false;
  bool _saving = false;
  Object? _building;
  bool _failed = false;
  int? _minimum;

  @override
  void dispose() {
    _budget.dispose();
    _query.dispose();
    super.dispose();
  }

  String _formatBudget(int cents) =>
      cents % 100 == 0 ? '${cents ~/ 100}' : (cents / 100).toStringAsFixed(2);

  int? get _budgetCents {
    final value = parsePrice(_budget.text);
    if (value == null || value < 0.01 || value > 100000) return null;
    return (value * 100).round();
  }

  void _back() {
    if (_saving) return;
    if (_building != null || _failed) {
      setState(() {
        _building = null;
        _failed = false;
      });
    } else if (_editing) {
      if (_step == 0) _budget.text = _formatBudget(_choices.budget);
      setState(() {
        _budgetError = false;
        _editing = false;
        _step = 5;
      });
    } else if (_step == 0 || (widget.rebuild && _step == 5)) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step--);
    }
  }

  void _next() {
    if (_step == 0) {
      final budget = _budgetCents;
      if (budget == null) {
        setState(() => _budgetError = true);
        return;
      }
      _choices = _choices.copyWith(budget: budget);
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _step = _editing ? 5 : _step + 1;
      _editing = false;
    });
  }

  Future<void> _buildMenu() async {
    final token = Object();
    setState(() {
      _failed = false;
      _building = token;
    });
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 350));
    if (!mounted || _building != token) return;
    final now = DateTime.now();
    final result = buildWeeklyMenu(
      _choices,
      now,
      seed: now.microsecondsSinceEpoch,
    );
    final menu = result.menu;
    if (menu == null) {
      setState(() {
        _building = null;
        _failed = true;
        _minimum = result.minimumBudget;
      });
      return;
    }
    setState(() => _saving = true);
    try {
      await ref.read(weeklyMenuProvider.notifier).save(menu);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _building = null;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.menuSaveError)));
    }
  }

  void _edit(int step) => setState(() {
    _step = step;
    _editing = true;
  });

  @override
  Widget build(BuildContext context) {
    final colors = MenuColors.of(context);
    final l10n = context.l10n;
    final busy = _building != null;
    final (title, subtitle) = switch (_step) {
      0 => (l10n.menuBudgetTitle, l10n.menuBudgetIntro),
      1 => (
        l10n.menuCuisinesTitle,
        l10n.menuCuisinesIntro(_choices.cuisines.length),
      ),
      2 => (l10n.menuExclusionsTitle, l10n.menuExclusionsIntro),
      3 => (l10n.menuAppliancesTitle, l10n.menuAppliancesIntro),
      4 => (l10n.menuStoresTitle, l10n.menuStoresIntro),
      _ => (l10n.menuReviewTitle, l10n.menuReviewIntro),
    };
    final content = switch (_step) {
      0 => _budgetStep(colors),
      1 => _cuisines(colors),
      2 => _exclusions(colors),
      3 => _appliances(colors),
      4 => _stores(colors),
      _ => _review(colors),
    };
    final minimum = _minimum;
    return PopScope(
      canPop:
          !_saving &&
          !busy &&
          !_failed &&
          !_editing &&
          (_step == 0 || (widget.rebuild && _step == 5)),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: colors.ground,
        body: SafeArea(
          bottom: false,
          minimum: const EdgeInsets.only(top: 44),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        if (_saving)
                          const SizedBox.square(dimension: 44)
                        else
                          MenuIconButton(
                            icon: 'back',
                            label: MaterialLocalizations.of(
                              context,
                            ).backButtonTooltip,
                            onPressed: _back,
                          ),
                        if (!_failed) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              busy
                                  ? l10n.menuBuilding
                                  : l10n.menuStep(_step + 1),
                              style: menuText(
                                colors.sub,
                                14,
                                20,
                                FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (!busy && !_failed) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var index = 0; index < 6; index++) ...[
                            if (index != 0) const SizedBox(width: 4),
                            Expanded(
                              child: Container(
                                height: 4,
                                decoration: BoxDecoration(
                                  color: index <= _step
                                      ? MenuColors.primary
                                      : colors.well,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  key: ValueKey((busy, _failed, _step)),
                  padding: EdgeInsets.fromLTRB(24, _failed ? 28 : 16, 24, 16),
                  children: busy
                      ? _buildingContent(colors)
                      : _failed
                      ? _failureContent(colors, minimum)
                      : [
                          ..._heading(colors, title, subtitle),
                          const SizedBox(height: 16),
                          ...content,
                        ],
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.ground,
                  border: busy || _failed
                      ? null
                      : Border(top: BorderSide(color: colors.line)),
                ),
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (busy)
                        MenuButton(
                          l10n.actionCancel,
                          secondary: true,
                          onPressed: _saving ? null : _back,
                        )
                      else if (_failed) ...[
                        if (minimum != null) ...[
                          MenuButton(
                            l10n.menuSetBudget(context.menuMoney(minimum)),
                            onPressed: () {
                              _choices = _choices.copyWith(budget: minimum);
                              _budget.text = _formatBudget(minimum);
                              _buildMenu();
                            },
                          ),
                          const SizedBox(height: 12),
                        ],
                        MenuButton(
                          l10n.menuChangeChoices,
                          secondary: minimum != null,
                          onPressed: _back,
                        ),
                      ] else if (_step == 5)
                        MenuButton(
                          l10n.menuBuild,
                          icon: 'sparkles',
                          onPressed: _buildMenu,
                        )
                      else
                        MenuButton(l10n.menuContinue, onPressed: _next),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _heading(MenuColors colors, String title, String subtitle) => [
    Text(title, style: menuText(colors.text, 30, 36)),
    const SizedBox(height: 8),
    Text(subtitle, style: menuText(colors.sub, 16, 24)),
  ];

  InputDecoration _input(
    MenuColors colors,
    Widget icon, {
    String? hint,
    String? suffix,
    String? error,
  }) {
    OutlineInputBorder ring(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color),
    );
    return InputDecoration(
      hintText: hint,
      suffixText: suffix,
      errorText: error,
      hintStyle: menuText(colors.muted, 16, 24),
      prefixIcon: Center(widthFactor: 1, child: icon),
      filled: true,
      fillColor: colors.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: ring(colors.line),
      enabledBorder: ring(colors.line),
      focusedBorder: ring(colors.selectedBorder),
      errorBorder: ring(colors.danger),
    );
  }

  List<Widget> _budgetStep(MenuColors colors) {
    final l10n = context.l10n;
    final cents = _budgetCents ?? 0;
    final (background, foreground) = colors.meal(MenuSlot.breakfast);
    return [
      const SizedBox(height: 8),
      Text(
        l10n.menuBudget,
        style: menuText(colors.sub, 14, 20, FontWeight.w500),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _budget,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        style: menuText(colors.text, 16, 24),
        onChanged: (_) => setState(() => _budgetError = false),
        decoration: _input(
          colors,
          MenuIcon('wallet', color: colors.sub),
          suffix: '€',
          error: _budgetError ? l10n.menuBudgetInvalid : null,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          MenuIcon('budget-info', color: colors.muted),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              l10n.menuBudgetHint,
              style: menuText(colors.sub, 12, 16),
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final quick in [3000, 4500, 6000, 8000])
            MenuChip(
              context.menuMoney(quick),
              selected: cents == quick,
              onTap: () => setState(() {
                _budget.text = _formatBudget(quick);
                _budgetError = false;
              }),
            ),
        ],
      ),
      const SizedBox(height: 24),
      MenuCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.menuPeople,
                    style: menuText(colors.text, 16, 24, FontWeight.w500),
                  ),
                  Text(l10n.menuPortions, style: menuText(colors.sub, 12, 16)),
                ],
              ),
            ),
            _stepper(
              colors,
              'step-down',
              l10n.menuFewerPeople,
              _choices.people > 1 ? -1 : null,
            ),
            SizedBox(
              width: 52,
              child: Text(
                '${_choices.people}',
                textAlign: TextAlign.center,
                style: menuText(colors.text, 24, 32, FontWeight.w500),
              ),
            ),
            _stepper(
              colors,
              'step-up',
              l10n.menuMorePeople,
              _choices.people < 20 ? 1 : null,
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            MenuIcon('wallet', color: foreground),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.menuPerDay(
                  context.menuMoney(
                    (cents / _choices.people / 7).round(),
                    decimals: true,
                  ),
                ),
                style: menuText(foreground, 14, 20, FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _stepper(
    MenuColors colors,
    String icon,
    String label,
    int? change,
  ) => IconButton.outlined(
    onPressed: change == null
        ? null
        : () => setState(
            () =>
                _choices = _choices.copyWith(people: _choices.people + change),
          ),
    tooltip: label,
    style: IconButton.styleFrom(
      side: BorderSide(color: colors.line),
      foregroundColor: colors.text,
      minimumSize: const Size.square(44),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    icon: MenuIcon(icon, color: change == null ? colors.muted : colors.text),
  );

  List<Widget> _cuisines(MenuColors colors) => [
    for (var start = 0; start < MenuCuisine.values.length; start += 3)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var index = start; index < start + 3; index++) ...[
              if (index != start) const SizedBox(width: 12),
              Expanded(child: _cuisineTile(colors, MenuCuisine.values[index])),
            ],
          ],
        ),
      ),
  ];

  Widget _cuisineTile(MenuColors colors, MenuCuisine cuisine) {
    final selected = _choices.cuisines.contains(cuisine);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: selected || _choices.cuisines.length < 5
            ? () => setState(() {
                final choices = {..._choices.cuisines};
                selected ? choices.remove(cuisine) : choices.add(cuisine);
                _choices = _choices.copyWith(cuisines: choices);
              })
            : null,
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MenuPhoto('cuisines', cuisine.index, radius: 16),
                  if (selected) ...[
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: colors.selectedBorder,
                          width: 3,
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 8,
                      top: 8,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: MenuColors.primary,
                        child: MenuIcon('check', color: Colors.white),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.menuName(cuisine.en, cuisine.bg),
              textAlign: TextAlign.center,
              style: menuText(
                selected ? colors.link : colors.text,
                14,
                20,
                FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _exclusionName((String, String) pair) =>
      context.menuName(pair.$1, pair.$2);

  void _addExclusion(String value) {
    final name = value.trim();
    if (name.isEmpty ||
        _choices.exclusions.any(
          (item) => item.toLowerCase() == name.toLowerCase(),
        )) {
      return;
    }
    setState(() {
      _choices = _choices.copyWith(exclusions: [..._choices.exclusions, name]);
      _query.clear();
    });
  }

  List<Widget> _exclusions(MenuColors colors) {
    final l10n = context.l10n;
    final query = _query.text.trim().toLowerCase();
    final options = {
      ...menuExclusions,
      if (query.isNotEmpty)
        for (final product in MenuProduct.values) (product.en, product.bg),
    };
    final shown = [
      for (final pair in options)
        if (!_choices.exclusions.contains(pair.$1) &&
            (query.isEmpty ||
                pair.$1.toLowerCase().contains(query) ||
                pair.$2.toLowerCase().contains(query)))
          pair,
    ];
    return [
      Text(
        l10n.menuSearchProducts,
        style: menuText(colors.sub, 14, 20, FontWeight.w500),
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _query,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        onSubmitted: (value) =>
            _addExclusion(shown.length == 1 ? shown.single.$1 : value),
        style: menuText(colors.text, 16, 24),
        decoration: _input(
          colors,
          MenuIcon('search', color: colors.sub),
          hint: l10n.menuSearchPlaceholder,
        ),
      ),
      if (_choices.exclusions.isNotEmpty) ...[
        const SizedBox(height: 16),
        Text(
          '${l10n.menuSkipped}  ·  ${_choices.exclusions.length}',
          style: menuText(colors.sub, 14, 20, FontWeight.w500),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final value in _choices.exclusions)
              _productChip(
                colors,
                value,
                options,
                destructive: true,
                onTap: () => setState(() {
                  _choices = _choices.copyWith(
                    exclusions: [..._choices.exclusions]..remove(value),
                  );
                }),
              ),
          ],
        ),
      ],
      const SizedBox(height: 16),
      if (query.isEmpty) ...[
        Text(
          l10n.menuSuggestions,
          style: menuText(colors.sub, 14, 20, FontWeight.w500),
        ),
        const SizedBox(height: 16),
      ],
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final pair in shown)
            _productChip(
              colors,
              pair.$1,
              options,
              onTap: () => _addExclusion(pair.$1),
            ),
          if (query.isNotEmpty &&
              !options.any(
                (pair) =>
                    pair.$1.toLowerCase() == query ||
                    pair.$2.toLowerCase() == query,
              ))
            MenuChip(
              l10n.menuAddExclusion(_query.text.trim()),
              onTap: () => _addExclusion(_query.text),
            ),
        ],
      ),
    ];
  }

  Widget _productChip(
    MenuColors colors,
    String value,
    Set<(String, String)> options, {
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final index = menuExclusions.indexWhere((pair) => pair.$1 == value);
    final pair = options.where((pair) => pair.$1 == value).firstOrNull;
    return MenuChip(
      pair == null ? value : _exclusionName(pair),
      onTap: onTap,
      destructive: destructive,
      leading: index < 0
          ? null
          : SizedBox.square(
              dimension: 28,
              child: MenuPhoto('exclusions', index, radius: 14),
            ),
      trailing: MenuIcon(
        destructive ? 'close' : 'plus',
        color: destructive ? colors.danger : colors.muted,
      ),
    );
  }

  List<Widget> _appliances(MenuColors colors) => [
    for (final appliance in MenuAppliance.values)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _option(
          colors,
          title: context.menuName(appliance.en, appliance.bg),
          detail: context.menuName(appliance.detailEn, appliance.detailBg),
          picture: SizedBox.square(
            dimension: 64,
            child: MenuPhoto('appliances', appliance.index, radius: 12),
          ),
          selected: _choices.appliances.contains(appliance),
          onTap: () => setState(() {
            final next = {..._choices.appliances};
            if (!next.add(appliance)) next.remove(appliance);
            _choices = _choices.copyWith(appliances: next);
          }),
        ),
      ),
  ];

  List<Widget> _stores(MenuColors colors) => [
    for (final store in MenuStore.values)
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _option(
          colors,
          title: context.menuName(store.en, store.bg),
          detail: context.l10n.menuReferencePrices,
          badge: context.l10n.menuReferenceCount(
            MenuProduct.values
                .where(
                  (product) =>
                      product.store == store.index &&
                      product.reference < product.regular,
                )
                .length,
          ),
          picture: MenuStoreLogo(store),
          selected: _choices.stores.contains(store),
          onTap: _choices.stores.contains(store) || _choices.stores.length < 3
              ? () => setState(() {
                  final next = {..._choices.stores};
                  if (!next.add(store)) next.remove(store);
                  _choices = _choices.copyWith(stores: next);
                })
              : null,
        ),
      ),
  ];

  Widget _option(
    MenuColors colors, {
    required String title,
    required String detail,
    required Widget picture,
    required bool selected,
    required VoidCallback? onTap,
    String? badge,
  }) {
    final (background, foreground) = colors.meal(MenuSlot.lunch);
    return Semantics(
      checked: selected,
      enabled: onTap != null,
      child: MenuCard(
        selected: selected,
        padding: const EdgeInsets.all(16),
        onTap: onTap,
        child: Row(
          children: [
            picture,
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: menuText(colors.text, 16, 24, FontWeight.w500),
                  ),
                  Text(detail, style: menuText(colors.sub, 12, 16)),
                  if (badge != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        badge,
                        style: menuText(foreground, 12, 16, FontWeight.w600),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: selected ? MenuColors.primary : colors.card,
                border: Border.all(
                  color: selected ? MenuColors.primary : colors.secondaryBorder,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: selected
                  ? const Center(child: MenuIcon('check', color: Colors.white))
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _review(MenuColors colors) {
    final l10n = context.l10n;
    final selected = _choices.cuisines.take(4).toList();
    String join(Iterable<String> values) =>
        values.isEmpty ? l10n.menuNoSelection : values.join(', ');
    final rows = [
      (
        MenuIcon('wallet', color: colors.sub),
        l10n.menuBudgetLabel,
        l10n.menuWeeklyAmount(context.menuMoney(_choices.budget)),
        0,
      ),
      (
        MenuIcon('people', color: colors.sub),
        l10n.menuPeopleLabel,
        l10n.menuAdultCount(_choices.people),
        0,
      ),
      (
        MenuIcon('cuisine', color: colors.sub),
        l10n.menuCuisinesLabel,
        join(_choices.cuisines.map((v) => context.menuName(v.en, v.bg))),
        1,
      ),
      (
        MenuIcon('exclude', color: colors.sub),
        l10n.menuExclusionsLabel,
        join(
          _choices.exclusions.map((v) {
            final pair = menuExclusions
                .where((pair) => pair.$1 == v)
                .firstOrNull;
            return pair == null ? v : _exclusionName(pair);
          }),
        ),
        2,
      ),
      (
        MenuIcon('appliance', color: colors.sub),
        l10n.menuAppliancesLabel,
        join(_choices.appliances.map((v) => context.menuName(v.en, v.bg))),
        3,
      ),
      (
        MenuIcon('cart', color: colors.sub),
        l10n.menuStoresLabel,
        join(_choices.stores.map((v) => context.menuName(v.en, v.bg))),
        4,
      ),
    ];
    return [
      if (selected.isNotEmpty) ...[
        Row(
          children: [
            for (final (index, cuisine) in selected.indexed) ...[
              if (index > 0) const SizedBox(width: 8),
              Expanded(
                child: SizedBox(
                  height: 64,
                  child: MenuPhoto('cuisines', cuisine.index, radius: 12),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
      ],
      MenuCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          children: [
            for (final (index, (icon, label, value, step)) in rows.indexed) ...[
              if (index > 0) Divider(height: 1, color: colors.line),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    icon,
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(label, style: menuText(colors.sub, 12, 16)),
                          Text(
                            value,
                            style: menuText(
                              colors.text,
                              14,
                              20,
                              FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    TextButton(
                      onPressed: () => _edit(step),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.only(left: 8),
                        minimumSize: const Size(40, 44),
                        foregroundColor: colors.link,
                      ),
                      child: Text(l10n.settingsEdit),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildingContent(MenuColors colors) => [
    Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 100,
              child: MenuPhoto('meals', i, radius: 16),
            ),
          ),
        ],
      ],
    ),
    const SizedBox(height: 24),
    ..._heading(
      colors,
      context.l10n.menuBuildingTitle,
      context.l10n.menuBuildingIntro(context.menuMoney(_choices.budget)),
    ),
    const SizedBox(height: 24),
    _tip(colors, 'check', context.l10n.menuBuildingCuisines),
    _tip(colors, 'check', context.l10n.menuBuildingExclusions),
    _tip(colors, 'sparkles', context.l10n.menuBuildingCost),
    const SizedBox(height: 16),
    for (final slot in [MenuSlot.breakfast, MenuSlot.lunch])
      Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: MenuCard(
          child: Row(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: colors.meal(slot).$1,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final width in [72.0, 180.0, 110.0])
                      Container(
                        width: width,
                        height: 12,
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        decoration: BoxDecoration(
                          color: colors.well,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
  ];

  List<Widget> _failureContent(MenuColors colors, int? minimum) {
    final l10n = context.l10n;
    final amount = minimum == null ? null : context.menuMoney(minimum);
    return [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: colors.dangerSoft,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(child: MenuIcon('alert', color: colors.danger)),
        ),
      ),
      const SizedBox(height: 24),
      ..._heading(
        colors,
        amount == null ? l10n.menuChoicesErrorTitle : l10n.menuBudgetErrorTitle,
        amount == null
            ? l10n.menuChoicesErrorIntro
            : l10n.menuBudgetErrorIntro(
                l10n.menuPeopleCount(_choices.people),
                amount,
              ),
      ),
      const SizedBox(height: 24),
      MenuCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.menuWaysToFit,
              style: menuText(colors.sub, 14, 20, FontWeight.w500),
            ),
            const SizedBox(height: 8),
            if (amount != null)
              _tip(colors, 'tip', l10n.menuRaiseBudget(amount)),
            _tip(colors, 'tip', l10n.menuUseAppliances),
            _tip(colors, 'tip', l10n.menuReviewExclusions),
          ],
        ),
      ),
    ];
  }

  Widget _tip(MenuColors colors, String icon, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        MenuIcon(icon, color: colors.link),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: menuText(colors.text, 14, 20))),
      ],
    ),
  );
}
