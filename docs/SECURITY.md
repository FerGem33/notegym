# Security review (OWASP Mobile Top 10, 2024)

Controls are applied during development and audited in Phase 12. **Audited on 2026-11-30.** The audit was a review of the code, rules, merged release manifest and APK, Git history and some read-only checks of the Firebase project. It wasn't a penetration test, and no network traffic was captured. Mark an item done only with evidence (test, file, command output or screenshot).

**Still open:** restrict the API key (M1), deploy the new rules (F6), and check the signed release on the phone.

| Risk | Planned control | Phase | Status | Evidence |
|---|---|---|---|---|
| M1 Improper credential usage | No secrets in code or Git; passwords handled only by Firebase Auth; restrict the Android API key to the package name and SHA fingerprints, then confirm sign-in still works | 2, 12 | Pending: API key not restricted (F3) | No private key or signing password pattern in Git history (`git log --all -p` search for private key blocks, `storePassword=` and `"private_key"`: 0; no keystore, `.env`, `key.properties` or service account file ever committed). The API key in `firebase_options.dart` identifies the app and isn't a secret. On 2026-11-30 it answered HTTP 200 to a request from the computer without Android app headers, and `firebase apps:android:sha:list` showed no fingerprints. |
| M2 Inadequate supply chain security | Few, maintained dependencies; commit `pubspec.lock`; check outdated packages and asset licenses | All, 12 | Done | `pubspec.lock` committed; `flutter pub get` reported no advisory, retraction or discontinued package. Newer patch or minor versions exist for `flutter_soloud`, `go_router` and `material_ui`; not updated, since no advisory was reported and audio and UI would need new phone checks. Gradle checksum pinned (F8). `npm audit` in `firebase-tests/`: 0 after F9. The release APK holds the Inter, Bravura and piano license files and `NOTICES`. Xiph downloads stay disabled. |
| M3 Insecure authentication/authorization | Password policy in app and Firebase; email enumeration protection; generic sign-in errors; per-user rules with allow and deny tests | 2, 3, 10 | Done | Password policy read again on 2026-11-30: `ENFORCE`, 8–4096, lowercase and number, matching the app. A `createAuthUri` request for a made-up address returned no `registered` field, which matches email enumeration protection being on (an indirect check; the console wasn't seen). Rules deny by default; 170 emulator tests pass. Registration still reveals a used email (A2). |
| M4 Insufficient input/output validation | Validate email, password, display name and friend code in the app; validate types, lengths, ranges and allowed fields in rules | 2, 3, 10 | Pending: deploy the F6 rules | App validators and rules check types, lengths, formats, ranges and allowed fields. The only outside inputs found besides forms are the route IDs, checked against fixed lists. In the release engine of Flutter 3.50.1 (source read), a `route` extra from another app and engine flags are ignored, and a deep link needs an `intent-filter`, which `MainActivity` doesn't declare. F6 fixed and tested, not deployed. |
| M5 Insecure communication | Firebase HTTPS/TLS; no cleartext traffic or custom certificate bypass | 12 | Done | `usesCleartextTraffic="false"` in the release APK (F7). No `http://` address, custom `HttpClient` or certificate callback in `lib/`. All network traffic from app code goes through the Firebase SDKs. No certificate pinning (A6). |
| M6 Inadequate privacy controls | Minimum data; email not copied to Firestore; the app shows friends only name and weekly XP (the rules also let them read the friend code and week); account deletion; mic permission only if the stretch mode is built, asked on first use with an explanation | 10, 12, 13 | Done; offline-copy clearing not yet checked on the phone | No analytics or advertising ID permission; no microphone. Email stays in Firebase Auth. Backups off (F2). Account deletion removes the data in the [data model](DATA_MODEL.md#account-lifecycle) and now clears the offline copy (F5). Friend code readable by friends (A3). |
| M7 Insufficient binary protections | Release build with `--obfuscate --split-debug-info`; keep symbol files private; consider App Check | 12 | Done; App Check not added (A4) | Built with `--obfuscate --split-debug-info=build/symbols`. `libapp.so` (arm64) has 145 strings containing `package:final_proyect` without obfuscation and 0 with it; the sample class names checked disappear too. The build warns about unobfuscated DWARF data, but `readelf -S` shows no `.debug_*` section in any `.so` of the APK (three ABIs). R8 runs (`mapping.txt`). Symbols, mapping and APK are kept outside the repository. |
| M8 Security misconfiguration | Rules deny by default; release signing with a private key, not the debug key; no debug flags; review manifest permissions and app backup | 3, 12 | Done | Signed with a private RSA 4096 key: `apksigner verify` shows `CN=NoteGym`, certificate SHA-256 `bf2e01034f51d480cead2d8d168f8aa6af4e998dea42127ff85eeb3335c07f5b`. A release build without `key.properties` stops; a debug build still works. Release manifest: no `debuggable` or `testOnly`; the same four permissions as before. Exported besides the launcher: Firebase Auth's two browser callback activities, and a Google sign-in service and AndroidX profile receiver, both behind a permission. The demo route and the debug log messages searched for aren't in `libapp.so`. Rules deny by default. |
| M9 Insecure data storage | Only language in `shared_preferences`; no passwords or tokens stored by app code; review the Firestore offline cache and clear user data on sign-out if needed | 2, 12 | Done; see F5 and A5 | App code stores only the language in `shared_preferences`; no passwords or tokens. Password fields turn off suggestions and keyboard learning. Firebase keeps the session and Firestore its offline copy in app-private storage, now excluded from backups (F2). |
| M10 Insufficient cryptography | No custom cryptography; use platform and Firebase protections; friend codes from a secure random generator | 10, 12 | Done | No custom cryptography. Friend codes use `Random.secure()`; the other `Random` uses only pick questions. Release key: RSA 4096, SHA-256 with RSA, valid to 2054. |

**Logging:** never log passwords, tokens, emails or full user documents. Remove debug logging from release.

## Evidence collected during development

Notes from earlier phases, kept as history. The table above has the Phase 12 results.

| Risk | Phase | Observation |
|---|---|---|
| M2 | 1 | Added `flutter_riverpod`, `go_router`, `shared_preferences`, `intl`, `flutter_localizations` and, for tests, `shared_preferences_platform_interface`; removed the unused `cupertino_icons`. `pubspec.lock` updated. Inter 4.1 comes from its official GitHub release under OFL 1.1 (`assets/fonts/Inter-LICENSE.txt`). |
| M8 | 1 | The component screen's route and button exist only when `kDebugMode` is true. Not yet checked in a release build. |
| M9 | 1 | App code stores only the `language` preference (`lib/core/settings/language_store.dart`, allow list). The one new log message is debug-only and contains no data. |
| M1 | 2 | Passwords go only to Firebase Auth (`features/auth/data/`). No new keys or secrets. |
| M2 | 2 | Added `firebase_auth` 7.1.0. Review the release permission list in Phase 12 (seen on 2026-11-28: `INTERNET`, `ACCESS_NETWORK_STATE`, `READ_GSERVICES`, and the app's own receiver permission). |
| M3 | 2 | Firebase's published password policy, read on 2026-11-28 from the Identity Toolkit `passwordPolicy` endpoint: enforced, 8–4096 characters, lowercase and number required. The app checks the same rules (`validators.dart`, `validators_test.dart`). Wrong email and wrong password map to one message (`auth_error_mapper_test.dart`). Reset shows the same confirmation either way. Email enumeration protection: **reported enabled by the project owner**; not checked by the AI. |
| M3 | 2 | Redirects covered by `auth_redirect_test.dart`. They control navigation only; data protection needs rules (Phase 3). |
| M4 | 2 | Email, display name (2–24 characters, no control characters) and password are validated in the app. |
| M9 | 2 | App code stores no passwords or tokens; Firebase Auth keeps the session. Password fields turn off suggestions, autocorrect and keyboard learning, even while visible. Auth logging is debug-only and has no emails or error messages. |
| M3 | 2 | Phone (2026-11-28, owner's screenshot): Reset shows the neutral confirmation. The owner reported that recovery works. |
| M3 | 2 | Phone (2026-11-28, owner's screenshots): a wrong password gives the generic "Incorrect email or password."; registering an existing email says the account already exists. |
| M3 | 3 | `firestore.rules` denies by default; owner-only profiles and skill stats; friend codes can be fetched one at a time by signed-in users, never listed; friendships closed. 84 emulator tests cover allowed and denied access. A mutation check disabled 35 individual checks one at a time and each made at least one test fail. Deployed to `finalproject-c2ca1` on 2026-11-28 after the owner's approval (`firebase deploy --only firestore:rules`; file SHA-256 `f56c6e59…c2bc`). |
| M4 | 3 | The rules check exact fields, types, name format, date, week and code formats, and counter limits (same tests). Client-calculated XP remains a known limit. |
| M2 | 3 | Added `cloud_firestore` 7.2.0. Rules tests use `@firebase/rules-unit-testing` and `firebase` (`firebase-tests/package-lock.json`). `npm audit` on 2026-11-28: 5 high, from `@grpc/grpc-js` under the test tooling's `firebase` package. It isn't part of the app and the tests only reach a local emulator. The offered fix downgrades `firebase` (breaking), so it wasn't applied; recheck in Phase 12. |
| M10 | 3 | Friend codes use `Random.secure()` (`friend_code.dart`). |
| M9 | 3 | Firestore keeps its default offline cache, which can hold the user's own profile after sign-out. Review in Phase 12. Data error logs contain only the error kind. |
| M2 | 4 | No new packages. Added Bravura (`assets/fonts/Bravura.otf`, unmodified, SHA-256 `cdf0f893…5f3b`) from its official repository under OFL 1.1, with the license bundled. |
| M8 | 4 | The staff and piano demo route and button exist only when `kDebugMode` is true. Not yet checked in a release build. |
| M2 | 5 | Added `flutter_soloud` 5.4.0. Its build hook, by default, downloads prebuilt Ogg/Opus/FLAC libraries from GitHub; no checksum check was found in `hook/build.dart`. Disabled with `no_xiph_libs: true`: after test, debug and release builds no prebuilt folder existed and the release APK held no Xiph libraries. Revisit if the setting changes. |
| M2 | 5 | Piano samples: CC BY 3.0, checked in the source repository's `LICENSE` and `README.md` at commit `3382bf9`; credit in the app, README and `assets/audio/piano/CREDITS.md`. |
| M6, M8 | 5 | Audio adds no permissions (release APK, `aapt2 dump permissions`: the same four as in Phase 2); no microphone access. |
| M3 | 6 | Round saving needed no rules change (`firestore.rules` unchanged since deployment). Emulator tests apply the app's writes (shared fixture), and check that another user is denied and that a rejected batch changes nothing. |
| M4 | 6 | The app caps a round at 200 XP, matching the rules; a test shows 201 rejects the whole batch. XP is still calculated on the phone (known limit). |
| M9 | 6 | Rounds waiting to sync are kept by Firestore's offline store; app code adds no storage of its own. |
| M3, M4 | 7 | No rules change (`firestore.rules` unchanged since deployment). New emulator tests save the heaviest interval round (ten skills with all twelve confusion counts), both new and updated, and check that a chord can't be counted as an interval confusion. On the real database, the owner reported that the listed checks, including the confusion counts, work; the AI didn't see the console. |
| M3, M4 | 8 | No rules change (`firestore.rules` unchanged) and no new packages. New emulator tests save a chord round (four skills with all four confusion counts), both new and updated, and check that an interval can't be counted as a chord confusion. On the real database, the owner reported that it works after the AI listed the checks, including the confusion counts; the AI didn't see the console. |
| M3, M4 | 9 | No rules change (`firestore.rules` unchanged) and no new packages. New emulator tests accept the app's daily challenge write (shared fixture) and reject a `challengeDate` that isn't a date. Lesson locks and the once-a-day reward are app logic, not access control: the rules don't enforce either (known limits in the data model). The AI didn't run it against the real database; after being asked to complete the challenge and check `challengeDate` in the Firebase console, the owner reported that everything worked (2026-11-29). |
| M8 | 9 | The unlock-all switch is shown and read only when `kDebugMode` is true. The staff and piano demo no longer has a button; its debug-only route remains. Not yet checked in a release build. |
| M3 | 10 | New rules, deployed to `finalproject-c2ca1` on 2026-11-30 after the owner's approval (`firebase deploy --only firestore:rules`; file SHA-256 `0314f74e…5f2b`): friendships readable, listable and deletable by members only; created only by a member as requester, `pending`, with both real names; only the recipient can accept, changing only status and time; public profiles readable by the owner and accepted friends only. `firebase-tests/friendships.test.js` covers strangers, signed-out users, pending requesters, former friends and the deletion sequence; 156 emulator tests pass. A mutation check disabled 25 new checks one at a time; two first survived (a repeated third member, a code owned by someone else), tests were added, and then all 25 were caught. |
| M4 | 10 | Friend codes are normalized and checked against the alphabet before any request (`friendship_test.dart`). The rules check exact fields, sorted pair ID, names and server times. |
| M6 | 10 | Account deletion built, with password confirmation. Tests cover the order, a failure at each step followed by a retry, and a wrong password deleting nothing (`delete_account_test.dart`, `profile_screen_test.dart`; the same operations pass the rules in the emulator). The AI didn't run it against the real project; after it listed the checks, including deleting a throwaway account and looking in the console, the owner reported that it works (2026-11-30, no detail per check). Limits (second signed-in device, local cache, friend code readable by friends) are in the [data model](DATA_MODEL.md#known-limits). |
| M2 | 10 | No new packages. |
| M8 | 11 | The debug component gallery was removed. The debug unlock switch and the unlinked music demo route remain, both behind `kDebugMode`. A release APK built (still signed with the debug key, O2) declares the same four permissions as in Phase 2 (`aapt2 dump badging`). It wasn't installed or run. |
| M2 | 11 | No new packages. The icon is original art drawn by `tool/app_icon/generate.py`. |
| M2 | 11B | No new packages. The bundled melody and its origin are recorded in [Melodies](MELODIES.md). |
| M6, M9 | 11B | Melody practice reads and stores nothing and adds no permission (release APK checked with `aapt2 dump permissions`: the same four). `firestore.rules` unchanged. |
| M2 | 11B step 2 | No new packages or assets. Every bundled piece has a recorded origin in [Melodies](MELODIES.md), with its limits. |
| M4 | 11B step 2 | The one new outside input is the piece ID in the route: it's only looked up in the bundled list, and an unknown one shows the not-found screen (tested). |
| M6, M9 | 11B step 2 | The catalog is in the app's code; nothing is read from or saved to Firestore or the phone. The release APK asks for the same four permissions (`aapt2 dump permissions`). `firestore.rules` unchanged. |

Known trade-off, accepted in Phase 12 (A2; seen against the real Firebase project): Registration says when an email already has an account, because Phase 2 requires a clear duplicate message. So that screen can reveal whether an email is registered, even though Log in and Reset don't.

## Things noticed on 2026-11-28 (not yet an audit)

| # | Observation | Action | Phase |
|---|---|---|---|
| O1 | The Firestore database exists; its rules were not checked | **Update 2026-11-28:** the project owner reported completing the Phase 2 prerequisites, which include this check. The AI never saw the earlier rules. **Closed on 2026-11-28:** Phase 3's tested rules replaced them | Before 2 |
| O2 | The release build is signed with the debug key (`android/app/build.gradle.kts`) | Set up a private release key. **Closed on 2026-11-30** (F1) | 12 |
| O3 | The main Android manifest declares no `INTERNET` permission. A dependency may add it when merged | **2026-11-28:** the release APK does declare it (`aapt2 dump permissions`). Still to check: that a release build reaches Firebase on the phone (**still open** after the Phase 12 build) | 2, 12 |

## Findings log (Phase 12)

Severity is the AI's judgment for this app.

| ID | Risk | Finding | Severity | Fix or accepted risk | Verified by |
|---|---|---|---|---|---|
| F1 | M8 | The release was signed with the debug key (`apksigner`: `CN=Android Debug`) | High | **Fixed:** private key outside the repository; `key.properties` ignored by Git, mode 600; release builds stop without it | `apksigner verify`; Gradle build with the file moved away |
| F2 | M9, M6 | `allowBackup` wasn't set, so Android could back up or transfer app storage, which holds the session and offline copy | Medium | **Fixed:** `allowBackup` and `fullBackupContent` off; `data_extraction_rules.xml` excludes cloud backup and device transfer | `aapt2 dump xmltree` of the release APK. No backup was attempted |
| F3 | M1 | The Android API key accepts requests that don't come from the app; no SHA fingerprints registered | Medium | **Open, manual:** register the fingerprints and restrict the key (steps below) | Before: HTTP 200 without app headers |
| F4 | M7 | The release wasn't obfuscated | Medium | **Fixed:** obfuscated build with separate symbols | String comparison of `libapp.so` with and without |
| F5 | M9, M6 | After account deletion, the Firestore offline copy kept the data | Medium-low | **Fixed in code:** after the account is deleted, Firestore stops and clears its offline copy. Best effort; it also drops anything else still waiting to sync on that phone | Widget tests with a fake: only after success, and a failure doesn't block sign-out. **The real clear, and signing in again without restarting, aren't checked on a phone** |
| F6 | M4, M3 | Names shown to friends allowed invisible and text-direction characters, so one name could imitate another | Low | **Fixed, rules not deployed:** both app and rules reject U+061C, U+180E, U+200B, U+200E, U+200F, U+2028–U+202E, U+2060–U+2064, U+2066–U+2069 and U+FEFF. Joiners stay. Look-alike letters and other blank characters are still possible | `validators_test.dart`; emulator tests (the 14 new cases fail with the previous rules) |
| F7 | M5 | Blocking unencrypted traffic relied on the platform default | Low | **Fixed:** declared in the manifest | `aapt2 dump xmltree` |
| F8 | M2 | The Gradle download wasn't verified | Low | **Fixed:** `distributionSha256Sum`, from services.gradle.org; it matches the local download | `sha256sum`; release and debug builds |
| F9 | M2 | `npm audit`: 5 high from `@grpc/grpc-js` in the rules test tools (not part of the app) | Low | **Fixed:** npm `overrides` to `^1.14.4` (1.14.7) | `npm audit`: 0; 170 rules tests pass |

### Accepted risks

| ID | Risk | Accepted because |
|---|---|---|
| A1 | XP, streak, lesson locks and the daily reward are calculated on the phone and can be faked ([data model](DATA_MODEL.md#known-limits)) | Preventing it needs server code; only a class leaderboard among accepted friends is affected |
| A2 | Registration says when an email already has an account | Phase 2 requires a clear duplicate message. Log in and Reset don't reveal it |
| A3 | Accepted friends can read the whole public profile, including the friend code; former friends can send a request again | See the data model; a request still needs acceptance |
| A4 | No Firebase App Check | Play Integrity is aimed at apps distributed through Google Play, and this one isn't. Rules protect the data |
| A5 | Signing out keeps the Firestore offline copy, which can hold the user's profile | Clearing it would lose rounds waiting to sync. It's in app-private storage, excluded from backups; the app only asks for the signed-in user's own paths. Reading it needs a compromised phone |
| A6 | No certificate pinning, root or tamper detection, or screenshot blocking | Beyond what this app's data justifies; pinning Google endpoints risks breaking the app |
| A7 | `libapp.so` contains one local build path (`file:///home/<user>/…/dart_plugin_registrant.dart`), which shows the computer's user name | Added by the Flutter build; no secret. Building from a neutral folder would avoid it |

Also known: account deletion and a second signed-in device ([data model](DATA_MODEL.md#known-limits)).

### Manual steps for F3

1. Firebase console → Project settings → the Android app → add both SHA-1 and SHA-256 of the release key (`keytool -list -v -keystore <keystore> -alias notegym`). The release certificate's SHA-1 is `04:4F:5C:95:3F:FA:79:2F:59:58:21:58:B1:1C:09:6B:23:61:F5:66`.
2. Google Cloud console → APIs & Services → Credentials → the Android API key → Application restrictions → **Android apps**. Add `fernando.lopez.final_proyect` with the release SHA-1, and again with the debug SHA-1 (`keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android`) so debug builds keep working.
3. Wait a few minutes. Check on the phone: sign in, a round that syncs, and **the password reset email's link**. That page opens in a browser and may use the same key; if it stops working, the restriction has to be reconsidered (for example, a separate key).
4. Confirm that a request without the app headers is now refused (HTTP 403).
