extends Node
## Fixture tests for the AssetValidator schema checks (RR-0005 acceptance:
## positive/negative fixtures in CI).
##
## These exercise the static, filesystem-free schema validation directly, so the
## gate runs without touching the real assets/ directory. The real manifest is
## validated separately by the asset_validator scene.

var tests_passed: int = 0
var tests_failed: int = 0


func _ready() -> void:
	print("=== Asset Validator Fixture Tests ===")
	_test_positive_fixtures()
	_test_negative_fixtures()
	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)
	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _valid_asset() -> Dictionary:
	return {
		"id": "test_asset",
		"path": "assets/source/test.svg",
		"type": "svg",
		"provenance": "original",
		"license": "CC0-1.0",
		"status": "reference",
	}


func _asset_with(field: String, value) -> Dictionary:
	var asset := _valid_asset()
	asset[field] = value
	return asset


func _test_positive_fixtures() -> void:
	print("--- Positive Fixtures (must accept) ---")

	_assert_no_errors("minimal_valid_manifest", {
		"schema_version": "1.0",
		"assets": [_valid_asset()],
	})

	var second := _valid_asset()
	second["id"] = "test_asset_2"
	_assert_no_errors("multiple_valid_assets", {
		"schema_version": "1.0",
		"assets": [_valid_asset(), second],
	})

	_assert_no_errors("production_with_reviewed_license", {
		"schema_version": "1.0",
		"assets": [_asset_with("status", "production")],
	})

	var ref_asset := _asset_with("status", "reference")
	var wip_asset := _asset_with("status", "wip")
	wip_asset["id"] = "wip_asset"
	var dep_asset := _asset_with("status", "deprecated")
	dep_asset["id"] = "dep_asset"
	_assert_no_errors("all_valid_statuses", {
		"schema_version": "1.0",
		"assets": [ref_asset, wip_asset, dep_asset],
	})


func _test_negative_fixtures() -> void:
	print("--- Negative Fixtures (must reject) ---")

	_assert_has_errors("manifest_not_object", "not a dict")
	_assert_has_errors("missing_schema_version", {"assets": []})
	_assert_has_errors("missing_assets", {"schema_version": "1.0"})
	_assert_has_errors("assets_not_array", {"schema_version": "1.0", "assets": "nope"})
	_assert_has_errors("asset_not_object", {"schema_version": "1.0", "assets": ["nope"]})
	_assert_has_errors("asset_missing_field", {"schema_version": "1.0", "assets": [{"id": "x"}]})
	_assert_has_errors("asset_empty_field", {
		"schema_version": "1.0",
		"assets": [_asset_with("id", "   ")],
	})
	_assert_has_errors("asset_unknown_type", {
		"schema_version": "1.0",
		"assets": [_asset_with("type", "exe")],
	})
	_assert_has_errors("asset_unknown_provenance", {
		"schema_version": "1.0",
		"assets": [_asset_with("provenance", "stolen")],
	})
	_assert_has_errors("asset_unknown_status", {
		"schema_version": "1.0",
		"assets": [_asset_with("status", "beta")],
	})
	_assert_has_errors("duplicate_asset_ids", {
		"schema_version": "1.0",
		"assets": [_valid_asset(), _valid_asset()],
	})
	_assert_has_errors("production_unreviewed_license", {
		"schema_version": "1.0",
		"assets": [_unreviewed_production()],
	})


func _unreviewed_production() -> Dictionary:
	var asset := _asset_with("status", "production")
	asset["license"] = "UNREVIEWED - do not redistribute pending rights confirmation"
	return asset


func _assert_no_errors(test_name: String, manifest) -> void:
	var errors := AssetValidator.validate_manifest_dict(manifest)
	if errors.is_empty():
		_pass(test_name)
	else:
		_fail(test_name, "expected no errors, got: %s" % [errors])


func _assert_has_errors(test_name: String, manifest) -> void:
	var errors := AssetValidator.validate_manifest_dict(manifest)
	if not errors.is_empty():
		_pass(test_name)
	else:
		_fail(test_name, "expected errors, got none")


func _pass(test_name: String) -> void:
	tests_passed += 1
	print("✓ %s" % test_name)


func _fail(test_name: String, reason: String) -> void:
	tests_failed += 1
	print("✗ %s: %s" % [test_name, reason])