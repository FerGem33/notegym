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
