import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

/// Themed selectable chip used for filters and option pickers.
class AppChoiceChip extends StatelessWidget {
  const AppChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
  });
  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      showCheckmark: false,
      backgroundColor: p.card,
      selectedColor: Palette.violet.withValues(alpha: .30),
      side: BorderSide(color: selected ? Palette.violet : p.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      labelStyle: TextStyle(
        color: p.ink,
        fontSize: 12.5,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
    );
  }
}

/// Shared style for [SegmentedButton]s so every selector looks the same.
ButtonStyle appSegmentedStyle(Palette p) => SegmentedButton.styleFrom(
  foregroundColor: p.muted,
  selectedForegroundColor: Colors.white,
  selectedBackgroundColor: Palette.violet,
  side: BorderSide(color: p.border),
  textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
);
