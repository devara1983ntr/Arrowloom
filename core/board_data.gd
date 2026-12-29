class_name BoardData
extends RefCounted
## Pure data representation of a puzzle board, its arrows, and optional mask.
## Runtime mask maps Vector2i -> true; an empty dictionary means a full board (C-20).
## Zero Node access.

var size: Vector2i = Vector2i.ZERO
var arrows: Array[ArrowData] = []
var mask: Dictionary = {}


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < size.x and cell.y >= 0 and cell.y < size.y


func is_playable(cell: Vector2i) -> bool:
	return in_bounds(cell) and (mask.is_empty() or bool(mask.get(cell, false)))


func playable_cell_count() -> int:
	if size.x <= 0 or size.y <= 0:
		return 0
	if mask.is_empty():
		return size.x * size.y
	var count: int = 0
	for key: Variant in mask.keys():
		if key is Vector2i and bool(mask[key]) and in_bounds(key as Vector2i):
			count += 1
	return count


func has_partial_mask() -> bool:
	if mask.is_empty() or size.x <= 0 or size.y <= 0:
		return false
	return playable_cell_count() < size.x * size.y


func sorted_mask_cells() -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for key: Variant in mask.keys():
		if key is Vector2i and bool(mask[key]):
			result.append(key as Vector2i)
	result.sort_custom(BoardConfig.cell_less_yx)
	return result


func duplicate_copy() -> BoardData:
	var copy: BoardData = BoardData.new()
	copy.size = size
	for arrow: ArrowData in arrows:
		if arrow != null:
			copy.arrows.append(arrow.duplicate_copy())
	copy.mask = mask.duplicate()
	return copy


## Callers MUST run Validator.validate_dict(raw) first before constructing BoardData.
## Empty JSON "mask": [] is rejected by Validator as E_MASK, whereas an empty runtime
## BoardData.mask dictionary means a full unmasked board (C-20).
static func from_dict(d: Dictionary) -> BoardData:
	var data: BoardData = BoardData.new()
	var cols: int = int(d.get("columns", 0))
	var rows: int = int(d.get("rows", 0))
	data.size = Vector2i(cols, rows)

	var raw_mask: Variant = d.get("mask", null)
	if raw_mask is Array:
		data.mask = BoardConfig.mask_from_array(raw_mask as Array)

	var raw_arrows: Variant = d.get("arrows", [])
	if raw_arrows is Array:
		for raw_arrow: Variant in raw_arrows as Array:
			if raw_arrow is Dictionary:
				var arrow_dict: Dictionary = raw_arrow as Dictionary
				var arrow_id: int = int(arrow_dict.get("id", -1))
				var cells: Array[Vector2i] = []
				var raw_cells: Variant = arrow_dict.get("cells", [])
				if raw_cells is Array:
					for raw_cell: Variant in raw_cells as Array:
						if raw_cell is Array and (raw_cell as Array).size() == 2:
							var pair: Array = raw_cell as Array
							cells.append(Vector2i(int(pair[0]), int(pair[1])))
				data.arrows.append(ArrowData.new(arrow_id, cells))
	return data


func to_dict(level_id: String = "", tier: String = "") -> Dictionary:
	var out: Dictionary = {
		"schema": BoardConfig.SCHEMA_VERSION,
	}
	if not level_id.is_empty():
		out["id"] = level_id
	out["columns"] = size.x
	out["rows"] = size.y
	if not tier.is_empty():
		out["tier"] = tier
	if has_partial_mask():
		out["mask"] = BoardConfig.mask_to_array(mask)
	var arrow_list: Array = []
	for arrow: ArrowData in arrows:
		if arrow == null:
			continue
		var cell_list: Array = []
		for cell: Vector2i in arrow.cells:
			cell_list.append([cell.x, cell.y])
		arrow_list.append({
			"id": arrow.id,
			"cells": cell_list,
		})
	out["arrows"] = arrow_list
	return out
