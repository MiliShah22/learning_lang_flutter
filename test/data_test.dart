import 'package:bonjour_club/data/languages.dart';
import 'package:bonjour_club/data/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('language ids are unique and lookups work', () {
    final ids = learningLanguages.map((l) => l.id).toSet();
    expect(ids.length, learningLanguages.length);
    expect(languageById('ko')?.name, 'Korean');
    expect(languageById('gu')?.nativeName, 'ગુજરાતી');
    expect(learningLanguages.length, 14);
    expect(languageById('nope'), isNull);
  });

  test('every language has the same concepts, all categorised', () {
    final reference = learningLanguages.first.words.length;
    for (final language in learningLanguages) {
      expect(language.words.length, reference, reason: language.name);
      for (final word in language.words) {
        expect(
          categoryOf(word).id,
          isNot('other'),
          reason: '${language.name}: ${word.english}',
        );
      }
      final meanings = language.words.map((w) => w.english).toSet();
      expect(meanings.length, language.words.length, reason: language.name);
    }
  });

  test('words are unique per language (no progress-key collisions)', () {
    for (final language in learningLanguages) {
      final targets = language.words.map((w) => w.target).toSet();
      expect(targets.length, language.words.length, reason: language.name);
    }
  });

  test('every category has words in every language', () {
    for (final language in learningLanguages) {
      for (final category in wordCategories) {
        expect(
          language.inCategory(category),
          isNotEmpty,
          reason: '${language.name}/${category.name}',
        );
      }
    }
  });
}
