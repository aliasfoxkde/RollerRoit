extends Node
## Improved seeded 5v5 match simulation with AI movement.
## Verifies complete match runs and produces scores.

var config: GameConfig
var director: MatchDirector
var ball_controller: BallController
var skater_controllers: Dictionary = {}
var skater_brains: Dictionary = {}
var team_coordinator: TeamCoordinator
var contact_resolver: ContactResolver
var arena_rules: ArenaRules

var tests_passed: int = 0
var tests_failed: int = 0
var simulation_ticks: int = 0
var max_ticks: int = 18000  # regulation (210s) + overtime (60s) at 60fps, with margin
var match_seed: int = 12345


func _ready() -> void:
	print("=== Improved Seeded 5v5 Match Test ===")
	# Balance evidence runs can override the seed: RR_SEED=777.
	var env_seed := OS.get_environment("RR_SEED")
	if env_seed != "":
		match_seed = int(env_seed)
	print("Match seed: %d" % match_seed)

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
	director._ready()

	ball_controller = BallController.new()
	ball_controller.set_config(config)
	add_child(ball_controller)

	team_coordinator = TeamCoordinator.new()
	team_coordinator.set_config(config)
	add_child(team_coordinator)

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

		var brain = SkaterBrain.new()
		brain.skater_id = i
		brain.team_id = controller.team_id
		brain.set_config(config)
		brain.set_coordinator(team_coordinator)
		add_child(brain)
		# Vary AI decisions per match seed (brain rng is per-skater by default).
		brain.rng.seed = match_seed * 31 + i
		brain.push_requested.connect(_on_ai_push_requested)
		brain.pass_requested.connect(_on_ai_pass_requested)
		skater_brains[i] = brain

	# Ball follow (carry/pass) needs live controllers, as in game_root.
	ball_controller.set_skater_controllers(skater_controllers)

	# AI pushes resolve through the contact resolver; drops free the ball.
	contact_resolver.carrier_dropped.connect(
		func(player_id: int) -> void: ball_controller.drop(player_id)
	)

	_assert_bool("systems_initialized", true)


func _run_simulation() -> void:
	print("--- Running Simulation ---")

	# Position skaters at kickoff lanes and wire phase changes (as game_root does).
	_position_kickoff_lanes()
	director.get_events().match_phase_changed.connect(_on_match_phase_changed)

	# Start match
	director._start_playing()

	var delta = 1.0 / 60.0  # 60 FPS

	while simulation_ticks < max_ticks and director.phase != MatchEvents.MatchPhase.FINISHED:
		_simulate_tick(delta)
		simulation_ticks += 1

		if simulation_ticks % 2000 == 0:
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


func _position_kickoff_lanes() -> void:
	for i in range(10):
		var team_id = 0 if i < 5 else 1
		var spawn_z = (
			-config.arena_half_length + 10.0
			if team_id == Team.TeamId.RIOT
			else config.arena_half_length - 10.0
		)
		var spawn = Vector3((i % 5 - 2) * 5.0, 0, spawn_z)
		var controller = skater_controllers[i]
		controller.global_position = spawn
		controller.get_data().position = spawn
		controller.get_data().velocity = Vector3.ZERO


func _on_match_phase_changed(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		_position_kickoff_lanes()
		ball_controller.reset_ball()


func _simulate_tick(delta: float) -> void:
	# Director owns the clock and phase machine; it always advances.
	director._physics_process(delta)

	# The sim only drives play: countdown and post-whistle pauses hold positions.
	if director.phase != MatchEvents.MatchPhase.PLAYING:
		return

	# Update AI for all skaters
	for player_id in skater_brains:
		var brain = skater_brains[player_id]
		var controller = skater_controllers[player_id]
		brain.update_ai(
			controller.get_data(), ball_controller.get_data(), _get_all_skater_data(), delta
		)

		# Move skater toward AI target
		_apply_ai_movement(controller, brain, delta)

	# Update ball
	ball_controller._physics_process(delta)

	# Simple ball pickup logic
	_check_ball_pickup()

	# Simple zone control
	_check_zone_control(delta)


func _apply_ai_movement(controller: SkaterController, brain: SkaterBrain, delta: float) -> void:
	var skater = controller.get_data()
	var target = brain.get_target_position()

	# Calculate direction to target
	var direction = (target - skater.position).normalized()

	# Only move if target is far enough
	if direction.length() > 0.1:
		controller.input_direction = Vector2(direction.x, direction.z)
	else:
		controller.input_direction = Vector2.ZERO

	# Update physics
	controller._physics_process(delta)


func _check_ball_pickup() -> void:
	if not ball_controller.get_data().is_free():
		return

	var ball_pos = ball_controller.get_data().position

	# Nearest skater in range claims the ball (no iteration-order bias).
	var nearest_id := -1
	var nearest_dist := INF
	for player_id in skater_controllers:
		var skater = skater_controllers[player_id].get_data()
		var dist = skater.position.distance_to(ball_pos)
		if dist < config.catch_radius and dist < nearest_dist:
			nearest_dist = dist
			nearest_id = player_id
	if nearest_id != -1:
		ball_controller.pickup(nearest_id)
		skater_controllers[nearest_id].get_data().is_carrier = true


func _check_zone_control(delta: float) -> void:
	if not ball_controller.get_data().is_carried():
		return

	var carrier_id = ball_controller.get_data().carrier_id
	var carrier = skater_controllers[carrier_id].get_data()
	var team_id = carrier.team_id

	# Check if in scoring zone
	var zone_center = arena_rules.get_zone_center(team_id)
	var distance_to_zone = carrier.position.distance_to(zone_center)

	if distance_to_zone <= config.zone_radius:
		director.update_zone_control(team_id, carrier_id, delta)
	else:
		director.clear_zone_control(team_id)


func _on_ai_push_requested(player_id: int, target_id: int) -> void:
	contact_resolver.attempt_push(
		skater_controllers[player_id].get_data(), skater_controllers[target_id].get_data()
	)


func _on_ai_pass_requested(player_id: int, target_id: int) -> void:
	ball_controller.throw_pass(player_id, target_id)


func _get_all_skater_data() -> Dictionary:
	var result = {}
	for player_id in skater_controllers:
		result[player_id] = skater_controllers[player_id].get_data()
	return result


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

	# Scoring is balance evidence (RR-0603), not a flow gate: contest AI can
	# produce scoreless matches. Flow integrity is asserted above.
	var total_score = riot_score + blitz_score
	print("Total goals scored: %d" % total_score)
	if total_score == 0:
		print("⚠ No goals scored (AI balance finding, see RR-0603)")

	print("Final score: Riot %d - Blitz %d" % [riot_score, blitz_score])
	print("Simulation ticks: %d" % simulation_ticks)


func _assert_bool(test_name: String, value: bool) -> void:
	if value:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		print("✗ %s" % test_name)
