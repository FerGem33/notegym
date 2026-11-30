# Product

**NoteGym** is a short-session practice app for people learning to read music and recognize it by ear. The name was chosen by the owner for Phase 11, who left the spelling ("NoteGym" or "Note Gym") to the AI; it's written as one word, so a launcher doesn't split it. It is the same in both languages.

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
| Melody practice | Listen to a piece and play it note by note; its summary | 11B |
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
- Each reading unit has its own introduction with **Start round**, opened from the lesson path.

**Interval rounds** (built in Phase 7; the values are *defaults*):

| Passing rounds of the unit | Intervals offered |
|---|---|
| 0 (level 1) | Major 2nd, major 3rd, perfect 5th, octave |
| 1 (level 2) | Adds minor 2nd, minor 3rd, perfect 4th |
| 2 or more (level 3) | All twelve, including the tritone and the 6ths and 7ths |

- 10 questions, untimed. The lower note plays first, then the upper one 0.8 s later. Only ascending intervals.
- The lower note is random from C3 to B4. The same interval on the same note is never asked twice in a row; the same interval on another note can be.
- The interval plays by itself; **Replay** works any time, also after answering. The player moves on with **Next**.
- A wrong answer marks both the right one and the chosen one, and counts as a confusion for the interval asked.
- A round can't be played without sound: if loading fails, only retry is offered.

**Chord rounds** (built in Phase 8; the values are *defaults*):

- All four qualities are offered from the first round; there are no levels.
- 10 questions, untimed. Triads in root position, with the three notes played together.
- The root, the lowest note, is random from C3 to B4. The same quality on the same root is never asked twice in a row; the same quality on another root can be.
- Replay, feedback, **Next**, confusion counts, quitting and sound loading work as in interval rounds.

## Melody practice

Phase 11B. Both steps are built (one piece, then the catalog). The owner approved the proposal on 2026-11-30. A free mode for reading real music, **always open** and separate from the lesson path.

- A **Free practice** card on Home opens the list of pieces, easier notation first. Each shows its name, composer, bars, time signature and which signs to expect. All are open, and no profile or progress is needed.
- Treble clef, one melody line. No timer.
- The current note is marked. The next one comes only after its key is pressed. A wrong key counts as a mistake and the same note stays; as in other exercises, the app then names the right note and highlights its key.
- The piano and sound work as in note reading: one fixed octave, any octave accepted, and a pressed key heard in the written note's octave.
- **Listen** plays the whole piece from the start as written, marking each note, and can be stopped. The piano ignores touches meanwhile. Afterward the mark returns to the note being practiced. Rhythm is shown and heard, not graded.
- At the end: how many notes were right on the first try, how many wrong keys were pressed, play again and back.
- Leaving midway asks first, because the next visit starts from the beginning. Quitting and **Back to pieces** return to the list.
- If the sounds can't load, the piece can be practiced silently and loading retried.
- **Nothing is saved:** no XP, streak, daily goal or skill stats. So it doesn't count as practice for the streak.
- Pieces are bundled with the app, not stored in Firestore. Their origins are in [Melodies](MELODIES.md).
- On Home, the card is below the daily challenge and above the lesson path.

**Pieces** (built in step 2; origins in [Melodies](MELODIES.md)):

| Piece | Kind | Notation |
|---|---|---|
| *Ode to Joy* (Beethoven) | Public domain | 4/4, natural notes |
| *The Lantern Path* | Original | 4/4, natural notes |
| *Over the Ridge* | Original | 3/4, natural notes |
| Grieg's *Morning Mood*, opening theme (added at the owner's request) | Public domain | 6/8, natural notes |
| Petzold's *Minuet in G*, first 16 bars | Public domain | 3/4, F sharp in the key signature |
| Grieg's *In the Hall of the Mountain King*, main theme | Public domain | 4/4, sharps, flats and naturals |

*Greensleeves*, also a candidate, was left out: it would need a pickup bar, 6/8 and sixteenth notes.

Before adding another, check that the work is in the public domain and that the version fits the staff, which may need a fragment or another key. Write our own simple version; don't copy a published arrangement, edition or MIDI file. Record each origin. Originals must not imitate game or film themes or use their names.

**Not included:** *Ocarina of Time* melodies, which the owner asked about. They're treated as protected music and the project has no license for them.

## Progression

- **XP** *(default)*: 2 per correct answer; +10 for a round with at least 80% accuracy and 10 or more answers; +40 once a day for the daily challenge. One round earns at most 200, the most the security rules accept in one write. Mockup values are illustrative.
- **Daily goal** *(default)*: 50 XP.
- **Streak:** consecutive days, by the phone's local date, with at least one completed round. A quit round doesn't count, nor does a round without any answer: neither saves anything. Missing a day resets it.
- **Lesson path:** Treble clef → Bass clef → Accidentals → Intervals → Chords. A unit is completed after 3 rounds with at least 80% accuracy and 10 or more answers *(default)*, which unlocks the next one.
- **Daily challenge:** 20 notes in 60 seconds, generated from the date, using only unlocked reading content.

**Lesson path and challenge** (built in Phase 9; the values are *defaults*):

- Only the first unit starts open. A locked unit says what to complete and can't be opened, also by its route. The first unfinished open unit is marked **Continue here**.
- A unit with at least one passing round stays open. This keeps progress made before there were locks.
- Without a profile, or if progress can't be read, only the first unit opens and there is no challenge.
- The challenge reward needs all 20 notes answered within the time with at least 80% right. The round ends after the 20th note's feedback.
- A rewarded round earns its normal XP plus 40 (90 at most). Failed attempts can be repeated and earn normal XP. After the reward, Home shows the challenge as done; playing again from the results earns no second reward.
- A challenge round counts toward the streak, daily and weekly XP and skill stats, but toward no unit.
- The notes are the same for every attempt on a local date with the same unlocked reading units; unlocking another one changes them. A challenge started before midnight is the earlier day's.
- Streak, daily goal and challenge refresh when the day changes with the app open, and when it returns to the foreground.
- Debug builds have a switch on Home that opens every unit. It isn't saved and changes no progress, but rounds played that way are saved normally.
- **Weekly ranking:** XP earned in the current week (UTC, ISO week) among you and your accepted friends.

## Social

Each user gets a friend code. Entering a code sends a request, and only the recipient can accept it. Either side can decline, cancel or remove. Limit: 30 friendships per user *(default)*. There is no public user search.

**Friends and ranking** (built in Phase 10; the values are *defaults*):

- The Ranking tab shows, from the top: incoming requests, this week's ranking, your friend code with **Copy code**, **Add a friend** and sent requests.
- A typed code ignores spaces, hyphens and lower case. The request is sent without a further confirmation, and the app then says to whom.
- The ranking holds you and accepted friends. Equal XP shares a position and the next one is skipped (1, 1, 3), ordered by name. A profile from another week counts as 0 XP. A friend whose profile can't be read is listed last without a position, with a retry.
- Removing a friend is done from their ranking row and asks first. Declining and cancelling don't ask.
- The limit of 30 counts friends and sent requests when sending, and friends when accepting.
- Changes need a connection. There are no notifications or tab badge for new requests.

**Profile** (built in Phase 10; the values are *defaults*):

- It shows name and email, XP, streak, daily goal and weekly XP, passing rounds per lesson, accuracy for each of the three exercises, weak spots, language, **Log out**, **Delete account** and credits.
- A **weak spot** is a skill answered at least 3 times with less than 80% right. Up to 5 are listed, lowest accuracy first, with the wrong answer chosen most often for intervals and chords.
- **Delete account** opens a screen that says what is removed and asks for the password. It can't be left while deleting. If it stops partway, running it again finishes it.

## Quality bar ("no MVPs")

Every screen needs loading, empty, error and offline behavior where it applies; validated input; readable error messages in both languages; and no placeholder text or dead buttons in the final build.

## Scope

**In:** the three exercises, melody practice (Phase 11B), progression, profile and stats, friends and ranking, English and Spanish, Android.

**Stretch, only if everything else is finished:** live instrument mode (detect one note at a time with the microphone).

**Out:** real-time duels, melodic dictation, chord detection from a live instrument, iOS, web.

**Backlog:** scales and modes exercise.
