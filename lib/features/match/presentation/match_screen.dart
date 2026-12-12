import 'package:material_ui/material_ui.dart';

import '../../../core/navigation/app_route.dart';
import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';
import '../../../services/progress_store.dart';

class _Tile {
  const _Tile(this.id, this.text, this.isTarget);
  final int id;
  final String text;
  final bool isTarget;
}

/// Pair each word with its English meaning. [pairs] sets the difficulty.
class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key, required this.app, required this.pairs});
  final AppController app;
  final int pairs;

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  late final List<Word> _chosen;
  late final List<_Tile> _tiles;
  final Set<int> _done = {};
  final DateTime _startedAt = DateTime.now();
  int? _selected;
  int? _wrongA;
  int? _wrongB;
  int _mistakes = 0;
  bool _finished = false;
  bool _newBest = false;

  AppController get app => widget.app;
  LearnLanguage get language => app.language!;
  int get _pairs => _chosen.length;
  int get _accuracy => (_pairs / (_pairs + _mistakes) * 100).round();

  @override
  void initState() {
    super.initState();
    final words = [...language.words]..shuffle();
    _chosen = words.take(widget.pairs).toList();
    _tiles = [
      for (var i = 0; i < _chosen.length; i++) ...[
        _Tile(i, _chosen[i].target, true),
        _Tile(i, _chosen[i].english, false),
      ],
    ]..shuffle();
  }

  Future<void> _tap(int index) async {
    if (_done.contains(_tiles[index].id) ||
        _wrongA != null ||
        _selected == index) {
      return;
    }
    if (_selected == null) {
      setState(() => _selected = index);
      return;
    }
    final first = _tiles[_selected!];
    final second = _tiles[index];
    if (first.id == second.id && first.isTarget != second.isTarget) {
      setState(() {
        _done.add(first.id);
        _selected = null;
      });
      app.speech.speak(_chosen[first.id], language);
      if (_done.length == _pairs) await _finish();
    } else {
      setState(() {
        _wrongA = _selected;
        _wrongB = index;
        _mistakes++;
      });
      await Future<void>.delayed(const Duration(milliseconds: 550));
      if (mounted) {
        setState(() {
          _selected = null;
          _wrongA = null;
          _wrongB = null;
        });
      }
    }
  }

  Future<void> _finish() async {
    await app.progress.record(
      minutes: ProgressStore.minutesSince(_startedAt),
      xp: _pairs * 5,
      session: true,
    );
    final improved = await app.progress.recordBest('match_$_pairs', _accuracy);
    if (mounted) {
      setState(() {
        _finished = true;
        _newBest = improved;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ActivityScaffold(
      title: 'Match the pairs',
      language: language,
      child: _finished
          ? DonePanel(
              title: _mistakes == 0 ? 'Perfect match!' : 'All pairs found!',
              subtitle: '$_pairs pairs matched with $_mistakes '
                  '${_mistakes == 1 ? 'mistake' : 'mistakes'}.',
              emoji: _mistakes == 0 ? '🧩' : '🎉',
              chips: ['+${_pairs * 5} XP', '$_accuracy% accuracy', if (_newBest) 'New best!'],
              onDone: () => Navigator.pop(context),
              secondaryLabel: 'Play again',
              onSecondary: () => Navigator.of(context).pushReplacement(
                appRoute<void>(MatchScreen(app: app, pairs: widget.pairs)),
              ),
            )
          : Column(
              children: [
                Text(
                  'Pick a word, then find its English meaning.',
                  style: TextStyle(color: p.muted, fontSize: 12),
                ),
                const SizedBox(height: 13),
                GradientBar(value: _done.length / _pairs),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_done.length} / $_pairs pairs',
                      style: TextStyle(color: p.muted, fontSize: 11),
                    ),
                    Text(
                      '$_mistakes ${_mistakes == 1 ? 'miss' : 'misses'}',
                      style: TextStyle(
                        color: _mistakes == 0 ? p.muted : Palette.danger,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: GridView.builder(
                    itemCount: _tiles.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.2,
                        ),
                    itemBuilder: (context, index) => _tile(index, p),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${language.name} ↔ English',
                  style: TextStyle(color: p.muted, fontSize: 11),
                ),
              ],
            ),
    );
  }

  Widget _tile(int index, Palette p) {
    final tile = _tiles[index];
    final done = _done.contains(tile.id);
    final selected = _selected == index;
    final wrong = _wrongA == index || _wrongB == index;
    final color = done
        ? Palette.success
        : wrong
        ? Palette.danger
        : selected
        ? Palette.violet
        : null;
    return Shake(
      trigger: wrong ? _mistakes : 0,
      child: Pop(
        trigger: done ? 1 : 0,
        child: AnimatedScale(
      scale: selected ? 1.04 : 1,
      duration: const Duration(milliseconds: 150),
      child: GlassCard(
        padding: const EdgeInsets.all(8),
        radius: 18,
        color: color?.withValues(alpha: .22),
        borderColor: color,
        onTap: () => _tap(index),
        child: Center(
          child: Text(
            done ? '✓  ${tile.text}' : tile.text,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: done ? p.muted : p.ink,
              fontWeight: FontWeight.w800,
              fontSize: tile.isTarget ? 16 : 14,
            ),
          ),
        ),
      ),
        ),
      ),
    );
  }
}
