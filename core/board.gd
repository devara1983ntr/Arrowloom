class_name Board
extends RefCounted
## Pure RefCounted runtime puzzle board and occupancy engine (Phase 2).
## Flat occupancy grid indexed by y * width + x:
##   -2 = out-of-mask hole (unplayable, transparent to exit rays)
##   -1 = empty playable cell
##  >=0 = active arrow id
## Zero Node access, zero physics.

const CELL_HOLE: int = -2
const CELL_EMPTY: int = -1

var _data: BoardData = null
var _width: int = 0
var _height: int = 0
var _occ: PackedInt32Array = PackedInt32Array()
var _arrows: Dictionary = {}
var _active: Dictionary = {}
var _active_count: int = 0
var _overlap_pairs: Array[Vector2i] = []


func setup(data: BoardData) -> void:
	_data = null
	_width = 0
	_height = 0
	_occ = PackedInt32Array()
	_arrows = {}
	_active = {}
	_active_count = 0
	_overlap_pairs = []

	if data == null or data.size.x <= 0 or data.size.y <= 0:
		return

	_data = data.duplicate_copy()
	_width = _data.size.x
	_height = _data.size.y
	_occ.resize(_width * _height)

	if _data.mask.is_empty():
		_occ.fill(CELL_EMPTY)
	else:
		_occ.fill(CELL_HOLE)
		for key: Variant in _data.mask.keys():
			if key is Vector2i and bool(_data.mask[key]):
				var cell: Vector2i = key as Vector2i
				if _in_bounds(cell):
					_occ[cell.y * _width + cell.x] = CELL_EMPTY

	var cell_owners: Dictionary = {}
	for arrow: ArrowData in _data.arrows:
		if arrow == null or arrow.id < 0:
			continue
		if _arrows.has(arrow.id):
			continue
		_arrows[arrow.id] = arrow
		_active[arrow.id] = true
		_active_count += 1
		for cell: Vector2i in arrow.cells:
			_record_cell_owner(cell_owners, cell, arrow.id)
			if _in_bounds(cell):
				var idx: int = cell.y * _width + cell.x
				# Preserve first owner in occ on malformed overlapping boards.
				if _occ[idx] == CELL_EMPTY:
					_occ[idx] = arrow.id

	_overlap_pairs = _extract_overlap_pairs(cell_owners)


func arrow_at(cell: Vector2i) -> int:
	if not _in_bounds(cell):
		return CELL_EMPTY
	var val: int = _occ[cell.y * _width + cell.x]
	return val if val >= 0 else CELL_EMPTY


func is_active(id: int) -> bool:
	return bool(_active.get(id, false))


func active_count() -> int:
	return _active_count


func remaining_ids() -> PackedInt32Array:
	var ids: Array[int] = []
	for key: Variant in _active.keys():
		if bool(_active[key]):
			ids.append(int(key))
	ids.sort()
	var out: PackedInt32Array = PackedInt32Array()
	out.resize(ids.size())
	for i: int in range(ids.size()):
		out[i] = ids[i]
	return out


func get_arrow(id: int) -> ArrowData:
	if not _arrows.has(id):
		return null
	return (_arrows[id] as ArrowData).duplicate_copy()


func get_data() -> BoardData:
	if _data == null:
		return null
	return _data.duplicate_copy()


func exit_ray(id: int) -> Array[Vector2i]:
	if not _arrows.has(id):
		return []
	return (_arrows[id] as ArrowData).exit_ray(Vector2i(_width, _height))


func blockers(id: int) -> PackedInt32Array:
	var result: PackedInt32Array = PackedInt32Array()
	if not _arrows.has(id) or not is_active(id):
		return result
	var seen: Dictionary = {}
	var ray: Array[Vector2i] = (_arrows[id] as ArrowData).exit_ray(Vector2i(_width, _height))
	for cell: Vector2i in ray:
		var owner: int = arrow_at(cell)
		if owner >= 0 and owner != id and not seen.has(owner):
			seen[owner] = true
			result.append(owner)
	return result


func has_self_ray(id: int) -> bool:
	if not _arrows.has(id):
		return false
	var arrow: ArrowData = _arrows[id] as ArrowData
	var own_cells: Dictionary = {}
	for cell: Vector2i in arrow.cells:
		own_cells[cell] = true
	var ray: Array[Vector2i] = arrow.exit_ray(Vector2i(_width, _height))
	for ray_cell: Vector2i in ray:
		if own_cells.has(ray_cell):
			return true
	return false


static func has_self_crossing(arrow: ArrowData) -> bool:
	if arrow == null:
		return false
	var seen: Dictionary = {}
	for cell: Vector2i in arrow.cells:
		if seen.has(cell):
			return true
		seen[cell] = true
	return false


func find_overlap_pairs() -> Array[Vector2i]:
	return _overlap_pairs.duplicate()


func has_any_overlap() -> bool:
	return not _overlap_pairs.is_empty()


func try_exit(id: int) -> MoveResult:
	if not _arrows.has(id):
		return MoveResult.unknown_id(id)
	if not is_active(id):
		return MoveResult.inactive(id)
	var hits: PackedInt32Array = blockers(id)
	if not hits.is_empty():
		return MoveResult.blocked(id, hits[0])
	_deactivate_arrow(id)
	return MoveResult.exited(id)


## Removes an active arrow without blocker checks for restoring saved sessions.
func remove_for_restore(id: int) -> bool:
	if not _arrows.has(id) or not is_active(id):
		return false
	_deactivate_arrow(id)
	return true


func _deactivate_arrow(id: int) -> void:
	var arrow: ArrowData = _arrows[id] as ArrowData
	for cell: Vector2i in arrow.cells:
		if _in_bounds(cell):
			var idx: int = cell.y * _width + cell.x
			if _occ[idx] == id:
				_occ[idx] = CELL_EMPTY if _data.is_playable(cell) else CELL_HOLE
	_active[id] = false
	_active_count -= 1


func _in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.x < _width and cell.y >= 0 and cell.y < _height


static func _record_cell_owner(cell_owners: Dictionary, cell: Vector2i, arrow_id: int) -> void:
	if not cell_owners.has(cell):
		var owners: Array[int] = [arrow_id]
		cell_owners[cell] = owners
		return
	var existing: Array[int] = cell_owners[cell] as Array[int]
	if not existing.has(arrow_id):
		existing.append(arrow_id)


static func _extract_overlap_pairs(cell_owners: Dictionary) -> Array[Vector2i]:
	var pair_set: Dictionary = {}
	for key: Variant in cell_owners.keys():
		var owners: Array[int] = cell_owners[key] as Array[int]
		if owners.size() < 2:
			continue
		for i: int in range(owners.size()):
			for j: int in range(i + 1, owners.size()):
				var a: int = owners[i]
				var b: int = owners[j]
				if a == b:
					continue
				var pair: Vector2i = Vector2i(mini(a, b), maxi(a, b))
				pair_set[pair] = true
	var pairs: Array[Vector2i] = []
	for pair_key: Variant in pair_set.keys():
		pairs.append(pair_key as Vector2i)
	pairs.sort_custom(_pair_less)
	return pairs


static func _pair_less(a: Vector2i, b: Vector2i) -> bool:
	if a.x != b.x:
		return a.x < b.x
	return a.y < b.y
