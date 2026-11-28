# Firestore data model

> **Design only.** Nothing here is implemented, and the database's current rules have not been checked. Phase 3 implements it; Phase 10 adds friend access. Field limits follow the defaults in [Product](PRODUCT.md).

## Collections

### `users/{uid}` — private

| Field | Type | Validation |
|---|---|---|
| `displayName` | string | 2–24 characters after trimming; set at registration |
| `language` | string | `en` or `es` |
| `totalXp` | int | 0 or more; only increases, at most 200 per write |
| `streakCount` | int | 0 or more; stays, goes up by 1, or resets to 1 |
| `lastPracticeDate` | string | `YYYY-MM-DD`, local date |
| `dailyXp`, `dailyDate` | int, string | Resets when the date changes |
| `challengeDate` | string | Last date the daily challenge was rewarded |
| `unitProgress` | map | Known unit IDs only; each 0–3 passing rounds |
| `createdAt` | timestamp | Server time; never changes |

Email stays in Firebase Auth and is not copied here.

### `users/{uid}/skillStats/{skillId}` — private

`skillId` is a stable, language-neutral ID such as `read_treble_A4`, `interval_m3` or `chord_dim`.

| Field | Type | Validation |
|---|---|---|
| `attempts`, `correct` | int | Only increase; `correct` ≤ `attempts` |
| `confusions` | map | Wrong answer ID → count (interval and chord skills) |
| `updatedAt` | timestamp | Server time |

### `publicProfiles/{uid}` — shared with accepted friends

| Field | Type | Validation |
|---|---|---|
| `displayName` | string | Same rules as above |
| `friendCode` | string | 8 characters; never changes |
| `weekId` | string | For example `2026-W48`, UTC ISO week |
| `weeklyXp` | int | At most 200 added per write; restarts when `weekId` changes |

### `friendCodes/{code}` — lookup

`uid` and `displayName`. The code is random, from characters that are hard to confuse.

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
| `publicProfiles/{uid}` | Owner or accepted friend | Owner | Owner, within limits | Owner |
| `friendCodes/{code}` | Signed in: `get` only, **no `list`** | Owner of `uid`, only for the code in their own profile; code unused | Nobody | Owner |
| `friendships/{pairId}` | Members only (queries must filter by own ID) | A member, as requester, `pending`, with their own correct name | Only the non-requester, only `pending` → `accepted` | Either member |

The friend-code rules must check the profile written in the same batch (`getAfter`), so one user can't reserve many codes. The recipient's name in a request comes from `friendCodes` and must be checked against it.

## Queries and real-time listeners

- Own profile: one document listener.
- Friendships: `where('members', arrayContains: uid)`.
- Ranking: one listener on your public profile and one per accepted friend, sorted on the phone. A stale `weekId` counts as 0 XP. This avoids a query whose rules would need a friendship lookup for many documents at once.
- Skill stats: read when Profile opens.

## Account lifecycle

- **Create:** after sign-up, one batch creates `users`, `publicProfiles` and `friendCodes`. On every sign-in, create them if missing; this also covers accounts made during Phase 2. An account can lack a display name if saving it failed during registration (or the app closed at that moment), so Phase 3 must handle that case.
- **Delete:** require recent sign-in, delete skill stats, friendships, friend code, public profile and user document, then the Auth account. This isn't atomic, so it must be safe to retry.

## Known limits

- **XP can be faked.** XP is calculated on the phone. Rules limit who can write, types and the size of each increase, but a modified app can repeat valid writes. Preventing that needs trusted server code (Cloud Functions). Accepted for this project.
- **Streak dates** come from the phone, so changing its date can affect a streak.
- The **30-friendship limit** is enforced by the app only; rules can't count documents.
- **Friend-code lookups** can't be rate limited by rules. Long random codes make guessing impractical, and a request still needs acceptance.
- **Friendship checks** in rules and each ranking listener use document reads from the Firebase quota.
