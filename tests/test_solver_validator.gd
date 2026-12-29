class_name TestSolverValidator
extends RefCounted
## Real Phase 3 Solver and Validator tests (T-06, T-07, T-09, T-10, T-33, T-36, T-44)
## plus Phase 2 Reviewer defensive hardening regressions (Findings 1-3).
## Exercises production core/solver.gd, core/validator.gd, core/board.gd,
## core/board_data.gd, and game/session.gd directly with zero mocks.

const ERROR_FIXTURES_PATH: String = "res://tests/fixtures/error_fixtures.json"
const ALL_12_ERROR_CODES: Array[String] = [
	BoardConfig.E_SCHEMA,
	BoardConfig.E_SIZE,
	BoardConfig.E_EMPTY,
	BoardConfig.E_DUPLICATE_ID,
	BoardConfig.E_SHORT,
	BoardConfig.E_BOUNDS,
	BoardConfig.E_MASK,
	BoardConfig.E_ADJACENT,
	BoardConfig.E_SELF_CROSS,
	BoardConfig.E_OVERLAP,
	BoardConfig.E_SELF_RAY,
	BoardConfig.E_UNSOLVABLE,
]


static func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	results.append(_test_t06_invalid_geometry_rejected())
	results.append(_test_t07_empty_level_rejected())
	results.append(_test_t09_two_arrows_facing_unsolvable())
	results.append(_test_t10_many_free_arrows_random_orders())
	results.append(_test_t33_all_12_error_codes_from_fixture())
	results.append(_test_t33_group_ordering_precedence())
	results.append(_test_t33_validate_dict_raw_schema_and_types())
	results.append(_test_t36_flip_and_ray_head_agreement())
	results.append(_test_t44_shape_key_d4_invariance_and_distinction())
	results.append(_test_classic_0001_exact_solve_and_replay())
	results.append(_test_reference_vectors_solver_parity())
	results.append(_test_solver_cycles_and_mixed_boards())
	results.append(_test_solver_masked_non_contiguous_and_malformed())
	results.append(_test_solver_verify_replay_rejects_invalid_orders())
	results.append(_test_phase2_reviewer_hardening_regressions())
	results.append(_test_phase3_reviewer_hardening_regressions())
	return results


static func _make_result(test_name: String, passed: bool, message: String) -> Dictionary:
	return {
		"suite": "TestSolverValidator",
		"name": test_name,
		"passed": passed,
		"message": message,
		"is_deliberate_fail": false,
	}


static func _make_board(
	size: Vector2i,
	arrows: Array[ArrowData],
	mask: Dictionary = {}
) -> BoardData:
	var data: BoardData = BoardData.new()
	data.size = size
	data.arrows = arrows
	data.mask = mask
	return data


static func _board_from_raw_arrows(size: Vector2i, raw_arrows: Array) -> BoardData:
	var arrows: Array[ArrowData] = []
	for i: int in range(raw_arrows.size()):
		var raw_cells: Array = raw_arrows[i] as Array
		var cells: Array[Vector2i] = []
		for pair_var: Variant in raw_cells:
			var pair: Array = pair_var as Array
			cells.append(Vector2i(int(pair[0]), int(pair[1])))
		arrows.append(ArrowData.new(i, cells))
	return _make_board(size, arrows)


static func _classic_0001_data() -> BoardData:
	var raw: Array = [
		[[0, 1], [1, 1], [2, 1]],
		[[3, 0], [3, 1], [3, 2]],
		[[0, 3], [0, 4], [1, 4]],
		[[4, 3], [3, 3], [2, 3]],
	]
	return _board_from_raw_arrows(Vector2i(5, 5), raw)


static func _tiny_data() -> BoardData:
	var raw: Array = [
		[[4, 5], [3, 5], [2, 5], [2, 4]],
		[[4, 2], [3, 2], [2, 2], [1, 2]],
		[[0, 2], [0, 1], [1, 1], [2, 1]],
		[[4, 1], [4, 0], [3, 0], [2, 0]],
	]
	return _board_from_raw_arrows(Vector2i(5, 6), raw)


static func _mid_data() -> BoardData:
	var raw: Array = [
		[[5, 6], [4, 6], [3, 6], [2, 6], [2, 5], [2, 4]],
		[[2, 1], [2, 0], [3, 0], [4, 0], [5, 0]],
		[[6, 0], [7, 0], [7, 1]],
		[[6, 5], [7, 5], [7, 6]],
		[[7, 8], [6, 8], [6, 9], [6, 10], [5, 10], [4, 10]],
		[[7, 7], [6, 7], [5, 7], [4, 7], [3, 7], [3, 8]],
		[[4, 8], [5, 8], [5, 9], [4, 9], [3, 9]],
		[[2, 10], [1, 10], [0, 10], [0, 9], [0, 8], [0, 7]],
		[[1, 4], [0, 4], [0, 3], [1, 3], [2, 3], [3, 3]],
		[[7, 4], [6, 4], [6, 3], [7, 3]],
		[[0, 1], [0, 0], [1, 0], [1, 1], [1, 2], [2, 2]],
		[[3, 2], [4, 2], [5, 2], [6, 2], [7, 2]],
		[[1, 5], [0, 5]],
		[[2, 9], [1, 9], [1, 8], [1, 7], [1, 6], [0, 6]],
		[[7, 9], [7, 10]],
	]
	return _board_from_raw_arrows(Vector2i(8, 11), raw)


static func _daily_data() -> BoardData:
	var raw: Array = [
		[[3, 1], [2, 1], [1, 1], [0, 1], [0, 0], [1, 0], [2, 0]],
		[[9, 0], [9, 1], [9, 2], [8, 2], [7, 2], [6, 2], [5, 2]],
		[[2, 2], [1, 2], [1, 3], [1, 4], [0, 4]],
		[[0, 9], [1, 9], [1, 8], [1, 7], [2, 7], [2, 6]],
		[[3, 12], [3, 11], [3, 10], [3, 9], [3, 8], [3, 7], [4, 7]],
		[[3, 5], [4, 5], [5, 5], [5, 6], [5, 7], [6, 7]],
		[[9, 4], [8, 4], [7, 4], [6, 4], [5, 4], [4, 4], [4, 3]],
		[[7, 6], [8, 6], [9, 6], [9, 7]],
		[[7, 7], [8, 7], [8, 8], [8, 9], [8, 10]],
		[[8, 12], [7, 12], [6, 12], [5, 12], [4, 12], [4, 11], [5, 11]],
		[[1, 13], [2, 13], [2, 12], [1, 12], [1, 11], [1, 10], [0, 10]],
		[[8, 0], [8, 1], [7, 1], [7, 0]],
		[[5, 10], [6, 10], [6, 11], [7, 11], [8, 11], [9, 11]],
		[[9, 3], [8, 3], [7, 3], [6, 3]],
		[[2, 3], [2, 4], [3, 4], [3, 3], [3, 2], [4, 2], [4, 1]],
		[[3, 13], [4, 13], [5, 13], [6, 13]],
		[[5, 0], [5, 1]],
		[[0, 5], [1, 5], [2, 5]],
		[[6, 0], [6, 1]],
		[[6, 5], [7, 5], [8, 5], [9, 5]],
		[[9, 12], [9, 13]],
		[[0, 6], [1, 6]],
		[[0, 12], [0, 11]],
	]
	return _board_from_raw_arrows(Vector2i(10, 14), raw)


static func _pack(values: Array) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(values.size())
	for i: int in range(values.size()):
		out[i] = int(values[i])
	return out


static func _expect_errors(
	issues: PackedStringArray,
	label: String,
	actual: PackedStringArray,
	expected: Array
) -> void:
	var exp_set: Dictionary = {}
	for code_var: Variant in expected:
		exp_set[String(code_var)] = true
	var act_set: Dictionary = {}
	for code: String in actual:
		act_set[code] = true
	if actual.size() != expected.size() or act_set != exp_set:
		issues.append("%s expected=%s got=%s" % [label, str(expected), str(actual)])


static func _check_solver_vector(
	issues: PackedStringArray,
	label: String,
	data: BoardData,
	exp_free: int,
	exp_depth: int,
	exp_order: Array,
	exp_blockers: Array
) -> void:
	var val_errs: PackedStringArray = Validator.validate(data)
	if not val_errs.is_empty():
		issues.append("%s failed validation: %s" % [label, str(val_errs)])
	var res: Dictionary = Solver.analyse(data)
	if not bool(res["ok"]):
		issues.append("%s solver ok=false" % label)
		return
	if int(res["free"]) != exp_free:
		issues.append("%s free expected=%d got=%d" % [label, exp_free, int(res["free"])])
	if int(res["depth"]) != exp_depth:
		issues.append("%s depth expected=%d got=%d" % [label, exp_depth, int(res["depth"])])
	var order: PackedInt32Array = res["order"] as PackedInt32Array
	if order != _pack(exp_order):
		issues.append("%s order expected=%s got=%s" % [label, str(exp_order), str(order)])
	if Solver.solve(data) != _pack(exp_order):
		issues.append("%s solve() did not match analyse().order" % label)
	if not (res["cycle_ids"] as PackedInt32Array).is_empty():
		issues.append("%s cycle_ids expected empty" % label)
	var blockers: Dictionary = res["blockers"] as Dictionary
	for i: int in range(exp_blockers.size()):
		var exp_b: PackedInt32Array = _pack(exp_blockers[i] as Array)
		var got_b: PackedInt32Array = blockers.get(i, PackedInt32Array()) as PackedInt32Array
		if got_b != exp_b:
			issues.append("%s blockers[%d] expected=%s got=%s" % [
				label, i, str(exp_b), str(got_b),
			])
	if not Solver.verify_replay(data, order):
		issues.append("%s verify_replay failed" % label)


static func _test_t06_invalid_geometry_rejected() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var self_ray: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [
			Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(3, 1),
			Vector2i(3, 2), Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 1),
		]),
	])
	_expect_errors(issues, "own_ray", Validator.validate(self_ray), [BoardConfig.E_SELF_RAY])

	var overlap: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]),
		ArrowData.new(1, [Vector2i(1, 0), Vector2i(1, 1), Vector2i(1, 2)]),
	])
	_expect_errors(issues, "overlap", Validator.validate(overlap), [BoardConfig.E_OVERLAP])

	var gap: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(2, 0)]),
	])
	_expect_errors(issues, "gap", Validator.validate(gap), [BoardConfig.E_ADJACENT])

	var diag: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 1)]),
	])
	_expect_errors(issues, "diagonal", Validator.validate(diag), [BoardConfig.E_ADJACENT])

	var short_arrow: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(2, 2)]),
	])
	_expect_errors(issues, "one_cell", Validator.validate(short_arrow), [BoardConfig.E_SHORT])

	var self_cross: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [
			Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0),
		]),
	])
	_expect_errors(issues, "self_cross", Validator.validate(self_cross), [BoardConfig.E_SELF_CROSS])

	var msg: String = "T-06 own-ray, overlap, gap, diagonal, one-cell, self-cross rejected"
	if issues.is_empty():
		return _make_result("t06_invalid_geometry_rejected", true, msg)
	return _make_result("t06_invalid_geometry_rejected", false, "; ".join(issues))


static func _test_t07_empty_level_rejected() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var empty_board: BoardData = _make_board(Vector2i(5, 5), [])
	_expect_errors(issues, "validate_empty", Validator.validate(empty_board), [BoardConfig.E_EMPTY])
	var raw_empty: Dictionary = {"schema": 1, "columns": 5, "rows": 5, "arrows": []}
	_expect_errors(
		issues,
		"validate_dict_empty",
		Validator.validate_dict(raw_empty),
		[BoardConfig.E_EMPTY]
	)
	var analysis: Dictionary = Solver.analyse(empty_board)
	if bool(analysis["ok"]) or int(analysis["free"]) != 0 or int(analysis["depth"]) != 0:
		issues.append("Solver.analyse(empty) returned unexpected flags/counts")
	if not (analysis["order"] as PackedInt32Array).is_empty():
		issues.append("Solver.analyse(empty) order must be empty")
	if not (analysis["cycle_ids"] as PackedInt32Array).is_empty():
		issues.append("Solver.analyse(empty) cycle_ids must be empty")
	if not Solver.solve(empty_board).is_empty():
		issues.append("Solver.solve(empty) must be empty")

	var msg: String = "T-07 empty board rejected by Validator and safely handled by Solver"
	if issues.is_empty():
		return _make_result("t07_empty_level_rejected", true, msg)
	return _make_result("t07_empty_level_rejected", false, "; ".join(issues))


static func _test_t09_two_arrows_facing_unsolvable() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var data: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)]),
		ArrowData.new(1, [Vector2i(4, 2), Vector2i(3, 2)]),
	])
	_expect_errors(issues, "two_cycle_val", Validator.validate(data), [BoardConfig.E_UNSOLVABLE])
	var analysis: Dictionary = Solver.analyse(data)
	if bool(analysis["ok"]) or int(analysis["free"]) != 0:
		issues.append("two-cycle should return ok=false free=0")
	if (analysis["cycle_ids"] as PackedInt32Array) != _pack([0, 1]):
		issues.append("two-cycle cycle_ids expected [0, 1] got %s" % str(analysis["cycle_ids"]))
	if not (analysis["order"] as PackedInt32Array).is_empty():
		issues.append("two-cycle order must be empty")
	if not Solver.solve(data).is_empty():
		issues.append("two-cycle solve() must be empty")
	if Solver.verify_replay(data, _pack([0, 1])):
		issues.append("verify_replay accepted unsolvable order")

	var msg: String = "T-09 two arrows facing each other reported E_UNSOLVABLE with cycle_ids=[0,1]"
	if issues.is_empty():
		return _make_result("t09_two_arrows_facing_unsolvable", true, msg)
	return _make_result("t09_two_arrows_facing_unsolvable", false, "; ".join(issues))


static func _test_t10_many_free_arrows_random_orders() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var arrows: Array[ArrowData] = []
	for i: int in range(8):
		arrows.append(ArrowData.new(i, [Vector2i(1, i), Vector2i(2, i)]))
	var data: BoardData = _make_board(Vector2i(6, 10), arrows)
	if not Validator.validate(data).is_empty():
		issues.append("8 parallel free arrows failed validation")
	var analysis: Dictionary = Solver.analyse(data)
	if not bool(analysis["ok"]) or int(analysis["free"]) != 8 or int(analysis["depth"]) != 1:
		issues.append("8 parallel free arrows expected ok=true free=8 depth=1")

	var lcg_state: int = 1234567
	for trial: int in range(25):
		var perm: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7]
		for i: int in range(perm.size() - 1, 0, -1):
			lcg_state = (lcg_state * 1103515245 + 12345) & 0x7FFFFFFF
			var j: int = lcg_state % (i + 1)
			var tmp: int = perm[i]
			perm[i] = perm[j]
			perm[j] = tmp
		if not Solver.verify_replay(data, _pack(perm)):
			issues.append("trial %d failed replay for perm=%s" % [trial, str(perm)])
			break

	var msg: String = "T-10 8 free arrows clear cleanly across 25 deterministic permutations"
	if issues.is_empty():
		return _make_result("t10_many_free_arrows_random_orders", true, msg)
	return _make_result("t10_many_free_arrows_random_orders", false, "; ".join(issues))


static func _test_t33_all_12_error_codes_from_fixture() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var file: FileAccess = FileAccess.open(ERROR_FIXTURES_PATH, FileAccess.READ)
	if file == null:
		return _make_result("t33_all_12_error_codes_from_fixture", false, "cannot open fixture")
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not (parsed is Dictionary) or not (parsed as Dictionary).has("fixtures"):
		return _make_result("t33_all_12_error_codes_from_fixture", false, "invalid fixture JSON")

	var seen_codes: Dictionary = {}
	var fixtures: Array = (parsed as Dictionary)["fixtures"] as Array
	for item_var: Variant in fixtures:
		var item: Dictionary = item_var as Dictionary
		var fid: String = String(item["id"])
		var expected: Array = item["expected_errors"] as Array
		var actual: PackedStringArray = Validator.validate_dict(item["input"])
		_expect_errors(issues, fid, actual, expected)
		for code: String in actual:
			seen_codes[code] = true

	for code: String in ALL_12_ERROR_CODES:
		if not seen_codes.has(code):
			issues.append("fixture suite did not exercise error code %s" % code)

	var msg: String = "T-33 all %d error_fixtures entries and 12/12 codes matched" % fixtures.size()
	if issues.is_empty():
		return _make_result("t33_all_12_error_codes_from_fixture", true, msg)
	return _make_result("t33_all_12_error_codes_from_fixture", false, "; ".join(issues))


static func _test_t33_group_ordering_precedence() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var g1_and_more: Dictionary = {
		"schema": 99,
		"columns": 2,
		"rows": 5,
		"mask": [],
		"arrows": [
			{"id": 0, "cells": [[0, 0]]},
			{"id": 0, "cells": [[0, 0], [9, 9]]},
		],
	}
	_expect_errors(
		issues,
		"g1_precedence",
		Validator.validate_dict(g1_and_more),
		[BoardConfig.E_SCHEMA, BoardConfig.E_SIZE]
	)

	var g2_and_more: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 0)]),
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(6, 0)]),
	])
	_expect_errors(
		issues,
		"g2_precedence",
		Validator.validate(g2_and_more),
		[BoardConfig.E_DUPLICATE_ID, BoardConfig.E_SHORT, BoardConfig.E_BOUNDS]
	)

	var g3_and_more: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(2, 0), Vector2i(0, 0)]),
		ArrowData.new(1, [Vector2i(0, 0), Vector2i(1, 0)]),
	])
	_expect_errors(
		issues,
		"g3_precedence",
		Validator.validate(g3_and_more),
		[BoardConfig.E_ADJACENT, BoardConfig.E_SELF_CROSS, BoardConfig.E_OVERLAP]
	)

	var g4_and_g5: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [
			Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1),
			Vector2i(2, 2), Vector2i(1, 2), Vector2i(0, 2), Vector2i(0, 1),
		]),
		ArrowData.new(1, [Vector2i(0, 4), Vector2i(1, 4)]),
		ArrowData.new(2, [Vector2i(4, 4), Vector2i(3, 4)]),
	])
	_expect_errors(
		issues,
		"g4_precedence",
		Validator.validate(g4_and_g5),
		[BoardConfig.E_SELF_RAY]
	)

	var msg: String = "T-33 validator returns all errors of first failing group only (G1>G2>G3>G4>G5)"
	if issues.is_empty():
		return _make_result("t33_group_ordering_precedence", true, msg)
	return _make_result("t33_group_ordering_precedence", false, "; ".join(issues))


static func _test_t33_validate_dict_raw_schema_and_types() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	_expect_errors(issues, "null_raw", Validator.validate_dict(null), [BoardConfig.E_SCHEMA])
	_expect_errors(issues, "str_raw", Validator.validate_dict("bad"), [BoardConfig.E_SCHEMA])
	_expect_errors(issues, "arr_raw", Validator.validate_dict([]), [BoardConfig.E_SCHEMA])

	var bad_mask_null: Dictionary = {
		"schema": 1, "columns": 5, "rows": 5, "mask": null,
		"arrows": [{"id": 0, "cells": [[0, 0], [1, 0]]}],
	}
	_expect_errors(issues, "mask_null", Validator.validate_dict(bad_mask_null), [BoardConfig.E_SCHEMA])

	var bad_mask_type: Dictionary = {
		"schema": 1, "columns": 5, "rows": 5, "mask": [[0, "1"]],
		"arrows": [{"id": 0, "cells": [[0, 0], [1, 0]]}],
	}
	_expect_errors(issues, "mask_elem", Validator.validate_dict(bad_mask_type), [BoardConfig.E_SCHEMA])

	var bool_id: Dictionary = {
		"schema": 1, "columns": 5, "rows": 5,
		"arrows": [{"id": false, "cells": [[0, 0], [1, 0]]}],
	}
	_expect_errors(issues, "bool_id", Validator.validate_dict(bool_id), [BoardConfig.E_SCHEMA])

	var overlong_id: Dictionary = {
		"schema": 1, "id": "a".repeat(129), "columns": 5, "rows": 5,
		"arrows": [{"id": 0, "cells": [[0, 0], [1, 0]]}],
	}
	_expect_errors(issues, "long_id", Validator.validate_dict(overlong_id), [BoardConfig.E_SCHEMA])

	var too_many: Array = []
	for i: int in range(201):
		too_many.append({"id": i, "cells": [[0, 0], [1, 0]]})
	var over_cap: Dictionary = {"schema": 1, "columns": 30, "rows": 40, "arrows": too_many}
	_expect_errors(issues, "over_200", Validator.validate_dict(over_cap), [BoardConfig.E_SIZE])

	# JSON.parse_string returns floats (e.g. 1.0) for integer literals.
	var json_int_as_float: Variant = JSON.parse_string(
		"{\"schema\":1,\"columns\":5,\"rows\":5,\"arrows\":[{\"id\":0,\"cells\":[[0,0],[1,0]]}]}"
	)
	_expect_errors(issues, "exact_float_ints", Validator.validate_dict(json_int_as_float), [])

	var bad_board_null_arrow: BoardData = _make_board(Vector2i(5, 5), [null])
	_expect_errors(
		issues,
		"board_null_arrow",
		Validator.validate(bad_board_null_arrow),
		[BoardConfig.E_SCHEMA]
	)

	var msg: String = "T-33 validate_dict rejects raw type/schema/mask/cap errors, accepts JSON floats"
	if issues.is_empty():
		return _make_result("t33_validate_dict_raw_schema_and_types", true, msg)
	return _make_result("t33_validate_dict_raw_schema_and_types", false, "; ".join(issues))


static func _test_t36_flip_and_ray_head_agreement() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var boards: Array[BoardData] = [_classic_0001_data(), _tiny_data(), _mid_data(), _daily_data()]
	for b_idx: int in range(boards.size()):
		var data: BoardData = boards[b_idx]
		var board: Board = Board.new()
		board.setup(data)
		for arrow: ArrowData in data.arrows:
			var last_idx: int = arrow.cells.size() - 1
			var expected_dir: Vector2i = arrow.cells[last_idx] - arrow.cells[last_idx - 1]
			if arrow.direction() != expected_dir:
				issues.append("board %d arrow %d direction mismatch" % [b_idx, arrow.id])
			var expected_ray: Array[Vector2i] = []
			var cur: Vector2i = arrow.head() + expected_dir
			while data.in_bounds(cur):
				expected_ray.append(cur)
				cur += expected_dir
			if board.exit_ray(arrow.id) != expected_ray:
				issues.append("board %d arrow %d exit_ray mismatch" % [b_idx, arrow.id])
			if board.has_self_ray(arrow.id):
				issues.append("board %d arrow %d unexpectedly hit own ray" % [b_idx, arrow.id])

	# Reversing arrow 0 on a bent hook causes self-ray agreement between Board and Validator.
	var hook: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [
			Vector2i(1, 1), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
			Vector2i(3, 1), Vector2i(3, 0), Vector2i(2, 0), Vector2i(1, 0),
		]),
	])
	if not Validator.validate(hook).is_empty():
		issues.append("unflipped hook should be valid")
	var flipped: BoardData = hook.duplicate_copy()
	flipped.arrows[0] = hook.arrows[0].duplicate_reversed()
	var fb: Board = Board.new()
	fb.setup(flipped)
	if not fb.has_self_ray(0):
		issues.append("flipped hook must report has_self_ray(0) == true")
	_expect_errors(issues, "flipped_hook", Validator.validate(flipped), [BoardConfig.E_SELF_RAY])

	# Reversing arrow 1 in a 2-arrow layout creates a cycle caught by Validator & Solver.
	var unflipped_pair: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)]),
		ArrowData.new(1, [Vector2i(3, 2), Vector2i(4, 2)]),
	])
	if not Validator.validate(unflipped_pair).is_empty():
		issues.append("unflipped pair should be valid")
	var flipped_pair: BoardData = unflipped_pair.duplicate_copy()
	flipped_pair.arrows[1] = unflipped_pair.arrows[1].duplicate_reversed()
	_expect_errors(
		issues,
		"flipped_pair_cycle",
		Validator.validate(flipped_pair),
		[BoardConfig.E_UNSOLVABLE]
	)

	var msg: String = "T-36 head segment, ray check, Board.has_self_ray & Validator agree on flips"
	if issues.is_empty():
		return _make_result("t36_flip_and_ray_head_agreement", true, msg)
	return _make_result("t36_flip_and_ray_head_agreement", false, "; ".join(issues))


static func _test_t44_shape_key_d4_invariance_and_distinction() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var named: Dictionary = {
		"classic": _classic_0001_data(),
		"tiny": _tiny_data(),
		"mid": _mid_data(),
		"daily": _daily_data(),
	}
	var keys: Dictionary = {}
	for label: String in named.keys():
		var base: BoardData = named[label] as BoardData
		var base_key: String = BoardConfig.shape_key(base)
		if keys.has(base_key):
			issues.append("shape_key collision between %s and %s" % [label, String(keys[base_key])])
		keys[base_key] = label
		for t: int in range(8):
			var transformed: BoardData = _transform_board(base, t)
			var t_key: String = BoardConfig.shape_key(transformed)
			if t_key != base_key:
				issues.append("%s transform %d key mismatch" % [label, t])

	var masked_a: BoardData = _classic_0001_data()
	for y: int in range(5):
		for x: int in range(5):
			var c: Vector2i = Vector2i(x, y)
			if c != Vector2i(4, 4):
				masked_a.mask[c] = true
	var masked_key: String = BoardConfig.shape_key(masked_a)
	if masked_key == BoardConfig.shape_key(named["classic"] as BoardData):
		issues.append("masked board shape_key must differ from unmasked board")
	for t: int in range(8):
		if BoardConfig.shape_key(_transform_board(masked_a, t)) != masked_key:
			issues.append("masked board transform %d key mismatch" % t)

	var msg: String = "T-44 D4 shape_key invariant and distinct across classic/tiny/mid/daily"
	if issues.is_empty():
		return _make_result("t44_shape_key_d4_invariance_and_distinction", true, msg)
	return _make_result("t44_shape_key_d4_invariance_and_distinction", false, "; ".join(issues))


static func _transform_board(data: BoardData, t: int) -> BoardData:
	var w: int = data.size.x
	var h: int = data.size.y
	var out: BoardData = BoardData.new()
	out.size = Vector2i(w, h) if t < 4 else Vector2i(h, w)
	for arrow: ArrowData in data.arrows:
		var t_cells: Array[Vector2i] = []
		for cell: Vector2i in arrow.cells:
			t_cells.append(BoardConfig._transform_cell(cell, w, h, t))
		out.arrows.append(ArrowData.new(arrow.id, t_cells))
	for key: Variant in data.mask.keys():
		if key is Vector2i and bool(data.mask[key]):
			out.mask[BoardConfig._transform_cell(key as Vector2i, w, h, t)] = true
	return out


static func _test_classic_0001_exact_solve_and_replay() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	_check_solver_vector(
		issues,
		"classic_0001",
		_classic_0001_data(),
		1,
		4,
		[2, 3, 1, 0],
		[[1], [3], [], [2]]
	)
	var msg: String = "classic_0001 matches exact order=[2,3,1,0], free=1, depth=4, blockers"
	if issues.is_empty():
		return _make_result("classic_0001_exact_solve_and_replay", true, msg)
	return _make_result("classic_0001_exact_solve_and_replay", false, "; ".join(issues))


static func _test_reference_vectors_solver_parity() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	_check_solver_vector(
		issues,
		"tiny",
		_tiny_data(),
		1,
		4,
		[3, 2, 1, 0],
		[[1, 2, 3], [2], [3], []]
	)
	_check_solver_vector(
		issues,
		"mid",
		_mid_data(),
		5,
		9,
		[9, 11, 12, 13, 14, 8, 10, 7, 4, 6, 5, 3, 2, 1, 0],
		[
			[8, 10, 1], [2], [11, 9, 3, 5, 4, 14], [5, 4, 14], [7],
			[6], [13, 7], [13, 12, 8, 10], [9], [],
			[11], [], [], [], [],
		]
	)
	_check_solver_vector(
		issues,
		"daily",
		_daily_data(),
		7,
		9,
		[2, 10, 11, 12, 14, 19, 20, 9, 1, 6, 7, 15, 8, 13, 5, 4, 16, 17, 18, 0, 3, 21, 22],
		[
			[16, 18, 11, 1], [14, 2], [], [17, 14, 2, 0], [5, 8, 7],
			[8, 7], [14], [12, 20], [12, 9], [12],
			[], [], [], [6, 14, 2], [],
			[20], [1, 6, 5, 12, 9, 15], [5, 19], [1, 13, 6, 19, 5, 12, 9, 15], [],
			[], [3, 5, 7], [10, 3, 21, 17, 2, 0],
		]
	)
	var msg: String = "tiny, mid, daily solver parity (order, free, depth, blockers, replay)"
	if issues.is_empty():
		return _make_result("reference_vectors_solver_parity", true, msg)
	return _make_result("reference_vectors_solver_parity", false, "; ".join(issues))


static func _test_solver_cycles_and_mixed_boards() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# 3-cycle: 0 blocks 1, 1 blocks 2, 2 blocks 0.
	var three_cycle: BoardData = _make_board(Vector2i(6, 6), [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(3, 0), Vector2i(3, 1)]),
		ArrowData.new(2, [
			Vector2i(3, 4), Vector2i(3, 3), Vector2i(2, 3), Vector2i(1, 3), Vector2i(1, 2),
		]),
	])
	var res3: Dictionary = Solver.analyse(three_cycle)
	if bool(res3["ok"]) or (res3["cycle_ids"] as PackedInt32Array) != _pack([0, 1, 2]):
		issues.append("3-cycle failed: ok=%s cycle_ids=%s" % [str(res3["ok"]), str(res3["cycle_ids"])])

	# Mixed: 2 is free, 0 <-> 1 is a 2-cycle, 3 is blocked by 2 and 0.
	var mixed: BoardData = _make_board(Vector2i(6, 6), [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(4, 1), Vector2i(3, 1)]),
		ArrowData.new(2, [Vector2i(1, 3), Vector2i(0, 3)]),
		ArrowData.new(3, [Vector2i(0, 5), Vector2i(0, 4)]),
	])
	var res_m: Dictionary = Solver.analyse(mixed)
	if bool(res_m["ok"]) or int(res_m["free"]) != 1 or int(res_m["depth"]) != 2:
		issues.append("mixed expected ok=false free=1 depth=2 got=%s" % str(res_m))
	if (res_m["order"] as PackedInt32Array) != _pack([2]):
		issues.append("mixed order expected [2] got %s" % str(res_m["order"]))
	if (res_m["cycle_ids"] as PackedInt32Array) != _pack([0, 1, 3]):
		issues.append("mixed cycle_ids expected [0, 1, 3] got %s" % str(res_m["cycle_ids"]))

	# Shuffled input arrows array still yields ascending Kahn order.
	var shuffled: BoardData = _classic_0001_data()
	var reversed_arrows: Array[ArrowData] = [
		shuffled.arrows[3], shuffled.arrows[1], shuffled.arrows[0], shuffled.arrows[2],
	]
	shuffled.arrows = reversed_arrows
	if Solver.solve(shuffled) != _pack([2, 3, 1, 0]):
		issues.append("shuffled classic_0001 order mismatch")

	var msg: String = "Solver handles 3-cycle, mixed free+cycle, and shuffled input"
	if issues.is_empty():
		return _make_result("solver_cycles_and_mixed_boards", true, msg)
	return _make_result("solver_cycles_and_mixed_boards", false, "; ".join(issues))


static func _test_solver_masked_non_contiguous_and_malformed() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Hole at (2,1): arrow 0 ray passes through (2,1) and hits arrow 1 at (3,1).
	var mask: Dictionary = {}
	for y: int in range(5):
		for x: int in range(5):
			if Vector2i(x, y) != Vector2i(2, 1):
				mask[Vector2i(x, y)] = true
	var masked: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(3, 0), Vector2i(3, 1)]),
	], mask)
	if not Validator.validate(masked).is_empty():
		issues.append("valid masked board failed validation")
	var m_res: Dictionary = Solver.analyse(masked)
	if not bool(m_res["ok"]) or (m_res["order"] as PackedInt32Array) != _pack([1, 0]):
		issues.append("masked board solve mismatch: %s" % str(m_res))
	if int(m_res["depth"]) != 2 or int(m_res["free"]) != 1:
		issues.append("masked board free/depth mismatch")

	var body_in_hole: BoardData = masked.duplicate_copy()
	body_in_hole.arrows.append(ArrowData.new(2, [Vector2i(2, 1), Vector2i(2, 2)]))
	_expect_errors(issues, "body_in_hole", Validator.validate(body_in_hole), [BoardConfig.E_MASK])

	var all_false_mask: BoardData = _make_board(
		Vector2i(5, 5),
		[ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0)])],
		{Vector2i(0, 0): false}
	)
	_expect_errors(issues, "all_false_mask", Validator.validate(all_false_mask), [BoardConfig.E_MASK])

	# Non-contiguous valid arrow IDs in Solver (Validator rejects as E_DUPLICATE_ID).
	var non_contig: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(30, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(10, [Vector2i(3, 0), Vector2i(3, 1)]),
		ArrowData.new(20, [Vector2i(0, 3), Vector2i(1, 3)]),
	])
	_expect_errors(
		issues,
		"non_contig_val",
		Validator.validate(non_contig),
		[BoardConfig.E_DUPLICATE_ID]
	)
	var nc_res: Dictionary = Solver.analyse(non_contig)
	if not bool(nc_res["ok"]) or (nc_res["order"] as PackedInt32Array) != _pack([10, 20, 30]):
		issues.append("non-contiguous solve mismatch: %s" % str(nc_res))
	var nc_blockers: Dictionary = nc_res["blockers"] as Dictionary
	if (nc_blockers.get(30, PackedInt32Array()) as PackedInt32Array) != _pack([10]):
		issues.append("non-contiguous blockers[30] expected [10]")
	if not Solver.verify_replay(non_contig, _pack([10, 20, 30])):
		issues.append("non-contiguous verify_replay failed")

	# Null, overlap, own-ray, and self-cross boards return ok=false cleanly without crashing.
	if bool(Solver.analyse(null)["ok"]):
		issues.append("Solver.analyse(null) must return ok=false")
	var overlap: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(1, 0), Vector2i(1, 1)]),
	])
	if bool(Solver.analyse(overlap)["ok"]):
		issues.append("Solver.analyse(overlap) must return ok=false")
	var own_ray: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [
			Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(3, 1),
			Vector2i(3, 2), Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 1),
		]),
	])
	if bool(Solver.analyse(own_ray)["ok"]):
		issues.append("Solver.analyse(own_ray) must return ok=false")
	var self_cross: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [
			Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1), Vector2i(0, 0),
		]),
	])
	if bool(Solver.analyse(self_cross)["ok"]):
		issues.append("Solver.analyse(self_cross) must return ok=false")

	var msg: String = "Masked holes, non-contiguous IDs, null/overlap/own-ray/self-cross safe"
	if issues.is_empty():
		return _make_result("solver_masked_non_contiguous_and_malformed", true, msg)
	return _make_result("solver_masked_non_contiguous_and_malformed", false, "; ".join(issues))


static func _test_solver_verify_replay_rejects_invalid_orders() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = _classic_0001_data()
	if not Solver.verify_replay(classic, _pack([2, 3, 1, 0])):
		issues.append("valid classic_0001 order rejected")
	if Solver.verify_replay(classic, _pack([])):
		issues.append("empty order accepted")
	if Solver.verify_replay(classic, _pack([2, 3, 1])):
		issues.append("missing ID order accepted")
	if Solver.verify_replay(classic, _pack([2, 2, 3, 1])):
		issues.append("duplicate ID order accepted")
	if Solver.verify_replay(classic, _pack([2, 3, 1, 99])):
		issues.append("unknown ID order accepted")
	if Solver.verify_replay(classic, _pack([0, 1, 2, 3])):
		issues.append("blocked step order accepted")
	if Solver.verify_replay(null, _pack([0])):
		issues.append("null board accepted")

	var overlap: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(1, 0), Vector2i(1, 1)]),
	])
	if Solver.verify_replay(overlap, _pack([0, 1])):
		issues.append("overlapping board replay accepted")

	var msg: String = "verify_replay accepts valid and rejects empty/dup/missing/unknown/blocked"
	if issues.is_empty():
		return _make_result("solver_verify_replay_rejects_invalid_orders", true, msg)
	return _make_result("solver_verify_replay_rejects_invalid_orders", false, "; ".join(issues))


static func _test_phase2_reviewer_hardening_regressions() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Finding 1 (P1): duplicate arrow ID must not write ghost occupancy in Board.setup().
	var dup_board_data: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0)]),
		ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)]),
	])
	var dup_board: Board = Board.new()
	dup_board.setup(dup_board_data)
	if dup_board.arrow_at(Vector2i(0, 2)) != Board.CELL_EMPTY:
		issues.append("P1 ghost occupancy written for duplicate id 0 at (0,2)")
	var exit_res: MoveResult = dup_board.try_exit(0)
	if exit_res.status != MoveResult.Status.EXITED or dup_board.active_count() != 0:
		issues.append("P1 valid arrow 0 failed to exit")
	if dup_board.arrow_at(Vector2i(0, 2)) != Board.CELL_EMPTY:
		issues.append("P1 ghost occupancy persisted after exit")

	# Finding 2 (P2): null ArrowData inside Array[ArrowData] must not crash duplicate_copy/setup.
	var with_null: BoardData = _make_board(Vector2i(5, 5), [
		null,
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0)]),
	])
	var copied: BoardData = with_null.duplicate_copy()
	if copied.arrows.size() != 1:
		issues.append("P2 duplicate_copy expected 1 non-null arrow got %d" % copied.arrows.size())
	var null_board: Board = Board.new()
	null_board.setup(with_null)
	if null_board.active_count() != 1 or null_board.arrow_at(Vector2i(1, 0)) != 0:
		issues.append("P2 Board.setup did not skip null arrow cleanly")

	# Finding 3 (P8): Session.from_save_dict rejects removed: [-1] on malformed board.
	var neg_and_pos: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(-1, [Vector2i(0, 0), Vector2i(1, 0)]),
		ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)]),
	])
	var s_p8: Session = Session.new()
	s_p8.set_loaded(neg_and_pos, "test_p8")
	var bad_save: Dictionary = s_p8.to_save_dict()
	bad_save["removed"] = [-1]
	if s_p8.from_save_dict(bad_save):
		issues.append("P8 Session.from_save_dict accepted negative removed id -1")

	# Finding 3 (P9): Session.set_loaded enters ERROR when only negative-ID arrows exist.
	var only_neg: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(-1, [Vector2i(0, 0), Vector2i(1, 0)]),
	])
	var s_p9: Session = Session.new()
	s_p9.set_loaded(only_neg, "test_p9")
	if s_p9.state != Session.State.ERROR or s_p9.active_count() != 0:
		issues.append("P9 set_loaded with only negative IDs must enter ERROR")

	var msg: String = "Phase 2 reviewer hardening regressions (P1, P2, P8, P9) pass"
	if issues.is_empty():
		return _make_result("phase2_reviewer_hardening_regressions", true, msg)
	return _make_result("phase2_reviewer_hardening_regressions", false, "; ".join(issues))


static func _test_phase3_reviewer_hardening_regressions() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	_check_validator_64bit_wrap_regressions(issues)
	_check_session_64bit_wrap_regressions(issues)
	_check_solver_int32_id_regressions(issues)
	_check_board_data_to_dict_null_guard(issues)

	var msg: String = "Phase 3 reviewer hardening regressions (64-bit wrap, int32 id, null) pass"
	if issues.is_empty():
		return _make_result("phase3_reviewer_hardening_regressions", true, msg)
	return _make_result("phase3_reviewer_hardening_regressions", false, "; ".join(issues))


static func _check_validator_64bit_wrap_regressions(issues: PackedStringArray) -> void:
	var p: String = "{\"schema\":1,\"columns\":5,\"rows\":5,"
	var wrap_cases: Array = [
		["json_wrap_pos_arrow", p + "\"arrows\":[{\"id\":0,\"cells\":[[4294967296,0],[1,0]]}]}",
			[BoardConfig.E_BOUNDS]],
		["json_wrap_neg_arrow", p + "\"arrows\":[{\"id\":0,\"cells\":[[-4294967296,0],[1,0]]}]}",
			[BoardConfig.E_BOUNDS]],
		["json_2p53m1_arrow", p + "\"arrows\":[{\"id\":0,\"cells\":[[9007199254740991,0],[1,0]]}]}",
			[BoardConfig.E_BOUNDS]],
		["json_wrap_mask_arrow_missing", p + "\"mask\":[[4294967296,0],[1,0]],"
			+ "\"arrows\":[{\"id\":0,\"cells\":[[0,0],[1,0]]}]}",
			[BoardConfig.E_BOUNDS, BoardConfig.E_MASK]],
		["json_wrap_mask_no_00_collision", p + "\"mask\":[[4294967296,0],[0,0],[1,0]],"
			+ "\"arrows\":[{\"id\":0,\"cells\":[[0,0],[1,0]]}]}", [BoardConfig.E_BOUNDS]],
		["json_wrap_dup_mask", p + "\"mask\":[[4294967296,0],[4294967296,0],[0,0],[1,0]],"
			+ "\"arrows\":[{\"id\":0,\"cells\":[[0,0],[1,0]]}]}",
			[BoardConfig.E_BOUNDS, BoardConfig.E_MASK]],
		["json_neg_wrap_mask", p + "\"mask\":[[-4294967296,0],[0,0],[1,0]],"
			+ "\"arrows\":[{\"id\":0,\"cells\":[[0,0],[1,0]]}]}", [BoardConfig.E_BOUNDS]],
	]
	for item_var: Variant in wrap_cases:
		var item: Array = item_var as Array
		var parsed: Variant = JSON.parse_string(String(item[1]))
		_expect_errors(issues, String(item[0]), Validator.validate_dict(parsed), item[2] as Array)


static func _check_session_64bit_wrap_regressions(issues: PackedStringArray) -> void:
	var valid_json: String = (
		"{\"date\":\"2027-01-02\",\"generator_version\":1,\"seed\":4285672021,"
		+ "\"columns\":5,\"rows\":5,\"mask\":[[0,0],[1,0],[2,0]],"
		+ "\"arrows\":[{\"id\":0,\"cells\":[[0,0],[1,0]]}],"
		+ "\"removed\":[],\"hearts\":3,\"elapsed_ms\":0,\"hints\":0}"
	)
	var valid_session: Session = Session.new()
	if not valid_session.from_save_dict(JSON.parse_string(valid_json) as Dictionary):
		issues.append("valid daily snapshot rejected before wraparound checks")
	var bad_cases: Array = [
		["session_arrow_pos_wrap", valid_json.replace("[[0,0],[1,0]]", "[[4294967296,0],[1,0]]")],
		["session_arrow_neg_wrap", valid_json.replace("[[0,0],[1,0]]", "[[-4294967296,0],[1,0]]")],
		["session_mask_pos_wrap", valid_json.replace(
			"\"mask\":[[0,0],[1,0],[2,0]]", "\"mask\":[[4294967296,0],[1,0],[2,0]]")],
		["session_mask_neg_wrap", valid_json.replace(
			"\"mask\":[[0,0],[1,0],[2,0]]", "\"mask\":[[-4294967296,0],[1,0],[2,0]]")],
	]
	for bad_var: Variant in bad_cases:
		var bad_item: Array = bad_var as Array
		var parsed: Dictionary = JSON.parse_string(String(bad_item[1])) as Dictionary
		if Session.new().from_save_dict(parsed):
			issues.append("%s accepted wrapped 64-bit coordinate" % String(bad_item[0]))


static func _check_solver_int32_id_regressions(issues: PackedStringArray) -> void:
	var ovf_alone: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(4294967296, [Vector2i(0, 0), Vector2i(1, 0)]),
	])
	if bool(Solver.analyse(ovf_alone)["ok"]) or Solver.verify_replay(ovf_alone, _pack([0])):
		issues.append("Solver accepted arrow.id=4294967296 alone")
	var ovf_with_zero: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0)]),
		ArrowData.new(4294967296, [Vector2i(0, 2), Vector2i(1, 2)]),
	])
	if bool(Solver.analyse(ovf_with_zero)["ok"]):
		issues.append("Solver accepted colliding arrow.id=4294967296 with id=0")
	var ovf_4294967297: BoardData = _make_board(Vector2i(5, 5), [
		ArrowData.new(4294967297, [Vector2i(0, 0), Vector2i(1, 0)]),
	])
	if bool(Solver.analyse(ovf_4294967297)["ok"]):
		issues.append("Solver accepted arrow.id=4294967297")


static func _check_board_data_to_dict_null_guard(issues: PackedStringArray) -> void:
	var with_null: BoardData = _make_board(Vector2i(5, 5), [
		null,
		ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0)]),
	])
	var arrow_list: Array = with_null.to_dict("null_guard_test").get("arrows", []) as Array
	if arrow_list.size() != 1:
		issues.append("BoardData.to_dict expected 1 arrow got %d" % arrow_list.size())
