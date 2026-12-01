# Requirements

Final project for the mobile development class: an app built with **Flutter + Firebase**, fully vibe coded (AI 100%). Any topic is allowed. The Flutter project was already configured with Firebase.

## Original requirements (as given, in Spanish)

1. Firebase
2. Autenticacion usuario/contraseña
3. Firestore (Cloud Firestore) BD en RT (real-time)
4. Minimo 3 pantallas funcionales (Login, Registro, Funcionalidad principal)
5. IA 100%

## Professor's recommendations (as given)

1. No desarrollar en un solo prompt
2. Delimitar la IA
3. Plan por fases para la IA
4. Al final revisar el apego a las recomendaciones de OWASP
5. No Docker, No MVPs

## Mandatory opener prompt

> Actua como Senior Developer y experto en UI/UX y desarrolla una aplicacion movil, utilizando el proyecto actual, preconfigurado con firebase

## Traceability

Phases refer to the [development plan](DEVELOPMENT_PLAN.md). Update **Status** only when the proof exists.

| ID | Requirement | Phases | Proof expected | Status |
|---|---|---|---|---|
| R1 | Firebase | 1–3 | App initializes Firebase and uses Auth and Firestore | Done: the app initializes Firebase and uses Auth and Firestore; the owner confirmed on the phone and in the console |
| R2 | Email/password authentication | 2 | Register, log in and log out on a real phone | Done: on the phone, the owner confirmed log in and log out; a screenshot shows the registered account with its display name in Profile |
| R3 | Firestore in real time | 3, 6–10 | A leaderboard change on one account appears on another without refreshing | Done (owner's report): note reading saves to Firestore and shows progress from a live stream (confirmed by the owner); Phase 9's Home follows the same stream (live updates covered by automated tests; the owner reported that the phone checks worked); Phase 10 built the two-account ranking on live listeners (automated tests with fakes, plus an emulator test where a friend's listener receives new weekly XP); its rules are deployed, and the owner reported that the listed two-account checks work (2026-11-30; no detail on whether two devices were used, not observed by the AI, and no recording or screenshot kept) |
| R4 | At least 3 working screens | 2, 6–10 | Login, Registration and the exercises work | Done: Log in, Registration and note reading work on the phone (owner's checks). Interval training works too (owner's report). Chord training works too (owner's report) |
| R5 | 100% AI | All | [AI log](AI_LOG.md) and Git history | In progress |
| P1 | Not a single prompt | All | One log entry per phase | In progress |
| P2 | Constrain the AI | All | Each phase lists what may and must not be touched; [AI rules](../CLAUDE.md) | In progress |
| P3 | Phased plan | 0 | [Development plan](DEVELOPMENT_PLAN.md) | Done |
| P4 | OWASP review at the end | 12 | [Security](SECURITY.md) with evidence and findings | In progress: audit done on 2026-11-30 with evidence, findings and accepted risks; API key restriction, rules deployment and the release check on the phone are left |
| P5 | No Docker, no MVP | All, 11 | No Docker files; loading, empty and error states on every screen | In progress: the three exercises and Home have loading and error states, and Home covers a missing profile. Ranking and Profile now have loading, error, empty and offline states (automated tests; the owner reported that the Phase 10 phone checks work, though not every state was on that list). Phase 11 added the final name, icon and splash, motion, haptics and an accessibility and text pass, and removed the placeholder component gallery (automated tests and the AI's review of test renderings; after the AI listed the phone checks, the owner answered "Todo aprobado", without detail per check) |
