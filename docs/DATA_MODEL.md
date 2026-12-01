# Firestore data model

> Phase 3 implemented the profile documents, skill stat reads and `firestore.rules`. The rules were deployed on 2026-11-28. Phase 6 added progress writes. Phase 10 added friendships, friend access and account deletion; its rules were deployed on 2026-11-30 after the owner's approval. Phase 12 tightened the name check; **that change isn't deployed yet**. Field limits follow the defaults in [Product](PRODUCT.md).

**Conventions:** every listed field is required unless marked optional. Dates are `YYYY-MM-DD` text, and empty text means never. Name length is counted in UTF-16 units, as the rules count it, so an emoji counts as 2.

## Collections

### `users/{uid}` — private

| Field | Type | Validation |
|---|---|---|
| `displayName` | string | 2–24, no outer spaces, control characters, or invisible and text-direction characters ([list](SECURITY.md#findings-log-phase-12), F6); set at creation and never changes |
| `language` | string | `en` or `es` |
| `totalXp` | int | Starts at 0; never decreases, grows at most 200 per write |
| `streakCount` | int | 0 or more; stays, goes up by 1, or resets to 1 |
| `lastPracticeDate` | string | `YYYY-MM-DD`, local date |
| `dailyXp`, `dailyDate` | int, string | Same date: never decreases, grows at most 200 per write. New date: 0–200 |
| `challengeDate` | string | Last date the daily challenge was rewarded |
| `unitProgress` | map | Starts empty. Keys `treble`, `bass`, `accidentals`, `intervals`, `chords`; each 0–3 passing rounds |
| `createdAt` | timestamp | Server time; never changes |

Email stays in Firebase Auth and is not copied here.

### `users/{uid}/skillStats/{skillId}` — private

`skillId` is a stable, language-neutral ID (`SkillIds` in the app):

- Reading: `read_{treble|bass}_{note}`, where the note is a letter, an optional `s` (sharp) or `b` (flat) and an octave: `read_treble_A4`, `read_treble_Fs4`, `read_bass_Bb2`.
- Intervals: `interval_` + `m2 M2 m3 M3 P4 TT P5 m6 M6 m7 M7 P8`.
- Chords: `chord_` + `maj min dim aug`.

| Field | Type | Validation |
|---|---|---|
| `attempts`, `correct` | int | Only increase; `correct` ≤ `attempts` |
| `confusions` | map, optional | Wrong answer ID → count; only answers of the same kind, none for reading. Counts can't be lowered or removed |
| `updatedAt` | timestamp | Server time |

### `publicProfiles/{uid}` — shared with accepted friends

An accepted friend can read the whole document, including the friend code. The app shows friends only the name and weekly XP.

| Field | Type | Validation |
|---|---|---|
| `displayName` | string | Same rules as above; never changes |
| `friendCode` | string | 8 characters from `23456789ABCDEFGHJKMNPQRSTUVWXYZ`; never changes |
| `weekId` | string | For example `2026-W48`, UTC ISO week |
| `weeklyXp` | int | Starts at 0. Same week: never decreases, grows at most 200 per write. New week: 0–200 |

### `friendCodes/{code}` — lookup

`uid` and `displayName`, which must match the owner's public profile. The code comes from a secure random generator.

### `friendships/{pairId}`

`pairId` is the two user IDs, sorted and joined with `_`.

| Field | Type | Validation |
|---|---|---|
| `members` | list | Exactly two different IDs, sorted, matching `pairId` |
| `requestedBy` | string | The creator |
| `status` | string | `pending` or `accepted` |
| `names` | map | ID → display name, so a pending request can show who it is |
| `createdAt`, `updatedAt` | timestamp | Server time |

## Access rules

Everything not listed is denied. Rules also reject unknown fields, wrong types and invalid values. `allow read, write: if true` is forbidden.

| Path | Read | Create | Update | Delete |
|---|---|---|---|---|
| `users/{uid}` and `skillStats` | Owner | Owner | Owner, within limits | Owner |
| `publicProfiles/{uid}` | Owner and accepted friends, `get` only | Owner, with its code reserved in the same write | Owner, within limits | Owner, only if its code is gone after the write |
| `friendCodes/{code}` | Signed in: `get` only, **no `list`** | Owner of `uid`, only for the code in their own profile; code unused | Nobody | Owner |
| `friendships/{pairId}` | Members only (queries must filter by own ID) | A member, as requester, `pending`, with their own correct name | Only the non-requester, only `pending` → `accepted` | Either member |

A new request must have exactly the fields above, server times, and both names equal to each user's friend code entry. The rules find each entry through that user's public profile, so a user without a friend code can't send or receive requests. Accepting may change only `status` and `updatedAt`. An existing friendship can't be written over.

The profile and code rules check each other as they will be after the write (`getAfter`, `existsAfter`), so one user can't reserve many codes, including by deleting and recreating the profile.

## Queries and real-time listeners

- Own profile: one document listener.
- Friendships: `where('members', arrayContains: uid)`.
- Ranking: one listener on your public profile and one per accepted friend, sorted on the phone. A stale `weekId` counts as 0 XP. This avoids a query whose rules would need a friendship lookup for many documents at once.
- Skill stats: read each time the Profile tab is opened. Offline with nothing cached, Profile shows an error with retry instead of "no statistics".
- Friend changes (send, accept, decline, cancel, remove) are transactions, so they need a connection and are never queued. The code lookup always asks the server. These give up after 15 seconds.
- An empty friend list that comes only from the phone's cache is shown as "waiting for a connection", not as "no friends".

## Saving a round

One batch, so it applies completely or not at all (`planProgress` and `roundWrites`; Phases 7 and 8 reuse them):

| Document | Change |
|---|---|
| `users/{uid}` | `totalXp` increment; `streakCount` and `lastPracticeDate` set; `dailyXp` increment on the same date, otherwise set; `unitProgress.{unit}` set when a passing round advances it; `challengeDate` set when the round earns the daily challenge reward, whose XP is part of the increments |
| `publicProfiles/{uid}` | `weeklyXp` increment in the same week, otherwise set with the new `weekId` |
| `skillStats/{skillId}` | One merge per skill asked: `attempts`, `correct` and any `confusions` incremented; `updatedAt` server time |

Whether to add or start over is decided from the phone's copy of the profile, which includes rounds not yet synced. A batch queues offline and syncs later, even after a restart; the results don't wait for it. If the server rejects it, nothing changes and the app offers to retry. A rejection can happen if another device changed the streak or counters while this one was offline. If the app has restarted before the server answers, a rejection isn't reported.

## Account lifecycle

- **Create and repair:** one transaction creates whichever of `users`, `publicProfiles` and `friendCodes` are missing (`ensureProfileDocuments`). It runs after sign-up, on every sign-in and restored session, and after a language change, which it also saves. It waits for registration to finish. A transaction needs a connection, so an offline phone never overwrites a profile it couldn't check; network errors are retried with growing delays, and rejections wait for the next start.
- **Missing name:** the stored profile's name wins, then the account's name, then the name typed at registration if saving it failed. If none is valid (for example, the app closed during registration), the profile gets `Player-` and 4 random characters. Names can't be changed yet.
- **Delete:** confirm the password (a recent sign-in), then delete in this order: friend code, friendships, skill stats, public profile, user document, and finally the Auth account (`deleteAccountData`). Then Firestore's offline copy on that phone is cleared (best effort). The code goes first because the rules accept no new request to or from a user without one, so no friendship can appear after they are listed. This isn't atomic, so it is safe to retry: it reads from the server and deletes only what is still there, because the rules deny deleting a missing friend code, friendship or public profile. The profile sync is paused meanwhile. If a deletion fails and isn't retried, the sync recreates the missing profile documents, with new empty progress and possibly a new code; what was deleted doesn't come back.

## Known limits

- **XP can be faked.** XP is calculated on the phone. Rules limit who can write, types and the size of each increase, but a modified app can repeat valid writes. Preventing that needs trusted server code (Cloud Functions). Accepted for this project.
- **Streak dates** come from the phone, so changing its date can affect a streak.
- **Once-a-day challenge reward** is enforced by the app, by comparing `challengeDate`. The rules only check its format. Changing the phone's date, a modified app, or two devices rewarding the same day while offline can earn it again.
- The **30-friendship limit** is enforced by the app only; rules can't count documents. Friends and sent requests count toward sending; only friends count toward accepting, so incoming requests can't fill anyone's limit. The sender can't see the recipient's count.
- **Requests don't need the code.** The rules check names, not that the sender typed a code. A modified app that already knows someone's user ID and name, such as a former friend, can send a request again. There is no blocking; the recipient can decline.
- **Account deletion and a second device:** a phone still signed in to the deleted account keeps a valid token for up to an hour. If it syncs its profile in that time, it can recreate the three profile documents, which then stay without an account. Preventing this needs trusted server code.
- **Offline copy:** deleting the account clears it on that phone, but not if clearing fails, nor on other devices. Signing out keeps it ([Security, A5](SECURITY.md#accepted-risks)).
- **Older names:** once the Phase 12 rules are deployed, a stored name with a newly rejected character would make later profile updates fail. Names created by the app before can only have one if someone typed or pasted it.
- **Friend-code lookups** can't be rate limited by rules. Long random codes make guessing impractical, and a request still needs acceptance.
- **Friendship checks** in rules and each ranking listener use document reads from the Firebase quota.
