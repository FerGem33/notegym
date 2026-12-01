# Architecture

> This describes the **planned** structure. So far: `app/`, `core/music/` (pitches, clefs, intervals and chords), `core/settings/`, `core/widgets/`, `l10n/`, `core/domain/` and `core/data/` (data errors), a complete `features/auth/`, the `data/` and `domain/` of `features/profile/` and `features/progress/`, `firestore.rules`, `firebase-tests/`, the three exercises, Home with the lesson path and daily challenge, and the friends and profile features. `core/audio/` holds the audio engine.

## Folders

```
lib/
  main.dart            Firebase initialization and app start
  firebase_options.dart
  app/                 app widget, theme, router, navigation shell
  core/
    settings/          language choice (Riverpod + shared_preferences)
    music/             pitches, intervals, chords (pure Dart)
    audio/             audio engine
    widgets/           shared widgets, including staff and piano
  features/
    auth/  home/  note_reading/  intervals/  chords/
    profile/  friends/  progress/
      data/            Firebase access (repositories)
      domain/          models and rules
      presentation/    screens, widgets, controllers
  l10n/                app_en.arb, app_es.arb
assets/                fonts, piano samples, license files
firestore.rules
firebase-tests/        security rules tests (Node)
test/                  mirrors lib/
```

Create a folder only when a phase needs it.

## Layers

`presentation → domain ← data`

- Screens never call Firebase directly. They use Riverpod providers, which use repositories.
- `core/music` and domain rules don't import Flutter widgets or Firebase, so they can be unit tested.
- Pass the clock and random generator in, so streak, week and exercise tests are repeatable.

## Decisions

| Topic | Choice | Reason |
|---|---|---|
| UI library | `material_ui` | Already used by the project. Don't mix in `package:flutter/material.dart`. |
| State | Riverpod | Handles Firestore streams and their loading and error states well |
| Navigation | go_router | Central routes and a redirect based on sign-in state |
| Localization | `gen-l10n` with ARB files | Flutter's own tool, type-safe |
| Audio | `flutter_soloud`, WAV samples, built without the Xiph codecs | Low-latency, overlapping playback; see [Audio](#audio) |
| Staff | `CustomPainter` | Full control; no notation library needed |
| Piano | Custom widget tracking raw pointers | Reliable multi-touch |
| Local settings | `shared_preferences` | Language only; nothing sensitive |
| Server code | None (no Cloud Functions) | Keeps the project simple. See the [data model's limits](DATA_MODEL.md#known-limits). |

Added in Phase 1: `flutter_riverpod` 3.5.0, `go_router` 18.1.4 (built on `material_ui`), `shared_preferences` 2.5.6, `intl` 0.20.3 and `flutter_localizations`. `cupertino_icons` was removed because nothing used it.

Phase 2 added `firebase_auth` 7.1.0, Phase 3 `cloud_firestore` 7.2.0 and Phase 5 `flutter_soloud` 5.4.0. Dependency resolution and builds are verified when each is added.

**Localization with `material_ui`:** pass `AppLocalizations.delegate` plus `material_ui`'s `GlobalMaterialLocalizations.delegates` to the app. Don't use the generated `AppLocalizations.localizationsDelegates`; it targets the Material library inside Flutter, so Material strings would stay in English. The generated files in `lib/l10n/` are rebuilt from the ARB files; don't edit them.

## Routing

Paths are constants in `lib/app/routes.dart`. The three tabs use a `StatefulShellRoute`; exercises and results open above it, full screen. The app starts on a splash route, and `authRedirect` (`features/auth/presentation/auth_redirect.dart`) moves it according to the session. The router re-runs it on changes without being rebuilt.

**Sessions:** `sessionProvider` streams `AuthRepository.watchUser()`. Firebase signs in as soon as an account is created, before the display name is saved, so `registrationInProgressProvider` holds the redirect until registration finishes. Tests replace the repository with `test/helpers/fake_auth_repository.dart`.

Signed-out users can reach only Login and Registration. Signed-in users are redirected away from them. While the session loads, show a splash view so Login doesn't flash. Redirects are for navigation; **security rules** are what protect data.

## Data

- `domain/` holds models, repository interfaces and rules with no Firebase imports; `data/` maps them to documents. The rules for what to create or repair are in `ensure_profile.dart`, tested with an in-memory transaction.
- `profileSyncProvider` (watched by the app widget) creates or repairs the profile. No screen shows Firestore data yet.
- `firebase-tests/fixtures/new_profile.json` is a shared contract: a Dart test checks the app writes exactly those documents, and the emulator tests write them through the rules. Change the mappers, rules and fixture together.

## Errors and offline

- Repositories turn Firebase exceptions into a small set of app errors; the UI shows localized messages, never raw exception text.
- Asynchronous screens handle loading, data, empty and error, with retry where useful.
- Progress writes use batches with `FieldValue.increment`, not transactions, so they can queue while offline. (Profile creation is the exception: it uses a transaction on purpose.) The UI must not wait for server confirmation to show results.
- If the rules reject a queued write, handle the error and let the listener restore the server's values.

## Staff and piano

- `core/music/` is pure Dart. A `Pitch` is a written note (C♯4 and D♭4 differ); compare `midi` to ask whether two use the same key. `Pitch.code` (`Fs4`, `Bb2`) is the form used in reading skill IDs. `Clef` counts staff positions in steps from the bottom line.
- Geometry is separate from drawing and testable: `StaffLayout` and `PianoLayout`. `StaffPainter` places Bravura glyphs by their baseline, with sizes in staff spaces (SMuFL: one em is four spaces).
- `PianoKeyboard` reports `onKeyDown` and `onKeyUp` (black keys as sharps), tracks raw pointers and must not sit inside a scrollable. A screen reader tap sends both at once; the audio's minimum note length keeps it audible. Keys held when the widget is removed send no `onKeyUp`, so audio also stops on leaving.
- **Note reading (Phase 6):** the piano stays on one octave and any octave is accepted ([Product](PRODUCT.md)), so check answers with `midi % 12`, which also covers sharps, flats and spellings such as C♭. Skill IDs still use the written pitch. The sound to play comes from the written note's octave, not from `Pitch` as reported by the piano, so the audio engine must take the pitch to play as its own input.

## Exercises and progress

- `features/progress/` is shared by every exercise. An exercise builds a `CompletedRound` (its unit and one `SkillAnswer` per question) and calls `lastRoundProvider.notifier.finish(round, replayPath: …)`, then opens `Routes.results`. Scoring, XP, streak, dates, unit progress, skill stats, saving, retry and the results screen come with that.
- `scoring.dart`, `progress_update.dart` and `progress_status.dart` are pure; the clock is `clockProvider`. Show stored streak, daily and weekly values only through `progress_status.dart`.
- `ProgressRepository.saveRound` returns once the batch is queued, with a separate future for the server's answer. **Never await that future before showing results:** offline it doesn't complete.
- `firebase-tests/fixtures/round_save.json` is a contract: a Dart test checks the app produces those writes, and the emulator tests apply them through the rules.
- Interval training: `MusicInterval` (`core/music/`, not named `Interval`, which Flutter already uses), `IntervalRound` and `IntervalLevel` (`features/intervals/domain/`). `intervalRoundsProvider` takes the larger of the live profile and the last result, so the level is right immediately after a passed round. Routes: `/learn/intervals` and `/learn/intervals/round`.
- Chord training: `ChordQuality` (`core/music/chord.dart`), `ChordRound` (`features/chords/domain/`). Routes: `/learn/chords` and `/learn/chords/round`.
- Shared by ear exercises, in `core/widgets/exercise/`: `EarRoundScaffold` and `EarRoundView` (layout, loading and sound error), the `EarRoundFlow` mixin (automatic play, replay, moving on, quitting), `AnswerOption`, `AnswerGrid`, `answerMarkFor`, `AnswerBanner` and `confirmQuitRound`. Each exercise keeps its own questions and rules; `IntervalRound` and `ChordRound` are deliberately separate. Note reading keeps its own banner and quit dialog, since Phase 7 mustn't change it.
- Note reading: `NoteRound` (`domain/`) is the state machine without timers; `NoteRoundController` runs its clock. Routes: `/learn/note-reading/{content}` introduces a lesson, `…/{content}/round` plays it.

## Lesson path and daily challenge

- `LessonPath` (`progress/domain/`) is the only place that decides what is unlocked. `lessonPathProvider` builds it from the live profile plus the last round, ignoring a failed save; it's null while loading.
- Every unit route is wrapped in `UnitGate` in the router, so exercise screens know nothing about locks. Once open, a gate stays open, so a progress change can't remove a running round. The first unit never waits. A new unit route must be gated.
- Day-dependent displays read `nowProvider`, not the clock: it refreshes at local and UTC midnight and on resume.
- `DailyChallenge` (`home/domain/`) seeds `Random` with the date. `NoteRound.dailyChallenge` asks its notes in order; only the question source and the 20-note end differ from a unit round. `DailyChallengeScreen` fixes the challenge when it opens. Route: `/learn/daily-challenge`.
- A challenge is a `CompletedRound` without a unit. `planProgress` decides the reward from the stored `challengeDate`, so results learn about it when the save is queued.
- `debugUnlockAllProvider` is read only when `kDebugMode` is true.

## Friends, stats and account deletion

- `features/friends/`: `Friendship` and `FriendList` (groups, limit, code checks) and `rankEntries` are pure. `FriendsRepository` changes data only through transactions, so nothing is queued offline and the screen changes only after the server accepts.
- `rankingProvider` combines `friendListProvider`, your own public profile and one `friendProfileProvider` per accepted friend. These providers turn off Riverpod's automatic retry; the screen offers it.
- `firebase-tests/fixtures/friend_request.json` is a contract between the Dart mapper and the rules tests.
- `features/profile/`: `PracticeStats` works out totals and weak spots. The Profile tab stays alive when hidden, so `StatsSection` reads the stats again when `TickerMode` turns back on.
- `deleteAccountData` holds the deletion order over the `AccountDataStore` interface (see [Data model](DATA_MODEL.md#account-lifecycle)). `DeleteAccountController` runs it between `reauthenticate` and `deleteAccount`, with `accountDeletionInProgressProvider` set so `profileSyncProvider` waits. After the account is gone it calls `clearLocalCopy` (Firestore `terminate`, then `clearPersistence`).

## Audio

| File in `core/audio/` | Role |
|---|---|
| `audio_engine.dart` | Interface: load, play, play together, stop. Tests use a fake. |
| `soloud_audio_engine.dart` | flutter_soloud: 48 kHz, 512-frame buffer, short fade on stop |
| `piano_samples.dart` | Which recording and speed play each pitch from C2 to C6 |
| `piano_player.dart` | Notes, sequences (800 ms apart) and chords; the caller chooses the pitch |
| `piano_audio_scope.dart` | Wraps a screen: preloads, and silences it when covered, left or in the background |

- **Using it:** wrap the screen in `PianoAudioScope` and call the `PianoPlayer` it provides. Play methods return false, and play nothing, if the screen isn't active or any pitch has no sample.
- **Touched keys** use `press`, which returns a `PianoNote`; call its `release` on key up. It fades over 250 ms, no sooner than 500 ms after the press. Keep the note by the key that started it: its pitch can differ from the key's. `playNote`, sequences and chords ring in full.
- **Chords** are prepared paused and unpaused as a voice group, which SoLoud does under one lock of the mixer, so the notes start in the same audio buffer.
- **Delay:** all samples are decoded into memory first. While a piano screen is active the audio output stays open (SoLoud closes it after 500 ms of silence by default); after leaving it closes again to save battery.
- **Leaving:** `ModalRoute.isCurrentOf` reports a covering screen or dialog but not going back, so the scope also watches the route's animation running backwards.
- **Samples:** 17 recordings, one every three semitones, so no note is shifted more than one semitone; 16-bit mono WAV, 5.7 MB. Source, license and every change are in `assets/audio/piano/CREDITS.md`; `tool/piano_samples/` rebuilds them from the originals (needs Python with numpy, and ffmpeg). The license requires visible credit: Profile → Credits and licenses.
- **No Xiph codecs** (`hooks.user_defines` in `pubspec.yaml`). With them, each build downloads prebuilt native libraries from GitHub without a checksum. The cost: Ogg, Opus and FLAC can't be loaded, so samples are larger WAV files. SoLoud itself is compiled from the package's source.

## Melody practice

- `core/music/melody.dart` (pure Dart): `Melody` is bars of `MelodyNote`s; `timeline` gives each note's start and length at its tempo. A melody has its time signature (`beatsPerBar` over a `beatUnit` of 4 or 8; `quarter` sets the tempo in both) and key signature; `writtenAccidentals` decides which notes show a sign. No rests or ties.
- `PianoPlayer.playTimed` plays a timeline, fading each note at its end. `onEnd` runs once whether it finishes or is stopped, also by `detach`, which can happen during a build, so the screen defers its `setState`. Interval and chord playback are unchanged.
- `core/widgets/staff/`: `MelodyStaffLayout` places lines and notes (testable), `MelodyStaffLineView` draws one line. The one-note `StaffView` is separate and unchanged.
- `features/melody/`: the bundled catalog and `MelodyPractice` (domain), and the screen. Routes `/learn/melody` (the list) and `/learn/melody/:piece`, with no `UnitGate`; an unknown ID shows the not-found screen. The practice screen's key includes the piece ID, because `go` from one piece to another keeps the same page key. It uses no repository: nothing is read or saved.
- A new piece needs a `MelodyCatalog` entry in `all`, its texts in `melody_labels.dart` and both ARB files, and a section in [Melodies](MELODIES.md). Tests run over `all` and check the texts and the section. The layout only knows where to put an F sharp in a key signature.

## Shared polish

- `app/theme/app_motion.dart`: use `AppMotion.of(context, …)` for any new animation, so reduced motion is respected. `core/widgets/appear.dart` and `progress_bar.dart` already do.
- `core/haptics.dart` is the only place that calls `HapticFeedback`.
- `ScreenTitle` is the heading of screens without an app bar. `ErrorView` announces itself.
- The lesson card holds a status change while `TickerMode` is off (Home covered), then animates it.
- Icons and splash are generated by `tool/app_icon/generate.py` (needs Python and ImageMagick; run from the repository root). Splash themes: `res/values/styles.xml` and `res/values-v31/styles.xml`. Don't add a `values-night/styles.xml`: it would outrank `values-v31` on dark-mode phones. After removing or moving Android resources, run `flutter clean` if a build can't find them.
- The Android label and `appName` are "NoteGym". The Dart package and application ID keep their original names.

## Release builds

- `android/app/build.gradle.kts` signs releases with the key named in `android/key.properties` (ignored by Git). Without that file, release builds stop; debug builds work.
- Build with `flutter build apk --release --obfuscate --split-debug-info=build/symbols`. Keep that build's symbols and `build/app/outputs/mapping/release/mapping.txt` privately; `flutter symbolize` needs the symbols to read a release stack trace.
- The manifest turns off backups and unencrypted traffic (`res/xml/data_extraction_rules.xml`).

## Testing

| Level | Covers |
|---|---|
| Unit | Music theory, scoring, XP, streaks, week IDs, unlocks, validation |
| Widget | Forms, language switch, staff and piano, exercise states |
| Rules | Allowed and denied Firestore access with the Firebase emulator (needs Java, Node and the Firebase CLI; no Docker): `cd firebase-tests && npm install && npm test` |
| Manual | Real phone: audio delay, multi-touch, two-account real-time ranking, offline |

Each phase must leave `flutter analyze` clean and `flutter test` passing. `flutter test` also compiles flutter_soloud for the computer, so on Linux it needs `clang`, `llvm` and `lld` (Android builds use the NDK instead).
