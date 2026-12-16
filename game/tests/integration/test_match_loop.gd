extends Node
## Match loop integration tests.
## Verifies complete match flow: kickoff → play → score → restart.

var config: GameConfig
var director: MatchDirector
var ball: BallController
var tests_passed: int = 0
var tests_failed: int = 0


func _ready() -> void:
	print("=== Match Loop Tests ===")

	config = GameConfig.new()
	director = MatchDirector.new()
	director.config = config
	add_child(director)

	# Live ball, reset on kickoff exactly like game_root wires it.
	ball = BallController.new()
	ball.set_config(config)
	add_child(ball)
	director.get_events().match_phase_changed.connect(_on_phase_changed)

	_test_match_phases()
	_test_scoring_flow()
	_test_clock_expiry()
	_test_overtime()
	_test_restart()

	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)

	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _test_match_phases() -> void:
	print("--- Match Phases ---")

	# Test initial phase is KICKOFF
	_assert_eq("initial_phase_kickoff", director.phase, MatchEvents.MatchPhase.KICKOFF)

	# Test phase transitions
	director._start_playing()
	_assert_eq("phase_playing", director.phase, MatchEvents.MatchPhase.PLAYING)

	director.award_score(Team.TeamId.RIOT)
	_assert_eq("phase_score_pause", director.phase, MatchEvents.MatchPhase.SCORE_PAUSE)

	director._reset_for_kickoff()
	_assert_eq("phase_kickoff_after_reset", director.phase, MatchEvents.MatchPhase.KICKOFF)


func _test_scoring_flow() -> void:
	print("--- Scoring Flow ---")

	director.phase = MatchEvents.MatchPhase.PLAYING

	var initial_score = director.get_team_score(Team.TeamId.RIOT)
	director.award_score(Team.TeamId.RIOT)
	var new_score = director.get_team_score(Team.TeamId.RIOT)

	_assert_eq("score_increments", new_score, initial_score + 1)
	_assert_eq("phase_changes_to_pause", director.phase, MatchEvents.MatchPhase.SCORE_PAUSE)


func _test_clock_expiry() -> void:
	print("--- Clock Expiry ---")

	director.phase = MatchEvents.MatchPhase.PLAYING
	director.match_timer = 1.0

	# Simulate time passing
	director._process_playing(2.0)

	# Should trigger match end or overtime
	var phase_valid = (
		director.phase == MatchEvents.MatchPhase.FINISHED
		or director.phase == MatchEvents.MatchPhase.OVERTIME
	)
	_assert_bool("clock_expiry_triggers_end", phase_valid)


func _test_overtime() -> void:
	print("--- Overtime ---")

	director.phase = MatchEvents.MatchPhase.PLAYING
	director.match_timer = 0.1

	# Set tied score
	director.teams[Team.TeamId.RIOT].score = 3
	director.teams[Team.TeamId.BLITZ].score = 3

	director._process_playing(0.2)

	_assert_eq("tied_score_triggers_overtime", director.phase, MatchEvents.MatchPhase.OVERTIME)
	_assert_bool("is_overtime_flag", director.is_overtime)


func _test_restart() -> void:
	print("--- Restart ---")

	director.phase = MatchEvents.MatchPhase.PLAYING
	director.award_score(Team.TeamId.RIOT)

	director._reset_for_kickoff()

	_assert_eq("restart_phase_kickoff", director.phase, MatchEvents.MatchPhase.KICKOFF)
	_assert_eq("restart_ball_reset", ball.data.position, Vector3.ZERO)
	_assert_eq("restart_zone_progress_reset", director.zone_progress[Team.TeamId.RIOT], 0.0)


func _assert_eq(test_name: String, actual, expected) -> void:
	if actual == expected:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		print("✗ %s: expected %s, got %s" % [test_name, expected, actual])


func _assert_bool(test_name: String, value: bool) -> void:
	if value:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		print("✗ %s" % test_name)


func _on_phase_changed(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		ball.reset_ball()
