# Arrowloom — Phases 0–4 Implementation & Final Gate Report

**Project:** Arrowloom *(working title; `D-08` unresolved)*  
**Credit:** Jaya Prakash Sahu  
**Engine:** Godot `4.8.stable.official.6b1d9928d` (Typed GDScript, `untyped_declaration = 2`)  
**Primary Platform:** Android (portrait, Compatibility renderer, offline, `VIBRATE` only, target SDK `36`, min SDK `24`)  
**Secondary Platform:** Windows (deferred to Phase 17)  
**Authorised Scope:** Roadmap **Phases 0–4 ONLY** (**STOP after Phase 4**)  
**Report Date:** 2026-12-29  
**Codebase Integrity Notice:** Zero `.gd`, `.tscn`, `.cfg`, `.json`, or `project.godot` code files were modified after Phase 4 `APPROVE`/`CLEAN`. No `.git`, GitHub repo, signing credentials, or signed APK/AAB exist (`C-08`).

---

## 1. Complete Implementation Report (Stage 0 + Phases 0–4)

### 1.1 Stage 0 — Documentation Audit & Environment Setup
- **Stage 0A (Documentation & Evidence Audit):** All `21` Markdown documents in `Arrow-Puzzle-Documentation-v1.3-841tqb.zip` (`2,047` lines), all `5` standalone Markdown files, and all `11` files in `Arrowloom-v1.3-Evidence-ws8h7k.zip` were read completely. Re-executing `verify_model.py`, `verify_vectors.js`, and `extra_checks.py` produced **0-byte diff / identical SHA-256** against the committed v1.3 reference artifacts; `check_docs.py` passed `16/16` runnable checks (optional check 17 skipped because the v1.1 60-file archive was not supplied). Key spec ambiguities (cumulative `fail` counter, 32-bit `xorshift32` masking, unconditional `want` draw, moving-baseline `harden()`, raw-dict `Validator.validate_dict()`, `MAX_JSON_BYTES = 1_048_576`, `daily.session` `mask`, deterministic `Session.tap(..., now_ms)`) were resolved directly from `model.py` and `ORIGINAL_REQUEST.md` (`docs/PHASE0_4_AUDIT_REPORT.md`).
- **Stage 0B (Toolchain Setup):** Installed and SHA-256/SHA-512 verified Godot `4.8.stable.official.6b1d9928d`, official `4.8.stable` export templates (`2.0G` incl. `android_debug.apk`, `android_release.apk`, `android_source.zip`), and `gdtoolkit==4.8.0` (`gdlint`/`gdparse`/`gdformat`). Verified host resources: Ubuntu 24.04.5 LTS (`x86_64`), 4 vCPU, `15 GiB` RAM (`14 GiB` available), `83 GiB` free disk (`11%` used).
- **Stage 0C (Architecture & Plan):** Created `/home/antigravity/PROJECT.md` defining layout, interface contracts, approved decisions (`C-04 A`, `C-16 A`, `C-08 Disabled`), and phase gates.

### 1.2 Phases 0–4 Implementation Summary & Gate Verdicts

| Phase | Scope Delivered | Iterations & Fixes | Final Gate Verdict | Test Summary |
|---|---|---|---|---|
| **Phase 0** | Project foundation (`project.godot`, `export_presets.cfg`, `.gitignore`, honest `main.tscn`/`main.gd`, CLI runner `tests/run_tests.gd`, `TestSuiteRegistry`, real `C-16 A` `tests/in_app_test_scene.tscn`, deliberate fail `T-51`, `docs/`) | 1 pass | **PASS** — `reviewer_phase0_1`: `APPROVE`; `auditor_phase0_1`: `CLEAN` | `5/5 PASS`; `T-51` exit `1` |
| **Phase 1** | Core architecture (`core/arrow_data.gd`, `core/board_data.gd`, `core/board_config.gd`, `core/move_result.gd`, `game/session.gd`, `services/save_service.gd` atomic tmp→verify→bak→rename & recovery) | **Iter 1 FAIL** (`reviewer_phase1_1`: `REQUEST_CHANGES` — 3 Major: Session hash/reset, BoardData bool/OOB mask consistency, `O(n²)` `_escape_json_string`; `auditor_phase1_1`: `CLEAN`). **Iter 2** (`worker_phase1_fix_1`) fixed all 3 Major + hardening regressions. | **PASS** — `reviewer_phase1_2`: `APPROVE`; `auditor_phase1_2`: `CLEAN` | `20/20` → **`24/24 PASS`**; `T-51` exit `1` |
| **Phase 2** | Gameplay engine (`core/board.gd`, `game/session.gd` gameplay extensions: 4-dir bent arrows, exit rays, mask holes transparent, blockers, removal, 3 hearts / -1 blocked `C-03`, 600 ms debounce `T-52`, restart with NO Undo `C-01`, idempotent completion/stars, live `hint()` `C-24`, save/resume board sync) | 1 pass (minor defensive items `P1`, `P2`, `P8`, `P9` folded into Phase 3) | **PASS** — `reviewer_phase2_1`: `APPROVE` (0 Crit/Maj, 6 Minor); `auditor_phase2_1`: `CLEAN` (`96/96` unseen probe) | **`41/41 PASS`**; `T-51` exit `1` |
| **Phase 3** | Solver & validator (`core/validator.gd`: `validate_dict` + `validate`, 5 ordered groups, 12 error codes, 31 fixtures; `core/solver.gd`: iterative Kahn FIFO only, zero DFS/BFS/memoization, blocker graph, cycle detection, `verify_replay`) | **Iter 1 FAIL** (`reviewer_phase3_1`: `REQUEST_CHANGES` — 64-bit→32-bit `Vector2i` wraparound on `±4294967296`; `auditor_phase3_1`: `CLEAN`). **Iter 2 FAIL** (`reviewer_phase3_2`: `REQUEST_CHANGES` — twin wraparound in `SaveService._parse_cell_pair()`; `auditor_phase3_2`: `CLEAN`). **Iter 3** (`worker_phase3_fix_2`) guarded all untrusted `Vector2i(` constructions + `MAX_SOLVER_ARROW_ID` + Phase 2 minor fixes. | **PASS** — `reviewer_phase3_3`: `APPROVE` (`572/572` probes, 0 unguarded `Vector2i(`); `auditor_phase3_3`: `CLEAN` (`166/166` probes, `19/19` `TestCoreArch`) | `56/56` → **`57/57 PASS`**; `T-51` exit `1` |
| **Phase 4** | Level Generator v1 per **C-04 A** (`core/rng.gd` masked 32-bit `xorshift32` + `daily_seed`; `core/generator.gd` cumulative-`fail` reverse placement + up to 3-pass moving-baseline `harden()` calling production `Solver.analyse()`; `tests/fixtures/golden_vectors.json`; `tools/validate_levels.gd` CLI `--bulk`/`--level=`; `tests/test_generator.gd`) | 1 pass (`docs/TRACEABILITY_MATRIX.md` stale text Minor Finding 1 resolved in final docs update) | **PASS** — `reviewer_phase4_1`: `APPROVE` (0 Crit/Maj, 4 Minor, `--bulk` `130.7s`, `45/45` unseen probes); whole-project `auditor_phase4_1`: `CLEAN` (`12/12` unseen boards match) | **`68/68 PASS`**; `T-51` exit `1`; `--bulk` `FAILURES=0` |

*Architectural invariants confirmed:* `core/` extends `RefCounted` with zero `Node`/scene/physics/render/audio/IO/network access. `services/save_service.gd` intentionally omits `class_name SaveService` because Godot 4.8 rejects a `class_name` matching an `[autoload]` singleton. Zero Undo (`C-01`). Total GDScript LOC across project: `9,417` lines (`wc -l`, excluding `.gd.uid` and `.tscn`).

---

## 2. Actual Project Directory Tree

Captured verbatim via:
```bash
find /home/antigravity -maxdepth 4 \( -path /home/antigravity/.godot -o -path /home/antigravity/.agents -o -path /home/antigravity/upload -o -path /home/antigravity/.local -o -path /home/antigravity/.config -o -path /home/antigravity/.cache -o -path /home/antigravity/.gemini -o -path /home/antigravity/.pub-cache -o -path /home/antigravity/.npm -o -path /home/antigravity/.android -o -path /home/antigravity/.dart-tool -o -path /home/antigravity/.gradle -o -name '.bash*' -o -name '.profile' -o -name '.sudo_as_admin_successful' \) -prune -o -print | sort
```
*(Note: `.godot/` is engine cache; `.agents/` holds Teamwork metadata; `upload/` holds untouched read-only v1.3 source archives; container home dotfiles/tool caches are pruned above. `docs/PHASE0_4_IMPLEMENTATION_REPORT.md` is added by this final deliverable.)*

```text
/home/antigravity
/home/antigravity/core
/home/antigravity/core/arrow_data.gd
/home/antigravity/core/arrow_data.gd.uid
/home/antigravity/core/board_config.gd
/home/antigravity/core/board_config.gd.uid
/home/antigravity/core/board_data.gd
/home/antigravity/core/board_data.gd.uid
/home/antigravity/core/board.gd
/home/antigravity/core/board.gd.uid
/home/antigravity/core/generator.gd
/home/antigravity/core/generator.gd.uid
/home/antigravity/core/move_result.gd
/home/antigravity/core/move_result.gd.uid
/home/antigravity/core/rng.gd
/home/antigravity/core/rng.gd.uid
/home/antigravity/core/solver.gd
/home/antigravity/core/solver.gd.uid
/home/antigravity/core/validator.gd
/home/antigravity/core/validator.gd.uid
/home/antigravity/docs
/home/antigravity/docs/DECISION_REGISTER_STATUS.md
/home/antigravity/docs/PHASE0_4_AUDIT_REPORT.md
/home/antigravity/docs/PHASE0_4_IMPLEMENTATION_REPORT.md   # added by this report
/home/antigravity/docs/TRACEABILITY_MATRIX.md
/home/antigravity/export_presets.cfg
/home/antigravity/game
/home/antigravity/game/session.gd
/home/antigravity/game/session.gd.uid
/home/antigravity/.gitignore
/home/antigravity/main.gd
/home/antigravity/main.gd.uid
/home/antigravity/main.tscn
/home/antigravity/project.godot
/home/antigravity/PROJECT.md
/home/antigravity/services
/home/antigravity/services/save_service.gd
/home/antigravity/services/save_service.gd.uid
/home/antigravity/tests
/home/antigravity/tests/fixtures
/home/antigravity/tests/fixtures/error_fixtures.json
/home/antigravity/tests/fixtures/golden_vectors.json
/home/antigravity/tests/in_app_test_scene.gd
/home/antigravity/tests/in_app_test_scene.gd.uid
/home/antigravity/tests/in_app_test_scene.tscn
/home/antigravity/tests/run_tests.gd
/home/antigravity/tests/run_tests.gd.uid
/home/antigravity/tests/test_core_arch.gd
/home/antigravity/tests/test_core_arch.gd.uid
/home/antigravity/tests/test_foundation.gd
/home/antigravity/tests/test_foundation.gd.uid
/home/antigravity/tests/test_gameplay.gd
/home/antigravity/tests/test_gameplay.gd.uid
/home/antigravity/tests/test_generator.gd
/home/antigravity/tests/test_generator.gd.uid
/home/antigravity/tests/test_solver_validator.gd
/home/antigravity/tests/test_solver_validator.gd.uid
/home/antigravity/tests/test_suite_registry.gd
/home/antigravity/tests/test_suite_registry.gd.uid
/home/antigravity/tools
/home/antigravity/tools/validate_levels.gd
/home/antigravity/tools/validate_levels.gd.uid
```
Zero Phase 5+ directories or files exist (`view/`, `ui/`, `data/`, `levels/`, `assets/`, `audio/`, `game/input_controller.gd`, `game/hit_tester.gd`, `data/strings.csv`). Zero `.git/`, `.keystore`, `.jks`, `export_credentials.cfg`, `.apk`, `.aab`, or stale temp files exist in `/home/antigravity`.

---

## 3. Implemented Requirements Matrix

Full requirement-by-requirement (`R-01`..`R-19`) and test-by-test (`T-01`..`T-52`) mapping lives in **`docs/TRACEABILITY_MATRIX.md`** (updated with `reviewer_phase4_1` Minor Finding 1 fixes on `R-09`, `R-10`, and `T-51`, plus final Phase 4 Gate PASS verdicts).

| Req ID | Summary | Status at Phase 4 Closeout | Modules / Key Tests |
|---|---|---|---|
| **R-01** | Bent multi-segment arrows on a grid | PARTIAL (P1 data, P2/P3 PASS; P5 `view/` deferred) | `core/arrow_data.gd`, `core/board_data.gd`, `core/board.gd`, `core/validator.gd`; `T-05`, `T-06`, `T-33` |
| **R-02** | Deterministic exit-path rule | **PASS** | `core/board.gd`, `core/move_result.gd`, `core/solver.gd`, `core/generator.gd`; `T-01..T-04`, `T-09`, `T-10`, `T-36`, `T-47` |
| **R-03** | Accurate tap selection w/ ambiguity rejection | DEFERRED (Phase 6–7) | `game/hit_tester.gd`, `game/input_controller.gd` |
| **R-04** | 3 hearts, restart on failure (`C-17` into P2) | PARTIAL (core PASS; UI deferred) | `game/session.gd`, `core/board.gd`; `T-12`, `T-39`, `T-52` |
| **R-05** | Undo excluded from V1 (`C-01`) | **RETIRED** | None (`T-11` retired) |
| **R-06** | Unlimited free hints from live state (`C-05`, `C-24`) | PARTIAL (core `hint()` PASS; UI/logging deferred) | `game/session.gd`; `T-13`, `T-23` *(PARTIAL)* |
| **R-07** | Pause, resume, restore unfinished level | PARTIAL (P1/P2 sync PASS; `T-16` OS lifecycle/UI deferred) | `game/session.gd`, `services/save_service.gd`; `T-34`, `T-46` *(snapshot)* |
| **R-08** | Level select, unlock, stars, statistics | PARTIAL (P1 save & P2 stars PASS; UI deferred) | `game/session.gd`, `services/save_service.gd`; `T-08`, `T-17` |
| **R-09** | 300 validated levels, 30 hand-tuned, no near-dupes (`C-10` open) | PARTIAL (P1/P3 `shape_key` & P4 Generator v1 C-04 A PASS, NOT player-tested; pack deferred) | `core/board_config.gd`, `core/generator.gd`; `T-32`, `T-44` |
| **R-10** | Offline daily puzzle & local streak (`C-14`, `C-22`) | PARTIAL (P1 C-22 snapshot & P4 daily seed/sweep PASS; mode/UI deferred) | `game/session.gd`, `core/rng.gd`; `T-30` *(seed)*, `T-46` *(snapshot)* |
| **R-11** | Zoom, pan, fit, grid guide | DEFERRED (Phase 5–6) | `view/camera.gd`, `game/input_controller.gd` |
| **R-12** | Light/dark themes, reduced motion, a11y (`C-12`, `C-15` open) | DEFERRED (Phase 11/14) | `ui/` |
| **R-13** | Sound and haptic switches | DEFERRED (Phase 12) | `services/audio_service.gd` |
| **R-14** | No account, network, ads, purchases | PARTIAL (`permissions/internet=false` enforced; `T-29` device check deferred) | `export_presets.cfg` |
| **R-15** | Versioned, recoverable local save | PARTIAL (P1 `T-17/18/19/35` PASS; `T-24` full-disk sim & UI deferred) | `services/save_service.gd`, `game/session.gd` |
| **R-16** | Tutorial on real rules (`C-03`, `C-11` open) | DEFERRED (Phase 9/11/14) | `ui/` (`C-03` single heart rule verified in P2 `T-39`) |
| **R-17** | Support boards of >= 200 arrows | PARTIAL (P4 `T-42` vector & 20-seed repeatability PASS; `T-27` device perf deferred) | `core/generator.gd`, `core/board.gd`, `tools/validate_levels.gd` |
| **R-18** | Irregular board shapes by mask (`C-20`, `C-21`) | **PASS** | `core/board_data.gd`, `core/board_config.gd`, `core/board.gd`, `core/validator.gd`, `core/generator.gd`; `T-37`, `T-43` |
| **R-19** | Performance and stability gates | DEFERRED (Phase 14/16; physical device required) | `T-27`, `T-48`, `T-49` |

---

## 4. Test Results and Command Logs

### 4.1 Independent Final Verification (`reviewer_phase4_1` — sequential runs from `/home/antigravity`)

1. `godot --headless --path /home/antigravity --import --quit` → **`EXIT=0`** *(benign stderr: `cannot connect to daemon at tcp:5037: Connection refused` — no ADB device/daemon).*
2. `godot --headless --path /home/antigravity --script res://tests/run_tests.gd` → **`EXIT=0`**, verbatim summary:
   ```text
   SUMMARY: TOTAL=68 PASSED=68 FAILED=0
   ```
   *(Breakdown: `TestFoundation` `5/5`, `TestCoreArch` `19/19`, `TestGameplay` `17/17`, `TestSolverValidator` `16/16`, `TestGenerator` `11/11`; `TestGenerator::capacity_and_invalid_params_t42` elapsed `918 ms`.)*
3. `godot --headless --path /home/antigravity --script res://tests/run_tests.gd -- --include-deliberate-fail` → **`EXIT=1`**, verbatim summary:
   ```text
   [FAIL] TestFoundation::deliberate_fail_t51 — T-51 deliberate failure check: confirms failure reporting is active and non-zero exit is triggered
   SUMMARY: TOTAL=69 PASSED=68 FAILED=1
   ```
4. `godot --headless --path /home/antigravity --script res://tools/validate_levels.gd` → **`EXIT=0`**, `VALIDATE_LEVELS DONE: FAILURES=0 ELAPSED_MS=2018`.
5. `godot --headless --path /home/antigravity --script res://tools/validate_levels.gd -- --bulk` → **`EXIT=0`**, verbatim output:
   ```text
   [PASS] RNG seed 1 first 10 outputs
   [PASS] RNG seed 0 == 0x9E3779B9 first 5 outputs
   [PASS] daily_seed matches 3 reference dates
   [PASS] classic_0001 content_hash, shape_key, analysis, replay
   [PASS] golden tiny: n=4 free=1 depth=4 flips=0 (2 ms)
   [PASS] golden mid: n=15 free=5 depth=9 flips=1 (28 ms)
   [PASS] golden daily: n=23 free=7 depth=9 flips=7 (38 ms)
   [PASS] golden capacity: n=200 free=62 depth=36 flips=30 (2153 ms)
   [PASS] ring_mask 14x14: mask=140 arrows=23 free=6 depth=7 (39 ms)
   [PASS] bulk 10000 seeds valid & solvable (bad=0, empty=0, 70759 ms)
   [PASS] T-43 bulk 500 masked seeds (arrows=18..31, bad=0, 11519 ms)
   [PASS] full mask == no mask across 20 seeds (853 ms)
   [PASS] T-44 D4 8-symmetry across 100 generated levels (3484 ms)
   [PASS] capacity 30x40 lmax=3 20 seeds: min=184 median=199.5 max=200 eq200=10/20 (19463 ms)
   [PASS] daily 2027-2029 (1096 dates): min_first=13 under18=64 worst_tries=3 fail20=0 (22363 ms)
   VALIDATE_LEVELS DONE: FAILURES=0 ELAPSED_MS=130705
   EXIT=0
   ```
   *(Worker run `worker_phase4_generator_1`: identical PASS results in `125,667 ms`.)*
6. `gdparse main.gd core/*.gd game/*.gd services/*.gd tests/*.gd tools/*.gd` → **`GDPARSE_EXIT=0`**.
7. `gdlint core game services tests tools main.gd` → **`Success: no problems found` (`GDLINT_EXIT=0`)**.
8. **Unseen adversarial probes (`reviewer_phase4_1`):** `PROBE_DONE CHECKS=45 FAILS=0`, `PROBE_EXIT=0` (6 unseen RNG seeds, 4 unseen dates, 17 unseen boards incl. negative/64-bit seeds, `lmin==lmax`, cross/L masks, `passes=0/1`, `turn=0/100`, `baseline="first"`, 12 invalid-param cases). CLI `--level=` adversarial probes: 11/12 matched expectations; `bad_utf8.json` exited `0` (see Section 6 Minor Finding 2).

### 4.2 Whole-Project Forensic Audit (`auditor_phase4_1` — Verdict: `CLEAN`)
- `TestGenerator.run()`: **`TOTAL=11 FAILED=0`**.
- Unseen adversarial parity probe vs `python3 -B model.py`: **`PROBE_TOTAL_FAILURES=0`** — 100% byte-for-byte JSON & SHA-256 parity across `6/6` unseen RNG seeds, `5/5` unseen dates (incl. leap day `2028-02-29`), and `12/12` unseen boards (incl. `unseen_cap_30x40` `200` arrows, asymmetric cross & checker-hole masks, `neg_seed_wrap`).
- Malicious `--level=` checks: `wraparound.json` (`E_BOUNDS`, exit `1`), `empty_mask.json` (`E_MASK`, exit `1`), `oversized.json` (`> MAX_JSON_BYTES`, exit `1`).
- Static forensic scans: zero hardcoded hashes/vectors, zero fixture reads in prod code, zero `TODO`/`FIXME`/`TBD`/`HACK`/`PLACEHOLDER`/`STUB`, zero `Node`/IO/net/physics in `core/`, pure iterative Kahn FIFO in `core/solver.gd`, zero `func undo`, zero `.git`/secrets/keystores.

### 4.3 Android Build Feasibility & PCK Exclusion Logs (Executed 2026-12-29)
See Section 7 for verbatim command outputs (`--export-debug` exit `1`, `--export-pack` prod exit `0` with `EXCLUDED_LEAKS: []`, `--export-pack` devtest exit `0` with `27` `tests/` entries).

---

## 5. Generator Golden-Vector Comparison (Full 64-Hex SHA-256, `C-04 A`)

Reference source: `/home/antigravity/tests/fixtures/golden_vectors.json` (verbatim from Arrowloom v1.3 Evidence ZIP `model.py` / `golden_vectors_dump.json`).

### 5.1 RNG & Daily Seed Parity
- `xorshift32` seed `1` first 10 outputs: `[270369, 67634689, 2647435461, 307599695, 2398689233, 745495504, 632435482, 435756210, 2005365029, 2916098932]` — **EXACT MATCH**.
- `xorshift32` seed `0` maps to `0x9E3779B9`; first 5 outputs: `[1359758873, 3761132862, 2075758394, 25405621, 3862129951]` — **EXACT MATCH**.
- `Rng.daily_seed("2027-01-01")` → prefix `38949e6a`, seed `949263978` — **EXACT MATCH**.
- `Rng.daily_seed("2027-01-02")` → prefix `ff722a55`, seed `4285672021` (`> INT32_MAX`, safe in 64-bit GDScript `int`) — **EXACT MATCH**.
- `Rng.daily_seed("2027-12-31")` → prefix `345cef96`, seed `878505878` — **EXACT MATCH**.

### 5.2 Board Vectors — Full 64-Hex Digests

| Vector | Params (`seed, w, h, target, lmin, lmax`) | Pre-Harden (`n, free, depth`) & Full SHA-256 | Post-Harden Option A (`n, free, depth`) & Full SHA-256 | Flips | `baseline="first"` (`free, depth`, same?) & Full SHA-256 | `shape_key` (Full SHA-256) | GDScript Parity |
|---|---|---|---|---|---|---|---|
| `tiny` | `1, 5, 6, 4, 2, 4` | `4, 1, 4`<br>`df99f84bf13d575380f89d07918dea06e25a79e44ad226a2c15566a6209c15ef` | `4, 1, 4`<br>`df99f84bf13d575380f89d07918dea06e25a79e44ad226a2c15566a6209c15ef` | `0` (`[]`) | `1, 4` (`True`)<br>`df99f84bf13d575380f89d07918dea06e25a79e44ad226a2c15566a6209c15ef` | `90d722f9da34956748697fdbc20c99b9184c0cef7ac2cc5d6ac6c78bf62c295c` | **EXACT MATCH** |
| `mid` | `12345, 8, 11, 20, 2, 6` | `15, 6, 9`<br>`bbc911e8dfb133a552772402c02e3fea7fdf0389c6a44e768d1bb9d48e46345b` | `15, 5, 9`<br>`295db86edc813be43d64319b3cce9f283e04d3d8c5813ac8122542351954778e` | `1` (`[4]`) | `5, 8` (`False`)<br>`126722bda4525412e4362f5c96336d8d75c625e894700b011fa6cffe1ad9acf4` | `fd8a00832ca4856e8efd814333f322e82695665a63ee194f3dd794c844f2e0b0` | **EXACT MATCH** |
| `daily` | `949263978, 10, 14, 35, 2, 7` | `23, 14, 5`<br>`c6e6a07fb695799827cc4a92158b49f1b15432297357c93bc553b8a034a00e11` | `23, 7, 9`<br>`4e1dc96dd49cb4cb5445e427b6ed9561ed6e9dc3772d1c9e0fa9ee7d884f47bb` | `7` (`[3, 13, 16, 17, 18, 21, 22]`) | `9, 8` (`False`)<br>`4ae826caef39c695064fa721f5fde117597e2350540bae16f6a1301aa138e752` | `131742630f39aba372a916a45e11d4649a7ab7396a0263ebdd7e0160e4d10371` | **EXACT MATCH** |
| `capacity` | `1, 30, 40, 200, 2, 3` | `200, 84, 15`<br>`5b31387764287372abc292e61fa2a357544c218a06f9849313c7a23fb3346d8a` | `200, 62, 36`<br>`bf08ae380622d8b0c3faa1b8e653a45d075c6101ab93af11e4f0885f00113107` | `30` (`[9, 15, 20, 23, 26, 35, 36, 54, 65, 68, 83, 84, 85, 86, 89, 106, 113, 125, 130, 135, 137, 141, 154, 157, 164, 167, 169, 170, 187, 193]`) | `68, 22` (`False`)<br>`e0f4cfd4de7ae01353ad25cffea503dce0ff947bd885bedaa6318359d93887ec` | `6a86bc009108c030ed3b16296cfc17aa02a42f30e38be7f504908df4b4570c10` | **EXACT MATCH** |
| `ring_mask` | `1, 14, 14, 40, 2, 6` (`r=[2.2, 7.0]`, `140` cells) | — | `23, 6, 7`<br>no-mask `vector_digest`: `67c946f335a7b5e24ba804a70407dcdf14a645c48b9990871e31717a5927b23b`<br>C-21 `content_hash`: `c1596e3d250e8e1a1a37ad41b00ba6c19e61cf0e6666263351a896008fd2347e` | — | — | `07c97b394d10429465b2bdaf73da896e508d0a78e8eb3484ba705911e7251445` | **EXACT MATCH** |
| `classic_0001` | Fixed `5x5`, `4` arrows | — | `4, 1, 4`, order `[2, 3, 1, 0]`<br>`content_hash`: `1be1f9f9c4d6c9e87ffe7d653f8bfe140dcc9553bfba06d56ee9111bb5ce1b40` | — | — | `cda87e3e04c5363b361508c3a607dd48364a5d264199d5d3e73e5f2f27a73f1d` | **EXACT MATCH** |

### 5.3 Bulk Sweep Parity vs v1.3 Reference (`model_output.txt` & `extra_output.txt`)

| Sweep | Reference v1.3 (`model.py` / `extra_checks.py`) | GDScript `validate_levels.gd -- --bulk` | Verdict |
|---|---|---|---|
| 10,000 seeded boards (`w=4+s%9`, `h=4+s%11`, `target=4+s%20`, `lmax=6`) | `bad=0`, `empty=0` | `bad=0, empty=0` (`70,759 ms` reviewer / `68,922 ms` worker) | **EXACT MATCH** |
| 500 masked ring seeds (`T-43`, `14x14`, `target=40`, `lmax=6`) | `arrows=18..31`, `bad=0` | `arrows=18..31, bad=0` (`11,519 ms` / `10,822 ms`) | **EXACT MATCH** |
| 20 full-mask == no-mask seeds (`10x14`, `target=35`, `lmax=7`) | All identical | All identical (`853 ms` / `760 ms`) | **EXACT MATCH** |
| 100 D4 8-symmetry generated levels (`T-44`, `8x11`, `target=20`, `lmax=6`) | All invariant | All invariant (`3,484 ms` / `3,213 ms`) | **EXACT MATCH** |
| 20 capacity seeds (`30x40`, `target=200`, `lmax=3`) | `min=184`, `median=199.5`, `max=200`, `eq200=10/20` | `min=184 median=199.5 max=200 eq200=10/20` (`19,463 ms` / `18,653 ms`) | **EXACT MATCH** |
| 1,096 daily dates 2027–2029 (`10x14`, `target=35`, `lmax=7`, min `18`, max `20` tries) | `min_first=13`, `under18=64`, `worst_tries=3`, `fail20=0` | `min_first=13 under18=64 worst_tries=3 fail20=0` (`22,363 ms` / `21,411 ms`) | **EXACT MATCH** |

---

## 6. Remaining Defects and Risks

All Critical and Major defects found during Phases 0–4 were fixed and re-verified. The following **non-blocking** minor defects, caveats, and risks remain open:

1. **`reviewer_phase4_1` Minor Finding 1 (Doc text) — FIXED in this update:** Stale `P4 PLANNED` text on `R-09`/`R-10` and `Phases 0–3` on `T-51` in `docs/TRACEABILITY_MATRIX.md` have been corrected.
2. **`reviewer_phase4_1` Minor Finding 2 (`tools/validate_levels.gd:76`):** `_load_json_capped()` calls `bytes.get_string_from_utf8()` without strict UTF-8 round-trip rejection. A crafted CLI level file with raw byte `0xFF` inside `"id"` emitted a Godot replacement error yet exited `0` (unlike `SaveService`, which enforces strict UTF-8). Low risk (CLI tool only, excluded from production PCK).
3. **`reviewer_phase4_1` Minor Finding 3 (`core/generator.gd:29-46, 58-72`):** `Generator.place()` guards invalid/minimum params (`<= 0`, `lmin < 2`, `lmax < lmin`, playable `< 2`) matching `model.py`, but lacks an upper-bound cap (or explicit caller-validation doc comment like `Solver.analyse()`) against `BoardConfig.MAX_COLS`/`MAX_ROWS`/`MAX_ARROWS` for hostile direct callers.
4. **`reviewer_phase4_1` Minor Finding 4 (`tools/validate_levels.gd:86-89`):** Valid empty JSON `{}` exits `1` cleanly (fails closed), but reports `external level missing/invalid/exceeds MAX_JSON_BYTES` instead of `E_SCHEMA`.
5. **`reviewer_phase2_1` Minor Finding 4 (`tests/test_core_arch.gd:861,867`):** Wall-clock timing assertion (`dt_esc < 100 ms` on 256 KB escaped `compact_json`) can flake under heavy parallel CPU contention (`154 ms` parallel vs `65 ms` sequential).
6. **`reviewer_phase2_1` Minor Finding 6 (`game/session.gd:70-71, 154-156`):** Signal emission order difference: `set_loaded()` emits `hearts_changed` before `_transition_to(State.PLAYING)`, whereas `restart()` sets `state = State.PLAYING` before emitting `hearts_changed`.
7. **Overlapping board first-owner removal (`core/board.gd:184-191`, `reviewer_phase2_1` `P3`):** On malformed overlapping boards (rejected by `Validator` `E_OVERLAP`), `_deactivate_arrow()` clears `_occ[idx]` only if `_occ[idx] == id`; removing the first owner frees the shared cell in the flat `PackedInt32Array`. Acceptable design trade-off for validated non-overlapping boards.
8. **Test files near `gdlint` 1,000-line limit:** `tests/test_core_arch.gd` is **`998` lines** and `tests/test_solver_validator.gd` is **`973` lines** (limit `1,000` lines; currently passing `gdlint`). Future test additions should split files.
9. **`T-23` is `PARTIAL`:** `Session.hint()` returns `-1` on a deadlocked board without incrementing `hints_used`, but `push_error`/logging and Restart UI remain deferred to Phase 9.
10. **Generator behavioral edges (matching `model.py`):** At `30x40 lmax=3`, only `10/20` seeds reach `200` arrows (`min=184`, `median=199.5`, `max=200`). For daily dates `2027–2029`, `64/1,096` first-seeds have `< 18` arrows (`min_first=13`, `worst_tries=3`, `fail20=0`).
11. **NOT player-tested:** All generated boards pass structural, Kahn topological solvability, and replay verification only. Puzzle fun, readability, and difficulty calibration (`C-13` open) have **not** been evaluated by human players.
12. **Headless Linux timings only:** `capacity` (`30x40`, `200` arrows) takes `~836–918 ms` in `TestGenerator` on `x86_64` headless Linux; `TestSuiteRegistry` calls `capacity` 3× (~2.5–3s desktop). Mobile CPU/RAM/frame-time performance (`T-27`) is unmeasured.
13. **Android SDK gap:** Exporting an Android APK is currently blocked by missing `build-tools/36.1.0` (see Section 7).

---

## 7. Android Build Status

**APK Build Status: `NOT BUILT / BLOCKED BY MISSING SDK PACKAGE`** *(Zero APK or AAB generated — do NOT treat as a successful Android build.)*

### 7.1 Environment Tooling Inspected
- **Java:** OpenJDK `21.0.13.0.3` (`JAVA_HOME=/usr/lib/jvm/java-21-openjdk-amd64`)
- **Gradle:** `8.8` *(not required by preset `gradle_build/use_gradle_build=false`)*
- **Android SDK:** `ANDROID_HOME=/opt/android-sdk` (`ANDROID_SDK_ROOT` unset); `platform-tools` `37.0.1` (`adb`); `platforms`: `android-34`, `android-35`, `android-36`; `build-tools`: **`33.0.2`, `34.0.0`, `35.0.0`** *(missing **`36.1.0`**)*; `cmdline-tools/latest`; 8 license files present.
- **NDK / CMake:** Absent (`/opt/android-sdk/ndk` and `/opt/android-sdk/cmake` do not exist; not needed for pure GDScript prebuilt templates).
- **Godot Editor Settings (`~/.config/godot/editor_settings-4.8.tres`):** No explicit `export/android/*` overrides set (Godot reads `ANDROID_HOME` from environment).
- **Export Templates (`~/.local/share/godot/export_templates/4.8.stable/`):** Present (`android_debug.apk` `121,313,656` B, `android_release.apk` `102,850,785` B, `android_source.zip` `208,061,761` B).
- **Debug Keystore:** `~/.android/debug.keystore` does **not** exist (`~/.android/` contains only `adb.5037`, `adbkey`, `adbkey.pub`, `cache`). No production keys exist (`C-08`).
- **Connected Devices:** `adb devices -l` returned empty (`List of devices attached`).

### 7.2 Unsigned Debug APK Export Attempt (Temp Dir Only)
Exact preset in `export_presets.cfg`: `[preset.0]` **`"Android Dev Test (Debug - Unsigned)"`** (`package/signed=false`, `gradle_build/use_gradle_build=false`, `export_format=0`, `min_sdk="24"`, `target_sdk="36"`, `arm64-v8a=true`, `permissions/internet=false`, `permissions/vibrate=true`, `user_data_backup/allow=false`, `package/app_category=2`).

```bash
mkdir -p /tmp/arrowloom_android_check
godot --headless --path /home/antigravity --export-debug "Android Dev Test (Debug - Unsigned)" /tmp/arrowloom_android_check/arrowloom_dev_test.apk
```
Verbatim result (`EXPORT_EXIT=1`, no APK written):
```text
ERROR: Cannot export project with preset "Android Dev Test (Debug - Unsigned)" due to configuration errors:
Unable to find Android SDK package 'build-tools/36.1.0'.

   at: _fs_changed (editor/editor_node.cpp:1471)
ERROR: Project export for preset "Android Dev Test (Debug - Unsigned)" failed.
   at: _fs_changed (editor/editor_node.cpp:1487)
```

### 7.3 Export Filter Verification via PCK-Only Export (NOT an APK/AAB)
Both presets were verified via `godot --headless --path /home/antigravity --export-pack` into `/tmp/arrowloom_android_check/` (which was deleted immediately afterward and verified absent):
- **`[preset.1]` `"Android Production (Unconfigured - No Signing)"`** (`runnable=false`, `package/signed=false`, `exclude_filter="tests/*,tools/*,docs/*,.agents/*,PROJECT.md"`):
  - `PACK_EXIT=0`, `prod_check.pck` (`83,592` B, PCK `v4`, Godot `4.8.0`, **`file_count=29`**).
  - Direct directory parse: **`EXCLUDED_LEAKS: []`** (only `core/*`, `game/session.*`, `services/save_service.*`, `main.*`, `project.binary`, `.godot/*`).
  - Binary string scan confirmed **zero** occurrences (`False`) of `TestFoundation`, `TestCoreArch`, `TestGameplay`, `TestSolverValidator`, `TestGenerator`, `TestSuiteRegistry`, `InAppTestScene`, `validate_levels`, `golden_vectors`, or `error_fixtures` (even inside `.godot/global_script_class_cache.cfg`).
- **`[preset.0]` `"Android Dev Test (Debug - Unsigned)"`** (`include_filter="tests/*"`):
  - `PACK_EXIT=0`, `file_count=59`, **`tests_count=27`** (includes `in_app_test_scene.tscn.remap`, `in_app_test_scene.gdc`, all test scripts, and both JSON fixtures).

---

## 8. Physical-Device Verification Status

**Status: `NOT VERIFIED ON ANY PHYSICAL ANDROID DEVICE.`**

No Android phone, tablet, or emulator is connected (`adb devices -l` is empty), and no APK was built (Section 7). All Phase 0–4 verification occurred on headless `x86_64` Linux.

The following items remain **untested on hardware**:
- Touch interaction, multi-touch rejection, tap disambiguation, and `>= 24 dp` cell sizing (`R-03`, `T-15`, `T-25`, `T-40`, `T-50`).
- Real display cutout/notched safe-area rendering and `360x640 dp` to tablet scaling (`T-28`).
- Android lifecycle handling: backgrounding, screen lock, process kill/restore (`T-16`), back button & Android 16 predictive back (`T-48`), and `package/app_category=2` large-screen portrait lock (`C-18`).
- `tests/in_app_test_scene.tscn` touch scrolling, visual rendering, and mobile execution time (`C-16 A`).
- Offline airplane-mode first run (`T-29`), device memory/RAM, frame pacing (`<= 16.7 ms`), and 200-arrow generation/interaction performance (`T-27`, `R-19`).
- `16 KB` page alignment (`zipalign -c -P 16 -v 4`) and closed testing / Play pre-launch report (`T-49`).

---

## 9. Unimplemented Features (Phase 5+ — Out of Scope)

Per `ORIGINAL_REQUEST.md` §5 and §10, none of the following were implemented:
- **Rendering (`view/`):** Arrow/grid/board rendering, exit/blocked animations, zoom/pan/fit camera (`R-11`), light/dark themes, particles, edge hint indicator (`C-05`).
- **Input / Touch (`game/input_controller.gd`, `game/hit_tester.gd`):** Touch/pinch/drag handling, `dp`-space ambiguity rejection (`R-03`), `24 dp` zoom tip (`T-40`).
- **Level Packs (Phase 13):** 300 validated V1 levels, 30 hand-tuned levels (`R-09`, `C-10`), difficulty score-band recalibration (`C-13`).
- **UI Screens & Localization (`ui/`, `data/strings.csv`):** All 12 player-facing UI screens (Home, Level Select, Gameplay HUD, Pause, Completion, Failure, Settings, Daily, About, Tutorial, etc.), Tutorial step 2 UX (`C-11`), zoom `+`/`-` buttons (`C-12`), 130% text-scale control (`C-15`), `T-23` logging + Restart UI, `T-24` disk-full UI.
- **Audio, Haptics & Daily UI (Phase 12):** `services/audio_service.gd`, Kenney sounds / Lucide icons / `Outfit` / `Inter` / `Noto Sans Devanagari` fonts (zero external assets downloaded), daily puzzle mode & streak UI, 20-seed exhaustion policy (`C-14`).
- **QA / Usability / Secondary Platform:** First-tap 10s usability study (`T-45`, `C-23`), physical Android profiling (`T-27`), Android 16 back/offline checks (`T-29`, `T-48`), Windows export (Phase 17).
- **Publishing & Signing (`C-08` Disabled):** No Git repository, no GitHub push/release, no Play Store metadata/listing/privacy policy (`D-08..D-11`), no production signing credentials, no signed APK/AAB.

---

## 10. Updated Documentation & Decision Register Status

- `/home/antigravity/docs/TRACEABILITY_MATRIX.md` — Updated with Phase 4 Gate PASS verdicts (`reviewer_phase4_1` `APPROVE`, `auditor_phase4_1` `CLEAN`) and `reviewer_phase4_1` Minor Finding 1 fixes (`R-09`, `R-10`, `T-51`).
- `/home/antigravity/docs/DECISION_REGISTER_STATUS.md` — Updated for Phases 0–4 closeout:
  - **Approved & Implemented/Verified:** `C-01` (No Undo), `C-02` (v1.3 docs preserved untouched), `C-03` (single heart rule), **`C-04` (Option A — Generator v1)**, `C-07` (Phases 0–4 only, stopped), **`C-16` (Option A — real in-app test scene + `T-51`, prod PCK exclusion verified)**, `C-17` (phasing reconciled), `C-19`..`C-22`, `C-24`, `D-01`..`D-04`, `D-12`.
  - **Disabled & Verified:** **`C-08`** (no `.git`, no GitHub, no signing credentials, no signed APK/AAB).
  - **Applied in Config (Proposed):** `C-18` (`package/app_category=2`), `D-15` (`user_data_backup/allow=false`).
  - **Still Unresolved (NO Implementation):** **`C-10`**, **`C-11`**, **`C-12`**, **`C-13`**, **`C-14`**, **`C-15`**, **`C-23`**, **`D-08`**, **`D-09`**, **`D-10`**, **`D-11`** *(alternatives, consequences, and recommendations remain documented in `docs/PHASE0_4_AUDIT_REPORT.md` §5).*
- `/home/antigravity/docs/PHASE0_4_AUDIT_REPORT.md` — Unchanged Stage 0 audit baseline.
- `/home/antigravity/docs/PHASE0_4_IMPLEMENTATION_REPORT.md` — This final report.
- `/home/antigravity/PROJECT.md` — Project architecture & milestone index (Phase 0–4 `DONE`).
- Uploaded v1.3 source archives and standalone Markdown files in `/home/antigravity/upload/` were never modified.

---

## 11. Exact Next Steps (STOP After Phase 4)

**Execution is STOPPED at the end of Phase 4 per `ORIGINAL_REQUEST.md` §10.** No Phase 5+ work, unresolved decision implementation, publishing, or signing will begin without separate explicit user approval.

When ready to proceed, please provide explicit decisions/approvals for:
1. **Optional small cleanup before Phase 5 (if desired):** Strict UTF-8 check & `{}` diagnostic message in `tools/validate_levels.gd` (`reviewer_phase4_1` Minor Findings 2 & 4), doc/cap guard on `Generator.place()` (Minor Finding 3), splitting `tests/test_core_arch.gd` (`998L`) / `tests/test_solver_validator.gd` (`973L`) before adding more tests, and adjusting the Phase 1 parallel timing assertion (`tests/test_core_arch.gd:861,867`).
2. **Android debug build enablement (optional before Phase 5–6):** Install Android SDK `build-tools;36.1.0` (and provide a debug keystore if testing installable debug APKs) and connect a physical Android device to verify `tests/in_app_test_scene.tscn` and export pipeline end-to-end.
3. **Unresolved decisions before their affected phases:**
   - **Phase 9:** `C-11` (Tutorial step 2 blocked arrow UX)
   - **Phase 11:** `C-12` (Zoom `+`/`-` buttons), `C-15` (130% text-scale control)
   - **Phase 12:** `C-14` (Daily 20-seed exhaustion policy)
   - **Phase 13 / 16:** `C-10` (300-level hard release gate), `C-13` (Difficulty score bands after playtests)
   - **Phase 14:** `C-23` (`T-45` 10s first-tap timer start)
   - **Pre-release:** `D-08` (name/trademark/package ID), `D-09` (`LICENSE`), `D-10` (Flutter PDF IP confirmation), `D-11` (privacy email/URL), and any future change to `C-08` (repository/signing/publishing).
4. **Phase 5+ implementation authorisation:** Explicit go-ahead for Phase 5 (board rendering & camera), Phase 6 (touch input & hit testing), and subsequent roadmap phases.
