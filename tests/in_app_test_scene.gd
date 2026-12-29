class_name InAppTestScene
extends Control
## C-16 Option A Android-compatible in-app test runner scene.
## Executes the real shared TestSuiteRegistry against production code.
## Excluded from normal player-facing production exports.

const BASE_MARGIN_PX: int = 16
const MIN_TOUCH_TARGET_DP: float = 48.0
const BANNER_TEXT: String = "DEV TEST SCENE (C-16 A) — Excluded from production export"
const INITIAL_SUMMARY: String = "No tests executed yet. Press a button to run real checks."
const COLOR_PASS: Color = Color(0.329412, 0.85098, 0.494118, 1.0)
const COLOR_FAIL: Color = Color(1.0, 0.368627, 0.368627, 1.0)
const COLOR_INFO: Color = Color(0.752941, 0.8, 0.866667, 1.0)

var last_summary: Dictionary = {}

@onready var _safe_margin: MarginContainer = $SafeAreaMargin
@onready var _banner_label: Label = $SafeAreaMargin/Layout/BannerLabel
@onready var _run_button: Button = $SafeAreaMargin/Layout/ButtonRow/RunButton
@onready var _run_fail_button: Button = $SafeAreaMargin/Layout/ButtonRow/RunFailButton
@onready var _summary_label: Label = $SafeAreaMargin/Layout/SummaryLabel
@onready var _results_list: VBoxContainer = $SafeAreaMargin/Layout/ResultsScroll/ResultsList


func _ready() -> void:
	_banner_label.text = BANNER_TEXT
	_summary_label.text = INITIAL_SUMMARY
	_run_button.pressed.connect(_on_run_pressed)
	_run_fail_button.pressed.connect(_on_run_with_fail_pressed)
	_apply_layout_metrics()
	var viewport: Viewport = get_viewport()
	if viewport != null and not viewport.size_changed.is_connected(_apply_layout_metrics):
		viewport.size_changed.connect(_apply_layout_metrics)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_apply_layout_metrics()


func run_suite(include_deliberate_fail: bool) -> Dictionary:
	_clear_results()
	var results: Array[Dictionary] = TestSuiteRegistry.run_all(include_deliberate_fail)
	for entry: Dictionary in results:
		_add_result_row(entry)
	var summary: Dictionary = TestSuiteRegistry.summarize(results)
	last_summary = summary
	var total: int = int(summary["total"])
	var passed: int = int(summary["passed"])
	var failed: int = int(summary["failed"])
	_summary_label.text = "TOTAL=%d  PASSED=%d  FAILED=%d" % [total, passed, failed]
	_summary_label.add_theme_color_override(
		"font_color",
		COLOR_PASS if failed == 0 else COLOR_FAIL
	)
	return summary


func _on_run_pressed() -> void:
	run_suite(false)


func _on_run_with_fail_pressed() -> void:
	run_suite(true)


func _clear_results() -> void:
	for child: Node in _results_list.get_children():
		_results_list.remove_child(child)
		child.free()


func _add_result_row(entry: Dictionary) -> void:
	var passed: bool = bool(entry.get("passed", false))
	var suite_name: String = String(entry.get("suite", "UnknownSuite"))
	var test_name: String = String(entry.get("name", "unknown_test"))
	var message: String = String(entry.get("message", ""))
	var status_tag: String = "PASS" if passed else "FAIL"

	var row: VBoxContainer = VBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 2)

	var header: Label = Label.new()
	header.text = "[%s] %s::%s" % [status_tag, suite_name, test_name]
	header.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	header.add_theme_color_override("font_color", COLOR_PASS if passed else COLOR_FAIL)
	header.add_theme_font_size_override("font_size", 14)

	var detail: Label = Label.new()
	detail.text = message
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_color_override("font_color", COLOR_INFO)
	detail.add_theme_font_size_override("font_size", 12)

	var divider: HSeparator = HSeparator.new()

	row.add_child(header)
	row.add_child(detail)
	row.add_child(divider)
	_results_list.add_child(row)


func _apply_layout_metrics() -> void:
	var window_size: Vector2i = DisplayServer.window_get_size()
	var viewport_size: Vector2 = get_viewport_rect().size
	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()

	var margin_left: int = BASE_MARGIN_PX
	var margin_top: int = BASE_MARGIN_PX
	var margin_right: int = BASE_MARGIN_PX
	var margin_bottom: int = BASE_MARGIN_PX

	if (
		window_size.x > 0
		and window_size.y > 0
		and safe_rect.size.x > 0
		and safe_rect.size.y > 0
		and viewport_size.x > 0.0
		and viewport_size.y > 0.0
	):
		var scale_x: float = viewport_size.x / float(window_size.x)
		var scale_y: float = viewport_size.y / float(window_size.y)
		var right_px: int = window_size.x - (safe_rect.position.x + safe_rect.size.x)
		var bottom_px: int = window_size.y - (safe_rect.position.y + safe_rect.size.y)
		margin_left += maxi(0, int(ceil(float(safe_rect.position.x) * scale_x)))
		margin_top += maxi(0, int(ceil(float(safe_rect.position.y) * scale_y)))
		margin_right += maxi(0, int(ceil(float(right_px) * scale_x)))
		margin_bottom += maxi(0, int(ceil(float(bottom_px) * scale_y)))

	_safe_margin.add_theme_constant_override("margin_left", margin_left)
	_safe_margin.add_theme_constant_override("margin_top", margin_top)
	_safe_margin.add_theme_constant_override("margin_right", margin_right)
	_safe_margin.add_theme_constant_override("margin_bottom", margin_bottom)

	var min_height: float = _compute_min_button_height(window_size, viewport_size)
	_run_button.custom_minimum_size = Vector2(0.0, min_height)
	_run_fail_button.custom_minimum_size = Vector2(0.0, min_height)


func _compute_min_button_height(window_size: Vector2i, viewport_size: Vector2) -> float:
	var dpi: int = DisplayServer.screen_get_dpi()
	if dpi <= 0 or window_size.x < 200 or viewport_size.x <= 0.0:
		return MIN_TOUCH_TARGET_DP
	var px_per_vp: float = float(window_size.x) / viewport_size.x
	var dp_per_vp: float = px_per_vp / (float(dpi) / 160.0)
	if dp_per_vp <= 0.0:
		return MIN_TOUCH_TARGET_DP
	return clampf(ceil(MIN_TOUCH_TARGET_DP / dp_per_vp), MIN_TOUCH_TARGET_DP, 96.0)
