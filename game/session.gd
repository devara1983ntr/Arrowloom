class_name Session
extends RefCounted
## Pure RefCounted session state, gameplay actions, and save/resume logic (Phases 1-2).
## Zero Node access. No Undo (C-01 / T-11 retired).

signal arrow_exited(id: int)
signal arrow_blocked(id: int, blocker: int)
signal hearts_changed(hearts: int)
signal completed(stars: int)
signal failed
signal state_changed(new_state: State)

enum State { LOADING, PLAYING, PAUSED, COMPLETED, FAILED, ERROR }

var state: State = State.LOADING
var level_id: String = ""
var content_hash: String = ""
var is_daily: bool = false
var daily_date: String = ""
var generator_version: int = 1
var rng_seed: int = 0
var board_data: BoardData = null
var board: Board = null
var removed_ids: Array[int] = []
var hearts: int = BoardConfig.INITIAL_HEARTS
var elapsed_ms: int = 0
var hints_used: int = 0
var stars: int = 0
var last_blocked_id: int = -1
var last_blocked_ms: int = -1
var last_blocked_blocker: int = -1


func begin_loading() -> void:
	_transition_to(State.LOADING)


func set_loaded(
	data: BoardData,
	p_level_id: String = "",
	p_content_hash: String = "",
	p_is_daily: bool = false,
	p_daily_date: String = "",
	p_generator_version: int = 1,
	p_rng_seed: int = 0
) -> void:
	if data == null or data.arrows.is_empty():
		set_error()
		return

	var copy: BoardData = data.duplicate_copy()
	var candidate_board: Board = Board.new()
	candidate_board.setup(copy)
	if candidate_board.active_count() == 0:
		set_error()
		return

	board_data = copy
	board = candidate_board
	level_id = p_level_id
	content_hash = (
		p_content_hash
		if not p_content_hash.is_empty()
		else BoardConfig.content_hash(board_data)
	)
	is_daily = p_is_daily
	daily_date = p_daily_date
	generator_version = maxi(1, p_generator_version)
	rng_seed = p_rng_seed
	removed_ids = []
	hearts = BoardConfig.INITIAL_HEARTS
	elapsed_ms = 0
	hints_used = 0
	stars = 0
	_clear_debounce()
	hearts_changed.emit(hearts)
	_transition_to(State.PLAYING)


func set_error() -> void:
	board_data = null
	board = null
	removed_ids = []
	_clear_debounce()
	_transition_to(State.ERROR)


func pause() -> void:
	if state != State.PLAYING:
		return
	_transition_to(State.PAUSED)


func resume() -> void:
	if state != State.PAUSED:
		return
	_transition_to(State.PLAYING)


func tick_elapsed(delta_ms: int) -> void:
	if state != State.PLAYING or delta_ms <= 0:
		return
	elapsed_ms += delta_ms


func tap(id: int, now_ms: int = -1) -> MoveResult:
	if state != State.PLAYING or board == null:
		return MoveResult.not_playing(id)

	var ts: int = now_ms if now_ms >= 0 else Time.get_ticks_msec()
	if last_blocked_ms >= 0:
		var elapsed_since_block: int = ts - last_blocked_ms
		if elapsed_since_block < 0:
			# Clock moved backwards: clear debounce so input can never lock permanently.
			_clear_debounce()
		elif last_blocked_id == id and elapsed_since_block < BoardConfig.BLOCKED_TAP_DEBOUNCE_MS:
			return MoveResult.blocked(id, last_blocked_blocker)

	var res: MoveResult = board.try_exit(id)
	match res.status:
		MoveResult.Status.EXITED:
			removed_ids.append(id)
			_clear_debounce()
			arrow_exited.emit(id)
			if board.active_count() == 0 and state == State.PLAYING:
				stars = clampi(hearts, 1, 3)
				state = State.COMPLETED
				completed.emit(stars)
				state_changed.emit(State.COMPLETED)
		MoveResult.Status.BLOCKED:
			last_blocked_id = id
			last_blocked_ms = ts
			last_blocked_blocker = res.blocker_id
			hearts = maxi(0, hearts - 1)
			arrow_blocked.emit(id, res.blocker_id)
			hearts_changed.emit(hearts)
			if hearts == 0 and state == State.PLAYING:
				state = State.FAILED
				failed.emit()
				state_changed.emit(State.FAILED)
		_:
			pass
	return res


func restart() -> void:
	if board_data == null:
		return
	if state != State.PLAYING and state != State.PAUSED and state != State.FAILED:
		return

	board = Board.new()
	board.setup(board_data)
	removed_ids = []
	hearts = BoardConfig.INITIAL_HEARTS
	elapsed_ms = 0
	hints_used = 0
	stars = 0
	_clear_debounce()
	state = State.PLAYING
	hearts_changed.emit(hearts)
	state_changed.emit(State.PLAYING)


func hint() -> int:
	if state != State.PLAYING or board == null or board.active_count() == 0:
		return -1

	var remaining: PackedInt32Array = board.remaining_ids()
	var free_ids: Array[int] = []
	var blocked_by_count: Dictionary = {}

	for aid: int in remaining:
		var arrow_blockers: PackedInt32Array = board.blockers(aid)
		if arrow_blockers.is_empty():
			free_ids.append(aid)
		else:
			for bid: int in arrow_blockers:
				blocked_by_count[bid] = int(blocked_by_count.get(bid, 0)) + 1

	if free_ids.is_empty():
		return -1

	# remaining_ids() is ascending, so strictly-greater keeps the lowest id on ties (C-24).
	var best_id: int = free_ids[0]
	var best_score: int = int(blocked_by_count.get(best_id, 0))
	for i: int in range(1, free_ids.size()):
		var cand_id: int = free_ids[i]
		var cand_score: int = int(blocked_by_count.get(cand_id, 0))
		if cand_score > best_score:
			best_score = cand_score
			best_id = cand_id

	hints_used += 1
	return best_id


func active_count() -> int:
	return board.active_count() if board != null else 0


func is_arrow_active(id: int) -> bool:
	return board.is_active(id) if board != null else false


func get_remaining_ids() -> PackedInt32Array:
	if board == null:
		return PackedInt32Array()
	return board.remaining_ids()


func get_board() -> Board:
	return board


func _clear_debounce() -> void:
	last_blocked_id = -1
	last_blocked_ms = -1
	last_blocked_blocker = -1


func to_save_dict() -> Dictionary:
	if board_data == null:
		return {}

	if is_daily:
		var arrow_list: Array = []
		for arrow: ArrowData in board_data.arrows:
			var cell_list: Array = []
			for cell: Vector2i in arrow.cells:
				cell_list.append([cell.x, cell.y])
			arrow_list.append({
				"id": arrow.id,
				"cells": cell_list,
			})
		var mask_value: Variant = (
			BoardConfig.mask_to_array(board_data.mask)
			if board_data.has_partial_mask()
			else null
		)
		return {
			"date": daily_date,
			"generator_version": generator_version,
			"seed": rng_seed,
			"columns": board_data.size.x,
			"rows": board_data.size.y,
			"arrows": arrow_list,
			"mask": mask_value,
			"removed": removed_ids.duplicate(),
			"hearts": hearts,
			"elapsed_ms": elapsed_ms,
			"hints": hints_used,
		}

	return {
		"level": level_id,
		"hash": content_hash,
		"removed": removed_ids.duplicate(),
		"hearts": hearts,
		"elapsed_ms": elapsed_ms,
		"hints": hints_used,
	}


func from_save_dict(d: Dictionary, expected_hash: String = "") -> bool:
	if d.is_empty():
		return false
	if d.has("date") or d.has("arrows"):
		return _restore_daily_snapshot(d)
	return _restore_classic_session(d, expected_hash)


func _restore_classic_session(d: Dictionary, expected_hash: String) -> bool:
	var required: Array[String] = ["level", "hash", "removed", "hearts", "elapsed_ms"]
	if board_data == null or board_data.arrows.is_empty() or not _has_required_keys(d, required):
		return false

	var target_hash: String = expected_hash if not expected_hash.is_empty() else content_hash
	var ok_level: bool = (
		d["level"] is String
		and not (d["level"] as String).is_empty()
		and (d["level"] as String).length() <= BoardConfig.MAX_LEVEL_ID_LEN
		and (is_daily or level_id.is_empty() or String(d["level"]) == level_id)
	)
	var ok_hash: bool = (
		not target_hash.is_empty()
		and d["hash"] is String
		and BoardConfig.is_sha256_hex(d["hash"] as String)
		and String(d["hash"]) == target_hash
	)
	var scalars: Variant = _parse_session_scalars(d)
	if not ok_level or not ok_hash or scalars == null:
		return false

	var valid_ids: Dictionary = _collect_arrow_ids(board_data.arrows)
	var parsed_removed: Variant = _parse_removed_ids(d["removed"], valid_ids)
	if parsed_removed == null:
		return false

	var sc: Dictionary = scalars as Dictionary
	var r_ids: Array[int] = parsed_removed as Array[int]
	var restored_board: Board = _build_restored_board(board_data, r_ids)
	board = restored_board
	level_id = d["level"] as String
	content_hash = d["hash"] as String
	is_daily = false
	daily_date = ""
	generator_version = 1
	rng_seed = 0
	removed_ids = r_ids
	hearts = int(sc["hearts"])
	elapsed_ms = int(sc["elapsed_ms"])
	hints_used = int(sc["hints"])
	var next_state: State = _state_for_restored_board(hearts, restored_board.active_count())
	stars = clampi(hearts, 1, 3) if next_state == State.COMPLETED else 0
	_clear_debounce()
	hearts_changed.emit(hearts)
	_transition_to(next_state)
	return true


func _restore_daily_snapshot(d: Dictionary) -> bool:
	var required: Array[String] = [
		"date",
		"generator_version",
		"seed",
		"columns",
		"rows",
		"arrows",
		"removed",
		"hearts",
		"elapsed_ms",
	]
	if not _has_required_keys(d, required):
		return false

	var header: Variant = _parse_daily_header(d)
	var scalars: Variant = _parse_session_scalars(d)
	if header == null or scalars == null:
		return false

	var hd: Dictionary = header as Dictionary
	var cols: int = int(hd["columns"])
	var rows: int = int(hd["rows"])
	var parsed_mask: Variant = _parse_mask(d.get("mask", null), cols, rows)
	if parsed_mask == null:
		return false
	var mask_dict: Dictionary = parsed_mask as Dictionary

	var parsed_arrows: Variant = _parse_arrows(d["arrows"], cols, rows, mask_dict)
	if parsed_arrows == null:
		return false
	var arrows: Array[ArrowData] = parsed_arrows as Array[ArrowData]

	var parsed_removed: Variant = _parse_removed_ids(d["removed"], _collect_arrow_ids(arrows))
	if parsed_removed == null:
		return false

	var restored_data: BoardData = BoardData.new()
	restored_data.size = Vector2i(cols, rows)
	restored_data.arrows = arrows
	restored_data.mask = mask_dict

	var sc: Dictionary = scalars as Dictionary
	var r_ids: Array[int] = parsed_removed as Array[int]
	var restored_board: Board = _build_restored_board(restored_data, r_ids)
	board_data = restored_data
	board = restored_board
	level_id = "daily_%s" % String(hd["date"])
	content_hash = BoardConfig.content_hash(restored_data)
	is_daily = true
	daily_date = String(hd["date"])
	generator_version = int(hd["generator_version"])
	rng_seed = int(hd["seed"])
	removed_ids = r_ids
	hearts = int(sc["hearts"])
	elapsed_ms = int(sc["elapsed_ms"])
	hints_used = int(sc["hints"])
	var next_state: State = _state_for_restored_board(hearts, restored_board.active_count())
	stars = clampi(hearts, 1, 3) if next_state == State.COMPLETED else 0
	_clear_debounce()
	hearts_changed.emit(hearts)
	_transition_to(next_state)
	return true


static func _build_restored_board(data: BoardData, r_ids: Array[int]) -> Board:
	var restored_board: Board = Board.new()
	restored_board.setup(data)
	for rid: int in r_ids:
		restored_board.remove_for_restore(rid)
	return restored_board


static func _state_for_restored_board(h_val: int, remaining_active: int) -> State:
	if h_val == 0:
		return State.FAILED
	if remaining_active == 0:
		return State.COMPLETED
	return State.PLAYING


func _transition_to(new_state: State) -> void:
	if state == new_state:
		return
	state = new_state
	state_changed.emit(new_state)


static func _has_required_keys(d: Dictionary, required: Array[String]) -> bool:
	for key: String in required:
		if not d.has(key):
			return false
	return true


static func _collect_arrow_ids(arrows: Array[ArrowData]) -> Dictionary:
	var ids: Dictionary = {}
	for arrow: ArrowData in arrows:
		if arrow != null and arrow.id >= 0:
			ids[arrow.id] = true
	return ids


static func _parse_session_scalars(d: Dictionary) -> Variant:
	var parsed_hearts: Variant = BoardConfig.parse_exact_int(d["hearts"])
	var parsed_elapsed: Variant = BoardConfig.parse_exact_int(d["elapsed_ms"])
	if parsed_hearts == null or parsed_elapsed == null:
		return null
	var h_val: int = int(parsed_hearts)
	var e_val: int = int(parsed_elapsed)
	if h_val < 0 or h_val > BoardConfig.INITIAL_HEARTS or e_val < 0:
		return null
	var hints_val: int = 0
	if d.has("hints"):
		var parsed_hints: Variant = BoardConfig.parse_exact_int(d["hints"])
		if parsed_hints == null or int(parsed_hints) < 0:
			return null
		hints_val = int(parsed_hints)
	return {"hearts": h_val, "elapsed_ms": e_val, "hints": hints_val}


static func _parse_daily_header(d: Dictionary) -> Variant:
	if not (d["date"] is String) or not BoardConfig.is_valid_iso_date(d["date"] as String):
		return null
	var gen_ver: Variant = BoardConfig.parse_exact_int(d["generator_version"])
	var seed_val: Variant = BoardConfig.parse_exact_int(d["seed"])
	var cols: Variant = BoardConfig.parse_exact_int(d["columns"])
	var rows: Variant = BoardConfig.parse_exact_int(d["rows"])
	if gen_ver == null or seed_val == null or cols == null or rows == null:
		return null
	var valid_ranges: bool = (
		int(gen_ver) >= 1
		and int(seed_val) >= 0
		and int(seed_val) <= 0xFFFFFFFF
		and int(cols) >= BoardConfig.MIN_COLS
		and int(cols) <= BoardConfig.MAX_COLS
		and int(rows) >= BoardConfig.MIN_ROWS
		and int(rows) <= BoardConfig.MAX_ROWS
	)
	if not valid_ranges:
		return null
	return {
		"date": d["date"] as String,
		"generator_version": int(gen_ver),
		"seed": int(seed_val),
		"columns": int(cols),
		"rows": int(rows),
	}


static func _parse_cell_pair(raw: Variant, cols: int, rows: int) -> Variant:
	if not (raw is Array) or (raw as Array).size() != 2:
		return null
	var pair: Array = raw as Array
	var px: Variant = BoardConfig.parse_exact_int(pair[0])
	var py: Variant = BoardConfig.parse_exact_int(pair[1])
	if px == null or py == null:
		return null
	var x: int = int(px)
	var y: int = int(py)
	if x < 0 or x >= cols or y < 0 or y >= rows:
		return null
	return Vector2i(x, y)


static func _parse_mask(raw_mask: Variant, cols: int, rows: int) -> Variant:
	var mask_dict: Dictionary = {}
	if raw_mask == null:
		return mask_dict
	if not (raw_mask is Array) or (raw_mask as Array).is_empty():
		return null
	for entry: Variant in raw_mask as Array:
		var cell: Variant = _parse_cell_pair(entry, cols, rows)
		if cell == null or mask_dict.has(cell as Vector2i):
			return null
		mask_dict[cell as Vector2i] = true
	return mask_dict


static func _parse_single_arrow(
	raw_arrow: Variant,
	arrow_count: int,
	cols: int,
	rows: int,
	mask_dict: Dictionary,
	seen_ids: Dictionary
) -> ArrowData:
	if not (raw_arrow is Dictionary):
		return null
	var ad: Dictionary = raw_arrow as Dictionary
	if not ad.has("id") or not ad.has("cells") or not (ad["cells"] is Array):
		return null
	var parsed_id: Variant = BoardConfig.parse_exact_int(ad["id"])
	var raw_cells: Array = ad["cells"] as Array
	if parsed_id == null or raw_cells.size() < BoardConfig.MIN_ARROW_CELLS:
		return null
	var aid: int = int(parsed_id)
	if aid < 0 or aid >= arrow_count or seen_ids.has(aid):
		return null
	seen_ids[aid] = true
	var cells: Array[Vector2i] = []
	for raw_cell: Variant in raw_cells:
		var cell: Variant = _parse_cell_pair(raw_cell, cols, rows)
		if cell == null or (not mask_dict.is_empty() and not mask_dict.has(cell as Vector2i)):
			return null
		cells.append(cell as Vector2i)
	return ArrowData.new(aid, cells)


static func _parse_arrows(
	raw_arrows: Variant,
	cols: int,
	rows: int,
	mask_dict: Dictionary
) -> Variant:
	if not (raw_arrows is Array):
		return null
	var arr: Array = raw_arrows as Array
	if arr.size() < BoardConfig.MIN_ARROWS or arr.size() > BoardConfig.MAX_ARROWS:
		return null
	var result: Array[ArrowData] = []
	var seen_ids: Dictionary = {}
	for raw_arrow: Variant in arr:
		var arrow: ArrowData = _parse_single_arrow(
			raw_arrow,
			arr.size(),
			cols,
			rows,
			mask_dict,
			seen_ids
		)
		if arrow == null:
			return null
		result.append(arrow)
	return result


static func _parse_removed_ids(raw_removed: Variant, valid_ids: Dictionary) -> Variant:
	if not (raw_removed is Array):
		return null
	var out: Array[int] = []
	var seen: Dictionary = {}
	for item: Variant in raw_removed as Array:
		var parsed_id: Variant = BoardConfig.parse_exact_int(item)
		if parsed_id == null:
			return null
		var aid: int = int(parsed_id)
		if aid < 0 or not valid_ids.has(aid) or seen.has(aid):
			return null
		seen[aid] = true
		out.append(aid)
	return out
