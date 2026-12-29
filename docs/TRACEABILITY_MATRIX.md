# Arrowloom — Requirements & Test Traceability Matrix

**Baseline:** Arrowloom v1.3 Documentation + `ORIGINAL_REQUEST.md` (2026-12-29)  
**Scope:** Phases 0–4 authorised (**STOP after Phase 4**). Phases 5–17 are **DEFERRED**.  
**Status Convention:**
- `PASS` — actually executed and succeeded in this workspace.
- `PLANNED` — inside authorised Phases 0–4 scope, not yet implemented/executed.
- `DEFERRED` — outside Phases 0–4 scope (Phase 5+); requires separate approval.
- `RETIRED` — removed by approved decision (`C-01`).

> **Phase 4 Status Note:** Phases 0, 1, 2, 3, and 4 are implemented and verified (`TestFoundation` + `TestCoreArch` + `TestGameplay` + `TestSolverValidator` + `TestGenerator`: 68/68 PASS, `T-51` FAIL exit `1` under `--include-deliberate-fail`). Generator v1 (C-04 Option A) in `core/rng.gd` and `core/generator.gd` achieves bit-exact SHA-256 parity with the v1.3 reference `model.py` across RNG, daily seeds, all 4 golden vectors (`tiny`, `mid`, `daily`, `capacity`), and `ring_mask`. Bulk CLI verification (`tools/validate_levels.gd -- --bulk`) passed all checks (`FAILURES=0`; worker `125,667 ms`, independent reviewer `130,705 ms`). **Phase 4 Gate: PASS** (`reviewer_phase4_1`: `APPROVE`, 0 Crit/Maj, 4 Minor, 45/45 unseen probes; whole-project `auditor_phase4_1`: `CLEAN`, 12/12 unseen boards). Generated boards are **NOT** claimed to be player-tested. **STOP at Phase 4** — Phases 5–17 remain deferred. `services/save_service.gd` omits `class_name SaveService` because Godot 4.8 rejects a `class_name` matching its `[autoload]` singleton name (`SaveService`).

---

## 1. Requirements Traceability (`R-01` to `R-19`)

| Req ID | Requirement Summary (`PRD.md`) | Priority | Phase(s) | Planned / Actual Module(s) | Linked Tests | Current Status |
|---|---|---|---|---|---|---|
| **R-01** | Bent multi-segment arrows on a grid | V1 | 1 *(data)*, 2, 3, 5 | `core/arrow_data.gd`, `core/board_data.gd`, `core/board.gd`, `core/validator.gd` *(P5 `view/` deferred)* | `T-05`, `T-06`, `T-33` | PARTIAL (P1 data, P2 `T-02`/`T-05`, P3 `T-06`/`T-07`/`T-33` PASS; P5 view DEFERRED) |
| **R-02** | Deterministic exit-path rule | V1 | 2, 3, 4 | `core/board.gd`, `core/move_result.gd`, `core/solver.gd`, `core/generator.gd` | `T-01`, `T-02`, `T-03`, `T-04`, `T-09`, `T-10`, `T-36`, `T-47` | **PASS** *(Phase 2 `TestGameplay`, Phase 3 `TestSolverValidator`, Phase 4 `T-36` generated flips)* |
| **R-03** | Accurate tap selection with ambiguity rejection | V1 | 6, 7 | `game/hit_tester.gd`, `game/input_controller.gd` | `T-15`, `T-25`, `T-40`, `T-50` | DEFERRED (Phase 6–7) |
| **R-04** | 3 hearts, restart on failure *(C-17 reconciled into P2)* | V1 | 2 *(core)*, 7/9 *(UI)* | `game/session.gd`, `core/board.gd` *(UI deferred)* | `T-12`, `T-39`, `T-52` | PARTIAL (P2 core rules PASS; UI DEFERRED) |
| **R-05** | **Removed:** Undo excluded from V1 (`C-01`) | Removed | None | None | `T-11` (retired) | RETIRED (`C-01`) |
| **R-06** | Unlimited free hints from live state (`C-05`, `C-24`) | V1 | 2 *(core)*, 9 *(UI)* | `game/session.gd` *(P9 edge indicator UI & logging deferred)* | `T-13`, `T-23` | PARTIAL (P2 core `hint()` PASS; logging & UI DEFERRED) |
| **R-07** | Pause, resume, and restore of unfinished level | V1 | 1 *(foundation)*, 2 *(board sync)*, 10/12 *(UI/lifecycle)* | `game/session.gd`, `services/save_service.gd` | `T-16`, `T-34`, `T-46` | PARTIAL (P1 foundation & P2 live board sync PASS; `T-16` lifecycle/UI DEFERRED) |
| **R-08** | Level select, unlock, stars, statistics | V1 | 1 *(save)*, 2 *(stars)*, 7/10/11 *(UI)* | `game/session.gd`, `services/save_service.gd` *(P11 screens deferred)* | `T-08`, `T-17` | PARTIAL (P1 `T-17` & P2 `T-08` PASS; UI DEFERRED) |
| **R-09** | Target 300 validated levels; 30 hand-tuned; no near-duplicates (`C-10` open) | V1 | 1 *(shape_key)*, 3 *(D4 check)*, 4 *(gen)*, 13 *(pack)* | `core/board_config.gd` *(P1/P3 D4 `shape_key` PASS)*, `core/generator.gd` *(P4 gen PASS)* | `T-26`, `T-32`, `T-44` | PARTIAL (P1/P3 `shape_key` PASS; P4 Generator v1 C-04 A PASS, NOT player-tested; 300-level pack DEFERRED; `C-10` open) |
| **R-10** | Offline daily puzzle and local streak (`C-14`, `C-22`) | V1 | 1 *(snapshot)*, 4 *(seed)*, 12 *(mode)* | `game/session.gd` *(P1 C-22 snapshot PASS)*, `core/rng.gd` *(P4 seed PASS)* | `T-22`, `T-30`, `T-38`, `T-46` | PARTIAL (P1 C-22 snapshot PASS; P4 daily seed & 2027–2029 retry sweep PASS; daily mode/UI DEFERRED; `C-14` open) |
| **R-11** | Zoom, pan, fit, and grid guide | V1 | 5, 6 | `view/camera.gd`, `game/input_controller.gd` | `T-15`, `T-28`, `T-50` | DEFERRED (Phase 5–6) |
| **R-12** | Light/dark themes, reduced motion, accessibility (`C-12`, `C-15` open) | V1 | 11, 14 | `ui/` | `T-28`, `T-31`, `T-45` | DEFERRED (Phase 11/14; `C-12`/`C-15` open) |
| **R-13** | Sound and haptic switches | V1 | 12 | `services/audio_service.gd` | `T-21`, `T-41` | DEFERRED (Phase 12) |
| **R-14** | No account, network, ads, or purchases | V1 | 0 *(config)*, 15 *(audit)* | `export_presets.cfg` (`permissions/internet=false`) | `T-29` | PARTIAL (config enforced in P0; `T-29` airplane-mode device check DEFERRED) |
| **R-15** | Versioned, recoverable local save | V1 | 1 *(service)*, 10 *(UI)* | `services/save_service.gd`, `game/session.gd` | `T-18`, `T-19`, `T-24`, `T-35` | PARTIAL (P1 `T-17/18/19/35` PASS; `T-24` full-disk sim & UI toast DEFERRED) |
| **R-16** | Tutorial on real rules (`C-03`, `C-11` open) | V1 | 9, 11, 14 | `ui/` | `T-39`, `T-45` | DEFERRED (Phase 9/11/14; `C-11` open) |
| **R-17** | Support boards of at least 200 arrows | V1 | 4 *(gen/vector)*, 14 *(perf)* | `core/generator.gd`, `core/board.gd`, `tools/validate_levels.gd` | `T-42`, `T-27` | PARTIAL (P4 `T-42` 200-arrow vector & 20-seed repeatability PASS; `T-27` Android device perf DEFERRED) |
| **R-18** | Irregular board shapes by mask (`C-20`, `C-21`) | V1 | 1, 2, 3, 4 | `core/board_data.gd`, `core/board_config.gd`, `core/board.gd`, `core/validator.gd`, `core/generator.gd` | `T-37`, `T-43` | **PASS** *(P1 mask/hash/shape_key, P2 ray, P3 validator, P4 ring mask + `T-43` 500 masked seeds + 20 full=none)* |
| **R-19** | Performance and stability gates | V1 | 14, 16 | Full app + Android device profiling | `T-27`, `T-49` | DEFERRED (Phase 14/16; physical device required) |

---

## 2. Test Case Traceability (`T-01` to `T-52`; 51 Active + 1 Retired)

| Test ID | Description (`TESTING_AND_RELEASE.md`) | Req(s) | Phase | Module / Harness | Status |
|---|---|---|---|---|---|
| **T-01** | Four head directions produce correct exit ray | `R-02` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-02** | Free arrow is removed *(bent multi-segment final dir)* | `R-02` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-03** | Blocked arrow: board unchanged, `BLOCKED` with first blocker *(split from `T-52` per C-17)* | `R-02` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-04** | Head on grid edge is free | `R-02` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-05** | Bent arrow beside a ray causes no false block | `R-01` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-06** | Own cell on ray, overlap, gap, one cell rejected | `R-01` | 3 | `tests/test_solver_validator.gd` | **PASS** *(Phase 3 `TestSolverValidator`)* |
| **T-07** | Empty level rejected | `R-01` | 3 | `tests/test_solver_validator.gd` | **PASS** *(Phase 3 `TestSolverValidator`)* |
| **T-08** | Single arrow completes once (idempotent) | `R-08` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-09** | Two arrows facing each other unsolvable | `R-02` | 3 | `tests/test_solver_validator.gd` | **PASS** *(Phase 3 `TestSolverValidator`)* |
| **T-10** | Many free arrows, random orders all clear the board | `R-02` | 3 | `tests/test_solver_validator.gd` | **PASS** *(Phase 3 `TestSolverValidator`)* |
| **T-11** | Undo then redo | `R-05` | None | None | **RETIRED** (`C-01`) |
| **T-12** | Restart equals initial state | `R-04` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-13** | Hint always returns a free arrow | `R-06` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-14** | Rapid taps, restart mid-animation consistent | `R-02`, `R-11` | 12 | Animation / view integration | DEFERRED |
| **T-15** | Drag, pinch, second finger never removes arrow | `R-03`, `R-11` | 6 | `game/input_controller.gd` | DEFERRED |
| **T-16** | Background, lock, process kill restores session | `R-07` | 10 *(UI)* / 15 *(OS)* | Android lifecycle integration | DEFERRED |
| **T-17** | Save and reload identical | `R-08`, `R-15` | 1 | `tests/test_core_arch.gd` | **PASS** *(Phase 1 `TestCoreArch`)* |
| **T-18** | Corrupt save restores backup / fresh + notice | `R-15` | 1 | `tests/test_core_arch.gd` | **PASS** *(Phase 1 `TestCoreArch`)* |
| **T-19** | Newer save schema left untouched | `R-15` | 1 | `tests/test_core_arch.gd` | **PASS** *(Phase 1 `TestCoreArch`)* |
| **T-20** | Invalid level rejected cleanly with error | `R-01` | 8 | `services/level_loader.gd` | DEFERRED |
| **T-21** | Missing asset falls back silently | `R-13` | 12 | `services/audio_service.gd` | DEFERRED |
| **T-22** | Daily generation fails (20 seeds) shows unavailable (`C-14`) | `R-10` | 12 | Daily mode | DEFERRED |
| **T-23** | No free arrow on hint search logs error & offers Restart | `R-06` | 2 *(core)* / 9 *(UI/log)* | `tests/test_gameplay.gd` | PARTIAL *(core returns `-1`, no increment; `push_error`/logging & Restart UI deferred to Phase 9)* |
| **T-24** | Storage full / write error handled gracefully | `R-15` | 1 *(logic)* / 10 *(UI)* | `services/save_service.gd` | PLANNED *(write error return paths exist; disk-full sim & UI DEFERRED)* |
| **T-25** | Ambiguous tap causes no penalty | `R-03` | 6 | `game/hit_tester.gd` | DEFERRED |
| **T-26** | All shipped levels pass validator | `R-09` | 13 | `tools/validate_levels.gd` | DEFERRED |
| **T-27** | 200-arrow board meets performance targets | `R-17`, `R-19` | 14 | Device profiler | DEFERRED |
| **T-28** | Screen sizes `360x640 dp` to tablet, text 130%, no clipping | `R-11`, `R-12` | 14 | UI device matrix | DEFERRED |
| **T-29** | Airplane mode, first run works fully offline | `R-14` | 15 | Physical device | DEFERRED |
| **T-30** | Same date and version twice gives same daily puzzle | `R-10` | 4 *(seed)* / 12 *(mode)* | `tests/test_generator.gd`, `tools/validate_levels.gd` | PARTIAL *(P4 daily seed & 2027–2029 retry sweep PASS; daily mode/UI DEFERRED)* |
| **T-31** | Screen reader, reduced motion, contrast meet design rules | `R-12` | 14 | UI accessibility audit | DEFERRED |
| **T-32** | Golden vectors (`tiny`, `mid`, `daily`, `capacity`, RNG, daily seeds) match exactly | `R-09`, `R-17` | 4 | `tests/test_generator.gd`, `tests/fixtures/golden_vectors.json`, `tools/validate_levels.gd` | **PASS** *(Phase 4 bit-exact SHA-256 parity pre & post harden)* |
| **T-33** | One fixture per validator error code (12 codes, Groups 1–5) | `R-01` | 3 | `tests/test_solver_validator.gd`, `tests/fixtures/error_fixtures.json` | **PASS** *(Phase 3 `TestSolverValidator`)* |
| **T-34** | Leave classic mid-level, play daily, return — classic intact | `R-07` | 1 | `tests/test_core_arch.gd` | **PASS** *(Phase 1 `TestCoreArch`)* |
| **T-35** | Corrupt main save, write once — good backup not overwritten | `R-15` | 1 | `tests/test_core_arch.gd` | **PASS** *(Phase 1 `TestCoreArch`)* |
| **T-36** | Flip test: generated head segment ray check agrees | `R-02` | 3/4 | `tests/test_solver_validator.gd`, `tests/test_generator.gd` | **PASS** *(P3 fixed boards + P4 generated flips agree with `Board.has_self_ray` & `Validator`)* |
| **T-37** | Mask fixtures: ray crossing hole does not block | `R-18` | 2/3 | `tests/test_gameplay.gd`, `tests/test_solver_validator.gd` | **PASS** *(P2 ray-through-hole + P3 validator/solver mask checks)* |
| **T-38** | Streak across month/year end and missed day | `R-10` | 12 | Daily streak logic | DEFERRED |
| **T-39** | Blocked tap loses 1 heart in tutorial and normal (`C-03`) | `R-04`, `R-16` | 2 *(rule)* / 9 *(tutorial)* | `tests/test_gameplay.gd` | PARTIAL *(P2 `TestGameplay` single heart rule C-03 PASS; P9 tutorial UI DEFERRED)* |
| **T-40** | Cell below `24 dp` returns zoom tip, no action | `R-03` | 6 | `game/hit_tester.gd` | DEFERRED |
| **T-41** | Volume 0, sound off, haptics off produce silence / no vibration | `R-13` | 12 | `services/audio_service.gd` | DEFERRED |
| **T-42** | 200-arrow vector and fixtures valid, hash matches | `R-17` | 4 | `tests/test_generator.gd`, `tools/validate_levels.gd` | **PASS** *(P4 `capacity` vector valid & SHA-256 matched; 20-seed repeatability in `--bulk`)* |
| **T-43** | 500 masked seeds solvable, all cells inside mask | `R-18` | 4 | `tests/test_generator.gd` *(25)*, `tools/validate_levels.gd -- --bulk` *(500)* | **PASS** *(25 unit + 500 CLI `--bulk`: arrows 18..31, bad=0)* |
| **T-44** | Duplicate symmetry key equal across 8 D4 symmetries; distinct levels differ | `R-09` | 3/4 | `tests/test_solver_validator.gd`, `tests/test_generator.gd` *(25)*, `tools/validate_levels.gd -- --bulk` *(100)* | **PASS** *(P3 fixed + P4 25 unit + 100 CLI `--bulk`)* |
| **T-45** | First-tap usability protocol (10 adults, `<= 10.0 s`, 8/10 pass; `C-23` open) | `R-12`, `R-16` | 14 | Human study | DEFERRED |
| **T-46** | Daily: 20 failing seeds; version-change snapshot restore (`C-22`) | `R-07`, `R-10` | 1 *(snapshot)* / 12 *(mode)* | `tests/test_core_arch.gd` / daily | PARTIAL *(P1 C-22 snapshot restore PASS; 20-seed daily mode DEFERRED)* |
| **T-47** | `try_exit` free/blocked/removed/unknown IDs; `tap` while paused | `R-02` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |
| **T-48** | Back button and predictive back gesture on Android 16 | `R-19` | 15 | Physical Android 16 device | DEFERRED |
| **T-49** | Closed test and Play pre-launch report | `R-19` | 16 | Google Play track | DEFERRED |
| **T-50** | Hit test at zoom 1 & 4, pan, 2 densities, equal distances, cancel | `R-03`, `R-11` | 6 | `game/hit_tester.gd` | DEFERRED |
| **T-51** | Test runner with deliberate failing check reports `FAIL` & exits non-zero | C-16 A | 0 | `tests/test_foundation.gd`, `tests/run_tests.gd`, `tests/in_app_test_scene.tscn` | **PASS** *(executed in Phases 0–4)* |
| **T-52** | Blocked tap in session loses 1 heart; repeat within 600 ms ignored | `R-04` | 2 | `tests/test_gameplay.gd` | **PASS** *(Phase 2 `TestGameplay`)* |

---

## 3. Phase 0 Checks Actually Executed (`tests/test_foundation.gd`)

| Suite / Test | What It Verifies | Status |
|---|---|---|
| `TestFoundation::engine_is_godot_4_8` | `Engine.get_version_info()` reports major `4`, minor `8` | Executed & PASS |
| `TestFoundation::project_config_matches_spec` | 13 live `ProjectSettings` values (`Arrowloom`, `360x800`, `canvas_items`/`expand`, portrait `1`, `quit_on_go_back=false`, emulate flags `false`, `untyped_declaration=2`, `gl_compatibility`) | Executed & PASS |
| `TestFoundation::export_presets_enforce_c08_and_c16` | Parses `res://export_presets.cfg`: dev test includes `tests/*`, prod excludes `tests/*,tools/*,docs/*,.agents/*`, unsigned, no keystores/passwords/secrets, `VIBRATE` only, `internet=false`, `user_data_backup/allow=false`, `package/app_category=2` | Executed & PASS |
| `TestFoundation::main_scene_loads_honestly` | Loads/instantiates `res://main.tscn`; verifies zero `BaseButton`/`Range`/test-harness nodes and exact honest status text | Executed & PASS |
| `TestFoundation::safe_area_margin_calculation` | Checks `MainStatusScreen.compute_safe_area_margins()` for headless zero rect and synthetic notched Android viewport | Executed & PASS |
| `TestFoundation::deliberate_fail_t51` (`--include-deliberate-fail`) | Genuinely fails (`1 == 2` false) to prove runner reports `FAIL` and exits `1` | Executed & FAIL (expected `T-51`) |

---

## 4. Phase 1 Checks Actually Executed (`tests/test_core_arch.gd`)

| Suite / Test | What It Verifies | Status |
|---|---|---|
| `TestCoreArch::arrow_data_geometry_and_immutability` | 4-direction rays, `< 2` cell guards, `duplicate_reversed` & `duplicate_copy` immutability | PASS |
| `TestCoreArch::board_data_masks_and_serialization` | Bounds, empty/full/partial mask semantics, `(y, x)` sorting, `to_dict` omits full mask, ray passes through holes | PASS |
| `TestCoreArch::board_config_json_and_classic_0001_hashes` | `compact_json`, `sha256_hex`, exact `classic_0001` `content_hash` & `shape_key` matching Stage 0A audit | PASS |
| `TestCoreArch::board_config_shape_key_d4_invariance` | D4 8-symmetry `shape_key` invariance on unmasked & masked boards, explicit full = absent | PASS |
| `TestCoreArch::board_config_content_hash_mask_distinction` | C-21 `content_hash` distinguishes partial mask; full = absent; `vector_digest` ignores mask | PASS |
| `TestCoreArch::move_result_statuses_and_factories` | Enum statuses, default `blocker_id = -1`, factory statics, `status_name()` | PASS |
| `TestCoreArch::session_state_machine_and_elapsed` | `LOADING -> PLAYING -> PAUSED -> PLAYING -> ERROR`, pause-while-paused ignored, `tick_elapsed` only in `PLAYING` | PASS |
| `TestCoreArch::session_save_restore_classic_and_daily` | Classic hash match/mismatch discard; C-22 daily masked snapshot restore across JSON round-trip | PASS |
| `TestCoreArch::session_save_validation_rejects_bad_data` | Rejects negative/overflow hearts, negative elapsed, unknown/duplicate IDs, empty mask `[]` without mutating session | PASS |
| `TestCoreArch::save_service_autoload_and_round_trip_t17` | `SaveService` autoload registered; `T-17` save/reload byte-identical with normalized `int` types | PASS |
| `TestCoreArch::save_service_atomic_backup_preserved_t35` | `T-35` corrupt main recovers `.bak` and writing over corrupt main does not overwrite good `.bak` | PASS |
| `TestCoreArch::save_service_both_corrupt_quarantine_reset_t18` | `T-18` both corrupt files quarantined to `.corrupt.*` and fresh v1 save returned | PASS |
| `TestCoreArch::save_service_newer_schema_untouched_t19` | `T-19` `schema: 2` untouched on load (`update_needed`) and refused on write (`ERR_UNAVAILABLE`) | PASS |
| `TestCoreArch::save_service_oversized_and_invalid_fields` | Rejects `> MAX_JSON_BYTES` and invalid theme/volume/unlocked/stats/date fields | PASS |
| `TestCoreArch::save_service_separate_sessions_t34` | `T-34` `classic_session` and `daily.session` coexist and clear independently | PASS |
| `TestCoreArch::session_omitted_hash_and_daily_to_classic_reset` | Phase 1 Iter-2: enforces `content_hash` when `expected_hash` omitted, rejects mismatched `level_id`, resets daily flags/meta on classic restore | PASS |
| `TestCoreArch::board_data_false_and_oob_mask_consistency` | Phase 1 Iter-2: `false` and out-of-bounds mask entries stay consistent across `is_playable`, `playable_cell_count`, `has_partial_mask`, and `shape_key` | PASS |
| `TestCoreArch::compact_json_large_string_and_non_string_keys` | Phase 1 Iter-2: 256 KB plain/escaped `compact_json` speed, non-String dict keys, exact `2^53-1` vs `2^53` integer boundary | PASS |
| `TestCoreArch::save_service_hardening_regressions` | Phase 1 Iter-2: leap-year/calendar ISO date validation, duplicate dates, lowercase SHA-256 hex, `MAX_LEVEL_ID_LEN`, bad UTF-8, v2 `.bak` guard | PASS |

---

## 5. Phase 2 Checks Actually Executed (`tests/test_gameplay.gd`)

| Suite / Test | What It Verifies | Status |
|---|---|---|
| `TestGameplay::t01_four_directions_exit_cleanly` | `T-01`: `+X`, `+Y`, `-X`, `-Y` arrows exit cleanly and clear occupancy | PASS |
| `TestGameplay::t02_bent_multi_segment_final_direction` | `T-02`: Multi-segment bent arrow derives direction from final segment only; bends do not block | PASS |
| `TestGameplay::t03_blocked_first_blocker_and_dedup` | `T-03`: Blocked arrow returns first blocker, leaves board unchanged, deduplicates repeated ray hits | PASS |
| `TestGameplay::t04_head_on_edge_exits_immediately` | `T-04`: Head on grid edge has empty ray and exits immediately | PASS |
| `TestGameplay::t05_bent_body_beside_ray_no_false_block` | `T-05`: Bodies adjacent to exit ray cause no false block | PASS |
| `TestGameplay::t08_single_arrow_completion_and_stars` | `T-08`: Idempotent completion and 3/2/1 stars for 3/2/1 remaining hearts | PASS |
| `TestGameplay::t12_restart_states_and_no_undo_c01` | `T-12`: Restart resets state in `PLAYING`/`PAUSED`/`FAILED`, ignored elsewhere; no `undo()` (`C-01`) | PASS |
| `TestGameplay::t13_hint_unblocks_most_and_tie_break` | `T-13`: Hint chooses free arrow blocking most active arrows (`C-24`), lowest-id tie-break, non-destructive | PASS |
| `TestGameplay::t23_hint_on_deadlocked_board` | `T-23`: Hint returns `-1` on deadlocked board without incrementing `hints_used` (UI/logging deferred) | PASS *(core only)* |
| `TestGameplay::t37_mask_holes_transparent_to_rays` | `T-37`: Mask holes (`-2`) return `arrow_at == -1` and stay transparent to exit rays | PASS |
| `TestGameplay::t39_single_heart_rule_c03` | `T-39`: Single heart rule (`C-03`): blocked tap deducts 1 heart uniformly | PASS |
| `TestGameplay::t47_all_move_result_statuses` | `T-47`: All 5 `MoveResult.Status` values; `Board.try_exit` never returns `NOT_PLAYING` | PASS |
| `TestGameplay::t52_debounce_clock_backward_and_fail` | `T-52`: 600 ms same-arrow debounce, diff-arrow bypass, clock-backward reset, `FAILED` lock & single `failed` signal | PASS |
| `TestGameplay::classic_0001_full_replay` | Full `classic_0001` replay in order `[2, 3, 1, 0]` clears all 4 arrows with 3 stars | PASS |
| `TestGameplay::overlap_self_crossing_and_self_ray` | Overlap pair persistence, guarded cell clear (`occ[idx] == id`), `has_self_crossing`, `has_self_ray` | PASS |
| `TestGameplay::save_resume_board_sync` | `to_save_dict`/`from_save_dict` rebuilds live `Board` (classic, daily, completed, failed, invalid rejection) | PASS |
| `TestGameplay::board_null_empty_non_contiguous_and_immutability` | `setup(null)`, empty arrows, non-contiguous ID sorting, source/copy mutation isolation, empty-arrow `ERROR` | PASS |

---

## 6. Phase 3 Checks Actually Executed (`tests/test_solver_validator.gd`)

| Suite / Test | What It Verifies | Status |
|---|---|---|
| `TestSolverValidator::t06_invalid_geometry_rejected` | `T-06`: Rejects own-ray (`E_SELF_RAY`), overlap (`E_OVERLAP`), gap/diagonal (`E_ADJACENT`), one-cell (`E_SHORT`), self-crossing (`E_SELF_CROSS`) | PASS |
| `TestSolverValidator::t07_empty_level_rejected` | `T-07`: Empty level rejected with `E_EMPTY` by `validate()` and `validate_dict()`; `Solver.analyse()` returns safe empty result | PASS |
| `TestSolverValidator::t09_two_arrows_facing_unsolvable` | `T-09`: Two facing arrows return `E_UNSOLVABLE`, `ok=false`, `free=0`, `cycle_ids=[0, 1]`, empty `solve()` | PASS |
| `TestSolverValidator::t10_many_free_arrows_random_orders` | `T-10`: 8 parallel free arrows clear cleanly across 25 deterministic permutations via `Solver.verify_replay()` | PASS |
| `TestSolverValidator::t33_all_12_error_codes_from_fixture` | `T-33`: Loads `tests/fixtures/error_fixtures.json`, verifies exact errors for all 31 entries and coverage of all 12 error codes | PASS |
| `TestSolverValidator::t33_group_ordering_precedence` | `T-33`: Verifies only the earliest failing group's error codes are returned (`G1 > G2 > G3 > G4 > G5`) | PASS |
| `TestSolverValidator::t33_validate_dict_raw_schema_and_types` | `T-33`: Raw dict checks reject `null`, non-dict, `mask: null`, bad types, bool/fractional IDs, overlong ID, `> 200` arrows; accepts JSON exact-int floats | PASS |
| `TestSolverValidator::t36_flip_and_ray_head_agreement` | `T-36`: Head segment, `exit_ray()`, `Board.has_self_ray()`, and `Validator` agree across reference boards and reversed arrows | PASS *(Phase 3 scope)* |
| `TestSolverValidator::t44_shape_key_d4_invariance_and_distinction` | `T-44`: D4 8-symmetry `shape_key` invariant and distinct across `classic_0001`, `tiny`, `mid`, `daily`, and masked board | PASS *(Phase 3 scope)* |
| `TestSolverValidator::classic_0001_exact_solve_and_replay` | Exact `classic_0001` solve `[2, 3, 1, 0]`, `free=1`, `depth=4`, blockers, and `verify_replay()` | PASS |
| `TestSolverValidator::reference_vectors_solver_parity` | Hardcoded `tiny`, `mid`, `daily` reference boards match exact `model.py` `order`, `free`, `depth`, blockers, and `verify_replay()` | PASS |
| `TestSolverValidator::solver_cycles_and_mixed_boards` | 3-cycle, mixed free + 2-cycle + node blocked by cycle (`cycle_ids=[0, 1, 3]`, `depth=2`), shuffled input order independence | PASS |
| `TestSolverValidator::solver_masked_non_contiguous_and_malformed` | Masked holes transparent to rays, body-in-hole & all-false `E_MASK`, non-contiguous IDs in `Solver`, safe `ok=false` on null/overlap/own-ray/self-cross | PASS |
| `TestSolverValidator::solver_verify_replay_rejects_invalid_orders` | Rejects empty, missing, duplicate, unknown, blocked orders, null board, and overlapping board | PASS |
| `TestSolverValidator::phase2_reviewer_hardening_regressions` | Regressions for Phase 2 Reviewer Findings 1–3 (`P1` dup-ID ghost occ, `P2` null arrow crash, `P8` negative `removed`, `P9` all-negative `ERROR`) | PASS |
| `TestSolverValidator::phase3_reviewer_hardening_regressions` | Regressions for Phase 3 Reviewer findings: 64-bit `Vector2i` wraparound in `Validator.validate_dict` and `Session.from_save_dict`, duplicate OOB mask non-collision, `Solver` `int32` ID cap, `BoardData.to_dict` null guard | PASS |

---

## 7. Phase 4 Checks Actually Executed (`tests/test_generator.gd` & `tools/validate_levels.gd`)

### 7.1 Unit Test Suite (`TestGenerator` — 11 tests inside `run_tests.gd`: 68/68 PASS)

| Suite / Test | What It Verifies | Status |
|---|---|---|
| `TestGenerator::rng_xorshift32_and_seed_zero` | `Rng` seed `1` first 10 outputs, seed `0` == `0x9E3779B9` first 5 outputs, plain-modulo `below(n)` and `<= 0` guard | PASS |
| `TestGenerator::rng_daily_seeds_t30` | `Rng.daily_seed()` matches `2027-01-01` (`949263978`), `2027-01-02` (`4285672021` > `INT32_MAX`), `2027-12-31` (`878505878`); `T-30` determinism | PASS |
| `TestGenerator::golden_vectors_pre_and_post_harden_t32` | `T-32`: `tiny`, `mid`, `daily`, `capacity` match exact pre-harden and post-harden SHA-256, `n`, `free`, `depth`, `flipped_ids`, `shape_key`, `order`, `Validator`, `Solver.verify_replay` | PASS |
| `TestGenerator::determinism_and_immutability` | Repeated generation identical; `harden()` non-mutating; mutating returned `BoardData` isolated; `lmin == lmax` valid | PASS |
| `TestGenerator::harden_latest_vs_first_and_t36_flips` | `baseline="latest"` vs `baseline="first"` matches reference on all 4 vectors; `T-36` generated flips agree with `Board.has_self_ray()` & `Validator` | PASS |
| `TestGenerator::ring_mask_vector_and_c21_hash` | 14×14 ring mask (`140` cells, `23` arrows, `free=6`, `depth=7`) matches `digest_without_mask`, `digest_with_mask` (C-21), `shape_key`, mask compliance | PASS |
| `TestGenerator::full_mask_equals_no_mask_20_seeds` | Full mask yields identical `vector_digest` and `content_hash` vs unmasked across 20 seeds (`10x14`) | PASS |
| `TestGenerator::bulk_seeded_solvability_fast` | Unit batch: 60 seeded boards valid & replay-verified (full 10,000-seed sweep in CLI `--bulk`) | PASS |
| `TestGenerator::masked_seeds_solvability_t43_fast` | `T-43` unit batch: 25 masked seeds valid & inside mask (full 500-seed sweep in CLI `--bulk`) | PASS |
| `TestGenerator::d4_symmetry_generated_levels_t44_fast` | `T-44` unit batch: 25 generated levels D4 8-symmetry invariant (full 100-level sweep in CLI `--bulk`) | PASS |
| `TestGenerator::capacity_and_invalid_params_t42` | `T-42`: `30x40` 200-arrow vector valid & SHA-256 matched (`889 ms` normal / `836 ms` `T-51` run); invalid params safely return empty `BoardData` | PASS |

### 7.2 Headless CLI Bulk Verification (`tools/validate_levels.gd -- --bulk`, exit `0`, `125,667 ms`)

| Check | Exact Result | Wall-Clock |
|---|---|---|
| RNG seed 1 (10) & seed 0 (5 == `0x9E3779B9`) & 3 daily seeds | PASS | `< 1 ms` |
| `classic_0001` hash, `shape_key`, analysis, replay | PASS | `< 1 ms` |
| Golden vectors (`tiny`, `mid`, `daily`, `capacity`) pre + post + `first` + `Validator` + `verify_replay` | PASS (`tiny`: `4/1/4/0`, `mid`: `15/5/9/1`, `daily`: `23/7/9/7`, `capacity`: `200/62/36/30`) | `1, 19, 30, 1791 ms` |
| Ring mask `14x14` (`mask=140`, `arrows=23`, `free=6`, `depth=7`) | PASS | `43 ms` |
| Bulk seeded solvability (`10,000` seeds, `w=4+s%9`, `h=4+s%11`, `target=4+s%20`, `lmax=6`) | PASS (`bad=0`, `empty=0`) | `68,922 ms` |
| `T-43` bulk masked ring-board seeds (`500` seeds, `14x14`, `target=40`, `lmax=6`) | PASS (`arrows=18..31`, `bad=0`) | `10,822 ms` |
| Full mask == no mask (`20` seeds, `10x14`, `target=35`, `lmax=7`) | PASS | `760 ms` |
| `T-44` D4 8-symmetry (`100` generated levels, `8x11`, `target=20`, `lmax=6`) | PASS | `3,213 ms` |
| Capacity repeatability (`20` seeds, `30x40`, `target=200`, `lmax=3`) | PASS (`min=184`, `median=199.5`, `max=200`, `eq200=10/20`) | `18,653 ms` |
| Daily retry 2027–2029 (`1,096` dates, `10x14`, `target=35`, `lmax=7`, min `18`, max `20` tries) | PASS (`min_first=13`, `under18=64`, `worst_tries=3`, `fail20=0`) | `21,411 ms` |

*Note:* Generated boards pass structural validation, Kahn topological solvability, and independent replay verification; they have **NOT** been player-tested. Android device performance (`T-27`) and UI/pack phases (Phase 5+) remain deferred.

*Gate Verification Record:* **Phase 4 Gate: PASS** — `reviewer_phase4_1`: `APPROVE` (`0` Critical, `0` Major, `4` Minor; `68/68` unit PASS, `T-51` exit `1`, `--bulk` `FAILURES=0` in `130,705 ms`, `45/45` unseen `model.py` parity probes); whole-project `auditor_phase4_1`: `CLEAN` (`12/12` unseen boards match, zero integrity/isolation/C-08 violations). `reviewer_phase4_1` Minor Finding 1 (`R-09`, `R-10`, `T-51` stale status text) fixed in this document update.
