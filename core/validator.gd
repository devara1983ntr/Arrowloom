class_name Validator
extends RefCounted
## Pure RefCounted board and raw-dictionary validator (Phase 3).
## Implements all 5 ordered validation groups and 12 documented error codes
## from ARCHITECTURE.md:140-155 and LEVEL_SYSTEM.md:18-49.
## Returns all failures from the first failing group only.
## Zero external engine scene, physics, render, or network access.


static func validate_dict(raw: Variant) -> PackedStringArray:
	if not (raw is Dictionary):
		return PackedStringArray([BoardConfig.E_SCHEMA])

	var d: Dictionary = raw as Dictionary
	var g1: PackedStringArray = _check_dict_group1(d)
	if not g1.is_empty():
		return g1

	var cols: int = int(BoardConfig.parse_exact_int(d["columns"]))
	var rows: int = int(BoardConfig.parse_exact_int(d["rows"]))
	var g2_info: Dictionary = _check_dict_group2(d, cols, rows)
	var g2_errors: PackedStringArray = g2_info["errors"] as PackedStringArray
	if not g2_errors.is_empty():
		return g2_errors

	var data: BoardData = _build_board_data_from_validated_dict(
		d,
		cols,
		rows,
		g2_info["mask"] as Dictionary
	)
	return _validate_groups_3_to_5(data)


static func validate(data: BoardData) -> PackedStringArray:
	var g1: PackedStringArray = _check_board_group1(data)
	if not g1.is_empty():
		return g1

	var g2: PackedStringArray = _check_board_group2(data)
	if not g2.is_empty():
		return g2

	return _validate_groups_3_to_5(data)


static func _check_dict_group1(d: Dictionary) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()

	if not d.has("schema"):
		_add_error(errors, BoardConfig.E_SCHEMA)
	else:
		var schema_val: Variant = BoardConfig.parse_exact_int(d["schema"])
		if schema_val == null or int(schema_val) != BoardConfig.SCHEMA_VERSION:
			_add_error(errors, BoardConfig.E_SCHEMA)

	if d.has("id"):
		if not (d["id"] is String):
			_add_error(errors, BoardConfig.E_SCHEMA)
		else:
			var level_id: String = d["id"] as String
			if level_id.is_empty() or level_id.length() > BoardConfig.MAX_LEVEL_ID_LEN:
				_add_error(errors, BoardConfig.E_SCHEMA)

	if d.has("tier"):
		if not (d["tier"] is String) or not BoardConfig.VALID_TIERS.has(d["tier"] as String):
			_add_error(errors, BoardConfig.E_SCHEMA)

	_check_dict_dim(d, "columns", BoardConfig.MIN_COLS, BoardConfig.MAX_COLS, errors)
	_check_dict_dim(d, "rows", BoardConfig.MIN_ROWS, BoardConfig.MAX_ROWS, errors)

	if d.has("mask"):
		_check_dict_mask_schema(d["mask"], errors)

	_check_dict_arrows_schema(d, errors)
	return errors


static func _check_dict_dim(
	d: Dictionary,
	key: String,
	min_val: int,
	max_val: int,
	errors: PackedStringArray
) -> void:
	if not d.has(key):
		_add_error(errors, BoardConfig.E_SCHEMA)
		return
	var parsed: Variant = BoardConfig.parse_exact_int(d[key])
	if parsed == null:
		_add_error(errors, BoardConfig.E_SCHEMA)
		return
	var val: int = int(parsed)
	if val < min_val or val > max_val:
		_add_error(errors, BoardConfig.E_SIZE)


static func _check_dict_mask_schema(raw_mask: Variant, errors: PackedStringArray) -> void:
	if not (raw_mask is Array):
		_add_error(errors, BoardConfig.E_SCHEMA)
		return
	for entry: Variant in raw_mask as Array:
		if not _is_exact_cell_pair(entry):
			_add_error(errors, BoardConfig.E_SCHEMA)
			return


static func _check_dict_arrows_schema(d: Dictionary, errors: PackedStringArray) -> void:
	if not d.has("arrows") or not (d["arrows"] is Array):
		_add_error(errors, BoardConfig.E_SCHEMA)
		return
	var raw_arrows: Array = d["arrows"] as Array
	if raw_arrows.is_empty():
		_add_error(errors, BoardConfig.E_EMPTY)
		return
	if raw_arrows.size() > BoardConfig.MAX_ARROWS:
		_add_error(errors, BoardConfig.E_SIZE)
	# Intentional DoS cap: oversized payloads already fail Group 1 with E_SIZE.
	var check_limit: int = mini(raw_arrows.size(), BoardConfig.MAX_ARROWS * 2)
	for i: int in range(check_limit):
		if not _is_valid_arrow_schema(raw_arrows[i]):
			_add_error(errors, BoardConfig.E_SCHEMA)
			return


static func _is_valid_arrow_schema(raw_arrow: Variant) -> bool:
	if not (raw_arrow is Dictionary):
		return false
	var ad: Dictionary = raw_arrow as Dictionary
	if not ad.has("id") or not ad.has("cells"):
		return false
	if BoardConfig.parse_exact_int(ad["id"]) == null:
		return false
	if not (ad["cells"] is Array):
		return false
	for raw_cell: Variant in ad["cells"] as Array:
		if not _is_exact_cell_pair(raw_cell):
			return false
	return true


static func _is_exact_cell_pair(value: Variant) -> bool:
	if not (value is Array) or (value as Array).size() != 2:
		return false
	var pair: Array = value as Array
	return (
		BoardConfig.parse_exact_int(pair[0]) != null
		and BoardConfig.parse_exact_int(pair[1]) != null
	)


static func _check_dict_group2(d: Dictionary, cols: int, rows: int) -> Dictionary:
	var errors: PackedStringArray = PackedStringArray()
	var mask_dict: Dictionary = {}
	var seen_mask_keys: Dictionary = {}
	var has_mask: bool = d.has("mask")

	if has_mask:
		var raw_mask: Array = d["mask"] as Array
		if raw_mask.is_empty():
			_add_error(errors, BoardConfig.E_MASK)
		else:
			for entry: Variant in raw_mask:
				var pair: Array = entry as Array
				var px: int = int(BoardConfig.parse_exact_int(pair[0]))
				var py: int = int(BoardConfig.parse_exact_int(pair[1]))
				var mask_key: String = "%d,%d" % [px, py]
				var in_bounds: bool = _in_rect_i64(px, py, cols, rows)
				if not in_bounds:
					_add_error(errors, BoardConfig.E_BOUNDS)
				if seen_mask_keys.has(mask_key):
					_add_error(errors, BoardConfig.E_MASK)
				else:
					seen_mask_keys[mask_key] = true
					if in_bounds:
						mask_dict[Vector2i(px, py)] = true

	var raw_arrows: Array = d["arrows"] as Array
	var n: int = raw_arrows.size()
	var seen_ids: Dictionary = {}
	for raw_arrow: Variant in raw_arrows:
		var ad: Dictionary = raw_arrow as Dictionary
		var aid: int = int(BoardConfig.parse_exact_int(ad["id"]))
		if aid < 0 or aid >= n or seen_ids.has(aid):
			_add_error(errors, BoardConfig.E_DUPLICATE_ID)
		else:
			seen_ids[aid] = true

		var raw_cells: Array = ad["cells"] as Array
		if raw_cells.size() < BoardConfig.MIN_ARROW_CELLS:
			_add_error(errors, BoardConfig.E_SHORT)
		for raw_cell: Variant in raw_cells:
			var pair: Array = raw_cell as Array
			var px: int = int(BoardConfig.parse_exact_int(pair[0]))
			var py: int = int(BoardConfig.parse_exact_int(pair[1]))
			if not _in_rect_i64(px, py, cols, rows):
				_add_error(errors, BoardConfig.E_BOUNDS)
			elif has_mask and not mask_dict.has(Vector2i(px, py)):
				_add_error(errors, BoardConfig.E_MASK)

	return {"errors": errors, "mask": mask_dict}


static func _build_board_data_from_validated_dict(
	d: Dictionary,
	cols: int,
	rows: int,
	mask_dict: Dictionary
) -> BoardData:
	var data: BoardData = BoardData.new()
	data.size = Vector2i(cols, rows)
	data.mask = mask_dict
	for raw_arrow: Variant in d["arrows"] as Array:
		var ad: Dictionary = raw_arrow as Dictionary
		var aid: int = int(BoardConfig.parse_exact_int(ad["id"]))
		var cells: Array[Vector2i] = []
		for raw_cell: Variant in ad["cells"] as Array:
			cells.append(_pair_to_vec2i(raw_cell as Array))
		data.arrows.append(ArrowData.new(aid, cells))
	return data


static func _check_board_group1(data: BoardData) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()
	if data == null:
		_add_error(errors, BoardConfig.E_SCHEMA)
		return errors

	if (
		data.size.x < BoardConfig.MIN_COLS
		or data.size.x > BoardConfig.MAX_COLS
		or data.size.y < BoardConfig.MIN_ROWS
		or data.size.y > BoardConfig.MAX_ROWS
	):
		_add_error(errors, BoardConfig.E_SIZE)

	if data.arrows.is_empty():
		_add_error(errors, BoardConfig.E_EMPTY)
	elif data.arrows.size() > BoardConfig.MAX_ARROWS:
		_add_error(errors, BoardConfig.E_SIZE)

	for arrow: ArrowData in data.arrows:
		if arrow == null:
			_add_error(errors, BoardConfig.E_SCHEMA)
			break

	for key: Variant in data.mask.keys():
		if not (key is Vector2i) or not (data.mask[key] is bool):
			_add_error(errors, BoardConfig.E_SCHEMA)
			break

	return errors


static func _check_board_group2(data: BoardData) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()
	var cols: int = data.size.x
	var rows: int = data.size.y
	var has_mask: bool = not data.mask.is_empty()

	if has_mask:
		var playable_in_bounds: int = 0
		for key: Variant in data.mask.keys():
			var cell: Vector2i = key as Vector2i
			if not _in_rect(cell, cols, rows):
				_add_error(errors, BoardConfig.E_BOUNDS)
			elif bool(data.mask[key]):
				playable_in_bounds += 1
		if playable_in_bounds == 0:
			_add_error(errors, BoardConfig.E_MASK)

	var n: int = data.arrows.size()
	var seen_ids: Dictionary = {}
	for arrow: ArrowData in data.arrows:
		if arrow.id < 0 or arrow.id >= n or seen_ids.has(arrow.id):
			_add_error(errors, BoardConfig.E_DUPLICATE_ID)
		else:
			seen_ids[arrow.id] = true

		if arrow.cells.size() < BoardConfig.MIN_ARROW_CELLS:
			_add_error(errors, BoardConfig.E_SHORT)

		for cell: Vector2i in arrow.cells:
			if not _in_rect(cell, cols, rows):
				_add_error(errors, BoardConfig.E_BOUNDS)
			elif has_mask and not bool(data.mask.get(cell, false)):
				_add_error(errors, BoardConfig.E_MASK)

	return errors


static func _validate_groups_3_to_5(data: BoardData) -> PackedStringArray:
	var g3: PackedStringArray = _check_group3(data)
	if not g3.is_empty():
		return g3

	var g4: PackedStringArray = _check_group4(data)
	if not g4.is_empty():
		return g4

	return _check_group5(data)


static func _check_group3(data: BoardData) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()
	var global_owner: Dictionary = {}

	for arrow: ArrowData in data.arrows:
		var seen_in_arrow: Dictionary = {}
		for i: int in range(arrow.cells.size()):
			var cell: Vector2i = arrow.cells[i]
			if i > 0:
				var delta: Vector2i = cell - arrow.cells[i - 1]
				if absi(delta.x) + absi(delta.y) != 1:
					_add_error(errors, BoardConfig.E_ADJACENT)
			if seen_in_arrow.has(cell):
				_add_error(errors, BoardConfig.E_SELF_CROSS)
			else:
				seen_in_arrow[cell] = true
			if global_owner.has(cell) and int(global_owner[cell]) != arrow.id:
				_add_error(errors, BoardConfig.E_OVERLAP)
			elif not global_owner.has(cell):
				global_owner[cell] = arrow.id

	return errors


static func _check_group4(data: BoardData) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()
	for arrow: ArrowData in data.arrows:
		var own_cells: Dictionary = {}
		for cell: Vector2i in arrow.cells:
			own_cells[cell] = true
		var ray: Array[Vector2i] = arrow.exit_ray(data.size)
		for ray_cell: Vector2i in ray:
			if own_cells.has(ray_cell):
				_add_error(errors, BoardConfig.E_SELF_RAY)
				break
	return errors


static func _check_group5(data: BoardData) -> PackedStringArray:
	var errors: PackedStringArray = PackedStringArray()
	var analysis: Dictionary = Solver.analyse(data)
	if not bool(analysis["ok"]):
		_add_error(errors, BoardConfig.E_UNSOLVABLE)
		return errors
	if not Solver.verify_replay(data, analysis["order"] as PackedInt32Array):
		_add_error(errors, BoardConfig.E_UNSOLVABLE)
	return errors


## Only call after _check_dict_group2() validates 64-bit coordinates are in bounds.
static func _pair_to_vec2i(pair: Array) -> Vector2i:
	return Vector2i(
		int(BoardConfig.parse_exact_int(pair[0])),
		int(BoardConfig.parse_exact_int(pair[1]))
	)


static func _in_rect_i64(px: int, py: int, cols: int, rows: int) -> bool:
	return px >= 0 and px < cols and py >= 0 and py < rows


static func _in_rect(cell: Vector2i, cols: int, rows: int) -> bool:
	return cell.x >= 0 and cell.x < cols and cell.y >= 0 and cell.y < rows


static func _add_error(errors: PackedStringArray, code: String) -> void:
	if not errors.has(code):
		errors.append(code)
