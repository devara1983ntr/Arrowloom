extends Node
## Atomic JSON save service with strict schema v1 validation and recovery.
## Registered as the `SaveService` autoload in project.godot (class_name is
## intentionally omitted because Godot 4 rejects a class_name matching its
## autoload singleton name). Supports isolated target paths via static helpers
## so headless tests never touch the real user save.

const DEFAULT_SAVE_PATH: String = "user://save.json"
const NOTICE_NONE: String = ""
const NOTICE_BACKUP_RESTORED: String = "backup_restored"
const NOTICE_SAVE_RESET: String = "save_reset"
const NOTICE_UPDATE_NEEDED: String = "update_needed"
const VALID_THEMES: Array[String] = ["system", "light", "dark"]

var save_path: String = DEFAULT_SAVE_PATH
var last_recovery_notice: String = NOTICE_NONE


func get_last_recovery_notice() -> String:
	return last_recovery_notice


func load_save() -> Dictionary:
	var result: Dictionary = load_save_from_path(save_path)
	last_recovery_notice = String(result["notice"])
	return result["data"] as Dictionary


func write_save(d: Dictionary) -> Error:
	return write_save_to_path(save_path, d)


func set_classic_session(session_dict: Variant) -> Error:
	var current: Dictionary = load_save()
	if current.is_empty():
		return ERR_UNAVAILABLE
	current["classic_session"] = session_dict
	return write_save(current)


func set_daily_session(session_dict: Variant) -> Error:
	var current: Dictionary = load_save()
	if current.is_empty():
		return ERR_UNAVAILABLE
	var daily_dict: Dictionary = current["daily"] as Dictionary
	daily_dict["session"] = session_dict
	return write_save(current)


func clear_classic_session() -> Error:
	return set_classic_session(null)


func clear_daily_session() -> Error:
	return set_daily_session(null)


static func create_default_save() -> Dictionary:
	return {
		"schema": BoardConfig.SCHEMA_VERSION,
		"unlocked": 1,
		"levels": {},
		"daily": {
			"completed": [],
			"session": null,
		},
		"classic_session": null,
		"settings": {
			"theme": "system",
			"sound": true,
			"volume": 0.8,
			"haptics": true,
			"reduced_motion": false,
			"colour": false,
			"grid": false,
		},
		"stats": {
			"removed": 0,
			"blocked": 0,
			"hints": 0,
			"completed": 0,
			"attempts": 0,
		},
		"tutorial_done": false,
	}


static func load_save_from_path(target_path: String) -> Dictionary:
	var bak_path: String = target_path + ".bak"
	var main_exists: bool = FileAccess.file_exists(target_path)
	var bak_exists: bool = FileAccess.file_exists(bak_path)

	if main_exists:
		var main_read: Dictionary = _read_json_file(target_path)
		if bool(main_read["ok"]):
			var parsed: Variant = main_read["data"]
			if _is_newer_schema(parsed):
				return {"data": {}, "notice": NOTICE_UPDATE_NEEDED}
			if validate_save_dict(parsed):
				return {
					"data": _normalize_save_dict(parsed as Dictionary),
					"notice": NOTICE_NONE,
				}

	if bak_exists:
		var bak_read: Dictionary = _read_json_file(bak_path)
		if bool(bak_read["ok"]):
			var bak_parsed: Variant = bak_read["data"]
			if _is_newer_schema(bak_parsed):
				return {"data": {}, "notice": NOTICE_UPDATE_NEEDED}
			if validate_save_dict(bak_parsed):
				return {
					"data": _normalize_save_dict(bak_parsed as Dictionary),
					"notice": NOTICE_BACKUP_RESTORED,
				}

	if not main_exists and not bak_exists:
		return {"data": create_default_save(), "notice": NOTICE_NONE}

	var timestamp: int = int(Time.get_unix_time_from_system())
	if main_exists:
		_quarantine_corrupt_file(target_path, timestamp)
	if bak_exists:
		_quarantine_corrupt_file(bak_path, timestamp)
	return {"data": create_default_save(), "notice": NOTICE_SAVE_RESET}


## Atomic write protocol: tmp -> flush/close -> readback verify -> backup valid main -> rename.
static func write_save_to_path(target_path: String, d: Dictionary) -> Error:
	var err: Error = OK
	var global_target: String = ProjectSettings.globalize_path(target_path)
	var parent_dir: String = global_target.get_base_dir()
	var tmp_path: String = target_path + ".tmp"
	var bytes: PackedByteArray = PackedByteArray()

	if not validate_save_dict(d):
		err = ERR_INVALID_DATA
	elif _should_refuse_newer_schema(target_path):
		err = ERR_UNAVAILABLE
	else:
		bytes = BoardConfig.compact_json(d).to_utf8_buffer()
		if bytes.size() > BoardConfig.MAX_JSON_BYTES:
			err = ERR_PARAMETER_RANGE_ERROR
		elif not parent_dir.is_empty() and not DirAccess.dir_exists_absolute(parent_dir):
			err = DirAccess.make_dir_recursive_absolute(parent_dir)

	if err == OK:
		err = _write_and_verify_tmp(tmp_path, bytes)
	if err == OK:
		err = _backup_existing_if_valid(target_path)
		if err != OK:
			_remove_file_if_exists(tmp_path)
	if err == OK:
		err = DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), global_target)
		if err != OK:
			_remove_file_if_exists(tmp_path)
	return err


static func _should_refuse_newer_schema(target_path: String) -> bool:
	if FileAccess.file_exists(target_path):
		var main_read: Dictionary = _read_json_file(target_path)
		if bool(main_read["ok"]):
			if _is_newer_schema(main_read["data"]):
				return true
			if validate_save_dict(main_read["data"]):
				return false
	return _has_newer_schema_file(target_path + ".bak")


static func _has_newer_schema_file(path: String) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var check: Dictionary = _read_json_file(path)
	return bool(check["ok"]) and _is_newer_schema(check["data"])


static func _write_and_verify_tmp(tmp_path: String, bytes: PackedByteArray) -> Error:
	var err: Error = OK
	var tmp_write: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if tmp_write == null:
		return FileAccess.get_open_error()
	tmp_write.store_buffer(bytes)
	tmp_write.flush()
	err = tmp_write.get_error()
	tmp_write.close()
	if err == OK:
		var verify_read: Dictionary = _read_json_file(tmp_path)
		if not bool(verify_read["ok"]) or not validate_save_dict(verify_read["data"]):
			err = ERR_FILE_CORRUPT
	if err != OK:
		_remove_file_if_exists(tmp_path)
	return err


static func _backup_existing_if_valid(target_path: String) -> Error:
	if not FileAccess.file_exists(target_path):
		return OK
	var old_read: Dictionary = _read_json_file(target_path)
	if not bool(old_read["ok"]) or not validate_save_dict(old_read["data"]):
		return OK
	var old_bytes: PackedByteArray = old_read["bytes"] as PackedByteArray
	var bak_path: String = target_path + ".bak"
	var bak_tmp_path: String = bak_path + ".tmp"
	var err: Error = _write_and_verify_tmp(bak_tmp_path, old_bytes)
	if err != OK:
		return err
	err = DirAccess.rename_absolute(
		ProjectSettings.globalize_path(bak_tmp_path),
		ProjectSettings.globalize_path(bak_path)
	)
	if err != OK:
		_remove_file_if_exists(bak_tmp_path)
	return err


static func validate_save_dict(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var d: Dictionary = raw as Dictionary
	var required: Array[String] = [
		"schema",
		"unlocked",
		"levels",
		"daily",
		"classic_session",
		"settings",
		"stats",
		"tutorial_done",
	]
	if not _has_required_keys(d, required):
		return false
	var valid_header: bool = (
		_is_int_in_range(d["schema"], BoardConfig.SCHEMA_VERSION, BoardConfig.SCHEMA_VERSION)
		and _is_int_min(d["unlocked"], 1)
		and typeof(d["tutorial_done"]) == TYPE_BOOL
	)
	var valid_classic: bool = (
		d["classic_session"] == null or _validate_classic_session(d["classic_session"])
	)
	return (
		valid_header
		and _validate_levels(d["levels"])
		and _validate_daily(d["daily"])
		and valid_classic
		and _validate_settings(d["settings"])
		and _validate_stats(d["stats"])
	)


static func _has_required_keys(d: Dictionary, required: Array[String]) -> bool:
	for key: String in required:
		if not d.has(key):
			return false
	return true


static func _is_int_min(value: Variant, min_val: int) -> bool:
	var parsed: Variant = BoardConfig.parse_exact_int(value)
	return parsed != null and int(parsed) >= min_val


static func _is_int_in_range(value: Variant, min_val: int, max_val: int) -> bool:
	var parsed: Variant = BoardConfig.parse_exact_int(value)
	return parsed != null and int(parsed) >= min_val and int(parsed) <= max_val


static func _validate_levels(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var levels: Dictionary = raw as Dictionary
	var fields: Array[String] = ["stars", "best_ms", "attempts", "completions", "hints"]
	for raw_key: Variant in levels.keys():
		if not (raw_key is String) or (raw_key as String).is_empty():
			return false
		var entry: Variant = levels[raw_key]
		if not (entry is Dictionary):
			return false
		var ed: Dictionary = entry as Dictionary
		var ok: bool = (
			_has_required_keys(ed, fields)
			and _is_int_in_range(ed["stars"], 0, 3)
			and _is_int_min(ed["best_ms"], 0)
			and _is_int_min(ed["attempts"], 0)
			and _is_int_min(ed["completions"], 0)
			and _is_int_min(ed["hints"], 0)
		)
		if not ok:
			return false
	return true


static func _validate_daily(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var dd: Dictionary = raw as Dictionary
	if not dd.has("completed") or not dd.has("session") or not (dd["completed"] is Array):
		return false
	var ok: bool = true
	var seen_dates: Dictionary = {}
	for item: Variant in dd["completed"] as Array:
		if not (item is String) or not BoardConfig.is_valid_iso_date(item as String):
			ok = false
			break
		var date_str: String = item as String
		if seen_dates.has(date_str):
			ok = false
			break
		seen_dates[date_str] = true
	return ok and (dd["session"] == null or _validate_daily_session(dd["session"]))


static func _validate_classic_session(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var cd: Dictionary = raw as Dictionary
	var required: Array[String] = ["level", "hash", "removed", "hearts", "elapsed_ms"]
	if not _has_required_keys(cd, required):
		return false
	var ok_scalars: bool = (
		cd["level"] is String
		and not (cd["level"] as String).is_empty()
		and (cd["level"] as String).length() <= BoardConfig.MAX_LEVEL_ID_LEN
		and cd["hash"] is String
		and BoardConfig.is_sha256_hex(cd["hash"] as String)
		and _is_int_in_range(cd["hearts"], 0, BoardConfig.INITIAL_HEARTS)
		and _is_int_min(cd["elapsed_ms"], 0)
		and (not cd.has("hints") or _is_int_min(cd["hints"], 0))
	)
	return ok_scalars and _validate_removed_array(cd["removed"], {})


static func _validate_removed_array(raw: Variant, valid_ids: Dictionary) -> bool:
	if not (raw is Array):
		return false
	var seen: Dictionary = {}
	for item: Variant in raw as Array:
		var parsed_id: Variant = BoardConfig.parse_exact_int(item)
		if parsed_id == null:
			return false
		var aid: int = int(parsed_id)
		var id_ok: bool = (aid >= 0) if valid_ids.is_empty() else valid_ids.has(aid)
		if not id_ok or seen.has(aid):
			return false
		seen[aid] = true
	return true


static func _validate_daily_session(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var dd: Dictionary = raw as Dictionary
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
	if not _has_required_keys(dd, required):
		return false
	var ok_scalars: bool = (
		dd["date"] is String
		and BoardConfig.is_valid_iso_date(dd["date"] as String)
		and _is_int_min(dd["generator_version"], 1)
		and _is_int_in_range(dd["seed"], 0, 0xFFFFFFFF)
		and _is_int_in_range(dd["columns"], BoardConfig.MIN_COLS, BoardConfig.MAX_COLS)
		and _is_int_in_range(dd["rows"], BoardConfig.MIN_ROWS, BoardConfig.MAX_ROWS)
		and _is_int_in_range(dd["hearts"], 0, BoardConfig.INITIAL_HEARTS)
		and _is_int_min(dd["elapsed_ms"], 0)
		and (not dd.has("hints") or _is_int_min(dd["hints"], 0))
	)
	if not ok_scalars:
		return false
	var c_val: int = int(BoardConfig.parse_exact_int(dd["columns"]))
	var r_val: int = int(BoardConfig.parse_exact_int(dd["rows"]))
	var mask_res: Variant = _parse_mask_dict(dd.get("mask", null), c_val, r_val)
	if mask_res == null:
		return false
	var valid_ids: Variant = _validate_arrows_get_ids(
		dd["arrows"],
		c_val,
		r_val,
		mask_res as Dictionary
	)
	if valid_ids == null:
		return false
	return _validate_removed_array(dd["removed"], valid_ids as Dictionary)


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


static func _parse_mask_dict(raw_mask: Variant, cols: int, rows: int) -> Variant:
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


static func _validate_single_arrow_id(
	raw_arrow: Variant,
	arrow_count: int,
	cols: int,
	rows: int,
	mask_dict: Dictionary,
	valid_ids: Dictionary
) -> bool:
	if not (raw_arrow is Dictionary):
		return false
	var ad: Dictionary = raw_arrow as Dictionary
	if not ad.has("id") or not ad.has("cells") or not (ad["cells"] is Array):
		return false
	var parsed_id: Variant = BoardConfig.parse_exact_int(ad["id"])
	var raw_cells: Array = ad["cells"] as Array
	if parsed_id == null or raw_cells.size() < BoardConfig.MIN_ARROW_CELLS:
		return false
	var aid: int = int(parsed_id)
	if aid < 0 or aid >= arrow_count or valid_ids.has(aid):
		return false
	valid_ids[aid] = true
	for raw_cell: Variant in raw_cells:
		var cell: Variant = _parse_cell_pair(raw_cell, cols, rows)
		if cell == null or (not mask_dict.is_empty() and not mask_dict.has(cell as Vector2i)):
			return false
	return true


static func _validate_arrows_get_ids(
	raw_arrows: Variant,
	cols: int,
	rows: int,
	mask_dict: Dictionary
) -> Variant:
	if not (raw_arrows is Array):
		return null
	var arrows: Array = raw_arrows as Array
	if arrows.size() < BoardConfig.MIN_ARROWS or arrows.size() > BoardConfig.MAX_ARROWS:
		return null
	var valid_ids: Dictionary = {}
	for raw_arrow: Variant in arrows:
		if not _validate_single_arrow_id(raw_arrow, arrows.size(), cols, rows, mask_dict, valid_ids):
			return null
	return valid_ids


static func _validate_settings(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var sd: Dictionary = raw as Dictionary
	var required: Array[String] = [
		"theme",
		"sound",
		"volume",
		"haptics",
		"reduced_motion",
		"colour",
		"grid",
	]
	if not _has_required_keys(sd, required):
		return false
	var vol_type: int = typeof(sd["volume"])
	var vol_ok: bool = (
		(vol_type == TYPE_INT or vol_type == TYPE_FLOAT)
		and is_finite(float(sd["volume"]))
		and float(sd["volume"]) >= 0.0
		and float(sd["volume"]) <= 1.0
	)
	var bools_ok: bool = (
		typeof(sd["sound"]) == TYPE_BOOL
		and typeof(sd["haptics"]) == TYPE_BOOL
		and typeof(sd["reduced_motion"]) == TYPE_BOOL
		and typeof(sd["colour"]) == TYPE_BOOL
		and typeof(sd["grid"]) == TYPE_BOOL
	)
	return (
		sd["theme"] is String
		and VALID_THEMES.has(sd["theme"] as String)
		and bools_ok
		and vol_ok
	)


static func _validate_stats(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var sd: Dictionary = raw as Dictionary
	for field: String in ["removed", "blocked", "hints", "completed", "attempts"]:
		if not sd.has(field):
			return false
		var val: Variant = BoardConfig.parse_exact_int(sd[field])
		if val == null or int(val) < 0:
			return false
	return true


static func _read_json_file(path: String) -> Dictionary:
	var result: Dictionary = {"ok": false, "data": null, "bytes": PackedByteArray()}
	var file: FileAccess = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return result
	var file_len: int = file.get_length()
	if file_len <= 0 or file_len > BoardConfig.MAX_JSON_BYTES:
		file.close()
		return result
	var bytes: PackedByteArray = file.get_buffer(file_len)
	file.close()
	if bytes.size() != file_len or bytes.size() > BoardConfig.MAX_JSON_BYTES:
		return result
	result["bytes"] = bytes
	if _is_valid_utf8(bytes):
		var text: String = bytes.get_string_from_utf8()
		var parser: JSON = JSON.new()
		if text.to_utf8_buffer() == bytes and parser.parse(text) == OK:
			result["ok"] = true
			result["data"] = parser.data
	return result


static func _is_valid_utf8(bytes: PackedByteArray) -> bool:
	var n: int = bytes.size()
	var i: int = 0
	while i < n:
		var b0: int = bytes[i]
		if b0 <= 0x7F:
			i += 1
		elif b0 >= 0xC2 and b0 <= 0xDF:
			if i + 1 >= n or not _is_utf8_cont(bytes[i + 1]):
				return false
			i += 2
		elif b0 >= 0xE0 and b0 <= 0xEF:
			if not _is_valid_utf8_3byte(bytes, i, n, b0):
				return false
			i += 3
		elif b0 >= 0xF0 and b0 <= 0xF4:
			if not _is_valid_utf8_4byte(bytes, i, n, b0):
				return false
			i += 4
		else:
			return false
	return true


static func _is_utf8_cont(b: int) -> bool:
	return b >= 0x80 and b <= 0xBF


static func _is_valid_utf8_3byte(bytes: PackedByteArray, i: int, n: int, b0: int) -> bool:
	if i + 2 >= n or not _is_utf8_cont(bytes[i + 1]) or not _is_utf8_cont(bytes[i + 2]):
		return false
	if b0 == 0xE0 and bytes[i + 1] < 0xA0:
		return false
	if b0 == 0xED and bytes[i + 1] > 0x9F:
		return false
	return true


static func _is_valid_utf8_4byte(bytes: PackedByteArray, i: int, n: int, b0: int) -> bool:
	if (
		i + 3 >= n
		or not _is_utf8_cont(bytes[i + 1])
		or not _is_utf8_cont(bytes[i + 2])
		or not _is_utf8_cont(bytes[i + 3])
	):
		return false
	if b0 == 0xF0 and bytes[i + 1] < 0x90:
		return false
	if b0 == 0xF4 and bytes[i + 1] > 0x8F:
		return false
	return true


static func _is_newer_schema(raw: Variant) -> bool:
	if not (raw is Dictionary):
		return false
	var d: Dictionary = raw as Dictionary
	if not d.has("schema"):
		return false
	var raw_schema: Variant = d["schema"]
	var t: int = typeof(raw_schema)
	if t == TYPE_INT:
		return int(raw_schema) > BoardConfig.SCHEMA_VERSION
	if t == TYPE_FLOAT:
		var f: float = float(raw_schema)
		return is_finite(f) and floor(f) == f and f > float(BoardConfig.SCHEMA_VERSION)
	return false


static func _quarantine_corrupt_file(path: String, timestamp: int) -> void:
	var global_src: String = ProjectSettings.globalize_path(path)
	var candidate: String = "%s.corrupt.%d" % [global_src, timestamp]
	var suffix: int = 1
	while FileAccess.file_exists(candidate):
		candidate = "%s.corrupt.%d_%d" % [global_src, timestamp, suffix]
		suffix += 1
	DirAccess.rename_absolute(global_src, candidate)


static func _remove_file_if_exists(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


static func _normalize_save_dict(raw: Dictionary) -> Dictionary:
	var out: Dictionary = _normalize_int_tree(raw) as Dictionary
	if out.has("settings") and out["settings"] is Dictionary:
		var settings: Dictionary = out["settings"] as Dictionary
		if settings.has("volume"):
			settings["volume"] = float(settings["volume"])
	return out


static func _normalize_int_tree(value: Variant) -> Variant:
	var t: int = typeof(value)
	if t == TYPE_FLOAT:
		var f: float = float(value)
		if is_finite(f) and floor(f) == f and absf(f) < BoardConfig.MAX_EXACT_FLOAT_INT:
			return int(f)
		return f
	if t == TYPE_ARRAY:
		var out_arr: Array = []
		for item: Variant in value as Array:
			out_arr.append(_normalize_int_tree(item))
		return out_arr
	if t == TYPE_DICTIONARY:
		var out_dict: Dictionary = {}
		var src: Dictionary = value as Dictionary
		for key: Variant in src.keys():
			out_dict[key] = _normalize_int_tree(src[key])
		return out_dict
	return value
