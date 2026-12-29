class_name Generator
extends RefCounted
## Arrowloom Level Generator v1 (C-04 Option A).
## Bit-exact port of reference model.py:35-85:
##   - Step 1 (place): constrained reverse construction with cumulative fail counter.
##   - Step 2 (harden): up to 3-pass moving-baseline orientation optimizer.
## Zero Node, physics, render, or network access.

const DEFAULT_TURN: int = 35
const DEFAULT_CANDIDATES: int = 24
const DEFAULT_MAX_FAIL: int = 400
const DEFAULT_PASSES: int = 3
const CELL_HOLE: int = -2
const CELL_EMPTY: int = -1


static func place(
	rng_seed: int,
	size: Vector2i,
	target: int,
	lmin: int,
	lmax: int,
	mask: Dictionary = {},
	turn: int = DEFAULT_TURN,
	candidates: int = DEFAULT_CANDIDATES,
	max_fail: int = DEFAULT_MAX_FAIL
) -> BoardData:
	var result: BoardData = BoardData.new()
	if (
		size.x <= 0
		or size.y <= 0
		or target <= 0
		or lmin < BoardConfig.MIN_ARROW_CELLS
		or lmax < lmin
		or candidates <= 0
		or max_fail <= 0
	):
		return result

	var w: int = size.x
	var h: int = size.y
	var total_cells: int = w * h
	result.size = size

	var occ: PackedInt32Array = PackedInt32Array()
	occ.resize(total_cells)
	var playable_count: int = _init_occupancy(occ, size, mask, result)
	if playable_count < BoardConfig.MIN_ARROW_CELLS:
		return result

	var rng: Rng = Rng.new(rng_seed)
	var arrows: Array[ArrowData] = []
	var raycells: Array[PackedInt32Array] = []
	raycells.resize(total_cells)
	for idx: int in range(total_cells):
		raycells[idx] = PackedInt32Array()

	var free_flags: PackedByteArray = PackedByteArray()
	free_flags.resize(target)
	free_flags.fill(0)

	var ray_stamp: PackedInt32Array = PackedInt32Array()
	ray_stamp.resize(total_cells)
	ray_stamp.fill(0)

	var used_stamp: PackedInt32Array = PackedInt32Array()
	used_stamp.resize(total_cells)
	used_stamp.fill(0)

	var hit_stamp: PackedInt32Array = PackedInt32Array()
	hit_stamp.resize(target)
	hit_stamp.fill(0)

	var cand_stamp: int = 0
	var score_stamp: int = 0
	var empty: PackedInt32Array = PackedInt32Array()
	var opts: PackedInt32Array = PackedInt32Array()
	var dirs: Array[Vector2i] = BoardConfig.DIRS
	var length_span: int = lmax - lmin + 1
	var fail: int = 0

	# NOTE: fail is CUMULATIVE across the whole placement run (model.py:40-69).
	while arrows.size() < target and fail < max_fail:
		_collect_empty_cells(occ, empty)
		if empty.size() < BoardConfig.MIN_ARROW_CELLS:
			break

		var best_score: int = -1
		var best_path: PackedInt32Array = PackedInt32Array()
		var best_ray: PackedInt32Array = PackedInt32Array()

		for _c: int in range(candidates):
			var head_idx: int = empty[rng.below(empty.size())]
			var hx: int = head_idx % w
			var hy: int = head_idx / w
			var dir_idx: int = rng.below(4)
			var d: Vector2i = dirs[dir_idx]
			var dx: int = d.x
			var dy: int = d.y

			cand_stamp += 1
			var ray: PackedInt32Array = PackedInt32Array()
			var rx: int = hx + dx
			var ry: int = hy + dy
			var clear: bool = true
			while rx >= 0 and rx < w and ry >= 0 and ry < h:
				var r_idx: int = ry * w + rx
				if occ[r_idx] >= 0:
					clear = false
					break
				ray.append(r_idx)
				ray_stamp[r_idx] = cand_stamp
				rx += dx
				ry += dy
			if not clear:
				continue

			var nx: int = hx - dx
			var ny: int = hy - dy
			if nx < 0 or nx >= w or ny < 0 or ny >= h:
				continue
			var neck_idx: int = ny * w + nx
			if occ[neck_idx] != CELL_EMPTY:
				continue

			var path: PackedInt32Array = PackedInt32Array()
			path.append(head_idx)
			path.append(neck_idx)
			used_stamp[head_idx] = cand_stamp
			used_stamp[neck_idx] = cand_stamp

			# Always draw want even when lmin == lmax (model.py:54).
			var want: int = lmin + rng.below(length_span)
			var g_idx: int = (dir_idx + 2) & 3
			var cx: int = nx
			var cy: int = ny

			while path.size() < want:
				opts.clear()
				var g_in_opts: bool = false
				for oi: int in range(4):
					var od: Vector2i = dirs[oi]
					var tx: int = cx + od.x
					var ty: int = cy + od.y
					if tx < 0 or tx >= w or ty < 0 or ty >= h:
						continue
					var t_idx: int = ty * w + tx
					if (
						occ[t_idx] == CELL_EMPTY
						and used_stamp[t_idx] != cand_stamp
						and ray_stamp[t_idx] != cand_stamp
					):
						opts.append(oi)
						if oi == g_idx:
							g_in_opts = true
				if opts.is_empty():
					break

				var chosen_idx: int = -1
				if g_in_opts and rng.below(100) >= turn:
					chosen_idx = g_idx
				else:
					chosen_idx = opts[rng.below(opts.size())]

				g_idx = chosen_idx
				var chosen_dir: Vector2i = dirs[chosen_idx]
				cx += chosen_dir.x
				cy += chosen_dir.y
				var next_idx: int = cy * w + cx
				path.append(next_idx)
				used_stamp[next_idx] = cand_stamp

			score_stamp += 1
			var hit_count: int = 0
			var hit_free_count: int = 0
			for p_idx: int in path:
				var rc: PackedInt32Array = raycells[p_idx]
				for rid: int in rc:
					if hit_stamp[rid] != score_stamp:
						hit_stamp[rid] = score_stamp
						hit_count += 1
						if free_flags[rid] == 1:
							hit_free_count += 1

			var score: int = 10 * hit_free_count + 2 * hit_count + path.size()
			# Strictly greater: first tie wins (model.py:64).
			if best_score < 0 or score > best_score:
				best_score = score
				best_path = path
				best_ray = ray

		if best_score < 0:
			fail += 1
			continue

		var k: int = arrows.size()
		var arrow_cells: Array[Vector2i] = []
		arrow_cells.resize(best_path.size())
		var last_p: int = best_path.size() - 1
		for pi: int in range(best_path.size()):
			var p_idx: int = best_path[pi]
			occ[p_idx] = k
			var rc_clear: PackedInt32Array = raycells[p_idx]
			for rid: int in rc_clear:
				free_flags[rid] = 0
			# Store tail -> head (model.py:69).
			var rev_idx: int = best_path[last_p - pi]
			arrow_cells[pi] = Vector2i(rev_idx % w, rev_idx / w)

		for r_idx: int in best_ray:
			var rc_add: PackedInt32Array = raycells[r_idx]
			rc_add.append(k)
			raycells[r_idx] = rc_add

		free_flags[k] = 1
		arrows.append(ArrowData.new(k, arrow_cells))

	result.arrows = arrows
	return result


static func harden(
	data: BoardData,
	passes: int = DEFAULT_PASSES,
	baseline: String = "latest"
) -> Dictionary:
	if data == null or data.size.x <= 0 or data.size.y <= 0 or data.arrows.is_empty():
		return {
			"board": BoardData.new(),
			"flipped_ids": PackedInt32Array(),
			"before_free": 0,
			"before_depth": 0,
			"after_free": 0,
			"after_depth": 0,
		}

	var working: BoardData = data.duplicate_copy()
	var initial: Dictionary = Solver.analyse(working)
	var before_free: int = int(initial["free"])
	var before_depth: int = int(initial["depth"])
	if not bool(initial["ok"]):
		return {
			"board": working,
			"flipped_ids": PackedInt32Array(),
			"before_free": before_free,
			"before_depth": before_depth,
			"after_free": before_free,
			"after_depth": before_depth,
		}

	var first_free: int = before_free
	var first_depth: int = before_depth
	var cur_free: int = before_free
	var cur_depth: int = before_depth
	var use_latest: bool = baseline == "latest"

	var ordered: Array[ArrowData] = working.arrows.duplicate()
	ordered.sort_custom(_arrow_id_less)

	var flip_state: Dictionary = {}
	var max_passes: int = maxi(0, passes)
	for _p: int in range(max_passes):
		var changed: bool = false
		for arrow: ArrowData in ordered:
			if arrow == null or arrow.cells.size() < BoardConfig.MIN_ARROW_CELLS:
				continue
			var old_cells: Array[Vector2i] = arrow.cells
			var reversed_arrow: ArrowData = arrow.duplicate_reversed()
			if _has_own_ray(reversed_arrow, working.size):
				continue

			arrow.cells = reversed_arrow.cells
			var next_state: Dictionary = Solver.analyse(working)
			var ref_free: int = cur_free if use_latest else first_free
			var ref_depth: int = cur_depth if use_latest else first_depth
			var next_free: int = int(next_state["free"])
			var next_depth: int = int(next_state["depth"])
			if (
				bool(next_state["ok"])
				and (next_free < ref_free or (next_free == ref_free and next_depth > ref_depth))
			):
				cur_free = next_free
				cur_depth = next_depth
				if flip_state.has(arrow.id):
					flip_state.erase(arrow.id)
				else:
					flip_state[arrow.id] = true
				changed = true
			else:
				arrow.cells = old_cells
		if not changed:
			break

	var flipped_list: Array[int] = []
	for key: Variant in flip_state.keys():
		flipped_list.append(int(key))
	flipped_list.sort()
	var flipped_ids: PackedInt32Array = PackedInt32Array()
	flipped_ids.resize(flipped_list.size())
	for i: int in range(flipped_list.size()):
		flipped_ids[i] = flipped_list[i]

	return {
		"board": working,
		"flipped_ids": flipped_ids,
		"before_free": before_free,
		"before_depth": before_depth,
		"after_free": cur_free,
		"after_depth": cur_depth,
	}


static func generate(
	rng_seed: int,
	size: Vector2i,
	target: int,
	lmin: int,
	lmax: int,
	mask: Dictionary = {},
	turn: int = DEFAULT_TURN,
	candidates: int = DEFAULT_CANDIDATES,
	max_fail: int = DEFAULT_MAX_FAIL,
	passes: int = DEFAULT_PASSES
) -> BoardData:
	var placed: BoardData = place(
		rng_seed, size, target, lmin, lmax, mask, turn, candidates, max_fail
	)
	if placed.arrows.is_empty():
		return placed
	var hardened: Dictionary = harden(placed, passes, "latest")
	return hardened["board"] as BoardData


static func generate_validated(
	rng_seed: int,
	size: Vector2i,
	target: int,
	lmin: int,
	lmax: int,
	mask: Dictionary = {},
	turn: int = DEFAULT_TURN,
	candidates: int = DEFAULT_CANDIDATES,
	max_fail: int = DEFAULT_MAX_FAIL,
	passes: int = DEFAULT_PASSES
) -> Dictionary:
	var board: BoardData = generate(
		rng_seed, size, target, lmin, lmax, mask, turn, candidates, max_fail, passes
	)
	var errors: PackedStringArray = Validator.validate(board)
	var analysis: Dictionary = Solver.analyse(board)
	var replay_ok: bool = false
	if bool(analysis.get("ok", false)):
		replay_ok = Solver.verify_replay(board, analysis["order"] as PackedInt32Array)
	return {
		"board": board,
		"errors": errors,
		"analysis": analysis,
		"replay_ok": replay_ok,
		"valid": errors.is_empty() and bool(analysis.get("ok", false)) and replay_ok,
	}


static func _init_occupancy(
	occ: PackedInt32Array,
	size: Vector2i,
	mask: Dictionary,
	board: BoardData
) -> int:
	var w: int = size.x
	var h: int = size.y
	var total_cells: int = w * h
	if mask.is_empty():
		occ.fill(CELL_EMPTY)
		return total_cells

	occ.fill(CELL_HOLE)
	var valid_mask: Dictionary = {}
	var playable_count: int = 0
	for key: Variant in mask.keys():
		if key is Vector2i and bool(mask[key]):
			var cell: Vector2i = key as Vector2i
			if cell.x >= 0 and cell.x < w and cell.y >= 0 and cell.y < h:
				var idx: int = cell.y * w + cell.x
				if occ[idx] == CELL_HOLE:
					occ[idx] = CELL_EMPTY
					valid_mask[cell] = true
					playable_count += 1
	if playable_count > 0 and playable_count < total_cells:
		board.mask = valid_mask
	return playable_count


static func _collect_empty_cells(occ: PackedInt32Array, empty: PackedInt32Array) -> void:
	empty.clear()
	for idx: int in range(occ.size()):
		if occ[idx] == CELL_EMPTY:
			empty.append(idx)


static func _has_own_ray(arrow: ArrowData, board_size: Vector2i) -> bool:
	var own: Dictionary = {}
	for cell: Vector2i in arrow.cells:
		own[cell] = true
	var ray: Array[Vector2i] = arrow.exit_ray(board_size)
	for ray_cell: Vector2i in ray:
		if own.has(ray_cell):
			return true
	return false


static func _arrow_id_less(a: ArrowData, b: ArrowData) -> bool:
	return a.id < b.id
