import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import 'glass_card.dart';
import 'motion.dart';

/// Compact stat: emoji badge, big value, small label.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.emoji,
    this.value,
    this.count,
    required this.label,
    this.tint = Palette.violet,
  }) : assert(value != null || count != null, 'Give a value or a count');
  final String emoji;

  /// Text shown as-is. Use [count] instead for a number that counts up.
  final String? value;
  final int? count;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final valueStyle = TextStyle(
      color: p.ink,
      fontSize: 21,
      fontWeight: FontWeight.w900,
      height: 1.05,
    );
    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      radius: 20,
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: .18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(emoji, style: const TextStyle(fontSize: 19)),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: count == null
                      ? Text(value!, style: valueStyle)
                      : CountUp(value: count!, style: valueStyle),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: p.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
