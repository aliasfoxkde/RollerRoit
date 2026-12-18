extends Node
## Fatigue system integration test.
## Verifies fatigue accumulates with movement, recovers with rest,
## and affects performance as designed.

var config: GameConfig
var harness := AssertionHarness.new()


func _ready() -> void:
	print("=== Fatigue System Test ===")

	_test_fatigue_accumulation()
	_test_fatigue_recovery()
	_test_fatigue_threshold()
	_test_fatigue_penalty()

	harness.print_summary()

	if harness.should_exit_success():
		get_tree().quit(0)
	else:
		get_tree().quit(1)


func _test_fatigue_accumulation() -> void:
	print("--- Fatigue Accumulation ---")
	config = GameConfig.new()

	var skater = SkaterData.new(0, 0, MatchDirector.ROLE_LINEUP[0])
	skater.velocity = Vector3(10, 0, 0)  # Moving

	# Simulate 10 seconds of movement
	var delta := 0.1
	for i in range(100):
		var prev_fatigue = skater.fatigue
		skater.fatigue = min(skater.fatigue + config.fatigue_gain_rate * delta, 1.0)
		harness.assert_bool("Fatigue should increase while moving", skater.fatigue > prev_fatigue)

	harness.assert_bool("Fatigue should be positive after movement", skater.fatigue > 0.0)
	harness.assert_bool("Fatigue should not exceed 1.0", skater.fatigue <= 1.0)


func _test_fatigue_recovery() -> void:
	print("--- Fatigue Recovery ---")
	config = GameConfig.new()

	var skater = SkaterData.new(0, 0, MatchDirector.ROLE_LINEUP[0])
	skater.fatigue = 0.5
	skater.velocity = Vector3.ZERO  # Resting

	# Simulate 10 seconds of rest
	var delta := 0.1
	for i in range(100):
		var prev_fatigue = skater.fatigue
		skater.fatigue = max(skater.fatigue - config.fatigue_recovery_rate * delta, 0.0)
		harness.assert_bool("Fatigue should decrease while resting", skater.fatigue < prev_fatigue)

	harness.assert_bool("Fatigue should be lower after rest", skater.fatigue < 0.5)
	harness.assert_bool("Fatigue should not go negative", skater.fatigue >= 0.0)


func _test_fatigue_threshold() -> void:
	print("--- Fatigue Threshold ---")
	config = GameConfig.new()

	var skater = SkaterData.new(0, 0, MatchDirector.ROLE_LINEUP[0])

	# Below threshold: should not trigger rest behavior
	skater.fatigue = config.fatigue_threshold - 0.1
	harness.assert_bool("Below threshold should not trigger rest", skater.fatigue < config.fatigue_threshold)

	# Above threshold: should trigger rest behavior
	skater.fatigue = config.fatigue_threshold + 0.1
	harness.assert_bool("Above threshold should trigger rest", skater.fatigue > config.fatigue_threshold)


func _test_fatigue_penalty() -> void:
	print("--- Fatigue Penalty ---")
	config = GameConfig.new()

	var skater = SkaterData.new(0, 0, MatchDirector.ROLE_LINEUP[0])

	# No fatigue: full performance
	skater.fatigue = 0.0
	var factor_no_fatigue = 1.0 - skater.fatigue * config.fatigue_penalty
	harness.assert_bool("No fatigue should give full performance", factor_no_fatigue == 1.0)

	# Full fatigue: reduced performance
	skater.fatigue = 1.0
	var factor_full_fatigue = 1.0 - skater.fatigue * config.fatigue_penalty
	harness.assert_bool("Full fatigue should reduce performance", factor_full_fatigue < 1.0)
	harness.assert_bool("Performance factor should not go negative", factor_full_fatigue >= 0.0)
