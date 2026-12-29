# Testing and Release

Status: Proposed unless a line says otherwise.

## Testing Strategy

Types: unit and solver (headless), integration, UI, touch on real devices, lifecycle, performance, regression, PC, release. No test has been run; no game code exists.

| ID | Case | Expected |
|---|---|---|
| T-01 | Four head directions | correct ray |
| T-02 | Free arrow | removed |
| T-03 | Blocked arrow | board unchanged, BLOCKED with first blocker |
| T-04 | Head on grid edge | free |
| T-05 | Bent arrow beside a ray | no false block |
| T-06 | Own cell on ray, overlap, gap, one cell | rejected |
| T-07 | Empty level | rejected |
| T-08 | Single arrow | completes once |
| T-09 | Two arrows facing each other | unsolvable |
| T-10 | Many free arrows, random orders | all clear the board |
| T-12 | Restart | equals initial |
| T-13 | Hint | always free |
| T-14 | Rapid taps, restart mid-animation | consistent |
| T-15 | Drag, pinch, second finger | never removes |
| T-16 | Background, lock, process kill | session restored |
| T-17 | Save and reload | identical |
| T-18 to T-24 | [Error cases](TESTING_AND_RELEASE.md#error-states) | as listed |
| T-25 | Ambiguous tap | no penalty |
| T-26 | All shipped levels | pass validator |
| T-27 | 200-arrow board | meets performance targets |
| T-28 | Screen sizes 360x640 dp to tablet, text 130% | no clipping |
| T-29 | Airplane mode, first run | fully works |
| T-30 | Same date and version twice | same daily puzzle |
| T-31 | Screen reader, reduced motion, contrast | meets design rules |

Property test: generate 10,000 seeded levels and replay each solver order through the real rule. Touch matrix: 3 phones, 50 aimed taps per zoom level, thumbs and fingers; record every wrong selection.

### Added cases
| ID | Steps | Expected |
|---|---|---|
| T-32 | Run [test vectors](../03-engineering/LEVEL_SYSTEM.md#golden-test-vectors) | every value matches |
| T-33 | One fixture per validator error code | exact code returned |
| T-34 | Leave classic mid-level, play daily, return | classic board intact |
| T-35 | Corrupt main save, save once | good backup not overwritten |
| T-36 | Flip test: generate, check head segment | ray check and head agree |
| T-37 | Mask fixtures, ray crossing a hole | hole does not block |
| T-38 | Streak across month and year end, missed day | counts per daily rules |
| T-39 | Blocked tap in tutorial level and normal level | 1 heart lost in both |
| T-40 | Cell below 24 dp | zoom tip, no action |
| T-42 | 200-arrow vector and fixtures | 200 arrows, valid, hash matches |
| T-43 | 500 masked seeds | solvable, all cells inside mask |
| T-41 | Volume 0, sound off, haptics off | silent, no vibration |

| T-44 | Duplicate key of each level under 8 symmetries | one key; different levels differ |
| T-45 | First-tap protocol below | 8 of 10 pass |
| T-46 | Daily: force 20 failing seeds; save mid-puzzle, restart app, change generator version | unavailable message; exact board restored |
| T-47 | try_exit with free, blocked, removed and unknown ids; tap while paused | each MoveResult status |
| T-48 | Back button and gesture on Android 16 | navigation table followed, no unexpected exit |
| T-49 | Closed test and pre-launch report | stability gate met |
| T-50 | Hit test at zoom 1 and 4, panned, two densities; equal distances; pan, pinch, cancel | expected NONE, HIT or AMBIGUOUS; no heart change |
| T-51 | Test runner with a deliberate failing check | failure reported, then removed |
| T-52 | Blocked tap in a session | 1 heart lost; repeat within 600 ms ignored |

Run on a desktop or CI: `godot --headless --path . --script tests/run_tests.gd`, exit code 0 means pass. This command is not available inside the Android editor; a test scene that runs the same files and shows the result is the proposed phone method (C-16).

### Retired cases
| ID | Was | Reason |
|---|---|---|
| T-11 | Undo then redo | Undo removed (C-01) |

### First-tap usability protocol
- **Participants:** 10 adults who have not seen the game. This is a small sample; report counts, not percentages of a population.
- **Device:** one named phone, fresh install, cold start, brightness automatic, held in hand, no spoken help.
- **Start:** first frame of Home is visible (proposed, C-23; the alternative is tapping the app icon).
- **End:** first arrow removed.
- **Pass:** 10.0 s or less without help. **Fail:** longer, help needed, or gave up.
- **Record:** screen recording with consent, plus one sheet row per person: time, wrong taps, comments. No names published.
- **Gate:** at least 8 of 10 pass. Not yet run.

## Error States

| Case and cause | Detection | Player sees | Recovery | Log | Test |
|---|---|---|---|---|---|
| Invalid level | validator | level_error | Level Select | id, reason | T-20 |
| Missing asset | load returns null | silent sound or fallback font | continue | path | T-21 |
| Corrupt save | parse or type error | backup_restored | backup, else new | code | T-18 |
| Newer save schema | version check | update_needed | do not overwrite | version | T-19 |
| Daily generation fails | 20 seeds fail | daily_unavailable | Back; no retry (C-14) | seed | T-22 |
| No free arrow | hint search | generic_error | Restart | level, removals | T-23 |
| Animation interrupted | pause or exit | correct final board | redraw from state | none | T-14 |
| App backgrounded | notification | Pause on return | restore | none | T-16 |
| Storage full | write error | save_failed | retry later | error | T-24 |

Logs are local, without personal data.

## Debugging

1. Record version, device, level id, seed and removal list.
2. Reproduce headless from that data.
3. Add a failing test.
4. Find the layer: rules, session, view or input.
5. Fix the smallest cause, run all tests, check on the device.
Debug overlay (debug builds only): cell ids, blockers, hit distances. Use `adb logcat` for device crashes.

## Pre-release Gates

- [ ] No decision marked as blocking release is still Unresolved
- [ ] Level count matches the approved release gate (C-10)
- [ ] All tests pass with saved output, commands and environment recorded
- [ ] Every level validated and human-played
- [ ] Zero wrong selections in the touch matrix
- [ ] No known crash or save-loss bug; stability gate met
- [ ] Performance targets measured on a real low-end phone
- [ ] Target API 36 and 16 KB support verified on the AAB
- [ ] Permissions list is VIBRATE only
- [ ] Licences shown in About; asset table complete
- [ ] Privacy policy hosted; store forms filled
- [ ] Keystore backed up
- [ ] Closed test completed
- [ ] Developer approval recorded

## CI/CD Plan

No pipeline is configured. Check current GitHub Actions free limits before relying on them.

Plan: on each pull request, download the pinned Godot build and verify its checksum, import headless, run `tests/run_tests.gd` and level validation, check links and secrets. On a tag, build an unsigned debug APK and Windows artifact. Sign releases locally at first.

Branches: protected `main`, short `feat/` and `fix/` branches, Conventional Commit messages.
