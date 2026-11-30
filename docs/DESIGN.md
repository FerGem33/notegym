# Design

Chosen style: **A, dark indigo with amber accents**. Dark theme only.

![Style A mockup](../design/concepts/A-clef.png)

The images in `design/concepts/` are drawings, not app screenshots. They compare the three concepts; B and C were not chosen. "Clef" is only the mockup label. The name is pending, so the logo is not final either. The mockup text, XP values and "Lesson 3 of 5" are illustrative; [Product](PRODUCT.md) has the rules.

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

Built in Phase 1, in `lib/core/widgets/`: primary button, text field, empty, error and loading views, and the language switch. Phase 2 added a password field with show/hide and a success or error banner in `features/auth/presentation/widgets/`. In debug builds, Profile → UI components shows them. Phase 4 added the staff (`widgets/staff/`) and piano (`widgets/piano/`); the debug-only demo of them (`/profile/music-demo`) has had no button since Phase 9. Phase 9 added the lesson card and daily challenge card (`features/home/presentation/`) and the progress card (`features/progress/presentation/`). The rest are built with the phases that need them. Tokens are in `lib/app/theme/`.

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

## Sound

A key sounds as soon as it is touched and fades out when released, over 0.25 s, like a piano without the sustain pedal (owner's decision, 2026-11-29). A note lasts at least 0.5 s before fading, so quick and screen reader taps are heard; a held note dies away within the 3.5 s sample. The note, interval and chord buttons play in full. Sound stops when its screen is covered or left, including by a dialog, and when the app leaves the foreground. If sounds fail to load, the screen stays usable and offers to try again.

## Motion and feedback

Note reading shows each answer with an icon, text, the note's color and the right key highlighted, plus a stronger vibration for mistakes. The XP on the results screen counts up. Both skip animation when the system asks.

Short transitions (150–300 ms). Animate correct and wrong answers, XP gains and unlocks. Light haptics on key presses and answers. Reduce motion when the system asks for it.

## Accessibility

- Never rely on color alone: pair correct and wrong with an icon and text.
- Give icons, keys and controls screen-reader labels.
- A staff question announces enough to be navigable without giving away the answer: the staff says its clef and that it has a note, never which one. **Limit:** note reading is inherently visual, so a screen reader user can't answer it.
- Each piano key has a spoken name with its octave; black keys give both names, such as "C sharp 4 or D flat 4".
- Layouts must hold at large text sizes without clipping.

## Languages

English and Spanish, switchable on Login and in Profile. Default to the phone's language, falling back to English. The choice is remembered on the phone. All visible text comes from ARB files.

| Locale | Note names |
|---|---|
| English | C D E F G A B |
| Spanish | Do Re Mi Fa Sol La Si |

Music logic uses language-neutral values; names are applied only when displayed. Spanish text is often longer, so check both languages on every screen.
