import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

/// Rounded gradient tile holding an emoji or an icon.
class GradientBadge extends StatelessWidget {
  const GradientBadge({
    super.key,
    required this.gradient,
    this.emoji,
    this.icon,
    this.size = 46,
  });
  final Gradient gradient;
  final String? emoji;
  final IconData? icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      gradient: gradient,
      borderRadius: BorderRadius.circular(size * .32),
      boxShadow: [
        BoxShadow(
          color: Palette.violet.withValues(alpha: .25),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: emoji != null
        ? Text(emoji!, style: TextStyle(fontSize: size * .5))
        : Icon(icon, color: Colors.white, size: size * .5),
  );
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.text, this.color, this.filled = false});
  final String text;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Palette.violet;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: filled ? c : c.withValues(alpha: .16),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: filled ? Colors.white : c,
          fontSize: 10,
          letterSpacing: .6,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
