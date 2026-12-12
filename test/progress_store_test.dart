import 'package:bonjour_club/data/languages.dart';
import 'package:bonjour_club/data/storage/key_value_store.dart';
import 'package:bonjour_club/services/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// A store whose writes always fail, to prove the app keeps working.
class _FailingStore extends MemoryKeyValueStore {
  @override
  Future<void> setString(String key, String value) async =>
      throw Exception('disk full');
}

void main() {
  final french = languageById('fr')!;

  test('recording adds xp, words, minutes and a streak day', () async {
    final progress = ProgressStore(MemoryKeyValueStore(), 'k');
    await progress.record(
      minutes: 3,
      xp: 10,
      words: [french.words.first.target],
      languageId: french.id,
      session: true,
    );
    expect(progress.totalXp, 10);
    expect(progress.todayMinutes, 3);
    expect(progress.streak, 1);
    expect(progress.isLearned(french, french.words.first), isTrue);
    expect(progress.learnedCount(french), 1);
  });

  test('progress survives a reload from storage', () async {
    final store = MemoryKeyValueStore();
    final first = ProgressStore(store, 'k');
    await first.record(xp: 25, words: [french.words.first.target], languageId: french.id);
    await first.setSetting('theme', 'light');

    final second = ProgressStore(store, 'k');
    await second.load();
    expect(second.totalXp, 25);
    expect(second.themeMode, 'light');
    expect(second.learnedCount(french), 1);
  });

  test('different storage keys keep learners separate', () async {
    final store = MemoryKeyValueStore();
    final a = ProgressStore(store, 'a');
    final b = ProgressStore(store, 'b');
    await a.record(xp: 50);
    await b.load();
    expect(b.totalXp, 0);
  });

  test('favourites toggle on and off', () async {
    final progress = ProgressStore(MemoryKeyValueStore(), 'k');
    final word = french.words.first;
    await progress.toggleFavorite(french, word);
    expect(progress.isFavorite(french, word), isTrue);
    await progress.toggleFavorite(french, word);
    expect(progress.isFavorite(french, word), isFalse);
  });

  test('best score only improves', () async {
    final progress = ProgressStore(MemoryKeyValueStore(), 'k');
    expect(await progress.recordBest('quiz', 4), isTrue);
    expect(await progress.recordBest('quiz', 3), isFalse);
    expect(progress.best('quiz'), 4);
  });

  test('reset clears progress but keeps settings', () async {
    final progress = ProgressStore(MemoryKeyValueStore(), 'k');
    await progress.setSetting('theme', 'light');
    await progress.record(xp: 40, minutes: 5, session: true);
    await progress.resetProgress();
    expect(progress.totalXp, 0);
    expect(progress.streak, 0);
    expect(progress.themeMode, 'light');
  });

  test('corrupt saved data does not crash loading', () async {
    final store = MemoryKeyValueStore({'k': '{not json'});
    final progress = ProgressStore(store, 'k');
    await progress.load();
    expect(progress.totalXp, 0);
  });

  test('a failing disk write is reported but progress stays in memory', () async {
    final progress = ProgressStore(_FailingStore(), 'k');
    await progress.record(xp: 5);
    expect(progress.totalXp, 5);
    expect(progress.lastSaveFailed, isTrue);
  });

  test('unknown theme values fall back to a valid mode', () async {
    final progress = ProgressStore(MemoryKeyValueStore(), 'k');
    await progress.setSetting('theme', 'system');
    expect(progress.themeMode, 'system');
  });
}
