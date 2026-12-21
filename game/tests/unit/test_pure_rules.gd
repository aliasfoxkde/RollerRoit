extends Node
## Unit tests for pure game rules (config, scoring, clock, zones, possession).
## Extracted from test_harness.gd per RR-0922.

var harness := AssertionHarness.new()


func _ready() -> void:
	print("=== Pure Rule Unit Tests ===")

	_test_config_validation()
	_test_scoring_rules()
	_test_clock_rules()
	_test_zone_reset_rules()
	_test_possession_rules()

	harness.print_summary()

	if harness.should_exit_success():
		get_tree().quit(0)
	else:
		get_tree().quit(1)


func _test_config_validation() -> void:
	var config = GameConfig.new()
	var passed = config.validate()
	harness.assert_bool("config_validation", passed)


func _test_scoring_rules() -> void:
	var director = MatchDirector.new()
	director.config = GameConfig.new()
	add_child(director)

	# Set phase to PLAYING so award_score works
	director.phase = MatchEvents.MatchPhase.PLAYING

	# Test score increment
	var initial_score = director.get_team_score(Team.TeamId.RIOT)
	director.award_score(Team.TeamId.RIOT)
	var new_score = director.get_team_score(Team.TeamId.RIOT)

	var passed = new_score == initial_score + 1
	harness.assert_bool("scoring_increment", passed)
	director.queue_free()


func _test_clock_rules() -> void:
	var director = MatchDirector.new()
	director.config = GameConfig.new()
	add_child(director)

	# Set phase to PLAYING and set timer
	director.phase = MatchEvents.MatchPhase.PLAYING
	director.match_timer = 100.0

	# Test timer decreases
	var initial_timer = director.get_match_timer()
	director._process_playing(1.0)
	var new_timer = director.get_match_timer()

	var passed = new_timer < initial_timer
	harness.assert_bool("clock_decreases", passed)
	director.queue_free()


func _test_zone_reset_rules() -> void:
	var director = MatchDirector.new()
	director.config = GameConfig.new()
	director._ready()

	# Test zone control reset
	director.update_zone_control(Team.TeamId.RIOT, 0, 1.0)
	director.clear_zone_control(Team.TeamId.RIOT)

	var passed = director.zone_progress[Team.TeamId.RIOT] == 0.0
	harness.assert_bool("zone_reset", passed)


func _test_possession_rules() -> void:
	var ball = BallData.new()
	ball.reset_to_center(Vector3.ZERO)

	# Test pickup
	ball.pickup(0)
	var is_carried = ball.is_carried()

	# Test drop
	ball.drop(0)
	var is_free = ball.is_free()

	var passed = is_carried and is_free
	harness.assert_bool("possession_transitions", passed)