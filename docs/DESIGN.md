# Design

Chosen style: **A, dark indigo with amber accents**. Dark theme only.

![Style A mockup](../design/concepts/A-clef.png)

The images in `design/concepts/` are drawings, not app screenshots. They compare the three concepts; B and C were not chosen. "Clef" is only the mockup label; the app is **NoteGym** and its mark is below. The mockup text, XP values and "Lesson 3 of 5" are illustrative; [Product](PRODUCT.md) has the rules.

## Logo, icon and splash

The mark is two beamed eighth notes whose beam is a barbell: off-white notes, amber weights. Its shapes were drawn for this app. `tool/app_icon/generate.py` is the single source: it writes the Android adaptive icon (with a themed, one-color version), PNG icons for Android 7, the splash drawing, `assets/brand/logo.png` and the SVG master `design/icon/notegym.svg`. Edit the script, not its output.

- **Icon:** the mark on `surface`, inside the area every launcher mask shows.
- **Native splash:** the mark on `background`, in light and dark phone modes. Android 12 and later use the system splash screen.
- **In the app:** the mark with the name on the session splash, Log in and Home. It's decorative, so screen readers hear only the name.

## Colors

| Token | Hex | Use |
|---|---|---|
| `background` | `#12112A` | Screen background |
| `surface` | `#201E45` | Cards, fields, staff panel |
| `surfaceDeep` | `#0E0D22` | Piano area |
| `primary` | `#6C63FF` | Brand color, large decorative areas, large icons |
| `primaryAction` | `#5B52E8` | Filled buttons and cards that contain small text |
| `accent` | `#FFB547` | Highlights, links, active note and key, progress |
| `onAccent` | `#2A1B00` | Text on amber |
| `textPrimary` | `#F4F3FF` | Main text, white piano keys |
| `textSecondary` | `#A9A6D0` | Supporting text |
| `staffLine` | `#E9E7FF` | Staff lines and clefs |
| `blackKey` | `#16152E` | Black piano keys |
| `outlineSubtle` | `#3A376B` | Dividers and card edges (decorative) |
| `outline` | `#7A76B8` | Input and control borders |
| `success` | `#4ADE80` | Correct answer |
| `error` | `#FF7A85` | Wrong answer, errors |

`primaryAction`, `outline`, `success` and `error` are not in the mockup. They were added for readability and feedback.

### Contrast (computed, WCAG ratio)

| Pair | Ratio |
|---|---|
| `textPrimary` on `background` / `surface` | 16.8 / 14.3 |
| `textSecondary` on `background` / `surface` | 8.0 / 6.8 |
| `accent` on `background` / `surface` | 10.5 / 9.0 |
| `onAccent` on `accent` | 9.5 |
| White on `primaryAction` | 5.5 |
| White on `primary` | 4.3 (below 4.5: no small text) |
| `outline` on `surface` | 3.8 |
| `success` / `error` on `surface` | 9.0 / 6.3 |

## Type, spacing, shape

- **UI font:** Inter 4.1, weights 400, 600 and 700, bundled in `assets/fonts/` under the SIL Open Font License 1.1 (`Inter-LICENSE.txt`, from the official release at github.com/rsms/inter).
- **Music symbols:** Bravura, from github.com/steinbergmedia/bravura, under the SIL Open Font License 1.1 (`Bravura-LICENSE.txt`). Bundled unmodified, because "Bravura" is a reserved font name: don't subset or edit it and keep the name. The mockups used Symbola, which is not bundled.
- **Text sizes:** 40 display, 24 title, 18 section, 16 body and buttons, 14 secondary, 12 captions. Respect the system text scale.
- **Spacing:** multiples of 4; 24 screen margin.
- **Radius:** 16 cards and fields, 14 buttons.
- **Touch targets:** at least 48×48 dp. Piano keys need a layout check on narrow phones; show one octave at a time, or allow landscape, if keys get too small.

## Components

Primary button (with loading and disabled states), text field (label and error text), lesson card (completed, current, locked), progress bar, streak chip, staff panel, piano, answer option, feedback banner, and empty, error and loading views. Build each one once in `lib/core/widgets/` or its feature, and reuse it.

Built in Phase 1, in `lib/core/widgets/`: primary button, text field, empty, error and loading views, and the language switch. Phase 2 added a password field with show/hide and a success or error banner in `features/auth/presentation/widgets/`. Phase 11 added the logo, screen title, progress bar and entrance animation, and removed the debug component gallery, which showed sample text and buttons that did nothing. Phase 4 added the staff (`widgets/staff/`) and piano (`widgets/piano/`); the debug-only demo of them (`/profile/music-demo`) has had no button since Phase 9. Phase 9 added the lesson card and daily challenge card (`features/home/presentation/`) and the progress card (`features/progress/presentation/`). The rest are built with the phases that need them. Tokens are in `lib/app/theme/`.

## Ranking and Profile

Built in Phase 10. The ranking is one card with a row per person: position, name above weekly XP, and a remove button on friends. Your row says "(you)" and has an amber tint. The friend code is large, spaced and shrinks instead of wrapping; screen readers spell it. Requests are cards with **Decline** and **Accept**, or **Cancel request**.

Destructive actions use `error`: the **Delete account** link, and the filled button on its screen (`PrimaryButton.isDestructive`, with `background` text). Section headings use `SectionTitle`, which screen readers can jump between. Lessons in Profile pair a check or empty circle with text.

## Home

From the top: the progress card (XP, streak, daily goal with "Daily goal reached", weekly XP), the daily challenge card and the lesson path. A lesson's state never relies on color alone:

| State | Mark |
|---|---|
| Completed | Green circle with a check, "Completed" |
| Continue here | Amber circle with a play icon, amber border and that label |
| Open | Indigo circle with a note |
| Locked | Grey circle with a lock and "Complete … to unlock"; announced as disabled and not tappable |

## Ear exercises

Interval and chord rounds share one layout. Answers are large buttons: two columns on phones, four on wide screens and one if large text needs it. After answering, the right one gets a green border and check, a wrong choice a red border and cross, and the others fade; screen readers hear "right answer" or "your answer, wrong". The result and **Next** appear above the options, so they're visible without scrolling.

## Staff and piano

- **Staff:** one note, shown as a quarter note with its stem up below the middle line and down otherwise, with ledger lines and a sharp or flat. Naturals show no sign. It draws two steps beyond each reading range, up to two ledger lines. The system text scale doesn't move or resize notes.
- **Piano:** one octave on phones, two in the demo from 600 dp wide. White keys are about 54 dp wide on the test phone (384 dp) and at least 48 dp from 360 dp. On a 320 dp screen they are about 45 dp, below the target. Black keys are narrower than 48 dp, as on a real keyboard.
- **Key states:** pressed uses `primaryAction`; highlighted uses `accent` plus a dot, so it doesn't rely on color.
- **Touch:** several fingers can hold keys; sliding doesn't play neighboring keys; each new press gives a light haptic.

## Melody staff

Phase 11B. Treble clef, several notes a line: at most two bars, or four from 560 dp of width. If a piece's fullest bar wouldn't fit, the whole piece gets half as many (*In the Hall of the Mountain King* has one a line on a phone in portrait). A key signature (only one sharp, so far) is on every line, the time signature (3/4, 4/4 or 6/8, whose eighths are beamed in threes) on the first, and the last bar ends with a double bar line. It draws eighth, quarter, dotted quarter, half and dotted half notes, with flags or a beam; sharps, flats and naturals, which last until the bar ends; and ledger lines as far as the pieces need (down to G3 in *Ode to Joy*, below what the one-note staff draws). It has no rests or ties yet. Like the one-note staff, it ignores the text size.

- **Piece list:** one card a piece, with name, credit and a line giving bars, time signature and signs. Originals say they were composed with AI.
- **Current note:** amber, with its sign if it has one, inside a framed band with a pointer above it, so it doesn't rely on color. Notes already passed are dimmed.
- **Following along:** each line is a card, and the one with the marked note scrolls near the top. The title stays in view only while the whole first line fits under it.
- **Screen:** quit, progress, note count and a **Listen** / **Stop** button on top; the feedback above the piano. On screens under 500 dp tall, the feedback replaces the progress bar. At large text sizes the feedback grows to 1.4× at most.
- **Screen readers:** each line gives its number and whether it holds the marked note, never the notes. As with note reading, the mode is visual.

## Sound

A key sounds as soon as it is touched and fades out when released, over 0.25 s, like a piano without the sustain pedal (owner's decision, 2026-11-29). A note lasts at least 0.5 s before fading, so quick and screen reader taps are heard; a held note dies away within the 3.5 s sample. The note, interval and chord buttons play in full. Sound stops when its screen is covered or left, including by a dialog, and when the app leaves the foreground. If sounds fail to load, the screen stays usable and offers to try again.

## Motion and feedback

Short transitions (150–300 ms), with lengths in `lib/app/theme/app_motion.dart`. Every animation the app adds takes its length from there, so it stops when the system asks to reduce motion. Spinners and Material's own transitions are Flutter's.

| Moment | Motion |
|---|---|
| Note reading answer | Banner cross-fades; note changes color; right key highlighted |
| Ear exercise answer | Banner fades and grows in; a wrong choice shakes, the right answer pulses |
| Results | Trophy pops in; XP counts up |
| Lesson unlocked or completed | Its circle changes with a pop, held until Home can be seen |
| Progress bars | Glide to the new value |
| Empty and error views | Fade in |

**Haptics** (`lib/core/haptics.dart`): light on each piano key press; in ear exercises a tick for a right answer and a stronger one for a wrong one; in note reading the stronger one for mistakes, on top of the key press; one when the results of a passed round or completed challenge appear. Android skips them if touch feedback is off.

## Accessibility

- Never rely on color alone: pair correct and wrong with an icon and text.
- Give icons, keys and controls screen-reader labels.
- A staff question announces enough to be navigable without giving away the answer: the staff says its clef and that it has a note, never which one. **Limit:** note reading is inherently visual, so a screen reader user can't answer it.
- Each piano key has a spoken name with its octave; black keys give both names, such as "C sharp 4 or D flat 4".
- Layouts must hold at large text sizes without clipping.
- Screen titles, the note question and the language switch follow the system text size only up to 1.4×: they're large already, and beyond that words broke in the middle on narrow phones. All other text follows it fully. The name on Log in and the XP earned shrink to stay on one line.
- Screen titles and section headings are headings for screen readers. Error views and answer results are announced when they appear; busy indicators have labels.
- `test/app/accessibility_test.dart` runs Flutter's touch target, label and contrast checks on the screens in both languages. The piano and note reading aren't covered by it, nor is the contrast of Registration (the check samples the wrong spot for a field's helper text; the test checks that text's color instead).
- **Known at 2× text:** on a 320 dp screen a long app bar title ends in "…", and an email in Profile can wrap inside the address. In landscape, the note reading feedback text can need scrolling; the note's color and the highlighted key stay visible.

## Languages

English and Spanish, switchable on Login and in Profile. Default to the phone's language, falling back to English. The choice is remembered on the phone. All visible text comes from ARB files.

| Locale | Note names |
|---|---|
| English | C D E F G A B |
| Spanish | Do Re Mi Fa Sol La Si |

Music logic uses language-neutral values; names are applied only when displayed. Spanish text is often longer, so check both languages on every screen.
