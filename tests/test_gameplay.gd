class_name TestGameplay
extends RefCounted
## Real Phase 2 gameplay engine tests (Board + Session).
## Exercises production core/board.gd and game/session.gd directly with zero mocks.


static func run() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	results.append(_test_t01_four_directions_exit_cleanly())
	results.append(_test_t02_bent_multi_segment_final_direction())
	results.append(_test_t03_blocked_first_blocker_and_dedup())
	results.append(_test_t04_head_on_edge_exits_immediately())
	results.append(_test_t05_bent_body_beside_ray_no_false_block())
	results.append(_test_t08_single_arrow_completion_and_stars())
	results.append(_test_t12_restart_states_and_no_undo_c01())
	results.append(_test_t13_hint_unblocks_most_and_tie_break())
	results.append(_test_t23_hint_on_deadlocked_board())
	results.append(_test_t37_mask_holes_transparent_to_rays())
	results.append(_test_t39_single_heart_rule_c03())
	results.append(_test_t47_all_move_result_statuses())
	results.append(_test_t52_debounce_clock_backward_and_fail())
	results.append(_test_classic_0001_full_replay())
	results.append(_test_overlap_self_crossing_and_self_ray())
	results.append(_test_save_resume_board_sync())
	results.append(_test_board_null_empty_non_contiguous_and_immutability())
	return results


static func _make_result(test_name: String, passed: bool, message: String) -> Dictionary:
	return {
		"suite": "TestGameplay",
		"name": test_name,
		"passed": passed,
		"message": message,
		"is_deliberate_fail": false,
	}


static func _make_board_data(
	size: Vector2i,
	arrows: Array[ArrowData],
	mask: Dictionary = {}
) -> BoardData:
	var data: BoardData = BoardData.new()
	data.size = size
	data.arrows = arrows
	data.mask = mask
	return data


static func _classic_0001_data() -> BoardData:
	var arrows: Array[ArrowData] = [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1)]),
		ArrowData.new(1, [Vector2i(3, 0), Vector2i(3, 1), Vector2i(3, 2)]),
		ArrowData.new(2, [Vector2i(0, 3), Vector2i(0, 4), Vector2i(1, 4)]),
		ArrowData.new(3, [Vector2i(4, 3), Vector2i(3, 3), Vector2i(2, 3)]),
	]
	return _make_board_data(Vector2i(5, 5), arrows)


static func _test_t01_four_directions_exit_cleanly() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var cases: Array[Dictionary] = [
		{"name": "+X", "cells": [Vector2i(1, 2), Vector2i(2, 2)], "dir": Vector2i(1, 0)},
		{"name": "+Y", "cells": [Vector2i(2, 1), Vector2i(2, 2)], "dir": Vector2i(0, 1)},
		{"name": "-X", "cells": [Vector2i(3, 2), Vector2i(2, 2)], "dir": Vector2i(-1, 0)},
		{"name": "-Y", "cells": [Vector2i(2, 3), Vector2i(2, 2)], "dir": Vector2i(0, -1)},
	]
	for idx: int in range(cases.size()):
		var item: Dictionary = cases[idx]
		var cells: Array[Vector2i] = []
		for c: Variant in item["cells"] as Array:
			cells.append(c as Vector2i)
		var arrow: ArrowData = ArrowData.new(idx, cells)
		var expected_dir: Vector2i = item["dir"] as Vector2i
		if arrow.direction() != expected_dir:
			issues.append("%s direction mismatch" % String(item["name"]))
		var board: Board = Board.new()
		board.setup(_make_board_data(Vector2i(5, 5), [arrow]))
		var res: MoveResult = board.try_exit(idx)
		if res.status != MoveResult.Status.EXITED or res.arrow_id != idx:
			issues.append("%s did not exit" % String(item["name"]))
		if board.active_count() != 0 or board.is_active(idx):
			issues.append("%s left active state" % String(item["name"]))
		if board.arrow_at(cells[0]) != -1 or board.arrow_at(cells[1]) != -1:
			issues.append("%s left occupancy behind" % String(item["name"]))
	if issues.is_empty():
		return _make_result("t01_four_directions_exit_cleanly", true, "All 4 dirs exit cleanly")
	return _make_result("t01_four_directions_exit_cleanly", false, "; ".join(issues))


static func _test_t02_bent_multi_segment_final_direction() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Tail at (0,0) -> right -> down -> left -> head at (1,2) facing -X.
	var bent: ArrowData = ArrowData.new(0, [
		Vector2i(0, 0),
		Vector2i(1, 0),
		Vector2i(2, 0),
		Vector2i(2, 1),
		Vector2i(2, 2),
		Vector2i(1, 2),
	])
	# Place a bystander right below (2,0) -> not on final -X ray [(0,2)].
	var bystander_right: ArrowData = ArrowData.new(1, [Vector2i(3, 2), Vector2i(4, 2)])
	var board: Board = Board.new()
	board.setup(_make_board_data(Vector2i(5, 5), [bent, bystander_right]))
	if bent.direction() != Vector2i(-1, 0):
		issues.append("bent final direction should be (-1, 0)")
	if board.exit_ray(0) != [Vector2i(0, 2)]:
		issues.append("bent exit_ray mismatch: %s" % str(board.exit_ray(0)))
	if not board.blockers(0).is_empty():
		issues.append("bystander or bend falsely blocked arrow 0")
	var res: MoveResult = board.try_exit(0)
	if res.status != MoveResult.Status.EXITED or board.active_count() != 1:
		issues.append("bent arrow failed to exit cleanly")
	if not board.is_active(1) or board.arrow_at(Vector2i(2, 2)) != -1:
		issues.append("board occupancy inconsistent after bent arrow exit")
	if issues.is_empty():
		var msg: String = "Bent multi-segment arrow uses final segment direction only"
		return _make_result("t02_bent_multi_segment_final_direction", true, msg)
	return _make_result("t02_bent_multi_segment_final_direction", false, "; ".join(issues))


static func _test_t03_blocked_first_blocker_and_dedup() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Arrow 0 shoots +X along row 2 from head (1,2) -> ray (2,2), (3,2), (4,2), (5,2).
	var shooter: ArrowData = ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)])
	# Arrow 1 wraps across ray at BOTH (2,2) and (4,2).
	var wrapper: ArrowData = ArrowData.new(1, [
		Vector2i(2, 2),
		Vector2i(2, 1),
		Vector2i(3, 1),
		Vector2i(4, 1),
		Vector2i(4, 2),
	])
	# Arrow 2 occupies (5,2) behind wrapper.
	var rear: ArrowData = ArrowData.new(2, [Vector2i(5, 2), Vector2i(5, 3)])
	var board: Board = Board.new()
	board.setup(_make_board_data(Vector2i(6, 5), [shooter, wrapper, rear]))
	var hits: PackedInt32Array = board.blockers(0)
	if hits != PackedInt32Array([1, 2]):
		issues.append("expected deduplicated blockers [1, 2], got %s" % str(hits))
	var res: MoveResult = board.try_exit(0)
	if res.status != MoveResult.Status.BLOCKED or res.arrow_id != 0 or res.blocker_id != 1:
		issues.append("expected BLOCKED(0, 1), got %s(%d,%d)" % [
			res.status_name(), res.arrow_id, res.blocker_id,
		])
	if board.active_count() != 3 or board.arrow_at(Vector2i(1, 2)) != 0:
		issues.append("blocked try_exit must not mutate board")
	if issues.is_empty():
		var msg: String = "Blocked arrow returns first blocker and deduplicates repeated ray hits"
		return _make_result("t03_blocked_first_blocker_and_dedup", true, msg)
	return _make_result("t03_blocked_first_blocker_and_dedup", false, "; ".join(issues))


static func _test_t04_head_on_edge_exits_immediately() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var edge_arrows: Array[ArrowData] = [
		ArrowData.new(0, [Vector2i(3, 0), Vector2i(4, 0)]),
		ArrowData.new(1, [Vector2i(0, 3), Vector2i(0, 4)]),
		ArrowData.new(2, [Vector2i(1, 2), Vector2i(0, 2)]),
		ArrowData.new(3, [Vector2i(2, 1), Vector2i(2, 0)]),
	]
	var board: Board = Board.new()
	board.setup(_make_board_data(Vector2i(5, 5), edge_arrows))
	for aid: int in [0, 1, 2, 3]:
		if not board.exit_ray(aid).is_empty():
			issues.append("edge arrow %d should have empty ray" % aid)
		if not board.blockers(aid).is_empty():
			issues.append("edge arrow %d should have no blockers" % aid)
		if board.try_exit(aid).status != MoveResult.Status.EXITED:
			issues.append("edge arrow %d failed to exit" % aid)
	if board.active_count() != 0:
		issues.append("all edge arrows should be gone")
	if issues.is_empty():
		return _make_result("t04_head_on_edge_exits_immediately", true, "Edge heads exit directly")
	return _make_result("t04_head_on_edge_exits_immediately", false, "; ".join(issues))


static func _test_t05_bent_body_beside_ray_no_false_block() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Arrow 0 shoots +X along row 2: ray (2,2), (3,2), (4,2).
	var a0: ArrowData = ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)])
	# Arrow 1 wraps directly above and below row 2 without touching row 2.
	var a1: ArrowData = ArrowData.new(1, [Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1)])
	var a2: ArrowData = ArrowData.new(2, [Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3)])
	var board: Board = Board.new()
	board.setup(_make_board_data(Vector2i(5, 5), [a0, a1, a2]))
	if not board.blockers(0).is_empty():
		issues.append("adjacent bodies falsely blocked arrow 0")
	if board.try_exit(0).status != MoveResult.Status.EXITED:
		issues.append("arrow 0 should exit unobstructed")
	if issues.is_empty():
		var msg: String = "Bodies adjacent to exit ray do not cause false blocks"
		return _make_result("t05_bent_body_beside_ray_no_false_block", true, msg)
	return _make_result("t05_bent_body_beside_ray_no_false_block", false, "; ".join(issues))


static func _test_t08_single_arrow_completion_and_stars() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	for expected_stars: int in [3, 2, 1]:
		var arrows: Array[ArrowData] = [
			ArrowData.new(0, [Vector2i(0, 0), Vector2i(1, 0)]),
			ArrowData.new(1, [Vector2i(2, 0), Vector2i(2, 1)]),
		]
		var s: Session = Session.new()
		s.set_loaded(_make_board_data(Vector2i(4, 4), arrows), "single_star_%d" % expected_stars)
		var completed_stars: Array[int] = []
		s.completed.connect(func(st: int) -> void: completed_stars.append(st))
		var wrongs_needed: int = 3 - expected_stars
		for w: int in range(wrongs_needed):
			var block_res: MoveResult = s.tap(0, 1000 + w * 1000)
			if block_res.status != MoveResult.Status.BLOCKED:
				issues.append("expected initial block for stars=%d" % expected_stars)
		if s.tap(1, 5000).status != MoveResult.Status.EXITED:
			issues.append("blocker 1 should exit for stars=%d" % expected_stars)
		var last_res: MoveResult = s.tap(0, 5100)
		if last_res.status != MoveResult.Status.EXITED:
			issues.append("final arrow failed to exit for stars=%d" % expected_stars)
		if s.state != Session.State.COMPLETED or s.stars != expected_stars:
			issues.append("expected COMPLETED stars=%d, got state=%d stars=%d" % [
				expected_stars, s.state, s.stars,
			])
		# Idempotent completion: repeat tap returns NOT_PLAYING without extra signal.
		var post: MoveResult = s.tap(0, 6000)
		if post.status != MoveResult.Status.NOT_PLAYING or completed_stars != [expected_stars]:
			issues.append("completion was not idempotent for stars=%d" % expected_stars)
	if issues.is_empty():
		var msg: String = "Completion is idempotent and awards 3/2/1 stars for 3/2/1 hearts"
		return _make_result("t08_single_arrow_completion_and_stars", true, msg)
	return _make_result("t08_single_arrow_completion_and_stars", false, "; ".join(issues))


static func _test_t12_restart_states_and_no_undo_c01() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var s: Session = Session.new()
	if s.has_method("undo"):
		issues.append("C-01 violated: Session must not expose undo()")

	# Restart ignored in LOADING.
	s.restart()
	if s.state != Session.State.LOADING:
		issues.append("restart in LOADING must be ignored")

	var classic: BoardData = _classic_0001_data()
	s.set_loaded(classic, "classic_0001")
	s.tap(2, 100)
	s.tap(0, 200)
	s.tick_elapsed(1500)
	s.hint()
	var state_events: Array[int] = []
	var heart_events: Array[int] = []
	s.state_changed.connect(func(st: Session.State) -> void: state_events.append(st))
	s.hearts_changed.connect(func(h: int) -> void: heart_events.append(h))

	# Restart from PLAYING.
	s.restart()
	if (
		s.state != Session.State.PLAYING
		or s.active_count() != 4
		or not s.removed_ids.is_empty()
		or s.hearts != 3
		or s.elapsed_ms != 0
		or s.hints_used != 0
		or s.stars != 0
		or s.last_blocked_id != -1
		or s.last_blocked_ms != -1
		or s.last_blocked_blocker != -1
		or not s.is_arrow_active(2)
		or heart_events.back() != 3
		or state_events.back() != Session.State.PLAYING
	):
		issues.append("restart from PLAYING failed to reset state")

	# Restart from PAUSED.
	s.tap(2, 1000)
	s.pause()
	s.restart()
	if s.state != Session.State.PLAYING or s.active_count() != 4 or s.hearts != 3:
		issues.append("restart from PAUSED failed")

	# Restart from FAILED.
	s.tap(0, 1000)
	s.tap(0, 1600)
	s.tap(0, 2200)
	if s.state != Session.State.FAILED:
		issues.append("expected FAILED before restart test")
	s.restart()
	if s.state != Session.State.PLAYING or s.active_count() != 4 or s.hearts != 3:
		issues.append("restart from FAILED failed")

	# Restart ignored in COMPLETED.
	for aid: int in [2, 3, 1, 0]:
		s.tap(aid, 3000 + aid)
	if s.state != Session.State.COMPLETED:
		issues.append("expected COMPLETED before ignored restart")
	s.restart()
	if s.state != Session.State.COMPLETED or s.active_count() != 0:
		issues.append("restart in COMPLETED must be ignored")

	# Restart ignored in ERROR.
	s.set_error()
	s.restart()
	if s.state != Session.State.ERROR:
		issues.append("restart in ERROR must be ignored")

	if issues.is_empty():
		var msg: String = "Restart works in PLAYING/PAUSED/FAILED, ignored elsewhere, no undo()"
		return _make_result("t12_restart_states_and_no_undo_c01", true, msg)
	return _make_result("t12_restart_states_and_no_undo_c01", false, "; ".join(issues))


static func _test_t13_hint_unblocks_most_and_tie_break() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Arrow 1 (free, -Y) blocks arrows 0 and 2 (score 2).
	# Arrow 4 (free, -Y) blocks arrow 3 (score 1).
	# Arrow 5 (free, -Y on top edge) blocks nobody (score 0).
	var arrows: Array[ArrowData] = [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(3, 2), Vector2i(3, 1)]),
		ArrowData.new(2, [Vector2i(0, 2), Vector2i(1, 2)]),
		ArrowData.new(3, [Vector2i(3, 3), Vector2i(4, 3)]),
		ArrowData.new(4, [Vector2i(5, 4), Vector2i(5, 3)]),
		ArrowData.new(5, [Vector2i(6, 1), Vector2i(6, 0)]),
	]
	var s: Session = Session.new()
	s.set_loaded(_make_board_data(Vector2i(7, 5), arrows), "hint_score")
	var picked: int = s.hint()
	if picked != 1 or s.hints_used != 1 or s.active_count() != 6 or s.hearts != 3:
		issues.append("expected hint=1 (score 2), got %d hints=%d active=%d hearts=%d" % [
			picked, s.hints_used, s.active_count(), s.hearts,
		])

	# Tie-break: arrows 10 (blocks 30) and 20 (blocks 40) are both free with score 1 -> 10 wins.
	var tie_arrows: Array[ArrowData] = [
		ArrowData.new(20, [Vector2i(4, 1), Vector2i(4, 0)]),
		ArrowData.new(10, [Vector2i(2, 3), Vector2i(2, 4)]),
		ArrowData.new(30, [Vector2i(0, 3), Vector2i(1, 3)]),
		ArrowData.new(40, [Vector2i(2, 1), Vector2i(3, 1)]),
	]
	var s_tie: Session = Session.new()
	s_tie.set_loaded(_make_board_data(Vector2i(5, 5), tie_arrows), "hint_tie")
	var tie_pick: int = s_tie.hint()
	if tie_pick != 10 or s_tie.hints_used != 1:
		issues.append("expected tie-break lowest id=10, got %d hints=%d" % [
			tie_pick, s_tie.hints_used,
		])

	if issues.is_empty():
		var msg: String = "Hint picks max unblocked count (C-24), lowest-id tie-break, non-destructive"
		return _make_result("t13_hint_unblocks_most_and_tie_break", true, msg)
	return _make_result("t13_hint_unblocks_most_and_tie_break", false, "; ".join(issues))


static func _test_t23_hint_on_deadlocked_board() -> Dictionary:
	var arrows: Array[ArrowData] = [
		ArrowData.new(0, [Vector2i(0, 1), Vector2i(1, 1)]),
		ArrowData.new(1, [Vector2i(3, 1), Vector2i(2, 1)]),
	]
	var s: Session = Session.new()
	s.set_loaded(_make_board_data(Vector2i(4, 4), arrows), "deadlock")
	var h: int = s.hint()
	if h == -1 and s.hints_used == 0:
		var msg: String = "Hint returns -1 without incrementing hints_used on deadlock"
		return _make_result("t23_hint_on_deadlocked_board", true, msg)
	return _make_result(
		"t23_hint_on_deadlocked_board", false, "got hint=%d hints_used=%d" % [h, s.hints_used]
	)


static func _test_t37_mask_holes_transparent_to_rays() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var mask: Dictionary = {}
	for y: int in range(5):
		for x: int in range(6):
			if x == 2 and y == 2:
				continue
			if x == 3 and y == 2:
				continue
			mask[Vector2i(x, y)] = true
	var shooter: ArrowData = ArrowData.new(0, [Vector2i(0, 2), Vector2i(1, 2)])
	var target: ArrowData = ArrowData.new(1, [Vector2i(4, 2), Vector2i(5, 2)])
	var board: Board = Board.new()
	board.setup(_make_board_data(Vector2i(6, 5), [shooter, target], mask))
	if board.arrow_at(Vector2i(2, 2)) != -1 or board.arrow_at(Vector2i(3, 2)) != -1:
		issues.append("hole cells must report arrow_at == -1")
	var ray: Array[Vector2i] = board.exit_ray(0)
	if not ray.has(Vector2i(2, 2)) or not ray.has(Vector2i(4, 2)):
		issues.append("exit_ray must cross holes")
	if board.blockers(0) != PackedInt32Array([1]):
		issues.append("arrow 1 behind mask holes must still block arrow 0")
	if board.try_exit(1).status != MoveResult.Status.EXITED:
		issues.append("target arrow 1 failed to exit")
	if board.try_exit(0).status != MoveResult.Status.EXITED:
		issues.append("arrow 0 should exit cleanly through holes after arrow 1 leaves")
	if issues.is_empty():
		var msg: String = "Mask holes (-2) are unplayable and transparent to exit rays"
		return _make_result("t37_mask_holes_transparent_to_rays", true, msg)
	return _make_result("t37_mask_holes_transparent_to_rays", false, "; ".join(issues))


static func _test_t39_single_heart_rule_c03() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = _classic_0001_data()
	var s_normal: Session = Session.new()
	s_normal.set_loaded(classic, "classic_0001")
	var s_tutorial: Session = Session.new()
	s_tutorial.set_loaded(classic, "tutorial_0001")
	var r1: MoveResult = s_normal.tap(0, 100)
	var r2: MoveResult = s_tutorial.tap(0, 100)
	if r1.status != MoveResult.Status.BLOCKED or r2.status != MoveResult.Status.BLOCKED:
		issues.append("expected BLOCKED on both sessions")
	if s_normal.hearts != 2 or s_tutorial.hearts != 2:
		issues.append("expected hearts=2 uniformly (C-03), got %d/%d" % [
			s_normal.hearts, s_tutorial.hearts,
		])
	if issues.is_empty():
		var msg: String = "Single heart rule (C-03): blocked tap deducts 1 heart uniformly"
		return _make_result("t39_single_heart_rule_c03", true, msg)
	return _make_result("t39_single_heart_rule_c03", false, "; ".join(issues))


static func _test_t47_all_move_result_statuses() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = _classic_0001_data()
	var board: Board = Board.new()
	board.setup(classic)
	if board.try_exit(99).status != MoveResult.Status.UNKNOWN_ID:
		issues.append("Board.try_exit(99) should be UNKNOWN_ID")
	if board.try_exit(0).status != MoveResult.Status.BLOCKED:
		issues.append("Board.try_exit(0) should be BLOCKED")
	if board.try_exit(2).status != MoveResult.Status.EXITED:
		issues.append("Board.try_exit(2) should be EXITED")
	if board.try_exit(2).status != MoveResult.Status.INACTIVE:
		issues.append("Board.try_exit(2) repeat should be INACTIVE")

	# Session.tap returns NOT_PLAYING in LOADING, PAUSED, COMPLETED, FAILED, ERROR.
	var s: Session = Session.new()
	if s.tap(2, 0).status != MoveResult.Status.NOT_PLAYING:
		issues.append("Session.tap in LOADING should be NOT_PLAYING")
	s.set_loaded(classic, "classic_0001")
	s.pause()
	if s.tap(2, 100).status != MoveResult.Status.NOT_PLAYING:
		issues.append("Session.tap in PAUSED should be NOT_PLAYING")
	s.resume()
	for aid: int in [2, 3, 1, 0]:
		s.tap(aid, 200 + aid)
	if s.tap(0, 300).status != MoveResult.Status.NOT_PLAYING:
		issues.append("Session.tap in COMPLETED should be NOT_PLAYING")
	s.set_loaded(classic, "classic_0001")
	s.tap(0, 1000)
	s.tap(0, 1600)
	s.tap(0, 2200)
	if s.tap(2, 3000).status != MoveResult.Status.NOT_PLAYING:
		issues.append("Session.tap in FAILED should be NOT_PLAYING")
	s.set_error()
	if s.tap(0, 4000).status != MoveResult.Status.NOT_PLAYING:
		issues.append("Session.tap in ERROR should be NOT_PLAYING")
	if issues.is_empty():
		var msg: String = "All 5 MoveResult statuses exercised; Board never returns NOT_PLAYING"
		return _make_result("t47_all_move_result_statuses", true, msg)
	return _make_result("t47_all_move_result_statuses", false, "; ".join(issues))


static func _test_t52_debounce_clock_backward_and_fail() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var s: Session = Session.new()
	s.set_loaded(_classic_0001_data(), "classic_0001")
	var blocked_events: Array[Vector2i] = []
	var heart_events: Array[int] = []
	var failed_count: Array[int] = [0]
	s.arrow_blocked.connect(func(id: int, b: int) -> void: blocked_events.append(Vector2i(id, b)))
	s.hearts_changed.connect(func(h: int) -> void: heart_events.append(h))
	s.failed.connect(func() -> void: failed_count[0] += 1)

	# First blocked tap at 1000ms deducts heart 3 -> 2.
	var r0: MoveResult = s.tap(0, 1000)
	if r0.status != MoveResult.Status.BLOCKED or r0.blocker_id != 1 or s.hearts != 2:
		issues.append("first blocked tap should deduct heart to 2")
	# Same arrow at +0ms (1000ms) and +599ms (1599ms): debounced, no heart/signal.
	var r_dup0: MoveResult = s.tap(0, 1000)
	var r_dup599: MoveResult = s.tap(0, 1599)
	if (
		r_dup0.status != MoveResult.Status.BLOCKED
		or r_dup0.blocker_id != 1
		or r_dup599.status != MoveResult.Status.BLOCKED
		or r_dup599.blocker_id != 1
		or s.hearts != 2
		or blocked_events.size() != 1
		or heart_events.size() != 1
	):
		issues.append("repeat same arrow within 599ms was not properly debounced")

	# Clock jump backwards to 500ms clears debounce and deducts immediately (2 -> 1).
	var r_back: MoveResult = s.tap(0, 500)
	if r_back.status != MoveResult.Status.BLOCKED or s.hearts != 1 or blocked_events.size() != 2:
		issues.append("clock-backward tap must clear debounce and not lock input")
	# Verify new window anchored at 500ms: 1099ms debounced, 1100ms deducts (1 -> 0).
	s.tap(0, 1099)
	if s.hearts != 1 or blocked_events.size() != 2:
		issues.append("post-backward debounce window at +599ms failed")
	var r_fail: MoveResult = s.tap(0, 1100)
	if (
		r_fail.status != MoveResult.Status.BLOCKED
		or s.hearts != 0
		or s.state != Session.State.FAILED
		or failed_count[0] != 1
	):
		issues.append("tap at +600ms should drop hearts to 0 and emit failed once")
	# Post-fail taps return NOT_PLAYING and never emit failed again.
	if s.tap(2, 2000).status != MoveResult.Status.NOT_PLAYING or failed_count[0] != 1:
		issues.append("FAILED state must lock input and keep failed signal count at 1")

	# Different blocked arrow bypasses debounce immediately.
	var s2: Session = Session.new()
	s2.set_loaded(_classic_0001_data(), "classic_0001")
	s2.tap(0, 1000)
	var r_diff: MoveResult = s2.tap(1, 1100)
	if r_diff.status != MoveResult.Status.BLOCKED or r_diff.blocker_id != 3 or s2.hearts != 1:
		issues.append("different blocked arrow at +100ms must deduct immediately")

	if issues.is_empty():
		var msg: String = "600ms debounce, diff-arrow bypass, clock-backward reset, and FAILED lock OK"
		return _make_result("t52_debounce_clock_backward_and_fail", true, msg)
	return _make_result("t52_debounce_clock_backward_and_fail", false, "; ".join(issues))


static func _test_classic_0001_full_replay() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var s: Session = Session.new()
	s.set_loaded(_classic_0001_data(), "classic_0001")
	var exited_order: Array[int] = []
	s.arrow_exited.connect(func(id: int) -> void: exited_order.append(id))
	var order: Array[int] = [2, 3, 1, 0]
	for i: int in range(order.size()):
		var aid: int = order[i]
		var res: MoveResult = s.tap(aid, 100 + i * 50)
		if res.status != MoveResult.Status.EXITED:
			issues.append("classic_0001 arrow %d failed to exit in order" % aid)
	if exited_order != order or s.removed_ids != order:
		issues.append("classic_0001 exit order mismatch: %s" % str(exited_order))
	if s.state != Session.State.COMPLETED or s.stars != 3 or s.active_count() != 0:
		issues.append("classic_0001 did not complete with 3 stars")
	if issues.is_empty():
		var msg: String = "classic_0001 replay [2, 3, 1, 0] exits all 4 arrows with 3 stars"
		return _make_result("classic_0001_full_replay", true, msg)
	return _make_result("classic_0001_full_replay", false, "; ".join(issues))


static func _test_overlap_self_crossing_and_self_ray() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	# Self-crossing arrow repeats (1,1).
	var self_cross: ArrowData = ArrowData.new(0, [
		Vector2i(1, 1), Vector2i(2, 1), Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 1),
	])
	if not Board.has_self_crossing(self_cross):
		issues.append("has_self_crossing failed to detect repeated cell")
	if Board.has_self_crossing(ArrowData.new(1, [Vector2i(0, 0), Vector2i(1, 0)])):
		issues.append("has_self_crossing false positive")
	if Board.has_self_crossing(null):
		issues.append("has_self_crossing(null) must be false")

	# Self-ray arrow bends back pointing up (-Y) into its own body at (1,0).
	var self_ray_arrow: ArrowData = ArrowData.new(0, [
		Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(2, 1),
		Vector2i(2, 2), Vector2i(1, 2), Vector2i(1, 1),
	])
	var sr_board: Board = Board.new()
	sr_board.setup(_make_board_data(Vector2i(5, 5), [self_ray_arrow]))
	if not sr_board.has_self_ray(0):
		issues.append("has_self_ray failed to detect own cell on exit ray")

	# Overlapping malformed board: arrow 0 owns (2,2) first; arrow 1 overlaps (2,2).
	var ov0: ArrowData = ArrowData.new(0, [Vector2i(1, 2), Vector2i(2, 2)])
	var ov1: ArrowData = ArrowData.new(1, [Vector2i(2, 1), Vector2i(2, 2)])
	var ov2: ArrowData = ArrowData.new(2, [Vector2i(3, 4), Vector2i(4, 4)])
	var ov_board: Board = Board.new()
	ov_board.setup(_make_board_data(Vector2i(5, 5), [ov0, ov1, ov2]))
	if not ov_board.has_any_overlap() or ov_board.find_overlap_pairs() != [Vector2i(0, 1)]:
		issues.append("overlap pairs mismatch: %s" % str(ov_board.find_overlap_pairs()))
	# Guarded clear: removing arrow 1 must NOT wipe (2,2) owned by arrow 0.
	if ov_board.try_exit(1).status != MoveResult.Status.EXITED:
		issues.append("overlapping arrow 1 could not exit")
	if ov_board.arrow_at(Vector2i(2, 2)) != 0:
		issues.append("removing arrow 1 wiped cell (2,2) owned by arrow 0")
	if ov_board.find_overlap_pairs() != [Vector2i(0, 1)]:
		issues.append("overlap pair must stay recorded after arrow removal")

	if issues.is_empty():
		var msg: String = "Overlap, guarded clear, self-crossing, and self-ray helpers verified"
		return _make_result("overlap_self_crossing_and_self_ray", true, msg)
	return _make_result("overlap_self_crossing_and_self_ray", false, "; ".join(issues))


static func _test_save_resume_board_sync() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var classic: BoardData = _classic_0001_data()
	var s1: Session = Session.new()
	s1.set_loaded(classic, "classic_0001")
	s1.tap(2, 100)
	s1.tap(0, 200)
	var saved: Dictionary = s1.to_save_dict()

	var s2: Session = Session.new()
	s2.set_loaded(classic, "classic_0001")
	if not s2.from_save_dict(saved, s1.content_hash):
		issues.append("classic from_save_dict failed")
	if s2.active_count() != 3 or s2.is_arrow_active(2) or s2.hearts != 2:
		issues.append("restored session board state mismatch")
	# Arrow 3 was previously blocked by arrow 2; after restore it must exit freely.
	if s2.get_board().arrow_at(Vector2i(0, 3)) != -1:
		issues.append("saved removed arrow 2 still occupies board")
	if s2.tap(3, 300).status != MoveResult.Status.EXITED:
		issues.append("previously blocked arrow 3 should now be free after restore")

	# Rejecting invalid saved removed_id must leave live board untouched.
	var bad_saved: Dictionary = saved.duplicate(true)
	bad_saved["removed"] = [99]
	if s2.from_save_dict(bad_saved, s1.content_hash):
		issues.append("unknown saved removed id must be rejected")
	if s2.active_count() != 2 or not s2.is_arrow_active(0) or not s2.is_arrow_active(1):
		issues.append("rejected save mutated live board")

	# Restore completed classic save sets COMPLETED + stars matching hearts.
	var comp_saved: Dictionary = {
		"level": "classic_0001",
		"hash": s1.content_hash,
		"removed": [2, 3, 1, 0],
		"hearts": 2,
		"elapsed_ms": 1234,
	}
	var s_comp: Session = Session.new()
	s_comp.set_loaded(classic, "classic_0001")
	if not s_comp.from_save_dict(comp_saved, s1.content_hash):
		issues.append("completed save restore failed")
	if s_comp.state != Session.State.COMPLETED or s_comp.stars != 2 or s_comp.active_count() != 0:
		issues.append("completed save state/stars mismatch")

	# Restore failed classic save locks into FAILED.
	var fail_saved: Dictionary = {
		"level": "classic_0001",
		"hash": s1.content_hash,
		"removed": [2],
		"hearts": 0,
		"elapsed_ms": 500,
	}
	var s_fail: Session = Session.new()
	s_fail.set_loaded(classic, "classic_0001")
	if not s_fail.from_save_dict(fail_saved, s1.content_hash):
		issues.append("failed save restore failed")
	if s_fail.state != Session.State.FAILED or s_fail.active_count() != 3:
		issues.append("failed save state/board mismatch")

	# Daily snapshot rebuilds live board with removed arrows cleared.
	var sd1: Session = Session.new()
	sd1.set_loaded(classic, "daily_2027-01-02", "", true, "2027-01-02", 1, 4285672021)
	sd1.tap(2, 100)
	var sd2: Session = Session.new()
	if not sd2.from_save_dict(sd1.to_save_dict()):
		issues.append("daily snapshot restore failed")
	if sd2.active_count() != 3 or sd2.is_arrow_active(2):
		issues.append("daily restored board mismatch")
	if sd2.tap(3, 200).status != MoveResult.Status.EXITED:
		issues.append("arrow 3 should be free after daily snapshot restore")

	if issues.is_empty():
		var msg: String = "to_save_dict/from_save_dict rebuilds live Board occupancy accurately"
		return _make_result("save_resume_board_sync", true, msg)
	return _make_result("save_resume_board_sync", false, "; ".join(issues))


static func _test_board_null_empty_non_contiguous_and_immutability() -> Dictionary:
	var issues: PackedStringArray = PackedStringArray()
	var null_board: Board = Board.new()
	null_board.setup(null)
	if null_board.active_count() != 0 or null_board.get_data() != null:
		issues.append("null setup should yield empty board")
	if null_board.try_exit(0).status != MoveResult.Status.UNKNOWN_ID:
		issues.append("null board try_exit must return UNKNOWN_ID")

	var empty_data: BoardData = _make_board_data(Vector2i(5, 5), [])
	var empty_board: Board = Board.new()
	empty_board.setup(empty_data)
	if empty_board.active_count() != 0 or not empty_board.remaining_ids().is_empty():
		issues.append("empty arrows board should have 0 active")

	# Non-contiguous IDs [42, 7, 10] sort ascending.
	var nc_data: BoardData = _make_board_data(Vector2i(5, 5), [
		ArrowData.new(42, [Vector2i(0, 0), Vector2i(1, 0)]),
		ArrowData.new(7, [Vector2i(0, 2), Vector2i(1, 2)]),
		ArrowData.new(10, [Vector2i(0, 4), Vector2i(1, 4)]),
	])
	var nc_board: Board = Board.new()
	nc_board.setup(nc_data)
	if nc_board.remaining_ids() != PackedInt32Array([7, 10, 42]):
		issues.append("non-contiguous remaining_ids not sorted ascending")
	# External mutation of source BoardData or returned copies must not corrupt Board.
	nc_data.arrows[0].cells[0] = Vector2i(4, 4)
	var arrow_copy: ArrowData = nc_board.get_arrow(42)
	arrow_copy.cells[0] = Vector2i(3, 3)
	if nc_board.arrow_at(Vector2i(0, 0)) != 42:
		issues.append("Board did not isolate itself from external ArrowData mutations")

	# Session rejects empty-arrow BoardData into ERROR.
	var s_empty: Session = Session.new()
	s_empty.set_loaded(empty_data, "empty")
	if s_empty.state != Session.State.ERROR or s_empty.get_board() != null:
		issues.append("Session.set_loaded with empty arrows must enter ERROR")

	if issues.is_empty():
		var msg: String = "Null/empty boards, non-contiguous IDs, and immutability verified"
		return _make_result("board_null_empty_non_contiguous_and_immutability", true, msg)
	return _make_result(
		"board_null_empty_non_contiguous_and_immutability", false, "; ".join(issues)
	)
