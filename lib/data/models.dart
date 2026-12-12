/// Core vocabulary models shared across the whole app.
class Word {
  const Word(this.target, this.english, this.guide);
  final String target;
  final String english;
  final String guide;
}

class LearnLanguage {
  const LearnLanguage({
    required this.id,
    required this.name,
    required this.nativeName,
    required this.flag,
    required this.locale,
    required this.greeting,
    required this.words,
  });

  final String id;
  final String name;
  final String nativeName;
  final String flag;
  final String locale;
  final String greeting;
  final List<Word> words;

  /// Key used to persist learned / favourite state for a word.
  String keyOf(Word word) => '$id:${word.target}';

  /// Copy of this language with [extra] words appended.
  LearnLanguage withExtraWords(List<Word> extra) => LearnLanguage(
    id: id,
    name: name,
    nativeName: nativeName,
    flag: flag,
    locale: locale,
    greeting: greeting,
    words: [...words, ...extra],
  );

  List<Word> inCategory(WordCategory category) =>
      words.where((w) => categoryOf(w).id == category.id).toList();
}

/// A topic grouping. Words are mapped by their English meaning, so every
/// language shares the same categories automatically.
class WordCategory {
  const WordCategory(this.id, this.name, this.emoji, this.meanings);
  final String id;
  final String name;
  final String emoji;
  final List<String> meanings;
}

const wordCategories = <WordCategory>[
  WordCategory('basics', 'Basics', '👋', [
    'hello',
    'thank you',
    'please',
    'goodbye',
  ]),
  WordCategory('food', 'Food & drink', '🍎', [
    'cheese',
    'apple',
    'water',
    'bread',
    'eat',
    'drink',
  ]),
  WordCategory('animals', 'Animals', '🐾', ['cat', 'dog', 'mouse']),
  WordCategory('nature', 'Sun & moon', '🌙', ['sun', 'moon']),
  WordCategory('colors', 'Colours', '🎨', [
    'red',
    'blue',
    'green',
    'yellow',
    'black',
    'white',
  ]),
  WordCategory('home', 'Home', '🏠', [
    'house',
    'door',
    'window',
    'chair',
    'table',
    'book',
  ]),
  WordCategory('places', 'Around town', '🏙️', [
    'city',
    'town',
    'road',
    'school',
    'car',
  ]),
  WordCategory('time', 'Time & work', '⏰', [
    'time',
    'day',
    'week',
    'year',
    'work',
    'money',
  ]),
  WordCategory('feelings', 'Feelings', '💜', [
    'love',
    'happy',
    'sad',
    'beautiful',
    'fast',
    'slow',
  ]),
  WordCategory('actions', 'Actions', '💬', ['sleep', 'speak', 'listen']),
  WordCategory('numbers', 'Numbers', '🔢', [
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
  ]),
  WordCategory('family', 'Family & people', '👨‍👩‍👧', [
    'mother',
    'father',
    'brother',
    'sister',
    'friend',
    'child',
    'man',
    'woman',
  ]),
  WordCategory('phrases', 'Handy phrases', '🗣️', [
    'yes',
    'no',
    'sorry',
    'excuse me',
    'good night',
    'how are you',
  ]),
];

const _otherCategory = WordCategory('other', 'More words', '✨', []);

WordCategory categoryOf(Word word) {
  for (final category in wordCategories) {
    if (category.meanings.contains(word.english)) return category;
  }
  return _otherCategory;
}
