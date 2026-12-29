class_name Solver
extends RefCounted
## Pure RefCounted Kahn FIFO topological puzzle solver (Phase 3).
## Matches reference model.py:14-34 semantics strictly:
##   - Blocker dependency graph ordered by first hit along each exit ray.
##   - Out-of-mask cells are transparent to exit rays.
##   - FIFO queue initialized with free arrows in ascending id order.
##   - Longest chain depth relaxed in topological order starting at 1.
##   - Unvisited arrows left after queue exhaustion are reported in cycle_ids.
##   - Independent replay verification through Board.try_exit().
## Zero external engine scene, physics, render, or network access.

const MAX_SOLVER_ARROW_ID: int = 0x7FFFFFFF


## Callers should validate extreme data.size via Validator (MAX_COLS=30, MAX_ROWS=40)
## before calling directly. Keeps w * h safe on valid boards without capping them.
static func analyse(data: BoardData) -> Dictionary:
	if data == null or data.size.x <= 0 or data.size.y <= 0 or data.arrows.is_empty():
		return _empty_result()

	var ordered: Array[ArrowData] = _prepare_ordered_arrows(data)
	if ordered.is_empty():
		return _empty_result()

	var occ: PackedInt32Array = _build_occupancy(ordered, data)
	if occ.is_empty():
		return _empty_result()

	var graph: Dictionary = _build_dependency_graph(ordered, occ, data.size)
	if not bool(graph["valid"]):
		return _empty_result()

	return _run_kahn_fifo(
		ordered,
		graph["blockers"] as Dictionary,
		graph["rem"] as Dictionary,
		graph["rev"] as Dictionary
	)


static func solve(data: BoardData) -> PackedInt32Array:
	var analysis: Dictionary = analyse(data)
	if not bool(analysis["ok"]):
		return PackedInt32Array()
	return analysis["order"] as PackedInt32Array


static func verify_replay(data: BoardData, order: PackedInt32Array) -> bool:
	if data == null or data.size.x <= 0 or data.size.y <= 0 or data.arrows.is_empty():
		return false

	var valid_ids: Dictionary = _collect_unique_valid_ids(data.arrows)
	if valid_ids.is_empty() or order.size() != valid_ids.size():
		return false

	var board: Board = Board.new()
	board.setup(data)
	if board.active_count() != valid_ids.size() or board.has_any_overlap():
		return false

	var seen: Dictionary = {}
	for aid: int in order:
		if not valid_ids.has(aid) or seen.has(aid):
			return false
		seen[aid] = true
		var move_res: MoveResult = board.try_exit(aid)
		if move_res.status != MoveResult.Status.EXITED:
			return false

	return board.active_count() == 0


static func _collect_unique_valid_ids(arrows: Array[ArrowData]) -> Dictionary:
	var valid_ids: Dictionary = {}
	for arrow: ArrowData in arrows:
		if (
			arrow == null
			or arrow.id < 0
			or arrow.id > MAX_SOLVER_ARROW_ID
			or valid_ids.has(arrow.id)
		):
			return {}
		valid_ids[arrow.id] = true
	return valid_ids


static func _empty_result() -> Dictionary:
	return {
		"ok": false,
		"free": 0,
		"depth": 0,
		"order": PackedInt32Array(),
		"blockers": {},
		"cycle_ids": PackedInt32Array(),
	}


static func _prepare_ordered_arrows(data: BoardData) -> Array[ArrowData]:
	var ordered: Array[ArrowData] = []
	var seen_ids: Dictionary = {}
	for arrow: ArrowData in data.arrows:
		if (
			arrow == null
			or arrow.id < 0
			or arrow.id > MAX_SOLVER_ARROW_ID
			or seen_ids.has(arrow.id)
		):
			return []
		if arrow.cells.size() < BoardConfig.MIN_ARROW_CELLS:
			return []
		if arrow.direction() == Vector2i.ZERO:
			return []
		seen_ids[arrow.id] = true
		ordered.append(arrow)
	ordered.sort_custom(_arrow_id_less)
	return ordered


static func _build_occupancy(ordered: Array[ArrowData], data: BoardData) -> PackedInt32Array:
	var w: int = data.size.x
	var h: int = data.size.y
	var occ: PackedInt32Array = PackedInt32Array()
	occ.resize(w * h)
	occ.fill(Board.CELL_EMPTY)

	for arrow: ArrowData in ordered:
		var aid: int = arrow.id
		for cell: Vector2i in arrow.cells:
			if not data.in_bounds(cell):
				return PackedInt32Array()
			var idx: int = cell.y * w + cell.x
			# Reject both inter-arrow overlap and intra-arrow repeated cells.
			if occ[idx] != Board.CELL_EMPTY:
				return PackedInt32Array()
			occ[idx] = aid
	return occ


static func _build_dependency_graph(
	ordered: Array[ArrowData],
	occ: PackedInt32Array,
	board_size: Vector2i
) -> Dictionary:
	var w: int = board_size.x
	var bl: Dictionary = {}
	var rem: Dictionary = {}
	var rev: Dictionary = {}
	for arrow: ArrowData in ordered:
		var init_list: Array[int] = []
		rev[arrow.id] = init_list

	for arrow: ArrowData in ordered:
		var aid: int = arrow.id
		var seen: Dictionary = {}
		var b_list: PackedInt32Array = PackedInt32Array()
		var ray: Array[Vector2i] = arrow.exit_ray(board_size)
		for cell: Vector2i in ray:
			var owner: int = occ[cell.y * w + cell.x]
			if owner == aid:
				return {"valid": false}
			if owner >= 0 and not seen.has(owner):
				seen[owner] = true
				b_list.append(owner)
				(rev[owner] as Array[int]).append(aid)
		bl[aid] = b_list
		rem[aid] = b_list.size()

	return {
		"valid": true,
		"blockers": bl,
		"rem": rem,
		"rev": rev,
	}


static func _run_kahn_fifo(
	ordered: Array[ArrowData],
	bl: Dictionary,
	rem: Dictionary,
	rev: Dictionary
) -> Dictionary:
	var queue: Array[int] = []
	var depth_map: Dictionary = {}
	for arrow: ArrowData in ordered:
		var aid: int = arrow.id
		depth_map[aid] = 1
		if int(rem[aid]) == 0:
			queue.append(aid)

	var free_count: int = queue.size()
	var visited: Dictionary = {}
	var head_idx: int = 0
	while head_idx < queue.size():
		var blocker_id: int = queue[head_idx]
		head_idx += 1
		visited[blocker_id] = true
		var next_depth: int = int(depth_map[blocker_id]) + 1
		var dependents: Array[int] = rev[blocker_id] as Array[int]
		for dep_id: int in dependents:
			var next_rem: int = int(rem[dep_id]) - 1
			rem[dep_id] = next_rem
			if next_depth > int(depth_map[dep_id]):
				depth_map[dep_id] = next_depth
			if next_rem == 0:
				queue.append(dep_id)

	var max_depth: int = 1
	for arrow: ArrowData in ordered:
		var d: int = int(depth_map[arrow.id])
		if d > max_depth:
			max_depth = d

	var order_packed: PackedInt32Array = _pack_ints(queue)
	var cycle_ids: PackedInt32Array = PackedInt32Array()
	if queue.size() < ordered.size():
		for arrow: ArrowData in ordered:
			if not visited.has(arrow.id):
				cycle_ids.append(arrow.id)

	return {
		"ok": queue.size() == ordered.size(),
		"free": free_count,
		"depth": max_depth,
		"order": order_packed,
		"blockers": bl,
		"cycle_ids": cycle_ids,
	}


static func _pack_ints(values: Array[int]) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(values.size())
	for i: int in range(values.size()):
		out[i] = values[i]
	return out


static func _arrow_id_less(a: ArrowData, b: ArrowData) -> bool:
	return a.id < b.id
