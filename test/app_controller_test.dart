import 'package:bonjour_club/data/languages.dart';
import 'package:bonjour_club/data/storage/key_value_store.dart';
import 'package:bonjour_club/services/app_controller.dart';
import 'package:bonjour_club/services/speech_service.dart';
import 'package:flutter_test/flutter_test.dart';

AppController _controller(MemoryKeyValueStore store) =>
    AppController(store: store, speech: SpeechService());

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('starts with no profile on a fresh install', () async {
    final app = _controller(MemoryKeyValueStore());
    await app.init();
    expect(app.activeProfile, isNull);
    expect(app.profiles, isEmpty);
  });

  test('creating a profile activates it and it is remembered', () async {
    final store = MemoryKeyValueStore();
    final app = _controller(store);
    await app.init();
    await app.createProfile('Asha', '🦊');
    expect(app.activeProfile?.name, 'Asha');

    final reopened = _controller(store);
    await reopened.init();
    expect(reopened.activeProfile?.name, 'Asha');
  });

  test('each profile keeps its own progress and language', () async {
    final app = _controller(MemoryKeyValueStore());
    await app.init();
    final asha = await app.createProfile('Asha', '🦊');
    await app.setLanguage(languageById('gu')!);
    await app.progress.record(xp: 30);

    await app.createProfile('Ben', '🐼');
    expect(app.progress.totalXp, 0);
    expect(app.language, isNull);

    await app.selectProfile(asha);
    expect(app.progress.totalXp, 30);
    expect(app.language?.id, 'gu');
  });

  test('deleting a profile removes its data', () async {
    final store = MemoryKeyValueStore();
    final app = _controller(store);
    await app.init();
    final asha = await app.createProfile('Asha', '🦊');
    await app.progress.record(xp: 10);
    await app.deleteProfile(asha);
    expect(app.profiles, isEmpty);
    expect(app.activeProfile, isNull);
    expect(store.values.keys.where((k) => k.startsWith('bonjour_progress_v1_')), isEmpty);
  });

  test('progress saved by version 1 is adopted by a default profile', () async {
    final store = MemoryKeyValueStore({
      'bonjour_progress_v1': '{"totalXp": 120, "days": {}}',
      'bonjour_language': 'fr',
    });
    final app = _controller(store);
    await app.init();
    expect(app.activeProfile?.id, 'default');
    expect(app.progress.totalXp, 120);
    expect(app.language?.id, 'fr');
  });

  test('profile names are validated', () async {
    final app = _controller(MemoryKeyValueStore());
    await app.init();
    await app.createProfile('Asha', '🦊');
    expect(app.validateProfileName(''), isNotNull);
    expect(app.validateProfileName('   '), isNotNull);
    expect(app.validateProfileName('x' * 21), isNotNull);
    expect(app.validateProfileName('asha'), isNotNull); // duplicate, any case
    expect(app.validateProfileName('Ben'), isNull);
  });

  test('signing out returns to the profile picker state', () async {
    final app = _controller(MemoryKeyValueStore());
    await app.init();
    await app.createProfile('Asha', '🦊');
    await app.signOut();
    expect(app.activeProfile, isNull);
  });
}
