import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import 'motion.dart';

/// Page background: base colour plus soft aurora glows that drift slowly.
/// The drift stops when the system asks to reduce motion.
class Backdrop extends StatefulWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  State<Backdrop> createState() => _BackdropState();
}

class _BackdropState extends State<Backdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 28),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final strength = p.dark ? .34 : .22;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(color: p.bg)),
        // Only the glows repaint each frame, not the screen content.
        RepaintBoundary(
          child: AnimatedBuilder(
            animation: _drift,
            builder: (context, _) {
              final t = _drift.value * 2 * pi;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    top: -140 + sin(t) * 34,
                    left: -100 + cos(t) * 30,
                    child: _Glow(
                      color: Palette.violet,
                      size: 380,
                      alpha: strength,
                    ),
                  ),
                  Positioned(
                    top: 240 + cos(t) * 40,
                    right: -170 + sin(t) * 26,
                    child: _Glow(
                      color: Palette.pink,
                      size: 360,
                      alpha: strength - .08,
                    ),
                  ),
                  Positioned(
                    bottom: -180 + sin(t * 2) * 28,
                    left: -120 + cos(t * 2) * 34,
                    child: _Glow(
                      color: Palette.cyan,
                      size: 380,
                      alpha: strength - .1,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size, required this.alpha});
  final Color color;
  final double size;
  final double alpha;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
        ),
      ),
    ),
  );
}
