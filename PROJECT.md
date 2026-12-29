# Project: Arrowloom (Controlled Implementation — Phases 0–4)

**Credit:** Jaya Prakash Sahu  
**Engine:** Godot 4.8 stable (Typed GDScript, `untyped_declaration = error`)  
**Primary Platform:** Android (offline, portrait, Compatibility renderer, `VIBRATE` only, target API 36)  
**Secondary Platform:** Windows (future support, Phase 17 — out of scope)  
**Baseline Documentation:** Arrowloom Documentation v1.3 (28 Dec 2026, all 21 Markdown files audited) + Evidence ZIP v1.3 (all 11 files audited & re-executed with byte-identical outputs)  
**Authorized Scope:** Roadmap **Phases 0–4 ONLY**. **STOP after Phase 4.**

---

## 1. Authoritative Decision & Restriction Register

Precedence order: `ORIGINAL_REQUEST.md` (2026-12-29) > v1.3 Documentation Package (28 Dec 2026) > `prompt-ati90z.md`.

| ID | Status | Authoritative Policy for Phases 0–4 |
|---|---|---|
| **C-01** | Resolved (Existing) | **No Undo.** `T-11` retired. Saved `removed` list is for resume only. |
| **C-02** | Resolved (Existing) | Canonical 21-doc structure preserved untouched (reference copies in scratch; uploads never modified). |
| **C-03** | Resolved (Existing) | Single heart rule: blocked tap costs 1 heart everywhere (no tutorial exception). |
| **C-04** | **APPROVED: A** | **Retain Generator v1** (constrained reverse construction + up to 3-pass moving-baseline orientation optimizer). Preserve all 4 golden vectors, determinism, and independent solvability validation. *(Supersedes v1.3 docs marking Phase 4 blocked.)* |
| **C-05** | Resolved (Existing) | Hint uses edge indicator, never auto-pans (UI deferred to Phase 9). |
| **C-08** | **DISABLED** | **NO** GitHub repo creation, push, release, public upload, production signing credentials, or signed production APK/AAB. Keep all work local only. |
| **C-09** | Resolved (Existing) | 300 validated levels is the V1 target everywhere. |
| **C-10** | **UNRESOLVED** | Keep 300 validated levels as V1 target; do not lower minimum. |
| **C-11..C-15, C-23** | **UNRESOLVED** | Do NOT implement. Document alternatives, consequences, and recommendations. |
| **C-16** | **APPROVED: A** | Implement real **Android in-app test scene** (`tests/in_app_test_scene.tscn`) executing **actual production core code**, reporting individual real PASS/FAIL results, including a **deliberately failing test** (`T-51`) to verify failure reporting, **excluded from normal player-facing production build**. |
| **C-17** | Reconciled | `ORIGINAL_REQUEST.md` supersedes `ROADMAP.md` phasing: Session state & save foundations live in **Phase 1**; heart costs (3 hearts, -1 blocked, 600 ms debounce) & restart live in **Phase 2**. Both `T-03` (`Board.try_exit` statuses) and `T-52` (`Session.tap` hearts + 600 ms debounce) are tested independently. |
| **C-18** | Proposed (v1.3) | Portrait app with `android:appCategory="game"` exemption for Android 16 large screens. |
| **C-19** | Proposed (v1.3) | `MoveResult` typed class returned by `Board.try_exit` and `Session.tap`. |
| **C-20** | Proposed (v1.3) | Mask is `[x,y]` list in JSON (empty list rejected with `E_MASK`), `Dictionary[Vector2i, bool]` at runtime (empty = full board). |
| **C-21** | Proposed (v1.3) | Content hash includes partial mask (`[W, H, arrows, mask]`); canonical D4 8-symmetry `shape_key` includes mask (`null` if full). *(Note: `model.py`'s `vector_digest` ignores mask; GDScript provides both `vector_digest` for golden-vector parity and `content_hash` for C-21.)* |
| **C-22** | Proposed (v1.3) | `daily.session` stores full board snapshot (`arrows` + `mask` field added to close v1.3 JSON omission gap). |
| **C-24** | Proposed (v1.3) | Hint `"unblocks most"` = count of active arrows currently blocked by candidate; lowest id tie-break. |
| **D-08..D-11** | **UNRESOLVED** | Name/trademark (`Arrowloom`), `LICENSE` file, Flutter PDF ownership, privacy contact email. Do NOT invent or assume. |

---

## 2. Spec Ambiguities Resolved From Evidence ZIP (`model.py`)

Verified by `worker_evidence_audit_1` with **0-byte diff / identical SHA-256** on `model_output.txt`, `js_output.txt`, `extra_output.txt`, and 16/16 runnable checks passing on `check_docs.py`:

1. **`Generator` Step 1 `fail` counter is CUMULATIVE** — NEVER reset `fail = 0` on successful arrow placement (`model.py:35-70`).
2. **`xorshift32` in 64-bit signed GDScript** — MUST mask with `& 0xFFFFFFFF` after seed, `x << 13`, and `x << 5`. Seed `0` maps to `0x9E3779B9` (`2654435769`). Daily seed `2027-01-02` = `4285672021` (> `INT32_MAX`, safe in GDScript 64-bit `int`).
3. **Exact RNG draw order in `Generator` Step 1**:
   - `DIRS = [Vector2i(1,0), Vector2i(0,1), Vector2i(-1,0), Vector2i(0,-1)]`
   - Ray/neck rejection happens BEFORE `want` draw (no extra RNG calls).
   - `want = lmin + rng.below(lmax - lmin + 1)` is ALWAYS drawn even when `lmin == lmax`.
   - In walk loop: if `g in opts`, draw `q = rng.below(100)`; if `q < 35`, draw `opts[rng.below(opts.size())]` (and `g` stays in `opts`!). If `g not in opts`, do NOT draw `below(100)` — draw `opts[rng.below(opts.size())]` directly.
   - `best` keeps the FIRST candidate with strictly greater `score = 10 * |hit ∩ free| + 2 * |hit| + len(path)`.
   - Out-of-mask cells (`-2`) are excluded from heads/necks/bodies, but rays pass straight through them.
4. **Step 2 orientation pass (`harden`)** uses **moving `baseline = "latest"`**, max `3` passes, ascending `id`, rejecting own-ray self-collision and rejecting equal `(free, depth)`.
5. **`Validator` input contract gap** — raw JSON/Dictionary checks (`E_SCHEMA`, empty-list `E_MASK`) MUST run via `Validator.validate_dict(raw: Dictionary)` before constructing `BoardData` (since empty `BoardData.mask` means full board).
6. **Untrusted file byte cap** — `SECURITY_AND_PRIVACY.md:8` requires a size cap without naming a number; use explicit documented constant `MAX_JSON_BYTES = 1_048_576` (1 MiB) for level/save JSON files (ample for 200-arrow levels and saves while bounding memory).
7. **No placeholder/fake gameplay** — `ui/` player-facing screens are Phase 11 (unimplemented). `main.tscn` is a minimal honest engine status screen (title, credit, phase note, zero fake buttons or fake progress). `tests/in_app_test_scene.tscn` is strictly a dev test scene excluded from the production export filter.
8. **600 ms blocked-tap debounce (`T-52`)** — `Session.tap(id: int, now_ms: int = -1)` accepts an optional deterministic timestamp in milliseconds (defaulting to `Time.get_ticks_msec()` when `-1`) so headless tests verify 599 ms vs 600 ms without real sleeps or mocks.

---

## 3. Architecture & Code Layout

Root: `/home/antigravity/` (Godot 4.8 project root). Pure `core/` classes extend `RefCounted` with **ZERO `Node`, rendering, physics, or animation access**.

```text
/home/antigravity/
├── project.godot                     # Godot 4.8, Compatibility, 360x800 portrait, canvas_items/expand, quit_on_go_back=false, untyped_declaration=error
├── export_presets.cfg                # Dev Test APK preset (includes tests/) + Prod Placeholder preset (excludes tests/*, tools/*, docs/*, .agents/*)
├── .gitignore                        # .godot/, export/, *.keystore, *.jks, export_credentials.cfg, *token*
├── PROJECT.md                        # This living scope & architecture document
├── main.tscn                         # Honest minimal Phases 0-4 engine status root (no fake UI/gameplay)
├── main.gd                           # Read-only status metadata display (no buttons/gameplay)
├── core/                             # Pure RefCounted logic — zero Node access
│   ├── arrow_data.gd                 # ArrowData (id, cells tail->head, direction(), exit_ray())
│   ├── board_data.gd                 # BoardData (size, arrows, mask Dictionary)
│   ├── board_config.gd               # Constants (limits, DIRS, error codes, MAX_JSON_BYTES, serialization/hash/shape_key)
│   ├── move_result.gd                # MoveResult (Status enum, arrow_id, blocker_id)
│   ├── board.gd                      # Board (occupancy grid, blockers, try_exit, arrow_at, is_active, active_count)
│   ├── validator.gd                  # Validator (validate_dict, validate, 5 ordered groups, 12 error codes)
│   ├── solver.gd                     # Solver (Kahn FIFO topological solver, analyse, cycle detection, replay check)
│   ├── rng.gd                        # Rng (xorshift32 with 32-bit masking, daily_seed helper)
│   └── generator.gd                  # Generator v1 (C-04 A: reverse placement + 3-pass moving-baseline harden + validation)
├── game/
│   └── session.gd                    # Session (RefCounted: state machine, 3 hearts, 600ms debounce, restart, hint, stars, to_save/from_save, signals)
├── services/
│   └── save_service.gd               # SaveService autoload (Node wrapper over atomic tmp->verify->bak->rename JSON persistence & recovery)
├── tests/
│   ├── run_tests.gd                  # Headless CLI runner (SceneTree), supports --include-deliberate-fail
│   ├── test_suite_registry.gd        # Shared real test registry executed by BOTH CLI runner and C-16 A in-app scene
│   ├── in_app_test_scene.tscn        # C-16 A Android-compatible scrollable PASS/FAIL test scene (real prod code, zero mocks)
│   ├── in_app_test_scene.gd          # Runs test_suite_registry.gd, includes toggle/run for deliberately failing test T-51
│   ├── test_foundation.gd            # Phase 0 tests (project config, typed loading, deliberate fail T-51)
│   ├── test_core_arch.gd             # Phase 1 tests (ArrowData, BoardData, BoardConfig, MoveResult, Session, SaveService atomic/recovery)
│   ├── test_gameplay.gd              # Phase 2 tests (T-01..T-05, T-08, T-12, T-13, T-23, T-37, T-39, T-47, T-52)
│   ├── test_solver_validator.gd      # Phase 3 tests (T-06, T-07, T-09, T-10, T-33, T-36, T-44, 12 error codes, Kahn + replay)
│   ├── test_generator.gd             # Phase 4 tests (T-32, T-42, T-43, RNG, daily seeds, 4 golden vectors, 1000+ seeds, 500 masked, full=none)
│   └── fixtures/
│       ├── golden_vectors.json       # Exact v1.3 golden vectors (tiny, mid, daily, capacity, classic_0001, ring_mask)
│       └── error_fixtures.json       # 1 fixture per validator error code (Groups 1-5)
├── tools/
│   └── validate_levels.gd            # Headless CLI validator/vector-checker utility
└── docs/                             # Audit, traceability matrix, phase logs, updated decision register (NO replacement of v1.3 source docs)
```

---

## 4. Feature Inventory (Phases 0–4 Scope)

| # | Feature / Req | Source | Milestone | Status |
|---|---|---|---|---|
| 1 | Project foundation, Android-first settings, typed GDScript, `.gitignore` | `ORIGINAL_REQUEST` P0, `PLATFORMS_AND_PERFORMANCE` | M0 (Phase 0) | DONE |
| 2 | Headless test runner + C-16 A in-app test scene + deliberate fail `T-51` | `ORIGINAL_REQUEST` C-16 A, `TESTING_AND_RELEASE` | M0 (Phase 0) | DONE |
| 3 | `ArrowData`, `BoardData`, `BoardConfig` (mask/serialization/hash/symmetry), `MoveResult` | `ORIGINAL_REQUEST` P1, `ARCHITECTURE`, C-19, C-20, C-21 | M1 (Phase 1) | DONE |
| 4 | `Session` state foundation + `SaveService` atomic tmp→verify→bak→rename & recovery | `ORIGINAL_REQUEST` P1, `ARCHITECTURE`, C-01, C-22, `T-17..T-19, T-34, T-35` | M1 (Phase 1) | DONE |
| 5 | `Board` occupancy, exit rays (mask holes transparent), blockers, `try_exit`, removal | `ORIGINAL_REQUEST` P2, `RULES_AND_ALGORITHMS`, R-01, R-02, R-18, `T-01..T-05, T-37, T-47` | M2 (Phase 2) | DONE |
| 6 | Gameplay rules: 3 hearts, -1 blocked tap (C-03), 600 ms debounce (`T-52`), restart (no Undo C-01), idempotent completion/stars, live `hint()` (C-24) | `ORIGINAL_REQUEST` P2, `GAME_DESIGN`, R-04, R-06, `T-08, T-12, T-13, T-23, T-39, T-52` | M2 (Phase 2) | DONE |
| 7 | `Validator` (raw JSON/dict + `BoardData`, 5 groups, 12 error codes, mask/overlap/crossing/self-ray) | `ORIGINAL_REQUEST` P3, `ARCHITECTURE`, R-01, R-18, `T-06, T-07, T-33` | M3 (Phase 3) | DONE |
| 8 | `Solver` (blocker graph, acyclicity/cycle IDs, Kahn FIFO topological solver, `analyse`, independent replay) | `ORIGINAL_REQUEST` P3, `RULES_AND_ALGORITHMS`, `T-09, T-10, T-36` | M3 (Phase 3) | DONE |
| 9 | `Rng` (`xorshift32` + daily seed), `Generator` v1 (C-04 A reverse placement + 3-pass moving-baseline harden + independent validation) | `ORIGINAL_REQUEST` P4, C-04 A, `LEVEL_SYSTEM`, R-09, R-17, R-18 | M4 (Phase 4) | DONE |
| 10 | Golden vectors (`tiny`, `mid`, `daily`, `capacity`), 1,000+ (target 10,000) seeded solvability, 500 masked seeds, full=none, 8-symmetry invariance, perf/capacity metrics | `ORIGINAL_REQUEST` P4, `evidence_v1.3`, `T-32, T-42, T-43, T-44` | M4 (Phase 4) | DONE |
| 11 | Android config audit, safe-area/dp/lifecycle readiness, debug APK export feasibility test (unsigned/debug only, NO prod signing) | `ORIGINAL_REQUEST` §4, §8, `PLATFORMS_AND_PERFORMANCE` | M4+Android Verify | DONE (APK BLOCKED: missing `build-tools/36.1.0`; PCK filters PASS) |
| 12 | Final Phase 4 deliverables (report, tree, matrix, logs, vectors, defects/risks, Android/device status, unimplemented features, updated docs/decisions, next steps) | `ORIGINAL_REQUEST` §10 | Final Report | DONE |

*Deferred / Out of Scope (Phase 5+):* Rendering (`view/`), Input/Touch Controller (`game/input_controller.gd`, `HitTester` full wiring), Level packs (300 levels / 30 hand-tuned), Tutorial UI (C-11), Screens (12 UI screens, `data/strings.csv`), Audio/Haptics/Daily UI (C-14), Zoom buttons/130% text (C-12, C-15), Score band recalibration (C-13), First-tap timer (C-23), Production signing / Play Store release / GitHub publishing (C-08).

---

## 5. Milestones & Phase Gates

| # | Milestone | Dependencies | Status | Gate Evidence |
|---|---|---|---|---|
| M0 | **Phase 0: Project foundation** | Stage 0 Audit + Godot 4.8 installed | **DONE** | PASS: `5/5 PASS`, `T-51` exit 1, `gdparse`/`gdlint` clean, Reviewer APPROVE, Auditor CLEAN |
| M1 | **Phase 1: Core architecture** | M0 PASS | **DONE** | Iter 2 PASS: `24/24 PASS`, `1 MiB` plain JSON 59ms, Reviewer APPROVE, Auditor CLEAN |
| M2 | **Phase 2: Gameplay engine** | M1 PASS | **DONE** | PASS: `41/41 PASS`, `T-51` exit 1, Reviewer APPROVE, Auditor CLEAN (96/96 probe) |
| M3 | **Phase 3: Solver & validator** | M2 PASS | **DONE** | Iter 3 PASS: `57/57 PASS`, `T-51` exit 1, `31` fixtures, 64-bit `Vector2i` guards everywhere, Reviewer APPROVE (572/572), Auditor CLEAN (166/166) |
| M4 | **Phase 4: Level generator v1 (C-04 A)** | M3 PASS | **DONE** | PASS: `68/68 PASS`, `T-51` exit 1, `--bulk` `FAILURES=0` (10k/500/100/20/1096), bit-exact SHA-256 golden vectors, `gdparse`/`gdlint` clean, Reviewer APPROVE (45/45 probes), Whole-Project Auditor CLEAN (12/12 unseen boards) |

---

## 6. Interface Contracts Summary

- **`ArrowData extends RefCounted`**: `var id: int`, `var cells: Array[Vector2i]`, `func direction() -> Vector2i`, `func head() -> Vector2i`, `func tail() -> Vector2i`, `func exit_ray(board_size: Vector2i) -> Array[Vector2i]`, `func duplicate_copy() -> ArrowData`, `func duplicate_reversed() -> ArrowData`
- **`BoardData extends RefCounted`**: `var size: Vector2i`, `var arrows: Array[ArrowData]`, `var mask: Dictionary` (`Vector2i -> bool`, empty = full board), `func is_playable(cell: Vector2i) -> bool`, `func in_bounds(cell: Vector2i) -> bool`, `func playable_cell_count() -> int`, `func has_partial_mask() -> bool`, `func sorted_mask_cells() -> Array[Vector2i]`
- **`MoveResult extends RefCounted`**: `enum Status { EXITED, BLOCKED, INACTIVE, UNKNOWN_ID, NOT_PLAYING }`, `var status: Status`, `var arrow_id: int = -1`, `var blocker_id: int = -1`
- **`Board extends RefCounted`**: `func setup(data: BoardData) -> void`, `func arrow_at(cell: Vector2i) -> int`, `func is_active(id: int) -> bool`, `func active_count() -> int`, `func blockers(id: int) -> PackedInt32Array`, `func try_exit(id: int) -> MoveResult`, `func remaining_ids() -> PackedInt32Array`
- **`Validator extends RefCounted`**: `static func validate_dict(raw: Variant) -> PackedStringArray`, `static func validate(data: BoardData) -> PackedStringArray`
- **`Solver extends RefCounted`**: `static func solve(data: BoardData) -> PackedInt32Array`, `static func analyse(data: BoardData) -> Dictionary`, `static func verify_replay(data: BoardData, order: PackedInt32Array) -> bool`
- **`Rng extends RefCounted`**: `func _init(seed_value: int) -> void`, `func next_u32() -> int`, `func below(n: int) -> int`, `static func daily_seed(date_iso: String) -> int`
- **`Generator extends RefCounted`**: `static func generate(rng_seed: int, size: Vector2i, target: int, lmin: int, lmax: int, mask: Dictionary = {}, turn: int = 35, candidates: int = 24, max_fail: int = 400, passes: int = 3) -> BoardData`
- **`Session extends RefCounted`**: `enum State { LOADING, PLAYING, PAUSED, COMPLETED, FAILED, ERROR }`, signals `arrow_exited(id: int)`, `arrow_blocked(id: int, blocker: int)`, `hearts_changed(hearts: int)`, `completed(stars: int)`, `failed`, `state_changed(new_state: State)`; `func begin_loading() -> void`, `func set_loaded(...) -> void`, `func tap(id: int, now_ms: int = -1) -> MoveResult` *(Phase 2)*, `func pause() -> void`, `func resume() -> void`, `func restart() -> void` *(Phase 2)*, `func hint() -> int` *(Phase 2)*, `func to_save_dict() -> Dictionary`, `func from_save_dict(d: Dictionary, expected_hash: String = "") -> bool`
- **`SaveService` autoload (`services/save_service.gd`, `extends Node`; intentionally omits `class_name SaveService` because Godot 4.8 rejects a `class_name` matching an `[autoload]` singleton)**: `var save_path: String = "user://save.json"`, `func load_save() -> Dictionary`, `func write_save(d: Dictionary) -> Error`, `func get_last_recovery_notice() -> String` (plus static path-parameterized helpers for isolated tests).

---

## 7. Verification Commands

- Headless GDScript parse & test run (normal suite — exit 0 required):
  `godot --headless --path /home/antigravity --script res://tests/run_tests.gd`
- Headless deliberate-failure verification (`T-51` — MUST exit non-zero and report `FAIL`!):
  `godot --headless --path /home/antigravity --script res://tests/run_tests.gd -- --include-deliberate-fail`
- GDScript static lint/parse:
  `gdlint core game services tests tools main.gd`
  `gdparse core/*.gd game/*.gd services/*.gd tests/*.gd tools/*.gd main.gd`
- Project load / import check:
  `godot --headless --path /home/antigravity --import --quit`
- Vector / level validator tool:
  `godot --headless --path /home/antigravity --script res://tools/validate_levels.gd`
