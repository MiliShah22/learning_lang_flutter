import 'package:bonjour_club/app.dart';
import 'package:bonjour_club/core/navigation/not_found_screen.dart';
import 'package:bonjour_club/data/languages.dart';
import 'package:bonjour_club/data/storage/key_value_store.dart';
import 'package:bonjour_club/services/app_controller.dart';
import 'package:bonjour_club/services/speech_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fails the first [failures] reads, then behaves normally.
class _FlakyStore extends MemoryKeyValueStore {
  _FlakyStore(this.failures);
  int failures;

  @override
  Future<String?> getString(String key) async {
    if (failures > 0) {
      failures--;
      throw Exception('storage unavailable');
    }
    return super.getString(key);
  }
}

AppController _controller(MemoryKeyValueStore store) =>
    AppController(store: store, speech: SpeechService());

/// Store with one learner who already picked French.
MemoryKeyValueStore _seeded({String theme = 'dark'}) => MemoryKeyValueStore({
  'bonjour_profiles_v1': '[{"id":"p1","name":"Asha","emoji":"🦊"}]',
  'bonjour_active_profile': 'p1',
  'bonjour_language_p1': 'fr',
  'bonjour_progress_v1_p1': '{"settings": {"theme": "$theme"}}',
});

Future<void> _settle(WidgetTester tester) async {
  // Screens run looping decorative animations, so never wait for "settled".
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

ThemeMode _themeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows the profile picker for a new install', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(MemoryKeyValueStore())));
    await _settle(tester);
    expect(find.text('Add a new learner'), findsOneWidget);
  });

  testWidgets('goes straight to the app for a returning learner', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(_seeded())));
    await _settle(tester);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Library'), findsOneWidget);
  });

  testWidgets('start-up failure offers a retry that recovers', (tester) async {
    final app = _controller(_FlakyStore(1));
    await tester.pumpWidget(BonjourClubApp(app: app));
    await _settle(tester);
    expect(find.text('Try again'), findsOneWidget);

    await tester.tap(find.text('Try again'));
    await _settle(tester);
    expect(find.text('Try again'), findsNothing);
    expect(find.text('Add a new learner'), findsOneWidget);
  });

  testWidgets('the saved theme choice is applied at start', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(_seeded(theme: 'light'))));
    await _settle(tester);
    expect(_themeMode(tester), ThemeMode.light);
  });

  testWidgets('switching theme in Settings applies instantly and persists', (tester) async {
    final store = _seeded();
    final app = _controller(store);
    await tester.pumpWidget(BonjourClubApp(app: app));
    await _settle(tester);
    expect(_themeMode(tester), ThemeMode.dark);

    await tester.tap(find.text('Settings'));
    await _settle(tester);
    await tester.tap(find.text('Light'));
    await _settle(tester);
    expect(_themeMode(tester), ThemeMode.light);

    await tester.tap(find.text('Auto'));
    await _settle(tester);
    expect(_themeMode(tester), ThemeMode.system);
    expect(store.values['bonjour_progress_v1_p1'], contains('system'));
  });

  testWidgets('bottom navigation moves between tabs', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(_seeded())));
    await _settle(tester);

    await tester.tap(find.text('Library'));
    await _settle(tester);
    expect(find.textContaining('Search'), findsWidgets);

    await tester.tap(find.text('Progress'));
    await _settle(tester);
    expect(find.text('Your progress'), findsOneWidget);
  });

  testWidgets('Settings shows the app version and privacy info', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(_seeded())));
    await _settle(tester);
    await tester.tap(find.text('Settings'));
    await _settle(tester);
    await tester.scrollUntilVisible(
      find.text('Privacy & terms'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Version'), findsOneWidget);
    await tester.tap(find.text('Privacy & terms'));
    await _settle(tester);
    expect(find.textContaining('works fully offline'), findsOneWidget);
  });

  testWidgets('back from another tab returns to Home first', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(_seeded())));
    await _settle(tester);
    await tester.tap(find.text('Library'));
    await _settle(tester);

    await tester.binding.handlePopRoute();
    await _settle(tester);
    expect(find.text('Your progress'), findsNothing);
    expect(find.textContaining('Search'), findsNothing);
  });

  testWidgets('the new-learner form validates the name', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(MemoryKeyValueStore())));
    await _settle(tester);
    await tester.tap(find.text('Add a new learner'));
    await _settle(tester);

    await tester.tap(find.text('Create'));
    await _settle(tester);
    expect(find.text('Please enter a name'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'Asha');
    await tester.tap(find.text('Create'));
    await _settle(tester);
    expect(find.text('Please enter a name'), findsNothing);
    // New learner has no language yet, so the language picker is next.
    expect(find.text(languageById('fr')!.name), findsWidgets);
  });

  testWidgets('unknown routes show the not-found page', (tester) async {
    await tester.pumpWidget(BonjourClubApp(app: _controller(_seeded())));
    await _settle(tester);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).first);
    navigator.pushNamed('/does-not-exist');
    await _settle(tester);
    expect(find.byType(NotFoundScreen), findsOneWidget);
  });
}
