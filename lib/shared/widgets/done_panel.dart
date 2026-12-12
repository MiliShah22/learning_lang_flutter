import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import 'badges.dart';
import 'glass_card.dart';
import 'motion.dart';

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
    return Stack(
      children: [
        Center(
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
        ),
        const Positioned.fill(child: ConfettiBurst()),
      ],
    );
  }
}
