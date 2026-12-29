# Rules and Algorithms

Status: Proposed unless a line says otherwise.

## Algorithm Specification

### Model
Grid W x H, cell `(x,y)`, origin top left, y downward. Index `y*W+x`.
An arrow `a` is a list of cells `c0..cn` (tail to head), `n >= 1`, each pair orthogonally adjacent, no repeats.
`d = cn - c(n-1)`. Exit ray `ray(a) = { cn + k*d : k >= 1, inside grid }`.
Occupancy `occ[i]` is an arrow id or -1. Cells are never shared.

### Move
```text
blockers(a):  result = []; seen = {}
  for cell in ray(a) in order:
    id = occ[cell];  if id >= 0 and id not in seen: add id to seen and result
  return result
try_exit(a):                       # returns a MoveResult
  if a is not a known id:  return UNKNOWN_ID
  if a is inactive:        return INACTIVE
  if blockers(a) not empty: return BLOCKED with blocker_id = blockers(a)[0]
  clear occ for all cells of a;  active[a] = false;  return EXITED
```
The typed contract is in [architecture](ARCHITECTURE.md#module-contracts-typed-gdscript-interfaces). A tap that selects no arrow is handled by hit testing and never reaches the board.

### Level validity
In bounds, adjacent, unique cells, at least 2 cells, no own cell on own ray, at least one arrow, solvable.

### No dead ends (proof)
`a` is blocked only if another active arrow is on its ray. A removal deletes arrows from the board and adds none, so the blocker set of every remaining arrow can only shrink. A free arrow therefore stays free until removed. So any order of legal moves clears the same set of arrows: if one order clears the board, every maximal order does.

### Snake motion is safe
The body follows the head's track through cells that are already its own, then the ray, which is empty. The own-ray rule stops an arrow from meeting itself.

### Hashes
Content identity and duplicate detection are different things. Both are defined in [canonical serialization](LEVEL_SYSTEM.md#canonical-serialization-and-hashes). Session state is the removal list; the solver needs no search hash.

### Cost
`N` arrows, `C` occupied cells, grid `W x H`, `L = max(W,H) - 1` (longest ray).

| Operation | Time | Extra memory |
|---|---|---|
| Fill occupancy | O(W*H + C) | O(W*H) |
| Blockers of one arrow | O(L) | O(L) |
| Build blocker graph | O(N*L) | O(N + E), with E at most min(N*(N-1), N*L) |
| Topological removal | O(N + E) | O(N) |
| Full solve | O(W*H + C + N*L) | O(W*H + C + N + E) |

This is linear in grid size plus `N*L`, not in arrow count alone. The orientation pass runs one full solve per tried flip, at most `3*N` of them. Godot run time is unmeasured.

### Also required for validity
- Every arrow cell is inside the mask when a mask exists.
- Arrow ids are unique and between 1 and 200 arrows exist.

### Longest chain ("depth")
In solve order, `depth[a] = 1 + max(depth[b] for b blocking a)`, or 1 if free. Level depth is the maximum.

### Model check
10,000 generated levels (grids 4x4 to 12x14) had 0 unsolvable results in the Python model. This checks the design, not the future GDScript.

## Collision, Blocking and Hit Testing

| Term | Meaning |
|---|---|
| Visual overlap | pixels near each other; no effect |
| Occupancy | which arrow owns a grid cell |
| Ray intersection | another arrow owns a ray cell; this blocks |
| Exit trajectory | own path, then ray, then off screen |

Holes in a shaped board are empty cells and do not stop a ray.

### Hit test (all distances in dp on screen)
Definitions:
- `k` = dp per viewport unit = (window pixels per viewport unit) / (screen dpi / 160).
- `u` = cell size in viewport units at zoom 1; `z` = zoom from 1 to 4; `o` = board origin in viewport units, including pan.
- Screen position in dp of grid point `p`: `S(p) = k * (o + (p + (0.5,0.5)) * u * z)`.
- Cell size in dp: `c = k * u * z`. Touch position in dp: `T = k * event_position`.

Procedure:
1. Convert every candidate segment with `S`. Bucket by cell to limit candidates.
2. Distance of an arrow = smallest distance in dp from `T` to any of its segments.
3. `d1` = nearest arrow, `d2` = next different arrow (infinite if none).
4. Tolerance `t = min(0.5*c, 24)`. If `d1 > t`: result NONE.
5. If `c < 24`: result AMBIGUOUS (suggest zoom).
6. If `d2 <= t + 6` and `d2 - d1 < 6` (this includes equal distances): AMBIGUOUS.
7. Otherwise HIT on arrow `d1`.

NONE and AMBIGUOUS never change hearts. The 6, 24 and 400 ms values are proposals to tune.

### Gesture rules
- A tap is one pointer, released within 400 ms, never more than 10 dp from its start.
- Moving 10 dp or more starts a pan; a second pointer starts a pinch. Either cancels the tap until all pointers lift.
- A system cancel, pause or screen change drops the pending tap.
- One release gives at most one result. Several releases in one frame are handled in event order.
- A tap during an exit animation is tested against the current logical board; removed arrows cannot be hit.

`window pixels per viewport unit` and the reported dpi must be confirmed on real devices; this procedure is not yet run in Godot.

## Puzzle Solver

### Chosen: topological removal (Kahn)
```text
build blockers(a) for all a
count[a] = size of blockers(a); reverse lists in ascending id
queue (first in, first out) = arrows with count 0, ascending id
while queue: a = pop; order.append(a)
  for b that a blocks: count[b] -= 1; if count[b]==0: push b
solvable = len(order) == number of arrows
```
Unsolvable means a blocking cycle; report the cycle ids to the level author.

### Alternatives considered
| Method | Verdict |
|---|---|
| DFS or backtracking | Correct but explores equivalent orders; useless here |
| BFS | Same states, more memory |
| Memoization, state hashing, pruning | Only needed if dead ends exist |
| Dependency graph | Chosen; polynomial as in the cost table, explainable |

If a future mechanic adds or moves blockers, this solver is invalid. The validator must also replay `order` through the real `try_exit` rule as an independent check.

## Hint System

1. Collect free arrows from the live board.
2. Score each by how many active arrows list it as a blocker (proposed meaning of "unblocks", C-24).
3. Pick the highest; ties go to the lowest id.
4. Pulse it. If it is off screen, show an edge arrow toward it; the view never moves by itself.

On a valid level a free arrow always exists while any arrow remains (see [proof](RULES_AND_ALGORITHMS.md#algorithm-specification)). If none is found, log an invalid-state error and offer Restart. Hints are free and counted in statistics. A hint never removes an arrow by itself.
