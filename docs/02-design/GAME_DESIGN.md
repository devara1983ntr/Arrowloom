# Game Design

Status: Proposed unless a line says otherwise.

## Game Design Document

### Concept
A board holds bent arrows on a dot grid. An arrow leaves snake-style, head first, only if the straight line in front of its head is clear. Clear all arrows to win.

### Rules in plain words
- Look only ahead of the arrowhead, to the edge of the grid.
- Bends and tail do not need extra room because they follow the head's track.
- A blocked tap costs one of 3 hearts.
- Removing arrows only creates space, so a valid level never reaches a dead end.

### Where the challenge comes from
Finding free arrows on a dense board without spending hearts: visual search and reading dependencies.

### Difficulty ladder
Six tiers, beginner to master. Exact bounds are in [level system](../03-engineering/LEVEL_SYSTEM.md#level-system).

### Tutorial
1. One arrow: "Tap it."
2. Two arrows: the blocked one is explained by highlight (current draft, open as C-11). Hearts follow the normal rule.
3. Bent arrow: only the head direction matters.
4. Zoom and hint appear when first needed.
It is skippable and replayable from Settings.

### Rewards and replay
Stars equal hearts left (1 to 3). Collections, daily puzzle and replay for 3 stars.

### Future mechanics
Locked arrows or rotators would break the no-dead-end property and need a new solver and review.

## Gameplay: Input to State

```mermaid
sequenceDiagram
  participant P as Player
  participant I as InputController
  participant R as Rules
  participant S as Session
  participant V as BoardView
  P->>I: release finger
  I->>I: reject if drag or multi-touch
  I->>R: nearest arrow id
  R->>S: blockers(id)
  alt no blockers
    S->>S: remove, record, save
    S->>V: arrow_exited(id)
  else blocked
    S->>S: hearts minus 1
    S->>V: arrow_blocked(id, blocker)
  end
```

State changes at the moment of release. Animation is only a picture of a result that already happened, so the player can tap the next arrow immediately.

Related: [conditions](GAME_DESIGN.md#conditional-logic), [gestures](SCREENS_AND_FLOWS.md#gestures-and-input), [animation](DESIGN_SYSTEM.md#animation-specification).

## Conditional Logic

| Question | Rule |
|---|---|
| When is an arrow selectable? | State is Playing and the arrow is active |
| When can it exit? | No active arrow occupies its exit ray |
| Blocked? | Stays; heart -1; first blocker on the ray flashes |
| Tutorial hearts? | Same rule as every level: a blocked tap costs 1 heart (C-03) |
| Timer? | No countdown or time limit. Elapsed play time is recorded and shown on completion |
| Elapsed time? | Counts only in Playing |
| Tap during animation? | Accepted for other arrows |
| Two fingers? | Zoom or pan only; cancels any pending tap |
| Board empty? | Completed, once |
| Hearts 0? | Failed; input locked; Restart or Level Select |
| Hint available? | Playing and at least one active arrow |
| Restart? | All arrows return, hearts 3, history cleared |
| App hidden? | Save session, enter Paused |
| Level changed by update? | Discard stored session if content hash differs |

## Physics Decision

**Decision: no physics engine.** No physics bodies, areas or collision shapes. Blocking is an integer lookup in an occupancy grid, which is exact, testable headless and identical on every device.

Logical movement is instant. Visual movement slides the drawing along its own polyline and then along the exit ray. Visual closeness or line thickness never counts as a collision. See [collision rules](../03-engineering/RULES_AND_ALGORITHMS.md#collision-blocking-and-hit-testing).

## Daily Puzzle and Streak

- Date = device local date `YYYY-MM-DD`. Seed: see [test vectors](../03-engineering/LEVEL_SYSTEM.md#golden-test-vectors).
- Board 10x14, target 35, lmin 2, lmax 7, [generator 1](../03-engineering/LEVEL_SYSTEM.md#level-generation-generator-version-1).
- If validation fails or fewer than 18 arrows are placed, try `(seed + i) mod 2^32` for i = 1 to 19 in order.
- If all 20 fail, show "Today's puzzle isn't available" with Back. No Retry, because the same inputs give the same result (current draft, open as C-14). In a model run of 2027-2029, 64 of 1096 dates needed a later seed, at most the third; none failed.

- Generate in a worker thread; show a spinner after 300 ms.
- One daily session, saved separately from the classic session, holding the date, generator version, seed and exact board.
- When the app loads or the Daily screen opens, a session whose date is not today is discarded. A puzzle already open in memory may be finished after midnight and counts for **its own** date.
- Date and time zone are the device's local ones. Travel or a clock change can repeat or skip a date. An offline app cannot prevent this; there is no penalty.
- Streak = consecutive completed dates ending today or yesterday; otherwise 0. Dates later than today are ignored until reached (proposed).
- Replaying a completed date does not add to the streak.
- A generator change needs a new version number; completed dates stay completed.
