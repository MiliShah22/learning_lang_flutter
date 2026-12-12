import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

/// True when the user asked the system to reduce motion. Every animation in
/// the app checks this, so nothing moves for people who turned it off.
bool reduceMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context);

/// Fades and slides [child] in once when it is first built. Give it a new
/// [key] (e.g. the question number) to replay the entrance.
class EnterTransition extends StatelessWidget {
  const EnterTransition({
    super.key,
    required this.child,
    this.offset = const Offset(36, 0),
    this.duration = const Duration(milliseconds: 360),
  });
  final Widget child;
  final Offset offset;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: reduceMotion(context) ? Duration.zero : duration,
    curve: Curves.easeOutCubic,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: offset * (1 - t), child: child),
    ),
    child: child,
  );
}

/// Gently grows and shrinks [child] forever (a heartbeat). Stops when
/// [enabled] is false or the system asks to reduce motion.
class Pulse extends StatefulWidget {
  const Pulse({
    super.key,
    required this.child,
    this.scale = 1.08,
    this.enabled = true,
    this.duration = const Duration(milliseconds: 1400),
  });
  final Widget child;
  final double scale;
  final bool enabled;
  final Duration duration;

  @override
  State<Pulse> createState() => _PulseState();
}

class _PulseState extends State<Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(covariant Pulse oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.enabled && !reduceMotion(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) => Transform.scale(
      scale:
          1 + (widget.scale - 1) * Curves.easeInOut.transform(_controller.value),
      child: child,
    ),
  );
}

/// Counts a whole number up (or down) to [value]. Replays smoothly whenever
/// the value changes.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    this.style,
    this.suffix = '',
    this.duration = const Duration(milliseconds: 900),
  });
  final int value;
  final TextStyle? style;
  final String suffix;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<int>(
    tween: IntTween(begin: 0, end: value),
    duration: reduceMotion(context) ? Duration.zero : duration,
    curve: Curves.easeOutCubic,
    builder: (context, v, _) => Text('$v$suffix', style: style),
  );
}

/// Runs a one-shot animation each time [trigger] changes to a value above 0.
/// [builder] receives progress `t` from 0 to 1.
class TriggerAnimation extends StatefulWidget {
  const TriggerAnimation({
    super.key,
    required this.trigger,
    required this.builder,
    required this.child,
    this.duration = const Duration(milliseconds: 420),
  });
  final int trigger;
  final Duration duration;
  final Widget child;
  final Widget Function(BuildContext context, double t, Widget child) builder;

  @override
  State<TriggerAnimation> createState() => _TriggerAnimationState();
}

class _TriggerAnimationState extends State<TriggerAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void didUpdateWidget(covariant TriggerAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger != oldWidget.trigger &&
        widget.trigger > 0 &&
        !reduceMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    child: widget.child,
    builder: (context, child) =>
        widget.builder(context, _controller.value, child!),
  );
}

/// Wiggles [child] sideways when [trigger] changes (wrong answers).
class Shake extends StatelessWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) => TriggerAnimation(
    trigger: trigger,
    child: child,
    builder: (context, t, child) => Transform.translate(
      offset: Offset(sin(t * pi * 5) * 9 * (1 - t), 0),
      child: child,
    ),
  );
}

/// Quick "pop" (grow then settle) when [trigger] changes (right answers).
class Pop extends StatelessWidget {
  const Pop({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  Widget build(BuildContext context) => TriggerAnimation(
    trigger: trigger,
    duration: const Duration(milliseconds: 380),
    child: child,
    builder: (context, t, child) =>
        Transform.scale(scale: 1 + .08 * sin(t * pi), child: child),
  );
}

/// One-shot confetti that rains from the top of its parent. Put it in a
/// [Stack]; it ignores touches and draws nothing under reduce-motion.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.pieces = 56});
  final int pieces;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..forward();
  late final List<_Piece> _pieces = _makePieces(widget.pieces);

  static const _colors = [
    Palette.violet,
    Palette.pink,
    Palette.cyan,
    Palette.amber,
    Palette.success,
    Palette.coral,
  ];

  static List<_Piece> _makePieces(int count) {
    final random = Random(7); // fixed seed: same pleasant pattern every time
    return [
      for (var i = 0; i < count; i++)
        _Piece(
          x: random.nextDouble(),
          delay: random.nextDouble() * .3,
          speed: .65 + random.nextDouble() * .5,
          sway: 10 + random.nextDouble() * 26,
          phase: random.nextDouble() * pi * 2,
          spin: (random.nextDouble() - .5) * 14,
          size: 6 + random.nextDouble() * 7,
          color: _colors[random.nextInt(_colors.length)],
        ),
    ];
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return const SizedBox.shrink();
    return IgnorePointer(
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size.infinite,
            painter: _ConfettiPainter(_pieces, _controller.value),
          ),
        ),
      ),
    );
  }
}

class _Piece {
  const _Piece({
    required this.x,
    required this.delay,
    required this.speed,
    required this.sway,
    required this.phase,
    required this.spin,
    required this.size,
    required this.color,
  });
  final double x;
  final double delay;
  final double speed;
  final double sway;
  final double phase;
  final double spin;
  final double size;
  final Color color;
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter(this.pieces, this.t);
  final List<_Piece> pieces;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    for (final piece in pieces) {
      final local = ((t - piece.delay) / (1 - piece.delay)).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final x = piece.x * size.width + sin(local * 7 + piece.phase) * piece.sway;
      final y = -20 + local * piece.speed * (size.height + 40);
      final fade = local < .75 ? 1.0 : (1 - local) / .25;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * piece.spin);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * .55,
          ),
          const Radius.circular(2),
        ),
        Paint()..color = piece.color.withValues(alpha: fade),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}
