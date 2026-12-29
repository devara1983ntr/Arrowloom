# Design System and Motion

Status: Proposed unless a line says otherwise.

## Design System

Premium minimal: quiet background, sharp vector arrows, one accent, no glass effects.

### Colour tokens
| Token | Dark | Light | Use |
|---|---|---|---|
| bg | #0A0A0F | #F7F7F9 | screen |
| surface | #15191D | #FFFFFF | cards |
| raised | #1D2228 | #ECEEF2 | sheets |
| ink | #F5F5F5 | #171A21 | text, arrows |
| muted | #A5AAB2 | #555C68 | secondary |
| accent | #F97316 | #B44708 | active, buttons |
| gold | #F5B942 | #8A5A00 | stars, hint |
| success | #35C98A | #12704A | completion |
| error | #EF6464 | #B3262E | blocked |

On accent buttons use #0A0A0F text in dark theme and white in light theme.

### Contrast (computed with the WCAG formula)
| Pair | Ratio |
|---|---|
| Dark ink on raised | 14.68:1 |
| Dark muted on raised | 6.86:1 |
| Dark accent on bg | 7.05:1 |
| Dark error on raised | 5.09:1 |
| Dark button text | 7.05:1 |
| Light ink on bg | 16.27:1 |
| Light muted on raised | 5.80:1 |
| Light accent on bg | 5.10:1 |
| Light gold on raised | 5.10:1 |
| Light success on raised | 5.25:1 |
| Light error on raised | 5.59:1 |
| Light button text | 5.46:1 |

### Type
Outfit for headings and numbers, Inter for body, Noto Sans Devanagari for Hindi. Sizes: 28, 22, 16, 14 dp-equivalent.

### Sizing in Godot
Godot controls have no Android `dp` or `sp`; they use viewport units scaled by the stretch settings. All sizes here are design values in dp. At run time compute `k` (dp per unit, see [hit test](../03-engineering/RULES_AND_ALGORITHMS.md#hit-test-all-distances-in-dp-on-screen)) and set sizes to `dp / k` units. A 48 dp target is `48 / k` units. Android font-size settings should be assumed not to apply automatically until tested; the 130% text requirement has no in-app control yet (C-15).

### Layout
Spacing 4, 8, 12, 16, 24, 32. Radius 12 cards, 24 sheets. Buttons at least 48 dp. One soft shadow level.

### Arrows
Stroke 0.16 of a cell (minimum 2 dp), rounded joins, triangle head 0.45 of a cell. Direction is shown by shape. Optional colour mode uses 5 hues that never carry meaning.

### Components
Primary, secondary and icon buttons; level tile (locked, open, done, current); heart row; toast; bottom sheet; dialog; switch. Each has default, pressed, focused and disabled states.

### Component metrics
| Component | Size | Style | States |
|---|---|---|---|
| Primary button | 56 dp high, radius 16 | accent fill | pressed 92% scale, disabled 40% opacity, 2 dp focus ring |
| Secondary button | 48 dp, radius 16 | raised fill, ink text | same |
| Icon button | 48 x 48 dp | ink icon 24 dp | same |
| Dialog | 312 dp wide, radius 24 | surface, 60% black scrim | open, closing |
| Level tile | 56 dp, radius 12 | surface | locked (lock icon), open, done, current (accent border) |
| Toast | radius 12, 2.5 s | raised | one at a time |
| Switch | 48 dp touch height | accent when on | on, off, disabled |

Blocked feedback always combines movement or outline with colour, never colour alone.

## Animation Specification

| Motion | Duration | Easing | Reduced motion |
|---|---|---|---|
| Press highlight | 80 ms | ease out | colour change only |
| Arrow exit | 220-600 ms by path length | quad in | 120 ms fade |
| Blocked nudge | 180 ms, 0.18 cell | sine | colour flash |
| Blocker flash | 2 x 140 ms | linear | single outline |
| Heart loss | 250 ms | back out | instant swap |
| Hint pulse | 900 ms loop, stops on tap | sine | static glow |
| Screen change | 200 ms fade | cubic out | instant |
| Completion | 900 ms, up to 60 particles, skippable | quad out | static badge |

Interruption: pause freezes tweens; restart and leaving kill them and rebuild from state. No background animation during play.
