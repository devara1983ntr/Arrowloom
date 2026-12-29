class_name TestSuiteRegistry
extends RefCounted
## Shared test suite registry executed by both the headless CLI runner
## and the Android in-app test scene (C-16 Option A).


static func run_all(include_deliberate_fail: bool = false) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	results.append_array(TestFoundation.run(include_deliberate_fail))
	results.append_array(TestCoreArch.run())
	results.append_array(TestGameplay.run())
	results.append_array(TestSolverValidator.run())
	results.append_array(TestGenerator.run())
	return results


static func summarize(results: Array[Dictionary]) -> Dictionary:
	var total: int = results.size()
	var passed: int = 0
	var failed: int = 0
	var deliberate_failed: int = 0
	for entry: Dictionary in results:
		if bool(entry.get("passed", false)):
			passed += 1
		else:
			failed += 1
			if bool(entry.get("is_deliberate_fail", false)):
				deliberate_failed += 1
	return {
		"total": total,
		"passed": passed,
		"failed": failed,
		"deliberate_failed": deliberate_failed,
	}
