# <img src="design/icon/notegym.svg" alt="" width="40" align="top"> NoteGym

An Android app for practicing **sight-reading** and **ear training** in short, Duolingo-style sessions. It's built with **Flutter and Firebase** as the final project of a mobile development class, with **all code written by AI** (Claude Code) under a phased plan. The interface is in English and Spanish.

## Screenshots

*These are the app's real screens, rendered at phone size by [a script](tool/screenshots/screenshots_test.dart) with an invented user and sample data, with fakes in place of Firebase and audio. They aren't captures from a phone, so there's no system status bar.*

### Accounts

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/login.png" alt="Log in screen with the NoteGym logo, email and password fields and a language switch" width="250"><br><sub><b>Log in</b>, with the language switch</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/register.png" alt="Registration form with display name, email, password and confirmation" width="250"><br><sub><b>Registration</b></sub></td>
  </tr>
</table>

### Home and progress

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/home.png" alt="Home with XP, a 5-day streak, the daily goal, the daily challenge and free practice" width="250"><br><sub><b>Home:</b> XP, streak, daily goal and challenge</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/lesson-path.png" alt="Lesson path with three completed lessons, Intervals in progress and Chords locked" width="250"><br><sub><b>Lesson path.</b> The switch at the bottom appears only in debug builds</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/home-es.png" alt="Home screen in Spanish" width="250"><br><sub><b>Home in Spanish</b></sub></td>
  </tr>
</table>

### Exercises

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/note-reading.png" alt="Note reading round with a note on the treble staff, a correct answer and the piano" width="250"><br><sub><b>Note reading:</b> timed, answered on the piano</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/intervals.png" alt="Interval question after a wrong answer, marking it and the right one" width="250"><br><sub><b>Intervals:</b> a wrong answer shows the right one</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/chords.png" alt="Chord quality question after a wrong answer" width="250"><br><sub><b>Chord quality</b></sub></td>
  </tr>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/results.png" alt="Round results with XP earned, accuracy and saved progress" width="250"><br><sub><b>Round results</b></sub></td>
  </tr>
</table>

### Melody practice

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/melody-list.png" alt="List of six pieces with composer, length and notation" width="250"><br><sub><b>Pieces</b></sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/melody.png" alt="Ode to Joy on a multi-note staff with the current note marked, above the piano" width="250"><br><sub><b>Playing a piece</b> note by note</sub></td>
  </tr>
</table>

### Friends and profile

<table>
  <tr>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/ranking.png" alt="Weekly ranking of four people and a friend code" width="250"><br><sub><b>Weekly ranking</b> and friend code</sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/profile.png" alt="Profile with account, progress, lessons and accuracy" width="250"><br><sub><b>Profile and stats</b></sub></td>
    <td align="center" valign="top" width="33%"><img src="docs/screenshots/weak-spots.png" alt="Weak spots, language, log out, delete account and credits" width="250"><br><sub><b>Weak spots</b> and account options</sub></td>
  </tr>
</table>

## Project status: version 1.0.0

*As of 2026-11-30.*

- **Features:** all those planned for the first version are built. The optional microphone mode (Phase 13) wasn't.
- **Automated checks:** `flutter analyze` reports no issues, 525 app tests pass, and 170 Firestore security rules tests pass on the local emulator.
- **Security review:** the [OWASP Mobile Top 10 audit](docs/SECURITY.md) and its code fixes are done, but **Phase 12 isn't closed**:

| Pending | Effect until it's done |
|---|---|
| Deploy the latest `firestore.rules` | The new block on invisible and text-direction characters in names is enforced by the app, but not yet by the server |
| Register the release key's fingerprints and restrict the Android API key | The key also accepts requests that don't come from the app. The security rules still apply to them |
| Check the signed release build on a phone | Not verified: sign-in, sync, and clearing the offline copy after deleting an account |
| Back up the release key | Losing it would prevent updating installed copies |

What was and wasn't checked on a real phone is described under [Testing](#testing).

## Assignment requirements

The assignment was a Flutter and Firebase app, 100% AI-coded. Evidence for each item is in [Requirements](docs/REQUIREMENTS.md).

| Requirement | How NoteGym meets it |
|---|---|
| Firebase | Firebase Authentication and Cloud Firestore |
| Email and password authentication | Registration, log in, log out, password reset, saved session and account deletion |
| Firestore in real time | Home follows the user's progress through a live listener. The weekly ranking listens to your profile, your friendships and each friend's weekly XP, so it updates without refreshing |
| At least 3 working screens (Login, Registration, main feature) | Login, Registration and three exercises, plus Home, melody practice, results, ranking, profile and more |
| 100% AI | The [AI log](docs/AI_LOG.md) records the prompts, results and corrections; the Git history has the code, mostly one commit per phase |

| Professor's recommendation | How it was followed |
|---|---|
| Don't build it in a single prompt | One prompt per phase or step |
| Constrain the AI | Standing rules in [CLAUDE.md](CLAUDE.md); phase plans state what the AI may and must not touch |
| Phased plan | [Development plan](docs/DEVELOPMENT_PLAN.md), with a prompt, acceptance checks and status for each phase |
| Review against OWASP at the end | [Security review](docs/SECURITY.md) with evidence, nine findings and accepted risks (pending items above) |
| No Docker, no MVPs | No Docker. Loading, error, empty and offline states where they apply, plus an accessibility pass |

The opening prompt required by the assignment started Phase 1 and is quoted in the [AI log](docs/AI_LOG.md).

## Features

### Exercises

| Exercise | What you do | Content |
|---|---|---|
| **Note reading** | Read a note on the staff and tap its piano key, in 60-second rounds | Three lessons: treble clef (C4–A5), bass clef (E2–C4), and sharps and flats |
| **Intervals** | Hear two notes and name the interval; 10 questions | Ascending intervals from a minor 2nd to an octave, in three difficulty levels |
| **Chords** | Hear a chord and name its quality; 10 questions | Major, minor, diminished and augmented |

Each exercise gives immediate feedback with the correct answer and ends with a results screen showing score, accuracy and XP. Ear exercises can replay the sound.

### Progress

- **Lesson path:** Treble clef → Bass clef → Accidentals → Intervals → Chords. Completing a lesson takes 3 rounds with at least 80% accuracy and 10 or more answers, and unlocks the next one.
- **XP, daily streak and a 50 XP daily goal.**
- **Daily challenge:** 20 notes in 60 seconds, generated from the date, using the reading lessons you've unlocked. It gives a bonus once a day.
- **Statistics:** accuracy per exercise and a list of weak spots, with the most frequent confusion for intervals and chords.
- **Offline:** a finished round shows its results without waiting for the server, and syncs when the connection returns.

### Melody practice

A free mode, always unlocked: read a short piece on a multi-note staff, play it note by note, or press **Listen** to hear it with its rhythm. Rhythm isn't graded and nothing is saved.

It includes four public domain themes (*Ode to Joy*, Grieg's *Morning Mood* and *In the Hall of the Mountain King*, and Petzold's *Minuet in G*) and two originals composed by AI. These are simplified versions typed by the AI and **not compared with a score**; see [Melodies](docs/MELODIES.md).

### Friends and ranking

Each user has a friend code. Entering someone's code sends a request that only they can accept. The ranking compares this week's XP among you and your accepted friends, live. There is no public user search.

### Also

- English and Spanish, including note names (C D E / Do Re Mi), switchable on Login and in Profile
- A multi-touch on-screen piano with recorded piano sounds
- Screen reader labels, large text support, reduced motion and haptics. Note reading is visual, so it can't be answered with a screen reader alone
- Account deletion with password confirmation, which removes the user's data

## Trying the app

You need Flutter 3.50.1, the Android SDK and an Android phone or emulator (development used a physical phone).

```bash
git clone https://github.com/FerGem33/notegym.git
cd notegym
flutter pub get
flutter devices
flutter run -d <device-id>
```

The repository includes the app's Firebase configuration, so this debug build connects to the project's real Firebase backend. No release key is needed.

A suggested tour:

1. **Register** with an email, a display name and a password of at least 8 characters with a lowercase letter and a number.
2. On **Learn** (Home), play a **Treble clef** round. After the results, go back and see XP, streak and daily goal updated.
3. To open locked lessons without completing the earlier ones, use the **unlock-all switch** on Home. It exists only in debug builds. Rounds played this way are saved normally.
4. Try an **interval** and a **chord** round with the volume up, then a piece under **Free practice**.
5. **Real-time ranking:** with a second account, ideally on a second device, enter one account's friend code in the other's **Ranking** tab, accept the request, and play a round. The XP changes on the other account without refreshing.
6. In **Profile**, check the statistics and switch the language.

## How it's built

| Area | Technology |
|---|---|
| App | Flutter 3.50.1, Dart 3.14.0, `material_ui` |
| State and navigation | Riverpod, go_router |
| Backend | Firebase Authentication, Cloud Firestore (`firebase_core`, `firebase_auth`, `cloud_firestore`) |
| Audio | `flutter_soloud`, with bundled WAV piano samples |
| Music notation | `CustomPainter` with the Bravura music font |
| Languages and settings | `gen-l10n` with ARB files, `shared_preferences` (language only) |

Platform: Android only.

The code is organized by feature, in layers: `presentation → domain ← data`. Screens don't query Firebase directly; they go through Riverpod providers and repositories. Music theory and game rules are plain Dart, so they can be unit tested.

```
lib/
  app/        app widget, theme, router, navigation
  core/       music theory, audio, shared widgets (staff, piano), settings
  features/   auth, home, note_reading, intervals, chords, melody,
              progress, profile, friends
  l10n/       English and Spanish text
test/               app tests
firebase-tests/     security rules tests (Node)
firestore.rules     server-side access rules
tool/               scripts for the icon, piano samples and README screenshots
```

Details are in [Architecture](docs/ARCHITECTURE.md).

### Data and security

| Firestore path | Holds | Who can read it |
|---|---|---|
| `users/{uid}` and its `skillStats` | Progress and statistics | The owner |
| `publicProfiles/{uid}` | Name, friend code, weekly XP | The owner and accepted friends |
| `friendCodes/{code}` | Code lookup | Signed-in users, one code at a time; no listing |
| `friendships/{pairId}` | Requests and friendships | Its two members |

[`firestore.rules`](firestore.rules) denies everything it doesn't explicitly allow and validates fields, types and limits. The email stays in Firebase Authentication and isn't copied to Firestore. See the [data model](docs/DATA_MODEL.md).

**Main known limitation:** XP, streaks, lesson locks and the daily bonus are calculated on the phone, so a modified app could fake them. The rules limit each write, but preventing this needs server code, which the project doesn't have. Other limits are listed in the [data model](docs/DATA_MODEL.md#known-limits) and the [accepted risks](docs/SECURITY.md#accepted-risks).

## Testing

```bash
flutter analyze
flutter test
```

On Linux, `flutter test` also needs a C++ toolchain for the audio library (Fedora: `sudo dnf install clang llvm lld`).

The security rules tests run on the local Firebase emulator, never against the real project. They need Java, Node and the Firebase CLI:

```bash
cd firebase-tests
npm install
npm test
```

- **App tests:** music theory, scoring, streaks and dates, unlocks, validation, exercise screens, navigation, both languages, large text and accessibility checks (these don't cover the piano or note reading). They use fakes in place of Firebase and the audio engine.
- **Rules tests:** allowed and denied access for owners, friends, strangers and signed-out users.
- **On a phone:** checks used debug builds, mainly by the project owner, with some screens also checked by the AI. Several later checks were reported only as a general approval, with no result per item, including the two-account ranking, TalkBack and melody practice. The signed release build hasn't been checked. The [development plan](docs/DEVELOPMENT_PLAN.md) and [AI log](docs/AI_LOG.md) say, phase by phase, what was observed, reported or not tested.

## Maintainer notes

### README screenshots

After changing the interface, regenerate the images in `docs/screenshots/` and check them:

```bash
flutter test tool/screenshots/screenshots_test.dart
```

### Release build

Releases are signed with a private key that isn't in the repository, so release builds stop without it. `android/key.properties` (ignored by Git) points to it:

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

### Firebase

- Project: `finalproject-c2ca1`, with one registered Android app (`fernando.lopez.final_proyect`).
- `lib/firebase_options.dart` and `android/app/google-services.json` identify the app; they aren't server secrets. Data access is controlled by security rules.
- It needs a `(default)` Firestore database and Email/Password sign-in, with a password policy matching the app's and email enumeration protection on.
- Deploy rules only after reviewing and testing them: `firebase deploy --only firestore:rules --project finalproject-c2ca1`.
- To use another Firebase project, run `flutterfire configure` (FlutterFire CLI).

Never commit service account keys, signing keys or `key.properties`.

The localization code in `lib/l10n/` is generated from the ARB files by `flutter pub get` or `flutter gen-l10n`.

## Documentation

| Document | What it covers |
|---|---|
| [Requirements](docs/REQUIREMENTS.md) | Assignment and evidence for each requirement |
| [Product](docs/PRODUCT.md) | Features, screens, game rules, scope |
| [Design](docs/DESIGN.md) | Colors, type, components, languages, accessibility |
| [Architecture](docs/ARCHITECTURE.md) | Code structure and technical decisions |
| [Data model](docs/DATA_MODEL.md) | Firestore collections, access rules, known limits |
| [Security](docs/SECURITY.md) | OWASP Mobile Top 10 checklist and findings |
| [Melodies](docs/MELODIES.md) | Origin of each bundled piece |
| [Development plan](docs/DEVELOPMENT_PLAN.md) | Phases, prompts, acceptance checks, status |
| [AI log](docs/AI_LOG.md) | Prompts used and what each produced |
| [AI rules](CLAUDE.md) | Standing limits for the AI |

## Credits

- [Inter](https://github.com/rsms/inter) font, SIL OFL 1.1 ([license](assets/fonts/Inter-LICENSE.txt))
- [Bravura](https://github.com/steinbergmedia/bravura) music font © Steinberg Media Technologies GmbH, SIL OFL 1.1 ([license](assets/fonts/Bravura-LICENSE.txt))
- Piano sounds: [Salamander Grand Piano V3](https://github.com/sfzinstruments/SalamanderGrandPiano) by Alexander Holm, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/), modified ([details](assets/audio/piano/CREDITS.md))
- [flutter_soloud](https://pub.dev/packages/flutter_soloud) / SoLoud audio engine
