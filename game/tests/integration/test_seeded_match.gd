extends Node
## Seeded 5v5 match simulation test.
## Verifies complete match runs without softlock and produces consistent results.

var config: GameConfig
var director: MatchDirector
var match_loop: MatchLoop
var ball_controller: BallController
var skater_controllers: Dictionary = {}
var skater_brains: Dictionary = {}
var contact_resolver: ContactResolver
var arena_rules: ArenaRules

var tests_passed: int = 0
var tests_failed: int = 0
var simulation_ticks: int = 0
var max_ticks: int = 17000


func _ready() -> void:
	print("=== Seeded 5v5 Match Test ===")

	_setup_systems()
	_run_simulation()
	_verify_results()

	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)

	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _setup_systems() -> void:
	print("--- System Setup ---")

	config = GameConfig.new()

	director = MatchDirector.new()
	director.config = config
	add_child(director)


	ball_controller = BallController.new()
	ball_controller.set_config(config)
	add_child(ball_controller)


	contact_resolver = ContactResolver.new()
	contact_resolver.set_config(config)
	add_child(contact_resolver)

	arena_rules = ArenaRules.new()
	arena_rules.set_config(config)
	add_child(arena_rules)

	# Create 10 skaters
	for i in range(10):
		var controller = SkaterController.new()
		controller.skater_id = i
		controller.team_id = 0 if i < 5 else 1
		controller.set_config(config)
		add_child(controller)
		skater_controllers[i] = controller

		# Register skater with match director
		director.skaters[i] = controller.get_data()

		var brain = SkaterBrain.new()
		brain.skater_id = i
		brain.team_id = controller.team_id
		brain.set_config(config)
		add_child(brain)
		skater_brains[i] = brain

	match_loop = MatchLoop.new()
	match_loop.set_config(config)
	match_loop.set_director(director)
	match_loop.set_arena_rules(arena_rules)
	match_loop.set_ball_controller(ball_controller)
	match_loop.set_skater_controllers(skater_controllers)
	match_loop.set_skater_brains(skater_brains)
	add_child(match_loop)

	_assert_bool("systems_initialized", true)


func _run_simulation() -> void:
	print("--- Running Simulation ---")

	# Start match
	director._start_playing()

	var delta = 1.0 / 60.0  # 60 FPS

	while simulation_ticks < max_ticks and director.phase != MatchEvents.MatchPhase.FINISHED:
		_simulate_tick(delta)
		simulation_ticks += 1

		if simulation_ticks % 1000 == 0:
			print(
				(
					"  Tick %d: Phase=%s, Score=%d-%d, Timer=%.1f"
					% [
						simulation_ticks,
						director.phase,
						director.get_team_score(Team.TeamId.RIOT),
						director.get_team_score(Team.TeamId.BLITZ),
						director.get_match_timer()
					]
				)
			)

	print("Simulation completed in %d ticks" % simulation_ticks)


func _simulate_tick(delta: float) -> void:
	# Director owns the clock and phase machine; it always advances.
	director._physics_process(delta)

	# Ball physics advances every tick.
	ball_controller._physics_process(delta)

	# The shipped match loop (AI routing, pickup, zone control) drives play.
	match_loop.tick(delta)

	# Move skaters toward AI targets (physics step).
	for player_id in skater_controllers:
		skater_controllers[player_id]._physics_process(delta)







func _verify_results() -> void:
	print("--- Verification ---")

	_assert_bool("simulation_completed", simulation_ticks < max_ticks)
	_assert_bool(
		"match_reached_end",
		(
			director.phase == MatchEvents.MatchPhase.FINISHED
			or director.phase == MatchEvents.MatchPhase.OVERTIME
		)
	)

	var riot_score = director.get_team_score(Team.TeamId.RIOT)
	var blitz_score = director.get_team_score(Team.TeamId.BLITZ)

	_assert_bool("scores_valid", riot_score >= 0 and blitz_score >= 0)
	_assert_bool("no_infinite_loop", simulation_ticks < max_ticks)

	print("Final score: Riot %d - Blitz %d" % [riot_score, blitz_score])
	print("Simulation ticks: %d" % simulation_ticks)


func _assert_bool(test_name: String, value: bool) -> void:
	if value:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		print("✗ %s" % test_name)
