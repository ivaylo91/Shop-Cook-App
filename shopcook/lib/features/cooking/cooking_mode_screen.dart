import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/local_notifications.dart';
import '../../core/providers.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../../data/remote/recipe_import_api.dart';
import 'kitchen_timers.dart';
import 'scale_ingredients.dart';
import 'step_timers.dart';
import '../recipes/ingredient_parser.dart';
import '../voice/voice_capture.dart';

/// A recipe's ingredients and method: the saved copy when there is one,
/// otherwise read from the page (and saved for next time).
final recipeDetailsProvider = FutureProvider.autoDispose
    .family<RecipeImport, Recipe>(
      (ref, recipe) => ref.read(recipeRepositoryProvider).details(recipe),
    );

/// One step per screen, in type you can read from across the counter, with
/// the screen kept awake and any time in a step one tap from a timer.
class CookingModeScreen extends ConsumerStatefulWidget {
  final Recipe recipe;

  const CookingModeScreen({super.key, required this.recipe});

  @override
  ConsumerState<CookingModeScreen> createState() => _CookingModeScreenState();
}

class _CookingModeScreenState extends ConsumerState<CookingModeScreen> {
  final _pages = PageController();
  final _checked = <int>{};

  /// How much of the recipe is being made: 1 is as written.
  double _factor = 1;
  Timer? _ticker;
  int _page = 0;

  /// Whether the phone lets timers notify. When it does not, the screen
  /// makes the sound itself.
  bool _canNotify = true;

  @override
  void initState() {
    super.initState();
    // Hands are covered in flour; the phone must not lock mid-step.
    WakelockPlus.enable();
    // Back from another recipe or the home screen with timers running.
    if (ref.read(kitchenTimersProvider).isNotEmpty) _keepTicking();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _pages.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _startTimer(StepTimer timer) async {
    HapticFeedback.selectionClick();
    final l10n = context.l10n;
    final loaded = ref.read(recipeDetailsProvider(widget.recipe)).valueOrNull;

    // Asked here, the first time it matters, not at install.
    _canNotify = await LocalNotifications.askPermission();
    if (!mounted) return;
    await ref
        .read(kitchenTimersProvider.notifier)
        .start(
          label: timer.label,
          duration: timer.duration,
          recipe: _title(loaded),
          wording: TimerWording(
            runningChannel: l10n.timerChannelRunning,
            doneChannel: l10n.timerChannelDone,
            doneTitle: l10n.timerDoneTitle,
          ),
        );
    _keepTicking();
    if (_canNotify) await _offerRingOnTime();
  }

  /// Android 14 and later hold a scheduled alarm until the phone next
  /// wakes, which can be minutes late, unless "Alarms & reminders" is
  /// allowed for the app. Offered once, when the first timer starts.
  Future<void> _offerRingOnTime() async {
    const asked = 'asked_ring_on_time';
    final preferences = ref.read(sharedPreferencesProvider);
    if (preferences.getBool(asked) == true) return;
    if (await LocalNotifications.canRingOnTime()) return;
    if (!mounted) return;
    await preferences.setBool(asked, true);
    if (!mounted) return;
    final l10n = context.l10n;
    final allow = await confirmAction(
      context,
      title: l10n.timerExactTitle,
      message: l10n.timerExactMessage,
      confirmLabel: l10n.timerExactAllow,
    );
    if (allow) await LocalNotifications.openRingOnTimeSettings();
  }

  void _keepTicking() {
    _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final timers = ref.read(kitchenTimersProvider);
    for (final timer in timers) {
      if (timer.isUp && !timer.rung) {
        timer.rung = true;
        _ring();
      }
    }
    if (timers.isEmpty) {
      _ticker?.cancel();
      _ticker = null;
    }
    setState(() {});
  }

  /// The notification rings at alarm volume; the screen adds the buzz in
  /// the hand, and the sound too when notifications are not allowed.
  Future<void> _ring() async {
    for (var i = 0; i < 4; i++) {
      if (!mounted) return;
      await HapticFeedback.heavyImpact();
      if (!_canNotify) await SystemSound.play(SystemSoundType.alert);
      await Future<void>.delayed(const Duration(milliseconds: 450));
    }
  }

  void _stopTimer(KitchenTimer timer) {
    ref.read(kitchenTimersProvider.notifier).stop(timer);
  }

  /// The name the user saved it under; the page's own title only stands
  /// in for a link saved without one.
  String _title(RecipeImport? loaded) =>
      widget.recipe.title == widget.recipe.sourceUrl &&
          loaded?.title.isNotEmpty == true
      ? loaded!.title
      : widget.recipe.title;

  void _goTo(int page) {
    if (context.reduceMotion) {
      _pages.jumpToPage(page);
      return;
    }
    _pages.animateToPage(page, duration: Motion.base, curve: Motion.enter);
  }

  void _openPage() => context.push('/recipe', extra: widget.recipe);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final details = ref.watch(recipeDetailsProvider(widget.recipe));
    final loaded = details.valueOrNull;

    // Leaving is fine with timers running: they carry on as notifications
    // (see kitchen_timers.dart) and are back in the tray on return.
    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(
          title: _title(loaded),
          back: true,
          backGlyph: AppGlyph.close,
          trailing: [
            if (loaded != null && loaded.hasIngredients)
              IconButton(
                icon: const AppIcon(AppGlyph.checklist),
                tooltip: l10n.cookModeIngredients,
                onPressed: () => _showIngredients(loaded),
              ),
            IconButton(
              icon: const AppIcon(AppGlyph.globe),
              tooltip: l10n.cookModeOpenPage,
              onPressed: _openPage,
            ),
          ],
        ),
        body: details.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(Insets.lg),
            child: SkeletonRows(count: 4),
          ),
          error: (_, __) => _unavailable(),
          data: (recipe) => recipe.hasIngredients
              ? _cook(recipe)
              : recipe.failure == ImportFailure.unreachable
              ? _offline()
              : _unavailable(),
        ),
      ),
    );
  }

  /// Never read, and no connection to read it now. Distinct from
  /// [_unavailable]: this one is worth retrying.
  Widget _offline() {
    final l10n = context.l10n;
    return EmptyState(
      icon: FontAwesomeIcons.wifi,
      title: l10n.cookModeOfflineTitle,
      message: l10n.cookModeOfflineMessage,
      actionLabel: l10n.actionTryAgain,
      actionIcon: FontAwesomeIcons.arrowsRotate,
      onAction: () => ref.invalidate(recipeDetailsProvider(widget.recipe)),
    );
  }

  Widget _unavailable() {
    final l10n = context.l10n;
    return EmptyState(
      icon: FontAwesomeIcons.kitchenSet,
      title: l10n.cookModeUnavailableTitle,
      message: l10n.cookModeUnavailableMessage,
      actionLabel: l10n.cookModeOpenPage,
      actionIcon: FontAwesomeIcons.globe,
      onAction: _openPage,
    );
  }

  List<String> _scaled(RecipeImport recipe) => [
    for (final line in recipe.ingredients) scaleIngredientLine(line, _factor),
  ];

  Widget _cook(RecipeImport recipe) {
    final l10n = context.l10n;
    final timers = ref.watch(kitchenTimersProvider);
    final palette = context.palette;
    final steps = recipe.steps;
    // Page 0 gathers the ingredients; each step follows on its own page.
    final pageCount = steps.length + 1;
    final onLast = _page == pageCount - 1;

    return SafeArea(
      top: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              Insets.sm,
              Insets.lg,
              Insets.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (steps.isNotEmpty)
                  Semantics(
                    value: l10n.cookModeStepOf(_page, steps.length),
                    child: Row(
                      spacing: 6,
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Expanded(
                            child: AnimatedContainer(
                              duration: context.reduceMotion
                                  ? Duration.zero
                                  : Motion.fast,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i < _page
                                    ? palette.accent
                                    : palette.sunken,
                                borderRadius: BorderRadius.circular(Radii.pill),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: 18),
                Text(
                  (_page == 0
                          ? l10n.cookModeIngredients
                          : l10n.cookModeStepOf(_page, steps.length))
                      .toUpperCase(),
                  style: AppText.overline.copyWith(color: palette.accent),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: pageCount,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => index == 0
                  ? _IngredientsPage(
                      recipe: recipe,
                      ingredients: _scaled(recipe),
                      factor: _factor,
                      onFactor: (f) => setState(() => _factor = f),
                      checked: _checked,
                      onToggle: (i) => setState(
                        () => _checked.contains(i)
                            ? _checked.remove(i)
                            : _checked.add(i),
                      ),
                      onOpenPage: _openPage,
                    )
                  : _StepPage(
                      text: steps[index - 1],
                      ingredients: _scaled(recipe),
                      onStartTimer: _startTimer,
                    ),
            ),
          ),
          if (timers.isNotEmpty) _TimerTray(timers: timers, onStop: _stopTimer),
          if (steps.isNotEmpty)
            TextButton.icon(
              onPressed: () => _voiceStep(pageCount),
              style: TextButton.styleFrom(
                foregroundColor: palette.inkFaint,
                textStyle: AppText.caption,
              ),
              icon: AppIcon(AppGlyph.mic, color: palette.inkFaint),
              label: Text(l10n.cookModeVoiceHint, textAlign: TextAlign.center),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Insets.lg,
              Insets.sm,
              Insets.lg,
              Insets.lg,
            ),
            child: Row(
              children: [
                if (_page > 0) ...[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _goTo(_page - 1),
                      icon: const AppIcon(AppGlyph.back),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      label: Text(l10n.cookModeBack),
                    ),
                  ),
                  const SizedBox(width: Insets.md),
                ],
                Expanded(
                  flex: 2,
                  child: PressScale(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(56),
                      ),
                      onPressed: onLast
                          ? () => Navigator.of(context).pop()
                          : () => _goTo(_page + 1),
                      icon: AppIcon(
                        onLast ? AppGlyph.check : AppGlyph.forward,
                        color: palette.onAccent,
                      ),
                      label: Text(
                        onLast
                            ? l10n.cookModeDone
                            : _page == 0
                            ? l10n.cookModeStartCooking
                            : l10n.cookModeNext,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _voiceStep(int count) async {
    final speech = await captureSpeech(context);
    if (!mounted || speech == null) return;
    final command = speech.toLowerCase().trim().replaceAll(
      RegExp(r'[.!?]+$'),
      '',
    );
    if (const {
          'next',
          'next step',
          'напред',
          'следваща стъпка',
        }.contains(command) &&
        _page < count - 1) {
      _goTo(_page + 1);
    } else if (const {
          'back',
          'previous',
          'previous step',
          'назад',
          'предишна стъпка',
        }.contains(command) &&
        _page > 0) {
      _goTo(_page - 1);
    }
  }

  Future<void> _showIngredients(RecipeImport recipe) {
    return showAppSheet<void>(
      context: context,
      title: context.l10n.cookModeIngredients,
      builder: (context) => StatefulBuilder(
        // The sheet and page 0 share one set of ticks.
        builder: (context, setSheetState) => SingleChildScrollView(
          child: _IngredientChecklist(
            ingredients: _scaled(recipe),
            checked: _checked,
            onToggle: (i) {
              setState(
                () =>
                    _checked.contains(i) ? _checked.remove(i) : _checked.add(i),
              );
              setSheetState(() {});
            },
          ),
        ),
      ),
    );
  }
}

class _IngredientsPage extends StatelessWidget {
  final RecipeImport recipe;

  /// [recipe]'s ingredients, already scaled by [factor].
  final List<String> ingredients;
  final double factor;
  final ValueChanged<double> onFactor;
  final Set<int> checked;
  final ValueChanged<int> onToggle;
  final VoidCallback onOpenPage;

  const _IngredientsPage({
    required this.recipe,
    required this.ingredients,
    required this.factor,
    required this.onFactor,
    required this.checked,
    required this.onToggle,
    required this.onOpenPage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final base = baseServings(recipe.servings);
    final facts = [
      // With a number to scale from, the servings control says it instead.
      if (recipe.servings.isNotEmpty && base == null)
        l10n.cookModeServings(recipe.servings),
      if (recipe.minutes > 0) l10n.cookModeMinutes(recipe.minutes),
    ];

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
      children: [
        Text(
          l10n.cookModeGetReady,
          style: AppText.display.copyWith(color: palette.ink),
        ),
        if (facts.isNotEmpty) ...[
          const SizedBox(height: Insets.xs),
          Text(
            facts.join(' · '),
            style: AppText.body.copyWith(color: palette.inkMuted),
          ),
        ],
        const SizedBox(height: Insets.md),
        _ScaleControl(base: base, factor: factor, onChanged: onFactor),
        const SizedBox(height: Insets.md),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: Insets.xs),
          tint: palette.ink,
          shadowOpacity: 0.05,
          child: _IngredientChecklist(
            ingredients: ingredients,
            checked: checked,
            onToggle: onToggle,
          ),
        ),
        if (recipe.steps.isEmpty) ...[
          const SizedBox(height: Insets.lg),
          InlineNote(message: l10n.cookModeNoSteps),
          const SizedBox(height: Insets.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onOpenPage,
              icon: const FaIcon(FontAwesomeIcons.globe, size: 14),
              label: Text(l10n.cookModeOpenPage),
            ),
          ),
        ],
        const SizedBox(height: Insets.lg),
      ],
    );
  }
}

/// Cook for more or fewer. In servings when the recipe says how many it
/// makes, otherwise as a multiple of what is written.
class _ScaleControl extends StatelessWidget {
  final int? base;
  final double factor;
  final ValueChanged<double> onChanged;

  const _ScaleControl({
    required this.base,
    required this.factor,
    required this.onChanged,
  });

  static const _multiples = [0.5, 1.0, 1.5, 2.0, 3.0, 4.0];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final base = this.base;

    final String label;
    final VoidCallback? less;
    final VoidCallback? more;
    if (base != null) {
      final servings = (base * factor).round();
      label = l10n.cookModeServingsCount(servings);
      less = servings > 1 ? () => onChanged((servings - 1) / base) : null;
      more = servings < 99 ? () => onChanged((servings + 1) / base) : null;
    } else {
      final index = _multiples.indexOf(factor);
      label = l10n.cookModeAmounts('×${formatAmount(factor)}');
      less = index > 0 ? () => onChanged(_multiples[index - 1]) : null;
      more = index >= 0 && index < _multiples.length - 1
          ? () => onChanged(_multiples[index + 1])
          : null;
    }

    return Row(
      children: [
        FaIcon(FontAwesomeIcons.users, size: 15, color: palette.inkMuted),
        const SizedBox(width: Insets.sm),
        Expanded(
          child: Text(
            label,
            style: AppText.body.copyWith(
              color: factor == 1 ? palette.ink : palette.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        IconButton.outlined(
          onPressed: less,
          tooltip: l10n.cookModeFewer,
          icon: const FaIcon(FontAwesomeIcons.minus, size: 14),
        ),
        const SizedBox(width: Insets.sm),
        IconButton.outlined(
          onPressed: more,
          tooltip: l10n.cookModeMore,
          icon: const FaIcon(FontAwesomeIcons.plus, size: 14),
        ),
      ],
    );
  }
}

class _IngredientChecklist extends StatelessWidget {
  final List<String> ingredients;
  final Set<int> checked;
  final ValueChanged<int> onToggle;

  const _IngredientChecklist({
    required this.ingredients,
    required this.checked,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < ingredients.length; i++)
          CheckboxListTile(
            value: checked.contains(i),
            onChanged: (_) => onToggle(i),
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(
              ingredients[i],
              style: AppText.body.copyWith(
                fontSize: 17,
                color: checked.contains(i) ? palette.inkFaint : palette.ink,
                decoration: checked.contains(i)
                    ? TextDecoration.lineThrough
                    : null,
              ),
            ),
          ),
      ],
    );
  }
}

class _StepPage extends StatelessWidget {
  final String text;
  final List<String> ingredients;
  final ValueChanged<StepTimer> onStartTimer;

  const _StepPage({
    required this.text,
    required this.ingredients,
    required this.onStartTimer,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final timers = findStepTimers(text);
    final lower = text.toLowerCase();
    final mentions = ingredients.where((line) {
      final name = parseIngredient(line).name.toLowerCase();
      if (name.length >= 3 && lower.contains(name)) return true;
      final words = name
          .split(RegExp(r'[ ,]+'))
          .where((word) => word.length >= 4);
      return words.any(lower.contains);
    });

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: TextStyle(
              fontFamily: 'Literata',
              fontSize: 26,
              height: 38 / 26,
              color: palette.ink,
            ),
          ),
          if (mentions.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final line in mentions)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.saffronSoft,
                      borderRadius: BorderRadius.circular(Radii.pill),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      child: Text(
                        line,
                        style: AppText.caption.copyWith(
                          fontSize: 14,
                          color: palette.onSaffronSoft,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (timers.isNotEmpty) ...[
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final timer in timers)
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.accentSoft,
                      foregroundColor: palette.onAccentSoft,
                      minimumSize: const Size(0, 56),
                    ),
                    icon: AppIcon(AppGlyph.timer, color: palette.onAccentSoft),
                    label: Text(context.l10n.cookModeTimerStart(timer.label)),
                    onPressed: () => onStartTimer(timer),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _TimerTray extends StatelessWidget {
  final List<KitchenTimer> timers;
  final ValueChanged<KitchenTimer> onStop;

  const _TimerTray({required this.timers, required this.onStop});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 140),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shrinkWrap: true,
        itemCount: timers.length,
        separatorBuilder: (_, _) => const SizedBox(height: 6),
        itemBuilder: (context, index) {
          final timer = timers[index];
          return Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
            decoration: BoxDecoration(
              color: palette.hero,
              borderRadius: BorderRadius.circular(32),
            ),
            child: Row(
              children: [
                AppIcon(
                  timer.isUp ? AppGlyph.bell : AppGlyph.timer,
                  color: palette.saffron,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        timer.isUp
                            ? l10n.cookModeTimerUp(timer.label)
                            : formatCountdown(timer.remaining),
                        style: AppText.title.copyWith(
                          color: palette.onHero,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (!timer.isUp)
                        Text(
                          timer.label,
                          style: AppText.caption.copyWith(
                            color: palette.onHero.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => onStop(timer),
                  tooltip: l10n.cookModeTimerStop,
                  icon: AppIcon(AppGlyph.close, color: palette.onHero),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
