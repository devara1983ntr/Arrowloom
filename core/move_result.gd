class_name MoveResult
extends RefCounted
## Typed result returned by Board.try_exit and Session.tap (C-19).
## Zero Node access.

enum Status { EXITED, BLOCKED, INACTIVE, UNKNOWN_ID, NOT_PLAYING }

var status: Status = Status.UNKNOWN_ID
var arrow_id: int = -1
var blocker_id: int = -1


func _init(
	p_status: Status = Status.UNKNOWN_ID,
	p_arrow_id: int = -1,
	p_blocker_id: int = -1
) -> void:
	status = p_status
	arrow_id = p_arrow_id
	blocker_id = p_blocker_id if p_status == Status.BLOCKED else -1


static func exited(p_arrow_id: int) -> MoveResult:
	return MoveResult.new(Status.EXITED, p_arrow_id, -1)


static func blocked(p_arrow_id: int, p_blocker_id: int) -> MoveResult:
	return MoveResult.new(Status.BLOCKED, p_arrow_id, p_blocker_id)


static func inactive(p_arrow_id: int) -> MoveResult:
	return MoveResult.new(Status.INACTIVE, p_arrow_id, -1)


static func unknown_id(p_arrow_id: int) -> MoveResult:
	return MoveResult.new(Status.UNKNOWN_ID, p_arrow_id, -1)


static func not_playing(p_arrow_id: int = -1) -> MoveResult:
	return MoveResult.new(Status.NOT_PLAYING, p_arrow_id, -1)


func status_name() -> String:
	match status:
		Status.EXITED:
			return "EXITED"
		Status.BLOCKED:
			return "BLOCKED"
		Status.INACTIVE:
			return "INACTIVE"
		Status.UNKNOWN_ID:
			return "UNKNOWN_ID"
		Status.NOT_PLAYING:
			return "NOT_PLAYING"
		_:
			return "UNKNOWN"
