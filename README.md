# Arrowloom

Offline orthogonal arrow-escape puzzle game built in **Godot 4.8 (stable)** with **typed GDScript** — Android first, Windows later.

**Developer credit:** Jaya Prakash Sahu  
**Current status:** Phases 0–4 implemented and verified (stopped after Phase 4; Phases 5–17 have not started).

## What Is Implemented (Phases 0–4)

| Phase | Scope | Key Files |
| --- | --- | --- |
| **0 — Foundation** | Godot 4.8 project setup, Android-first portrait config (`360×800`, GL Compatibility), strict typing (`untyped_declaration=2`), export presets separating dev test vs production (C-16 A), minimal safe-area status screen, shared test registry, headless runner, and in-app test scene | `project.godot`, `export_presets.cfg`, `main.tscn`, `main.gd`, `tests/run_tests.gd`, `tests/test_suite_registry.gd`, `tests/in_app_test_scene.tscn` |
| **1 — Core Architecture** | Pure data types (`ArrowData`, `BoardConfig`, `BoardData`, `MoveResult`), deterministic `Session` state foundation, D4 `shape_key` & `content_hash`, and atomic `SaveService` with strict schema/UTF-8 validation and linear JSON escaping | `core/arrow_data.gd`, `core/board_config.gd`, `core/board_data.gd`, `core/move_result.gd`, `game/session.gd`, `services/save_service.gd` |
| **2 — Gameplay Engine** | Orthogonal multi-segment arrows (tail-to-head), final-segment direction, exit rays, blocker detection, overlap/crossing validation, arrow removal, 3-heart cost rule, 600 ms blocked-tap debounce, restart, free live-state hint, no Undo (C-01) | `core/board.gd`, `game/session.gd`, `tests/test_gameplay.gd` |
| **3 — Solver & Validator** | 5 ordered validation groups (12 error codes) and pure iterative Kahn FIFO topological solver (no DFS/BFS, recursion, or memoization), plus 31 negative/edge fixtures | `core/validator.gd`, `core/solver.gd`, `tests/fixtures/error_fixtures.json`, `tests/test_solver_validator.gd` |
| **4 — Level Generator v1 (C-04 A)** | Deterministic `xorshift32` PRNG (`0xFFFFFFFF` masking), constrained reverse construction, 3-pass moving-baseline orientation optimization, golden vectors, and CLI validator | `core/rng.gd`, `core/generator.gd`, `tests/fixtures/golden_vectors.json`, `tools/validate_levels.gd`, `tests/test_generator.gd` |

## Approved Decisions

- **C-04 — Generator (A):** Retains generator v1 with deterministic reverse construction, orientation optimization, golden vectors, and independent solvability validation.
- **C-16 — Testing (A):** Provides an in-app test scene (`tests/in_app_test_scene.tscn`) running real production core code with an optional deliberately failing test (`T-51`), excluded from the production export preset.
- **C-08 — Publishing:** Originally disabled during Phases 0–4; source repository publication was subsequently authorised by the project owner. Production signing credentials and signed release APKs/AABs remain excluded.
- **Open / Deferred:** `C-10` (300 validated levels target retained; release gate open), `C-11`–`C-15`, `C-23`, and `D-08`–`D-11`.

## Verified Test & Static Check Results

Run from the repository root with Godot `4.8.stable` and `gdtoolkit 4.8.0`:

```bash
# Import project resources
godot --headless --path . --import --quit

# Run full automated test suite (expected: TOTAL=68 PASSED=68 FAILED=0, exit 0)
godot --headless --path . --script res://tests/run_tests.gd

# Verify failure reporting with deliberate-fail T-51 (expected: TOTAL=69 PASSED=68 FAILED=1, exit 1)
godot --headless --path . --script res://tests/run_tests.gd -- --include-deliberate-fail

# Validate golden vectors
godot --headless --path . --script res://tools/validate_levels.gd

# Bulk validation (longer run)
godot --headless --path . --script res://tools/validate_levels.gd -- --bulk

# Static parse and lint checks
gdparse .
gdlint core game services tools tests main.gd
```

Recorded results from independent verification of Phases 0–4:

- `godot --headless --path . --import --quit` — exit `0`
- `gdparse` & `gdlint` — exit `0` (no problems found)
- `tests/run_tests.gd` — **`TOTAL=68 PASSED=68 FAILED=0`** (exit `0`)
- `tests/run_tests.gd -- --include-deliberate-fail` — **`TOTAL=69 PASSED=68 FAILED=1`** (`deliberate_fail_t51` sole failure, exit `1`)
- `tests/in_app_test_scene.tscn` — `68/68` normal, `69/68/1` with `T-51`
- `tools/validate_levels.gd` — `FAILURES=0` (golden vectors); `--bulk` also passed with `FAILURES=0`
- Python `evidence/model.py` cross-check — **`BOARDS=9 CHECKS=151 FAILS=0`** (byte/hash-exact parity)
- Production PCK export filter check — excludes `tests/*`, `tools/*`, `docs/*`, and `.agents/*`

## Honest Limitations & Status

- **Android APK:** Not yet built — the build environment was missing Android SDK `build-tools/36.1.0`, `ndk/`, `cmake/`, and a debug keystore.
- **Physical device & player testing:** Not performed. Generated boards are algorithmically validated only, not player-tested.
- **Roadmap scope:** Phases 5–17 (full playable UI, animations, audio, 300-level pack, store prep, etc.) are not yet implemented.
- **License / trademark clearance:** Open (see `docs/DECISION_REGISTER_STATUS.md`, decision `D-08`).

## Repository Layout

```text
core/       # Pure typed GDScript model, board, validator, Kahn solver, RNG, generator v1
game/       # Deterministic session state and gameplay rules
services/   # Atomic save service foundations
tools/      # CLI level & golden-vector validator
tests/      # Automated suites, fixtures, headless runner, and C-16 A in-app test scene
docs/       # v1.3 specification set (21 docs), reference records, and Phase 0–4 reports
evidence/   # Reference Python/JS verification scripts and expected outputs
```

## Key Documentation

- [Documentation Index (v1.3)](docs/DOCUMENTATION-INDEX.md)
- [Phase 0–4 Implementation Report](docs/PHASE0_4_IMPLEMENTATION_REPORT.md) *(note: line 31 cites `9,417` GDScript LOC, which counts the `1,977` lines of `tests/fixtures/*.json` alongside the `7,446` lines across the 21 `.gd` files)*
- [Requirements Traceability Matrix](docs/TRACEABILITY_MATRIX.md)
- [Decision Register Status](docs/DECISION_REGISTER_STATUS.md)
- [Stage 0 Audit Report](docs/PHASE0_4_AUDIT_REPORT.md)
- [Implementation Plan (`PROJECT.md`)](PROJECT.md)
- [Changelog](CHANGELOG.md)
