import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../services/progress_store.dart';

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
