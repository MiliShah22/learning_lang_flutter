import 'package:material_ui/material_ui.dart';

import 'motion.dart';

/// Fade + slide + gentle scale in once, staggered by [index].
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: reduceMotion(context)
        ? Duration.zero
        : Duration(milliseconds: 420 + index * 80),
    curve: Curves.easeOutCubic,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(0, (1 - t) * 22),
        child: Transform.scale(scale: .97 + .03 * t, child: child),
      ),
    ),
    child: child,
  );
}
