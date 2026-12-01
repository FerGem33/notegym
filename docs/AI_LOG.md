# AI log

Record of how the project is built with AI (requirement: IA 100%). Tool: Claude Code, model Claude Sonnet 5.5. Add an entry per phase: date, exact prompt, what changed, checks and their results, and any corrections. Never include passwords, keys or personal data.

## 2026-11-28 — Project context and idea

- **Prompt (summarized):** a pasted project context with the assignment, the professor's recommendations, the mandatory opener prompt (quoted in [Requirements](REQUIREMENTS.md)), the music practice idea, technical notes, a phased plan, an OWASP checklist and open questions. The opener was part of that document; it has not yet been sent on its own.
- **Result:** the AI inspected the project and asked about identity, language, social scope and deadline.
- **Answers:** images of the three concepts first; English and Spanish, switchable; friends and leaderboard; within 1 week.
- **Output:** concept mockups in `design/concepts/`, drawn by a temporary script (they are not app code).
- **Correction:** the first render had misaligned clef symbols; fixed before delivery.

## 2026-11-28 — Style choice

- **Prompt:** "A. But I dont like the name Clef, lets leave the name pending"
- **Result:** style A recorded; name left pending; some name ideas suggested, none chosen.

## 2026-11-28 — Phase 0: documentation

- **Prompt:** "Before that, document well the project and write a deloping plan for all phases"
- **Process:** plan mode. The AI checked the code, tools, package versions and Firebase project (read-only), asked the documentation language (answer: English), and the plan was approved.
- **Changed:** `README.md`, `CLAUDE.md`, `docs/`; local Git repository.
- **Not changed:** app code, dependencies, Android and Firebase settings. The app was not built or tested.

## 2026-11-28 — Phase 1: foundation

- **Prompt (exact):** "Actua como Senior Developer y experto en UI/UX y desarrolla una aplicacion movil, utilizando el proyecto actual, preconfigurado con firebase. Lee CLAUDE.md y docs/. Implementa solo la Fase 1 de docs/DEVELOPMENT_PLAN.md: estructura, tema (estilo A), rutas, Riverpod e idiomas EN/ES con pantallas provisionales. El nombre sigue pendiente. No implementes autenticación, Firestore, audio ni ejercicios."
- **Changed:** replaced the counter demo and its test; style A theme with bundled Inter; go_router routes and bottom navigation; Riverpod; EN/ES with a remembered switch; placeholder screens; shared button, field and state views; a debug-only component screen; tests. Placeholder app name: "Music Practice" / "Práctica Musical" (`appName` key). Removed unused `cupertino_icons`.
- **Not changed:** `lib/firebase_options.dart`, `google-services.json`, the `android/` folder, application ID, Firebase console.
- **Corrections during the phase:** the generated localization delegates target Flutter's built-in Material library, so the app uses `material_ui`'s delegates and a header silences the two deprecation notices in generated code. A missing import in a test helper stopped the first test run.
- **Follow-up prompt (exact):** "Cuando termine, no uses el emulador, ya conecte un telefono". The AI had started the emulator but never installed or tested the app on it.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 22 passed (start and theme, navigation, language and persistence, shared widgets, and every route at 2x text on narrow and landscape sizes in both languages). `flutter build apk --debug`: built (first build about 37 minutes, mostly downloads).
- **Phone (Samsung SM-A566E, Android 17, debug build, driven by the AI with adb):** Log in, Registration, the three tabs, the three exercise placeholders, results and the component screen opened; system back worked from Registration and each exercise; Spanish and English each survived a forced restart; no errors seen in the app's log.
- **Fix from the phone check:** the accessibility tree listed "Language" twice in Profile; the visible heading is now hidden from screen readers.
- **Not tested:** release build, TalkBack, large text and landscape on the phone (widget tests only).

## 2026-11-28 — Phase 2: authentication

- **Before:** the user asked for a guide to the prerequisites (the AI answered with console steps, changing nothing), then reported completing them and committing Phase 1.
- **Prompt (exact):** "Ya hice el commit. También complete todos los requisitos previos Implementa solo la Fase 2: registro, inicio y cierre de sesión con Firebase Auth (correo/contraseña), restablecer contraseña, validación, errores en EN/ES y sesión persistente. No uses Firestore ni implementes ejercicios."
- **Changed:** `firebase_auth`; `features/auth/` (repository, validators, error mapping, Log in, Registration, Reset password, splash, session redirect); account name, email and temporary log out in Profile; helper text, suffix button and keyboard privacy options in the shared text field; a snack bar theme; EN/ES text; tests. Removed Phase 1's temporary preview and "open log in" buttons.
- **Not changed:** Firestore, exercises, `android/`, Firebase configuration files and console. The AI only read the published password policy.
- **Design correction:** Firebase signs in before the display name is saved, so the redirect waits for registration to finish.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 54 passed (one test's own assertion was fixed first: it also matched the language switch's internal buttons). Debug and release builds succeeded; the release APK declares `INTERNET`.
- **Phone:** the debug build installed and its process started with an empty crash log, but the phone was locked, so **no screen or flow was checked**. No accounts were created.
- **Not tested:** every flow against real Firebase, offline messages on the phone, session after restart, reset email delivery, TalkBack, release build on the phone.
- **Phone checks by the user (2026-11-28, debug build):** reported that log out, log in and password recovery work. Screenshots (not stored in the repository) show: required-field messages on Log in, Registration and Reset in Spanish; Learn and Profile with the account's name; the neutral reset confirmation; the offline message on all three forms in Spanish and on Log in in English. No layout problems seen in them. No code changes resulted.
- **Still unconfirmed:** wrong password, duplicate email, session after a restart. Weak-password and mismatch messages have automated tests only.
- **Final phone checks by the user (2026-11-28):** screenshots show the generic wrong-password message and the duplicate-email message against the real Firebase project; the user reported that the saved session works. Phase 2 marked Done. No code changes. Still not tested: TalkBack, and the release build on the phone.

## 2026-11-28 — Phase 3: data model and security rules

- **Prompt (exact):** "Implementa solo la Fase 3 según docs/DATA_MODEL.md: modelos, repositorios, creación del perfil, firestore.rules y pruebas de reglas con el emulador. Las amistades quedan sin acceso hasta la Fase 10. No cambies la interfaz de los ejercicios. Muéstrame las reglas antes de desplegarlas."
- **Changed:** `cloud_firestore`; profile and skill stat models, mappers and repositories; profile creation and repair with a transaction; `firestore.rules`; emulator settings in `firebase.json`; `firebase-tests/`; `.gitignore`. Outside `data/` and `domain/`: provider wiring (`profile_providers.dart`, `app.dart`), the account's current user and unsaved name in auth, and name length counting.
- **Not changed:** screens, exercises, `android/`, Firebase console. **Nothing was deployed.**
- **Decisions added to the data model:** the public profile can be deleted only with its code (closes a way to reserve many codes); names never change; `confusions` is optional; skill ID formats; empty text for "never"; `Player-XXXX` when no name is available.
- **Corrections during the phase:** the rules count name length in UTF-16 units, not characters, so the app would have accepted some emoji names whose profile would be rejected; a new test found it and the app now counts the same way. The profile sync read the phone language in a way tests couldn't control. Two test-side mistakes and a partly applied edit to a test helper were fixed.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 86 passed. `cd firebase-tests && npm test` (emulator): 84 passed. Mutation check of the rules: 35 of 35 caught (temporary script, not in the repository). `flutter build apk --debug`: built.
- **Not tested:** anything against the real database, the new build on the phone, offline profile creation on a device, the release build.
- **Approval (exact):** "Apruebo el despliegue". The emulator tests were rerun (84 passed), then only the Firestore rules were deployed; they compiled and were released.
- **Phone:** the new debug build was installed and opened with the saved session; it reached Learn, with no data error or permission denial in the app's log and no crash. This doesn't prove the documents exist. Google Play services logged a `GoogleCertificatesRslt: not allowed` warning for the debug certificate; review fingerprints in Phase 12.
- **Owner's checks (2026-11-28):** asked to verify the documents of the existing and a new account, the language update and that reopening makes no duplicates, the owner reported: "Hice las pruebas, todo funciona como debería". The AI did not see the console. Phase 3 marked Done. No code changes. Still not tested: offline profile creation on a device and the release build.

## 2026-11-28 — Phase 4: piano and staff

- **Prompt (exact):** "Implementa solo la Fase 4: componentes reutilizables de pentagrama (clave de sol y fa) con CustomPainter y teclado de piano multitáctil, con una pantalla de demostración solo en modo debug. Sin Firebase, audio ni puntuación."
- **Changed:** `core/music/` (pitch, clef); staff and piano widgets, note names and the demo screen in `core/widgets/`; Bravura font and license; EN/ES text; tests. Outside the listed folders: a debug-only route and its Profile button, and `pubspec.yaml`.
- **Not changed:** Firebase code, rules, exercises. No audio or scoring.
- **License check:** the repository's license files say SIL OFL 1.1 with the reserved name "Bravura". Glyph sizes were read from the bundled font file, because the repository tree has no metadata file.
- **Visual check:** a temporary test (not kept) rendered every reading-range note and some extremes with the real painter; positions looked right. The sharp touched a ledger line, so accidentals were moved slightly left.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 129 passed. `flutter build apk --debug`: built. Rules tests not rerun: nothing they cover changed.
- **Phone (debug build, driven with adb):** the demo opened; treble C4 and bass G flat 2 were drawn correctly; single taps on keys, the clef switch, flats and next note worked; no errors in the app log.
- **Not tested:** several keys held at once on the phone (adb sends one finger; covered by widget tests), landscape and Spanish for the demo on the phone (widget tests only), a 320 dp phone, haptic feel, TalkBack, release build.
- **Close (exact):** "Cerremos la fase 4. Aceptemos la nota correcta en cualquer octava (mostremos solo una octava, más tarde hagamos que el sonido corresponda con la octava que debería ser)". The decision was recorded in Product, Architecture and the Phase 5 and 6 plan. Phase 4 marked Done at the owner's request; no result was reported for multi-touch or landscape on the phone. No code changes.

## 2026-11-28 — Phase 5: audio engine

- **Prompt (exact):** "Funciona presionar varias teclas Hice el commit de la fase 4 Implementa solo la Fase 5: motor de audio con flutter_soloud y muestras de piano con licencia libre para notas, intervalos y acordes. Verifica y documenta la licencia antes de agregarlas. No implementes ejercicios ni cambies datos."
- **During the phase (exact):** "Dime que paquete necesitas y yo lo instalo con sudo", then "Ya termine  sudo dnf install clang llvm lld".
- **License first:** web summaries disagreed, so the AI read the source repository's `LICENSE` and `README.md` (CC BY 3.0) before adding anything.
- **Changed:** `core/audio/`; 17 processed samples with license and credits; the processing scripts in `tool/piano_samples/`; sound in the demo; EN/ES text; tests. Outside the listed paths: a "Credits and licenses" button in Profile and license registration (the sample license requires credit), an outlined button style, `pubspec.yaml` and `main.dart`.
- **Not changed:** exercises, Firestore, rules, `android/`.
- **Decisions:** build flutter_soloud without Xiph codecs to avoid unverified binary downloads, which means WAV instead of Ogg; use one microphone per sample because mixing both lost up to 8 dB on some notes.
- **Measured on the built samples:** all 17 within 0.0 cents (rounded); all 49 notes after shifting within 3.4 cents; onset 3–10 ms; highest mixed triad peak -4.7 dBFS in the check script. The repository script reproduces the 17 files byte for byte. Nobody had listened to them when this was written.
- **Bug found by a test and fixed:** going back didn't silence the piano until the screen was removed, because `ModalRoute.isCurrentOf` doesn't notify a popped route. The scope now also watches the route animation. Removing each of its three protections in turn made tests fail.
- **Environment:** `flutter test` failed until the owner installed `clang`, `llvm` and `lld`; the Android NDK's older clang couldn't compile against the system headers.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 165 passed. Debug and release builds succeeded (release APK 66.8 MB; the earlier 53.0 MB release predates Firestore, the music font and audio). Rules tests not rerun: nothing they cover changed.
- **Phone (debug build, adb):** the app opened a 48 kHz low-latency AAudio stream; it closed after going to Home (within about a second) and after leaving the demo, and reopened on return; no errors or underruns in the log. A first Home check looked like a failure but returned to the app before the 500 ms close delay had passed. The credit showed on the license screen.
- **Not tested:** anything by ear (delay, chord timing, silence after leaving, sound quality), audio on the release build, Bluetooth, interruptions such as a call, screen recording.

- **Owner's listening checks (2026-11-29, phone):** no noticeable delay; the chord's notes sound together; the interval works; sound stops on leaving; sound quality is good. The owner asked what "Play chord" plays and whether the staff should show all its notes: in the demo it is always a major triad built on the staff note (not the last keys pressed), and the staff view shows one note by design. The owner also noticed that notes ring like with a sustain pedal. That was the AI's choice, written in Design and Architecture but not mentioned in the phase report; keeping it or damping on release is pending the owner's decision. Phase 5 marked Done. No code changes. Still not tested: audio on the release build, Bluetooth, call interruptions, screen recording.
- **Change request (exact, 2026-11-29):** "Sí, que las notas se apaguen al soltar la tecla". Touched keys now fade over 250 ms on release, lasting at least 500 ms (the timings the AI had proposed). The release applies to the sounding note, not the key's pitch, ready for Phase 6. Buttons, sequences and chords are unchanged.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 176 passed (11 new). Debug build installed on the phone; a quick tap and a 1.5 s hold sent with adb, no errors in the log. The release build wasn't rebuilt, and nobody had listened to the new fade when this was written.

## 2026-11-29 — Phase 6: note reading

- **Prompt (exact):** "Funciona bien, ya hice el commit. Implementa solo la Fase 6: ejercicio de lectura de notas (sol, fa y alteraciones) con rondas cronometradas, puntuación, resultados, XP y progreso guardado en Firestore. No implementes ejercicios auditivos ni la pantalla Home final."
- **Changed:** `features/note_reading/` (content, question generator, round state, content screen, round screen); `features/progress/` (scoring, XP, streak, daily and weekly values, saving, live progress card, results); routes for rounds; EN/ES text; tests and a round-saving rules test with a shared fixture. The existing Learn card is the temporary entry.
- **Not changed:** interval and chord exercises, friends, the final Home, `firestore.rules`, Firebase console. Nothing deployed.
- **Decisions the plan didn't cover** (in Product): rounds capped at 200 XP, because the rules would reject a faster player's whole save; a round without answers saves nothing; accidentals ask black keys only; one answer per note; feedback times; a Resume button after backgrounding; play without sound if loading fails.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 238 passed. Rules tests: 91 passed. `flutter build apk --debug`: built. The release build wasn't rebuilt.
- **Test corrections:** the contract fixture first set weekly XP for a new account, which should add to it; the app was right. Of 9 protections disabled one at a time, tests caught 8; the ninth changed nothing visible. No automated test covers `FirestoreProgressRepository`, so offline saving isn't proven yet.
- **Fix from the phone check:** a screen reader would have read a bare "0" for the daily goal bar.
- **Phone:** the content screen showed the account's real progress (all zero); a bass round was opened and quit without touching a key, so nothing was saved; no errors in the log.
- **Not tested:** any answered round on the phone, sound during a round, saving to the real database, persistence after restart, offline sync, landscape, Spanish and TalkBack for these screens on the phone.
- **Owner's checks (2026-11-29):** after the AI listed eight checks (a round of each content with one passing, round sound, quitting, pause, restart, an offline round that syncs, the stored documents in the console, and Spanish and landscape), the owner reported: "Todo funciona". The AI saw neither the rounds nor the console. Phase 6 marked Done. No code changes. Still not tested: TalkBack and the release build.

## 2026-11-29 — Phase 7: intervals

- **Prompt (exact):** "Implementa solo la Fase 7: entrenamiento auditivo de intervalos con repetir, retroalimentación, estadísticas de confusión y XP, reutilizando el audio y el guardado de progreso. No implementes acordes."
- **Before it:** the owner asked what TalkBack is (answered) and, after a GitHub notification, to check Git for tracked secrets. A pattern scan of all 7 commits found only the Firebase Android API key in its two config files; the repository was private and GitHub secret scanning disabled. Two read-only requests showed the key is refused by the Gemini API and works on one Identity Toolkit request without an Android app identity. Nothing was changed; restricting the key stays in Phase 12.
- **Changed:** `core/music/interval.dart`; `features/intervals/`; shared ear-exercise widgets in `core/widgets/exercise/`; the round route; EN/ES text; tests. The existing Learn card is the temporary entry. Audio, saving and results are reused unchanged.
- **Not changed:** note reading, chords, friends, `firestore.rules`, Firebase. Nothing deployed.
- **Decisions the plan didn't cover** (in Product): three levels that grow with passing rounds; ascending only; lower note C3–B4; a Next button instead of advancing automatically; no round without sound.
- **Rules check first:** the heaviest interval write was run against the deployed rules in the emulator before building the screens, and passed.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 275 passed. Rules tests: 94 passed. `flutter build apk --debug`: built. A test works out each played note from the sample file and speed and compares the distance with the marked answer. Nine deliberate errors were each caught by a test.
- **Corrections:** the class was renamed to `MusicInterval` because Flutter has `Interval`. Six first test failures were test mistakes (a fake profile changed after being read, and `pumpAndSettle` running past the 400 ms auto-play delay).
- **Phone:** the intro showed the account's progress and level 1; a round was started, replayed, one question answered wrong (both options marked, in Spanish) and quit; XP unchanged, audio output closed, no errors in the log.
- **Not tested:** anything by ear, a finished round on the phone, confusion counts in the real database, landscape and TalkBack on the phone, release build.
- **Owner's checks (2026-11-29):** after the AI listed seven checks (sound order, replay, level changes up to all twelve intervals, confusion counts in Firestore, audio on leaving and an offline round), the owner reported: "Funciona". No detail per check; the AI saw neither the rounds nor the console. Phase 7 marked Done. No code changes. The overlap of the two notes, mentioned by the AI, was left as it is. Still not tested: TalkBack and the release build.

## 2026-11-29 — Phase 8: chords

- **Prompt (exact):** "Implementa solo la Fase 8: entrenamiento de calidad de acordes (mayor, menor, disminuido y aumentado), reutilizando la estructura de los ejercicios auditivos. No cambies las reglas de otros ejercicios."
- **Changed:** `core/music/chord.dart`; `features/chords/`; the round route; EN/ES text; tests and a chord rules test. The existing Learn card is the temporary entry. Audio, saving and results are reused unchanged.
- **Shared refactor:** the layout and round flow moved from the interval screen to `core/widgets/exercise/`, used by both. `IntervalRound`, its levels and its tests are unchanged. The ARB key `intervalHint` became `earHint`, with the same text.
- **Removed:** the exercise placeholder screen and its two texts, which nothing used any more.
- **Not changed:** rules of other exercises, note reading, friends, `firestore.rules`, Firebase. Nothing deployed.
- **Decisions the plan didn't cover** (in Product): all four qualities from the start; root position only; roots C3–B4; notes played together, with no arpeggio option.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 303 passed (275 before). Rules tests: 97 passed. `flutter build apk --debug`: built. A test works out each played chord from the sample files and speeds and compares it with the marked answer. Ten deliberate errors were each caught by a test.
- **Test corrections:** two older tests relied on the placeholder (its close button and its preview results button) and were updated.
- **Phone (debug build, adb, Spanish):** the intro showed the account's progress and 0 of 3 rounds; a round was started, one question answered wrong (both options marked), Replay tapped and the round quit. XP and unit unchanged, audio output closed, no app errors seen in the filtered log. The first tap after launch didn't register; the second did.
- **Not tested:** anything by ear (including replay), a finished chord round on the phone, confusion counts in the real database, offline sync, leaving the app during a chord, landscape and TalkBack on the phone, release build. Interval training wasn't rechecked on the phone after the shared refactor.
- **Owner's checks (2026-11-29):** after the AI listed seven checks (sound, replay, a finished and saved round, confusion counts in Firestore, audio on leaving, an offline round and an interval round after the refactor), the owner reported: "Funciona, yo hago el commit". No detail per check; the AI saw neither the rounds nor the console. Phase 8 marked Done. No code changes. The owner makes the commit. Still not tested: TalkBack and the release build; no result was reported for landscape on the phone.

## 2026-11-29 — Phase 9: Home and progression

- **Prompt (exact):** "Implementa solo la Fase 9: Home con ruta de lecciones, desbloqueos, XP, racha, meta diaria y reto diario en tiempo real. No implementes perfil ni amigos."
- **Interruptions:** the owner stopped two commands by accident and both times asked to continue ("I accidentally interrupted, continue what you were doing").
- **Changed:** Home (progress card, daily challenge, lesson path, debug unlock switch); lesson path rules, route gate and day refresh in `features/progress/`; challenge generation in `features/home/`; challenge reward in saving and results; routes; EN/ES text; tests and the round-save fixture.
- **Outside "May touch":** note reading, for content selection only: the three-card picker became one introduction per reading unit (so a lesson isn't chosen twice), and the round accepts the challenge's set notes, shows "Note n of 20" and ends after the 20th. Unit rounds play as before. In Profile, only the demo button was removed.
- **Not changed:** interval and chord screens, friends, profile stats, `firestore.rules`, Firebase. Nothing deployed. The demo's debug-only route, screen and tests were kept.
- **Decisions the plan didn't cover** (in Product): the reward needs all 20 notes with 80% or more; a challenge counts toward no unit; units with a passing round stay open; without a profile only the first unit opens, which replaces the earlier practice of any exercise without a profile.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 349 passed (303 before). Rules tests: 99 passed. `flutter build apk --debug`: built. Ten protections were broken one at a time (gate, gate staying open, daily reward, 20-note requirement and ending, midnight and resume refresh, failed save, unlock threshold, challenge content); tests caught all ten.
- **Older tests changed:** fake profiles now unlock the unit under test, and taps follow the new Home. The two tests for practicing intervals and chords without a profile were removed, since that is now locked. The note reading picker tests became lesson introduction tests. The demo tests open its route directly. Some layout test visits needed one more frame for the lock check.
- **Phone (debug build, adb, Spanish, landscape):** Home showed the account's real XP, streak, reached daily goal, the challenge with both clefs, treble completed, bass as the one to continue and intervals locked. Chords was open with 1 of 3 passing rounds, from before the locks. The challenge started at note 1 of 20 and was quit without answering. Tapping a locked lesson did nothing; the debug switch unlocked it and was turned off again. XP unchanged; no Flutter errors or crashes in the log.
- **Not tested:** a finished round or challenge on the phone, saving the reward to the real database, live update after a real round, offline, a real day change, the locked screen on the phone, portrait, English and TalkBack on the phone, sound (not listened to), release build.
- **Owner's checks (2026-11-29):** the AI listed six: Home updating after a round (and the next unit unlocking on the third pass), the challenge rewarding +40 once, `challengeDate` in the Firebase console, portrait, English and a locked lesson, an offline round syncing later, and the challenge's sound. The owner answered "Todo funcionó" (everything worked), without details per item; the AI didn't observe these checks. No change to the listed defaults was requested. Phase 9 marked Done; docs only, no code changes, nothing committed. Still not tested: a real day change on the phone, TalkBack, release build.

## 2026-11-29 — Phase 10: profile, stats and friends

- **Prompt (exact):** "Implementa solo la Fase 10: perfil y estadísticas, códigos de amigo, solicitudes, clasificación semanal en tiempo real y eliminación de cuenta, según docs/DATA_MODEL.md, con pruebas de reglas. No cambies la lógica de los ejercicios. Muéstrame los cambios de reglas antes de desplegarlos."
- **Changed:** `firestore.rules` and rules tests; `features/friends/`; `features/profile/` (stats, account deletion, screens); EN/ES text; app tests; docs.
- **Outside "May touch":** `reauthenticate` and `deleteAccount` in `features/auth/` and removal of its temporary account card; the delete-account route; a destructive style on `PrimaryButton`; `SectionTitle`; the data timeout in `firestore_errors.dart`; the skill stats read (an offline empty answer is now an error). The unused placeholder view and its texts were removed.
- **Not changed:** exercise logic, audio, the application ID, Firebase. **Nothing deployed.** Nothing committed.
- **Departures from the data model** (document updated): the friend code is deleted first, not after the friendships, so no new request can arrive during deletion; both request names are checked against the friend code entries.
- **Decisions the plan didn't cover** (in Product and the data model): weak spot threshold and limit; ties in the ranking; how the 30 limit counts; no confirmation before sending; no notification of new requests.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 422 passed (349 before). Rules tests: 156 passed (99 before). `flutter build apk --debug`: built. Mutation checks: all 25 new rule checks and 12 app protections were caught in the end.
- **Corrections:** two rule checks and one app test first proved nothing (the deletion test finished before the profile sync could run); tests were fixed. A stray `cat >` in the AI's script waited for input, so a command hung until it was stopped, and the test files were written again; no project code was affected. An older rules test expecting friendships to be closed was replaced.
- **Not tested:** anything on a phone or against the real project; two real accounts; the Firestore repositories (`FirestoreFriendsRepository`, `FirestoreAccountDataStore`, the skill stats change) and the Firebase password confirmation and account deletion, which tests replace with fakes; real offline behavior; TalkBack; release build.
- **Deployment (2026-11-30):** the AI showed the rules changes and the owner answered "Apruebo". After checking the file hadn't changed (SHA-256 `0314f74e…5f2b`), it ran `firebase deploy --only firestore:rules --project finalproject-c2ca1`: compiled and released. Nothing else in Firebase was changed. The deployed rules haven't been exercised by the app yet.
- **Owner's checks (2026-11-30):** the AI listed six: a request between two accounts, the live ranking after a round, decline, cancel and remove on both accounts, profile stats (also Spanish, English and landscape), offline sending, and deleting a throwaway account with a console check. The owner answered "Funciona". No detail per check, nor whether two devices or the console method was used; the AI saw neither the phone nor the console. Phase 10 marked Done; docs only, no code changes, nothing committed. Still not tested: TalkBack and the release build.

## 2026-11-30 — Phase 11: polish

- **Prompt (exact):** "El nombre: NoteGym o Note Gym, lo dejo a tu discreción / Implementa solo la Fase 11: nombre final, ícono y splash, animaciones, hápticos, estados de carga/vacío/error, accesibilidad y revisión de textos EN/ES en todas las pantallas. No agregues funciones nuevas." (two lines).
- **Interruptions:** the owner first sent the same phase with the name "Note Trainer", then interrupted while the AI was still reading and sent this one. Nothing had been changed.
- **Name:** NoteGym, one word.
- **Changed:** `appName` and Android label; original icon (beamed notes as a barbell) with its generator; dark native splash; logo on splash, Log in and Home; motion and haptics (see Design); screen headings, announced errors, labeled spinners; red confirm button when removing a friend; EN/ES wording (login subtitle, note reading score, several Spanish messages, lowercase clef names inside sentences); license entries now use only proper names, which were untranslated English before.
- **Removed:** the debug component gallery, its route, its 14 strings and its test. The music demo and the debug unlock switch stay, both debug-only.
- **Not changed:** game rules, data model, `firestore.rules`, Firebase, application ID, dependencies. Nothing deployed or committed.
- **Visual review:** temporary widget tests rendered the screens with fake data (not committed). Found and fixed: "NoteGym" split in two lines on Log in and Home, "+34 XP" and "Español" split, "clasificación" split on a narrow screen, and Spanish interval names split inside the lesson list. None of these made the overflow test fail.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 435 passed (422 before; one gallery test removed, 14 added). Both ARB files have the same 261 keys and placeholders, none unused. Debug and release APKs built. The first release build failed because its old incremental cache lost the moved splash drawing; after `flutter clean` both built.
- **Test changes:** older tests follow the new name and texts. The new accessibility test skips contrast on Registration after the AI confirmed that case was measured in the wrong place; a first reduced-motion assertion about running animations was too broad (it caught Material's own) and was removed. No mutation checks were run this phase.
- **Phone (debug build, adb):** installed over the existing app, keeping its data. Saw the native splash and Home with the new logo and name, in English; no fatal or Flutter errors in the filtered log. Nothing was tapped, so nothing was saved.
- **Not tested:** launcher and themed icon on the phone, the splash on Android 7–11, haptics and animations by hand, TalkBack, real airplane mode, large text on the phone, other screens or Spanish on the phone, installing the release APK. Rules tests weren't run, since rules didn't change.
- **Noticed, not changed:** the release build warns that fonts for `cupertino_icons` weren't found; the AI didn't trace what references them.
- **Owner's approval (2026-11-30):** the AI's report listed six phone checks (launcher and themed icon; haptics and animations, also with animations removed; the unlock animation; every screen in both languages with large text; airplane mode; TalkBack) and the decisions to review (title text limit, removed gallery). The owner answered "Todo aprobado". No detail per check; the AI didn't observe them. Phase 11 marked Done; docs only, no code changes, nothing committed. The release APK still hasn't been installed.

## 2026-11-30 — Planning Phase 11B: melody practice

- **Prompts (exact):** "Me gustaría hacer un agregar un modo de práctica: Melodía (este es libre, no se tiene que desbloqear) / Básicamente es un modo de lectura pero leyendo una pieza real, podemos incluir un catalogo con unas cuantas piezas guardadas en la db (quizas). Qué piensas?" (two lines), then "Bien. Podemos meter las melodías de Ocarina of Time?" and "Está bien".
- **Advice given:** bundle the catalog instead of using Firestore; no timer, XP or saving; treble only; rhythm not graded; a multi-note staff is the main work. Against the Ocarina of Time melodies (no license; not legal advice), with public domain pieces and originals instead.
- **Decision:** the AI took "Está bien" as approval of all of it, including the mix of pieces.
- **Changed:** docs only (Phase 11B in the plan, rules in Product). No code. Nothing committed.

## 2026-11-30 — Phase 11B, step 1: staff and one piece

- **Prompt (exact):** "Implementa solo la Fase 11B, paso 1: modo libre Melodía según docs/PRODUCT.md, con un pentagrama de varias notas y una sola pieza (Himno a la alegría): escuchar y practicar nota por nota. No agregues el catálogo, XP ni cambies Firestore, las reglas o los otros ejercicios."
- **Before starting:** the owner had committed Phase 11 (`fc7b411`); the 11B planning docs were uncommitted.
- **Changed:** `core/music/melody.dart`; `PianoPlayer.playTimed` (additions only); a new multi-note staff; `features/melody/`; a Home card; the route; EN/ES text; tests; [Melodies](MELODIES.md) and other docs.
- **Not changed:** catalog, XP, saving, Firestore, rules, other exercises, the one-note staff, dependencies. Nothing deployed or committed.
- **Decisions the plan didn't cover:** C major, so no key signature or accidentals were built; after a wrong key the right one is shown; the piano is off while listening; the summary counts notes right on the first try; leaving midway asks first.
- **Visual review:** temporary renderings (not committed) in Spanish and English, normal and 2× text, narrow and landscape. Found and fixed: at 2× in landscape the title pushed the first line behind the piano. The renderings used an account without a profile, so they missed that the Home card sat between the progress and the daily challenge; the phone showed it. Fixed, with an order test.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 470 passed (435 before). Debug and release APKs built. Both ARB files have the same 278 keys, none unused. Thirteen deliberate errors: twelve were caught. The one that survived was a counter against stale playback results, a case the screen can't produce; the code was removed.
- **Phone (debug build, adb, Spanish, portrait):** the Home order after the fix, and the piece's opening screen with three readable lines; no fatal or Flutter errors in the filtered log. The AI tapped only the Melody card, plus one scroll on Home, and left the app on the piece.
- **Not tested:** anything by ear (tune, rhythm, delay, the low G), key presses and Listen on the phone, landscape, large text and English on the phone, TalkBack, leaving during playback on the phone, installing the release APK. The tune wasn't compared with a score. Rules tests weren't run, since rules didn't change.

## 2026-11-30 — Closing Phase 11B, step 1

- **Prompt (exact, first line; the second was the step 2 prompt):** "Cierra el paso 1 de la fase 11b, luego haz el commit sin quedar como coautor"
- **Changed:** status in the plan and README; this entry. No code.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 470 passed.
- **Not confirmed:** the owner reported no result for the listed phone checks, so step 1 is closed on their request, not on observed evidence.
- **Commit:** made at the owner's request, without a co-author line.

## 2026-11-30 — Phase 11B, step 2: catalog

- **Prompt (exact, second line of the same message):** "Implementa solo la Fase 11B, paso 2: catálogo de Melodía dentro de la app, según docs/PRODUCT.md, con 3 o 4 piezas de dominio público y 1 o 2 originales, documentando el origen de cada una. No uses Firestore ni agregues XP."
- **Changed:** the catalog (four new pieces), a list screen and a route per piece; the multi-note staff (3/4, dotted half, key signature, accidentals, fewer bars a line when needed); EN/ES text; tests; [Melodies](MELODIES.md) and other docs.
- **Not changed:** Firestore, rules, data model, XP, saving, other exercises, the one-note staff, audio playback, dependencies. Nothing deployed.
- **Decisions the plan didn't cover:** three public domain pieces and two originals; *Greensleeves* left out (pickup, 6/8, sixteenths); the minuet keeps G major with a key signature; the mountain king is in A minor; originals are labeled "composed with AI". The Home card's text now says "short pieces", since not all are existing works. The summary goes back to the list, not to Learn. No credits entry was added: each piece shows its composer, and none comes from a licensed file.
- **Sources:** notes typed from the AI's knowledge, or composed by it. Web searches only for authorship and dates (links in Melodies). One search summary reported text aimed at AI assistants on a mirror page; that page wasn't used.
- **Found and fixed:**
  - Going straight from one piece to another with `go` kept the earlier piece's practice and scroll. A 2× text test that jumps between pieces failed; the AI first wrote a test that entered with `push`, which didn't reproduce it, then confirmed the reused state by logging. The corrected test failed before the fix. The app's own screens always pass through the list, so no button reached it.
  - Some beams reached the edge of their line, because the height was measured note by note. Seen in temporary renderings, covered by a new test that failed before the fix.
  - Ledger lines of neighboring low notes nearly joined in landscape; they're now a little shorter, also in *Ode to Joy*.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 515 passed (470 before). Debug and release APKs built; the release one asks for the same four permissions.
- **Visual review:** temporary renderings (not committed): the list, the four new pieces in portrait and the mountain king in landscape, in Spanish.
- **Phone (debug build, adb, Spanish, portrait):** Home, the list, and the opening screens of the mountain king and the minuet; no fatal or Flutter errors in the filtered log. The AI launched the app, opened the card and the two pieces and went back once. The phone was muted and its settings weren't changed.
- **Not tested:** any piece by ear, tune accuracy against a score, resemblance of the originals to other music, key presses and **Listen** on the phone, the other three pieces on the phone, landscape, large text and English on the phone, TalkBack, installing the release APK. Rules tests weren't run, since rules didn't change.
- **Not committed:** the commit request covered step 1 only.


## 2026-11-30 — Phase 11B: Morning Mood

- **Prompt (exact):** "Add edvard grieg morning mood from peer gynt"
- **Changed:** the piece and its EN/ES texts; 6/8 in the melody model and multi-note staff (eighths beamed in threes); tests; docs. Nothing in Firestore, rules, XP, dependencies or other exercises.
- **Decisions:** C major instead of E major; the 4-bar opening theme written twice; the second bar's sixteenth notes replaced by two eighths; listed after the other natural-note pieces. Four public domain pieces now.
- **Sources:** notes typed from the AI's knowledge, **not compared with a score**. A web search confirmed E major and 6/8.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 523 passed. Debug and release APKs built. One temporary rendering (English, portrait, not committed). The debug build was installed on the phone.
- **Not tested:** the piece by ear, and its screen on the phone. Not committed.

## 2026-11-30 — Closing Phase 11B

- **Prompt (exact):** "Everything works"
- **Changed:** status in the plan, README and Melodies; this entry. No code, so tests weren't run again.
- **Not confirmed:** no detail per check or piece. The AI didn't observe the checks, and no tune was compared with a score. Not committed.

## 2026-11-30 — Phase 12: OWASP review

- **Prompt (exact):** "Implementa solo la Fase 12: audita la app contra OWASP Mobile Top 10 usando docs/SECURITY.md, presenta los hallazgos, corrígelos, configura la firma de release y compila con ofuscación. No agregues funciones nuevas."
- **Questions asked:** who creates the release key (answer: the AI) and whether to fix invisible characters in names (answer: fix and test; deployment needs separate approval).
- **Presented:** nine findings before fixing them ([Security](SECURITY.md#findings-log-phase-12)).
- **Changed:** release signing; manifest (backups, cleartext) and data extraction rules; Gradle checksum; display name check in app and `firestore.rules`; clearing the offline copy after account deletion; npm override; tests; docs. A new 4096-bit key in `~/keys/notegym/` with a random password that wasn't printed; `android/key.properties` (ignored).
- **Not changed:** features, design, dependencies of the app, application ID, Firebase console. Nothing deployed or committed.
- **Corrections during the phase:** a first edit wrote the invisible characters literally into the Dart pattern and two tests; `flutter analyze` flagged it, and they were replaced with `\u` escapes and checked. A first check of the build without a key used the wrong JDK and failed for that reason; it was repeated with Flutter's.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 525 passed (523 before). Rules tests: 170 passed (156 before); 14 fail with the previous rules. Release (obfuscated, signed) and debug builds. APK inspected with `apksigner`, `aapt2`, `readelf` and `strings`.
- **Read-only requests to the Firebase project:** SHA fingerprint list, password policy, and `createAuthUri` for a made-up `example.com` address.
- **Not tested:** the release APK on the phone (not installed, since the debug app would have to be removed first), sign-in and sync with it, clearing the offline copy on a device, backup behavior, network traffic. The API key restriction and the rules deployment are pending.

## 2026-11-30 — README for version 1.0.0

- **Prompt (exact):** "FInally, imprve the readme so it accurately reflects the finished state of the first version of the app, and is dsscriptive enough for my teacher"
- **Changed:** `README.md` rewritten (status and pending security steps, assignment requirements, features, how to try the app, structure, data and security, testing); the outdated opening note and feature folder list in [Architecture](ARCHITECTURE.md); this entry. No code, rules or Firebase changes. Nothing committed.
- **Status wording:** features are described as complete; Phase 12 stays in progress, since nothing shows its pending steps were done.
- **Checks:** `flutter analyze`: no issues. `flutter test`: 525 passed. Rules tests (emulator): 170 passed.
- **Not tested:** the README's clone and run steps on a clean computer, the suggested tour on a phone, and how GitHub renders the page. No app screenshots were added.

## 2026-11-30 — README screenshots

- **Prompt (exact):** "Include screenshots of the app so one can get a good idea just from there"
- **Changed:** `tool/screenshots/screenshots_test.dart` (new); 14 images in `docs/screenshots/`; a screenshot gallery in `README.md`, replacing the design mockup there; this entry. No app code.
- **Decision:** rendered from the app's screens with an invented user, sample data and fakes, not captured on the phone. The phone was connected but another app was in the foreground, and real captures could have put personal data in the repository. The AI only read the device list, the foreground window name and the installed app's package details. The README says how the images were made.
- **Corrections:** the first results image showed a round waiting to sync; the script now confirms the fake save. Added scrolled shots of the lesson path and weak spots.
- **Checks:** the script rendered all 14 images, and the AI looked at them. `flutter analyze` and `flutter test` results are in the final report of this session.
- **Not tested:** how GitHub displays the gallery. Nothing committed.
