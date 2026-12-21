extends Node
## Determinism test: same seed twice produces identical final state.
## Verifies RR-0920 requirement for reproducible simulations.

var config: GameConfig
var harness := AssertionHarness.new()
var match_seed: int = 54321


func _ready() -> void:
	print("=== Determinism Test ===")
	print("Match seed: %d" % match_seed)

	# Run simulation twice with same seed
	var state1 := _run_simulation(match_seed)
	var state2 := _run_simulation(match_seed)

	# Verify identical final states
	_verify_determinism(state1, state2)

	harness.print_summary()

	if harness.should_exit_success():
		get_tree().quit(0)
	else:
		get_tree().quit(1)


func _run_simulation(seed: int) -> Dictionary:
	"""Run a complete seeded match and capture final state."""
	var director: MatchDirector
	var ball_controller: BallController
	var skater_controllers: Dictionary = {}
	var skater_brains: Dictionary = {}
	var contact_resolver: ContactResolver
	var arena_rules: ArenaRules
	var simulation_ticks: int = 0
	var max_ticks: int = 18000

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

		var brain = SkaterBrain.new()
		brain.skater_id = i
		brain.team_id = controller.team_id
		brain.set_config(config)
		add_child(brain)
		# Vary AI decisions per match seed (brain rng is per-skater by default).
		brain.rng.seed = seed * 31 + i
		brain.push_requested.connect(_on_ai_push_requested)
		skater_brains[i] = brain

	# AI pushes resolve through the contact resolver; drops free the ball.
	contact_resolver.carrier_dropped.connect(
		func(player_id: int) -> void: ball_controller.drop(player_id)
	)

	# Position skaters at kickoff lanes and wire phase changes.
	_position_kickoff_lanes(skater_controllers, arena_rules, config)
	director.get_events().match_phase_changed.connect(
		func(new_phase: int) -> void:
			if new_phase == MatchEvents.MatchPhase.KICKOFF:
				_position_kickoff_lanes(skater_controllers, arena_rules, config)
				ball_controller.reset_ball()
	)

	# Start match
	director.start_match()

	var delta = 1.0 / 60.0  # 60 FPS

	while simulation_ticks < max_ticks and director.phase != MatchEvents.MatchPhase.FINISHED:
		_simulate_tick(
			delta,
			director,
			ball_controller,
			skater_controllers,
			skater_brains,
			arena_rules,
			config
		)
		simulation_ticks += 1

	# Capture final state
	var final_state := {
		"ticks": simulation_ticks,
		"phase": director.phase,
		"riot_score": director.get_team_score(Team.TeamId.RIOT),
		"blitz_score": director.get_team_score(Team.TeamId.BLITZ),
		"ball_position": ball_controller.get_data().position,
		"ball_state": ball_controller.get_data().state,
		"skater_positions": {},
		"skater_velocities": {}
	}

	for player_id in skater_controllers:
		var skater = skater_controllers[player_id].get_data()
		final_state["skater_positions"][player_id] = skater.position
		final_state["skater_velocities"][player_id] = skater.velocity

	# Cleanup
	for child in get_children():
		if child != self:
			child.queue_free()

	return final_state


func _position_kickoff_lanes(
	skater_controllers: Dictionary, arena_rules: ArenaRules, config: GameConfig
) -> void:
	for i in range(10):
		var team_id = Team.TeamId.RIOT if i < 5 else Team.TeamId.BLITZ
		var spawn = ArenaRules.spawn_position(config, team_id, i % 5)
		var controller = skater_controllers[i]
		controller.global_position = spawn
		controller.get_data().position = spawn
		controller.get_data().velocity = Vector3.ZERO


func _simulate_tick(
	delta: float,
	director: MatchDirector,
	ball_controller: BallController,
	skater_controllers: Dictionary,
	skater_brains: Dictionary,
	arena_rules: ArenaRules,
	config: GameConfig
) -> void:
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
			controller.get_data(), ball_controller.get_data(), _get_all_skater_data(skater_controllers), delta
		)

		# Move skater toward AI target
		_apply_ai_movement(controller, brain, delta)

	# Update ball
	ball_controller._physics_process(delta)

	# Simple ball pickup logic
	_check_ball_pickup(ball_controller, skater_controllers, config)

	# Simple zone control
	_check_zone_control(delta, director, ball_controller, skater_controllers, arena_rules, config)


func _apply_ai_movement(controller: SkaterController, brain: SkaterBrain, delta: float) -> void:
	var skater = controller.get_data()
	var target = brain.get_target_position()

	# Only move if target is far enough (check distance before normalizing)
	var to_target = target - skater.position
	if to_target.length() > 0.1:
		var direction = to_target.normalized()
		controller.input_direction = Vector2(direction.x, direction.z)
	else:
		controller.input_direction = Vector2.ZERO

	# Update physics
	controller._physics_process(delta)


func _check_ball_pickup(ball_controller: BallController, skater_controllers: Dictionary, config: GameConfig) -> void:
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


func _check_zone_control(
	delta: float,
	director: MatchDirector,
	ball_controller: BallController,
	skater_controllers: Dictionary,
	arena_rules: ArenaRules,
	config: GameConfig
) -> void:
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
	# This is a placeholder; the actual contact resolver is set up in _run_simulation
	pass


func _get_all_skater_data(skater_controllers: Dictionary) -> Dictionary:
	var result = {}
	for player_id in skater_controllers:
		result[player_id] = skater_controllers[player_id].get_data()
	return result


func _verify_determinism(state1: Dictionary, state2: Dictionary) -> void:
	print("--- Verifying Determinism ---")

	harness.assert_bool("same_tick_count", state1["ticks"] == state2["ticks"])
	harness.assert_bool("same_phase", state1["phase"] == state2["phase"])
	harness.assert_bool("same_riot_score", state1["riot_score"] == state2["riot_score"])
	harness.assert_bool("same_blitz_score", state1["blitz_score"] == state2["blitz_score"])

	# Compare ball state
	harness.assert_bool(
		"same_ball_position",
		state1["ball_position"].is_equal_approx(state2["ball_position"])
	)
	harness.assert_bool("same_ball_state", state1["ball_state"] == state2["ball_state"])

	# Compare skater positions and velocities
	var positions_match = true
	var velocities_match = true

	for player_id in state1["skater_positions"]:
		var pos1 = state1["skater_positions"][player_id]
		var pos2 = state2["skater_positions"][player_id]
		if not pos1.is_equal_approx(pos2):
			positions_match = false
			print("Skater %d position mismatch: %s vs %s" % [player_id, pos1, pos2])

		var vel1 = state1["skater_velocities"][player_id]
		var vel2 = state2["skater_velocities"][player_id]
		if not vel1.is_equal_approx(vel2):
			velocities_match = false
			print("Skater %d velocity mismatch: %s vs %s" % [player_id, vel1, vel2])

	harness.assert_bool("all_skater_positions_match", positions_match)
	harness.assert_bool("all_skater_velocities_match", velocities_match)

	print("Determinism verification complete")