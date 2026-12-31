# SPEAKORA

> **Learn pronounciation with organized practice resources.**

A modern, offline-first Android pronunciation learning app built with Flutter and Material 3.

## Highlights

- **Home Dashboard:** Branded hero card with animated acoustic waveform, daily goal progress ring, streak/mastery/saved momentum counters, quick mode launchers, horizontal track explorer, and a rotating *Daily Focus* card.
- **Organized Resource Library:** 18 curated pronunciation guides across **Vowels**, **Consonants**, **Word Stress**, **Intonation**, **Minimal Pairs**, and **Tongue Twisters** — with live search, category/level/saved filters, sorting, and custom resource creation.
- **Practice Studio:** Full-screen drill studio for every resource featuring a guided visual cadence pacer (*Slow / Natural / Brisk*), mouth & tongue positioning guide, interactive word drill checklists, spotlightable sentences, confidence self-check, and personal notes.
- **Interactive Practice Hub:** Side-by-side **Minimal Pairs** comparison board, interactive syllable **Stress Quiz** with best-score tracking, visual **Tongue Twister Pacer** teleprompter, and **Saved** drills tab.
- **Progress & Personalization:** Mastery level & XP progression, 7-day activity bar chart, category mastery breakdown, recent session log, *System / Light / Dark* theme switcher, adjustable daily goal, and local persistence via `shared_preferences`.

## Run & Build

Run all Flutter commands from inside `Source-Code/`:

```powershell
flutter pub get
flutter analyze
flutter test
flutter run                     # Android device or emulator
flutter run -d chrome           # Web preview
flutter build apk --release     # Release Android APK
```

## Project Structure

```text
Source-Code/
├── lib/
│   ├── core/app_constants.dart
│   ├── data/practice_resources.dart
│   ├── models/
│   │   ├── practice_resource.dart
│   │   └── session_log.dart
│   ├── providers/speakora_store.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── library_screen.dart
│   │   ├── practice_hub_screen.dart
│   │   ├── practice_screen.dart
│   │   └── progress_screen.dart
│   ├── services/storage_service.dart
│   ├── theme/app_theme.dart
│   ├── widgets/
│   │   ├── add_resource_sheet.dart
│   │   ├── resource_card.dart
│   │   ├── speakora_logo.dart
│   │   └── waveform_painter.dart
│   ├── app.dart
│   └── main.dart
├── test/widget_test.dart
├── android/
├── web/
└── pubspec.yaml
```
