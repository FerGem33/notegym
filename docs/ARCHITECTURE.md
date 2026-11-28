# Architecture

> This describes the **planned** structure. Today `lib/` has only `main.dart` (counter demo) and `firebase_options.dart`.

## Folders

```
lib/
  main.dart            Firebase initialization and app start
  firebase_options.dart
  app/                 app widget, theme, router
  core/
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
| Audio | `flutter_soloud` | Aimed at low-latency, overlapping playback for chords. Verify on the phone in Phase 5. |
| Staff | `CustomPainter` | Full control; no notation library needed |
| Piano | Custom widget tracking raw pointers | Reliable multi-touch |
| Local settings | `shared_preferences` | Language only; nothing sensitive |
| Server code | None (no Cloud Functions) | Keeps the project simple. See the [data model's limits](DATA_MODEL.md#known-limits). |

Package versions published on pub.dev as of 2026-11-28, with SDK limits that fit this setup: `firebase_auth` 7.1.0, `cloud_firestore` 7.2.0, `flutter_riverpod` 3.5.0, `go_router` 18.1.4, `flutter_soloud` 5.4.0. Dependency resolution and builds are verified when each is added.

## Routing

Signed-out users can reach only Login and Registration. Signed-in users are redirected away from them. While the session loads, show a splash view so Login doesn't flash. Redirects are for navigation; **security rules** are what protect data.

## Errors and offline

- Repositories turn Firebase exceptions into a small set of app errors; the UI shows localized messages, never raw exception text.
- Asynchronous screens handle loading, data, empty and error, with retry where useful.
- Progress writes use batches with `FieldValue.increment`, not transactions, so they can queue while offline. The UI must not wait for server confirmation to show results.
- If the rules reject a queued write, handle the error and let the listener restore the server's values.

## Audio

Load samples before an exercise starts. A chord triggers several samples together. Stop playing sounds when leaving a screen or backgrounding the app. Record each sample's source, license and required credit in `assets/`, and show credits in the app if the license requires it.

## Testing

| Level | Covers |
|---|---|
| Unit | Music theory, scoring, XP, streaks, week IDs, unlocks, validation |
| Widget | Forms, language switch, staff and piano, exercise states |
| Rules | Allowed and denied Firestore access with the Firebase emulator (needs Java and Node; no Docker) |
| Manual | Real phone: audio delay, multi-touch, two-account real-time ranking, offline |

Each phase must leave `flutter analyze` clean and `flutter test` passing.
