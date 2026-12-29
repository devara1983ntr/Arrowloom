class_name TestFoundation
extends RefCounted
## Real Phase 0 foundation checks executed against the live Godot 4.8 project.


static func run(include_deliberate_fail: bool = false) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	results.append(_test_engine_is_godot_4_8())
	results.append(_test_project_config_matches_spec())
	results.append(_test_export_presets_enforce_c08_and_c16())
	results.append(_test_main_scene_loads_honestly())
	results.append(_test_safe_area_margin_calculation())
	if include_deliberate_fail:
		results.append(_test_deliberate_fail_t51())
	return results


static func _make_result(
	test_name: String,
	passed: bool,
	message: String,
	is_deliberate_fail: bool = false
) -> Dictionary:
	return {
		"suite": "TestFoundation",
		"name": test_name,
		"passed": passed,
		"message": message,
		"is_deliberate_fail": is_deliberate_fail,
	}


static func _test_engine_is_godot_4_8() -> Dictionary:
	var info: Dictionary = Engine.get_version_info()
	var major: int = int(info.get("major", -1))
	var minor: int = int(info.get("minor", -1))
	var version_str: String = String(info.get("string", "unknown"))
	var ok: bool = major == 4 and minor == 8
	var msg: String = "Engine version is %s" % version_str if ok else (
		"Expected Godot 4.8, got %s" % version_str
	)
	return _make_result("engine_is_godot_4_8", ok, msg)


static func _test_project_config_matches_spec() -> Dictionary:
	var mismatches: PackedStringArray = PackedStringArray()
	_check_eq(mismatches, "application/config/name", "Arrowloom")
	_check_eq(mismatches, "application/run/main_scene", "res://main.tscn")
	_check_eq(mismatches, "display/window/size/viewport_width", 360)
	_check_eq(mismatches, "display/window/size/viewport_height", 800)
	_check_eq(mismatches, "display/window/stretch/mode", "canvas_items")
	_check_eq(mismatches, "display/window/stretch/aspect", "expand")
	_check_eq(mismatches, "display/window/handheld/orientation", DisplayServer.SCREEN_PORTRAIT)
	_check_eq(mismatches, "application/config/quit_on_go_back", false)
	_check_eq(mismatches, "input_devices/pointing/emulate_mouse_from_touch", false)
	_check_eq(mismatches, "input_devices/pointing/emulate_touch_from_mouse", false)
	_check_eq(mismatches, "debug/gdscript/warnings/untyped_declaration", 2)
	_check_eq(mismatches, "rendering/renderer/rendering_method", "gl_compatibility")
	_check_eq(mismatches, "rendering/renderer/rendering_method.mobile", "gl_compatibility")

	if mismatches.is_empty():
		return _make_result(
			"project_config_matches_spec",
			true,
			"All 13 project.godot settings match Phase 0 spec"
		)
	return _make_result(
		"project_config_matches_spec",
		false,
		"Mismatches: %s" % ", ".join(mismatches)
	)


static func _check_eq(
	mismatches: PackedStringArray,
	setting_key: String,
	expected: Variant
) -> void:
	var actual: Variant = ProjectSettings.get_setting(setting_key, null)
	if actual != expected:
		mismatches.append("%s (expected %s, got %s)" % [setting_key, str(expected), str(actual)])


static func _test_export_presets_enforce_c08_and_c16() -> Dictionary:
	var cfg: ConfigFile = ConfigFile.new()
	var err: Error = cfg.load("res://export_presets.cfg")
	if err != OK:
		return _make_result(
			"export_presets_enforce_c08_and_c16",
			false,
			"Failed to load res://export_presets.cfg (error %d)" % err
		)

	var issues: PackedStringArray = PackedStringArray()
	var found_dev: bool = false
	var found_prod: bool = false

	for section: String in cfg.get_sections():
		if section == "preset.0":
			found_dev = _verify_dev_preset(cfg, section, issues)
		elif section == "preset.1":
			found_prod = _verify_prod_preset(cfg, section, issues)
		if section.ends_with(".options"):
			_verify_no_secrets(cfg, section, issues)

	if not found_dev:
		issues.append("missing preset.0 dev test preset")
	if not found_prod:
		issues.append("missing preset.1 production preset")

	var raw_text: String = FileAccess.get_file_as_string("res://export_presets.cfg").to_lower()
	for forbidden: String in [".keystore", ".jks", "password=", "token="]:
		if raw_text.contains(forbidden):
			issues.append("forbidden credential marker found: %s" % forbidden)

	if issues.is_empty():
		return _make_result(
			"export_presets_enforce_c08_and_c16",
			true,
			"Dev test & prod presets enforce C-08 (no signing/secrets) and C-16 A (prod exclusion)"
		)
	return _make_result(
		"export_presets_enforce_c08_and_c16",
		false,
		"Export preset issues: %s" % "; ".join(issues)
	)


static func _verify_dev_preset(
	cfg: ConfigFile,
	section: String,
	issues: PackedStringArray
) -> bool:
	var custom_features: String = String(cfg.get_value(section, "custom_features", ""))
	if custom_features != "dev_test":
		issues.append("preset.0 custom_features should be 'dev_test'")
	var include_filter: String = String(cfg.get_value(section, "include_filter", ""))
	if not include_filter.contains("tests/*"):
		issues.append("preset.0 include_filter missing tests/*")
	var opt: String = section + ".options"
	if bool(cfg.get_value(opt, "package/signed", true)):
		issues.append("preset.0 package/signed must be false")
	if bool(cfg.get_value(opt, "permissions/internet", true)):
		issues.append("preset.0 permissions/internet must be false")
	if not bool(cfg.get_value(opt, "permissions/vibrate", false)):
		issues.append("preset.0 permissions/vibrate must be true")
	if bool(cfg.get_value(opt, "user_data_backup/allow", true)):
		issues.append("preset.0 user_data_backup/allow must be false")
	if int(cfg.get_value(opt, "package/app_category", -1)) != 2:
		issues.append("preset.0 package/app_category must be 2 (Game)")
	return true


static func _verify_prod_preset(
	cfg: ConfigFile,
	section: String,
	issues: PackedStringArray
) -> bool:
	var exclude_filter: String = String(cfg.get_value(section, "exclude_filter", ""))
	var filters: PackedStringArray = exclude_filter.split(",")
	for required: String in ["tests/*", "tools/*", "docs/*", ".agents/*"]:
		if not filters.has(required):
			issues.append("preset.1 exclude_filter missing %s" % required)
	var opt: String = section + ".options"
	if bool(cfg.get_value(opt, "package/signed", true)):
		issues.append("preset.1 package/signed must be false (C-08)")
	if bool(cfg.get_value(opt, "permissions/internet", true)):
		issues.append("preset.1 permissions/internet must be false")
	if not bool(cfg.get_value(opt, "permissions/vibrate", false)):
		issues.append("preset.1 permissions/vibrate must be true")
	if bool(cfg.get_value(opt, "user_data_backup/allow", true)):
		issues.append("preset.1 user_data_backup/allow must be false")
	if int(cfg.get_value(opt, "package/app_category", -1)) != 2:
		issues.append("preset.1 package/app_category must be 2 (Game)")
	return true


static func _verify_no_secrets(
	cfg: ConfigFile,
	section: String,
	issues: PackedStringArray
) -> void:
	for key: String in cfg.get_section_keys(section):
		var lower_key: String = key.to_lower()
		if lower_key.contains("keystore") or lower_key.contains("password"):
			var val: String = String(cfg.get_value(section, key, ""))
			if not val.is_empty():
				issues.append("%s/%s must be empty" % [section, key])


static func _test_main_scene_loads_honestly() -> Dictionary:
	var packed: Resource = load("res://main.tscn")
	if not (packed is PackedScene):
		return _make_result(
			"main_scene_loads_honestly",
			false,
			"res://main.tscn could not be loaded as PackedScene"
		)

	var scene_root: Node = (packed as PackedScene).instantiate()
	if scene_root == null:
		return _make_result(
			"main_scene_loads_honestly",
			false,
			"res://main.tscn failed to instantiate"
		)

	var forbidden_nodes: PackedStringArray = PackedStringArray()
	var label_texts: PackedStringArray = PackedStringArray()
	_inspect_node_tree(scene_root, forbidden_nodes, label_texts)
	scene_root.free()

	if not forbidden_nodes.is_empty():
		return _make_result(
			"main_scene_loads_honestly",
			false,
			"Unexpected interactive/progress/test nodes in main.tscn: %s" % ", ".join(
				forbidden_nodes
			)
		)

	var combined_text: String = "\n".join(label_texts)
	var required_phrases: Array[String] = [
		"Arrowloom",
		"Jaya Prakash Sahu",
		"Godot 4.8 stable",
		"Player-facing UI is deferred to Phases 5–11 (not yet implemented).",
	]
	var missing_phrases: PackedStringArray = PackedStringArray()
	for phrase: String in required_phrases:
		if not combined_text.contains(phrase):
			missing_phrases.append(phrase)

	if not missing_phrases.is_empty():
		return _make_result(
			"main_scene_loads_honestly",
			false,
			"main.tscn missing required text: %s" % ", ".join(missing_phrases)
		)

	return _make_result(
		"main_scene_loads_honestly",
		true,
		"main.tscn instantiates cleanly with honest status labels and zero fake buttons/bars"
	)


static func _inspect_node_tree(
	node: Node,
	forbidden_nodes: PackedStringArray,
	label_texts: PackedStringArray
) -> void:
	if node is BaseButton or node is Range:
		forbidden_nodes.append("%s (%s)" % [node.name, node.get_class()])
	var node_name_lower: String = node.name.to_lower()
	if node_name_lower.contains("test") and not node_name_lower.contains("status"):
		forbidden_nodes.append("suspicious node name: %s" % node.name)
	if node is Label:
		label_texts.append((node as Label).text)
	for child: Node in node.get_children():
		_inspect_node_tree(child, forbidden_nodes, label_texts)


static func _test_safe_area_margin_calculation() -> Dictionary:
	var main_script: Resource = load("res://main.gd")
	if not (main_script is GDScript):
		return _make_result(
			"safe_area_margin_calculation",
			false,
			"res://main.gd failed to load as GDScript"
		)
	var screen: MainStatusScreen = (main_script as GDScript).new() as MainStatusScreen
	var headless_margins: Dictionary = screen.compute_safe_area_margins(
		Vector2i.ZERO,
		Rect2i(),
		Vector2(360.0, 800.0)
	)
	var notched_margins: Dictionary = screen.compute_safe_area_margins(
		Vector2i(1080, 2400),
		Rect2i(0, 96, 1080, 2232),
		Vector2(360.0, 800.0)
	)
	screen.free()

	var ok_headless: bool = (
		int(headless_margins["left"]) == 24
		and int(headless_margins["top"]) == 24
		and int(headless_margins["right"]) == 24
		and int(headless_margins["bottom"]) == 24
	)
	var ok_notched: bool = (
		int(notched_margins["left"]) == 24
		and int(notched_margins["top"]) == 56
		and int(notched_margins["right"]) == 24
		and int(notched_margins["bottom"]) == 48
	)
	if ok_headless and ok_notched:
		return _make_result(
			"safe_area_margin_calculation",
			true,
			"Safe-area helper returns base margins headless and scaled notch insets on Android"
		)
	return _make_result(
		"safe_area_margin_calculation",
		false,
		"Unexpected margins: headless=%s notched=%s" % [str(headless_margins), str(notched_margins)]
	)


static func _test_deliberate_fail_t51() -> Dictionary:
	var actual: int = 1
	var expected: int = 2
	var passed: bool = actual == expected
	var msg: String = (
		"T-51 deliberate failure check: confirms failure reporting is active "
		+ "and non-zero exit is triggered"
	)
	return _make_result("deliberate_fail_t51", passed, msg, true)
