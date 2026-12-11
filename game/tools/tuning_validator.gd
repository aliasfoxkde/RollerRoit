extends Node
## Tuning schema validation and boundary tests.
## Verifies GameConfig defaults match specs and invalid ranges are rejected.

var failures: int = 0

func _ready() -> void:
	print("=== Tuning Schema Validation ===")

	_test_default_values()
	_test_boundary_conditions()
	_test_validation_rejection()

	print("=== Validation Complete ===")
	if failures > 0:
		print("FAILED: %d test(s) failed" % failures)
		get_tree().quit(1)
	else:
		print("All tests passed")
		get_tree().quit(0)

func _test_default_values() -> void:
	print("--- Default Values ---")
	
	var config = GameConfig.new()
	
	# Match rules from docs/rules.md
	_assert_eq("target_score", config.target_score, 5)
	_assert_eq("match_duration_seconds", config.match_duration_seconds, 210.0)
	_assert_eq("overtime_duration_seconds", config.overtime_duration_seconds, 60.0)
	_assert_eq("kickoff_countdown", config.kickoff_countdown, 3.0)
	
	# Scoring
	_assert_eq("zone_hold_duration", config.zone_hold_duration, 3.0)
	_assert_eq("score_reset_delay", config.score_reset_delay, 2.0)
	
	# Movement
	_assert_eq("acceleration", config.acceleration, 25.0)
	_assert_eq("top_speed", config.top_speed, 14.0)
	_assert_eq("turn_response", config.turn_response, 0.4)
	_assert_eq("drift", config.drift, 0.3)
	_assert_eq("brake_force", config.brake_force, 0.6)
	_assert_eq("boost_multiplier", config.boost_multiplier, 1.8)
	_assert_eq("boost_duration", config.boost_duration, 2.0)
	_assert_eq("boost_recharge_rate", config.boost_recharge_rate, 15.0)
	
	# Contact
	_assert_eq("push_range", config.push_range, 2.0)
	_assert_eq("push_cooldown", config.push_cooldown, 1.0)
	_assert_eq("knockback_force", config.knockback_force, 8.0)
	_assert_eq("recovery_duration", config.recovery_duration, 0.5)
	_assert_eq("push_energy_cost", config.push_energy_cost, 20.0)
	
	# Ball
	_assert_eq("pass_speed", config.pass_speed, 20.0)
	_assert_eq("catch_radius", config.catch_radius, 1.5)
	_assert_eq("pass_travel_time", config.pass_travel_time, 0.8)
	
	# AI
	_assert_eq("ai_reaction_delay", config.ai_reaction_delay, 0.2)
	_assert_eq("ai_prediction_accuracy", config.ai_prediction_accuracy, 0.7)
	
	# Arena
	_assert_eq("arena_half_width", config.arena_half_width, 30.0)
	_assert_eq("arena_half_length", config.arena_half_length, 45.0)
	_assert_eq("zone_radius", config.zone_radius, 8.0)
	_assert_eq("zone_center_offset", config.zone_center_offset, 30.0)

func _test_boundary_conditions() -> void:
	print("--- Boundary Conditions ---")
	
	# Test minimum values
	var config_min = GameConfig.new()
	config_min.target_score = 1
	config_min.match_duration_seconds = 60
	config_min.zone_hold_duration = 1.0
	config_min.top_speed = 1.0
	
	var min_valid = config_min.validate()
	_assert_bool("minimum_values_valid", min_valid)
	
	# Test maximum values
	var config_max = GameConfig.new()
	config_max.target_score = 20
	config_max.match_duration_seconds = 600
	config_max.zone_hold_duration = 10.0
	config_max.top_speed = 30.0
	
	var max_valid = config_max.validate()
	_assert_bool("maximum_values_valid", max_valid)

func _test_validation_rejection() -> void:
	print("--- Validation Rejection ---")
	
	# Test invalid target_score
	var config1 = GameConfig.new()
	config1.target_score = 0
	var invalid1 = not config1.validate()
	_assert_bool("reject_zero_target_score", invalid1)
	
	# Test invalid match_duration
	var config2 = GameConfig.new()
	config2.match_duration_seconds = 30
	var invalid2 = not config2.validate()
	_assert_bool("reject_short_match_duration", invalid2)
	
	# Test invalid zone_hold_duration
	var config3 = GameConfig.new()
	config3.zone_hold_duration = 0.5
	var invalid3 = not config3.validate()
	_assert_bool("reject_short_zone_hold", invalid3)
	
	# Test invalid top_speed
	var config4 = GameConfig.new()
	config4.top_speed = 0
	var invalid4 = not config4.validate()
	_assert_bool("reject_zero_top_speed", invalid4)

func _assert_eq(test_name: String, actual, expected) -> void:
	if actual == expected:
		print("✓ %s: %s == %s" % [test_name, actual, expected])
	else:
		print("✗ %s: expected %s, got %s" % [test_name, expected, actual])
		failures += 1

func _assert_bool(test_name: String, value: bool) -> void:
	if value:
		print("✓ %s" % test_name)
	else:
		print("✗ %s" % test_name)
		failures += 1
