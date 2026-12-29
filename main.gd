class_name MainStatusScreen
extends Control
## Minimal, honest Phases 0-4 engine status screen.
## Uses only Godot built-in Control nodes and respects Android safe-area insets.
## Contains no player-facing gameplay controls or test-harness UI.

const BASE_MARGIN_PX: int = 24
const APP_TITLE: String = "Arrowloom"
const APP_CREDIT: String = "Jaya Prakash Sahu"
const BUILD_STATUS: String = "Godot 4.8 stable — Core Engine Build (Phases 0–4)"
const DEFERRED_NOTE: String = "Player-facing UI is deferred to Phases 5–11 (not yet implemented)."

@onready var _safe_margin: MarginContainer = $SafeAreaMargin
@onready var _title_label: Label = $SafeAreaMargin/Content/TitleLabel
@onready var _credit_label: Label = $SafeAreaMargin/Content/CreditLabel
@onready var _status_label: Label = $SafeAreaMargin/Content/StatusLabel
@onready var _note_label: Label = $SafeAreaMargin/Content/DeferredNoteLabel


func _ready() -> void:
	_title_label.text = APP_TITLE
	_credit_label.text = APP_CREDIT
	_status_label.text = BUILD_STATUS
	_note_label.text = DEFERRED_NOTE
	_apply_safe_area_insets()
	var viewport: Viewport = get_viewport()
	if viewport != null and not viewport.size_changed.is_connected(_apply_safe_area_insets):
		viewport.size_changed.connect(_apply_safe_area_insets)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED and is_node_ready():
		_apply_safe_area_insets()


func compute_safe_area_margins(
	window_size: Vector2i,
	safe_rect: Rect2i,
	viewport_size: Vector2
) -> Dictionary:
	if window_size.x <= 0 or window_size.y <= 0:
		return _base_margins()
	if safe_rect.size.x <= 0 or safe_rect.size.y <= 0:
		return _base_margins()
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return _base_margins()

	var scale_x: float = viewport_size.x / float(window_size.x)
	var scale_y: float = viewport_size.y / float(window_size.y)

	var inset_left: int = maxi(0, int(ceil(float(safe_rect.position.x) * scale_x)))
	var inset_top: int = maxi(0, int(ceil(float(safe_rect.position.y) * scale_y)))
	var right_px: int = window_size.x - (safe_rect.position.x + safe_rect.size.x)
	var bottom_px: int = window_size.y - (safe_rect.position.y + safe_rect.size.y)
	var inset_right: int = maxi(0, int(ceil(float(right_px) * scale_x)))
	var inset_bottom: int = maxi(0, int(ceil(float(bottom_px) * scale_y)))

	return {
		"left": BASE_MARGIN_PX + inset_left,
		"top": BASE_MARGIN_PX + inset_top,
		"right": BASE_MARGIN_PX + inset_right,
		"bottom": BASE_MARGIN_PX + inset_bottom,
	}


func _base_margins() -> Dictionary:
	return {
		"left": BASE_MARGIN_PX,
		"top": BASE_MARGIN_PX,
		"right": BASE_MARGIN_PX,
		"bottom": BASE_MARGIN_PX,
	}


func _apply_safe_area_insets() -> void:
	if _safe_margin == null:
		return
	var window_size: Vector2i = DisplayServer.window_get_size()
	var safe_rect: Rect2i = DisplayServer.get_display_safe_area()
	var viewport_size: Vector2 = get_viewport_rect().size
	var margins: Dictionary = compute_safe_area_margins(window_size, safe_rect, viewport_size)
	_safe_margin.add_theme_constant_override("margin_left", int(margins["left"]))
	_safe_margin.add_theme_constant_override("margin_top", int(margins["top"]))
	_safe_margin.add_theme_constant_override("margin_right", int(margins["right"]))
	_safe_margin.add_theme_constant_override("margin_bottom", int(margins["bottom"]))
