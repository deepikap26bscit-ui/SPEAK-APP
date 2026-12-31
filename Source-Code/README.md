# SPEAKORA

> **Learn pronounciation with organized practice resources.**

A modern, offline-first Android English learning and pronunciation app built with **Flutter**, **Material 3**, native Android **Text-to-Speech / Speech Recognition**, and local reminder notifications.

---

## Key Features

### Account & Navigation
- **Responsive Homepage:** Welcome greeting, animated acoustic waveform hero, quick search bar, *Word of the Day* highlight, quick navigation strip, learning category cards, mobile drawer / tablet `NavigationRail`, and compact phone-safe header.
- **Login & Registration:** Local offline authentication with email/password validation, password strength meter, confirm password check, *Remember Me*, and forgot-password reset flow.
  - **Demo Account:** `learner@speakora.app` / `Speakora123`
- **Profile & Logout:** Displays name, email, focus area, learning goal, 6-stat learning summary, **Edit Profile** sheet (email changes preserve login via stable `passwordSalt`), and working **Logout** redirect in Profile, Settings, and the drawer.

### Organized Learning Modules
- **A–Z English Alphabet:** All 26 letters with IPA, example words, phonetic guides, and native audio playback buttons.
- **Vocabulary Builder:** 20 curated words with meanings, pronunciation guides, examples, audio playback, learned tracking, and bookmarks.
- **Pronunciation Guide:** 20 commonly mispronounced English words with common mistakes to avoid, slow/normal/example audio, and saved state.
- **Word of the Day:** 31-day rotating offline dataset showing daily meaning, pronunciation, memory tip, audio buttons, and a 31-day archive.
- **Unified Search:** Real-time ranked search across Pronunciation words, Vocabulary, Daily Words, Alphabet letters, and Practice Guides.
- **Listening Practice:** 15 audio tracks with **Play**, **Pause**, **Replay**, speed presets (*Slow / Normal / Clear*, synced with global Speech Speed), auto-advance, and blind ear-training mode.
- **Speaking Practice:** 15 simple sentences using the device microphone (`SpeechRecognizer` on Android / `SpeechRecognition` on Web) with word-by-word accuracy scoring and a typed fallback when mic access is unavailable.
- **Basic English Grammar:** 12 structured lessons with simple explanations, rules, audio examples, and quick comprehension checks.
- **Daily-Use Sentences:** 20 practical phrases with meanings, pronunciation guides, IPA, natural replies, audio, and favourites.
- **Multiple-Choice Quiz (MCQ):** 16 questions (8 Vocabulary + 8 Pronunciation) with working A/B/C/D buttons, feedback explanations, and final score tracking.
- **Guided Beginner Activities:** 4 interactive drills — *Sentence Builder*, *Vowel/Consonant Sorter*, *Word Match*, and a *4-Step Starter Routine*.
- **Organized Resource Library:** 4 clickable learning pillars — **Vocabulary**, **Pronunciation**, **Grammar**, and **Speaking** — plus 18 curated phonetic guides across Vowels, Consonants, Word Stress, Intonation, Minimal Pairs, and Tongue Twisters, and custom resource creation.
- **Practice Studio:** Full-screen drill studio for every guide featuring visual cadence pacing, mouth & tongue positioning tips, word checklists, confidence self-check, and personal notes.
- **Interactive Practice Hub:** Minimal Pairs comparator, syllable Stress Quiz, Tongue Twister Pacer, and Saved guides tab.

### Favourites, Progress, Notifications & Settings
- **Saved Favourites:** Unified view of bookmarked Vocabulary, Pronunciation words, Word of the Day, Daily Sentences, and Practice Guides with *Undo* remove and *Clear All*.
- **Progress Dashboard:** Live completion counters across **163 learning units**, overall progress bar, quiz scoreboard (MCQ best, Stress Quiz best, Speaking mastery), recent quiz history, 7-day activity chart, category mastery bars, and full **Reset Practice Data** option.
- **Notifications & Reminders:**
  - **Daily Vocabulary Reminder** (previews today's *Word of the Day*), **Daily Learning Reminder**, and **Evening Streak Saver**.
  - Working Enable/Disable switches, **Time Pickers**, **Enable All / Pause All**, **Active Days** selector (`M–S`), **Send Test** previews, and a timestamped recent notifications log.
- **Settings (Sound, Notifications & Theme):**
  - **Sound & Audio:** Master mute/unmute, 4 voice accents (`en-US`, `en-GB`, `en-IN`, `en-AU`), Speech Speed (`0.6×–1.4×` + Slow/Normal/Fast presets), Voice Pitch (`0.75–1.35`), Auto-Play Examples preference, Touch Feedback toggle, **Test Voice**, and **Stop Audio** buttons.
  - **Notifications:** Direct switches for all 3 reminders, *Send Test Alert*, and link to full *Schedule & History*.
  - **Theme & Accessibility:** *System / Light / Dark* mode, 4 live accent palettes (**Indigo**, **Teal**, **Coral**, **Violet**), and **Larger Reading Text** (`1.12×` scaling).
  - **Account & Defaults:** Daily session goal (`1–10`), *Reset Settings to Default*, *Reset Practice Data*, and *Logout*.

---

## Tech Stack & Architecture

- **Framework:** Flutter (Dart SDK `^3.14.3`), `material_ui: ^1.14.0`, `shared_preferences: ^2.5.3`
- **No external runtime API keys required** — works fully offline with local persistence.
- **Native Platform Bridges (zero extra pub plugins):**
  - `com.example.speakora/tts` — Android `TextToSpeech` / Web `speechSynthesis` (honors mute, speed, pitch, accent locale)
  - `com.example.speakora/stt` — Android `SpeechRecognizer` / Web `SpeechRecognition`
  - `com.example.speakora/notifications` — Android `AlarmManager` + `ReminderReceiver` (`NotificationChannel("speakora_reminders")`) / Web `Notification` API

### Android Permissions
Declared in `android/app/src/main/AndroidManifest.xml`:
- `android.permission.RECORD_AUDIO` — optional, requested when using the Speaking Practice microphone.
- `android.permission.POST_NOTIFICATIONS` — optional, requested on Android 13+ when enabling reminders.
- `<queries>` entries for `TTS_SERVICE`, `RecognitionService`, and `PROCESS_TEXT` (Android 11+ package visibility).

---

## Prerequisites & Setup

1. Install the **Flutter SDK** (stable channel compatible with Dart `^3.14.3`).
2. Install **Java JDK 17** and **Android SDK** (via Android Studio or command-line tools).
3. Verify your environment:
   ```powershell
   flutter doctor
   ```
4. Move into the Flutter app directory:
   ```powershell
   cd greatest\Source-Code
   flutter pub get
   ```

---

## Run, Analyze & Test

Run all commands from inside `greatest\Source-Code\`:

```powershell
# Static analysis & automated widget/unit tests
flutter analyze
flutter test

# Run on a connected Android device or emulator
flutter run

# Run in Chrome (web preview)
flutter run -d chrome
```

---

## Build Android Release APK

### Option A: Cloud Build via GitHub Actions (No local SDKs needed)

If Flutter or Android Studio is not installed on your computer, push the workflow and `Source-Code/` to GitHub:

```powershell
cd greatest
git add .github/workflows/build-apk.yml Source-Code
git commit -m "Add GitHub Actions APK build workflow"
git push
```

Then open **GitHub → Actions → Build SPEAKORA Release APK**, select the latest run, and download the **`SPEAKORA-release-apk`** artifact containing `app-release.apk`.

### Option B: Local Build

From inside `greatest\Source-Code\`:

```powershell
flutter clean
flutter pub get
flutter build apk --release
```

The generated APK will be saved at:

```text
greatest\Source-Code\build\app\outputs\flutter-apk\app-release.apk
```

> **Signing note:** `android/app/build.gradle.kts` currently uses the default `debug` signing config so `flutter build apk --release` builds cleanly out of the box for local testing and installation. Before publishing to Google Play, generate a release keystore and configure a custom `signingConfigs.create("release")` block in `android/app/build.gradle.kts`.

> **Launcher icon config:** `pubspec.yaml` points `flutter_launcher_icons` to `web/icons/Icon-512.png`. To regenerate Android launcher icons after changing that image, run `dart run flutter_launcher_icons`.

---

## Platform Notes

- **Web notifications:** Browsers cannot fire scheduled background alarms while the tab is closed; reminder preferences and *Send Test* previews work while open.
- **Android reminders:** Daily reminders use `AlarmManager.setInexactRepeating` (`INTERVAL_DAY`). The *Active Days* selector is saved and displayed in the UI.
- **Data safety:** All progress, accounts (salted hashes), notes, favourites, and settings are stored locally via `shared_preferences`.

---

## Project Structure

```text
Source-Code/
├── android/
│   └── app/src/main/
│       ├── AndroidManifest.xml
│       └── kotlin/com/example/speakora/
│           ├── MainActivity.kt
│           └── ReminderReceiver.kt
├── lib/
│   ├── core/app_constants.dart
│   ├── data/                        # Offline datasets (11 files)
│   │   ├── alphabet_data.dart
│   │   ├── beginner_activities_data.dart
│   │   ├── daily_sentences_data.dart
│   │   ├── grammar_data.dart
│   │   ├── listening_data.dart
│   │   ├── mcq_quiz_data.dart
│   │   ├── practice_resources.dart
│   │   ├── pronunciation_words_data.dart
│   │   ├── speaking_sentences_data.dart
│   │   ├── vocabulary_data.dart
│   │   └── word_of_the_day_data.dart
│   ├── models/
│   │   ├── practice_resource.dart
│   │   ├── session_log.dart
│   │   └── user_account.dart
│   ├── providers/speakora_store.dart
│   ├── screens/                     # App screens (21 files)
│   │   ├── alphabet_screen.dart
│   │   ├── beginner_activities_screen.dart
│   │   ├── daily_sentences_screen.dart
│   │   ├── favourites_screen.dart
│   │   ├── grammar_screen.dart
│   │   ├── home_screen.dart
│   │   ├── library_screen.dart
│   │   ├── listening_practice_screen.dart
│   │   ├── login_screen.dart
│   │   ├── mcq_quiz_screen.dart
│   │   ├── notifications_screen.dart
│   │   ├── practice_hub_screen.dart
│   │   ├── practice_screen.dart
│   │   ├── progress_screen.dart
│   │   ├── pronunciation_words_screen.dart
│   │   ├── register_screen.dart
│   │   ├── search_screen.dart
│   │   ├── settings_screen.dart
│   │   ├── speaking_practice_screen.dart
│   │   ├── vocabulary_screen.dart
│   │   └── word_of_the_day_screen.dart
│   ├── services/
│   │   ├── notification_service.dart
│   │   ├── notifications_backend_io.dart
│   │   ├── notifications_backend_web.dart
│   │   ├── speech_recognition_service.dart
│   │   ├── speech_service.dart
│   │   ├── storage_service.dart
│   │   ├── stt_backend_io.dart
│   │   ├── stt_backend_web.dart
│   │   ├── tts_backend_io.dart
│   │   └── tts_backend_web.dart
│   ├── theme/app_theme.dart
│   ├── widgets/
│   │   ├── add_resource_sheet.dart
│   │   ├── auth_chrome.dart
│   │   ├── edit_profile_sheet.dart
│   │   ├── resource_card.dart
│   │   ├── speakora_logo.dart
│   │   └── waveform_painter.dart
│   ├── app.dart
│   └── main.dart
├── test/widget_test.dart
├── web/
├── pubspec.yaml
└── README.md
```

---

## Git Workflow

Always stage only `Source-Code` from inside `greatest\`:

```powershell
cd greatest
git add Source-Code
git commit -m "Update SPEAKORA"
git push
```
