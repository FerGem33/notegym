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
