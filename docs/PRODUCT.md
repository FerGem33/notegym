# Product

A short-session practice app for people learning to read music and recognize it by ear. **Name: pending.** It should be chosen before Phase 11.

Numbers marked *(default)* are proposals that can be tuned during development. If one changes, update this document and, if it affects limits, the [data model](DATA_MODEL.md).

## Exercises

| Exercise | The user | Content |
|---|---|---|
| Note reading | Sees a note on a staff and taps the matching piano key. Timed 60-second round *(default)*. | Treble C4–A5, bass E2–C4 *(default)*; sharps and flats in the Accidentals unit |
| Intervals | Hears two notes and picks the interval. 10 questions per round *(default)*. | Minor 2nd to octave, starting with a small set and adding more |
| Chord quality | Hears a chord and picks its quality. 10 questions per round *(default)*. | Major, minor, diminished, augmented |

Every exercise has: replay (ear exercises), immediate right or wrong feedback that shows the correct answer, a way to quit with confirmation, and a results screen (score, accuracy, XP).

## Screens

| Screen | Purpose | Phase |
|---|---|---|
| Login | Sign in, reset password, choose language | 2 |
| Registration | Create an account with display name, email and password | 2 |
| Reset password | Request a reset link by email | 2 |
| Home | Lesson path, streak, XP, daily goal and challenge | 9 |
| Note reading | Staff and piano exercise | 6 |
| Interval training | Ear exercise | 7 |
| Chord training | Ear exercise | 8 |
| Round results | Score, accuracy, XP earned | 6 |
| Profile and stats | Progress, weak spots, language, log out, delete account | 10 |
| Credits and licenses | Credit for the sounds and fonts, and package licenses; opened from Profile | 5 |
| Friends and ranking | Friend code, requests, live weekly ranking | 10 |

Flow: signed out → Login ⇄ Registration. Signed in → bottom navigation with **Learn**, **Ranking** and **Profile**. Exercises open full screen from Learn.

**Note reading answers** (owner's decision, 2026-11-28):

- The piano always shows one octave and doesn't move between questions.
- The right note in any octave is correct. The exercise trains note names, not octaves.
- With sound, a pressed key must be heard in the octave of the note written on the staff, whatever octave the piano represents.

**Note reading rounds** (built in Phase 6; the values are *defaults*):

- Contents: **Treble clef** (C4–A5) and **Bass clef** (E2–C4) ask natural notes. **Accidentals** asks sharps and flats on black keys in both clefs; E♯, B♯, C♭ and F♭ aren't asked.
- The same key on the same clef is never asked twice in a row.
- Only the first key pressed for each note counts. Feedback stays 0.6 s after a right answer and 1.6 s after a mistake, while the clock runs.
- Leaving the app pauses the clock and hides the note until the player taps Resume. Quitting asks first and pauses meanwhile.
- If the sounds can't load, the player can retry or play without sound.
- No content is locked yet; Phase 9 adds the unlocks.

## Progression

- **XP** *(default)*: 2 per correct answer; +10 for a round with at least 80% accuracy and 10 or more answers; +40 once a day for the daily challenge. One round earns at most 200, the most the security rules accept in one write. Mockup values are illustrative.
- **Daily goal** *(default)*: 50 XP.
- **Streak:** consecutive days, by the phone's local date, with at least one completed round. A quit round doesn't count, nor does a round without any answer: neither saves anything. Missing a day resets it.
- **Lesson path:** Treble clef → Bass clef → Accidentals → Intervals → Chords. A unit is completed after 3 rounds with at least 80% accuracy and 10 or more answers *(default)*, which unlocks the next one.
- **Daily challenge:** 20 notes in 60 seconds, generated from the date, using only unlocked reading content.
- **Weekly ranking:** XP earned in the current week (UTC, ISO week) among you and your accepted friends.

## Social

Each user gets a friend code. Entering a code sends a request, and only the recipient can accept it. Either side can decline, cancel or remove. Limit: 30 friendships per user *(default)*. There is no public user search.

## Quality bar ("no MVPs")

Every screen needs loading, empty, error and offline behavior where it applies; validated input; readable error messages in both languages; and no placeholder text or dead buttons in the final build.

## Scope

**In:** the three exercises, progression, profile and stats, friends and ranking, English and Spanish, Android.

**Stretch, only if everything else is finished:** live instrument mode (detect one note at a time with the microphone).

**Out:** real-time duels, melodic dictation, chord detection from a live instrument, iOS, web.

**Backlog:** scales and modes exercise.
