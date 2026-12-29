# Levels and Generation

Status: Proposed unless a line says otherwise.

## Level System

### Format (UTF-8 JSON, one file per collection)
This example is a real valid level.
```json
{"schema":1,"id":"classic_0001","columns":5,"rows":5,"tier":"beginner","arrows":[
 {"id":0,"cells":[[0,1],[1,1],[2,1]]},
 {"id":1,"cells":[[3,0],[3,1],[3,2]]},
 {"id":2,"cells":[[0,3],[0,4],[1,4]]},
 {"id":3,"cells":[[4,3],[3,3],[2,3]]}]}
```
Solution order: `2, 3, 1, 0` (arrow ids). `mask` is optional and lists playable cells for shaped boards.

### Mask rules
| Topic | Rule |
|---|---|
| JSON form | list of `[x,y]`; a writer sorts by y then x; a loader accepts any order |
| Absent | full board |
| Empty list, duplicate or outside the grid | rejected (`E_MASK`, `E_BOUNDS`); empty-list rejection is proposed (C-20) |
| Lists every cell | same play as absent; writers omit it |
| Runtime form | `Dictionary` of `Vector2i` to `true`; absent becomes an empty dictionary, which means full |
| Connectivity | not required (no source asks for it) |
| Arrows | every cell must be in the mask; rays pass through cells outside it |

### Canonical serialization and hashes
Compact JSON (no spaces), UTF-8, integers only, SHA-256 written as 64 lower-case hex digits. Arrows are in id order, cells tail to head, ids omitted.

| Purpose | Input |
|---|---|
| Content hash (saved session) and vector digest | `[columns,rows,arrows]`; with a partial mask `[columns,rows,arrows,mask]` (masked form proposed, C-21) |
| Duplicate key (symmetry) | the smallest string over the 8 rotations and reflections of `[W,H,mask_or_null,arrows]` |

Duplicate key steps: transform every arrow and mask cell, swapping W and H for quarter turns; sort arrows by tail cell (y, then x); sort mask cells the same way or use `null` for a full board; serialize; keep the lexicographically smallest of the 8; hash it. Shifted copies of a pattern are not detected. A Python model gave the same key for all 8 forms of 100 levels.


### Field rules
| Field | Type | Range |
|---|---|---|
| schema | int | 1 |
| id | string | `classic_0001`, unique, never reused |
| columns, rows | int | 4 to 30, 4 to 40 |
| tier | string | beginner, easy, normal, hard, expert, master |
| mask | list of [x,y], optional | all arrow cells must be inside it |
| arrows | list | 1 to 200; id is an int, 0 to n-1, unique; cells 2 or more |

A collection file is `{"schema":1,"collection":"c01","levels":[...]}`. The content hash is stored with a saved session.

### Loading
Parse, check types and ranges, validate, build. A bad level shows an error and never partly loads.

### Tiers
Bounds follow the [measured generator output](LEVEL_SYSTEM.md#level-generation-generator-version-1); tune after playtests.

| Tier | Levels | Placed arrows | Free at start, max | Longest chain, min | Typical grid |
|---|---|---|---|---|---|
| beginner | 1-20 | 3-10 | 60% | 1 | 5x6 to 6x8 |
| easy | 21-60 | 8-18 | 45% | 3 | 8x11 |
| normal | 61-150 | 16-35 | 40% | 6 | 10x14 |
| hard | 151-240 | 30-65 | 38% | 9 | 14x20 |
| expert | 241-280 | 55-90 | 36% | 14 | 18x26 |
| master | 281-300 | 85-115 | 35% | 20 | 24x32 to 30x40 |

The V1 target is 300 validated levels with levels 1-30 hand-tuned; levels 1-3 are the tutorial. Whether 300 is a hard release gate is open (C-10). No level exists yet.

### Progression
Completing n unlocks n+1. Replay keeps the best stars and time. Collections of 20 levels. Time counts only while Playing.

### Production
Generate, filter, human review, phone play, freeze. No levels exist yet.

### Six difficulty metrics
| Metric | Formula | Normalised |
|---|---|---|
| A arrows | count | min(1, A/115) |
| F initially free | free/A | 1 - F |
| D dependency depth | longest chain | min(1, D/40) |
| B bends | direction changes / A | min(1, B/4) |
| R density | occupied cells / playable cells | R |
| S scan effort | mean over solve steps of (remaining+1)/(free now+1) | min(1, (S-1)/9) |

S is the expected number of arrows checked to find a free one when searching at random. It is an estimate, not a measure of human eyes.

`score = 100*(0.20A + 0.20F + 0.25D + 0.10B + 0.10R + 0.15S)` using the normalised values.

The score is not rounded before banding. Proposed bands are half-open: beginner [0,20), easy [20,32), normal [32,45), hard [45,58), expert [58,70), master [70,100].

**These bands do not fit the model output and must not be used for placement (C-13).** Model run, 100 seeds per tier:

| Tier grid | Score median (min-max) | Inside its band | Passes tier table and 50% fill |
|---|---|---|---|
| beginner 5x6 | 32.0 (21.4-37.5) | 0 | 99 |
| easy 8x11 | 36.5 (28.8-43.3) | 6 | 91 |
| normal 10x14 | 38.9 (28.9-52.1) | 92 | 96 |
| hard 14x20 | 44.6 (35.3-56.1) | 47 | 91 |
| expert 18x26 | 52.2 (43.8-62.5) | 12 | 77 |
| master 30x40 | 67.8 (56.7-79.9) | 35 | 51 |

The tier table remains the placement guide. Neither has been playtested.

### Acceptance gates, each recorded separately
Structural validity, solver result, gameplay replay, duplicate check, human play, real-device touch and readability.

## Level Generation (generator version 1)

**Status: Unresolved (C-04). Phase 4 is blocked until you choose.** The text below describes option A, which the golden vectors encode.

| | Option A: placement plus checked orientation pass | Option B: placement only |
|---|---|---|
| What changes | nothing | remove step 2 |
| Vectors | unchanged | new generator 2 and new vectors; keep generator 1 vectors as history |
| Arrows free at the start (model, median of 50 seeds) | 25-31% | 44-54% |
| Construction guarantee | solvability re-checked after each flip | solvable by reverse placement order |
| Cost | up to 3 solves per arrow | none extra |
| Tier table | fits as above | must be re-measured |

Option A may change only the direction of an arrow (its cell list reversed). It never moves, adds or removes cells. Placement is the constrained reverse construction your supplementary prompt asks for; the pass is an extra step and is not equivalent to it.

**Why option A stays solvable:** reversal keeps the same cells, so adjacency, overlap and mask rules still hold. A flip is kept only if the own-ray rule holds and the solver clears the whole board; otherwise the old list is restored. So every kept state is solvable, and the final level is validated once more by the independent validator.

Behaviour was checked with a Python model and a second JavaScript version of the vectors; a GDScript port must reproduce [the test vectors](LEVEL_SYSTEM.md#golden-test-vectors).

### Random numbers
xorshift32, state masked to 32 bits. Seed 0 is replaced by `0x9E3779B9`.
```text
next(): x ^= (x<<13)&MASK; x ^= x>>17; x ^= (x<<5)&MASK; return x
below(n): return next() % n
```

### Step 1: placement
Directions in this order: `(1,0) (0,1) (-1,0) (0,-1)`. The order of random draws is part of the contract.
```text
free = {}; raycells[cell] = {}; fail = 0
while arrows < target and fail < 400:
  empty = empty cell indexes, ascending; stop if fewer than 2
  best = none
  repeat 24 times:
    head = empty[below(len(empty))]; d = DIRS[below(4)]
    ray = cells beyond head along d; if any occupied: continue
    neck = head - d; if outside or occupied: continue
    path = [head, neck]; want = lmin + below(lmax-lmin+1); g = -d
    while len(path) < want:
      opts = DIRS v (in order) where path.last+v is inside, empty, not in path, not in ray
      if opts empty: break
      if g in opts: draw r = below(100); if r >= 35: v = g else v = opts[below(len(opts))]
      else: v = opts[below(len(opts))]
      g = v; append path.last+v
    hit = union of raycells over path
    score = 10*|hit ∩ free| + 2*|hit| + len(path)
    keep the first candidate with the strictly highest score
  if none: fail += 1; continue
  place; add its id to raycells of its ray; free -= hit; free += id
  store path reversed (tail to head)
```
The neck is always `head - d`, so the last segment matches the ray that was checked.

### Step 2: orientation pass (option A)
```text
(best_free, best_depth) = analyse(level)          # current accepted state
repeat at most 3 passes:
  for each arrow in ascending id:
    old = cells; cells = reverse(cells)
    if own ray touches own body: cells = old; continue
    (ok, free, depth) = analyse(level)
    if ok and (free < best_free or (free == best_free and depth > best_depth)):
        best_free = free; best_depth = depth      # baseline moves with each accept
    else: cells = old                             # equal scores are rejected
  stop early if a pass accepted nothing
validate the final level independently
```
Comparing with the first state instead of the latest one changes the output for the mid, daily and capacity vectors, so the moving baseline is part of the contract. Each accept strictly improves (free, then depth), so the score cannot degrade.

Under a mask, cells outside it are excluded from heads, necks and bodies, and rays pass through them. The random draw order is otherwise unchanged. A failed generation returns fewer arrows than requested, possibly none; callers check the count.

### Option A output (model, medians of 20 seeds, from the 1.1 run)

| Grid | Target | Placed | Free at start | Longest chain | Fill |
|---|---|---|---|---|---|
| 5x6 | 4 | 4 | 1 | 3 | 53% |
| 8x11 | 20 | 16 | 4 | 9 | 82% |
| 10x14 | 35 | 21 | 7 | 10 | 79% |
| 14x20 | 70 | 38 | 12 | 14 | 68% |
| 18x26 | 120 | 62 | 20 | 22 | 64% |
| 30x40 | 200 | 109 | 32 | 29 | 53% |

This table used a length range that varies by grid and was not rerun for 1.3; the tier run above was. The target is an upper bound, not a promise. Length range controls capacity. On 30x40 with target 200, 20 seeds gave: lmax 3: 184-200 (median 200); lmax 4: 146-197; lmax 5: 135-178. Select by the **placed** count.

### Shaped boards
Model results for 1.3 (script supplied with the evidence package): 500 seeds on a 14x14 round mask with a central hole were all solvable and inside the mask (18 to 31 arrows); a full mask gave output identical to no mask (20 seeds). This covers a round mask with a hole only. Heart, star and other artistic shapes and disconnected regions are untested.

### Capacity
Keep these apart:
| Claim | State |
|---|---|
| One 200-arrow board | Verified in model (capacity vector) |
| Repeatable generation | 10 of 20 seeds reached 200 at 30x40, lmax 3 (184 to 200, median 199.5) |
| Independent validation | model solver only |
| Godot implementation speed | not verified |
| Android device | not verified |

### Acceptance of a candidate
Independent validator passes, tier bounds in [level system](LEVEL_SYSTEM.md#level-system) match, fill at least 50%, a new [duplicate key](LEVEL_SYSTEM.md#canonical-serialization-and-hashes), then a human review on a phone.

## Golden Test Vectors

Produced by a Python model of these rules (not game code; script and log are in the 1.3 evidence package). The GDScript implementation must match exactly.

### xorshift32, seed 1
`270369, 67634689, 2647435461, 307599695, 2398689233`

### Daily seed
First 8 hex digits of SHA-256 of `arrowloom|daily|g1|YYYY-MM-DD`.

| Date | Hex | Decimal |
|---|---|---|
| 2027-01-01 | 38949e6a | 949263978 |
| 2027-01-02 | ff722a55 | 4285672021 |
| 2027-12-31 | 345cef96 | 878505878 |

### Generator
These vectors assume option A. `lmin` is 2. Hash is SHA-256 of compact JSON `[width,height,arrows]`, each arrow a list of `[x,y]` from tail to head.

| Name | Seed, W, H, target, lmax | Arrows, free, chain | SHA-256 |
|---|---|---|---|
| tiny | 1, 5, 6, 4, 4 | 4, 1, 4 | `df99f84bf13d575380f89d07918dea06e25a79e44ad226a2c15566a6209c15ef` |
| mid | 12345, 8, 11, 20, 6 | 15, 5, 9 | `295db86edc813be43d64319b3cce9f283e04d3d8c5813ac8122542351954778e` |
| daily | 949263978, 10, 14, 35, 7 | 23, 7, 9 | `4e1dc96dd49cb4cb5445e427b6ed9561ed6e9dc3772d1c9e0fa9ee7d884f47bb` |
| capacity | 1, 30, 40, 200, 3 | 200, 62, 36 | `bf08ae380622d8b0c3faa1b8e653a45d075c6101ab93af11e4f0885f00113107` |

The tiny level:
```json
[[[4,5],[3,5],[2,5],[2,4]],[[4,2],[3,2],[2,2],[1,2]],[[0,2],[0,1],[1,1],[2,1]],[[4,1],[4,0],[3,0],[2,0]]]
```
