# Traceability and Features

Status: Proposed unless a line says otherwise.

## Requirements Traceability

No test has been run on game code. "Proposed" means specified, not built.

| Req | Feature | Design | Phase | Tests | Status |
|---|---|---|---|---|---|
| R-01 | bent arrows | [Level system](../03-engineering/LEVEL_SYSTEM.md#level-system) | 2, 3, 5 | T-05, T-06 | Proposed |
| R-02 | exit rule | [Rules](../03-engineering/RULES_AND_ALGORITHMS.md#algorithm-specification) | 2 | T-01, T-02, T-03, T-04, T-47 | Proposed |
| R-03 | accurate taps | [Hit test](../03-engineering/RULES_AND_ALGORITHMS.md#collision-blocking-and-hit-testing) | 6, 7 | T-15, T-25, T-40, T-50 | Proposed |
| R-04 | hearts | [Conditions](../02-design/GAME_DESIGN.md#conditional-logic) | 7, 9 | T-52, T-39 | Proposed |
| R-05 | removed: Undo | [C-01](RISKS_AND_DECISIONS.md#conflict-and-unresolved-decision-register) | none | retired T-11 | Removed |
| R-06 | free hints | [Hints](../03-engineering/RULES_AND_ALGORITHMS.md#hint-system) | 9 | T-13, T-23 | Proposed |
| R-07 | resume | [Data](../03-engineering/ARCHITECTURE.md#data-architecture) | 10, 12 | T-16, T-34, T-46 | Proposed |
| R-08 | progress | [Screens](../02-design/SCREENS_AND_FLOWS.md#screen-specifications) | 7, 10, 11 | T-08, T-17 | Proposed |
| R-09 | 300-level target, 30 hand-tuned | [Tiers](../03-engineering/LEVEL_SYSTEM.md#level-system) | 13 | T-26, T-44 | Proposed; gate open C-10 |
| R-10 | daily and streak | [Daily](../02-design/GAME_DESIGN.md#daily-puzzle-and-streak) | 12 | T-22, T-30, T-38, T-46 | Proposed |
| R-11 | zoom, pan, grid | [Gestures](../02-design/SCREENS_AND_FLOWS.md#gestures-and-input) | 5, 6 | T-15, T-28, T-50 | Proposed |
| R-12 | themes and access | [Design system](../02-design/DESIGN_SYSTEM.md#design-system) | 11, 14 | T-28, T-31, T-45 | Proposed; C-12, C-15 |
| R-13 | sound and haptics | [Motion](../02-design/DESIGN_SYSTEM.md#animation-specification) | 12 | T-21, T-41 | Proposed |
| R-14 | offline, no ads | [Security](../03-engineering/SECURITY_AND_PRIVACY.md#security) | 15 | T-29 | Proposed |
| R-15 | safe save | [Data](../03-engineering/ARCHITECTURE.md#data-architecture) | 10 | T-18, T-19, T-24, T-35 | Proposed |
| R-16 | tutorial | [Tutorial](../02-design/GAME_DESIGN.md#game-design-document) | 9, 11, 14 | T-39, T-45 | Proposed; C-11 |
| R-17 | boards of at least 200 arrows | [Capacity](../03-engineering/LEVEL_SYSTEM.md#level-generation-generator-version-1) | 4, 14 | T-42, T-27 | Proposed |
| R-18 | irregular masks | [Mask rules](../03-engineering/LEVEL_SYSTEM.md#level-system) | 3, 4 | T-37, T-43 | Proposed |
| R-19 | performance and stability | [Performance](../03-engineering/PLATFORMS_AND_PERFORMANCE.md#performance) | 14, 16 | T-27, T-49 | Proposed |

Other active tests cover shared foundations: T-07, T-09, T-10, T-33 (validator and solver, phase 3), T-12 (restart, 9), T-14 (animation, 12), T-20 (load errors, 8 and 11), T-32, T-36 (generator, 4), T-48 (back, 15), T-51 (runner, 1).

## Feature Matrix

Complexity: L low, M medium, H high. Gameplay logic is in [functional spec](../01-product/PRD.md#functional-specification).

| Feature | Purpose and benefit | Where | Depends | Cost | Test | Release |
|---|---|---|---|---|---|---|
| Classic play | core fun | Gameplay | rules | M | T-01..05 | V1 |
| Accurate taps | trust | Gameplay | view | H | T-15, T-25 | V1 |
| Zoom, pan, grid | read big boards | Gameplay | input | M | T-27 | V1 |
| Hearts | meaningful choice | Gameplay | session | L | T-52 | V1 |
| Restart | retry | toolbar, Pause | loader | L | T-12 | V1 |
| Hint | unstick | toolbar | solver | L | T-13 | V1 |
| Tutorial | learn | levels 1-3 | UI | M | T-39, T-45 | V1 |
| Levels and stars | progress | Level Select | save | M | T-17 | V1 |
| Statistics | feedback | Statistics | events | L | T-17 | V1 |
| Daily and streak | return reason | Daily | generator | M | T-30 | V1 |
| Themes, motion, colour | comfort, access | Settings | theme | M | T-31 | V1 |
| Sound, haptics | feedback | Settings, Pause | assets | L | device check | V1 |
| Validator, generator | correct content | tools | core | M | T-26 | V1 tooling |
| Share card | spread | Completion | platform | M | device check | Future |
| Achievements | goals | Statistics | save | M | new tests | Future |
| Challenge modes | variety | Home | rules | H | new tests | Future |
