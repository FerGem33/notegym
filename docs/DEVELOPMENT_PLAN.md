# Development plan

Target: about **2026-12-05** (one week from 2026-11-28). One phase per prompt.

## How to run a phase

1. Complete its **Before you start** steps.
2. Send its prompt. The first app-code prompt includes the required opener; it's also good practice to start each new AI session with it.
3. Check the **Done when** items yourself on the phone.
4. The AI updates this status table, [Requirements](REQUIREMENTS.md), [Security](SECURITY.md) and the [AI log](AI_LOG.md).
5. Ask for a commit once you're satisfied. Then start the next phase.

**Every phase:** stay in scope; add English and Spanish text for anything visible; handle loading, error and empty states for what it builds; add tests; leave `flutter analyze` clean and `flutter test` passing. A phase may update dependencies, localization files, routes, tests and docs as its own work requires. "Must not touch" limits features.

## Status and schedule

| Phase | Name | Day | Status |
|---|---|---|---|
| 0 | Documentation | 1 | Done |
| 1 | Foundation | 1 | Done |
| 2 | Authentication | 1 | Done |
| 3 | Data model and security rules | 2 | Done |
| 4 | Piano and staff | 2 | Done |
| 5 | Audio engine | 3 | Done |
| 6 | Note reading | 3 | Done |
| 7 | Intervals | 4 | Done |
| 8 | Chords | 4 | Done |
| 9 | Home and progression | 5 | Done |
| 10 | Profile and friends | 5 | Done |
| 11 | Polish | 6 | Done |
| 11B | Melody practice (two steps) | before 12 | Done |
| 12 | OWASP review | 7 | In progress: manual steps and phone check left |
| 13 | Stretch: live mic | none | Optional |

Day 1 is 2026-11-28 and day 7 is 2026-12-04, leaving 2026-12-05 as buffer. The schedule is tight. If it slips, cut in this order: Phase 13, Phase 11B (step 2 first, then the whole phase), the daily challenge, extra animations. Required features, quality states and the OWASP review stay.

---

## Phase 0 — Documentation

- **Goal:** document the project and plan every phase.
- **Touched:** `README.md`, `CLAUDE.md`, `docs/`; Git setup.
- **Not touched:** app code, dependencies, Android and Firebase settings.
- **Status:** Done.

## Phase 1 — Foundation

**Prompt**
> Actua como Senior Developer y experto en UI/UX y desarrolla una aplicacion movil, utilizando el proyecto actual, preconfigurado con firebase. Lee CLAUDE.md y docs/. Implementa solo la Fase 1 de docs/DEVELOPMENT_PLAN.md: estructura, tema (estilo A), rutas, Riverpod e idiomas EN/ES con pantallas provisionales. El nombre sigue pendiente. No implementes autenticación, Firestore, audio ni ejercicios.

- **May touch:** `lib/`, `test/`, `pubspec.*`, localization config, `assets/` (UI font).
- **Must not touch:** `lib/firebase_options.dart`, `google-services.json`, Firebase console, application ID.
- **Tasks:** replace the counter demo and its test; add Riverpod, go_router and `gen-l10n`; build the theme from [Design](DESIGN.md); placeholder screens and bottom navigation; remembered language switch; placeholder app name in one localization key; shared button, field and state views.
- **Done when:** the app runs on the phone; every placeholder is reachable; switching language updates all text and survives a restart.
- **Tests:** app starts; navigation; language switch.
- **Status:** Done (2026-11-28). `flutter analyze` clean, 22 tests passing, debug build checked on a Samsung SM-A566E (Android 17).

## Phase 2 — Authentication

**Before you start:** enable Email/Password in Firebase console → Authentication. Set the password policy and confirm email enumeration protection is on. Check the Firestore rules ([Security, O1](SECURITY.md)).

**Prompt**
> Implementa solo la Fase 2: registro, inicio y cierre de sesión con Firebase Auth (correo/contraseña), restablecer contraseña, validación, errores en EN/ES y sesión persistente. No uses Firestore ni implementes ejercicios.

- **May touch:** `features/auth/`, router redirect, localization, tests.
- **Must not touch:** Firestore, exercise features, the theme beyond what auth needs.
- **Tasks:** Login and Registration with display name (saved to the Auth profile), email, password and confirmation; reset password with a message that doesn't reveal whether an account exists; loading and disabled states; temporary log out button; splash while the session loads.
- **Done when:** register, log out, log in and reset work on the phone; wrong, empty, duplicate and offline cases show clear messages; the session survives a restart.
- **Tests:** validators, error mapping, form widgets, redirects (with a fake repository).
- **Status:** Done (2026-11-28). `flutter analyze` clean, 54 tests passing, debug and release builds. The owner checked the **Done when** items on the phone with the debug build.

## Phase 3 — Data model and security rules

**Before you start:** be ready to review the rules and approve their deployment.

**Prompt**
> Implementa solo la Fase 3 según docs/DATA_MODEL.md: modelos, repositorios, creación del perfil, firestore.rules y pruebas de reglas con el emulador. Las amistades quedan sin acceso hasta la Fase 10. No cambies la interfaz de los ejercicios. Muéstrame las reglas antes de desplegarlas.

- **May touch:** `data/` and `domain/` folders, `firestore.rules`, `firebase.json` (rules and emulator), `firebase-tests/`, `.gitignore`.
- **Must not touch:** exercise UI, staff, piano, audio.
- **Tasks:** profile creation on sign-up and repair on sign-in; rules for `users`, `skillStats`, `publicProfiles` and `friendCodes`; deny everything else.
- **Done when:** emulator tests prove allowed access works and other users, signed-out users, unknown fields and out-of-range values are denied; new accounts get their documents; rules are deployed after approval.
- **Tests:** rules (allow and deny), model conversion, week ID.
- **Status:** Done (2026-11-28). `flutter analyze` clean, 86 app tests and 84 emulator rules tests passing, debug build. Rules deployed after the owner's approval. The owner reported that the checks on the phone and in the console work as expected.

## Phase 4 — Piano and staff

**Prompt**
> Implementa solo la Fase 4: componentes reutilizables de pentagrama (clave de sol y fa) con CustomPainter y teclado de piano multitáctil, con una pantalla de demostración solo en modo debug. Sin Firebase, audio ni puntuación.

- **May touch:** `core/music/`, `core/widgets/`, `assets/` (music font and license), tests.
- **Must not touch:** Firebase, audio, scoring.
- **Tasks:** pitch model; notes, ledger lines, accidentals and stem direction; piano with black keys, pressed and highlight states, localized labels, screen-reader labels.
- **Done when:** every note in the [Product](PRODUCT.md) ranges is placed correctly in both clefs; several keys can be pressed at once on the phone; keys are usable on a narrow screen.
- **Tests:** pitch-to-staff positions, piano callbacks and multi-touch, labels in both languages.
- **Status:** Done (2026-11-28), closed by the owner. `flutter analyze` clean, 129 tests passing, debug build; staff and one-octave piano checked on the phone with single taps. Afterward the owner confirmed that pressing several keys works on the phone. No result was reported for landscape there; widget tests cover it.

## Phase 5 — Audio engine

**Prompt**
> Implementa solo la Fase 5: motor de audio con flutter_soloud y muestras de piano con licencia libre para notas, intervalos y acordes. Verifica y documenta la licencia antes de agregarlas. No implementes ejercicios ni cambies datos.

- **May touch:** `core/audio/`, `assets/`, the debug demo, the piano's sound hookup.
- **Must not touch:** exercise logic, Firestore, rules.
- **Tasks:** choose and credit samples covering C2–C6, keeping app size reasonable; the pitch to play is chosen by the caller, not tied to the piano's displayed octave ([Product](PRODUCT.md)); preload; play a note, a sequence and a chord; stop on leaving or backgrounding; handle load failures.
- **Done when:** on the phone, taps sound without noticeable delay, chords start together and nothing keeps playing after leaving.
- **Tests:** note-to-sample mapping and playback sequencing with a fake engine.
- **Status:** Done (2026-11-29). `flutter analyze` clean, 176 tests passing, debug and release builds (the release build predates the key release change). The owner checked on the phone: no noticeable delay, chord notes sounding together, the interval, silence after leaving, and sound quality. Afterward, at the owner's request, keys fade out on release; the owner hasn't listened to that change yet.

## Phase 6 — Note reading

**Prompt**
> Implementa solo la Fase 6: ejercicio de lectura de notas (sol, fa y alteraciones) con rondas cronometradas, puntuación, resultados, XP y progreso guardado en Firestore. No implementes ejercicios auditivos ni la pantalla Home final.

- **Answers and sound:** follow the note reading decision in [Product](PRODUCT.md): one fixed octave, any octave accepted, and pressed keys heard in the written note's octave.
- **May touch:** `features/note_reading/`, `features/progress/`, a temporary entry on Home.
- **Must not touch:** interval and chord exercises, friends. Rules change only if a test shows a mismatch with the data model, and only with approval.
- **Tasks:** question generator without immediate repeats; 60-second timer that pauses when backgrounded; feedback; results; shared saving of XP, weekly XP, daily XP, streak, unit progress and skill stats. Phases 7 and 8 reuse it.
- **Done when:** the sound matches the written note's octave; a full round works for each content type; quitting saves nothing; results persist after a restart; an offline round syncs later.
- **Tests:** generator, scoring, XP, streak dates, week change, exercise states.
- **Status:** Done (2026-11-29). `flutter analyze` clean, 238 app tests and 91 emulator rules tests passing, debug build. The deployed rules accept the app's round writes unchanged. The owner ran the listed checks on the phone and in the console (the three contents, sound, quitting, pause, restart, offline sync, stored documents, Spanish and landscape) and reported that everything works.

## Phase 7 — Intervals

**Prompt**
> Implementa solo la Fase 7: entrenamiento auditivo de intervalos con repetir, retroalimentación, estadísticas de confusión y XP, reutilizando el audio y el guardado de progreso. No implementes acordes.

- **May touch:** `features/intervals/`, `core/music/` interval logic, a temporary Home entry.
- **Must not touch:** note-reading behavior, chords, rules (same exception as Phase 6).
- **Done when:** sounds match the correct answer, replay works, wrong answers show the right one, and confusion stats are saved.
- **Tests:** interval math and range, generator, confusion counts, exercise states.
- **Status:** Done (2026-11-29). `flutter analyze` clean, 275 app tests and 94 emulator rules tests passing, debug build; no rules change needed. After the AI listed the phone and console checks (sound, replay, levels, confusion counts, leaving and offline), the owner reported that it works.

## Phase 8 — Chords

**Prompt**
> Implementa solo la Fase 8: entrenamiento de calidad de acordes (mayor, menor, disminuido y aumentado), reutilizando la estructura de los ejercicios auditivos. No cambies las reglas de otros ejercicios.

- **May touch:** `features/chords/`, chord logic, shared ear-exercise widgets (without changing Phase 7 behavior), a temporary Home entry.
- **Must not touch:** other exercise rules, friends.
- **Done when:** same checks as Phase 7, for chords.
- **Tests:** chord construction, generator, stats; Phase 7 tests still pass.
- **Status:** Done (2026-11-29). `flutter analyze` clean, 303 app tests and 97 emulator rules tests passing, debug build; the Phase 7 tests pass unmodified; no rules change. On the phone the AI opened a round, answered wrong once, tapped Replay and quit. After the AI listed the pending checks (sound, replay, a finished round, confusion counts, leaving, offline and an interval round), the owner reported that it works.

## Phase 9 — Home and progression

**Prompt**
> Implementa solo la Fase 9: Home con ruta de lecciones, desbloqueos, XP, racha, meta diaria y reto diario en tiempo real. No implementes perfil ni amigos.

- **May touch:** `features/home/`, `features/progress/`, routes.
- **Must not touch:** friends, profile stats, exercise mechanics (only content selection).
- **Tasks:** follow [Product](PRODUCT.md); remove temporary entries and the debug demo link; add a debug-only way to unlock units for testing.
- **Done when:** Home updates live after a round; locked units can't be opened; an expired streak shows as 0; the daily challenge rewards once a day.
- **Tests:** unlocks, streak and date boundaries, daily goal reset, challenge generation.
- **Status:** Done (2026-11-29). `flutter analyze` clean, 349 app tests and 99 emulator rules tests passing, debug build; no rules change. Note reading changed only to select content: one introduction per reading unit, and the challenge's 20 set notes. The debug demo's button was removed; its debug-only route and screen remain. On the phone the AI saw Home, opened and quit the challenge without answering, and tried the debug unlock. The AI finished no round there. After the AI listed the pending checks (Home updating after a round, the once-a-day challenge reward, the saved `challengeDate`, portrait, English, a locked lesson, offline sync and sound), the owner reported that everything worked. A real day change, TalkBack and the release build weren't on that list.

## Phase 10 — Profile, stats and friends

**Before you start:** have a second test account and be ready to approve a rules deployment.

**Prompt**
> Implementa solo la Fase 10: perfil y estadísticas, códigos de amigo, solicitudes, clasificación semanal en tiempo real y eliminación de cuenta, según docs/DATA_MODEL.md, con pruebas de reglas. No cambies la lógica de los ejercicios. Muéstrame los cambios de reglas antes de desplegarlos.

- **May touch:** `features/profile/`, `features/friends/`, `firestore.rules` and its tests.
- **Must not touch:** exercise logic, audio.
- **Tasks:** stats with weak spots; language and log out; add, accept, decline, cancel and remove; live ranking with empty state; account deletion with password confirmation.
- **Done when:** a change on one account appears on the other without refreshing; strangers and pending requesters can't read a public profile; only the recipient can accept; deletion removes the data listed in the data model.
- **Tests:** friendship and public-profile rules, ranking order and stale weeks, deletion retry.
- **Status:** Done (2026-11-30). `flutter analyze` clean, 422 app tests and 156 emulator rules tests passing, debug build. Rules deployed on 2026-11-30 after the owner's approval. After the AI listed the two-account and console checks (requests, live ranking, changes on both accounts, profile stats, offline and deleting a throwaway account), the owner reported: "Funciona". No detail per check, nor whether two devices or the console method was used; the AI didn't observe them. Outside "May touch": password confirmation and account deletion in `features/auth/` (and removal of its temporary account card), a destructive style on the shared button, the delete-account route, a timeout in data error handling, and the skill stats read now reporting an offline empty answer as an error. No exercise logic or audio changed.

## Phase 11 — Polish

**Before you start:** choose the app name.

**Prompt**
> Implementa solo la Fase 11: nombre final, ícono y splash, animaciones, hápticos, estados de carga/vacío/error, accesibilidad y revisión de textos EN/ES en todas las pantallas. No agregues funciones nuevas.

- **May touch:** UI across the app, assets, localization, Android label and icon.
- **Must not touch:** data model, rules, application ID, game rules.
- **Done when:** every screen is checked in both languages, with large text, offline and with empty data; no placeholders or dead buttons remain.
- **Tests:** widget tests for states and large text.
- **Status:** Done (2026-11-30). Name: **NoteGym**. `flutter analyze` clean, 435 app tests passing, debug and release builds (the release build needed `flutter clean` once, after a splash resource moved). The AI reviewed temporary renderings from widget tests with fake data, not phone screenshots: English and Spanish, normal and 2× text at 384×830, with empty, missing-profile, read-error and offline-message states; plus a 2× set at 320×640 and a set at 830×384, of which it looked at a selection. It didn't render every dialog, loading state or the licenses page. On the phone (debug build) it saw only the native splash and Home, in English at the phone's own settings. Outside "May touch": haptics calls in the piano and exercises now go through one class. No game rules, data model, rules or application ID changed; `firestore.rules` is untouched, so the rules tests weren't run.

**Owner's approval:** after the AI listed the phone checks (launcher icon and name, also themed; haptics and animations, also with "Remove animations" on; a lesson unlocking on return to Home; every screen in both languages with large text; airplane mode; TalkBack), the owner answered "Todo aprobado" (all approved). No detail per check; the AI didn't observe them.

## Phase 11B — Melody practice

Added on 2026-11-30 at the owner's request, after Phase 11. It goes before Phase 12 so the OWASP review covers it. Rules: [Product](PRODUCT.md#melody-practice). Two prompts, one per step.

**Before you start:** commit Phase 11.

### Step 1 — Staff and one piece

**Prompt**
> Implementa solo la Fase 11B, paso 1: modo libre Melodía según docs/PRODUCT.md, con un pentagrama de varias notas y una sola pieza (Himno a la alegría): escuchar y practicar nota por nota. No agregues el catálogo, XP ni cambies Firestore, las reglas o los otros ejercicios.

- **May touch:** a new `features/melody/`, `core/music/` (durations and melodies), a new multi-note staff in `core/widgets/staff/`, `core/audio/` (a sequence with durations), a Home card, routes, EN/ES text, tests.
- **Must not touch:** Firestore, rules, data model, XP, streak and saving, the lesson path and its locks, the other exercises' rules and how their single-note staff and sounds behave.
- **Tasks:** melody model; treble staff with several notes, the durations the piece needs, rests if needed, bar lines, time signature, key signature or accidentals as needed, and the current note marked by more than color; moving through lines; **Listen** and stop; practice on the one-octave piano; summary; check the piece's origin and record it.
- **Done when:** on the phone the notation is readable in portrait and landscape; what is heard matches what is written, rhythm included; the whole piece can be practiced; leaving stops the sound; nothing is saved.
- **Tests:** melody data (length of each bar, range, a sample for every note), staff layout, timed playback, practice states, large text in both languages; earlier tests still pass.
- **Status:** Done (2026-11-30), closed at the owner's request. `flutter analyze` clean, 470 app tests passing, debug and release builds. Origin in [Melodies](MELODIES.md). On the phone (debug build, Spanish, portrait) the AI saw the Home card and the opening screen of the piece; it pressed no keys and didn't use **Listen**, so no sound was heard. No rules, data model, dependency or other exercise changed.

**Closing:** the owner asked "Cierra el paso 1 de la fase 11b" (close step 1) and for the commit. They reported no result for any of the checks below, and the AI didn't observe them. Before closing, `flutter analyze` was clean again and the 470 tests passed.

**Listed phone checks (no result reported):** the notation in portrait and landscape; **Listen**: tune, rhythm and the marker following it; Stop, leaving and the home button silence it; key sounds, including the low G (bar 12); playing the whole piece; the line scrolling into view.

### Step 2 — Catalog

Only after the owner has checked step 1 on the phone.

**Prompt**
> Implementa solo la Fase 11B, paso 2: catálogo de Melodía dentro de la app, según docs/PRODUCT.md, con 3 o 4 piezas de dominio público y 1 o 2 originales, documentando el origen de cada una. No uses Firestore ni agregues XP.

- **May touch:** `features/melody/`, its data, the multi-note staff if a piece needs more notation, EN/ES text, credits, tests, docs.
- **Must not touch:** same as step 1.
- **Done when:** every piece in the list can be heard and practiced on the phone, and each has a recorded origin.
- **Tests:** the melody data tests run over every piece; list and navigation.
- **Status:** Done (2026-11-30); see **Owner's report** below. When first built: `flutter analyze` clean, 515 app tests passing, debug and release builds. Five pieces: three public domain and two originals composed by the AI; origins in [Melodies](MELODIES.md). No version was compared with a score. On the phone (debug build, Spanish, portrait) the AI saw the Home card, the list and the opening screens of the minuet and the mountain king; it pressed no piano key and didn't use **Listen**. No Firestore, rules, XP, dependency or other exercise changed.

**Added afterward:** at the owner's request ("Add edvard grieg morning mood from peer gynt"), Grieg's *Morning Mood*, with 6/8 on the staff. That makes six pieces, four of them public domain, which stays within the prompt's range.

**Owner's report:** after the AI added *Morning Mood* (523 tests passing) and listed what was unverified, the owner answered "Everything works". No detail per check or per piece, including whether the tunes match their sources; the AI didn't observe the checks.

**Listed phone checks:** for each of the six pieces, **Listen** (tune and rhythm; whether the originals sound good or remind you of an existing theme) and playing it to the end, including the black keys in the minuet and the mountain king; notation in landscape; scrolling in the long pieces; back from a piece to the list and to Home.

## Phase 12 — OWASP review

**Before you start:** be ready to create a release key and keep it and its passwords outside Git, with a backup.

**Prompt**
> Implementa solo la Fase 12: audita la app contra OWASP Mobile Top 10 usando docs/SECURITY.md, presenta los hallazgos, corrígelos, configura la firma de release y compila con ofuscación. No agregues funciones nuevas.

- **May touch:** security fixes anywhere, build and signing config, rules with tests, docs.
- **Must not touch:** features and design unrelated to a finding.
- **Manual steps:** register release SHA fingerprints in Firebase; restrict the API key; approve console and rules changes.
- **Release build:** `flutter build apk --release --obfuscate --split-debug-info=build/symbols`. Copy the symbols somewhere private and durable.
- **Done when:** every M1–M10 row has evidence or a stated accepted risk; the release APK signs in and syncs on the phone.
- **Tests:** full suite and rules tests.
- **Status:** In progress (2026-11-30). Audit done; findings in [Security](SECURITY.md#findings-log-phase-12). Release key created and a signed, obfuscated APK built. `flutter analyze` clean, 525 app tests and 170 emulator rules tests passing, debug and release builds. Outside the list of manual steps, nothing was changed in Firebase.

**Left to close:**
1. Approve and deploy the new `firestore.rules` (F6).
2. Register the release fingerprints and restrict the API key (F3).
3. Install the release APK on the phone (the debug app must be uninstalled first: different signature), then sign in and check that a round syncs; with a throwaway account, delete it and sign in with another without closing the app (F5).
4. Back up `~/keys/notegym/` and `android/key.properties` somewhere private.

## Phase 13 — Stretch: live mic (optional)

Only if Phases 1–12 are finished early. Repeat the relevant Phase 12 checks afterward.

**Prompt**
> Implementa solo la Fase 13: modo con micrófono que detecta una sola nota a la vez. Pide el permiso al entrar por primera vez, explica el motivo y no grabes ni envíes audio. No detectes acordes ni modifiques otros ejercicios.

- **May touch:** a new feature folder, one route, Android microphone permission, docs.
- **Must not touch:** other exercises, rules.
- **Done when:** single notes are detected reliably on the phone, and denying permission is handled.

---

## Risks

| Risk | Response |
|---|---|
| Current Firestore rules may be open | Check now ([Security, O1](SECURITY.md)) |
| Audio delay on the phone | Test early in Phase 5, before building ear exercises |
| Sample or font license doesn't allow use | Check before adding; record credits |
| A new package conflicts with `material_ui` or Flutter 3.50.1 | Verify resolution and build as soon as it's added |
| One week isn't enough | Follow the cut order above |
| Faked XP | Documented limit ([data model](DATA_MODEL.md#known-limits)) |
| Lost release key | Back it up outside the repository |
