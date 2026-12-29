# Roadmap and Procedures

Status: Proposed unless a line says otherwise.

## Implementation Roadmap

`prompt.md`, when you send it, is the written approval for phases 0-4. Phase 4 also needs C-04 resolved. Phases 5 and later need new approval. One phase at a time. A phase is complete when its tests pass with saved output and the docs match.

```mermaid
flowchart LR
  P0-->P1-->P2-->P3-->P4
  P2-->P5-->P6-->P7
  P4-->P7-->P8-->P9-->P10-->P11-->P12-->P13-->P14-->P15-->P16-->P17
```

### Phase 0: Baseline
- **Needs:** Approval
- **Tasks:** Inspect repo; pin Godot 4.8 patch; record SDK versions; init Git and ignore file.
- **Files:** decision log, .gitignore
- **Done when:** Versions recorded
- **Risk:** Missing tools

### Phase 1: Foundation
- **Needs:** 0
- **Tasks:** Create project with config settings; test runner with one passing and one deliberately failing check (method per C-16); debug export.
- **Files:** project.godot, tests/run_tests.gd
- **Done when:** T-51; APK opens on a phone
- **Risk:** SDK setup

### Phase 2: Board core
- **Needs:** 1
- **Tasks:** ArrowData, BoardData, Board, occupancy, blockers, try_exit.
- **Files:** core/
- **Done when:** T-01 to T-05 and T-47 board statuses pass
- **Risk:** x/y index mistakes

### Phase 3: Validator and solver
- **Needs:** 2
- **Tasks:** All error codes; Kahn solve; analyse.
- **Files:** core/validator.gd, solver.gd
- **Done when:** T-06, T-07, T-09, T-10, T-33, T-37 pass
- **Risk:** Accepting bad data

### Phase 4: Generator
- **Needs:** 3
- **Blocked:** C-04 is unresolved. Do not start until you choose.
- **Tasks:** Rng, placement, the chosen second step, mask support, duplicate key, 200-arrow fixtures.
- **Files:** core/rng.gd, generator.gd, tools/
- **Done when:** T-32, T-36, T-42, T-43, T-44 pass; 1,000 seeds solvable
- **Risk:** Draw order differs

### Phase 5: Rendering
- **Needs:** 2
- **Tasks:** Arrow drawing, camera transform, fixtures on screen.
- **Files:** view/
- **Done when:** Fixtures readable at 360x640
- **Risk:** Thin strokes

### Phase 6: Input
- **Needs:** 5
- **Tasks:** HitTester, tap, pan, pinch, mouse.
- **Files:** game/input_controller.gd
- **Done when:** T-15, T-25, T-40, T-50 pass
- **Risk:** Wrong picks

### Phase 7: Touch prototype
- **Needs:** 4, 6
- **Tasks:** Session with removal and hearts; debug level picker; install on 3 phones.
- **Files:** game/session.gd, ui debug
- **Done when:** T-08, T-52, zero wrong picks in touch matrix, developer approves feel
- **Risk:** Redesign needed

### Phase 8: Levels and loading
- **Needs:** 3, 7
- **Tasks:** Loader, schema, tutorial levels, first 20.
- **Files:** data/levels, services/
- **Done when:** T-20 passes
- **Risk:** Weak levels

### Phase 9: Assist
- **Needs:** 7
- **Tasks:** Restart, hint, tutorial overlay.
- **Files:** game/
- **Done when:** T-12, T-13, T-23, T-39
- **Risk:** Stale view

### Phase 10: Persistence
- **Needs:** 8, 9
- **Tasks:** Save, backup, migration, two sessions.
- **Files:** services/save_service.gd
- **Done when:** T-16 to T-19, T-24, T-35
- **Risk:** Data loss

### Phase 11: Screens
- **Needs:** 10
- **Tasks:** Every screen and string in the specs; themes.
- **Files:** ui/, data/strings.csv
- **Done when:** Screen done-when lines pass; T-20 messages
- **Risk:** Scope growth

### Phase 12: Feel and daily
- **Needs:** 11
- **Tasks:** Motion table, sounds, haptics, daily, streak.
- **Files:** view/, assets/
- **Done when:** T-14, T-21, T-22, T-30, T-34, T-38, T-41, T-46
- **Risk:** Noise, clock cases

### Phase 13: Content
- **Needs:** 4, 11
- **Tasks:** Work to the 300-level target, hand-tune the first 30, human play, freeze.
- **Files:** data/levels
- **Done when:** T-26 passes
- **Risk:** Review time

### Phase 14: Quality
- **Needs:** 12, 13
- **Tasks:** Profile, accessibility, size matrix.
- **Files:** any
- **Done when:** T-27, T-28, T-31, T-45
- **Risk:** Large boards

### Phase 15: Android
- **Needs:** 14
- **Tasks:** Release preset, back, lifecycle, 16 KB check.
- **Files:** export_presets.cfg
- **Done when:** T-29, T-48 and device checks
- **Risk:** Predictive back

### Phase 16: Release
- **Needs:** 15
- **Tasks:** Full regression, signing, store assets, closed test.
- **Files:** store/
- **Done when:** T-49 and pre-release gates met
- **Risk:** Testers

### Phase 17: Windows
- **Needs:** 16
- **Tasks:** Mouse, keyboard, resizable layout.
- **Files:** ui/
- **Done when:** PC regression passes
- **Risk:** Divergence

## Project Plan

| Milestone | Roadmap phases | Proof |
|---|---|---|
| Rules proven | 0-4 | headless tests |
| Playable slice | 5-10 | phone video |
| Complete game | 11-13 | full run |
| Release candidate | 14-15 | gates |
| Public release | 16 | Play listing |

Cost: tools are free; Play registration is US$25; a test phone is needed. No dates are set because team time is unknown.

## Task Checklist

### Decisions to confirm
- [ ] Name and package ID
- [ ] C-04 generator method (blocks phase 4)
- [ ] C-16 how tests run (affects phases 1-4)
- [ ] C-10 release level gate
- [ ] C-08 repository name, only if you want publishing
- [ ] C-11 to C-15 and C-23 (see risks and decisions)
- [ ] Licence
- [ ] Privacy contact email
- [ ] Ownership of the Flutter screens in the PDF

### Implementation (not started)
- [ ] Phase 0: Baseline
- [ ] Phase 1: Foundation
- [ ] Phase 2: Board core
- [ ] Phase 3: Validator and solver
- [ ] Phase 4: Generator
- [ ] Phase 5: Rendering
- [ ] Phase 6: Input
- [ ] Phase 7: Touch prototype
- [ ] Phase 8: Levels and loading
- [ ] Phase 9: Assist
- [ ] Phase 10: Persistence
- [ ] Phase 11: Screens
- [ ] Phase 12: Feel and daily
- [ ] Phase 13: Content
- [ ] Phase 14: Quality
- [ ] Phase 15: Android
- [ ] Phase 16: Release
- [ ] Phase 17: Windows

## Standard Operating Procedures

**Change:** pick task, branch, test, implement, run tests, update docs, review, merge.
**Level:** generate, validate, review, phone play, freeze id.
**Bug:** follow [debugging](../04-quality/TESTING_AND_RELEASE.md#debugging).
**Release:** bump version code, run gates, sign, test the signed build, upload, tag.

## Contributing

Follow [agent rules](AGENT.md) and [procedures](ROADMAP.md#standard-operating-procedures). No copied art, levels or code from other games. No keys or tokens in commits.
