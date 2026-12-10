import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/money.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import 'spending.dart';

/// What the shopping has cost: this month against last, the last six
/// months, and where this month's money went.
class SpendingScreen extends ConsumerWidget {
  const SpendingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final palette = context.palette;
    final summary = ref.watch(_spendingProvider).valueOrNull;

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ScreenHeader(title: l10n.spendingTitle, back: true),
        body: summary == null
            ? const Padding(
                padding: EdgeInsets.all(Insets.lg),
                child: SkeletonRows(count: 3),
              )
            : summary.isEmpty
            ? EmptyState(
                icon: FontAwesomeIcons.chartColumn,
                title: l10n.spendingEmptyTitle,
                message: l10n.spendingEmptyMessage,
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  Insets.lg,
                  0,
                  Insets.lg,
                  Insets.xxl,
                ),
                children: [
                  _ThisMonth(summary: summary),
                  if (summary.byList.isNotEmpty) ...[
                    const SizedBox(height: Insets.xl),
                    Text(
                      l10n.spendingByList,
                      style: AppText.title.copyWith(color: palette.ink),
                    ),
                    const SizedBox(height: Insets.md),
                    AppCardList(
                      showDividers: false,
                      children: [
                        for (final row in summary.byList)
                          _AmountRow(
                            label: row.list,
                            amount: row.total,
                            share: summary.thisMonth > 0
                                ? row.total / summary.thisMonth
                                : null,
                          ),
                      ],
                    ),
                  ],
                  if (summary.topItems.isNotEmpty) ...[
                    const SizedBox(height: Insets.xl),
                    Text(
                      l10n.spendingTopItems,
                      style: AppText.title.copyWith(color: palette.ink),
                    ),
                    const SizedBox(height: Insets.md),
                    AppCardList(
                      showDividers: false,
                      children: [
                        for (final item in summary.topItems)
                          _AmountRow(
                            label: item.name,
                            detail: item.times > 1
                                ? l10n.spendingTimes(item.times)
                                : null,
                            amount: item.total,
                          ),
                      ],
                    ),
                  ],
                  if (summary.unpriced > 0) ...[
                    const SizedBox(height: Insets.lg),
                    InlineNote(
                      message: l10n.spendingUnpriced(summary.unpriced),
                    ),
                  ],
                ],
              ),
      ),
    );
  }
}

class _ThisMonth extends StatelessWidget {
  final SpendingSummary summary;

  const _ThisMonth({required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;

    return AppCard(
      padding: const EdgeInsets.all(20),
      shadowOpacity: 0.08,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.spendingThisMonth.toUpperCase(),
            style: AppText.overline.copyWith(color: palette.inkFaint),
          ),
          const SizedBox(height: Insets.xs),
          Text(
            context.money(summary.thisMonth),
            style: AppText.number.copyWith(color: palette.ink),
          ),
          const SizedBox(height: Insets.xs),
          Wrap(
            spacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (summary.lastMonth > 0)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.saffronSoft,
                    borderRadius: BorderRadius.circular(Radii.pill),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    child: Text(
                      NumberFormat(
                        '+#%;-#%',
                        Localizations.localeOf(context).toLanguageTag(),
                      ).format(
                        (summary.thisMonth - summary.lastMonth) /
                            summary.lastMonth,
                      ),
                      style: AppText.caption.copyWith(
                        color: palette.onSaffronSoft,
                      ),
                    ),
                  ),
                ),
              Text(
                l10n.spendingLastMonth(context.money(summary.lastMonth)),
                style: AppText.caption.copyWith(color: palette.inkFaint),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _MonthBars(summary: summary),
        ],
      ),
    );
  }
}

/// Six months as bars, the current one in the accent colour.
class _MonthBars extends StatelessWidget {
  final SpendingSummary summary;

  const _MonthBars({required this.summary});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final highest = summary.months
        .map((m) => m.total)
        .fold<double>(0, (a, b) => a > b ? a : b);
    const barArea = 120.0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (index, month) in summary.months.indexed)
          Expanded(
            child: Semantics(
              label:
                  '${DateFormat('MMMM', locale).format(month.month)}: '
                  '${context.money(month.total)}',
              excludeSemantics: true,
              child: Column(
                children: [
                  SizedBox(
                    height: barArea,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        widthFactor: 0.82,
                        heightFactor: highest == 0
                            ? 0.02
                            : (month.total / highest).clamp(0.02, 1.0),
                        child: _Rise(
                          index: index,
                          count: summary.months.length,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: index == summary.months.length - 1
                                  ? palette.accent
                                  : palette.sunken,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Insets.sm),
                  Text(
                    DateFormat('MMM', locale).format(month.month),
                    style: AppText.caption.copyWith(color: palette.inkMuted),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A bar growing up from the baseline when the chart first shows, each one
/// starting a moment after its neighbour so the eye is led along the months
/// toward the current one.
///
/// A scale from the bottom edge rather than an animated height: the bar's
/// box never changes, so nothing around it is laid out again. The screen is
/// opened now and then, not all day, which is what allows the longer run.
class _Rise extends StatelessWidget {
  final int index;
  final int count;
  final Widget child;

  const _Rise({required this.index, required this.count, required this.child});

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;

    final total = Motion.slow + Motion.stagger * (count - 1);
    final start =
        (Motion.stagger * index).inMilliseconds / total.inMilliseconds;
    final end = start + Motion.slow.inMilliseconds / total.inMilliseconds;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: Interval(start, end.clamp(0.0, 1.0), curve: Motion.enter),
      builder: (context, t, child) => Transform.scale(
        scaleX: 1,
        scaleY: t,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
      child: child,
    );
  }
}

class _AmountRow extends StatelessWidget {
  final String label;
  final String? detail;
  final double amount;
  final double? share;

  const _AmountRow({
    required this.label,
    required this.amount,
    this.detail,
    this.share,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.bodyLarge),
                    if (detail != null)
                      Text(
                        detail!,
                        style: AppText.caption.copyWith(
                          color: palette.inkFaint,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                context.money(amount),
                style: AppText.body.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          if (share != null) ...[
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: share!.clamp(0, 1),
              minHeight: 6,
              borderRadius: BorderRadius.circular(Radii.pill),
              trackGap: 0,
              stopIndicatorRadius: 0,
            ),
          ],
        ],
      ),
    );
  }
}

final _spendingProvider = StreamProvider<SpendingSummary>((ref) async* {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return;
  final db = ref.watch(databaseProvider);

  await for (final products in db.watchAllProductsForUser(userId)) {
    final lists = await db.watchLists(userId).first;
    yield summarizeSpending(
      products,
      listNames: {for (final list in lists) list.id: list.name},
      now: DateTime.now(),
    );
  }
});
