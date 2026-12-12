# Bonjour Club — Flutter 3.1

A playful, mobile-first language-learning app with an "aurora glass" design (dark by default, light and auto available).

## Languages (14)
French, Spanish, German, Italian, Portuguese, Japanese, Hindi, **Gujarati**, **Korean, Mandarin, Arabic, Russian, Dutch, Turkish**.
Each has 70 words with pronunciation guides and its own text-to-speech locale, grouped into 13 topics (now including Numbers, Family & people and Handy phrases).

## Learner profiles
Several people can share one device. Each profile has its own progress, streak, favourites, best scores, settings and language. Switch or add learners in Settings → Learner profile. Progress from v1/v2.0 is adopted automatically as the first profile ("Learner"). Data stays on the device; cloud accounts would need a backend (e.g. Firebase) and are not included.

## App structure
Bottom navigation with four tabs:
- **Home** – level/XP hero, daily-goal ring, word of the day, expandable practice cards, topics, weekly chart.
- **Library** – search, filter by topic / favourites / learned, tap to hear, star words.
- **Progress** – level, streak, totals, weekly chart, per-topic mastery, 8 achievements.
- **Settings** – language, theme, daily goal (5–30 min), voice speed, reset progress.

## Practice cards (tap to expand)
- **Word cards**: Learn new · Review learned · Favourites · Surprise me (3D flip card).
- **Mini quiz**: Meaning · Reverse · Listening, 5 or 10 questions, best scores saved.
- **Match pairs**: Easy (4) · Medium (6) · Hard (8), accuracy tracked.
- **Mouse & cheese**: Chill · Classic · Turbo; swipe, arrow keys/WASD or buttons.

## Run
```bash
flutter pub get
flutter run
```
Run `flutter create .` first if `android/` or `ios/` are missing. Tests: `flutter test`.

## Notes
- Existing v1 progress (XP, streak, learned words) is kept — same storage key.
- Pronunciation uses the device speech engine; install language packs for best results.
- No new dependencies were added.


## 3.0 — audit & refactor
- Feature-based structure: `core/` (theme, navigation, constants), `data/` (models, languages, storage), `services/`, `shared/widgets/`, `features/<name>/presentation/`.
- Storage sits behind `KeyValueStore`; read/write failures are caught (corrupt data no longer crashes launch).
- Splash/boot screen with error + retry, unknown-route page, smooth page transitions, Android back goes to Home tab first.
- Settings: theme (Auto/Light/Dark, persisted, instant), About (version, privacy), confirmations for destructive actions.
- Profile names validated (required, unique, max 20). Flashcards/mouse game save progress when left early; double-tap guard.
- Fixed-height areas scale with the system text size. Missing text-to-speech voices now show a notice.
- Tests: `flutter test` (progress store, profiles/migration, boot/retry, theme switching, navigation).
- Not applicable: no network/API, so no pagination, pull-to-refresh or token handling; no notifications (would need a new dependency).

## 3.1 — motion
All animations are pure Flutter (no new packages) and switch off when the device's "reduce motion / remove animations" setting is on (`shared/widgets/motion.dart`).
- Slowly drifting aurora background; tab changes fade and rise; cards shrink slightly when pressed.
- Splash logo pops in and breathes; the streak badge pulses while you have a streak.
- Stats count up; progress rings and bars sweep; lists and cards stagger in.
- Quiz questions slide in, wrong answers shake, right answers pop; match tiles shake/pop; flashcards slide in per card.
- Confetti rains on every result screen.
