class_name TestCoreArch
extends RefCounted
## Real Phase 1 core architecture & save persistence checks.
## Exercises production core/, game/session.gd, and services/save_service.gd
## directly with zero mocks and isolated temp save paths.

const SAVE_SERVICE_SCRIPT: GDScript = preload("res://services/save_service.gd")

## Reference hashes verified independently by Stage 0A audit (LEVEL_SYSTEM.md:10-14).
const CLASSIC_0001_CONTENT_HASH: String = (
	"1be1f9f9c4d6c9e87ffe7d653f8bfe140dcc9553bfba06d56ee9111bb5ce1b40"
)
const CLASSIC_0001_SHAPE_KEY: String = (
	"cda87e3e04c5363b361508c3a607dd48364a5d264199d5d3e73e5f2f27a73f1d"
)


static func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	results.append(_test_arrow_data_geometry_and_immutability())
	results.append(_test_board_data_masks_and_serialization())
	results.append(_test_board_config_json_and_classic_0001_hashes())
	results.append(_test_board_config_shape_key_d4_invariance())
	results.append(_test_board_config_content_hash_mask_distinction())
	results.append(_test_move_result_statuses_and_factories())
	results.append(_test_session_state_machine_and_elapsed())
	results.append(_test_session_save_restore_classic_and_daily())
	results.append(_test_session_save_validation_rejects_bad_data())
	results.append(_test_save_service_autoload_and_round_trip_t17())
	results.append(_test_save_service_atomic_backup_preserved_t35())
	results.append(_test_save_service_both_corrupt_quarantine_reset_t18())
	results.append(_test_save_service_newer_schema_untouched_t19())
	results.append(_test_save_service_oversized_and_invalid_fields())
	results.append(_test_save_service_separate_sessions_t34())
	results.append(_test_session_omitted_hash_and_daily_to_classic_reset())
	results.append(_test_board_data_false_and_oob_mask_consistency())
	results.append(_test_compact_json_large_string_and_non_string_keys())
	results.append(_test_save_service_hardening_regressions())
	return results


static func _make_result(test_name: String, passed: bool, message: String) -> Dictionary:
	return {
		"suite": "TestCoreArch",
		"name": test_name,
		"passed": passed,
		"message": message,
		"is_deliberate_fail": false,
	}


static func _classic_0001_dict() -> Dictionary:
	return {
		"schema": 1,
		"id": "classic_0001",
		"columns": 5,
		"rows": 5,
		"tier": "beginner",
		"arrows": [
			{"id": 0, "cells": [[0, 1], [1, 1], [2, 1]]},
			{"id": 1, "cells": [[3, 0], [3, 1], [3, 2]]},
			{"id": 2, "cells": [[0, 3], [0, 4], [1, 4]]},
			{"id": 3, "cells": [[4, 3], [3, 3], [2, 3]]},
		],
	}


static func _make_masked_board() -> BoardData:
	var board: BoardData = BoardData.new()
	board.size = Vector2i(6, 5)
	var mask: Dictionary = {}
	for y: int in range(5):
		for x: int in range(6):
			# Cut out two corner cells and one interior hole (2, 2).
			if (x == 0 and y == 0) or (x == 5 and y == 4) or (x == 2 and y == 2):
				continue
			mask[Vector2i(x, y)] = true
	board.mask = mask
	board.arrows.append(ArrowData.new(0, [Vector2i(1, 1), Vector2i(1, 2), Vector2i(1, 3)]))
	board.arrows.append(ArrowData.new(1, [Vector2i(3, 1), Vector2i(4, 1), Vector2i(4, 2)]))
	board.arrows.append(ArrowData.new(2, [Vector2i(2, 3), Vector2i(3, 3)]))
	return board


static func _transform_board(data: BoardData, t: int) -> BoardData:
	var w: int = data.size.x
	var h: int = data.size.y
	var out: BoardData = BoardData.new()
	out.size = Vector2i(w, h) if t < 4 else Vector2i(h, w)
	for arrow: ArrowData in data.arrows:
		var t_cells: Array[Vector2i] = []
		for cell: Vector2i in arrow.cells:
			t_cells.append(_apply_d4(cell, w, h, t))
		out.arrows.append(ArrowData.new(arrow.id, t_cells))
	if not data.mask.is_empty():
		for key: Variant in data.mask.keys():
			if key is Vector2i and bool(data.mask[key]):
				out.mask[_apply_d4(key as Vector2i, w, h, t)] = true
	return out


static func _apply_d4(c: Vector2i, w: int, h: int, t: int) -> Vector2i:
	var out: Vector2i = c
	match t:
		0:
			out = Vector2i(c.x, c.y)
		1:
			out = Vector2i(w - 1 - c.x, c.y)
		2:
			out = Vector2i(c.x, h - 1 - c.y)
		3:
			out = Vector2i(w - 1 - c.x, h - 1 - c.y)
		4:
			out = Vector2i(c.y, c.x)
		5:
			out = Vector2i(h - 1 - c.y, c.x)
		6:
			out = Vector2i(c.y, w - 1 - c.x)
		7:
			out = Vector2i(h - 1 - c.y, w - 1 - c.x)
	return out


static func _test_arrow_data_geometry_and_immutability() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()

	var empty_arrow: ArrowData = ArrowData.new(0, [])
	if empty_arrow.head() != Vector2i(-1, -1) or empty_arrow.tail() != Vector2i(-1, -1):
		issues.append("empty arrow head/tail should be (-1,-1)")
	if empty_arrow.direction() != Vector2i.ZERO or not empty_arrow.exit_ray(Vector2i(5, 5)).is_empty():
		issues.append("empty arrow dir/ray must be ZERO/empty")

	var single_arrow: ArrowData = ArrowData.new(1, [Vector2i(2, 2)])
	if (
		single_arrow.direction() != Vector2i.ZERO
		or not single_arrow.exit_ray(Vector2i(5, 5)).is_empty()
	):
		issues.append("single-cell arrow dir/ray must be ZERO/empty")

	var bsize: Vector2i = Vector2i(5, 5)
	var right_a: ArrowData = ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)])
	if right_a.tail() != Vector2i(0, 1) or right_a.head() != Vector2i(2, 1):
		issues.append("right arrow tail/head mismatch")
	if right_a.direction() != Vector2i(1, 0):
		issues.append("right arrow dir mismatch")
	if right_a.exit_ray(bsize) != [Vector2i(3, 1), Vector2i(4, 1)]:
		issues.append("right exit_ray mismatch")

	var down_a: ArrowData = ArrowData.new(1, [Vector2i(3, 0), Vector2i(3, 1), Vector2i(3, 2)])
	if down_a.exit_ray(bsize) != [Vector2i(3, 3), Vector2i(3, 4)]:
		issues.append("down exit_ray mismatch")

	var left_a: ArrowData = ArrowData.new(2, [Vector2i(4, 3), Vector2i(3, 3), Vector2i(2, 3)])
	if left_a.exit_ray(bsize) != [Vector2i(1, 3), Vector2i(0, 3)]:
		issues.append("left exit_ray mismatch")

	var up_a: ArrowData = ArrowData.new(3, [Vector2i(1, 4), Vector2i(1, 3), Vector2i(1, 2)])
	if up_a.exit_ray(bsize) != [Vector2i(1, 1), Vector2i(1, 0)]:
		issues.append("up exit_ray mismatch")

	var rev: ArrowData = right_a.duplicate_reversed()
	if rev.id != right_a.id:
		issues.append("duplicate_reversed must preserve id")
	if rev.cells != [Vector2i(2, 1), Vector2i(1, 1), Vector2i(0, 1)]:
		issues.append("duplicate_reversed cell order mismatch")
	if right_a.cells != [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]:
		issues.append("duplicate_reversed mutated original")

	var copy: ArrowData = right_a.duplicate_copy()
	copy.cells[0] = Vector2i(9, 9)
	if right_a.cells[0] != Vector2i(0, 1):
		issues.append("duplicate_copy shares cell array reference")

	if issues.is_empty():
		var m: String = "ArrowData handles 4 directions, rays, <2 cell guards, and immutable copies"
		return _make_result("arrow_data_geometry_and_immutability", true, m)
	return _make_result("arrow_data_geometry_and_immutability", false, "; ".join(issues))


static func _test_board_data_masks_and_serialization() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var full: BoardData = BoardData.from_dict(_classic_0001_dict())
	if full.size != Vector2i(5, 5) or full.arrows.size() != 4:
		issues.append("classic_0001 dimensions or arrow count mismatch")
	if not full.mask.is_empty() or full.has_partial_mask():
		issues.append("absent mask should be empty and non-partial")
	if full.playable_cell_count() != 25 or not full.is_playable(Vector2i(0, 0)):
		issues.append("empty mask should make all 25 cells playable")
	if full.is_playable(Vector2i(-1, 0)) or full.is_playable(Vector2i(5, 0)):
		issues.append("out-of-bounds cell reported playable")
	var full_dict: Dictionary = full.to_dict("classic_0001", "beginner")
	if full_dict.has("mask"):
		issues.append("to_dict must omit mask when empty")
	var explicit_full: BoardData = full.duplicate_copy()
	for y: int in range(5):
		for x: int in range(5):
			explicit_full.mask[Vector2i(x, y)] = true
	if explicit_full.has_partial_mask():
		issues.append("full explicit mask should not be partial")
	if explicit_full.to_dict().has("mask"):
		issues.append("to_dict must omit mask when every cell is listed")
	if explicit_full.playable_cell_count() != 25:
		issues.append("explicit full mask playable count mismatch")
	var masked: BoardData = _make_masked_board()
	if not masked.has_partial_mask() or masked.playable_cell_count() != 27:
		issues.append("partial mask playable count mismatch")
	if masked.is_playable(Vector2i(2, 2)) or masked.is_playable(Vector2i(0, 0)):
		issues.append("hole cell reported playable")
	var sorted_cells: Array[Vector2i] = masked.sorted_mask_cells()
	if sorted_cells[0] != Vector2i(1, 0) or sorted_cells[sorted_cells.size() - 1] != Vector2i(4, 4):
		issues.append("sorted_mask_cells order mismatch")
	var masked_dict: Dictionary = masked.to_dict("masked_0001", "easy")
	if not masked_dict.has("mask"):
		issues.append("to_dict must include mask when partial")
	var round_tripped: BoardData = BoardData.from_dict(masked_dict)
	if not round_tripped.has_partial_mask() or round_tripped.playable_cell_count() != 27:
		issues.append("partial mask round-trip mismatch")
	var ray_through_hole: Array[Vector2i] = ArrowData.new(
		9, [Vector2i(0, 2), Vector2i(1, 2)]
	).exit_ray(masked.size)
	if not ray_through_hole.has(Vector2i(2, 2)) or not ray_through_hole.has(Vector2i(5, 2)):
		issues.append("exit_ray must continue through mask holes")
	if issues.is_empty():
		var m: String = "BoardData handles bounds, empty/full/partial masks, sorting, and round-trip"
		return _make_result("board_data_masks_and_serialization", true, m)
	return _make_result("board_data_masks_and_serialization", false, "; ".join(issues))


static func _test_board_config_json_and_classic_0001_hashes() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var compact: String = BoardConfig.compact_json(
		{"b": [1, 2.0, null, true, false], "a": "x\"y"}
	)
	if compact != "{\"a\":\"x\\\"y\",\"b\":[1,2,null,true,false]}":
		issues.append("compact_json mismatch: %s" % compact)
	if BoardConfig.compact_json(4285672021.0) != "4285672021":
		issues.append("compact_json failed integer formatting for 4285672021.0")
	var abc_sha: String = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
	if BoardConfig.sha256_hex("abc") != abc_sha:
		issues.append("sha256_hex('abc') mismatch")
	var classic: BoardData = BoardData.from_dict(_classic_0001_dict())
	var chash: String = BoardConfig.content_hash(classic)
	var vhash: String = BoardConfig.vector_digest(classic)
	var skey: String = BoardConfig.shape_key(classic)
	if chash != CLASSIC_0001_CONTENT_HASH:
		issues.append("classic_0001 content_hash mismatch: %s" % chash)
	if vhash != CLASSIC_0001_CONTENT_HASH:
		issues.append("classic_0001 vector_digest mismatch: %s" % vhash)
	if skey != CLASSIC_0001_SHAPE_KEY:
		issues.append("classic_0001 shape_key mismatch: %s" % skey)
	var shuffled: BoardData = classic.duplicate_copy()
	shuffled.arrows.reverse()
	if BoardConfig.content_hash(shuffled) != CLASSIC_0001_CONTENT_HASH:
		issues.append("content_hash must order arrows by ascending id")
	if issues.is_empty():
		var m: String = "compact_json, sha256_hex, and classic_0001 content_hash/shape_key verified"
		return _make_result("board_config_json_and_classic_0001_hashes", true, m)
	return _make_result("board_config_json_and_classic_0001_hashes", false, "; ".join(issues))


static func _test_board_config_shape_key_d4_invariance() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = BoardData.from_dict(_classic_0001_dict())
	var base_key: String = BoardConfig.shape_key(classic)
	for t: int in range(8):
		var transformed: BoardData = _transform_board(classic, t)
		var tk: String = BoardConfig.shape_key(transformed)
		if tk != base_key:
			issues.append("unmasked shape_key mismatch at D4 transform %d: %s" % [t, tk])
	var masked: BoardData = _make_masked_board()
	var masked_base_key: String = BoardConfig.shape_key(masked)
	for t: int in range(8):
		var transformed_m: BoardData = _transform_board(masked, t)
		var tkm: String = BoardConfig.shape_key(transformed_m)
		if tkm != masked_base_key:
			issues.append("masked shape_key mismatch at D4 transform %d: %s" % [t, tkm])
	if base_key == masked_base_key:
		issues.append("distinct boards produced identical shape_key")
	var explicit_full: BoardData = classic.duplicate_copy()
	for y: int in range(classic.size.y):
		for x: int in range(classic.size.x):
			explicit_full.mask[Vector2i(x, y)] = true
	if BoardConfig.shape_key(explicit_full) != base_key:
		issues.append("explicit full mask shape_key must match no-mask shape_key")
	if issues.is_empty():
		var m: String = "shape_key invariant across all 8 D4 symmetries (unmasked and masked boards)"
		return _make_result("board_config_shape_key_d4_invariance", true, m)
	return _make_result("board_config_shape_key_d4_invariance", false, "; ".join(issues))


static func _test_board_config_content_hash_mask_distinction() -> Dictionary:
	var masked: BoardData = _make_masked_board()
	var unmasked: BoardData = masked.duplicate_copy()
	unmasked.mask = {}
	var full_explicit: BoardData = unmasked.duplicate_copy()
	for y: int in range(unmasked.size.y):
		for x: int in range(unmasked.size.x):
			full_explicit.mask[Vector2i(x, y)] = true
	var hash_masked: String = BoardConfig.content_hash(masked)
	var hash_unmasked: String = BoardConfig.content_hash(unmasked)
	var hash_full: String = BoardConfig.content_hash(full_explicit)
	var vec_masked: String = BoardConfig.vector_digest(masked)
	var vec_unmasked: String = BoardConfig.vector_digest(unmasked)
	var ok: bool = (
		hash_masked != hash_unmasked and hash_unmasked == hash_full and vec_masked == vec_unmasked
	)
	if ok:
		var m: String = "content_hash distinguishes partial mask (C-21); full=absent; vec matches"
		return _make_result("board_config_content_hash_mask_distinction", true, m)
	return _make_result(
		"board_config_content_hash_mask_distinction", false,
		"masked=%s unmasked=%s full=%s vec_m=%s vec_u=%s" % [
			hash_masked, hash_unmasked, hash_full, vec_masked, vec_unmasked,
		]
	)


static func _test_move_result_statuses_and_factories() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var r_exited: MoveResult = MoveResult.exited(2)
	var r_blocked: MoveResult = MoveResult.blocked(0, 3)
	var r_inactive: MoveResult = MoveResult.inactive(1)
	var r_unknown: MoveResult = MoveResult.unknown_id(99)
	var r_not_playing: MoveResult = MoveResult.not_playing(4)

	if r_exited.status != MoveResult.Status.EXITED or r_exited.blocker_id != -1:
		issues.append("exited factory mismatch")
	if r_blocked.status != MoveResult.Status.BLOCKED or r_blocked.blocker_id != 3:
		issues.append("blocked factory mismatch")
	if r_inactive.status != MoveResult.Status.INACTIVE or r_inactive.blocker_id != -1:
		issues.append("inactive factory mismatch")
	if r_unknown.status != MoveResult.Status.UNKNOWN_ID or r_unknown.arrow_id != 99:
		issues.append("unknown_id factory mismatch")
	if r_not_playing.status != MoveResult.Status.NOT_PLAYING or r_not_playing.blocker_id != -1:
		issues.append("not_playing factory mismatch")
	var direct_exited: MoveResult = MoveResult.new(MoveResult.Status.EXITED, 0, 5)
	if direct_exited.blocker_id != -1:
		issues.append("blocker_id must stay -1 when status != BLOCKED")
	if r_blocked.status_name() != "BLOCKED" or r_not_playing.status_name() != "NOT_PLAYING":
		issues.append("status_name mismatch")

	if issues.is_empty():
		return _make_result(
			"move_result_statuses_and_factories",
			true,
			"MoveResult enum statuses, default blocker_id=-1, and factories verified"
		)
	return _make_result("move_result_statuses_and_factories", false, "; ".join(issues))


static func _test_session_state_machine_and_elapsed() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var s: Session = Session.new()
	var state_events: Array[int] = []
	s.state_changed.connect(func(new_state: Session.State) -> void: state_events.append(new_state))

	if s.state != Session.State.LOADING:
		issues.append("initial state must be LOADING")
	s.pause()
	if s.state != Session.State.LOADING:
		issues.append("pause from LOADING must be ignored")
	s.tick_elapsed(500)
	if s.elapsed_ms != 0:
		issues.append("elapsed_ms must not tick in LOADING")

	var classic: BoardData = BoardData.from_dict(_classic_0001_dict())
	s.set_loaded(classic, "classic_0001")
	if s.state != Session.State.PLAYING or s.hearts != BoardConfig.INITIAL_HEARTS:
		issues.append("set_loaded must transition to PLAYING with initial hearts")
	if s.content_hash != CLASSIC_0001_CONTENT_HASH:
		issues.append("set_loaded should compute canonical content_hash when omitted")

	s.tick_elapsed(1200)
	s.tick_elapsed(-50)
	if s.elapsed_ms != 1200:
		issues.append("tick_elapsed should accumulate positive deltas only while PLAYING")

	var events_before_pause: int = state_events.size()
	s.pause()
	s.pause()
	if s.state != Session.State.PAUSED or state_events.size() != events_before_pause + 1:
		issues.append("pause while PAUSED must be ignored (no duplicate signal)")
	s.tick_elapsed(900)
	if s.elapsed_ms != 1200:
		issues.append("elapsed_ms must not tick while PAUSED")

	s.resume()
	s.resume()
	if s.state != Session.State.PLAYING or state_events.size() != events_before_pause + 2:
		issues.append("resume must transition PAUSED -> PLAYING once")
	s.tick_elapsed(300)
	if s.elapsed_ms != 1500:
		issues.append("elapsed_ms should resume ticking in PLAYING")

	s.set_loaded(null, "bad")
	if s.state != Session.State.ERROR or s.board_data != null:
		issues.append("set_loaded(null) must transition to ERROR")
	s.pause()
	s.resume()
	if s.state != Session.State.ERROR:
		issues.append("pause/resume must be ignored in ERROR state")

	if issues.is_empty():
		return _make_result(
			"session_state_machine_and_elapsed",
			true,
			"Session transitions, pause-while-paused guard, tick_elapsed, and ERROR state verified"
		)
	return _make_result("session_state_machine_and_elapsed", false, "; ".join(issues))


static func _test_session_save_restore_classic_and_daily() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = BoardData.from_dict(_classic_0001_dict())

	var s_classic: Session = Session.new()
	s_classic.set_loaded(classic, "classic_0001")
	s_classic.removed_ids = [2, 3]
	s_classic.hearts = 2
	s_classic.tick_elapsed(4500)
	s_classic.hints_used = 1
	var saved_classic: Dictionary = s_classic.to_save_dict()

	var r_ok: Session = Session.new()
	r_ok.set_loaded(classic, "classic_0001")
	if not r_ok.from_save_dict(saved_classic, CLASSIC_0001_CONTENT_HASH):
		issues.append("classic restore failed on matching hash")
	if r_ok.removed_ids != [2, 3] or r_ok.hearts != 2 or r_ok.elapsed_ms != 4500:
		issues.append("classic restored fields mismatch")

	# Mismatched expected_hash must discard classic save without mutating existing session.
	var r_mismatch: Session = Session.new()
	r_mismatch.set_loaded(classic, "classic_0001")
	if r_mismatch.from_save_dict(saved_classic, "0".repeat(64)):
		issues.append("classic restore must reject mismatched expected_hash")
	if not r_mismatch.removed_ids.is_empty() or r_mismatch.hearts != 3:
		issues.append("rejected classic restore mutated session state")

	# Daily snapshot with partial mask must restore full board + mask (C-22).
	var masked: BoardData = _make_masked_board()
	var s_daily: Session = Session.new()
	s_daily.set_loaded(masked, "daily_2027-01-02", "", true, "2027-01-02", 1, 4285672021)
	s_daily.removed_ids = [2]
	s_daily.hearts = 1
	s_daily.tick_elapsed(7200)
	var saved_daily: Dictionary = s_daily.to_save_dict()
	if not saved_daily.has("mask") or not (saved_daily["mask"] is Array):
		issues.append("daily to_save_dict must include mask array when partial (C-22)")

	# Simulate JSON parse round-trip (ints become floats in Godot JSON parser).
	var parsed_daily: Dictionary = JSON.parse_string(
		BoardConfig.compact_json(saved_daily)
	) as Dictionary
	var r_daily: Session = Session.new()
	if not r_daily.from_save_dict(parsed_daily, "different_hash_ignored_for_daily"):
		issues.append("daily snapshot restore failed after JSON round-trip")
	if (
		not r_daily.is_daily
		or r_daily.daily_date != "2027-01-02"
		or r_daily.rng_seed != 4285672021
		or r_daily.removed_ids != [2]
		or r_daily.hearts != 1
		or r_daily.elapsed_ms != 7200
		or r_daily.board_data == null
		or not r_daily.board_data.has_partial_mask()
		or r_daily.board_data.playable_cell_count() != 27
	):
		issues.append("daily snapshot restored state/mask mismatch")

	if issues.is_empty():
		var m: String = "Classic hash-checked restore and daily masked snapshot restore (C-22) verified"
		return _make_result("session_save_restore_classic_and_daily", true, m)
	return _make_result("session_save_restore_classic_and_daily", false, "; ".join(issues))


static func _test_session_save_validation_rejects_bad_data() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = BoardData.from_dict(_classic_0001_dict())
	var s: Session = Session.new()
	s.set_loaded(classic, "classic_0001")
	var h: String = CLASSIC_0001_CONTENT_HASH
	var bad_cases: Array[Dictionary] = [
		{"level": "classic_0001", "hash": h, "removed": [], "hearts": -1, "elapsed_ms": 0},
		{"level": "classic_0001", "hash": h, "removed": [], "hearts": 4, "elapsed_ms": 0},
		{"level": "classic_0001", "hash": h, "removed": [], "hearts": 3, "elapsed_ms": -10},
		{"level": "classic_0001", "hash": h, "removed": [99], "hearts": 3, "elapsed_ms": 0},
		{"level": "classic_0001", "hash": h, "removed": [1, 1], "hearts": 3, "elapsed_ms": 0},
		{
			"date": "2027-01-01", "generator_version": 1, "seed": 1, "columns": 5, "rows": 5,
			"arrows": [{"id": 0, "cells": [[0, 1], [1, 1]]}],
			"mask": [], "removed": [], "hearts": 3, "elapsed_ms": 0,
		},
	]
	for i: int in range(bad_cases.size()):
		if s.from_save_dict(bad_cases[i], CLASSIC_0001_CONTENT_HASH):
			issues.append("bad case %d was accepted" % i)
	if s.hearts != 3 or s.elapsed_ms != 0 or not s.removed_ids.is_empty():
		issues.append("rejected save payloads mutated Session state")
	if issues.is_empty():
		var m: String = "Session.from_save_dict rejects negative hearts/elapsed, dup/bad ids, [] mask"
		return _make_result("session_save_validation_rejects_bad_data", true, m)
	return _make_result("session_save_validation_rejects_bad_data", false, "; ".join(issues))


static func _make_temp_save_path(tag: String) -> String:
	return "user://test_p1_%s_%d.json" % [tag, Time.get_ticks_usec()]


static func _cleanup_save_artifacts(base_path: String) -> void:
	var global_base: String = ProjectSettings.globalize_path(base_path)
	var parent_dir: String = global_base.get_base_dir()
	var prefix: String = global_base.get_file()
	var dir: DirAccess = DirAccess.open(parent_dir)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if not dir.current_is_dir() and entry.begins_with(prefix):
			DirAccess.remove_absolute(parent_dir.path_join(entry))
		entry = dir.get_next()
	dir.list_dir_end()


static func _test_save_service_autoload_and_round_trip_t17() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var autoload_val: String = String(ProjectSettings.get_setting("autoload/SaveService", ""))
	if autoload_val != "*res://services/save_service.gd":
		issues.append("autoload/SaveService unexpected: %s" % autoload_val)
	var path: String = _make_temp_save_path("t17")
	var data: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	data["unlocked"] = 4
	data["tutorial_done"] = true
	(data["levels"] as Dictionary)["classic_0001"] = {
		"stars": 3, "best_ms": 8200, "attempts": 1, "completions": 1, "hints": 0,
	}
	(data["daily"] as Dictionary)["completed"] = ["2027-01-01"]
	(data["stats"] as Dictionary)["removed"] = 42
	var write_err: Error = SAVE_SERVICE_SCRIPT.call("write_save_to_path", path, data) as Error
	if write_err != OK:
		issues.append("write_save_to_path failed: %d" % write_err)
	var loaded_res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", path) as Dictionary
	var loaded: Dictionary = loaded_res["data"] as Dictionary
	if String(loaded_res["notice"]) != "":
		issues.append("unexpected recovery notice: %s" % String(loaded_res["notice"]))
	if BoardConfig.compact_json(loaded) != BoardConfig.compact_json(data):
		issues.append("round-trip JSON mismatch")
	if typeof(loaded.get("unlocked")) != TYPE_INT:
		issues.append("reloaded integer field should normalize to TYPE_INT")
	_cleanup_save_artifacts(path)
	if issues.is_empty():
		var m: String = "T-17 SaveService autoload registered and save/reload byte-identical"
		return _make_result("save_service_autoload_and_round_trip_t17", true, m)
	return _make_result("save_service_autoload_and_round_trip_t17", false, "; ".join(issues))


static func _test_save_service_atomic_backup_preserved_t35() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var path: String = _make_temp_save_path("t35")
	var v1: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	v1["unlocked"] = 2
	var v2: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	v2["unlocked"] = 5
	var v3: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	v3["unlocked"] = 9
	SAVE_SERVICE_SCRIPT.call("write_save_to_path", path, v1)
	SAVE_SERVICE_SCRIPT.call("write_save_to_path", path, v2)
	var corrupt_f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	corrupt_f.store_string("{corrupt-json!!!")
	corrupt_f.close()
	var recover_res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", path) as Dictionary
	if String(recover_res["notice"]) != "backup_restored":
		issues.append("expected backup_restored notice, got %s" % String(recover_res["notice"]))
	if int((recover_res["data"] as Dictionary).get("unlocked", -1)) != 2:
		issues.append("backup recovery returned wrong unlocked value")
	var err3: Error = SAVE_SERVICE_SCRIPT.call("write_save_to_path", path, v3) as Error
	if err3 != OK:
		issues.append("write v3 over corrupt main failed: %d" % err3)
	var bak_text: String = FileAccess.get_file_as_string(path + ".bak")
	var bak_parsed: Dictionary = JSON.parse_string(bak_text) as Dictionary
	if int(bak_parsed.get("unlocked", -1)) != 2:
		issues.append("T-35 violated: .bak was overwritten when main was corrupt")
	_cleanup_save_artifacts(path)
	if issues.is_empty():
		var m: String = "T-35 corrupt main restores backup and write preserves good .bak"
		return _make_result("save_service_atomic_backup_preserved_t35", true, m)
	return _make_result("save_service_atomic_backup_preserved_t35", false, "; ".join(issues))


static func _test_save_service_both_corrupt_quarantine_reset_t18() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var path: String = _make_temp_save_path("t18")
	var f_main: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f_main.store_string("NOT JSON")
	f_main.close()
	var f_bak: FileAccess = FileAccess.open(path + ".bak", FileAccess.WRITE)
	f_bak.store_string("{\"schema\":1,\"unlocked\":-5}")
	f_bak.close()
	var res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", path) as Dictionary
	if String(res["notice"]) != "save_reset":
		issues.append("expected save_reset notice, got %s" % String(res["notice"]))
	if int((res["data"] as Dictionary).get("schema", -1)) != 1:
		issues.append("reset save must be fresh schema v1")
	if FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak"):
		issues.append("corrupt main and bak should be renamed/quarantined")
	var global_base: String = ProjectSettings.globalize_path(path)
	var parent_dir: String = global_base.get_base_dir()
	var prefix: String = global_base.get_file()
	var corrupt_count: int = 0
	var dir: DirAccess = DirAccess.open(parent_dir)
	if dir != null:
		dir.list_dir_begin()
		var entry: String = dir.get_next()
		while not entry.is_empty():
			if entry.begins_with(prefix) and entry.contains(".corrupt."):
				corrupt_count += 1
			entry = dir.get_next()
		dir.list_dir_end()
	if corrupt_count != 2:
		issues.append("expected 2 quarantined .corrupt.* files, found %d" % corrupt_count)
	_cleanup_save_artifacts(path)
	if issues.is_empty():
		var m: String = "T-18 both corrupt files quarantined to .corrupt.* and fresh v1 save returned"
		return _make_result("save_service_both_corrupt_quarantine_reset_t18", true, m)
	return _make_result("save_service_both_corrupt_quarantine_reset_t18", false, "; ".join(issues))


static func _test_save_service_newer_schema_untouched_t19() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var path: String = _make_temp_save_path("t19")
	var future_json: String = "{\"schema\":2,\"unlocked\":99,\"future_flag\":true}"
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(future_json)
	f.close()
	var res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", path) as Dictionary
	if String(res["notice"]) != "update_needed":
		issues.append("expected update_needed notice, got %s" % String(res["notice"]))
	if not (res["data"] as Dictionary).is_empty():
		issues.append("newer schema load must return empty dict")
	if FileAccess.get_file_as_string(path) != future_json:
		issues.append("T-19 violated: newer schema file was modified on load")
	var default_v1: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	var write_err: Error = SAVE_SERVICE_SCRIPT.call("write_save_to_path", path, default_v1) as Error
	if write_err == OK:
		issues.append("T-19 violated: write_save_to_path overwrote schema v2 file")
	if FileAccess.get_file_as_string(path) != future_json:
		issues.append("T-19 violated: newer schema file content changed after refused write")
	_cleanup_save_artifacts(path)
	if issues.is_empty():
		var m: String = "T-19 newer schema:2 untouched on load and overwrite refused (ERR_UNAVAILABLE)"
		return _make_result("save_service_newer_schema_untouched_t19", true, m)
	return _make_result("save_service_newer_schema_untouched_t19", false, "; ".join(issues))


static func _test_save_service_oversized_and_invalid_fields() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var path: String = _make_temp_save_path("oversize")
	var oversized: PackedByteArray = PackedByteArray()
	oversized.resize(BoardConfig.MAX_JSON_BYTES + 64)
	oversized.fill(0x20)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_buffer(oversized)
	f.close()
	var res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", path) as Dictionary
	if String(res["notice"]) != "save_reset":
		issues.append("oversized save should be treated as corrupt/reset, got %s" % res["notice"])
	var base: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	if not bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", base)):
		issues.append("default save failed validate_save_dict")
	var bad_theme: Dictionary = base.duplicate(true)
	(bad_theme["settings"] as Dictionary)["theme"] = "neon"
	var bad_vol_high: Dictionary = base.duplicate(true)
	(bad_vol_high["settings"] as Dictionary)["volume"] = 1.2
	var bad_vol_neg: Dictionary = base.duplicate(true)
	(bad_vol_neg["settings"] as Dictionary)["volume"] = -0.1
	var bad_vol_bool: Dictionary = base.duplicate(true)
	(bad_vol_bool["settings"] as Dictionary)["volume"] = true
	var bad_unlocked: Dictionary = base.duplicate(true)
	bad_unlocked["unlocked"] = 0
	var bad_stats: Dictionary = base.duplicate(true)
	(bad_stats["stats"] as Dictionary)["hints"] = -2
	var bad_date: Dictionary = base.duplicate(true)
	(bad_date["daily"] as Dictionary)["completed"] = ["not-a-date"]
	var invalid_list: Array[Dictionary] = [
		bad_theme, bad_vol_high, bad_vol_neg, bad_vol_bool, bad_unlocked, bad_stats, bad_date,
	]
	for idx: int in range(invalid_list.size()):
		if bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", invalid_list[idx])):
			issues.append("invalid save variant %d passed validation" % idx)
	var invalid_write_err: Error = SAVE_SERVICE_SCRIPT.call(
		"write_save_to_path", path, bad_theme
	) as Error
	if invalid_write_err != ERR_INVALID_DATA:
		issues.append("expected ERR_INVALID_DATA for invalid write, got %d" % invalid_write_err)
	_cleanup_save_artifacts(path)
	if issues.is_empty():
		var m: String = "SaveService rejects >MAX_JSON_BYTES and invalid theme/volume/types/ranges"
		return _make_result("save_service_oversized_and_invalid_fields", true, m)
	return _make_result("save_service_oversized_and_invalid_fields", false, "; ".join(issues))


static func _test_save_service_separate_sessions_t34() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var path: String = _make_temp_save_path("t34")
	var svc: Node = SAVE_SERVICE_SCRIPT.new() as Node
	svc.set("save_path", path)
	var classic: BoardData = BoardData.from_dict(_classic_0001_dict())
	var s_classic: Session = Session.new()
	s_classic.set_loaded(classic, "classic_0001")
	s_classic.removed_ids = [2]
	s_classic.hearts = 2
	s_classic.tick_elapsed(1500)
	var masked: BoardData = _make_masked_board()
	var s_daily: Session = Session.new()
	s_daily.set_loaded(masked, "daily_2027-01-02", "", true, "2027-01-02", 1, 4285672021)
	s_daily.removed_ids = [0]
	s_daily.hearts = 3
	s_daily.tick_elapsed(2500)
	var e1: Error = svc.call("set_classic_session", s_classic.to_save_dict()) as Error
	var e2: Error = svc.call("set_daily_session", s_daily.to_save_dict()) as Error
	if e1 != OK or e2 != OK:
		issues.append("failed saving separate sessions: %d, %d" % [e1, e2])
	var loaded: Dictionary = svc.call("load_save") as Dictionary
	var classic_saved: Variant = loaded.get("classic_session", null)
	var daily_saved: Variant = (loaded.get("daily", {}) as Dictionary).get("session", null)
	if not (classic_saved is Dictionary) or not (daily_saved is Dictionary):
		issues.append("both classic_session and daily.session must coexist")
	else:
		var rc: Session = Session.new()
		rc.set_loaded(classic, "classic_0001")
		var rd: Session = Session.new()
		if not rc.from_save_dict(classic_saved as Dictionary, CLASSIC_0001_CONTENT_HASH):
			issues.append("classic_session failed restore after daily save")
		if not rd.from_save_dict(daily_saved as Dictionary):
			issues.append("daily.session failed restore alongside classic_session")
		if rc.removed_ids != [2] or rd.removed_ids != [0]:
			issues.append("restored removed_ids mismatch")
		if rd.board_data == null or not rd.board_data.has_partial_mask():
			issues.append("daily.session lost partial mask")
	var e3: Error = svc.call("clear_daily_session") as Error
	if e3 != OK:
		issues.append("clear_daily_session failed: %d" % e3)
	var after_clear: Dictionary = svc.call("load_save") as Dictionary
	if (after_clear["daily"] as Dictionary)["session"] != null:
		issues.append("daily.session should be null after clear")
	if after_clear["classic_session"] == null:
		issues.append("classic_session was erased when clearing daily")
	svc.free()
	_cleanup_save_artifacts(path)
	if issues.is_empty():
		var m: String = "T-34 classic_session and daily.session persist and clear independently"
		return _make_result("save_service_separate_sessions_t34", true, m)
	return _make_result("save_service_separate_sessions_t34", false, "; ".join(issues))


static func _test_session_omitted_hash_and_daily_to_classic_reset() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic_a: BoardData = BoardData.from_dict(_classic_0001_dict())
	var classic_b: BoardData = classic_a.duplicate_copy()
	classic_b.arrows[0] = ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)])
	var hash_b: String = BoardConfig.content_hash(classic_b)
	var save_b: Dictionary = {
		"level": "classic_0002", "hash": hash_b, "removed": [0], "hearts": 1, "elapsed_ms": 2222,
	}
	var s_a: Session = Session.new()
	s_a.set_loaded(classic_a, "classic_0001")
	if s_a.from_save_dict(save_b):
		issues.append("level B save accepted on level A when expected_hash was omitted")
	if s_a.level_id != "classic_0001" or s_a.content_hash != CLASSIC_0001_CONTENT_HASH:
		issues.append("rejected omitted-hash restore mutated level_id or content_hash")
	if not s_a.removed_ids.is_empty() or s_a.hearts != 3:
		issues.append("rejected omitted-hash restore mutated session state")
	var save_a: Dictionary = {
		"level": "classic_0001", "hash": CLASSIC_0001_CONTENT_HASH,
		"removed": [2], "hearts": 2, "elapsed_ms": 1234,
	}
	if not s_a.from_save_dict(save_a) or s_a.removed_ids != [2]:
		issues.append("matching classic save failed when expected_hash was omitted")
	var wrong_level_a: Dictionary = save_a.duplicate()
	wrong_level_a["level"] = "classic_9999"
	if s_a.from_save_dict(wrong_level_a, CLASSIC_0001_CONTENT_HASH):
		issues.append("mismatched level_id accepted on classic session")
	var s_daily: Session = Session.new()
	s_daily.set_loaded(classic_a, "daily_2027-01-02", "", true, "2027-01-02", 7, 99999)
	if not s_daily.from_save_dict(save_a, CLASSIC_0001_CONTENT_HASH):
		issues.append("classic restore over daily session failed with matching expected_hash")
	if s_daily.is_daily or not s_daily.daily_date.is_empty():
		issues.append("classic restore over daily left daily flags set")
	if s_daily.generator_version != 1 or s_daily.rng_seed != 0:
		issues.append("classic restore left gen_ver=%d seed=%d" % [
			s_daily.generator_version, s_daily.rng_seed,
		])
	var s_daily_rej: Session = Session.new()
	s_daily_rej.set_loaded(_make_masked_board(), "daily_2027-01-02", "", true, "2027-01-02", 7, 1)
	if s_daily_rej.from_save_dict(save_a):
		issues.append("omitted expected_hash accepted classic save on mismatched daily board")
	var msg: String = "Session enforces content_hash on omitted expected_hash & resets daily meta"
	if issues.is_empty():
		return _make_result("session_omitted_hash_and_daily_to_classic_reset", true, msg)
	return _make_result("session_omitted_hash_and_daily_to_classic_reset", false, "; ".join(issues))


static func _test_board_data_false_and_oob_mask_consistency() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var only_false: BoardData = BoardData.new()
	only_false.size = Vector2i(5, 5)
	only_false.mask = {Vector2i(0, 0): false}
	if only_false.is_playable(Vector2i(0, 0)) or only_false.is_playable(Vector2i(1, 1)):
		issues.append("only_false mask reported playable cell")
	if only_false.playable_cell_count() != 0 or not only_false.has_partial_mask():
		issues.append("only_false mask count/partial flag mismatch")
	var with_false: BoardData = BoardData.from_dict(_classic_0001_dict())
	var expected_partial: BoardData = with_false.duplicate_copy()
	for y: int in range(5):
		for x: int in range(5):
			var c: Vector2i = Vector2i(x, y)
			with_false.mask[c] = (c != Vector2i(0, 0))
			if c != Vector2i(0, 0):
				expected_partial.mask[c] = true
	if with_false.is_playable(Vector2i(0, 0)):
		issues.append("false entry in mask reported playable")
	if with_false.playable_cell_count() != 24 or not with_false.has_partial_mask():
		issues.append("24-true+1-false mask count/partial flag mismatch")
	if BoardConfig.shape_key(with_false) != BoardConfig.shape_key(expected_partial):
		issues.append("shape_key mismatch between false entry and omitted entry")
	var with_oob_full: BoardData = BoardData.from_dict(_classic_0001_dict())
	var unmasked: BoardData = with_oob_full.duplicate_copy()
	for y: int in range(5):
		for x: int in range(5):
			with_oob_full.mask[Vector2i(x, y)] = true
	with_oob_full.mask[Vector2i(9, 9)] = true
	if with_oob_full.is_playable(Vector2i(9, 9)):
		issues.append("OOB mask cell reported playable")
	if with_oob_full.playable_cell_count() != 25 or with_oob_full.has_partial_mask():
		issues.append("full+OOB mask count/partial flag mismatch")
	if BoardConfig.shape_key(with_oob_full) != BoardConfig.shape_key(unmasked):
		issues.append("full+OOB mask shape_key must match unmasked board")
	var with_oob_partial: BoardData = expected_partial.duplicate_copy()
	with_oob_partial.mask[Vector2i(-1, 2)] = true
	if with_oob_partial.playable_cell_count() != 24 or not with_oob_partial.has_partial_mask():
		issues.append("partial+OOB mask count/partial flag mismatch")
	if BoardConfig.shape_key(with_oob_partial) != BoardConfig.shape_key(expected_partial):
		issues.append("partial+OOB mask shape_key must ignore OOB entries")
	var zero_board: BoardData = BoardData.new()
	zero_board.size = Vector2i.ZERO
	zero_board.mask = {Vector2i(0, 0): true}
	if zero_board.has_partial_mask():
		issues.append("zero-size board must return has_partial_mask() == false")
	var msg: String = "BoardData and shape_key stay consistent with false and OOB mask entries"
	if issues.is_empty():
		return _make_result("board_data_false_and_oob_mask_consistency", true, msg)
	return _make_result("board_data_false_and_oob_mask_consistency", false, "; ".join(issues))


static func _test_compact_json_large_string_and_non_string_keys() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var big_plain: String = "a".repeat(262144)
	var t0: int = Time.get_ticks_msec()
	var out_plain: String = BoardConfig.compact_json(big_plain)
	var dt_plain: int = Time.get_ticks_msec() - t0
	if out_plain.length() != 262146 or dt_plain >= 100:
		issues.append("256KB plain compact_json len=%d dt=%dms" % [out_plain.length(), dt_plain])
	var big_esc: String = "x\"y\\z\n".repeat(43690)
	var t1: int = Time.get_ticks_msec()
	var out_esc: String = BoardConfig.compact_json(big_esc)
	var dt_esc: int = Time.get_ticks_msec() - t1
	if out_esc.length() != 2 + 43690 * 9 or dt_esc >= 100:
		issues.append("256KB escaped compact_json len=%d dt=%dms" % [out_esc.length(), dt_esc])
	var int_key_json: String = BoardConfig.compact_json({1: "a"})
	if int_key_json != "{\"1\":\"a\"}":
		issues.append("compact_json({1:'a'}) mismatch: %s" % int_key_json)
	var mixed_key_json: String = BoardConfig.compact_json({2: "b", &"1": "a"})
	if mixed_key_json != "{\"1\":\"a\",\"2\":\"b\"}":
		issues.append("compact_json mixed keys mismatch: %s" % mixed_key_json)
	# Use JSON.parse_string because GDScript's float literal tokenizer rounds 2^53-1.
	var exact_max_m1: Variant = JSON.parse_string("9007199254740991")
	var exact_2_53: Variant = JSON.parse_string("9007199254740992")
	if BoardConfig.parse_exact_int(exact_2_53) != null:
		issues.append("parse_exact_int must reject 9007199254740992.0 (abs < 2^53)")
	if BoardConfig.parse_exact_int(exact_max_m1) != 9007199254740991:
		issues.append("parse_exact_int must accept 9007199254740991.0")
	if BoardConfig.compact_json(exact_max_m1) != "9007199254740991":
		issues.append("compact_json must emit integer format for 2^53-1")
	var msg: String = "compact_json 256KB plain=%dms esc=%dms, non-String keys" % [dt_plain, dt_esc]
	if issues.is_empty():
		return _make_result("compact_json_large_string_and_non_string_keys", true, msg)
	return _make_result("compact_json_large_string_and_non_string_keys", false, "; ".join(issues))


static func _test_save_service_hardening_regressions() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	for bad_d: String in ["2027-02-31", "2025-02-29", "1900-02-29", "0000-01-01", "2027-04-31"]:
		if BoardConfig.is_valid_iso_date(bad_d):
			issues.append("invalid calendar date accepted: %s" % bad_d)
	for ok_d: String in ["2024-02-29", "2000-02-29", "2027-12-31"]:
		if not BoardConfig.is_valid_iso_date(ok_d):
			issues.append("valid calendar date rejected: %s" % ok_d)
	var base: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	var dup_dates: Dictionary = base.duplicate(true)
	(dup_dates["daily"] as Dictionary)["completed"] = ["2024-02-29", "2024-02-29"]
	if bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", dup_dates)):
		issues.append("duplicate daily.completed dates passed validation")
	var leap_ok: Dictionary = base.duplicate(true)
	(leap_ok["daily"] as Dictionary)["completed"] = ["2024-02-29"]
	if not bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", leap_ok)):
		issues.append("valid leap day 2024-02-29 rejected in daily.completed")
	var bad_hash: Dictionary = base.duplicate(true)
	bad_hash["classic_session"] = {
		"level": "classic_0001", "hash": "not-a-sha256",
		"removed": [], "hearts": 3, "elapsed_ms": 0,
	}
	if bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", bad_hash)):
		issues.append("non-hex classic_session hash passed validation")
	var upper_hash: Dictionary = bad_hash.duplicate(true)
	(upper_hash["classic_session"] as Dictionary)["hash"] = CLASSIC_0001_CONTENT_HASH.to_upper()
	if bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", upper_hash)):
		issues.append("uppercase classic_session hash passed validation")
	var long_level: Dictionary = bad_hash.duplicate(true)
	(long_level["classic_session"] as Dictionary)["hash"] = CLASSIC_0001_CONTENT_HASH
	(long_level["classic_session"] as Dictionary)["level"] = "a".repeat(129)
	if bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", long_level)):
		issues.append("overlong classic_session level_id (>128) passed validation")
	_check_save_file_hardening_regressions(issues)
	_check_save_daily_wraparound(issues, base)
	var msg: String = "SaveService rejects invalid dates/dup/hash/UTF-8/64-bit wrap, guards v2 .bak"
	if issues.is_empty():
		return _make_result("save_service_hardening_regressions", true, msg)
	return _make_result("save_service_hardening_regressions", false, "; ".join(issues))


static func _check_save_file_hardening_regressions(issues: PackedStringArray) -> void:
	var default_v1: Dictionary = SAVE_SERVICE_SCRIPT.call("create_default_save") as Dictionary
	var utf8_path: String = _make_temp_save_path("bad_utf8")
	var raw_utf8: PackedByteArray = "{\"schema\":1,\"bad\":\"".to_utf8_buffer()
	raw_utf8.append(0xFF)
	raw_utf8.append(0xFE)
	raw_utf8.append_array("\"}".to_utf8_buffer())
	var f_utf8: FileAccess = FileAccess.open(utf8_path, FileAccess.WRITE)
	f_utf8.store_buffer(raw_utf8)
	f_utf8.close()
	var utf8_res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", utf8_path) as Dictionary
	if String(utf8_res["notice"]) != "save_reset":
		issues.append("invalid UTF-8 save not reset, got '%s'" % String(utf8_res["notice"]))
	_cleanup_save_artifacts(utf8_path)
	var bak_v2_path: String = _make_temp_save_path("bak_v2")
	var f_corrupt: FileAccess = FileAccess.open(bak_v2_path, FileAccess.WRITE)
	f_corrupt.store_string("{broken")
	f_corrupt.close()
	var f_bak_v2: FileAccess = FileAccess.open(bak_v2_path + ".bak", FileAccess.WRITE)
	var v2_json: String = "{\"schema\":2,\"unlocked\":99}"
	f_bak_v2.store_string(v2_json)
	f_bak_v2.close()
	var bak_err: Error = SAVE_SERVICE_SCRIPT.call("write_save_to_path", bak_v2_path, default_v1)
	if bak_err != ERR_UNAVAILABLE:
		issues.append("expected ERR_UNAVAILABLE for corrupt main + v2 .bak, got %d" % bak_err)
	if FileAccess.get_file_as_string(bak_v2_path + ".bak") != v2_json:
		issues.append("v2 .bak content was altered after refused write")
	_cleanup_save_artifacts(bak_v2_path)
	var huge_path: String = _make_temp_save_path("huge_schema")
	var f_huge: FileAccess = FileAccess.open(huge_path, FileAccess.WRITE)
	f_huge.store_string("{\"schema\":99999999999999999,\"unlocked\":1}")
	f_huge.close()
	var huge_res: Dictionary = SAVE_SERVICE_SCRIPT.call("load_save_from_path", huge_path) as Dictionary
	if String(huge_res["notice"]) != "update_needed":
		issues.append("huge schema expected update_needed, got '%s'" % String(huge_res["notice"]))
	var huge_err: Error = SAVE_SERVICE_SCRIPT.call("write_save_to_path", huge_path, default_v1)
	if huge_err != ERR_UNAVAILABLE:
		issues.append("huge schema write expected ERR_UNAVAILABLE, got %d" % huge_err)
	_cleanup_save_artifacts(huge_path)
	var bak_tmp_path: String = _make_temp_save_path("atomic_bak")
	SAVE_SERVICE_SCRIPT.call("write_save_to_path", bak_tmp_path, default_v1)
	var v1_next: Dictionary = default_v1.duplicate(true)
	v1_next["unlocked"] = 3
	var ok_err: Error = SAVE_SERVICE_SCRIPT.call("write_save_to_path", bak_tmp_path, v1_next)
	if ok_err != OK or FileAccess.file_exists(bak_tmp_path + ".bak.tmp"):
		issues.append("atomic backup failed or left .bak.tmp behind")
	_cleanup_save_artifacts(bak_tmp_path)


static func _check_save_daily_wraparound(issues: PackedStringArray, base: Dictionary) -> void:
	var ok_save: Dictionary = base.duplicate(true)
	(ok_save["daily"] as Dictionary)["session"] = {
		"date": "2027-01-02", "generator_version": 1, "seed": 1, "columns": 5, "rows": 5,
		"arrows": [{"id": 0, "cells": [[0, 0], [1, 0]]}], "mask": [[0, 0], [1, 0]],
		"removed": [], "hearts": 3, "elapsed_ms": 0,
	}
	var src: String = BoardConfig.compact_json(ok_save)
	if not bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", JSON.parse_string(src))):
		issues.append("valid JSON daily snapshot rejected")
	for k: String in ["cells", "mask"]:
		for n: String in ["4294967296", "-4294967296"]:
			var pat: String = src.replace(
				"\"%s\":[[0,0],[1,0]]" % k, "\"%s\":[[%s,0],[1,0]]" % [k, n]
			)
			var raw: Variant = JSON.parse_string(pat)
			var ok: bool = bool(SAVE_SERVICE_SCRIPT.call("validate_save_dict", raw))
			if pat == src or raw == null or ok:
				issues.append("SaveService daily wrap failed: %s %s" % [k, n])
