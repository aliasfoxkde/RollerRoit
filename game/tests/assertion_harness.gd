class_name AssertionHarness
extends RefCounted
## Shared assertion harness for Roller Riot tests.
## Tracks pass/fail counts and provides assertion helpers.

var tests_passed: int = 0
var tests_failed: int = 0
var failures: Array[String] = []


func assert_bool(test_name: String, value: bool) -> void:
	if value:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		failures.append(test_name)
		print("✗ %s" % test_name)


func assert_eq(test_name: String, actual, expected) -> void:
	var passed = actual == expected
	if passed:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		failures.append(test_name)
		print("✗ %s (expected %s, got %s)" % [test_name, expected, actual])


func assert_ne(test_name: String, actual, unexpected) -> void:
	var passed = actual != unexpected
	if passed:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		failures.append(test_name)
		print("✗ %s (should not be %s)" % [test_name, unexpected])


func assert_vec3(test_name: String, actual: Vector3, expected: Vector3, tolerance: float) -> void:
	var passed = (actual - expected).length() < tolerance
	if passed:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		failures.append(test_name)
		print("✗ %s (expected %s, got %s)" % [test_name, expected, actual])


func print_summary() -> void:
	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)
	if tests_failed > 0:
		print("")
		print("FAILED TESTS:")
		for name in failures:
			print("  - %s" % name)


func should_exit_success() -> bool:
	return tests_failed == 0