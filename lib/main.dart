import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'data/storage/key_value_store.dart';
import 'services/app_controller.dart';
import 'services/speech_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final app = AppController(
    store: PreferencesKeyValueStore(),
    speech: SpeechService(),
  );
  runApp(BonjourClubApp(app: app));
}
