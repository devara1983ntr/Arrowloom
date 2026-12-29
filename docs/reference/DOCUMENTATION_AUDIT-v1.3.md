# Documentation Audit (1.3)

Date: 28 December 2026. Scope: documentation only. No game code, scene, level file, build, repository or push was made.

## Sources inspected
| Source | Where it came from | Use |
|---|---|---|
| Documentation 1.2 zip, 21 files | uploaded | read in full, corrected |
| Documentation 1.1 zip, 60 files | copy kept from the earlier session, not re-uploaded | line comparison and mapping check |
| Supplementary prompt | uploaded | requirements |
| prompt.md (1.1 version) | earlier session output | approval boundary |
| Screenshot PDF | present in uploads | not re-inspected |
| Model scripts behind 1.2 claims | earlier session workspace, **not in the 1.2 zip** | rewritten and rerun |

## Findings in 1.2
| Severity | Finding | Action |
|---|---|---|
| Critical | prompt.md referenced 1.1 and files that no longer exist | rewritten |
| Critical | Phase 2 exit required hearts, which arrive in phase 7 | T-03 split |
| High | Level count stated three different ways; "300 gate" overstated as decided | C-09, C-10 |
| High | try_exit had two incompatible return forms | MoveResult |
| High | Hit test mixed board units and dp | one dp procedure |
| High | Difficulty bands contradict model output | marked unusable, C-13 |
| High | Daily Retry could repeat the same failure; session not restorable after generator change | bounded state, snapshot |
| High | Test command cannot run in the Android editor | C-16 |
| High | Agent file both demanded and recorded approval; push permissions conflicted | wording fixed; C-08 reopened |
| Medium | Mask representation, hashes, symmetry rule, complexity claim, orientation baseline underspecified | defined |
| Medium | 40 dp calendar cells, sp units, missing screen states and strings | fixed |
| Medium | Research table had two games with figures | eight entries, gaps marked Unavailable |
| Medium | 200-arrow, masked-seed claims not reproducible from the package | evidence package added |

The 1.2 golden vectors, 200-arrow vector and masked-seed result did reproduce. Lines dropped from 1.1 to 1.2 were Undo, the tutorial exception and superseded level wording; no other requirement loss was found by line comparison.

## Checks run
Command: `python3 check_docs.py <docs> <1.1 docs>` (Python 3). All checks passed: 21 files; 141 relative links and anchors; code fences; no images; no TODO/FIXME/TBD; no key patterns; 19 requirement ids; 51 active tests defined and placed in a phase; no stale version wording; no active Undo; example level order; store text limits; 8 games; all 1.1 files mapped. The first run raised two false positives (a historical conflict row and the phrase "cannot be undone"); those two filters were narrowed.

Model: `python3 verify_model.py`: all checks passed (xorshift, daily seeds, 4 golden vectors, 10,000 seeds solvable, 500 masked seeds, full mask equals none, symmetry key). `node verify_vectors.js` reproduced the vectors.

External links: 29 total; 9 pages read from stored copies, 17 seen only as search excerpts, 3 not checked. No live HTTP status check was possible.

## Not verified
Mermaid syntax (parser could not be installed; only the diagram type line was checked) and rendering; anything in Godot, including signatures, back navigation, sizing and speed; any phone; asset downloads and three font licences; name, trademark, package id; Hindi text; fun and difficulty.

## Verdict
**Not final.** C-04 blocks phase 4; C-16 affects how phases 1-4 can be proven; C-10 blocks release. See the [register](05-delivery/RISKS_AND_DECISIONS.md#conflict-and-unresolved-decision-register).
