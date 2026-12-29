# Architecture and Data

Status: Proposed unless a line says otherwise.

## Architecture

```mermaid
flowchart LR
  UI[Screens] --> C[GameController]
  IN[InputController] --> C
  C --> S[Session]
  S --> R[Board and Rules]
  C --> V[BoardView]
  C --> A[Audio and Haptics]
  S --> SV[SaveService]
  LL[LevelLoader] --> VAL[Validator and Solver]
  VAL --> S
  GEN[Generator] --> VAL
```
| Module | Responsibility | Depends on |
|---|---|---|
| core/board, board_data, arrow_data, move_result | pure data and moves (`RefCounted`) | nothing |
| core/solver, validator, generator | checking and creation | core |
| game/session | hearts, history, events | core |
| game/controller | turns input into session calls | session |
| view | drawing and tweens from signals | read-only state |
| services | save, audio, level load | files |

Calls go down, signals go up. Only SaveService is an autoload besides a small audio service. The arrow view is a `Node2D` with custom `_draw`, redrawn only when changed. The camera effect is a transform on the board node. The core runs headless for tests.

## Project Structure

Created only when implementation is approved. Folders are added when first used.
```text
project.godot
core/       board.gd board_data.gd arrow_data.gd move_result.gd solver.gd validator.gd generator.gd rng.gd
game/       session.gd controller.gd input_controller.gd hit_tester.gd
view/       board_view.gd arrow_view.gd camera.gd
ui/         one scene and script per screen, theme.tres
services/   save_service.gd level_loader.gd audio_service.gd
data/       levels/*.json  strings.csv
assets/     fonts/ icons/ audio/
tests/      run_tests.gd  test_*.gd  fixtures/
tools/      build_levels.gd  validate_levels.gd
docs/       this documentation
```

## Technology Stack

| Choice | Why | Alternative and limit |
|---|---|---|
| [Godot 4.8](https://godotengine.org/download/archive/4.8-stable/) stable | free, strong 2D | pin exact version; upgrades need retest |
| Typed GDScript | built in, fast to iterate | C# adds runtime and size |
| Compatibility renderer | widest device support | fewer effects |
| Control nodes, Theme | responsive UI | none needed |
| Custom `_draw` | crisp bent arrows | `Line2D` is a fallback |
| Tween | short code-driven motion | AnimationPlayer only for authored sequences |
| CPUParticles2D | predictable with Compatibility | GPUParticles2D after device test |
| Shaders | none required in V1 | add only with profiling |
| JSON with validation | readable, diffable, safe | Resources can run embedded scripts if untrusted |
| Own test runner script | no dependency | how to run it on a phone is open (C-16) |
| Git and GitHub | free history | keep keys out |

See the official [Android export guide](https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_android.html).

## Module Contracts (typed GDScript interfaces)

Signatures to implement. Not compiled yet; fix syntax in Phase 1 and record changes in the decision log.

### core (RefCounted, no Node access)
```gdscript
class_name ArrowData
var id: int
var cells: Array[Vector2i]            # tail -> head
func direction() -> Vector2i

class_name BoardData
var size: Vector2i
var arrows: Array[ArrowData]
var mask: Dictionary                  # Vector2i -> true; empty = full board

class_name MoveResult
enum Status { EXITED, BLOCKED, INACTIVE, UNKNOWN_ID, NOT_PLAYING }
var status: Status
var arrow_id: int = -1
var blocker_id: int = -1              # set only when BLOCKED

class_name Board
func setup(data: BoardData) -> void   # not named load: that would shadow the built-in
func arrow_at(cell: Vector2i) -> int  # -1 if empty
func is_active(id: int) -> bool
func active_count() -> int
func blockers(id: int) -> PackedInt32Array   # order along ray
func try_exit(id: int) -> MoveResult         # never returns NOT_PLAYING

class_name Validator
static func validate(data: BoardData) -> PackedStringArray  # error codes

class_name Solver
static func solve(data: BoardData) -> PackedInt32Array      # empty if unsolvable
static func analyse(data: BoardData) -> Dictionary          # free, depth, solvable

class_name Rng
func _init(seed: int) -> void
func next_u32() -> int
func below(n: int) -> int

class_name Generator
static func generate(rng_seed: int, size: Vector2i, target: int, lmin: int, lmax: int, mask: Dictionary = {}) -> BoardData
```

### game
```gdscript
class_name Session extends RefCounted
signal arrow_exited(id: int)
signal arrow_blocked(id: int, blocker: int)
signal hearts_changed(hearts: int)
signal completed(stars: int)
signal failed
func tap(id: int) -> MoveResult       # NOT_PLAYING while paused, failed or completed
func restart() -> void
func hint() -> int                    # -1 if no active arrow
func to_save() -> Dictionary
func from_save(d: Dictionary) -> bool

class_name HitTester extends RefCounted
# event_pos in viewport units; view holds k, o, u, z
func pick(event_pos: Vector2, view: BoardViewState) -> Dictionary  # {result: NONE|HIT|AMBIGUOUS, id}
```

### services (autoload: SaveService, AudioService)
```gdscript
func load_save() -> Dictionary
func write_save(d: Dictionary) -> Error
func play(sound: StringName) -> void
func buzz(ms: int) -> void
```

### Validator error codes
Checks run in this order. All failures of the first failing group are returned.

| Group | Code | Condition |
|---|---|---|
| 1 | E_SCHEMA | missing field, wrong type or unknown schema |
| 1 | E_SIZE | columns or rows out of range, or more than 200 arrows |
| 1 | E_EMPTY | no arrows |
| 2 | E_DUPLICATE_ID | ids are not exactly 0 to n-1 |
| 2 | E_SHORT | an arrow has fewer than 2 cells |
| 2 | E_BOUNDS | an arrow cell or mask cell is outside the grid |
| 2 | E_MASK | mask is an empty list, has duplicates, or an arrow cell is outside it |
| 3 | E_ADJACENT | consecutive cells are not orthogonal neighbours |
| 3 | E_SELF_CROSS | an arrow repeats a cell |
| 3 | E_OVERLAP | two arrows share a cell |
| 4 | E_SELF_RAY | own cell on own exit ray |
| 5 | E_UNSOLVABLE | blocker graph has a cycle |

## Data Architecture

### Save file `user://save.json`
```json
{"schema":1,
 "unlocked":1,
 "levels":{"classic_0001":{"stars":3,"best_ms":8200,"attempts":1,"completions":1,"hints":0}},
 "daily":{"completed":["2027-01-01"],"session":{"date":"2027-01-02","generator_version":1,"seed":4285672021,"columns":10,"rows":14,"arrows":[],"removed":[],"hearts":3,"elapsed_ms":0}},
 "classic_session":{"level":"classic_0002","hash":"<sha256>","removed":[3,1],"hearts":2,"elapsed_ms":15000},
 "settings":{"theme":"system","sound":true,"volume":0.8,"haptics":true,"reduced_motion":false,"colour":false,"grid":false},
 "stats":{"removed":0,"blocked":0,"hints":0,"completed":0,"attempts":0},
 "tutorial_done":false}
```
The two sessions are separate, so playing the daily puzzle never erases a classic level. The classic session stores a level id and content hash. The daily session stores the exact board in `arrows` (shown empty here for length; a real save must hold the full list), so it restores after an app update even if the generator changed (proposed, C-22). `stats` are lifetime event counts.

### Write safely
1. Write `save.tmp`, close, read back and parse.
2. Copy `save.json` to `save.bak` **only if the current file parses**.
3. Rename `save.tmp` over `save.json`.

Never overwrite a good backup with a damaged file. Test interruption on a real phone, including whether rename replaces an existing file.

### Recover and migrate
Invalid main: load backup. Both invalid: rename them for inspection, start fresh, tell the player once. Migrate one version at a time. A newer unknown schema is left untouched and the app asks for an update.

Save 300 ms after a move and immediately on pause. Check type and range of every field.

## Database

No database. Offline single-player data fits in one small JSON file plus read-only level files. See [data architecture](ARCHITECTURE.md#data-architecture).

## API

No backend, API, authentication, remote database or cloud dependency in V1. There is no Share button in V1.
