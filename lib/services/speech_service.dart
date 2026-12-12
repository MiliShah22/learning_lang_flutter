import 'package:flutter_tts/flutter_tts.dart';

import '../data/models.dart';

/// Thin wrapper around the device speech engine.
class SpeechService {
  final FlutterTts _tts = FlutterTts();

  /// 0.2 (slow) … 0.8 (fast). Updated from settings.
  double rate = 0.42;

  /// Set by the UI to surface messages, e.g. a missing voice pack.
  void Function(String message)? onNotice;

  final Set<String> _checkedLocales = {};

  Future<void> speak(Word word, LearnLanguage language) async {
    try {
      await _tts.stop();
      await _warnIfVoiceMissing(language);
      await _tts.setLanguage(language.locale);
      await _tts.setSpeechRate(rate);
      await _tts.setPitch(1.0);
      await _tts.speak(word.target);
    } catch (_) {
      // Text-to-speech depends on the voices installed on the device.
    }
  }

  /// Warns once per language per session when the device reports no voice.
  /// Speech is still attempted, since some engines fall back to a default.
  Future<void> _warnIfVoiceMissing(LearnLanguage language) async {
    if (!_checkedLocales.add(language.locale)) return;
    try {
      final available = await _tts.isLanguageAvailable(language.locale);
      if (available == false || available == 0) {
        onNotice?.call(
          'No ${language.name} voice found on this device. Install it in '
          'your system text-to-speech settings to hear pronunciation.',
        );
      }
    } catch (_) {
      // Not supported on this platform: assume it is fine.
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
