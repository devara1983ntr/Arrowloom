extends SceneTree
## Headless CLI test runner for Arrowloom.
## Usage:
##   godot --headless --path . --script res://tests/run_tests.gd
##   godot --headless --path . --script res://tests/run_tests.gd -- --include-deliberate-fail

const FLAG_DELIBERATE_FAIL: String = "--include-deliberate-fail"


func _init() -> void:
	var user_args: PackedStringArray = OS.get_cmdline_user_args()
	var include_deliberate_fail: bool = user_args.has(FLAG_DELIBERATE_FAIL)

	var results: Array[Dictionary] = TestSuiteRegistry.run_all(include_deliberate_fail)
	for entry: Dictionary in results:
		var status_text: String = "PASS" if bool(entry.get("passed", false)) else "FAIL"
		var suite_name: String = String(entry.get("suite", "UnknownSuite"))
		var test_name: String = String(entry.get("name", "unknown_test"))
		var message: String = String(entry.get("message", ""))
		print("[%s] %s::%s — %s" % [status_text, suite_name, test_name, message])

	var summary: Dictionary = TestSuiteRegistry.summarize(results)
	var total: int = int(summary["total"])
	var passed: int = int(summary["passed"])
	var failed: int = int(summary["failed"])
	print("SUMMARY: TOTAL=%d PASSED=%d FAILED=%d" % [total, passed, failed])

	quit(0 if failed == 0 else 1)
