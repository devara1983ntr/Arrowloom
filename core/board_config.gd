class_name BoardConfig
extends RefCounted
## Authoritative board constants, error codes, mask helpers, canonical JSON,
## SHA-256 hashing, vector digest, content hash (C-21), and D4 shape key (C-21).
## Zero Node access.

const SCHEMA_VERSION: int = 1
const MIN_COLS: int = 4
const MAX_COLS: int = 30
const MIN_ROWS: int = 4
const MAX_ROWS: int = 40
const MIN_ARROWS: int = 1
const MAX_ARROWS: int = 200
const MIN_ARROW_CELLS: int = 2
const INITIAL_HEARTS: int = 3
const BLOCKED_TAP_DEBOUNCE_MS: int = 600
const MAX_JSON_BYTES: int = 1048576
const MAX_LEVEL_ID_LEN: int = 128
const MAX_EXACT_FLOAT_INT: float = 9007199254740992.0

const VALID_TIERS: Array[String] = [
	"beginner",
	"easy",
	"normal",
	"hard",
	"expert",
	"master",
]

## Direction order is part of the Generator v1 RNG contract (model.py:4).
const DIRS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
	Vector2i(0, -1),
]

## Validator error codes (ARCHITECTURE.md:142-155, Groups 1-5).
const E_SCHEMA: String = "E_SCHEMA"
const E_SIZE: String = "E_SIZE"
const E_EMPTY: String = "E_EMPTY"
const E_DUPLICATE_ID: String = "E_DUPLICATE_ID"
const E_SHORT: String = "E_SHORT"
const E_BOUNDS: String = "E_BOUNDS"
const E_MASK: String = "E_MASK"
const E_ADJACENT: String = "E_ADJACENT"
const E_SELF_CROSS: String = "E_SELF_CROSS"
const E_OVERLAP: String = "E_OVERLAP"
const E_SELF_RAY: String = "E_SELF_RAY"
const E_UNSOLVABLE: String = "E_UNSOLVABLE"


static func cell_less_yx(a: Vector2i, b: Vector2i) -> bool:
	if a.y != b.y:
		return a.y < b.y
	return a.x < b.x


static func mask_from_array(raw_mask: Array) -> Dictionary:
	var result: Dictionary = {}
	for entry: Variant in raw_mask:
		if entry is Vector2i:
			result[entry as Vector2i] = true
		elif entry is Array and (entry as Array).size() == 2:
			var pair: Array = entry as Array
			result[Vector2i(int(pair[0]), int(pair[1]))] = true
	return result


static func mask_to_array(mask: Dictionary) -> Array:
	var cells: Array[Vector2i] = []
	for key: Variant in mask.keys():
		if key is Vector2i and bool(mask[key]):
			cells.append(key as Vector2i)
	cells.sort_custom(cell_less_yx)
	var out: Array = []
	for cell: Vector2i in cells:
		out.append([cell.x, cell.y])
	return out


## Canonical compact JSON (no whitespace, integer-safe, supports null, sorted dict keys).
static func compact_json(value: Variant) -> String:
	var value_type: int = typeof(value)
	var result: String = ""
	match value_type:
		TYPE_NIL:
			result = "null"
		TYPE_BOOL:
			result = "true" if bool(value) else "false"
		TYPE_INT:
			result = str(int(value))
		TYPE_FLOAT:
			var fval: float = float(value)
			if is_nan(fval) or is_inf(fval):
				result = "null"
			elif fval == 0.0:
				result = "0"
			elif floor(fval) == fval and absf(fval) < MAX_EXACT_FLOAT_INT:
				result = str(int(fval))
			else:
				result = String.num(fval)
		TYPE_STRING, TYPE_STRING_NAME:
			result = _escape_json_string(String(value))
		TYPE_ARRAY:
			var arr: Array = value as Array
			var parts: PackedStringArray = PackedStringArray()
			for item: Variant in arr:
				parts.append(compact_json(item))
			result = "[" + ",".join(parts) + "]"
		TYPE_PACKED_INT32_ARRAY:
			var packed_ints: PackedInt32Array = value as PackedInt32Array
			var int_parts: PackedStringArray = PackedStringArray()
			for item: int in packed_ints:
				int_parts.append(str(item))
			result = "[" + ",".join(int_parts) + "]"
		TYPE_DICTIONARY:
			result = _compact_json_dict(value as Dictionary)
		_:
			result = _escape_json_string(str(value))
	return result


static func _compact_json_dict(dict: Dictionary) -> String:
	var key_entries: Array[Dictionary] = []
	for raw_key: Variant in dict.keys():
		key_entries.append({"k": str(raw_key), "raw": raw_key})
	key_entries.sort_custom(_dict_key_entry_less)
	var entries: PackedStringArray = PackedStringArray()
	for entry: Dictionary in key_entries:
		var key_str: String = String(entry["k"])
		var raw_val: Variant = dict[entry["raw"]]
		entries.append(_escape_json_string(key_str) + ":" + compact_json(raw_val))
	return "{" + ",".join(entries) + "}"


static func _dict_key_entry_less(a: Dictionary, b: Dictionary) -> bool:
	return String(a["k"]) < String(b["k"])


static func _escape_json_string(text: String) -> String:
	var length: int = text.length()
	var needs_escape: bool = false
	for i: int in range(length):
		var code: int = text.unicode_at(i)
		if code < 0x20 or code == 0x22 or code == 0x5C:
			needs_escape = true
			break
	if not needs_escape:
		return "\"" + text + "\""

	var parts: PackedStringArray = PackedStringArray()
	parts.append("\"")
	var chunk_start: int = 0
	for i: int in range(length):
		var code: int = text.unicode_at(i)
		if code >= 0x20 and code != 0x22 and code != 0x5C:
			continue
		if i > chunk_start:
			parts.append(text.substr(chunk_start, i - chunk_start))
		parts.append(_escape_json_code(code))
		chunk_start = i + 1
	if chunk_start < length:
		parts.append(text.substr(chunk_start, length - chunk_start))
	parts.append("\"")
	return "".join(parts)


static func _escape_json_code(code: int) -> String:
	var out: String = ""
	match code:
		0x22:
			out = "\\\""
		0x5C:
			out = "\\\\"
		0x08:
			out = "\\b"
		0x0C:
			out = "\\f"
		0x0A:
			out = "\\n"
		0x0D:
			out = "\\r"
		0x09:
			out = "\\t"
		_:
			out = "\\u%04x" % code
	return out


static func parse_exact_int(value: Variant) -> Variant:
	var t: int = typeof(value)
	if t == TYPE_INT:
		return int(value)
	if t == TYPE_FLOAT:
		var f: float = float(value)
		if is_finite(f) and floor(f) == f and absf(f) < MAX_EXACT_FLOAT_INT:
			return int(f)
	return null


static func is_valid_iso_date(text: String) -> bool:
	if text.length() != 10:
		return false
	if text[4] != "-" or text[7] != "-":
		return false
	for i: int in [0, 1, 2, 3, 5, 6, 8, 9]:
		var code: int = text.unicode_at(i)
		if code < 0x30 or code > 0x39:
			return false
	var year: int = int(text.substr(0, 4))
	var month: int = int(text.substr(5, 2))
	var day: int = int(text.substr(8, 2))
	if year < 1 or month < 1 or month > 12 or day < 1:
		return false
	var max_day: int = 31
	if month == 2:
		var is_leap: bool = (year % 4 == 0 and year % 100 != 0) or (year % 400 == 0)
		max_day = 29 if is_leap else 28
	elif month == 4 or month == 6 or month == 9 or month == 11:
		max_day = 30
	return day <= max_day


static func is_sha256_hex(text: String) -> bool:
	if text.length() != 64:
		return false
	for i: int in range(64):
		var code: int = text.unicode_at(i)
		var is_digit: bool = code >= 0x30 and code <= 0x39
		var is_lower_hex: bool = code >= 0x61 and code <= 0x66
		if not is_digit and not is_lower_hex:
			return false
	return true


static func sha256_hex(text: String) -> String:
	var ctx: HashingContext = HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(text.to_utf8_buffer())
	return ctx.finish().hex_encode().to_lower()


## Golden-vector digest matching model.py:88: SHA-256([W, H, arrows_tail_to_head]).
static func vector_digest(data: BoardData) -> String:
	var arrow_lists: Array = _canonical_arrow_lists(data.arrows)
	var payload: Array = [data.size.x, data.size.y, arrow_lists]
	return sha256_hex(compact_json(payload))


## C-21 content hash: [W, H, arrows] for full/no mask; [W, H, arrows, sorted_mask] if partial.
static func content_hash(data: BoardData) -> String:
	var arrow_lists: Array = _canonical_arrow_lists(data.arrows)
	var payload: Array = [data.size.x, data.size.y, arrow_lists]
	if data.has_partial_mask():
		payload.append(mask_to_array(data.mask))
	return sha256_hex(compact_json(payload))


## C-21 D4 8-symmetry canonical duplicate key matching model.py:89-102.
static func shape_key(data: BoardData) -> String:
	var w: int = data.size.x
	var h: int = data.size.y
	var has_mask: bool = not data.mask.is_empty()
	var smallest: String = ""

	for t: int in range(8):
		var tw: int = w if t < 4 else h
		var th: int = h if t < 4 else w

		var transformed_arrows: Array[Dictionary] = []
		for idx: int in range(data.arrows.size()):
			var arrow: ArrowData = data.arrows[idx]
			var cell_list: Array = []
			for cell: Vector2i in arrow.cells:
				var tc: Vector2i = _transform_cell(cell, w, h, t)
				cell_list.append([tc.x, tc.y])
			var tail_y: int = -1
			var tail_x: int = -1
			if not cell_list.is_empty():
				var first_pair: Array = cell_list[0] as Array
				tail_x = int(first_pair[0])
				tail_y = int(first_pair[1])
			transformed_arrows.append({
				"ty": tail_y,
				"tx": tail_x,
				"idx": idx,
				"cells": cell_list,
			})
		transformed_arrows.sort_custom(_arrow_tail_less)

		var sorted_arrows: Array = []
		for entry: Dictionary in transformed_arrows:
			sorted_arrows.append(entry["cells"])

		var ml: Variant = null
		if has_mask:
			var t_mask: Array[Vector2i] = []
			for key: Variant in data.mask.keys():
				if key is Vector2i and bool(data.mask[key]):
					var tc: Vector2i = _transform_cell(key as Vector2i, w, h, t)
					if tc.x >= 0 and tc.x < tw and tc.y >= 0 and tc.y < th:
						t_mask.append(tc)
			if t_mask.size() != tw * th:
				t_mask.sort_custom(cell_less_yx)
				var ml_arr: Array = []
				for mcell: Vector2i in t_mask:
					ml_arr.append([mcell.x, mcell.y])
				ml = ml_arr

		var form: String = compact_json([tw, th, ml, sorted_arrows])
		if t == 0 or form < smallest:
			smallest = form

	return sha256_hex(smallest)


static func _canonical_arrow_lists(arrows: Array[ArrowData]) -> Array:
	var ordered: Array[ArrowData] = arrows.duplicate()
	ordered.sort_custom(_arrow_id_less)
	var out: Array = []
	for arrow: ArrowData in ordered:
		var cell_list: Array = []
		for cell: Vector2i in arrow.cells:
			cell_list.append([cell.x, cell.y])
		out.append(cell_list)
	return out


static func _arrow_id_less(a: ArrowData, b: ArrowData) -> bool:
	return a.id < b.id


static func _arrow_tail_less(a: Dictionary, b: Dictionary) -> bool:
	var ay: int = int(a["ty"])
	var by: int = int(b["ty"])
	if ay != by:
		return ay < by
	var ax: int = int(a["tx"])
	var bx: int = int(b["tx"])
	if ax != bx:
		return ax < bx
	return int(a["idx"]) < int(b["idx"])


static func _transform_cell(cell: Vector2i, w: int, h: int, t: int) -> Vector2i:
	var x: int = cell.x
	var y: int = cell.y
	var out: Vector2i = cell
	match t:
		0:
			out = Vector2i(x, y)
		1:
			out = Vector2i(w - 1 - x, y)
		2:
			out = Vector2i(x, h - 1 - y)
		3:
			out = Vector2i(w - 1 - x, h - 1 - y)
		4:
			out = Vector2i(y, x)
		5:
			out = Vector2i(h - 1 - y, x)
		6:
			out = Vector2i(y, w - 1 - x)
		7:
			out = Vector2i(h - 1 - y, w - 1 - x)
	return out
