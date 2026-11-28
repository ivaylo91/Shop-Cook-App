import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../core/design.dart';
import '../../core/localization.dart';
import '../../core/providers.dart';
import '../../core/ui/ui.dart';
import '../../data/local/database.dart';
import '../barcode/barcode_scanner_screen.dart';
import '../barcode/product_lookup.dart';
import '../recipes/ingredient_parser.dart';
import '../voice/spoken_list.dart';
import '../voice/voice_capture.dart';

/// One field that adds an item — inline on the Home screen, or as a sticky
/// rounded bottom dock with "Frequently bought" suggestion chips on List
/// Detail (matching Figma screens 01 and 02).
class ItemComposer extends ConsumerStatefulWidget {
  final String listId;

  /// The meal this adds to, or null to add loose to the list.
  final String? mealId;

  /// Null takes the generic hint; screens with a narrower job pass their own.
  final String? hintText;

  /// Set into a page, as at the top of the home screen, rather than as
  /// the sticky dock along the bottom of a detail screen.
  final bool inline;

  const ItemComposer({
    super.key,
    required this.listId,
    this.mealId,
    this.hintText,
    this.inline = false,
  });

  @override
  ConsumerState<ItemComposer> createState() => _ItemComposerState();
}

class _ItemComposerState extends ConsumerState<ItemComposer> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  ParsedIngredient? _preview;
  bool _busy = false;
  String? _pendingBarcode;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() {
    final text = _controller.text.trim();
    final parsed = text.isEmpty ? null : parseIngredient(text);

    final interesting =
        parsed != null &&
        (parsed.quantity.isNotEmpty ||
            parsed.unit.isNotEmpty ||
            parsed.name.toLowerCase() != text.toLowerCase());

    setState(() => _preview = interesting ? parsed : null);
  }

  Future<void> _submit([String? raw]) async {
    final text = (raw ?? _controller.text).trim();
    if (text.isEmpty || _busy) return;

    setState(() => _busy = true);
    final parsed = parseIngredient(text);
    final barcode = raw == null ? _pendingBarcode : null;
    _pendingBarcode = null;

    final outcome = await ref
        .read(shoppingListRepositoryProvider)
        .addOrMergeProduct(
          listId: widget.listId,
          mealId: widget.mealId,
          name: parsed.name,
          quantity: parsed.quantity,
          unit: parsed.unit,
        );

    if (barcode != null) {
      await ref.read(productLookupProvider).remember(barcode, parsed.name);
    }

    if (!mounted) return;

    _controller.clear();
    setState(() {
      _busy = false;
      _preview = null;
    });

    if (raw == null) {
      _focus.requestFocus();
    }
    HapticFeedback.selectionClick();

    if (outcome.didMerge) {
      final l10n = context.l10n;
      final name = outcome.name ?? '';
      ScaffoldMessenger.of(context).replaceSnackBar(
        SnackBar(
          content: Text(
            outcome.amount.isEmpty
                ? l10n.composerMergedPlain(name)
                : l10n.composerMergedAmount(name, outcome.amount),
          ),
        ),
      );
    }
  }

  void _fill(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    _focus.requestFocus();
  }

  Future<void> _scan() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final language = Localizations.localeOf(context).languageCode;

    final code = await scanBarcode(context);
    if (code == null || !mounted) return;

    setState(() => _busy = true);
    final name = await ref
        .read(productLookupProvider)
        .nameFor(code, language: language);
    if (!mounted) return;
    setState(() => _busy = false);

    if (name == null) {
      _pendingBarcode = code;
      _fill('');
      messenger.replaceSnackBar(SnackBar(content: Text(l10n.scanUnknown)));
      return;
    }

    _pendingBarcode = null;
    final repository = ref.read(shoppingListRepositoryProvider);
    final parsed = parseIngredient(name);
    final outcome = await repository.addOrMergeProduct(
      listId: widget.listId,
      mealId: widget.mealId,
      name: parsed.name.isEmpty ? name : parsed.name,
      quantity: parsed.quantity,
      unit: parsed.unit,
    );
    if (!mounted) return;
    HapticFeedback.selectionClick();

    final shown = outcome.name ?? name;
    messenger.replaceSnackBar(
      SnackBar(
        content: Text(
          !outcome.didMerge
              ? l10n.scanAdded(shown)
              : outcome.amount.isEmpty
              ? l10n.composerMergedPlain(shown)
              : l10n.composerMergedAmount(shown, outcome.amount),
        ),
        action: SnackBarAction(
          label: l10n.actionUndo,
          onPressed: () => repository.undoAdd(outcome),
        ),
      ),
    );
  }

  Future<void> _dictate() async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);

    _pendingBarcode = null;
    final spoken = await captureSpeech(context);
    if (spoken == null || !mounted) return;

    final items = splitSpokenList(spoken);
    if (items.isEmpty) return;
    if (items.length == 1) {
      _fill(items.single);
      return;
    }

    final chosen = await _confirmItems(items);
    if (chosen == null || chosen.isEmpty || !mounted) return;

    final repository = ref.read(shoppingListRepositoryProvider);
    for (final item in chosen) {
      final parsed = parseIngredient(item);
      if (parsed.name.isEmpty) continue;
      await repository.addOrMergeProduct(
        listId: widget.listId,
        mealId: widget.mealId,
        name: parsed.name,
        quantity: parsed.quantity,
        unit: parsed.unit,
      );
    }
    HapticFeedback.selectionClick();
    messenger.replaceSnackBar(
      SnackBar(content: Text(l10n.voiceAdded(chosen.length))),
    );
  }

  Future<List<String>?> _confirmItems(List<String> items) {
    final keep = {for (var i = 0; i < items.length; i++) i};
    return showAppSheet<List<String>>(
      context: context,
      title: context.l10n.voiceConfirmTitle,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      CheckboxListTile(
                        value: keep.contains(i),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(items[i]),
                        onChanged: (_) => setSheetState(
                          () => keep.contains(i) ? keep.remove(i) : keep.add(i),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(Insets.lg),
              child: SizedBox(
                width: double.infinity,
                child: PressScale(
                  child: FilledButton(
                    onPressed: keep.isEmpty
                        ? null
                        : () => Navigator.pop(context, [
                            for (var i = 0; i < items.length; i++)
                              if (keep.contains(i)) items[i],
                          ]),
                    child: Text(context.l10n.voiceAddCount(keep.length)),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final l10n = context.l10n;
    final empty = _controller.text.trim().isEmpty && !_busy;

    final field = Row(
      children: [
        Expanded(
          child: Container(
            height: 52,
            padding: const EdgeInsets.only(left: Insets.lg, right: Insets.xs),
            decoration: BoxDecoration(
              color: widget.inline ? palette.card : palette.surface,
              borderRadius: BorderRadius.circular(Radii.pill),
              border: widget.inline ? Border.all(color: palette.divider) : null,
            ),
            child: Row(
              children: [
                Icon(Icons.search_rounded, size: 22, color: palette.inkFaint),
                const SizedBox(width: Insets.md),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    style: AppText.body.copyWith(color: palette.ink),
                    decoration: InputDecoration(
                      hintText:
                          widget.hintText ?? l10n.listDetailComposerHint,
                      hintStyle: AppText.body.copyWith(color: palette.inkFaint),
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: Insets.md,
                      ),
                    ),
                  ),
                ),
                if (empty)
                  IconButton(
                    onPressed: _dictate,
                    tooltip: l10n.voiceTooltip,
                    icon: Icon(
                      Icons.mic_none_rounded,
                      size: 22,
                      color: palette.inkMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(width: Insets.md),
        Tooltip(
          message: empty ? l10n.scanTooltip : l10n.composerAdd,
          child: PressScale(
            child: Material(
              color: palette.accent,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _busy ? null : (empty ? _scan : () => _submit()),
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Center(
                    child: _busy
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: palette.onAccent,
                            ),
                          )
                        : Icon(
                            empty
                                ? Icons.qr_code_scanner_rounded
                                : Icons.add_rounded,
                            size: 24,
                            color: palette.onAccent,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final suggestions = _Suggestions(
      query: _controller.text,
      showHeading: !widget.inline && _controller.text.trim().isEmpty,
      onPick: (name) => _submit(name),
    );
    final preview = _preview == null
        ? null
        : _ParsePreview(parsed: _preview!);

    if (widget.inline) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          ?preview,
          if (_controller.text.trim().isNotEmpty) ...[
            const SizedBox(height: Insets.sm),
            suggestions,
          ],
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(Radii.hero),
        ),
        boxShadow: palette.cardShadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: 14, bottom: Insets.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              suggestions,
              ?preview,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
                child: field,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the parser made of the line, before it is committed.
class _ParsePreview extends StatelessWidget {
  final ParsedIngredient parsed;

  const _ParsePreview({required this.parsed});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final amount = '${parsed.quantity} ${parsed.unit}'.trim();

    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.lg, 0, Insets.lg, Insets.sm),
      child: Row(
        children: [
          FaIcon(
            FontAwesomeIcons.wandMagicSparkles,
            size: 11,
            color: palette.inkFaint,
          ),
          const SizedBox(width: Insets.sm),
          if (amount.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Insets.sm,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: palette.accentSoft,
                borderRadius: BorderRadius.circular(Radii.pill),
              ),
              child: Text(
                amount,
                style: AppText.caption.copyWith(
                  color: palette.accentPressed,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: Insets.xs),
          ],
          Expanded(
            child: Text(
              parsed.name,
              style: AppText.caption.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bordered white suggestion chips ("Често купувани") matching Figma Screen 02.
class _Suggestions extends ConsumerWidget {
  final String query;
  final bool showHeading;
  final ValueChanged<String> onPick;

  const _Suggestions({
    required this.query,
    required this.showHeading,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final l10n = context.l10n;
    final all = ref.watch(productSuggestionsProvider).valueOrNull ?? const [];
    if (all.isEmpty) return const SizedBox.shrink();

    final needle = query.trim().toLowerCase();
    final matches = needle.isEmpty
        ? all
        : all
              .where((s) => s.name.toLowerCase().contains(needle))
              .where((s) => s.name.toLowerCase() != needle)
              .toList();

    if (matches.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHeading) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
              child: Text(
                l10n.listDetailFrequentlyBought,
                style: AppText.caption.copyWith(color: palette.inkMuted),
              ),
            ),
            const SizedBox(height: Insets.sm),
          ],
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Insets.lg),
              itemCount: matches.length.clamp(0, 12),
              separatorBuilder: (_, __) => const SizedBox(width: Insets.sm),
              itemBuilder: (context, index) {
                final suggestion = matches[index];
                return Material(
                  color: palette.card,
                  shape: StadiumBorder(side: BorderSide(color: palette.divider)),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onPick(suggestion.name),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Insets.lg,
                      ),
                      child: Center(
                        child: Text(
                          '+ ${suggestion.name}',
                          style: AppText.label.copyWith(color: palette.ink),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

final productSuggestionsProvider = StreamProvider<List<ProductSuggestion>>((
  ref,
) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return const Stream.empty();
  return ref.watch(shoppingListRepositoryProvider).watchSuggestions(userId);
});
