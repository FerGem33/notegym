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
- **Music symbols:** Bravura (planned, license to be checked in Phase 4). The mockups used Symbola, which is not bundled.
- **Text sizes:** 40 display, 24 title, 18 section, 16 body and buttons, 14 secondary, 12 captions. Respect the system text scale.
- **Spacing:** multiples of 4; 24 screen margin.
- **Radius:** 16 cards and fields, 14 buttons.
- **Touch targets:** at least 48×48 dp. Piano keys need a layout check on narrow phones; show one octave at a time, or allow landscape, if keys get too small.

## Components

Primary button (with loading and disabled states), text field (label and error text), lesson card (completed, current, locked), progress bar, streak chip, staff panel, piano, answer option, feedback banner, and empty, error and loading views. Build each one once in `lib/core/widgets/` or its feature, and reuse it.

Built in Phase 1, in `lib/core/widgets/`: primary button, text field, empty, error and loading views, and the language switch. Phase 2 added a password field with show/hide and a success or error banner in `features/auth/presentation/widgets/`. In debug builds, Profile → UI components shows them. The rest are built with the phases that need them. Tokens are in `lib/app/theme/`.

## Motion and feedback

Short transitions (150–300 ms). Animate correct and wrong answers, XP gains and unlocks. Light haptics on key presses and answers. Reduce motion when the system asks for it.

## Accessibility

- Never rely on color alone: pair correct and wrong with an icon and text.
- Give icons, keys and controls screen-reader labels.
- A staff question announces enough to be navigable without giving away the answer. Note reading is inherently visual; document this limit.
- Layouts must hold at large text sizes without clipping.

## Languages

English and Spanish, switchable on Login and in Profile. Default to the phone's language, falling back to English. The choice is remembered on the phone. All visible text comes from ARB files.

| Locale | Note names |
|---|---|
| English | C D E F G A B |
| Spanish | Do Re Mi Fa Sol La Si |

Music logic uses language-neutral values; names are applied only when displayed. Spanish text is often longer, so check both languages on every screen.
