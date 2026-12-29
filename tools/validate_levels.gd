extends SceneTree
## Headless CLI validator and golden-vector checker for Arrowloom (Phase 4).
## Usage:
##   godot --headless --path . --script res://tools/validate_levels.gd
##   godot --headless --path . --script res://tools/validate_levels.gd -- --bulk
##   godot --headless --path . --script res://tools/validate_levels.gd -- --level=<path.json>

const FIXTURE_PATH: String = "res://tests/fixtures/golden_vectors.json"
const FLAG_BULK: String = "--bulk"
const FLAG_LEVEL_PREFIX: String = "--level="
const BULK_SEEDS: int = 10000
const BULK_MASKED_SEEDS: int = 500
const FULL_MASK_SEEDS: int = 20
const D4_LEVELS: int = 100
const CAPACITY_SEEDS: int = 20
const DAILY_MIN_ARROWS: int = 18
const DAILY_MAX_TRIES: int = 20

var _failures: int = 0


func _init() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var run_bulk: bool = user_args.has(FLAG_BULK)
	var level_path: String = ""
	for arg: String in user_args:
		if arg.begins_with(FLAG_LEVEL_PREFIX):
			level_path = arg.substr(FLAG_LEVEL_PREFIX.length())

	var t_start: int = Time.get_ticks_msec()

	if not level_path.is_empty():
		_check_external_level(level_path)
	else:
		var fixture: Dictionary = _load_json_capped(FIXTURE_PATH)
		if fixture.is_empty():
			_report(false, "load golden_vectors.json failed or exceeded MAX_JSON_BYTES")
		else:
			_check_rng_and_daily_seeds(fixture)
			_check_classic_0001(fixture)
			_check_golden_vectors(fixture)
			_check_ring_mask(fixture)
			if run_bulk:
				_check_bulk_seeded_solvability()
				_check_bulk_masked_seeds()
				_check_full_mask_equals_no_mask()
				_check_d4_symmetry_generated()
				_check_capacity_repeatability()
				_check_daily_retry_2027_2029()

	var elapsed_ms: int = Time.get_ticks_msec() - t_start
	print("VALIDATE_LEVELS DONE: FAILURES=%d ELAPSED_MS=%d" % [_failures, elapsed_ms])
	quit(0 if _failures == 0 else 1)


func _report(ok: bool, message: String) -> void:
	if ok:
		print("[PASS] %s" % message)
	else:
		_failures += 1
		print("[FAIL] %s" % message)


func _load_json_capped(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var file_len: int = int(file.get_length())
	if file_len <= 0 or file_len > BoardConfig.MAX_JSON_BYTES:
		file.close()
		return {}
	var bytes: PackedByteArray = file.get_buffer(file_len)
	file.close()
	var text: String = bytes.get_string_from_utf8()
	if text.is_empty():
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return {}
	return parsed as Dictionary


func _check_external_level(path: String) -> void:
	var raw: Dictionary = _load_json_capped(path)
	if raw.is_empty():
		_report(false, "external level missing/invalid/exceeds MAX_JSON_BYTES: %s" % path)
		return
	var errors: PackedStringArray = Validator.validate_dict(raw)
	if not errors.is_empty():
		_report(false, "external level %s invalid: %s" % [path, ", ".join(errors)])
		return
	var data: BoardData = BoardData.from_dict(raw)
	var analysis: Dictionary = Solver.analyse(data)
	var ok: bool = (
		bool(analysis["ok"])
		and Solver.verify_replay(data, analysis["order"] as PackedInt32Array)
	)
	_report(
		ok,
		"external level %s valid (arrows=%d, free=%d, depth=%d)" % [
			path,
			data.arrows.size(),
			int(analysis["free"]),
			int(analysis["depth"]),
		]
	)


func _check_rng_and_daily_seeds(fixture: Dictionary) -> void:
	var expected_s1: Array = fixture["xorshift_seed1_first10"] as Array
	var r1: Rng = Rng.new(1)
	var s1_ok: bool = true
	for i: int in range(expected_s1.size()):
		if r1.next_u32() != int(expected_s1[i]):
			s1_ok = false
			break
	_report(s1_ok, "RNG seed 1 first %d outputs" % expected_s1.size())

	var expected_s0: Array = fixture["xorshift_seed0_first5"] as Array
	var r0: Rng = Rng.new(0)
	var r_gold: Rng = Rng.new(Rng.SEED_ZERO_REPLACEMENT)
	var s0_ok: bool = true
	for i: int in range(expected_s0.size()):
		var v0: int = r0.next_u32()
		var vg: int = r_gold.next_u32()
		if v0 != int(expected_s0[i]) or v0 != vg:
			s0_ok = false
			break
	_report(s0_ok, "RNG seed 0 == 0x9E3779B9 first %d outputs" % expected_s0.size())

	var daily_seeds: Dictionary = fixture["daily_seeds"] as Dictionary
	var ds_ok: bool = true
	for date_key: Variant in daily_seeds.keys():
		var date_str: String = String(date_key)
		var entry: Dictionary = daily_seeds[date_str] as Dictionary
		var got: int = Rng.daily_seed(date_str)
		if got != int(entry["seed_dec"]):
			ds_ok = false
			_report(false, "daily_seed(%s) got=%d expected=%d" % [
				date_str,
				got,
				int(entry["seed_dec"]),
			])
	if ds_ok:
		_report(true, "daily_seed matches %d reference dates" % daily_seeds.size())


func _check_classic_0001(fixture: Dictionary) -> void:
	var c: Dictionary = fixture["classic_0001"] as Dictionary
	var data: BoardData = BoardData.new()
	data.size = Vector2i(int(c["w"]), int(c["h"]))
	var raw_arrows: Array = c["arrows"] as Array
	for idx: int in range(raw_arrows.size()):
		var cells: Array[Vector2i] = []
		for pair_var: Variant in raw_arrows[idx] as Array:
			var pair: Array = pair_var as Array
			cells.append(Vector2i(int(pair[0]), int(pair[1])))
		data.arrows.append(ArrowData.new(idx, cells))

	var errors: PackedStringArray = Validator.validate(data)
	var analysis: Dictionary = Solver.analyse(data)
	var expected_analysis: Dictionary = c["analysis"] as Dictionary
	var order_ok: bool = _packed_eq_array(
		analysis["order"] as PackedInt32Array,
		expected_analysis["order"] as Array
	)
	var ok: bool = (
		errors.is_empty()
		and BoardConfig.content_hash(data) == String(c["content_hash"])
		and BoardConfig.shape_key(data) == String(c["shape_key"])
		and bool(analysis["ok"]) == bool(expected_analysis["ok"])
		and int(analysis["free"]) == int(expected_analysis["free"])
		and int(analysis["depth"]) == int(expected_analysis["depth"])
		and order_ok
		and Solver.verify_replay(data, analysis["order"] as PackedInt32Array)
	)
	_report(ok, "classic_0001 content_hash, shape_key, analysis, replay")


func _check_golden_vectors(fixture: Dictionary) -> void:
	var vectors: Dictionary = fixture["generator_vectors"] as Dictionary
	for name: String in ["tiny", "mid", "daily", "capacity"]:
		var v: Dictionary = vectors[name] as Dictionary
		var t0: int = Time.get_ticks_msec()
		var size: Vector2i = Vector2i(int(v["w"]), int(v["h"]))
		var seed_val: int = int(v["seed"])
		var target: int = int(v["target"])
		var lmin: int = int(v["lmin"])
		var lmax: int = int(v["lmax"])

		var placed: BoardData = Generator.place(seed_val, size, target, lmin, lmax)
		var pa: Dictionary = Solver.analyse(placed)
		var placed_ok: bool = (
			placed.arrows.size() == int(v["placed_count"])
			and int(pa["free"]) == int(v["placed_free"])
			and int(pa["depth"]) == int(v["placed_depth"])
			and BoardConfig.vector_digest(placed) == String(v["placed_digest"])
		)

		var h_res: Dictionary = Generator.harden(placed, 3, "latest")
		var hardened: BoardData = h_res["board"] as BoardData
		var ha: Dictionary = Solver.analyse(hardened)
		var errors: PackedStringArray = Validator.validate(hardened)
		var replay_ok: bool = Solver.verify_replay(hardened, ha["order"] as PackedInt32Array)
		var hard_ok: bool = (
			hardened.arrows.size() == int(v["hardened_count"])
			and int(ha["free"]) == int(v["hardened_free"])
			and int(ha["depth"]) == int(v["hardened_depth"])
			and BoardConfig.vector_digest(hardened) == String(v["hardened_digest"])
			and BoardConfig.shape_key(hardened) == String(v["hardened_shape_key"])
			and _packed_eq_array(
				h_res["flipped_ids"] as PackedInt32Array,
				v["flipped_arrow_ids"] as Array
			)
			and _packed_eq_array(ha["order"] as PackedInt32Array, v["hardened_order"] as Array)
			and errors.is_empty()
			and replay_ok
		)

		var f_res: Dictionary = Generator.harden(placed, 3, "first")
		var f_board: BoardData = f_res["board"] as BoardData
		var fa: Dictionary = Solver.analyse(f_board)
		var first_ok: bool = (
			int(fa["free"]) == int(v["baseline_first_free"])
			and int(fa["depth"]) == int(v["baseline_first_depth"])
			and BoardConfig.vector_digest(f_board) == String(v["baseline_first_digest"])
		)

		var dt: int = Time.get_ticks_msec() - t0
		_report(
			placed_ok and hard_ok and first_ok,
			"golden %s: n=%d free=%d depth=%d flips=%d (%d ms)" % [
				name,
				hardened.arrows.size(),
				int(ha["free"]),
				int(ha["depth"]),
				(h_res["flipped_ids"] as PackedInt32Array).size(),
				dt,
			]
		)


func _check_ring_mask(fixture: Dictionary) -> void:
	var rm: Dictionary = fixture["ring_mask"] as Dictionary
	var w: int = int(rm["w"])
	var h: int = int(rm["h"])
	var mask: Dictionary = _build_ring_mask(w, h)
	var t0: int = Time.get_ticks_msec()
	var board: BoardData = Generator.generate(
		int(rm["seed"]),
		Vector2i(w, h),
		int(rm["target"]),
		int(rm["lmin"]),
		int(rm["lmax"]),
		mask
	)
	var analysis: Dictionary = Solver.analyse(board)
	var errors: PackedStringArray = Validator.validate(board)
	var replay_ok: bool = Solver.verify_replay(board, analysis["order"] as PackedInt32Array)
	var inside_ok: bool = _all_cells_in_mask(board, mask)
	var ok: bool = (
		mask.size() == int(rm["mask_cell_count"])
		and board.arrows.size() == int(rm["arrow_count"])
		and int(analysis["free"]) == int(rm["free"])
		and int(analysis["depth"]) == int(rm["depth"])
		and BoardConfig.vector_digest(board) == String(rm["digest_without_mask"])
		and BoardConfig.content_hash(board) == String(rm["digest_with_mask"])
		and BoardConfig.shape_key(board) == String(rm["shape_key"])
		and errors.is_empty()
		and replay_ok
		and inside_ok
	)
	var dt: int = Time.get_ticks_msec() - t0
	_report(
		ok,
		"ring_mask 14x14: mask=%d arrows=%d free=%d depth=%d (%d ms)" % [
			mask.size(),
			board.arrows.size(),
			int(analysis["free"]),
			int(analysis["depth"]),
			dt,
		]
	)


func _check_bulk_seeded_solvability() -> void:
	var t0: int = Time.get_ticks_msec()
	var bad: int = 0
	var empty_count: int = 0
	for s: int in range(1, BULK_SEEDS + 1):
		var size: Vector2i = Vector2i(4 + (s % 9), 4 + (s % 11))
		var target: int = 4 + (s % 20)
		var board: BoardData = Generator.generate(s, size, target, 2, 6)
		if board.arrows.is_empty():
			empty_count += 1
			bad += 1
			continue
		var analysis: Dictionary = Solver.analyse(board)
		var errors: PackedStringArray = Validator.validate(board)
		if not bool(analysis["ok"]) or not errors.is_empty():
			bad += 1
	var dt: int = Time.get_ticks_msec() - t0
	_report(
		bad == 0,
		"bulk %d seeds valid & solvable (bad=%d, empty=%d, %d ms)" % [
			BULK_SEEDS,
			bad,
			empty_count,
			dt,
		]
	)


func _check_bulk_masked_seeds() -> void:
	var t0: int = Time.get_ticks_msec()
	var mask: Dictionary = _build_ring_mask(14, 14)
	var bad: int = 0
	var min_n: int = 9999
	var max_n: int = 0
	for s: int in range(1, BULK_MASKED_SEEDS + 1):
		var board: BoardData = Generator.generate(s, Vector2i(14, 14), 40, 2, 6, mask)
		var n: int = board.arrows.size()
		if n < min_n:
			min_n = n
		if n > max_n:
			max_n = n
		var errors: PackedStringArray = Validator.validate(board)
		if n == 0 or not errors.is_empty() or not _all_cells_in_mask(board, mask):
			bad += 1
	var dt: int = Time.get_ticks_msec() - t0
	_report(
		bad == 0,
		"T-43 bulk %d masked seeds (arrows=%d..%d, bad=%d, %d ms)" % [
			BULK_MASKED_SEEDS,
			min_n,
			max_n,
			bad,
			dt,
		]
	)


func _check_full_mask_equals_no_mask() -> void:
	var t0: int = Time.get_ticks_msec()
	var size: Vector2i = Vector2i(10, 14)
	var full_mask: Dictionary = {}
	for y: int in range(size.y):
		for x: int in range(size.x):
			full_mask[Vector2i(x, y)] = true
	var bad: int = 0
	for s: int in range(1, FULL_MASK_SEEDS + 1):
		var a: BoardData = Generator.generate(s, size, 35, 2, 7)
		var b: BoardData = Generator.generate(s, size, 35, 2, 7, full_mask)
		if (
			BoardConfig.vector_digest(a) != BoardConfig.vector_digest(b)
			or BoardConfig.content_hash(a) != BoardConfig.content_hash(b)
		):
			bad += 1
	var dt: int = Time.get_ticks_msec() - t0
	_report(bad == 0, "full mask == no mask across %d seeds (%d ms)" % [FULL_MASK_SEEDS, dt])


func _check_d4_symmetry_generated() -> void:
	var t0: int = Time.get_ticks_msec()
	var size: Vector2i = Vector2i(8, 11)
	var bad: int = 0
	for s: int in range(1, D4_LEVELS + 1):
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
				bad += 1
				break
	var dt: int = Time.get_ticks_msec() - t0
	_report(bad == 0, "T-44 D4 8-symmetry across %d generated levels (%d ms)" % [D4_LEVELS, dt])


func _check_capacity_repeatability() -> void:
	var t0: int = Time.get_ticks_msec()
	var counts: Array[int] = []
	var reached_200: int = 0
	var bad: int = 0
	for s: int in range(1, CAPACITY_SEEDS + 1):
		var res: Dictionary = Generator.generate_validated(s, Vector2i(30, 40), 200, 2, 3)
		var board: BoardData = res["board"] as BoardData
		var n: int = board.arrows.size()
		counts.append(n)
		if n == 200:
			reached_200 += 1
		if not bool(res["valid"]):
			bad += 1
	counts.sort()
	var min_c: int = counts[0]
	var max_c: int = counts[counts.size() - 1]
	var med_c: float = (counts[9] + counts[10]) / 2.0
	var dt: int = Time.get_ticks_msec() - t0
	_report(
		bad == 0,
		"capacity 30x40 lmax=3 %d seeds: min=%d median=%.1f max=%d eq200=%d/%d (%d ms)" % [
			CAPACITY_SEEDS,
			min_c,
			med_c,
			max_c,
			reached_200,
			CAPACITY_SEEDS,
			dt,
		]
	)


func _check_daily_retry_2027_2029() -> void:
	var t0: int = Time.get_ticks_msec()
	var days_in_month: Array[int] = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	var date_count: int = 0
	var first_seed_under_18: int = 0
	var worst_tries: int = 1
	var failed_all_20: int = 0
	var min_first_arrows: int = 999
	for year: int in [2027, 2028, 2029]:
		var is_leap: bool = (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0)
		for month: int in range(1, 13):
			var dim: int = days_in_month[month - 1]
			if month == 2 and is_leap:
				dim = 29
			for day: int in range(1, dim + 1):
				date_count += 1
				var iso: String = "%04d-%02d-%02d" % [year, month, day]
				var base_seed: int = Rng.daily_seed(iso)
				var solved_try: int = 0
				for i: int in range(DAILY_MAX_TRIES):
					var seed_try: int = (base_seed + i) & Rng.MASK32
					var board: BoardData = Generator.generate(
						seed_try, Vector2i(10, 14), 35, 2, 7
					)
					var n: int = board.arrows.size()
					if i == 0:
						if n < min_first_arrows:
							min_first_arrows = n
						if n < DAILY_MIN_ARROWS:
							first_seed_under_18 += 1
					if n >= DAILY_MIN_ARROWS:
						solved_try = i + 1
						break
				if solved_try == 0:
					failed_all_20 += 1
				elif solved_try > worst_tries:
					worst_tries = solved_try
	var dt: int = Time.get_ticks_msec() - t0
	_report(
		failed_all_20 == 0,
		"daily 2027-2029 (%d dates): min_first=%d under18=%d worst_tries=%d fail20=%d (%d ms)" % [
			date_count,
			min_first_arrows,
			first_seed_under_18,
			worst_tries,
			failed_all_20,
			dt,
		]
	)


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
	if not base.mask.is_empty():
		for key: Variant in base.mask.keys():
			if key is Vector2i and bool(base.mask[key]):
				out.mask[_transform_cell(key as Vector2i, w, h, t)] = true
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
