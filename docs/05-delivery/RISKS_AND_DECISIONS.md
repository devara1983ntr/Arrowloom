# Risks and Decisions

Status: Proposed unless a line says otherwise.

## Risk Register

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Wrong-arrow taps | High | High | ambiguity rule, early device tests |
| Crowded market | High | High | quality, honest goals |
| Looks like a clone or name clash | Medium | High | original identity, trademark search |
| Dense boards unreadable | Medium | High | zoom, caps, playtest |
| Generated levels feel dull | Medium | Medium | filters and hand review |
| Cannot find 12 testers | Medium | High | recruit early |
| Store policy changes | Medium | Medium | recheck before release |
| Save loss | Low | High | backup and tests |
| Scope growth | Medium | Medium | V1 table only |
| Back navigation fails under target 36 | Unknown | High | device test T-48 early |
| Phone-only tooling blocks tests or release | Medium | High | resolve C-16; try GABE early |
| Difficulty tiers feel wrong | High | Medium | recalibrate (C-13), playtest |

## Decision Log

Status words: **Existing** (set by your written instruction), **Verified** (checked, evidence named), **Proposed** (documented default awaiting you), **Unresolved** (needs your choice). "Superseded" rows are history only.

| ID | Decision | Status | Source or reason |
|---|---|---|---|
| D-01 | Godot 4.8, typed GDScript | Existing | prompt.md |
| D-02 | Bent path arrows | Existing | supplementary §1 |
| D-03 | Topological solver | Existing | supplementary §1; proof in rules |
| D-04 | 3 hearts, blocked tap costs 1 | Existing | supplementary §2 |
| D-05 | Keep Undo | Superseded by C-01 | history |
| D-06 | No ads or purchases | Existing | supplementary §2 |
| D-07 | 100 minimum, 300 target | Superseded by C-09 and C-10 | history |
| D-08 | Name Arrowloom | Unresolved | trademark, store and package checks not done |
| D-09 | Licence | Unresolved | none added |
| D-10 | Flutter app in the screenshot PDF | Unresolved | ownership unknown |
| D-11 | Privacy contact email | Unresolved | developer must choose |
| D-12 | Two-step generator | Unresolved | same question as C-04 |
| D-13 | No Share button in V1 | Proposed | earlier files contradicted each other |
| D-14 | Separate classic and daily sessions | Proposed | one slot lost progress |
| D-15 | Android backup off | Proposed | matches local-only privacy text |
| D-16 | Undo stays | Superseded by C-01 | history |
| D-17 | 1.1 file layout | Superseded by C-02 | history |

## Conflict and Unresolved-Decision Register

### Open: your decision needed
| ID | Where (sources and requirement) | Conflict or question | Options and consequences | Blocks |
|---|---|---|---|---|
| C-04 | Level system, generator; supplementary §1.5; R-09 | Is the orientation pass part of generator 1? | A: keep; vectors stand. B: remove; new generator 2 and vectors, 44-54% free arrows in model, tiers re-measured | Phase 4 |
| C-08 | supplementary §9; prompt.md "Rules"; Agent | One new public repository allowed, versus no push unless you name it | Give a repository name; or state that the agent may choose; or keep publishing off | Any push |
| C-10 | PRD R-09; supplementary §1.6 ("target, proposed"); PRD-001 §19 (a smaller validated set is allowed); 1.2 C-06 | Is 300 a hard release gate? | A: release only at 300; longer content work. B: release at a lower approved number, keep 300 as target | Release |
| C-11 | Game design, tutorial step 2; R-16; 1.2 C-03 | How to teach a blocked arrow without breaking the heart rule | A: highlight only (draft). B: invite a tap that costs a heart, then explain | Phase 9 |
| C-12 | Screens, gestures and Gameplay layout; R-12 | Zoom buttons listed as the pinch alternative but not on screen | A: add + and - to the bottom bar (5 x 56 dp fits 360 dp). B: no buttons; pinch only, weaker access | Phase 11 |
| C-13 | Level system, metrics and tiers; R-09 | Score bands do not match model output | A: recalibrate bands after playtests (tier table meanwhile). B: set bands now from model quantiles, unproven for humans | Phase 13 |
| C-14 | Game design, daily; R-10 | What if all 20 seeds fail | A: unavailable message, streak rules unchanged so the day is missed (draft). B: bundled hand-checked fallback puzzles. C: do not count such a day against the streak | Phase 12 |
| C-15 | Screens, common rules; R-12 | 130% text with no control, and Android font setting not assumed to apply | A: add a text-size setting. B: read the system scale through native code, needs a plugin. C: drop the 130% requirement | Phase 11 |
| C-16 | Testing; prompt.md; phone-only environment | Command-line tests cannot run in the Android editor; CI needs a repository | A: in-app test scene (proposed). B: Linux userland on the phone, untested. C: authorise a repository and hosted CI (see C-08) | Phases 1-4 evidence |
| C-23 | Testing, first-tap protocol; PRD objective | When the 10 s timer starts | A: Home visible (draft). B: app icon tap, includes load time | Phase 14 |

### Resolved or clarified
| ID | Conflict | Resolution | Status | Type |
|---|---|---|---|---|
| C-01 | Undo in early prompts versus No Undo | removed; saved removal list stays for resume | Existing | approved decision (supplementary §1.4) |
| C-02 | 60 files versus canonical structure | canonical structure with mapping | Existing | approved decision |
| C-03 | Tutorial heart exception versus one heart rule | no exception; presentation moved to C-11 | Existing | approved decision (supplementary §2) |
| C-05 | Hint auto-pan versus still board | edge indicator, no pan | Existing | approved decision (your reconciliation prompt) |
| C-06 | 1.2 recorded "300 is the V1 gate" | overstated; replaced by C-09 and C-10 | Superseded | correction |
| C-07 | Documentation only versus phases 0-4 | prompt.md approves 0-4 for building; documentation tasks authorise none | Existing | clarification |
| C-09 | PRD 300, traceability "100 or more", D-07 100 minimum | 300 is the V1 target everywhere | Existing | correction |
| C-17 | T-03 needed hearts in phase 2 | split into T-03 (board) and T-52 (session) | Proposed | correction |
| C-18 | Portrait only versus Android 16 large screens | declare a game (exempt); centred tablet column | Proposed | clarification |
| C-19 | try_exit returns int in contract, BLOCKED(id) in pseudocode | MoveResult type | Proposed | correction |
| C-20 | Mask as Dictionary versus coordinate list | list in JSON, Dictionary at run time, empty list rejected | Proposed | clarification |
| C-21 | Content hash ignored the mask; "sorted data" versus compact array | defined content hash and symmetry key | Proposed | correction |
| C-22 | Daily session could not be restored after a generator change | store the board snapshot | Proposed | correction |
| C-24 | "Unblocks most" undefined | count of arrows it currently blocks | Proposed | clarification |
| C-25 | prompt.md named v1.1 and removed files | updated | Existing | correction |

"Proposed" rows are documented defaults. Reject any of them and the listed text changes.
