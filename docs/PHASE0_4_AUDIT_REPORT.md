# Arrowloom — Phase 0–4 Project & Environment Audit Report

**Project:** Arrowloom (working title; D-08 open)  
**Credit:** Jaya Prakash Sahu  
**Engine:** Godot `4.8.stable.official.6b1d9928d` (Typed GDScript, `untyped_declaration = 2`)  
**Authorised Scope:** Roadmap Phases 0–4 only (STOP after Phase 4)  
**Audit Baseline Date:** 2026-12-29  
**Note:** This file is a new Phase 0 audit artifact. None of the uploaded v1.3 source documents were modified, overwritten, or silently replaced.

---

## 1. Documentation Audit Summary

### 1.1 Complete Inventory Read

| Package / Source | Files | Lines (`wc -l`) | Bytes | Status |
|---|---:|---:|---:|---|
| `Arrow-Puzzle-Documentation-v1.3-841tqb.zip` (SHA-256 `7fad98d5...16b5`) | 21 `.md` | 2,047 | 117,114 | Intact (`testzip`/`unzip -t` OK); all 21 read in full (11 Product & Design: 900 lines / 56,162 B; 10 Engineering, Quality & Delivery: 1,147 lines / 60,952 B) |
| Standalone upload `.md` files (`DOCUMENTATION_AUDIT-j4kx63.md`, `DECISION_REGISTER-akltn1.md`, `V1.2_TO_V1.3_CHANGE_REPORT-jxnscm.md`, `CHANGELOG-ey6dcj.md`, `prompt-ati90z.md`) | 5 `.md` | 181 | 15,075 | All 5 read in full (2 byte-identical to ZIP copies; 3 unique: `DECISION_REGISTER`, `V1.2_TO_V1.3_CHANGE_REPORT`, `prompt-ati90z.md`) |
| `Arrowloom-v1.3-Evidence-ws8h7k.zip` (SHA-256 `365580cb...8184`) | 11 files | N/A | 26,645 (unpacked) | Intact (`testzip`/`unzip -t` OK); all 11 read and runnable scripts executed read-only |

### 1.2 Evidence Script Re-Execution & Byte-Identity Proof

Executed against extracted read-only v1.3 reference copies using Python `3.12.16` and Node `v22.23.5` (original evidence used Python `3.12.3` / Node `v22.24.0`):

| Script | Exit Code | Stderr | Output Comparison vs Committed v1.3 Artifact |
|---|---:|---|---|
| `verify_model.py` | 0 | 0 B | **0-byte diff (identical SHA-256:** `ed5a4acc00e73dd2836c474fad6d1cddc175ec6a50b5beb3ec9746ea9143a04f`**)** — `FAILED CHECKS: 0` |
| `verify_vectors.js` | 0 | 0 B | **0-byte diff (identical SHA-256:** `d16531d79130560c8524700c5146b090d1499db73008a071353fbbf640d4bdd1`**)** — all 4 vectors + RNG match |
| `extra_checks.py` | 0 | 0 B | **0-byte diff (identical SHA-256:** `75403ad4abc3945eee7fdb34bf8b5b656ed3f1d26a7d69ac5efad5daa887b58a`**)** — 2027–2029 daily worst tries = 3, 0 failed |
| `check_docs.py` | 0 | 0 B | **16/16 runnable checks PASS (`FAILED: []`)**; 29/29 identical external URLs. Only optional check 17 (`every 1.1 file is in the index mapping`) skipped because the v1.1 60-file archive was not provided |

Golden vectors confirmed verbatim (`tiny`, `mid`, `daily`, `capacity`, `classic_0001`, ring mask, `xorshift32` seed `1`/`0`, daily seeds `2027-01-01`/`2027-01-02`/`2027-12-31`).

---

## 2. Environment Feasibility & Toolchain Setup

| Component | Baseline Before Setup | Current Verified Status | Notes |
|---|---|---|---|
| OS / Kernel / Arch | Ubuntu 24.04.5 LTS (`Linux 6.18.65 x86_64`) | AVAILABLE | `DISPLAY=:99`, `xvfb-run` installed |
| Compute / Memory / Disk | 4 vCPU, 15 GiB RAM (14 GiB free), 8 GiB swap, 85 GiB free disk | AVAILABLE (`83 GiB` free disk after installs, 11% used) | Ample for headless builds/tests and Android export |
| Godot 4.8-stable | MISSING | **INSTALLED & VERIFIED** | `/home/antigravity/.local/bin/Godot_v4.8-stable_linux.x86_64` symlinked at `/usr/local/bin/godot` & `godot4`. Reports `4.8.stable.official.6b1d9928d`. SHA-256 & SHA-512 verified against official GitHub `SHA512-SUMS.txt`. Zero missing shared libs (`ldd`). |
| Export Templates (`4.8.stable`) | MISSING | **INSTALLED & VERIFIED** | `/home/antigravity/.local/share/godot/export_templates/4.8.stable/` (`2.0G`, includes `android_debug.apk`, `android_release.apk`, `android_source.zip`). SHA-256 & SHA-512 verified. |
| `gdtoolkit` (`gdlint`/`gdparse`/`gdformat`) | MISSING | **INSTALLED & VERIFIED** | `gdtoolkit==4.8.0` via `pipx` in `/opt/pipx/bin/` (MIT License, Python 3.12.16 compatible). |
| Python / Node / Git | Python `3.12.16`, Node `v22.23.5`, Git `2.56.1` | AVAILABLE | Local-only use; no repo creation or push (C-08) |
| Java / Gradle / Android SDK | OpenJDK `21.0.13.0.3`, Gradle `8.8`, `ANDROID_HOME=/opt/android-sdk` | PARTIALLY AVAILABLE | `platforms/android-34..36`, `build-tools/33.0.2..35.0.0` (not on `PATH`), `platform-tools` (`adb 37.0.1`), `cmdline-tools/latest`, 8 license files present. |
| Android NDK / CMake / Emulator / `android` CLI | MISSING | UNAVAILABLE | Prebuilt Godot templates do not require NDK for pure GDScript projects. |
| Android Debug Keystore | MISSING | UNAVAILABLE | No `.keystore`/`.jks` exists (production signing prohibited by C-08). |
| Physical Android Device | NONE (`adb devices -l` empty) | UNAVAILABLE | Cloud/headless verification cannot substitute for real-device testing (`T-48`, `T-49`, touch matrix). |

---

## 3. Stale, Conflicting, and Ambiguous Instructions Found

Authority precedence: `ORIGINAL_REQUEST.md` (2026-12-29) > v1.3 Documentation Package (28 Dec 2026) > `prompt-ati90z.md`.

1. **Stale `C-04` status:** All v1.3 docs and `prompt-ati90z.md` mark Phase 4 blocked pending `C-04`. **Superseded:** `ORIGINAL_REQUEST.md` approves **C-04 = A** (retain Generator v1 with orientation pass; preserve golden vectors).
2. **Stale `C-16` status:** v1.3 leaves `C-16` open with Option A proposed. **Superseded:** `ORIGINAL_REQUEST.md` approves **C-16 = A** (real Android in-app test scene executing production code, including deliberate fail check `T-51`, excluded from normal player-facing production build).
3. **Conflicting `C-08` wording:** v1.3 reopens repository/push permissions. **Superseded:** `ORIGINAL_REQUEST.md` disables publishing unconditionally (no GitHub repo, push, release, public upload, or production signing credentials).
4. **Filename/archive drift in `prompt-ati90z.md`:** Cites `Arrow-Puzzle-Documentation-v1.3.zip` (actual file: `Arrow-Puzzle-Documentation-v1.3-841tqb.zip`) and omits `Arrowloom-v1.3-Evidence-ws8h7k.zip`.
5. **Phase 0–4 naming and scope mismatch (`C-17` reconciliation):**
   - `ROADMAP.md` assigns `project.godot` + `run_tests.gd` to Phase 1, `Board` to Phase 2, `Session`/hearts to Phase 7, restart/hint to Phase 9, and `SaveService` to Phase 10.
   - `ORIGINAL_REQUEST.md` (authoritative) assigns foundation + test infrastructure to **Phase 0**, Session state & save-data foundations to **Phase 1**, and heart costs (3 hearts, -1 blocked, 600 ms debounce) & restart to **Phase 2**.
   - **Resolution (`C-17` reconciled):** Follow `ORIGINAL_REQUEST.md` phasing while keeping `T-03` (`Board.try_exit` statuses) and `T-52` (`Session.tap` hearts + 600 ms debounce) tested independently.
6. **`Validator.validate(BoardData)` contract gap:** `E_SCHEMA` and empty-list `E_MASK` cannot be detected from `BoardData` alone (where an empty runtime `mask: Dictionary` means full board). Phase 3 must validate raw JSON/dictionaries via `Validator.validate_dict(raw)` before constructing `BoardData`.
7. **Generator Step 1 `fail` counter ambiguity (resolved from `model.py`):** `model.py:35-70` never resets `fail = 0` on arrow placement — it is cumulative across the whole run (cap 400).
8. **Missing `mask` field in `daily.session` save example:** `ARCHITECTURE.md:164` omits `mask` from the `daily.session` JSON snapshot example. Include `mask` when implementing `C-22` to preserve masked daily snapshots.
9. **Missing `BoardViewState` definition:** Referenced by `HitTester.pick` in `ARCHITECTURE.md:128` (deferred to Phase 6; no impact on Phases 0–4).
10. **Missing untrusted JSON byte cap:** `SECURITY_AND_PRIVACY.md:8` requires a size cap without a number. Use explicit constant `MAX_JSON_BYTES = 1_048_576` (1 MiB) in Phase 1+.
11. **600 ms blocked-tap debounce placement:** Present in `PRD.md:86` and `TESTING_AND_RELEASE.md:62` (`T-52`) but omitted from `RULES_AND_ALGORITHMS.md`.
12. **Stale/minor evidence discrepancies:**
    - `LEVEL_SYSTEM.md:180-187` Option A median table is carried over from v1.1 (not rerun for v1.3); tier table (`:93-100`) matches v1.3 `model_output.txt`.
    - `verify_vectors.js:1` cites stale v1.1 filename `LEVEL_GENERATION.md` and prints `capacity` twice (lines 28 and 30).
    - Property test count differs: `ROADMAP.md:49` states 1,000 seeds; `TESTING_AND_RELEASE.md:36` states 10,000 seeds.
    - `model.py:88` (`vector_digest`) ignores masks; C-21 requires `[W, H, arrows, mask]` for masked content hashes (Phase 1+ will provide both `vector_digest` for golden parity and `content_hash` for C-21).
    - `SCREENS_AND_FLOWS.md:184` wireframe displays `Arrowloom 1.0.0` (no software released yet; current dev build uses `0.4.0-dev`).
13. **Godot 4.8-verified export preset key correction:** Godot 4.8-stable uses `user_data_backup/allow=false` (not `package/allow_backup`) and `package/app_category=2` (`Game`, 0-indexed enum `Accessibility,Audio,Game,Image,Maps,News,Productivity,Social,Video,Undefined`). Verified directly against the installed `Godot_v4.8-stable_linux.x86_64` binary.

---

## 4. Missing Assets, External Dependencies, Licences, and Risks

### 4.1 Assets & Licences (Zero Downloaded in Phase 0)

| Item | Status | Licence / Verification Risk |
|---|---|---|
| Arrows, grid, hearts, stars, particles | Code-drawn (planned Phase 5+) | Original; no external dependency |
| Logo, adaptive icon (192/432 px), 512 px store icon, feature graphic, 5 screenshots | Missing | Original art required; compare icons against `RESEARCH.md` before release |
| UI icons (Lucide) | Not downloaded | ISC (Feather-derived MIT); must keep notices (verified 27 Dec 2026 via stored excerpt) |
| 6 UI sounds (Kenney Interface Sounds) | Not downloaded | CC0; exact 6 clips not yet selected by listening |
| `Outfit` font (headings/numbers) | Not downloaded | SIL OFL 1.1 seen only in 3rd-party copies — **must verify at source** before bundling |
| `Inter` font (body) | Not downloaded | SIL OFL 1.1 expected — **source page not checked** |
| `Noto Sans Devanagari` (future Hindi) | Not downloaded | SIL OFL 1.1 expected — **source page not checked** |
| Project `LICENSE` file | Missing | Unresolved (**D-09**) |

### 4.2 External Links Audit
`external_links.txt` records 29 URLs: 9 read from stored copies, 17 search excerpts only, 3 unchecked (font pages), **0 live HTTP checks**.

### 4.3 Top Technical & Project Risks (`RISKS_AND_DECISIONS.md`)
1. **Wrong-arrow taps (High/High):** Mitigated in Phase 6+ via dp-space ambiguity rule and physical-device touch matrix.
2. **Crowded market / clone perception (High/High & Medium/High):** Original identity + trademark clearance (`D-08`).
3. **Dense boards unreadable (Medium/High):** Cells `< 24 dp` refused at fit on `14x20`+; zoom required (`C-12` open).
4. **Generated levels feel dull / wrong difficulty tiers (Medium/Medium & High/Medium):** Recalibrate score bands after playtests (`C-13` open).
5. **12 testers / store policy changes (Medium/High & Medium/Medium):** Post-Phase 4 release concern.
6. **Save loss (Low/High):** Atomic tmp -> verify -> bak -> rename protocol (`T-18`, `T-35`).
7. **Android 16 predictive back & `16 KB` page alignment (Unknown/High):** Cannot be verified without a physical Android 16 device (`T-48`) and final AAB `zipalign -c -P 16 -v 4`.
8. **Scope growth (Medium/Medium):** Enforced by stopping strictly after Phase 4.
9. **No physical device / emulator in sandbox:** All Phase 0–4 verification is headless Linux; physical-device verification remains unexecuted.
10. **Godot runtime performance unmeasured:** Targets (`<= 16.7 ms` frame, `< 500 ms` load, `< 2 s` daily gen, `< 200 MB` RAM) are unverified until measured on real low-end hardware.

---

## 5. Unresolved Decisions (Not Implemented — Presented for Future Approval)

Per `ORIGINAL_REQUEST.md` §3, none of the following decisions have been implemented or unilaterally resolved.

| ID | Affected Phase | Question | Alternatives | Technical Consequences | Recommendation |
|---|---|---|---|---|---|
| **C-10** | Release (P16) | Is 300 validated levels a hard V1 release gate? | **A:** Ship only at 300.<br>**B:** Ship at a lower approved count; keep 300 as target. | **A:** Longer authoring/playtest effort; matches V1 target verbatim.<br>**B:** Earlier release; weakens content parity with PRD target. | Keep 300 as V1 target now; decide A vs B at Phase 13 content review once generation/curation pace is measured. |
| **C-11** | Phase 9 (Tutorial) | How should Tutorial step 2 teach a blocked arrow under C-03 (single heart rule)? | **A:** Highlight only (draft).<br>**B:** Prompt a tap that costs 1 heart, then explain. | **A:** Preserves hearts while teaching visually; players may miss the penalty until later.<br>**B:** Directly demonstrates heart loss; risks early frustration on step 2. | **Option A** (highlight + explanatory copy on first real blocked tap), preserving C-03 with gentler onboarding. |
| **C-12** | Phase 11 (UI) | Should explicit zoom `+` / `-` buttons appear on Gameplay? | **A:** Add `+` and `-` to bottom bar (`5 x 56 dp` fits `360 dp`).<br>**B:** Pinch/wheel only. | **A:** Better one-handed and motor accessibility; slightly tighter bottom-bar labels.<br>**B:** Cleaner bar; poorer accessibility on dense boards requiring zoom. | **Option A** — verify layout width with 130% text scale at `360x640 dp`. |
| **C-13** | Phase 13 (Content) | How should difficulty score bands be set after v1.2 mismatch? | **A:** Recalibrate bands after human playtests (use tier table meanwhile).<br>**B:** Set bands now from model quantiles. | **A:** Grounded in real player difficulty; delays numeric bands until playtest data exists.<br>**B:** Immediate numbers, but unproven and risks misranking levels. | **Option A** — model tier metrics (`A/F/D/B/R/S`) are reliable for generation filtering; human bands require playtests. |
| **C-14** | Phase 12 (Daily) | What happens if all 20 daily seed retries fail? | **A:** Show unavailable message; streak treats day as missed.<br>**B:** Bundled hand-checked fallback puzzles.<br>**C:** Do not count missed day against streak. | **A:** Simplest code; harsh if rare failure ever occurs.<br>**B:** Guarantees playability offline; requires extra validated assets.<br>**C:** Fairer streak; slightly more streak-state logic. | **Option B** (or **C** as lightweight fallback), though 2027–2029 model data had **0/1,096** failures (worst needed 3 tries). |
| **C-15** | Phase 11 (UI) | How to support 130% text scaling? | **A:** In-app text-size setting.<br>**B:** Native Android plugin reading OS font scale.<br>**C:** Drop 130% requirement. | **A:** Pure GDScript, zero plugins, portable to Windows.<br>**B:** Matches OS setting automatically; adds native plugin maintenance and security/build risk.<br>**C:** Regresses accessibility. | **Option A** — satisfies offline/no-plugin constraint and works identically on Android and Windows. |
| **C-23** | Phase 14 (QA) | When does the 10 s first-tap usability timer start (`T-45`)? | **A:** First frame of Home visible (draft).<br>**B:** App icon tap (includes cold load). | **A:** Measures UI/onboarding clarity independently of device boot speed.<br>**B:** Measures total perceived startup-to-play; sensitive to cold-start hardware variance. | **Option A** for UX testing, while tracking cold-start time separately under `R-19` performance gates. |
| **D-08** | Pre-release | App name, trademark, store listing, and package ID (`com.jayaprakashsahu.arrowloom`) | Confirm `Arrowloom` after clearance or select alternative (`Pathloose`, `Arrowknot`, etc.). | Package ID is immutable after first Play Store release. | Run trademark/store search before any Play release; keep current ID marked *proposed*. |
| **D-09** | Pre-release | Repository / software `LICENSE` | Select proprietary / All Rights Reserved or an OSS licence. | Affects redistribution rights and required `About` screen disclosures. | Choose explicitly before sharing source or publishing binaries. |
| **D-10** | Legal / IP | Ownership of Flutter "Arrow Puzzle" app in screenshot PDF pages 25–34 | Confirm ownership/provenance or treat strictly as external reference. | Prevents IP contamination. | Continue treating as non-project reference; do not reuse code or assets. |
| **D-11** | Pre-release | Developer privacy contact email & policy hosting URL | Provide chosen email and public HTTPS URL before Play submission. | Required by Google Play Data Safety / privacy policy rules. | Supply prior to Phase 16 release prep (not needed for Phases 0–4 offline build). |
