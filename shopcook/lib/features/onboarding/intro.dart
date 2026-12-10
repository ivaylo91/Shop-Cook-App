import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/settings.dart';
import '../../core/ui/ui.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => _Intro(
    onDone: () async {
      await ref.read(sharedPreferencesProvider).setBool(introSeenKey, true);
      if (context.mounted) context.go('/login');
    },
    showAccountLink: true,
  );
}

Future<void> showIntro(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => _Intro(onDone: () => Navigator.pop(context)),
      ),
    );

class _Intro extends StatefulWidget {
  final VoidCallback onDone;
  final bool showAccountLink;

  const _Intro({required this.onDone, this.showAccountLink = false});

  @override
  State<_Intro> createState() => _IntroState();
}

class _IntroState extends State<_Intro> {
  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final steps = [
      (art: Art.basket, title: l10n.introShopTitle, body: l10n.introShopBody),
      (art: Art.cooking, title: l10n.introCookTitle, body: l10n.introCookBody),
      (art: Art.fridge, title: l10n.introShareTitle, body: l10n.introShareBody),
    ];
    final last = _page == steps.length - 1;

    void next() {
      if (last) {
        widget.onDone();
      } else if (context.reduceMotion) {
        _pages.jumpToPage(_page + 1);
      } else {
        _pages.nextPage(duration: Motion.base, curve: Motion.enter);
      }
    }

    return Backdrop(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 24, top: 8),
                  child: TextButton(
                    onPressed: widget.onDone,
                    style: TextButton.styleFrom(
                      foregroundColor: palette.inkMuted,
                    ),
                    child: Text(l10n.introSkip),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: (page) => setState(() => _page = page),
                  itemCount: steps.length,
                  itemBuilder: (context, index) {
                    final step = steps[index];
                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final diameter = math.min(
                          300.0,
                          math.min(
                            constraints.maxWidth - 48,
                            constraints.maxHeight * 0.52,
                          ),
                        );
                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: diameter,
                                child: Stack(
                                  alignment: Alignment.center,
                                  clipBehavior: Clip.none,
                                  children: [
                                    Container(
                                      width: diameter,
                                      height: diameter,
                                      decoration: BoxDecoration(
                                        color: palette.accentSoft,
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Illustration(
                                        step.art,
                                        size: diameter * 0.8,
                                      ),
                                    ),
                                    if (index == 0) ...[
                                      PositionedDirectional(
                                        top: diameter * 0.11,
                                        end: 0,
                                        child: _Example(
                                          body: l10n.introExampleAisle,
                                          fill: palette.saffron,
                                          ink: palette.onSaffron,
                                        ),
                                      ),
                                      PositionedDirectional(
                                        bottom: diameter * 0.18,
                                        start: 0,
                                        child: _Example(
                                          body: l10n.introExampleItem,
                                          fill: palette.card,
                                          ink: palette.ink,
                                          check: true,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              Row(
                                spacing: 6,
                                children: [
                                  for (var i = 0; i < steps.length; i++)
                                    Container(
                                      height: 8,
                                      width: index == i ? 24 : 8,
                                      decoration: BoxDecoration(
                                        color: index == i
                                            ? palette.accent
                                            : palette.lineStrong,
                                        borderRadius: BorderRadius.circular(
                                          Radii.pill,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                step.title,
                                style: AppText.display.copyWith(
                                  color: palette.ink,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                step.body,
                                style: AppText.bodyLarge.copyWith(
                                  color: palette.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 24),
                              FilledButton.icon(
                                onPressed: next,
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(56),
                                ),
                                icon: AppIcon(
                                  last ? AppGlyph.check : AppGlyph.forward,
                                  color: palette.onAccent,
                                ),
                                label: Text(
                                  last ? l10n.introStart : l10n.introNext,
                                ),
                              ),
                              if (widget.showAccountLink) ...[
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: widget.onDone,
                                  child: Text(l10n.introHaveAccount),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Example extends StatelessWidget {
  final String body;
  final Color fill;
  final Color ink;
  final bool check;

  const _Example({
    required this.body,
    required this.fill,
    required this.ink,
    this.check = false,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(Radii.pill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          if (check) ...[
            AppIcon(AppGlyph.check, color: context.palette.accent),
            const SizedBox(width: 6),
          ],
          Text(
            body,
            style: AppText.caption.copyWith(
              color: ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}
