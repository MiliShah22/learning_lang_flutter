import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import 'motion.dart';

/// Translucent rounded surface used everywhere. Tappable cards shrink
/// slightly while pressed for tactile feedback.
class GlassCard extends StatefulWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.gradient,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Gradient? gradient;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final radius = widget.radius;
    final gradient = widget.gradient;
    final shape = BorderRadius.circular(radius);
    final decoration = BoxDecoration(
      color: gradient == null ? (widget.color ?? p.card) : null,
      gradient: gradient,
      borderRadius: shape,
      border: Border.all(color: widget.borderColor ?? p.border),
      boxShadow: p.dark
          ? null
          : const [
              BoxShadow(
                color: Color(0x14301F8F),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
    );
    final content = Padding(padding: widget.padding, child: widget.child);
    if (widget.onTap == null) {
      return Container(decoration: decoration, child: content);
    }
    return AnimatedScale(
      scale: _pressed && !reduceMotion(context) ? .97 : 1,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOut,
      child: Container(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            borderRadius: shape,
            onTap: widget.onTap,
            onHighlightChanged: (value) => setState(() => _pressed = value),
            child: content,
          ),
        ),
      ),
    );
  }
}
