extends Node
## RR-0702: performance/stability soak.
## Runs multiple seeded 5v5 matches back-to-back, monitoring memory growth
## and simulation stability. Fails on unbounded memory growth or softlock.

const DELTA := 1.0 / 60.0
const MAX_TICKS := 18000
const SOAK_MATCHES := 5
const MEMORY_GROWTH_LIMIT_MB := 50.0  # total growth across all matches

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
var total_ticks: int = 0
var memory_samples: Array[float] = []
var tick_times_ms: Array[float] = []


func _ready() -> void:
	print("=== RR-0702 Performance/Stability Soak ===")
	print("Matches: %d, max ticks per match: %d" % [SOAK_MATCHES, MAX_TICKS])

	_setup_systems()

	var baseline_mem := _get_memory_mb()
	print("Baseline memory: %.1f MB" % baseline_mem)

	for match_idx in range(SOAK_MATCHES):
		var seed := 12345 + match_idx * 7919
		print("\n--- Match %d (seed %d) ---" % [match_idx + 1, seed])
		_run_single_match(seed)
		var mem := _get_memory_mb()
		memory_samples.append(mem)
		print("  Memory after match: %.1f MB" % mem)

	# Verify memory didn't grow unboundedly.
	var peak_mem: float = 0.0
	for m in memory_samples:
		peak_mem = max(peak_mem, m)
	var growth := peak_mem - baseline_mem
	print("\nMemory growth: %.1f MB (limit %.1f MB)" % [growth, MEMORY_GROWTH_LIMIT_MB])

	_assert_bool("memory_stable", growth < MEMORY_GROWTH_LIMIT_MB)
	_assert_bool("all_matches_completed", total_ticks < SOAK_MATCHES * MAX_TICKS)

	# Performance percentiles
	tick_times_ms.sort()
	var p50 := tick_times_ms[int(tick_times_ms.size() * 0.50)]
	var p95 := tick_times_ms[int(tick_times_ms.size() * 0.95)]
	var p99 := tick_times_ms[int(tick_times_ms.size() * 0.99)]
	print("\nTick time percentiles (ms): p50=%.3f p95=%.3f p99=%.3f" % [p50, p95, p99])
	_assert_bool("p99_under_16ms", p99 < 16.0)

	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)

	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _get_memory_mb() -> float:
	# OS.get_static_memory_usage() returns bytes of static memory.
	return float(OS.get_static_memory_usage()) / (1024.0 * 1024.0)


func _setup_systems() -> void:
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
		skater_brains[i] = brain

	contact_resolver.carrier_dropped.connect(
		func(player_id: int) -> void: ball_controller.drop(player_id)
	)


func _run_single_match(seed: int) -> void:
	# Reset state for a fresh match.
	director.phase = MatchEvents.MatchPhase.KICKOFF
	director.match_timer = config.match_duration_seconds if config else 210.0
	director.teams[Team.TeamId.RIOT].reset_score()
	director.teams[Team.TeamId.BLITZ].reset_score()
	director.zone_progress = {Team.TeamId.RIOT: 0.0, Team.TeamId.BLITZ: 0.0}

	for i in range(10):
		skater_brains[i].rng.seed = seed * 31 + i
		skater_controllers[i].get_data().is_stunned = false
		skater_controllers[i].get_data().is_carrier = false

	_position_kickoff_lanes()
	ball_controller.reset_ball()
	director._start_playing()

	var ticks := 0
	var match_start := Time.get_ticks_usec()
	while ticks < MAX_TICKS and director.phase != MatchEvents.MatchPhase.FINISHED:
		var tick_start := Time.get_ticks_usec()
		_simulate_tick(DELTA)
		var tick_end := Time.get_ticks_usec()
		tick_times_ms.append(float(tick_end - tick_start) / 1000.0)
		ticks += 1

	total_ticks += ticks
	var match_duration_ms := float(Time.get_ticks_usec() - match_start) / 1000.0
	print("  Completed in %d ticks (%.1f ms total, %.2f ms/tick avg), score %d-%d" % [
		ticks,
		match_duration_ms,
		match_duration_ms / ticks,
		director.get_team_score(Team.TeamId.RIOT),
		director.get_team_score(Team.TeamId.BLITZ)
	])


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


func _simulate_tick(delta: float) -> void:
	director._physics_process(delta)

	if director.phase != MatchEvents.MatchPhase.PLAYING:
		return

	for player_id in skater_brains:
		var brain = skater_brains[player_id]
		var controller = skater_controllers[player_id]
		brain.update_ai(
			controller.get_data(), ball_controller.get_data(), _get_all_skater_data(), delta
		)
		_apply_ai_movement(controller, brain, delta)

	ball_controller._physics_process(delta)
	_check_ball_pickup()
	_check_zone_control(delta)


func _apply_ai_movement(controller: SkaterController, brain: SkaterBrain, delta: float) -> void:
	var skater = controller.get_data()
	var target = brain.get_target_position()
	var to_target = target - skater.position
	if to_target.length() > 0.1:
		var direction = to_target.normalized()
		controller.input_direction = Vector2(direction.x, direction.z)
	else:
		controller.input_direction = Vector2.ZERO

	controller._physics_process(delta)


func _check_ball_pickup() -> void:
	if not ball_controller.get_data().is_free():
		return

	var ball_pos = ball_controller.get_data().position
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
	var zone_center = arena_rules.get_zone_center(team_id)
	var distance_to_zone = carrier.position.distance_to(zone_center)

	if distance_to_zone <= config.zone_radius:
		director.update_zone_control(team_id, carrier_id, delta)
	else:
		director.clear_zone_control(team_id)


func _get_all_skater_data() -> Dictionary:
	var result = {}
	for player_id in skater_controllers:
		result[player_id] = skater_controllers[player_id].get_data()
	return result


func _assert_bool(name: String, passed: bool) -> void:
	if passed:
		tests_passed += 1
		print("✓ %s" % name)
	else:
		tests_failed += 1
		print("✗ %s" % name)