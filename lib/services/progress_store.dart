import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/storage/key_value_store.dart';

class DayStat {
  const DayStat(this.date, this.minutes, this.xp);
  final DateTime date;
  final int minutes;
  final int xp;
}

/// Persists one learner's progress, favourites, best scores and settings.
///
/// The `days` / `totalXp` structure is unchanged from version 1, so existing
/// learners keep their streaks and XP.
class ProgressStore extends ChangeNotifier {
  ProgressStore(this._store, this.storageKey) {
    _ensureDefaults();
  }
  final KeyValueStore _store;

  /// Storage key holding this profile's data.
  final String storageKey;
  Map<String, dynamic> _data = {};

  /// True when the last attempt to write to storage failed. Progress is still
  /// kept in memory for this session.
  bool lastSaveFailed = false;

  // Derived data is cached because list screens ask for it once per row.
  Set<String>? _learnedCache;
  Set<String>? _favoriteCache;

  Future<void> load() async {
    try {
      final raw = await _store.getString(storageKey);
      if (raw != null) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) _data = Map<String, dynamic>.from(decoded);
      }
    } catch (error) {
      // Corrupt or unreadable data: start fresh rather than crash on launch.
      debugPrint('Could not read saved progress: $error');
      _data = {};
    }
    _ensureDefaults();
    _invalidate();
  }

  void _ensureDefaults() {
    _data.putIfAbsent('totalXp', () => 0);
    _data.putIfAbsent('days', () => <String, dynamic>{});
    _data.putIfAbsent('favorites', () => <String>[]);
    _data.putIfAbsent('best', () => <String, dynamic>{});
    _data.putIfAbsent('settings', () => <String, dynamic>{});
  }

  void _invalidate() {
    _learnedCache = null;
    _favoriteCache = null;
  }

  Future<void> _save() async {
    try {
      await _store.setString(storageKey, jsonEncode(_data));
      lastSaveFailed = false;
    } catch (error) {
      lastSaveFailed = true;
      debugPrint('Could not save progress: $error');
    }
  }

  // ---------------------------------------------------------------- dates

  static String keyFor(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  String get todayKey => keyFor(DateTime.now());

  Map<String, dynamic> get _days =>
      Map<String, dynamic>.from(_data['days'] as Map);

  Map<String, dynamic> _entry(Map<String, dynamic> days, String key) {
    final raw = days[key];
    final entry = raw is Map
        ? Map<String, dynamic>.from(raw)
        : <String, dynamic>{};
    entry.putIfAbsent('minutes', () => 0);
    entry.putIfAbsent('xp', () => 0);
    entry.putIfAbsent('sessions', () => 0);
    entry.putIfAbsent('words', () => <String>[]);
    return entry;
  }

  int _int(Object? v) => (v as num?)?.toInt() ?? 0;

  // ------------------------------------------------------------- settings

  Map<String, dynamic> get _settings =>
      Map<String, dynamic>.from(_data['settings'] as Map);

  String get themeMode => (_settings['theme'] as String?) ?? 'dark';

  ThemeMode get themeModeValue {
    switch (themeMode) {
      case 'light':
        return ThemeMode.light;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.dark;
    }
  }

  int get goalMinutes {
    final goal = _int(_settings['goal']);
    return goal <= 0 ? 15 : min(goal, 120);
  }

  double get speechRate {
    final rate = (_settings['rate'] as num?)?.toDouble() ?? 0.42;
    return rate.clamp(0.2, 0.8).toDouble();
  }

  Future<void> setSetting(String key, Object value) async {
    final settings = _settings;
    settings[key] = value;
    _data['settings'] = settings;
    notifyListeners();
    await _save();
  }

  // ---------------------------------------------------------------- today

  Map<String, dynamic> get today => _entry(_days, todayKey);
  int get totalXp => _int(_data['totalXp']);
  int get todayMinutes => _int(today['minutes']);
  int get todaySessions => _int(today['sessions']);
  int get todayWords => (today['words'] as List).length;
  double get goalProgress =>
      (todayMinutes / goalMinutes).clamp(0.0, 1.0).toDouble();

  // ---------------------------------------------------------------- level

  int get level => totalXp ~/ 100 + 1;
  int get xpIntoLevel => totalXp % 100;
  double get levelProgress => xpIntoLevel / 100;

  String get levelTitle {
    if (level < 3) return 'Newcomer';
    if (level < 6) return 'Explorer';
    if (level < 10) return 'Regular';
    if (level < 15) return 'Pro';
    return 'Legend';
  }

  // --------------------------------------------------------------- streak

  bool _active(Object? entry) {
    if (entry is! Map) return false;
    return _int(entry['minutes']) > 0 || _int(entry['sessions']) > 0;
  }

  int get streak {
    final days = _days;
    final now = DateTime.now();
    var date = DateTime(now.year, now.month, now.day);
    if (!_active(days[keyFor(date)])) {
      date = DateTime(date.year, date.month, date.day - 1);
    }
    var count = 0;
    while (_active(days[keyFor(date)])) {
      count++;
      date = DateTime(date.year, date.month, date.day - 1);
    }
    return count;
  }

  /// Oldest first, ending today.
  List<DayStat> lastDays(int count) {
    final days = _days;
    final now = DateTime.now();
    return [
      for (var i = count - 1; i >= 0; i--)
        () {
          final date = DateTime(now.year, now.month, now.day - i);
          final entry = days[keyFor(date)];
          return DayStat(
            date,
            entry is Map ? _int(entry['minutes']) : 0,
            entry is Map ? _int(entry['xp']) : 0,
          );
        }(),
    ];
  }

  int get totalMinutes =>
      _days.values.fold<int>(0, (sum, e) => sum + _int((e as Map)['minutes']));
  int get totalSessions =>
      _days.values.fold<int>(0, (sum, e) => sum + _int((e as Map)['sessions']));

  // ---------------------------------------------------------------- words

  /// Every `language:word` key ever learned. Cached; treat as read-only.
  Set<String> get learnedKeys => _learnedCache ??= _computeLearned();

  Set<String> _computeLearned() {
    final keys = <String>{};
    for (final entry in _days.values) {
      final words = (entry as Map)['words'];
      if (words is List) keys.addAll(words.whereType<String>());
    }
    return keys;
  }

  bool isLearned(LearnLanguage language, Word word) =>
      learnedKeys.contains(language.keyOf(word));

  int learnedCount(LearnLanguage language) {
    final prefix = '${language.id}:';
    return learnedKeys.where((k) => k.startsWith(prefix)).length;
  }

  int get languagesStarted =>
      learnedKeys.map((k) => k.split(':').first).toSet().length;

  List<Word> learnedWords(LearnLanguage language) {
    final keys = learnedKeys;
    return language.words
        .where((w) => keys.contains(language.keyOf(w)))
        .toList();
  }

  List<Word> unlearnedWords(LearnLanguage language) {
    final keys = learnedKeys;
    return language.words
        .where((w) => !keys.contains(language.keyOf(w)))
        .toList();
  }

  // ------------------------------------------------------------ favourites

  Set<String> get _favoriteKeys => _favoriteCache ??=
      (_data['favorites'] as List).whereType<String>().toSet();

  bool isFavorite(LearnLanguage language, Word word) =>
      _favoriteKeys.contains(language.keyOf(word));

  List<Word> favoriteWords(LearnLanguage language) {
    final keys = _favoriteKeys;
    return language.words
        .where((w) => keys.contains(language.keyOf(w)))
        .toList();
  }

  Future<void> toggleFavorite(LearnLanguage language, Word word) async {
    final keys = {..._favoriteKeys};
    final key = language.keyOf(word);
    if (!keys.remove(key)) keys.add(key);
    _data['favorites'] = keys.toList();
    _favoriteCache = null;
    notifyListeners();
    await _save();
  }

  // ------------------------------------------------------------ best scores

  int best(String key) => _int((_data['best'] as Map)[key]);

  int bestWithPrefix(String prefix) {
    var result = 0;
    (_data['best'] as Map).forEach((key, value) {
      if ((key as String).startsWith(prefix)) result = max(result, _int(value));
    });
    return result;
  }

  /// Returns true when [value] beats the previous best.
  Future<bool> recordBest(String key, int value) async {
    if (value <= best(key)) return false;
    final map = Map<String, dynamic>.from(_data['best'] as Map);
    map[key] = value;
    _data['best'] = map;
    notifyListeners();
    await _save();
    return true;
  }

  // --------------------------------------------------------------- recording

  Future<void> record({
    int minutes = 0,
    int xp = 0,
    Iterable<String> words = const [],
    String? languageId,
    bool session = false,
  }) async {
    final days = _days;
    final day = _entry(days, todayKey);
    day['minutes'] = _int(day['minutes']) + minutes;
    day['xp'] = _int(day['xp']) + xp;
    if (session) day['sessions'] = _int(day['sessions']) + 1;
    final learned = List<String>.from(day['words'] as List);
    if (languageId != null) {
      for (final word in words) {
        final key = '$languageId:$word';
        if (!learned.contains(key)) learned.add(key);
      }
    }
    day['words'] = learned;
    days[todayKey] = day;
    _data['days'] = days;
    _data['totalXp'] = totalXp + xp;
    _learnedCache = null;
    notifyListeners();
    await _save();
  }

  /// Whole minutes since [start], never less than one (matches v1 behaviour).
  static int minutesSince(DateTime start) =>
      max(1, DateTime.now().difference(start).inMinutes);

  Future<void> resetProgress() async {
    final settings = _settings;
    _data = {'settings': settings};
    _ensureDefaults();
    _invalidate();
    notifyListeners();
    await _save();
  }
}
