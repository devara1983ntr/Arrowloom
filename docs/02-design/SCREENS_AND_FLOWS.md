# Screens and Flows

Status: Proposed unless a line says otherwise.

## Screen Specifications

Common to all: [design tokens](DESIGN_SYSTEM.md#design-system), [strings](SCREENS_AND_FLOWS.md#ui-strings-english), safe areas, 200 ms fade (instant with reduced motion), visible focus, accessibility labels, text scale to 130%, no clipping at 360x640 dp. Scrolling is allowed when text is enlarged. Hint is a board highlight, not a screen.

### Boot
- **Layout:** Logo centred. Wait only for save load.
- **Actions:** None.
- **Empty or error:** Damaged save: one notice after Home opens.
- **Back:** Ignored.
- **Done when:** actions, states and back match this section on the phone matrix.

### Home
- **Layout:** Settings icon top right (48 dp). Title at 20% height. Primary button 280x56 dp "Continue Level n" ("Play" for new players). Secondary buttons 280x48: Levels, Daily puzzle, Statistics. Gap 12.
- **Actions:** Each button opens its screen.
- **Empty or error:** Finished all levels: primary becomes "Daily puzzle".
- **Back:** Leaves the app.
- **Done when:** actions, states and back match this section on the phone matrix.

### Level Select
- **Layout:** Top bar 56 dp: back, title, completed count. Collection header. Grid of 5 columns, tiles at least 56 dp, showing number and stars.
- **Actions:** Open unlocked tile. Locked tile: toast "Clear level n first".
- **Empty or error:** Unbuilt collections are not shown.
- **Back:** Home.
- **Done when:** actions, states and back match this section on the phone matrix.

### Gameplay
- **Layout:** Top bar 56 dp: back, level and tier, pause. Row 40 dp: arrows left, hearts. Board fills the middle with 16 dp margin. Bottom bar 72 dp: Hint, Grid, Fit, each 56 dp with label.
- **Actions:** Tap arrow, pan, pinch.
- **Empty or error:** Invalid level: message and "Levels" button.
- **Back:** Opens Pause.
- **Done when:** actions, states and back match this section on the phone matrix.

### Pause
- **Layout:** Dialog 312 dp wide over a scrim: Continue, Restart, Levels, Sound switch, Haptics switch.
- **Actions:** Restart confirms if any arrow was removed.
- **Empty or error:** None.
- **Back:** Same as Continue.
- **Done when:** actions, states and back match this section on the phone matrix.

### Tutorial
- **Layout:** Overlay on gameplay: one sentence, a finger pointer, Skip. Levels 1-3.
- **Actions:** Tap the shown arrow. Level 2 explains the blocked arrow by highlight (draft, C-11); hearts work normally.
- **Empty or error:** Replay from Settings.
- **Back:** Confirm skip.
- **Done when:** actions, states and back match this section on the phone matrix.

### Completion
- **Layout:** Check mark, "Level cleared", stars, hearts, time, hints. Primary Next, secondary Replay, text button Levels.
- **Actions:** Next loads n+1.
- **Empty or error:** Last level: "All levels cleared" and Daily button. Daily run: Home instead of Next.
- **Back:** Level Select (Home for daily).
- **Done when:** actions, states and back match this section on the phone matrix.

### Failed
- **Layout:** Dialog: empty hearts, "No hearts left". Primary Restart, secondary Levels.
- **Actions:** Restart gives 3 hearts.
- **Empty or error:** None.
- **Back:** Level Select (daily run: Daily screen, proposed).
- **Done when:** actions, states and back match this section on the phone matrix.

### Daily
- **Layout:** Top bar with streak. Preview card with Play or Replay. Month calendar with 40 dp display-only cells (not tappable); previous and next month buttons 48 dp. If a day ever becomes tappable, its target must be at least 48 dp.
- **Actions:** Only today is playable.
- **Empty or error:** First visit: "Solve today to start a streak". All 20 seeds fail: "Today's puzzle isn't available" and Back (C-14).
- **Back:** Home.
- **Done when:** actions, states and back match this section on the phone matrix.

### Statistics
- **Layout:** Cards: completed, total stars, arrows removed, blocked taps, hints, attempts, streak, best daily streak computed from dates.
- **Actions:** Scroll only.
- **Empty or error:** No play yet: message and Play button.
- **Back:** Home.
- **Done when:** actions, states and back match this section on the phone matrix.

### Settings
- **Layout:** List rows 56 dp: Theme (System, Light, Dark), Sound, Volume slider, Haptics, Reduced motion, Colour arrows, Grid guide, Replay tutorial, Reset progress, About.
- **Actions:** Changes apply and save at once. Reset needs two confirmations.
- **Empty or error:** None.
- **Back:** Previous screen.
- **Done when:** actions, states and back match this section on the phone matrix.

### About
- **Layout:** Name, version, developer Jaya Prakash Sahu, licence texts, privacy text.
- **Actions:** Scroll.
- **Empty or error:** None.
- **Back:** Settings.
- **Done when:** actions, states and back match this section on the phone matrix.

## State and recovery matrix
| Screen | Loading | Empty | Error | Confirmation | Back |
|---|---|---|---|---|---|
| Boot | logo | none | backup notice after Home | none | ignored |
| Home | none | new player: Play | none | none | leaves app |
| Level Select | spinner after 300 ms | unbuilt collections hidden | collection fails: level_error | none | Home |
| Gameplay | spinner after 300 ms | none | level_error with Levels | none | Pause |
| Pause | none | none | none | restart_confirm if moves exist | Continue |
| Tutorial | none | none | as Gameplay | skip_confirm | skip_confirm |
| Completion | none | all_cleared | save_failed toast | none | Level Select or Home |
| Failed | none | none | none | none | Level Select or Daily |
| Daily | spinner and Cancel | streak_empty | daily_unavailable | none | Home |
| Statistics | none | stats_empty | none | none | Home |
| Settings | none | none | save_failed toast | reset_1 then reset_2 | previous |
| About | none | none | none | none | Settings |

## Resume, restart and daily flow
```mermaid
flowchart TD
  O[Open level or Daily] --> Q{Matching saved session?}
  Q -->|yes| R[Restore board, hearts, time]
  Q -->|no| N[Start fresh]
  R --> P[Play]
  N --> P
  P --> X[Restart] --> C{Any arrow removed?}
  C -->|yes| Y[Confirm] --> N
  C -->|no| N
```
"Matching" means the same content hash for classic, or today's date for daily.

## Responsive layout
Portrait. Safe-area insets are added outside every measurement.

| Class | Size in dp | Layout |
|---|---|---|
| Small phone | 360x640 | 56 top, 40 status, board, 72 bottom |
| Tall phone | 360x800 and up | same; extra height goes to the board |
| Tablet | smallest width 600 and up | content column at most 600 wide, centred; board uses it; dialogs stay 312 |

Landscape tablet layouts are not designed. See large screens in [platforms](../03-engineering/PLATFORMS_AND_PERFORMANCE.md#large-screens-and-back-navigation).

**Board size at fit.** With about 328 x 416 dp free on a small phone: 10x14 gives cells near 30 dp; 14x20 near 21 dp; 18x26 near 16 dp; 30x40 near 10 dp. Below 24 dp a tap is refused, so hard, expert and master boards need zoom before the first tap. Playtest this.

## Wireframes
These are low-fidelity. Landscape, theme choice and confirmation dialogs are not drawn.

```text
HOME                      GAMEPLAY
+----------------------+  +----------------------+
|              [gear]  |  | <    Level 23     || |
|      ARROWLOOM       |  | 42      v v v  Normal|
|                      |  |                      |
|   [ CONTINUE  L23 ]  |  |      [  board  ]     |
|   [ Levels ]         |  |                      |
|   [ Daily puzzle ]   |  |                      |
|   [ Statistics ]     |  | [Hint] [Grid] [Fit]
+----------------------+  +----------------------+

LEVELS                    COMPLETE
+----------------------+  +----------------------+
| <  Levels      18/300|  |        * * *         |
| [1*][2*][3*][4*][5 ] |  |    Level cleared     |
| [6 ][7L][8L][9L][10L]|  | hearts 3   hints 0   |
| ...                  |  |   [ Next level ]     |
|                      |  |   [Replay] [Levels]    |
+----------------------+  +----------------------+

PAUSE                     DAILY
+----------------------+  +----------------------+
|   Paused             |  | <  Daily   streak 6  |
|   [ Continue ]       |  |  [preview] [ Play ]  |
|   [ Restart ]        |  |  Mo Tu We Th Fr Sa Su|
|   [ Levels ]         |  |  calendar days       |
|   Sound o  Haptic o  |  |                      |
+----------------------+  +----------------------+
```
In the gameplay sketch `v v v` are hearts. Failed, Settings, Statistics and About use the Pause card layout with the content listed in [screens](SCREENS_AND_FLOWS.md#screen-specifications).

```text
FAILED                    SETTINGS
+----------------------+  +----------------------+
|    o  o  o           |  | <  Settings          |
|   No hearts left     |  | Theme        System  |
|   [ Restart ]        |  | Sound            on  |
|   [ Levels  ]        |  | Volume   ----o----   |
+----------------------+  | Haptics          on  |
                          | Reset progress    >  |
STATISTICS                +----------------------+
+----------------------+  ABOUT
| <  Statistics        |  +----------------------+
| [Cleared] [Stars ]   |  | <  About             |
| [Removed] [Blocked]  |  | Arrowloom 1.0.0      |
| [Hints  ] [Streak ]  |  | Jaya Prakash Sahu    |
+----------------------+  | Licences / Privacy   |
                          +----------------------+
```

```text
BOOT                      TUTORIAL
+----------------------+  +----------------------+
|                      |  | Level 1         Skip |
|        LOGO          |  |  "Tap the arrow..."  |
|      ARROWLOOM       |  |       --->  (finger) |
|                      |  | [Hint] [Grid] [Fit]  |
+----------------------+  +----------------------+
TABLET (portrait)
+------------------------------+
|      |  top bar        |     |
|      |  board          |     |
|      |  [Hint][Grid][Fit]    |
+------------------------------+
```

## App Flow and Navigation

```mermaid
flowchart TD
  B[Boot] --> H[Home]
  H --> L[Level Select] --> G[Gameplay]
  H --> G
  H --> D[Daily] --> G
  H --> T[Statistics]
  H --> S[Settings] --> A[About]
  G --> P[Pause] --> G
  P --> L
  G --> C[Completion] --> G
  C --> L
  G --> F[Failed] --> G
  F --> L
```
Back closes the top dialog first. Gameplay back opens Pause. A screen change blocks input until it ends. Completion and Failed replace Gameplay in history, so back never returns to a finished board. Android back behaviour under target API 36 must be tested on a real device.

## User Flows

First-tap usability is measured by the [protocol](../04-quality/TESTING_AND_RELEASE.md#first-tap-usability-protocol).

1. **First launch:** Boot, Home, Play, tutorial on levels 1-3, level 4.
2. **Return:** Continue restores the unfinished board, hearts.
3. **Stuck:** Hint, highlighted arrow, tap, continue.
4. **Mistake:** blocked tap, blocker shown, heart lost, choose another.
5. **Failure:** third heart lost, Failed, Restart.
6. **Daily:** Home, Daily, Play, Completion, calendar marked.
7. **Big board:** ambiguous tap, zoom tip, pinch, tap, Fit.
8. **Damaged save:** Boot restores backup and tells the player once.

## Gestures and Input

| Input | Target | Result | Guard | Alternative |
|---|---|---|---|---|
| Tap | arrow | try exit | release within 10 dp and 400 ms | keyboard or mouse |
| One-finger drag | zoomed board | pan | starts after 10 dp; never a tap | scroll keys |
| Pinch | board | zoom 1x to 4x around midpoint | cancels tap | + and - buttons (not on the gameplay layout yet, C-12) |
| Fit button | toolbar | reset view | none | key 0 |
| System back | screen | pause or go up | see [app flow](SCREENS_AND_FLOWS.md#app-flow-and-navigation) | on-screen back |
| Mouse click, wheel, middle drag | PC | tap, zoom, pan | same rules | keyboard |
| Arrow keys and Enter | PC | move focus between arrows, activate | focus ring visible | mouse |

No long press, double tap or swipe shortcuts. Hit testing is defined in [collision rules](../03-engineering/RULES_AND_ALGORITHMS.md#collision-blocking-and-hit-testing).

## UI Strings (English)

Store in `data/strings.csv` as `key,en`. Hindi is a later addition and needs a native review.

| Key | Text |
|---|---|
| play | Play |
| continue_level | Continue Level {n} |
| levels | Levels |
| daily | Daily puzzle |
| stats | Statistics |
| settings | Settings |
| hint / grid / fit | Hint / Grid / Fit |
| paused | Paused |
| resume | Continue |
| restart | Restart |
| restart_confirm | Restart this level? Your moves will be cleared. |
| cancel | Cancel |
| cleared | Level cleared |
| next | Next level |
| replay | Replay |
| no_hearts | No hearts left |
| zoom_tip | Zoom in to tap the arrow you want |
| locked | Clear level {n} first |
| level_error | This level can't load |
| backup_restored | Your progress was restored from a backup |
| update_needed | Please update the game to open this save |
| save_failed | Progress could not be saved. Free some space. |
| retry | Try again |
| skip | Skip |
| skip_confirm | Skip the tutorial? |
| all_cleared | You cleared every level |
| daily_unavailable | Today's puzzle isn't available |
| back | Back |
| home | Home |
| theme | Theme |
| theme_system / theme_light / theme_dark | System / Light / Dark |
| sound / volume / haptics | Sound / Volume / Haptics |
| reduced_motion | Reduced motion |
| colour_arrows | Colour arrows |
| grid_guide | Grid guide |
| replay_tutorial | Replay tutorial |
| reset_progress | Reset progress |
| about | About |
| streak | Streak {n} |
| generic_error | Something went wrong |
| tut_1 | Tap the arrow to let it escape |
| tut_2 | This arrow is blocked. Clear the one in its way. |
| tut_3 | Only the arrowhead's direction matters |
| stats_empty | Play a level to see statistics |
| streak_empty | Solve today's puzzle to start a streak |
| reset_1 | Delete all progress? |
| reset_2 | This cannot be undone. Delete now? |

## Loading States

Boot shows the logo until the save is read. Levels load without a spinner; one appears only after 300 ms. Daily generation shows an indeterminate spinner and Cancel. No fake percentage bars.

## Empty States

| Place | Message | Action |
|---|---|---|
| Statistics | Play a level to see statistics | Play |
| Daily calendar | Solve today's puzzle to start a streak | Play |
| Finished all levels | all_cleared | Daily, Replay |
