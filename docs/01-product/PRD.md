# Product Requirements

Status: Proposed unless a line says otherwise.

## Product Requirements (PRD)

### Identity
- **Working title (Proposed):** Arrowloom. Alternatives: Pathloose, Arrowknot. A web search on 27 Dec 2026 showed no game called Arrowloom; this is not a trademark, store or package-name clearance.
- **Package ID (Proposed):** `com.jayaprakashsahu.arrowloom`. It cannot be changed after first Play release.
- **Developer:** Jaya Prakash Sahu.
- **Category:** offline 2D logic puzzle. Android first, Windows later. Godot 4.8, typed GDScript.

### Vision and objectives
An original, calm, precise arrow-escape puzzle that is easy to learn and never cheats the player with wrong taps.

| Objective | Measure (target, not achieved) |
|---|---|
| Accurate input | 0 wrong-arrow activations in the touch test matrix |
| Correct puzzles | 100% of shipped levels pass the validator |
| Smooth play | 60 FPS on the reference low-end phone |
| Easy start | First valid tap within 10 s for 8 of 10 new testers ([protocol](../04-quality/TESTING_AND_RELEASE.md#first-tap-usability-protocol)) |

### Audience
Casual logic players, students and offline players, in short sessions of 1 to 10 minutes.

### Core loop
Open level, read the board, tap a free arrow, watch it leave, repeat until empty, get stars, continue.

### Requirements
| ID | Requirement | Priority |
|---|---|---|
| R-01 | Bent multi-segment arrows on a grid | V1 |
| R-02 | Deterministic exit-path rule | V1 |
| R-03 | Accurate tap selection with ambiguity rejection | V1 |
| R-04 | 3 hearts, restart on failure | V1 |
| R-05 | Removed: Undo is excluded from V1 (see C-01) | Removed |
| R-06 | Unlimited free hints from live state | V1 |
| R-07 | Pause, resume and restore of unfinished level | V1 |
| R-08 | Level select, unlock, stars, statistics | V1 |
| R-09 | Target of 300 validated levels; first 30 hand-tuned; no near-duplicates. Release gate open (C-10) | V1 |
| R-10 | Offline daily puzzle and local streak | V1 |
| R-11 | Zoom, pan, fit and grid guide | V1 |
| R-12 | Light and dark themes, reduced motion, accessibility | V1 |
| R-13 | Sound and haptic switches | V1 |
| R-14 | No account, network, ads or purchases | V1 |
| R-15 | Versioned, recoverable local save | V1 |
| R-16 | Tutorial on real rules | V1 |
| R-17 | Support boards of at least 200 arrows | V1 |
| R-18 | Irregular board shapes by mask | V1 |
| R-19 | Performance and stability gates | V1 |

### Modes
Classic (V1), Daily (V1). Limited-move and timed challenges and endless mode are future options.

### Non-objectives
3D, multiplayer, leaderboards, accounts, cloud save, ads, purchases, coins, public level sharing.

### Acceptance
Release needs every V1 requirement linked to a passing test in [traceability](../05-delivery/TRACEABILITY.md#requirements-traceability) and every gate in [pre-release](../04-quality/TESTING_AND_RELEASE.md#pre-release-gates) met.

### Dependencies and risks
Godot export templates, Android SDK and JDK, a test phone, and testers for Play. See [risk register](../05-delivery/RISKS_AND_DECISIONS.md#risk-register).

## Functional Specification

Detailed behaviour that extends the [PRD](PRD.md#product-requirements-prd). Rule formulas are in [algorithms](../03-engineering/RULES_AND_ALGORITHMS.md#algorithm-specification).

### Level states
```mermaid
stateDiagram-v2
  [*] --> Loading
  Loading --> Playing: valid level
  Loading --> Error: invalid data
  Playing --> Paused: pause, back, app hidden
  Paused --> Playing: continue
  Playing --> Completed: no arrows left
  Playing --> Failed: hearts reach 0
  Failed --> Loading: restart
  Completed --> Loading: next or replay
```

### Actions
| Action | Allowed in | Response | Failure or edge case |
|---|---|---|---|
| Tap free arrow | Playing | Remove, record removal, animate | Arrow already removed: ignore |
| Tap blocked arrow | Playing | Heart -1, show blocker | Same arrow within 600 ms: ignore |
| Tap empty or ambiguous spot | Playing | Nothing; ambiguous shows zoom tip | Never costs a heart |
| Hint | Playing | Highlight one free arrow | Always exists while arrows remain on a valid level |
| Restart | Playing, Paused, Failed | Confirm if progress exists, reload | Cancel keeps state |
| Pause | Playing | Freeze animations | Already paused: ignore |
| Zoom, pan | Playing | Move view only | Clamped to board bounds |
| Grid guide | Playing | Show dots and selected exit guides | Saved as preference |

### Completion transaction
1. Active arrow count becomes 0.
2. Compute stars from hearts left.
3. Keep the best of old and new stars; unlock the next level once.
4. Save, then show the result screen. A repeated call changes nothing.

### Feature dependencies
Hint and completion depend on board state. Daily depends on the generator and validator. Statistics depend on state events only.

### Priority
P0: rules, input, levels, save. P1: hint, tutorial, screens, audio. P2: daily, themes. Share is not in V1.
