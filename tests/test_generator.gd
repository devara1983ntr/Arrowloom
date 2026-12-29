class_name TestGenerator
extends RefCounted
## Real Phase 4 Level Generator v1 (C-04 A) unit tests.
## Exercises production core/rng.gd, core/generator.gd, core/validator.gd,
## core/solver.gd, core/board.gd, and core/board_config.gd with zero mocks.
## Bulk sweeps (10,000 seeds, 500 masked, 100 D4, 1,096 daily dates) run in
## res://tools/validate_levels.gd -- --bulk to keep unit & in-app runs fast.

const FIXTURE_PATH: String = "res://tests/fixtures/golden_vectors.json"


static func run() -> Array[Dictionary]:
	var fixture: Dictionary = _load_fixture()
	var results: Array[Dictionary] = []
	results.append(_test_rng_xorshift32_and_seed_zero(fixture))
	results.append(_test_rng_daily_seeds_t30(fixture))
	results.append(_test_golden_vectors_pre_and_post_harden_t32(fixture))
	results.append(_test_determinism_and_immutability())
	results.append(_test_harden_latest_vs_first_and_t36_flips(fixture))
	results.append(_test_ring_mask_vector_and_c21_hash(fixture))
	results.append(_test_full_mask_equals_no_mask_20_seeds())
	results.append(_test_bulk_seeded_solvability_fast())
	results.append(_test_masked_seeds_solvability_t43_fast())
	results.append(_test_d4_symmetry_generated_levels_t44_fast())
	results.append(_test_capacity_and_invalid_params_t42(fixture))
	return results


static func _make_result(test_name: String, passed: bool, message: String) -> Dictionary:
	return {
		"suite": "TestGenerator",
		"name": test_name,
		"passed": passed,
		"message": message,
		"is_deliberate_fail": false,
	}


static func _load_fixture() -> Dictionary:
	if not FileAccess.file_exists(FIXTURE_PATH):
		return {}
	var file: FileAccess = FileAccess.open(FIXTURE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var length: int = int(file.get_length())
	if length <= 0 or length > BoardConfig.MAX_JSON_BYTES:
		file.close()
		return {}
	var text: String = file.get_buffer(length).get_string_from_utf8()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	return parsed as Dictionary if parsed is Dictionary else {}


static func _test_rng_xorshift32_and_seed_zero(fixture: Dictionary) -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	if fixture.is_empty():
		return _make_result("rng_xorshift32_and_seed_zero", false, "fixture missing")

	var expected_s1: Array = fixture["xorshift_seed1_first10"] as Array
	var r1: Rng = Rng.new(1)
	for i: int in range(expected_s1.size()):
		var got: int = r1.next_u32()
		var exp: int = int(expected_s1[i])
		if got != exp:
			issues.append("seed1[%d] got=%d exp=%d" % [i, got, exp])

	var expected_s0: Array = fixture["xorshift_seed0_first5"] as Array
	var r0: Rng = Rng.new(0)
	var r_gold: Rng = Rng.new(Rng.SEED_ZERO_REPLACEMENT)
	for i: int in range(expected_s0.size()):
		var v0: int = r0.next_u32()
		var vg: int = r_gold.next_u32()
		if v0 != int(expected_s0[i]) or v0 != vg:
			issues.append("seed0[%d] mismatch v0=%d vg=%d" % [i, v0, vg])

	var rb: Rng = Rng.new(1)
	if rb.below(0) != 0 or rb.below(-5) != 0:
		issues.append("below(<=0) must return 0")
	var rb_ref: Rng = Rng.new(1)
	if rb_ref.below(100) != (270369 % 100):
		issues.append("below(n) must use plain modulo next_u32() % n")
	var rb_one: Rng = Rng.new(1)
	if rb_one.below(1) != 0:
		issues.append("below(1) must return 0")

	var msg: String = "xorshift32 seed 1 (10), seed 0 == 0x9E3779B9 (5), and below(n) match"
	if issues.is_empty():
		return _make_result("rng_xorshift32_and_seed_zero", true, msg)
	return _make_result("rng_xorshift32_and_seed_zero", false, "; ".join(issues))


static func _test_rng_daily_seeds_t30(fixture: Dictionary) -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	if fixture.is_empty():
		return _make_result("rng_daily_seeds_t30", false, "fixture missing")

	var daily_seeds: Dictionary = fixture["daily_seeds"] as Dictionary
	for date_key: Variant in daily_seeds.keys():
		var date_str: String = String(date_key)
		var entry: Dictionary = daily_seeds[date_str] as Dictionary
		var got: int = Rng.daily_seed(date_str)
		var exp: int = int(entry["seed_dec"])
		if got != exp:
			issues.append("%s got=%d exp=%d" % [date_str, got, exp])

	# T-30: same date twice yields identical daily puzzle.
	var s_day: int = Rng.daily_seed("2027-01-01")
	var d_a: BoardData = Generator.generate(s_day, Vector2i(10, 14), 35, 2, 7)
	var d_b: BoardData = Generator.generate(Rng.daily_seed("2027-01-01"), Vector2i(10, 14), 35, 2, 7)
	if BoardConfig.vector_digest(d_a) != BoardConfig.vector_digest(d_b):
		issues.append("T-30 daily determinism mismatch")

	# Verify > INT32_MAX seed works cleanly in 64-bit GDScript.
	var high_seed: int = Rng.daily_seed("2027-01-02")
	if high_seed != 4285672021:
		issues.append("2027-01-02 unsigned u32 seed mismatch: %d" % high_seed)
	var high_board: BoardData = Generator.generate(high_seed, Vector2i(10, 14), 35, 2, 7)
	if not Validator.validate(high_board).is_empty():
		issues.append("2027-01-02 generated board failed validator")

	var msg: String = "daily_seed matches 3 reference dates (incl 4285672021) and T-30 deterministic"
	if issues.is_empty():
		return _make_result("rng_daily_seeds_t30", true, msg)
	return _make_result("rng_daily_seeds_t30", false, "; ".join(issues))


static func _test_golden_vectors_pre_and_post_harden_t32(fixture: Dictionary) -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	if fixture.is_empty():
		return _make_result("golden_vectors_pre_and_post_harden_t32", false, "fixture missing")

	var vectors: Dictionary = fixture["generator_vectors"] as Dictionary
	for name: String in ["tiny", "mid", "daily", "capacity"]:
		var v: Dictionary = vectors[name] as Dictionary
		var size: Vector2i = Vector2i(int(v["w"]), int(v["h"]))
		var placed: BoardData = Generator.place(
			int(v["seed"]), size, int(v["target"]), int(v["lmin"]), int(v["lmax"])
		)
		var pa: Dictionary = Solver.analyse(placed)
		if placed.arrows.size() != int(v["placed_count"]):
			issues.append("%s placed count mismatch" % name)
		if int(pa["free"]) != int(v["placed_free"]) or int(pa["depth"]) != int(v["placed_depth"]):
			issues.append("%s placed free/depth mismatch" % name)
		if BoardConfig.vector_digest(placed) != String(v["placed_digest"]):
			issues.append("%s placed digest mismatch" % name)

		var h_res: Dictionary = Generator.harden(placed, 3, "latest")
		var hardened: BoardData = h_res["board"] as BoardData
		var ha: Dictionary = Solver.analyse(hardened)
		if hardened.arrows.size() != int(v["hardened_count"]):
			issues.append("%s hardened count mismatch" % name)
		if int(ha["free"]) != int(v["hardened_free"]) or int(ha["depth"]) != int(v["hardened_depth"]):
			issues.append("%s hardened free/depth mismatch" % name)
		if BoardConfig.vector_digest(hardened) != String(v["hardened_digest"]):
			issues.append("%s hardened digest mismatch" % name)
		if BoardConfig.shape_key(hardened) != String(v["hardened_shape_key"]):
			issues.append("%s shape_key mismatch" % name)
		if not _packed_eq_array(
			h_res["flipped_ids"] as PackedInt32Array, v["flipped_arrow_ids"] as Array
		):
			issues.append("%s flipped_ids mismatch" % name)
		if not _packed_eq_array(ha["order"] as PackedInt32Array, v["hardened_order"] as Array):
			issues.append("%s order mismatch" % name)
		if not Validator.validate(hardened).is_empty():
			issues.append("%s validator failed" % name)
		if not Solver.verify_replay(hardened, ha["order"] as PackedInt32Array):
			issues.append("%s replay failed" % name)

	var msg: String = "T-32 all 4 golden vectors (tiny, mid, daily, capacity) match pre & post harden"
	if issues.is_empty():
		return _make_result("golden_vectors_pre_and_post_harden_t32", true, msg)
	return _make_result("golden_vectors_pre_and_post_harden_t32", false, "; ".join(issues))


static func _test_determinism_and_immutability() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var a: BoardData = Generator.generate(12345, Vector2i(8, 11), 20, 2, 6)
	var digest_a: String = BoardConfig.vector_digest(a)

	# Mutate returned board and verify harden/next generate remain unaffected.
	var placed: BoardData = Generator.place(12345, Vector2i(8, 11), 20, 2, 6)
	var placed_digest: String = BoardConfig.vector_digest(placed)
	var _h: Dictionary = Generator.harden(placed, 3, "latest")
	if BoardConfig.vector_digest(placed) != placed_digest:
		issues.append("harden mutated input BoardData")

	a.arrows[0].cells[0] = Vector2i(99, 99)
	a.arrows.clear()
	var b: BoardData = Generator.generate(12345, Vector2i(8, 11), 20, 2, 6)
	if BoardConfig.vector_digest(b) != digest_a:
		issues.append("mutating returned board affected subsequent generation")

	# lmin == lmax must still draw want and produce exact length arrows.
	var fixed_len: BoardData = Generator.generate(7, Vector2i(8, 11), 15, 3, 3)
	if fixed_len.arrows.is_empty() or not Validator.validate(fixed_len).is_empty():
		issues.append("lmin == lmax generation invalid")
	for arrow: ArrowData in fixed_len.arrows:
		if arrow.cells.size() != 3:
			issues.append("lmin == lmax arrow %d length=%d" % [arrow.id, arrow.cells.size()])
			break

	var msg: String = "Generator deterministic, harden non-mutating, lmin==lmax valid"
	if issues.is_empty():
		return _make_result("determinism_and_immutability", true, msg)
	return _make_result("determinism_and_immutability", false, "; ".join(issues))


static func _test_harden_latest_vs_first_and_t36_flips(fixture: Dictionary) -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	if fixture.is_empty():
		return _make_result("harden_latest_vs_first_and_t36_flips", false, "fixture missing")

	var vectors: Dictionary = fixture["generator_vectors"] as Dictionary
	for name: String in ["tiny", "mid", "daily", "capacity"]:
		var v: Dictionary = vectors[name] as Dictionary
		var placed: BoardData = Generator.place(
			int(v["seed"]),
			Vector2i(int(v["w"]), int(v["h"])),
			int(v["target"]),
			int(v["lmin"]),
			int(v["lmax"])
		)
		var latest_res: Dictionary = Generator.harden(placed, 3, "latest")
		var first_res: Dictionary = Generator.harden(placed, 3, "first")
		var first_board: BoardData = first_res["board"] as BoardData
		var fa: Dictionary = Solver.analyse(first_board)
		var latest_digest: String = BoardConfig.vector_digest(latest_res["board"] as BoardData)
		var first_digest: String = BoardConfig.vector_digest(first_board)
		if first_digest != String(v["baseline_first_digest"]):
			issues.append("%s baseline=first digest mismatch" % name)
		if int(fa["free"]) != int(v["baseline_first_free"]):
			issues.append("%s baseline=first free mismatch" % name)
		if int(fa["depth"]) != int(v["baseline_first_depth"]):
			issues.append("%s baseline=first depth mismatch" % name)
		if (latest_digest == first_digest) != bool(v["same_as_baseline_first"]):
			issues.append("%s same_as_baseline_first mismatch" % name)

	# T-36: flip test on generated boards confirms head segment, exit_ray, and self-ray agree.
	for seed_val: int in [1, 7, 42, 12345]:
		var board: BoardData = Generator.generate(seed_val, Vector2i(8, 11), 20, 2, 6)
		var runtime: Board = Board.new()
		runtime.setup(board)
		for arrow: ArrowData in board.arrows:
			var last_idx: int = arrow.cells.size() - 1
			var exp_dir: Vector2i = arrow.cells[last_idx] - arrow.cells[last_idx - 1]
			if arrow.direction() != exp_dir:
				issues.append("T-36 seed %d arrow %d dir mismatch" % [seed_val, arrow.id])
			if runtime.has_self_ray(arrow.id):
				issues.append("T-36 seed %d arrow %d has self ray" % [seed_val, arrow.id])
			var flipped: BoardData = board.duplicate_copy()
			var target_arrow: ArrowData = flipped.arrows[arrow.id]
			target_arrow.cells = target_arrow.duplicate_reversed().cells
			var f_runtime: Board = Board.new()
			f_runtime.setup(flipped)
			var val_errors: PackedStringArray = Validator.validate(flipped)
			var has_sr: bool = f_runtime.has_self_ray(arrow.id)
			if has_sr and not val_errors.has(BoardConfig.E_SELF_RAY):
				issues.append("T-36 seed %d arrow %d self-ray disagreed" % [seed_val, arrow.id])
			if not has_sr and val_errors.has(BoardConfig.E_SELF_RAY):
				issues.append("T-36 seed %d arrow %d false E_SELF_RAY" % [seed_val, arrow.id])

	var msg: String = "harden latest vs first verified on 4 vectors & T-36 generated flips agree"
	if issues.is_empty():
		return _make_result("harden_latest_vs_first_and_t36_flips", true, msg)
	return _make_result("harden_latest_vs_first_and_t36_flips", false, "; ".join(issues))


static func _test_ring_mask_vector_and_c21_hash(fixture: Dictionary) -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	if fixture.is_empty():
		return _make_result("ring_mask_vector_and_c21_hash", false, "fixture missing")

	var rm: Dictionary = fixture["ring_mask"] as Dictionary
	var w: int = int(rm["w"])
	var h: int = int(rm["h"])
	var mask: Dictionary = _build_ring_mask(w, h)
	if mask.size() != int(rm["mask_cell_count"]):
		issues.append("ring mask cell count %d != %d" % [mask.size(), int(rm["mask_cell_count"])])

	var res: Dictionary = Generator.generate_validated(
		int(rm["seed"]), Vector2i(w, h), int(rm["target"]), int(rm["lmin"]), int(rm["lmax"]), mask
	)
	var board: BoardData = res["board"] as BoardData
	var analysis: Dictionary = res["analysis"] as Dictionary
	if not bool(res["valid"]):
		issues.append("ring mask board failed generate_validated")
	if board.arrows.size() != int(rm["arrow_count"]):
		issues.append("ring mask arrows %d != %d" % [board.arrows.size(), int(rm["arrow_count"])])
	if int(analysis["free"]) != int(rm["free"]) or int(analysis["depth"]) != int(rm["depth"]):
		issues.append("ring mask free/depth mismatch")
	if BoardConfig.vector_digest(board) != String(rm["digest_without_mask"]):
		issues.append("ring mask digest_without_mask mismatch")
	if BoardConfig.content_hash(board) != String(rm["digest_with_mask"]):
		issues.append("ring mask digest_with_mask mismatch")
	if BoardConfig.shape_key(board) != String(rm["shape_key"]):
		issues.append("ring mask shape_key mismatch")
	if not _all_cells_in_mask(board, mask):
		issues.append("ring mask arrow cell escaped mask")

	var msg: String = "ring_mask 14x14 (140 cells, 23 arrows, free=6, depth=7) matches C-21 hashes"
	if issues.is_empty():
		return _make_result("ring_mask_vector_and_c21_hash", true, msg)
	return _make_result("ring_mask_vector_and_c21_hash", false, "; ".join(issues))


static func _test_full_mask_equals_no_mask_20_seeds() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var size: Vector2i = Vector2i(10, 14)
	var full_mask: Dictionary = {}
	for y: int in range(size.y):
		for x: int in range(size.x):
			full_mask[Vector2i(x, y)] = true

	for s: int in range(1, 21):
		var a: BoardData = Generator.generate(s, size, 35, 2, 7)
		var b: BoardData = Generator.generate(s, size, 35, 2, 7, full_mask)
		if BoardConfig.vector_digest(a) != BoardConfig.vector_digest(b):
			issues.append("seed %d vector_digest differed" % s)
		if BoardConfig.content_hash(a) != BoardConfig.content_hash(b):
			issues.append("seed %d content_hash differed" % s)

	var msg: String = "full mask equals no mask across 20 seeds (10x14)"
	if issues.is_empty():
		return _make_result("full_mask_equals_no_mask_20_seeds", true, msg)
	return _make_result("full_mask_equals_no_mask_20_seeds", false, "; ".join(issues))


static func _test_bulk_seeded_solvability_fast() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var batch: int = 60
	for s: int in range(1, batch + 1):
		var size: Vector2i = Vector2i(4 + (s % 9), 4 + (s % 11))
		var target: int = 4 + (s % 20)
		var res: Dictionary = Generator.generate_validated(s, size, target, 2, 6)
		if not bool(res["valid"]):
			issues.append("seed %d failed generate_validated" % s)
			break

	var msg: String = "unit batch %d seeded boards valid & replay-verified (10k in CLI --bulk)" % batch
	if issues.is_empty():
		return _make_result("bulk_seeded_solvability_fast", true, msg)
	return _make_result("bulk_seeded_solvability_fast", false, "; ".join(issues))


static func _test_masked_seeds_solvability_t43_fast() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var mask: Dictionary = _build_ring_mask(14, 14)
	var batch: int = 25
	for s: int in range(1, batch + 1):
		var res: Dictionary = Generator.generate_validated(s, Vector2i(14, 14), 40, 2, 6, mask)
		var board: BoardData = res["board"] as BoardData
		if not bool(res["valid"]) or not _all_cells_in_mask(board, mask):
			issues.append("masked seed %d failed validation or escaped mask" % s)
			break

	var msg: String = "T-43 unit batch %d masked seeds valid & inside mask (500 in CLI --bulk)" % batch
	if issues.is_empty():
		return _make_result("masked_seeds_solvability_t43_fast", true, msg)
	return _make_result("masked_seeds_solvability_t43_fast", false, "; ".join(issues))


static func _test_d4_symmetry_generated_levels_t44_fast() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var size: Vector2i = Vector2i(8, 11)
	var batch: int = 25
	for s: int in range(1, batch + 1):
		var base: BoardData = Generator.generate(s, size, 20, 2, 6)
		var base_key: String = BoardConfig.shape_key(base)
		var base_a: Dictionary = Solver.analyse(base)
		for t: int in range(8):
			var tr: BoardData = _transform_board(base, t)
			var ta: Dictionary = Solver.analyse(tr)
			if (
				BoardConfig.shape_key(tr) != base_key
				or not bool(ta["ok"])
				or int(ta["free"]) != int(base_a["free"])
			):
				issues.append("T-44 seed %d transform %d mismatch" % [s, t])
				break
		if not issues.is_empty():
			break

	var msg: String = "T-44 unit batch %d generated levels D4 invariant (100 in CLI --bulk)" % batch
	if issues.is_empty():
		return _make_result("d4_symmetry_generated_levels_t44_fast", true, msg)
	return _make_result("d4_symmetry_generated_levels_t44_fast", false, "; ".join(issues))


static func _test_capacity_and_invalid_params_t42(fixture: Dictionary) -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	if fixture.is_empty():
		return _make_result("capacity_and_invalid_params_t42", false, "fixture missing")

	var cap: Dictionary = (fixture["generator_vectors"] as Dictionary)["capacity"] as Dictionary
	var t0: int = Time.get_ticks_msec()
	var res: Dictionary = Generator.generate_validated(1, Vector2i(30, 40), 200, 2, 3)
	var dt: int = Time.get_ticks_msec() - t0
	var board: BoardData = res["board"] as BoardData
	if not bool(res["valid"]):
		issues.append("T-42 capacity board invalid")
	if board.arrows.size() != 200:
		issues.append("T-42 arrow count %d != 200" % board.arrows.size())
	if BoardConfig.vector_digest(board) != String(cap["hardened_digest"]):
		issues.append("T-42 capacity digest mismatch")

	# Guard invalid arguments safely returning empty BoardData.
	var invalid_cases: Array[BoardData] = [
		Generator.generate(1, Vector2i(0, 5), 4, 2, 4),
		Generator.generate(1, Vector2i(5, -1), 4, 2, 4),
		Generator.generate(1, Vector2i(5, 5), 0, 2, 4),
		Generator.generate(1, Vector2i(5, 5), 4, 1, 4),
		Generator.generate(1, Vector2i(5, 5), 4, 5, 4),
		Generator.generate(1, Vector2i(5, 5), 4, 2, 4, {}, 35, 0, 400),
		Generator.generate(1, Vector2i(5, 5), 4, 2, 4, {}, 35, 24, 0),
		Generator.generate(1, Vector2i(5, 5), 4, 2, 4, {Vector2i(0, 0): true}),
	]
	for i: int in range(invalid_cases.size()):
		if not invalid_cases[i].arrows.is_empty():
			issues.append("invalid case %d did not return empty BoardData" % i)
	if not (Generator.harden(null)["board"] as BoardData).arrows.is_empty():
		issues.append("harden(null) must return empty BoardData")

	var msg: String = "T-42 30x40 200-arrow valid & hash matched (%d ms); invalid guards safe" % dt
	if issues.is_empty():
		return _make_result("capacity_and_invalid_params_t42", true, msg)
	return _make_result("capacity_and_invalid_params_t42", false, "; ".join(issues))


static func _build_ring_mask(w: int, h: int) -> Dictionary:
	var mask: Dictionary = {}
	for y: int in range(h):
		for x: int in range(w):
			var dx: float = float(x) - 6.5
			var dy: float = float(y) - 6.5
			var dist: float = sqrt(dx * dx + dy * dy)
			if dist >= 2.2 and dist <= 7.0:
				mask[Vector2i(x, y)] = true
	return mask


static func _all_cells_in_mask(board: BoardData, mask: Dictionary) -> bool:
	for arrow: ArrowData in board.arrows:
		for cell: Vector2i in arrow.cells:
			if not mask.has(cell):
				return false
	return true


static func _transform_board(base: BoardData, t: int) -> BoardData:
	var w: int = base.size.x
	var h: int = base.size.y
	var out: BoardData = BoardData.new()
	out.size = Vector2i(w, h) if t < 4 else Vector2i(h, w)
	for arrow: ArrowData in base.arrows:
		var t_cells: Array[Vector2i] = []
		for cell: Vector2i in arrow.cells:
			t_cells.append(_transform_cell(cell, w, h, t))
		out.arrows.append(ArrowData.new(arrow.id, t_cells))
	return out


static func _transform_cell(cell: Vector2i, w: int, h: int, t: int) -> Vector2i:
	var x: int = cell.x
	var y: int = cell.y
	var res: Vector2i = cell
	match t:
		0:
			res = Vector2i(x, y)
		1:
			res = Vector2i(w - 1 - x, y)
		2:
			res = Vector2i(x, h - 1 - y)
		3:
			res = Vector2i(w - 1 - x, h - 1 - y)
		4:
			res = Vector2i(y, x)
		5:
			res = Vector2i(h - 1 - y, x)
		6:
			res = Vector2i(y, w - 1 - x)
		7:
			res = Vector2i(h - 1 - y, w - 1 - x)
	return res


static func _packed_eq_array(packed: PackedInt32Array, expected: Array) -> bool:
	if packed.size() != expected.size():
		return false
	for i: int in range(packed.size()):
		if packed[i] != int(expected[i]):
			return false
	return true
