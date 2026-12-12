import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../services/progress_store.dart';
import 'theme.dart';

/// Page background: base colour plus soft aurora glows.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final strength = p.dark ? .34 : .22;
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(decoration: BoxDecoration(color: p.bg)),
        Positioned(
          top: -140,
          left: -100,
          child: _Glow(color: Palette.violet, size: 380, alpha: strength),
        ),
        Positioned(
          top: 240,
          right: -170,
          child: _Glow(color: Palette.pink, size: 360, alpha: strength - .08),
        ),
        Positioned(
          bottom: -180,
          left: -120,
          child: _Glow(color: Palette.cyan, size: 380, alpha: strength - .1),
        ),
        child,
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

/// Translucent rounded surface used everywhere.
class GlassCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final shape = BorderRadius.circular(radius);
    final decoration = BoxDecoration(
      color: gradient == null ? (color ?? p.card) : null,
      gradient: gradient,
      borderRadius: shape,
      border: Border.all(color: borderColor ?? p.border),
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
    final content = Padding(padding: padding, child: child);
    if (onTap == null) {
      return Container(decoration: decoration, child: content);
    }
    return Container(
      decoration: decoration,
      child: Material(
        type: MaterialType.transparency,
        borderRadius: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(borderRadius: shape, onTap: onTap, child: content),
      ),
    );
  }
}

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

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          title,
          style: TextStyle(
            color: p.ink,
            fontSize: 19,
            fontWeight: FontWeight.w900,
            letterSpacing: -.4,
          ),
        ),
        if (trailing != null)
          Text(trailing!, style: TextStyle(color: p.muted, fontSize: 11)),
      ],
    );
  }
}

/// Fade + slide in once, staggered by [index].
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(milliseconds: 380 + index * 70),
    curve: Curves.easeOutCubic,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, (1 - t) * 18), child: child),
    ),
    child: child,
  );
}

/// Circular progress with a gradient stroke.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    required this.child,
    this.size = 110,
    this.stroke = 11,
    this.colors = const [Palette.violet, Palette.pink],
  });
  final double value;
  final double size;
  final double stroke;
  final List<Color> colors;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => CustomPaint(
          painter: _RingPainter(
            value: v,
            stroke: stroke,
            colors: colors,
            track: p.border,
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.value,
    required this.stroke,
    required this.colors,
    required this.track,
  });
  final double value;
  final double stroke;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    canvas.drawArc(
      arcRect,
      0,
      pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (value <= 0) return;
    canvas.drawArc(
      arcRect,
      -pi / 2,
      pi * 2 * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..shader = SweepGradient(
          colors: colors,
          transform: const GradientRotation(-pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.value != value || old.colors != colors || old.track != track;
}

/// Compact stat: emoji badge, big value, small label.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.emoji,
    required this.value,
    required this.label,
    this.tint = Palette.violet,
  });
  final String emoji;
  final String value;
  final String label;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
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
                  child: Text(
                    value,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      height: 1.05,
                    ),
                  ),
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

/// Last seven days as gradient bars.
class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.progress, this.height = 132});
  final ProgressStore progress;
  final double height;

  static const _letters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final days = progress.lastDays(7);
    final goal = progress.goalMinutes;
    final peak = max(goal, days.fold<int>(0, (m, d) => max(m, d.minutes)));
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < days.length; i++)
            Expanded(
              child: Column(
                children: [
                  Text(
                    days[i].minutes == 0 ? '' : '${days[i].minutes}',
                    style: TextStyle(
                      color: p.muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: max(.05, days[i].minutes / peak),
                        child: Container(
                          width: 18,
                          decoration: BoxDecoration(
                            gradient: days[i].minutes >= goal
                                ? Palette.mint
                                : days[i].minutes > 0
                                ? Palette.brand
                                : null,
                            color: days[i].minutes == 0 ? p.border : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _letters[days[i].date.weekday - 1],
                    style: TextStyle(
                      color: i == days.length - 1 ? p.ink : p.muted,
                      fontSize: 11,
                      fontWeight: i == days.length - 1
                          ? FontWeight.w900
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Shared scaffold for every activity screen.
class ActivityScaffold extends StatelessWidget {
  const ActivityScaffold({
    super.key,
    required this.title,
    required this.language,
    required this.child,
    this.maxWidth = 620,
  });
  final String title;
  final LearnLanguage language;
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 18),
          child: Center(
            child: Text(language.flag, style: const TextStyle(fontSize: 24)),
          ),
        ),
      ],
    ),
    body: Backdrop(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Thin gradient progress bar.
class GradientBar extends StatelessWidget {
  const GradientBar({
    super.key,
    required this.value,
    this.height = 8,
    this.gradient = Palette.brand,
  });
  final double value;
  final double height;
  final Gradient gradient;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: p.border,
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => FractionallySizedBox(
            widthFactor: v,
            child: Container(decoration: BoxDecoration(gradient: gradient)),
          ),
        ),
      ),
    );
  }
}

/// Result panel shown at the end of an activity.
class DonePanel extends StatelessWidget {
  const DonePanel({
    super.key,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.onDone,
    this.chips = const [],
    this.secondaryLabel,
    this.onSecondary,
  });
  final String title;
  final String subtitle;
  final String emoji;
  final VoidCallback onDone;
  final List<String> chips;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Center(
      child: SingleChildScrollView(
        child: GlassCard(
          padding: const EdgeInsets.all(26),
          radius: 30,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .4, end: 1),
                duration: const Duration(milliseconds: 600),
                curve: Curves.elasticOut,
                builder: (context, s, child) =>
                    Transform.scale(scale: s, child: child),
                child: Text(emoji, style: const TextStyle(fontSize: 64)),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                  color: p.ink,
                  letterSpacing: -.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: TextStyle(color: p.muted, height: 1.4),
              ),
              if (chips.isNotEmpty) ...[
                const SizedBox(height: 14),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: [for (final c in chips) Pill(text: c)],
                ),
              ],
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onDone,
                  child: const Text('Back to dashboard'),
                ),
              ),
              if (secondaryLabel != null) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: onSecondary,
                    child: Text(secondaryLabel!),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

void showToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}
