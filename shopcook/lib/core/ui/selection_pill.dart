import 'package:flutter/material.dart';

import '../design.dart';

class SelectionPill extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SelectionPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          backgroundColor: selected ? palette.inverse : palette.card,
          foregroundColor: selected ? palette.onInverse : palette.ink,
          side: BorderSide(color: selected ? palette.inverse : palette.divider),
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          visualDensity: VisualDensity.compact,
          textStyle: AppText.caption.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}
