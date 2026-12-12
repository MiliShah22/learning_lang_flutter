import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/languages.dart';
import '../data/models.dart';
import '../data/storage/key_value_store.dart';
import 'progress_store.dart';
import 'speech_service.dart';

/// A learner on this device. Each profile has its own progress, favourites,
/// best scores, settings and chosen language.
class Profile {
  const Profile({required this.id, required this.name, required this.emoji});
  final String id;
  final String name;
  final String emoji;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'emoji': emoji};

  factory Profile.fromJson(Map<String, dynamic> json) => Profile(
    id: json['id'] as String,
    name: json['name'] as String,
    emoji: (json['emoji'] as String?) ?? '🙂',
  );
}

/// Holds the app-wide state that screens share: profiles, the active
/// profile's progress and language, and speech.
class AppController extends ChangeNotifier {
  AppController({required this.store, required this.speech})
    : progress = ProgressStore(store, _inactiveKey);

  final KeyValueStore store;
  final SpeechService speech;

  static const maxProfileNameLength = 20;
  static const _inactiveKey = '_inactive';
  static const _profilesKey = 'bonjour_profiles_v1';
  static const _activeKey = 'bonjour_active_profile';
  static const _legacyProgressKey = 'bonjour_progress_v1';
  static const _legacyLanguageKey = 'bonjour_language';

  /// Progress of the active profile (an empty placeholder when none).
  ProgressStore progress;
  List<Profile> _profiles = [];
  Profile? _active;
  LearnLanguage? _language;

  List<Profile> get profiles => List.unmodifiable(_profiles);
  Profile? get activeProfile => _active;
  LearnLanguage? get language => _language;

  // Profile "default" keeps the original v1 keys, so existing progress from
  // before profiles existed is adopted instead of lost.
  String _progressKey(String id) =>
      id == 'default' ? _legacyProgressKey : 'bonjour_progress_v1_$id';
  String _languageKey(String id) =>
      id == 'default' ? _legacyLanguageKey : 'bonjour_language_$id';

  /// Loads profiles and the last active learner. Throws if storage cannot be
  /// read at all, so the app can show an error with a retry button.
  Future<void> init() async {
    final raw = await store.getString(_profilesKey);
    _profiles = [];
    if (raw != null) {
      try {
        _profiles = [
          for (final item in jsonDecode(raw) as List)
            Profile.fromJson(Map<String, dynamic>.from(item as Map)),
        ];
      } catch (error) {
        debugPrint('Ignoring unreadable profile list: $error');
      }
    }
    if (_profiles.isEmpty) {
      final hasLegacy =
          await store.getString(_legacyProgressKey) != null ||
          await store.getString(_legacyLanguageKey) != null;
      if (hasLegacy) {
        _profiles = [
          const Profile(id: 'default', name: 'Learner', emoji: '🙂'),
        ];
        await _saveProfiles();
        await store.setString(_activeKey, 'default');
      }
    }
    final activeId = await store.getString(_activeKey);
    final match = _profiles.where((p) => p.id == activeId);
    if (match.isNotEmpty) {
      await _activate(match.first);
    } else if (_profiles.length == 1) {
      await _activate(_profiles.first);
    } else {
      notifyListeners();
    }
  }

  Future<void> _saveProfiles() => store.setString(
    _profilesKey,
    jsonEncode(_profiles.map((p) => p.toJson()).toList()),
  );

  Future<void> _activate(Profile? profile) async {
    _active = profile;
    if (profile == null) {
      progress = ProgressStore(store, _inactiveKey);
      _language = null;
      await store.remove(_activeKey);
    } else {
      final learnerProgress = ProgressStore(store, _progressKey(profile.id));
      await learnerProgress.load();
      progress = learnerProgress;
      _language = languageById(
        await store.getString(_languageKey(profile.id)),
      );
      speech.rate = learnerProgress.speechRate;
      await store.setString(_activeKey, profile.id);
    }
    notifyListeners();
  }

  Future<void> selectProfile(Profile profile) => _activate(profile);

  /// Leave the active profile (shows the profile picker).
  Future<void> signOut() => _activate(null);

  /// Returns an error message for an unusable learner name, or null if fine.
  String? validateProfileName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Please enter a name';
    if (name.length > maxProfileNameLength) {
      return 'Use $maxProfileNameLength characters or fewer';
    }
    final taken = _profiles.any(
      (p) => p.name.toLowerCase() == name.toLowerCase(),
    );
    if (taken) return 'Someone is already using that name';
    return null;
  }

  Future<Profile> createProfile(String name, String emoji) async {
    final profile = Profile(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Learner' : name.trim(),
      emoji: emoji,
    );
    _profiles = [..._profiles, profile];
    await _saveProfiles();
    await _activate(profile);
    return profile;
  }

  Future<void> deleteProfile(Profile profile) async {
    _profiles = _profiles.where((p) => p.id != profile.id).toList();
    await _saveProfiles();
    await store.remove(_progressKey(profile.id));
    await store.remove(_languageKey(profile.id));
    if (_active?.id == profile.id) {
      await _activate(null);
    } else {
      notifyListeners();
    }
  }

  Future<void> setLanguage(LearnLanguage language) async {
    final profile = _active;
    if (profile == null) return;
    _language = language;
    notifyListeners();
    await store.setString(_languageKey(profile.id), language.id);
  }
}
