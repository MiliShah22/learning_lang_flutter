import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/widgets.dart';
import '../../../data/models.dart';
import '../../../services/app_controller.dart';
import '../../../services/progress_store.dart';

enum MouseSpeed {
  chill('chill', '🐢', 'Chill', 'Slow and steady — time to read each word', 230),
  classic('classic', '🐭', 'Classic', 'The original pace', 155),
  turbo('turbo', '⚡', 'Turbo', 'Fast fingers only', 100);

  const MouseSpeed(
    this.key,
    this.emoji,
    this.label,
    this.description,
    this.tickMs,
  );
  final String key;
  final String emoji;
  final String label;
  final String description;
  final int tickMs;
}

/// Snake-style arcade: every cheese plays the next vocabulary word.
class MouseGameScreen extends StatefulWidget {
  const MouseGameScreen({super.key, required this.app, required this.speed});
  final AppController app;
  final MouseSpeed speed;

  @override
  State<MouseGameScreen> createState() => _MouseGameScreenState();
}

class _MouseGameScreenState extends State<MouseGameScreen> {
  static const int _grid = 18;
  final FocusNode _focusNode = FocusNode();
  final Random _random = Random();
  Timer? _timer;
  List<Point<int>> _mouse = [];
  List<Word> _order = [];
  Point<int> _cheese = const Point(12, 8);
  Point<int> _direction = const Point(1, 0);
  Point<int> _nextDirection = const Point(1, 0);
  int _score = 0;
  bool _running = false;
  bool _started = false;
  bool _ended = false;
  bool _newBest = false;
  DateTime? _gameStartedAt;
  String _wordMessage = 'Eat a piece of cheese to hear a new word!';

  AppController get app => widget.app;
  LearnLanguage get language => app.language!;

  @override
  void dispose() {
    _timer?.cancel();
    // Leaving mid-game still counts the time played.
    if (_running) {
      app.progress.record(
        minutes: ProgressStore.minutesSince(_gameStartedAt ?? DateTime.now()),
        session: true,
      );
    }
    _focusNode.dispose();
    super.dispose();
  }

  void _start() {
    _timer?.cancel();
    setState(() {
      _mouse = [const Point(5, 9), const Point(4, 9), const Point(3, 9)];
      _order = [...language.words]..shuffle();
      _direction = const Point(1, 0);
      _nextDirection = _direction;
      _score = 0;
      _gameStartedAt = DateTime.now();
      _cheese = _randomCheese();
      _running = true;
      _started = true;
      _ended = false;
      _newBest = false;
      _wordMessage = 'Find the cheese!';
    });
    _focusNode.requestFocus();
    _timer = Timer.periodic(
      Duration(milliseconds: widget.speed.tickMs),
      (_) => _tick(),
    );
  }

  Point<int> _randomCheese() {
    Point<int> point;
    do {
      point = Point(_random.nextInt(_grid), _random.nextInt(_grid));
    } while (_mouse.contains(point));
    return point;
  }

  void _setDirection(Point<int> next) {
    if (!_running) return;
    if (next.x == -_direction.x && next.y == -_direction.y) return;
    _nextDirection = next;
  }

  void _tick() {
    if (!_running || _mouse.isEmpty) return;
    _direction = _nextDirection;
    final head = _mouse.first;
    final next = Point(head.x + _direction.x, head.y + _direction.y);
    final eating = next == _cheese;
    final body = eating ? _mouse : _mouse.sublist(0, _mouse.length - 1);
    if (next.x < 0 ||
        next.y < 0 ||
        next.x >= _grid ||
        next.y >= _grid ||
        body.contains(next)) {
      unawaited(_endGame());
      return;
    }
    Word? eaten;
    setState(() {
      _mouse.insert(0, next);
      if (eating) {
        _score++;
        final word = _order[(_score - 1) % _order.length];
        eaten = word;
        _wordMessage = '${word.target}  ·  ${word.english}  ·  ${word.guide}';
        _cheese = _randomCheese();
      } else {
        _mouse.removeLast();
      }
    });
    final word = eaten;
    if (word != null) {
      unawaited(app.speech.speak(word, language));
      unawaited(
        app.progress.record(xp: 3, words: [word.target], languageId: language.id),
      );
    }
  }

  Future<void> _endGame() async {
    if (!_running) return;
    _timer?.cancel();
    setState(() {
      _running = false;
      _ended = true;
      _wordMessage = _score == 0
          ? 'No cheese this time — try again!'
          : 'You collected $_score pieces of cheese!';
    });
    await app.progress.record(
      minutes: ProgressStore.minutesSince(_gameStartedAt ?? DateTime.now()),
      session: true,
    );
    final improved = await app.progress.recordBest(
      'mouse_${widget.speed.key}',
      _score,
    );
    if (mounted && improved) setState(() => _newBest = true);
  }

  /// Returns true when the key was a game control.
  bool _onKey(KeyEvent event) {
    final key = event.logicalKey;
    Point<int>? direction;
    if (key == LogicalKeyboardKey.arrowUp || key == LogicalKeyboardKey.keyW) {
      direction = const Point(0, -1);
    } else if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.keyS) {
      direction = const Point(0, 1);
    } else if (key == LogicalKeyboardKey.arrowLeft ||
        key == LogicalKeyboardKey.keyA) {
      direction = const Point(-1, 0);
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      direction = const Point(1, 0);
    }
    if (direction == null) return false;
    if (event is KeyDownEvent) _setDirection(direction);
    return true;
  }

  void _onPan(DragUpdateDetails details) {
    final d = details.delta;
    if (d.dx.abs() > d.dy.abs()) {
      if (d.dx.abs() > 3) _setDirection(Point(d.dx > 0 ? 1 : -1, 0));
    } else if (d.dy.abs() > 3) {
      _setDirection(Point(0, d.dy > 0 ? 1 : -1));
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final best = app.progress.best('mouse_${widget.speed.key}');
    return ActivityScaffold(
      title: 'Mouse & cheese · ${widget.speed.label}',
      language: language,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '🧀 $_score',
                  style: TextStyle(
                    color: p.ink,
                    fontWeight: FontWeight.w900,
                    fontSize: 20,
                  ),
                ),
              ),
              if (best > 0) Pill(text: 'BEST $best', color: Palette.cyan),
              const SizedBox(width: 8),
              Pill(
                text: _running
                    ? 'GO GO GO!'
                    : _ended
                    ? 'GAME OVER'
                    : 'READY?',
                color: _running ? Palette.success : Palette.violet,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Center(
              child: AspectRatio(
                aspectRatio: 1,
                child: Focus(
                  focusNode: _focusNode,
                  autofocus: true,
                  onKeyEvent: (node, event) => _onKey(event)
                      ? KeyEventResult.handled
                      : KeyEventResult.ignored,
                  child: GestureDetector(
                    onTap: () => _focusNode.requestFocus(),
                    onPanUpdate: _onPan,
                    child: CustomPaint(
                      painter: _MousePainter(
                        mouse: _mouse,
                        cheese: _cheese,
                        grid: _grid,
                        dark: p.dark,
                      ),
                      child: const SizedBox.expand(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          GlassCard(
            padding: const EdgeInsets.all(12),
            radius: 16,
            color: Palette.violet.withValues(alpha: .16),
            borderColor: Palette.violet.withValues(alpha: .3),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                _wordMessage + (_newBest ? '  ·  New best! 🎉' : ''),
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: p.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _DirectionButton(
                icon: Icons.keyboard_arrow_left_rounded,
                onTap: () => _setDirection(const Point(-1, 0)),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  _DirectionButton(
                    icon: Icons.keyboard_arrow_up_rounded,
                    onTap: () => _setDirection(const Point(0, -1)),
                  ),
                  const SizedBox(height: 8),
                  _DirectionButton(
                    icon: Icons.keyboard_arrow_down_rounded,
                    onTap: () => _setDirection(const Point(0, 1)),
                  ),
                ],
              ),
              const SizedBox(width: 8),
              _DirectionButton(
                icon: Icons.keyboard_arrow_right_rounded,
                onTap: () => _setDirection(const Point(1, 0)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Swipe on the board, use arrow keys / WASD, or tap the buttons.',
            textAlign: TextAlign.center,
            style: TextStyle(color: p.muted, fontSize: 10),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _running ? () => unawaited(_endGame()) : _start,
              icon: Icon(
                _ended || _started
                    ? Icons.refresh_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                _running
                    ? 'End game'
                    : _ended
                    ? 'Play again'
                    : 'Start game',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionButton extends StatelessWidget {
  const _DirectionButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton.filledTonal(
    onPressed: onTap,
    icon: Icon(icon, size: 28),
    style: IconButton.styleFrom(
      backgroundColor: Palette.violet.withValues(alpha: .2),
      foregroundColor: Palette.violet,
      minimumSize: const Size(46, 46),
    ),
  );
}

class _MousePainter extends CustomPainter {
  const _MousePainter({
    required this.mouse,
    required this.cheese,
    required this.grid,
    required this.dark,
  });
  final List<Point<int>> mouse;
  final Point<int> cheese;
  final int grid;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / grid;
    final board = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(22),
    );
    canvas.drawRRect(
      board,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xFF1B1740), Color(0xFF120F2C)]
              : const [Color(0xFFFFF9EC), Color(0xFFFFEFD2)],
        ).createShader(Offset.zero & size),
    );
    canvas.save();
    canvas.clipRRect(board);
    final line = Paint()
      ..color = dark ? const Color(0x14FFFFFF) : const Color(0xFFEFE2C4)
      ..strokeWidth = .7;
    for (var i = 1; i < grid; i++) {
      canvas.drawLine(Offset(i * cell, 0), Offset(i * cell, size.height), line);
      canvas.drawLine(Offset(0, i * cell), Offset(size.width, i * cell), line);
    }
    canvas.restore();
    canvas.drawRRect(
      board,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = Palette.violet.withValues(alpha: .5),
    );
    _emoji(canvas, '🧀', cheese.x * cell, cheese.y * cell, cell);
    for (var i = mouse.length - 1; i >= 0; i--) {
      final part = mouse[i];
      if (i == 0) {
        _emoji(canvas, '🐭', part.x * cell, part.y * cell, cell);
      } else {
        final t = i / mouse.length;
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset((part.x + .5) * cell, (part.y + .5) * cell),
              width: cell * .72,
              height: cell * .72,
            ),
            Radius.circular(cell * .28),
          ),
          Paint()..color = Color.lerp(Palette.pink, Palette.violet, t)!,
        );
      }
    }
  }

  void _emoji(Canvas canvas, String value, double x, double y, double cell) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(fontSize: cell * .8),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(x + (cell - painter.width) / 2, y + (cell - painter.height) / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _MousePainter oldDelegate) => true;
}
