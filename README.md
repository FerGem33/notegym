# <img src="design/icon/notegym.svg" alt="" width="40" align="top"> NoteGym

A Duolingo-style app for practicing **sight-reading** and **ear training**, built with Flutter and Firebase. Final project for a mobile development class, 100% AI-coded.

> **Status (2026-11-30):** Phases 1–3 done: the app has email/password accounts, creates Firestore profiles and is protected by deployed security rules. Phase 4 (staff and piano, in a debug-only demo) is done. Phase 5 (piano audio) is done. Phase 6 (timed note reading with XP and saved progress) is done. Phase 7 (interval ear training) is done. Phase 8 (chord quality ear training) is done. Phase 9 (Home with the lesson path and daily challenge) is done. Phase 10 (profile and stats, friends, live weekly ranking and account deletion) is done. Phase 11 (final name, icon, splash, motion, haptics and accessibility) is done. Step 1 of Phase 11B (free melody practice with one piece) is done. Step 2 (a catalog of six pieces) is done. Phase 12 (OWASP review) is in progress: the audit and fixes are done; manual Firebase steps, the rules deployment and the phone check are left. See the [development plan](docs/DEVELOPMENT_PLAN.md) for progress.

## Planned features

- Note reading on a treble or bass staff, answered on an on-screen piano
- Interval and chord-quality ear training
- Free melody practice: read, hear and play short pieces, public domain and original
- Lesson path, XP, daily streak and daily challenge
- Friends and a real-time weekly leaderboard
- English and Spanish

![Design mockup of style A](design/concepts/A-clef.png)

*A design drawing, not a screenshot. "Clef" is only the mockup label; the app is NoteGym.*

## Credits

- [Inter](https://github.com/rsms/inter) font, SIL OFL 1.1 ([license](assets/fonts/Inter-LICENSE.txt))
- [Bravura](https://github.com/steinbergmedia/bravura) music font © Steinberg Media Technologies GmbH, SIL OFL 1.1 ([license](assets/fonts/Bravura-LICENSE.txt))

- Piano sounds: [Salamander Grand Piano V3](https://github.com/sfzinstruments/SalamanderGrandPiano) by Alexander Holm, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), modified ([details](assets/audio/piano/CREDITS.md))
- [flutter_soloud](https://pub.dev/packages/flutter_soloud) / SoLoud audio engine

## Stack

| Area | In the project now | Planned |
|---|---|---|
| App | Flutter 3.50.1, Dart 3.14.0, `material_ui`, Riverpod, go_router, `gen-l10n`, `shared_preferences` | |
| Backend | `firebase_core` 5.2.0, `firebase_auth` 7.1.0, `cloud_firestore` 7.2.0 | |
| Audio | `flutter_soloud` 5.4.0 | |

Platform: Android only.

## Setup

Requirements: Flutter 3.50.1 (the version in use), the Android SDK, and an Android phone or emulator. On Linux, `flutter test` also needs a C++ toolchain for the audio library (Fedora: `sudo dnf install clang llvm lld`). The Firebase CLI is needed to deploy rules and run the emulator.

```bash
flutter pub get
flutter devices
flutter run -d <device-id>
```

Checks:

```bash
flutter analyze
flutter test
```

Security rules tests run against the local Firebase emulator, never the real project. They need Java, Node and the Firebase CLI:

```bash
cd firebase-tests
npm install
npm test
```

### Release build

Releases need a private key. `android/key.properties` (ignored by Git) points to it:

```properties
storeFile=/absolute/path/to/notegym-release.jks
storePassword=…
keyAlias=notegym
keyPassword=…
```

To create a new key: `keytool -genkeypair -v -keystore <path> -storetype PKCS12 -alias notegym -keyalg RSA -keysize 4096 -validity 10000`. Back up the key and passwords: without them, an installed app can't be updated.

```bash
flutter build apk --release --obfuscate --split-debug-info=build/symbols
```

Copy `build/symbols/` and `build/app/outputs/mapping/release/mapping.txt` somewhere private and durable; `flutter clean` deletes them.

The localization code in `lib/l10n/` is generated from the ARB files by `flutter pub get` or `flutter gen-l10n`.

### Firebase

- Project: `finalproject-c2ca1`, with one registered Android app (`fernando.lopez.final_proyect`).
- Configuration is in `lib/firebase_options.dart` and `android/app/google-services.json`. These identify the app; they are not server secrets. Access is protected by security rules.
- A `(default)` Firestore database exists. Email/Password sign-in must be enabled, with a password policy matching the app's (8+ characters, a lowercase letter and a number) and email enumeration protection on. Firestore rules are in `firestore.rules`. Deploy them only after reviewing and testing them: `firebase deploy --only firestore:rules --project finalproject-c2ca1`.
- To use another Firebase project, install the FlutterFire CLI and run `flutterfire configure`.

Never commit service account keys, signing keys or `key.properties`.

## Documentation

| Document | What it covers |
|---|---|
| [Requirements](docs/REQUIREMENTS.md) | Assignment and how each requirement will be met |
| [Product](docs/PRODUCT.md) | Features, screens, game rules, scope |
| [Design](docs/DESIGN.md) | Colors, type, components, languages, accessibility |
| [Architecture](docs/ARCHITECTURE.md) | Code structure and technical decisions |
| [Melodies](docs/MELODIES.md) | Origin of each bundled piece |
| [Data model](docs/DATA_MODEL.md) | Firestore collections and access rules |
| [Security](docs/SECURITY.md) | OWASP Mobile Top 10 checklist and findings |
| [Development plan](docs/DEVELOPMENT_PLAN.md) | Phases, prompts, acceptance checks, schedule |
| [AI log](docs/AI_LOG.md) | Prompts used and what each produced |
| [AI rules](CLAUDE.md) | Standing limits for the AI |
