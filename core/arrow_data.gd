class_name ArrowData
extends RefCounted
## Pure data representation of an orthogonal multi-segment arrow.
## Cells are stored in tail -> head order. Zero Node access.

var id: int = -1
var cells: Array[Vector2i] = []


func _init(p_id: int = -1, p_cells: Array[Vector2i] = []) -> void:
	id = p_id
	cells = p_cells.duplicate()


func head() -> Vector2i:
	if cells.is_empty():
		return Vector2i(-1, -1)
	return cells[cells.size() - 1]


func tail() -> Vector2i:
	if cells.is_empty():
		return Vector2i(-1, -1)
	return cells[0]


func direction() -> Vector2i:
	if cells.size() < 2:
		return Vector2i.ZERO
	return cells[cells.size() - 1] - cells[cells.size() - 2]


func exit_ray(board_size: Vector2i) -> Array[Vector2i]:
	var ray_cells: Array[Vector2i] = []
	var dir: Vector2i = direction()
	if dir == Vector2i.ZERO:
		return ray_cells
	if board_size.x <= 0 or board_size.y <= 0:
		return ray_cells
	var current: Vector2i = head() + dir
	while (
		current.x >= 0
		and current.x < board_size.x
		and current.y >= 0
		and current.y < board_size.y
	):
		ray_cells.append(current)
		current += dir
	return ray_cells


func duplicate_copy() -> ArrowData:
	return ArrowData.new(id, cells)


func duplicate_reversed() -> ArrowData:
	var reversed_cells: Array[Vector2i] = []
	reversed_cells.resize(cells.size())
	var last_idx: int = cells.size() - 1
	for i: int in range(cells.size()):
		reversed_cells[i] = cells[last_idx - i]
	return ArrowData.new(id, reversed_cells)
