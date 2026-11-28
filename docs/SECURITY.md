# Security review (OWASP Mobile Top 10, 2024)

Controls are applied during development and audited in Phase 12. **Everything below is pending: no audit has been done.** Mark an item done only with evidence (test, file, command output or screenshot).

| Risk | Planned control | Phase | Status | Evidence |
|---|---|---|---|---|
| M1 Improper credential usage | No secrets in code or Git; passwords handled only by Firebase Auth; restrict the Android API key to the package name and SHA fingerprints, then confirm sign-in still works | 2, 12 | Pending | |
| M2 Inadequate supply chain security | Few, maintained dependencies; commit `pubspec.lock`; check outdated packages and asset licenses | All, 12 | Pending | |
| M3 Insecure authentication/authorization | Password policy in app and Firebase; email enumeration protection; generic sign-in errors; per-user rules with allow and deny tests | 2, 3, 10 | Pending | |
| M4 Insufficient input/output validation | Validate email, password, display name and friend code in the app; validate types, lengths, ranges and allowed fields in rules | 2, 3, 10 | Pending | |
| M5 Insecure communication | Firebase HTTPS/TLS; no cleartext traffic or custom certificate bypass | 12 | Pending | |
| M6 Inadequate privacy controls | Minimum data; email not copied to Firestore; friends only see name and weekly XP; account deletion; mic permission only if the stretch mode is built, asked on first use with an explanation | 10, 12, 13 | Pending | |
| M7 Insufficient binary protections | Release build with `--obfuscate --split-debug-info`; keep symbol files private; consider App Check | 12 | Pending | |
| M8 Security misconfiguration | Rules deny by default; release signing with a private key, not the debug key; no debug flags; review manifest permissions and app backup | 3, 12 | Pending | |
| M9 Insecure data storage | Only language in `shared_preferences`; no passwords or tokens stored by app code; review the Firestore offline cache and clear user data on sign-out if needed | 2, 12 | Pending | |
| M10 Insufficient cryptography | No custom cryptography; use platform and Firebase protections; friend codes from a secure random generator | 10, 12 | Pending | |

**Logging:** never log passwords, tokens, emails or full user documents. Remove debug logging from release.

## Evidence collected during development

Partial evidence for the Phase 12 audit. It doesn't close any row.

| Risk | Phase | Observation |
|---|---|---|
| M2 | 1 | Added `flutter_riverpod`, `go_router`, `shared_preferences`, `intl`, `flutter_localizations` and, for tests, `shared_preferences_platform_interface`; removed the unused `cupertino_icons`. `pubspec.lock` updated. Inter 4.1 comes from its official GitHub release under OFL 1.1 (`assets/fonts/Inter-LICENSE.txt`). |
| M8 | 1 | The component screen's route and button exist only when `kDebugMode` is true. Not yet checked in a release build. |
| M9 | 1 | App code stores only the `language` preference (`lib/core/settings/language_store.dart`, allow list). The one new log message is debug-only and contains no data. |

## Things noticed on 2026-11-28 (not yet an audit)

| # | Observation | Action | Phase |
|---|---|---|---|
| O1 | The Firestore database exists; its rules were not checked | **Check the Firebase console now.** If they allow open access, close them without waiting for Phase 3 | Before 2 |
| O2 | The release build is signed with the debug key (`android/app/build.gradle.kts`) | Set up a private release key | 12 |
| O3 | The main Android manifest declares no `INTERNET` permission. A dependency may add it when merged | Check that a release build can reach Firebase | 2, 12 |

## Findings log (Phase 12)

| ID | Risk | Finding | Severity | Fix or accepted risk | Verified by |
|---|---|---|---|---|---|
| | | | | | |

Known candidate for an accepted risk: client-calculated XP ([data model](DATA_MODEL.md#known-limits)).
