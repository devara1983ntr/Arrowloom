# Arrowloom — Decision Register Status (Phases 0–4 Complete)

**Baseline:** `DECISION_REGISTER-akltn1.md` (v1.3, 28 Dec 2026)  
**Authoritative Override:** `ORIGINAL_REQUEST.md` (2026-12-29T10:36:14Z)  
**Updated:** 2026-12-29 (Final Phase 4 Closeout — Phases 0–4 Gate PASS; **STOP after Phase 4**)  
**Rule:** `ORIGINAL_REQUEST.md` > v1.3 Documentation Package > `prompt-ati90z.md`.

---

## 1. Conflict & Design Decisions (`C-01` to `C-25`)

| ID | Topic | v1.3 Doc Status | Current Authoritative Status | Policy / Notes for Phases 0–4 |
|---|---|---|---|---|
| **C-01** | Undo removed | Resolved (Existing) | **APPROVED: No Undo** | `T-11` retired; saved `removed` list exists solely for resume. |
| **C-02** | Canonical 21-doc layout | Resolved (Existing) | **APPROVED** | Uploaded v1.3 docs preserved unmodified; new Phase 0+ docs added separately. |
| **C-03** | Tutorial heart exception | Resolved (Existing) | **APPROVED: Single heart rule** | Blocked tap costs 1 heart everywhere (no tutorial exception). |
| **C-04** | Generator orientation pass | Open (blocked P4) | **APPROVED: Option A (IMPLEMENTED & VERIFIED)** | Retained Generator v1 (`core/rng.gd`, `core/generator.gd`: cumulative-`fail` constrained reverse construction + up to 3-pass moving-baseline `harden()`). Bit-exact SHA-256 parity across all 4 golden vectors, `ring_mask`, `--bulk` (`FAILURES=0`), and independent unseen probes (`45/45` reviewer, `12/12` auditor). Not player-tested. |
| **C-05** | Hint camera behavior | Resolved (Existing) | **APPROVED: No auto-pan** | Use edge indicator (UI deferred to Phase 9). |
| **C-06** | Old "300 is V1 gate" claim | Superseded | **SUPERSEDED by C-09/C-10** | Historical correction only. |
| **C-07** | Doc-only vs P0–4 build scope | Resolved (Existing) | **APPROVED: Phases 0–4 only (COMPLETE — STOPPED)** | Phases 0–4 all Gate PASS. Stopped after Phase 4; Phase 5+ requires separate explicit approval. |
| **C-08** | GitHub repo / publishing | Open | **DISABLED (VERIFIED)** | NO `.git`, NO GitHub repo/push/release/public upload, NO production signing credentials, NO signed production APK/AAB. Both export presets have `package/signed=false`; `permissions/internet=false`. |
| **C-09** | V1 target level count | Resolved (Existing) | **APPROVED: 300 target** | 300 validated levels is the V1 target everywhere (supersedes older 100-minimum drafts). Level pack deferred to Phase 13. |
| **C-10** | Is 300 a hard release gate? | Open | **UNRESOLVED (keep open — NOT implemented)** | Maintain 300 as V1 target; do not lower minimum. Review at Phase 13/16. |
| **C-11** | Tutorial step 2 blocked arrow UX | Open (blocks P9) | **UNRESOLVED (deferred to P9 — NOT implemented)** | Alternatives & recommendation recorded in `docs/PHASE0_4_AUDIT_REPORT.md` §5. |
| **C-12** | Zoom `+` / `-` buttons on Gameplay | Open (blocks P11) | **UNRESOLVED (deferred to P11 — NOT implemented)** | Alternatives & recommendation recorded in `docs/PHASE0_4_AUDIT_REPORT.md` §5. |
| **C-13** | Difficulty score band recalibration | Open (blocks P13) | **UNRESOLVED (deferred to P13 — NOT implemented)** | Do NOT use broken v1.2 score bands. Alternatives & recommendation in audit report §5. |
| **C-14** | Daily 20-seed exhaustion policy | Open (blocks P12) | **UNRESOLVED (deferred to P12 — NOT implemented)** | Note: Phase 4 2027–2029 sweep (`1,096` dates) had `fail20=0`, `worst_tries=3`. Alternatives & recommendation in audit report §5. |
| **C-15** | 130% text-scale control | Open (blocks P11) | **UNRESOLVED (deferred to P11 — NOT implemented)** | Alternatives & recommendation recorded in `docs/PHASE0_4_AUDIT_REPORT.md` §5. |
| **C-16** | Test execution strategy | Open (A proposed) | **APPROVED: Option A (IMPLEMENTED & VERIFIED)** | Real Android in-app test scene (`tests/in_app_test_scene.tscn`) executes shared production suite (`TestSuiteRegistry`, `68/68 PASS`), includes deliberate fail check (`T-51`, exit `1`), verified excluded from production export PCK (`EXCLUDED_LEAKS: []`, zero test class names in `global_script_class_cache.cfg`). Complemented by headless CLI runner `tests/run_tests.gd`. *Note: physical Android rendering/touch execution awaits SDK `build-tools/36.1.0` + device.* |
| **C-17** | `T-03` vs hearts phasing | Proposed | **RECONCILED (IMPLEMENTED & VERIFIED)** | `ORIGINAL_REQUEST.md` supersedes `ROADMAP.md`: `Session` & save foundations live in **Phase 1**; heart costs (3 hearts, -1 blocked, 600 ms debounce) & restart live in **Phase 2**. Both `T-03` (`Board.try_exit`) and `T-52` (`Session.tap`) tested independently. |
| **C-18** | Android 16 large-screen portrait lock | Proposed | **APPLIED IN CONFIG (Proposed)** | `export_presets.cfg` sets `package/app_category=2` (`Game`) in both presets (verified Godot 4.8 enum value). Physical Android 16 verification pending. |
| **C-19** | `MoveResult` return contract | Proposed | **ADOPTED & VERIFIED (P1–P2)** | Typed `MoveResult` class returned by `Board.try_exit` and `Session.tap`. |
| **C-20** | Mask representation & empty-list check | Proposed | **ADOPTED & VERIFIED (P1–P4)** | JSON `[x,y]` list (empty list rejected with `E_MASK` in `validate_dict`), runtime `Dictionary` (`Vector2i -> bool`, empty = full board). |
| **C-21** | Content hash & symmetry key w/ mask | Proposed | **ADOPTED & VERIFIED (P1–P4)** | Provides both `vector_digest` (ignoring mask, for `model.py` golden parity) and `content_hash` (`[W, H, arrows, mask]`, for C-21) plus D4 8-symmetry `shape_key`. |
| **C-22** | Daily session board snapshot | Proposed | **ADOPTED & VERIFIED (P1)** | Includes full `arrows` **and `mask`** fields in `daily.session` schema (closes v1.3 JSON example omission). |
| **C-23** | First-tap 10 s timer start (`T-45`) | Open (blocks P14) | **UNRESOLVED (deferred to P14 — NOT implemented)** | Alternatives & recommendation recorded in `docs/PHASE0_4_AUDIT_REPORT.md` §5. |
| **C-24** | Hint `"unblocks most"` definition | Proposed | **ADOPTED & VERIFIED (P2)** | Count of active arrows currently blocked by candidate; lowest `id` tie-break (`Session.hint()`). |
| **C-25** | Old v1.1 `prompt.md` cleanup | Resolved (Existing) | **HISTORICAL / SUPERSEDED** | `prompt-ati90z.md` itself is now superseded where it conflicts with `ORIGINAL_REQUEST.md`. |

---

## 2. Historical & Non-Conflict Decisions (`D-01` to `D-17`)

| ID | Topic | Status | Notes |
|---|---|---|---|
| **D-01** | Godot 4.8, typed GDScript | Existing | Verified with `4.8.stable.official.6b1d9928d` & `untyped_declaration=2`. |
| **D-02** | Bent path arrows | Existing | Tail-to-head cell array; direction from final segment. |
| **D-03** | Topological solver | Existing | Kahn FIFO solver mandated (no DFS/BFS/memoization). |
| **D-04** | 3 hearts, blocked tap costs 1 | Existing | Implemented in Phase 2 (`Session`). |
| **D-05** | Keep Undo | Superseded | Overridden by **C-01**. |
| **D-06** | No ads or purchases | Existing | Offline, `permissions/internet=false`. |
| **D-07** | 100 minimum, 300 target | Superseded | Overridden by **C-09** / **C-10**. |
| **D-08** | App name `Arrowloom` & package ID | **UNRESOLVED (NOT implemented)** | Trademark, store, and package ID checks not done. Export presets mark IDs as proposed. |
| **D-09** | Project `LICENSE` | **UNRESOLVED (NOT implemented)** | No `LICENSE` file created or assumed. |
| **D-10** | Flutter PDF pages 25–34 ownership | **UNRESOLVED (NOT implemented)** | Treated strictly as non-project reference; no code/assets reused. |
| **D-11** | Privacy contact email & policy URL | **UNRESOLVED (NOT implemented)** | Required before Play publishing (not needed for Phases 0–4). |
| **D-12** | Two-step generator | **Resolved (IMPLEMENTED & VERIFIED)** | Implemented & verified by **C-04 = A** in Phase 4 (`core/rng.gd`, `core/generator.gd`). |
| **D-13** | No Share button in V1 | Proposed | Out of scope for Phases 0–4. |
| **D-14** | Separate classic & daily sessions | Proposed (Foundation verified) | Preserved in Phase 1 `Session` / `SaveService` schema (`T-34` PASS). |
| **D-15** | Android backup off | Proposed | Enforced in `export_presets.cfg` (`user_data_backup/allow=false`). |
| **D-16** | Undo stays | Superseded | Overridden by **C-01**. |
| **D-17** | v1.1 60-file layout | Superseded | Overridden by **C-02**. |
