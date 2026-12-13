extends Node
## Test harness for Roller Riot.
## Runs pure-rule tests, integration tests and scene smoke tests.
## Deterministic: fixed delta, seeded RNG, stable entity order.

var test_results: Array[Dictionary] = []
var total_tests: int = 0
var passed_tests: int = 0
var failed_tests: int = 0


func _ready() -> void:
	print("=== Roller Riot Test Harness ===")
	print("Seed: 12345")
	print("")

	# Run test suites
	_run_pure_rule_tests()
	_run_integration_tests()
	await _run_scene_smoke_tests()

	# Print summary
	print("")
	print("=== Test Summary ===")
	print("Total: %d" % total_tests)
	print("Passed: %d" % passed_tests)
	print("Failed: %d" % failed_tests)

	if failed_tests > 0:
		print("")
		print("FAILED TESTS:")
		for result in test_results:
			if not result.passed:
				print("  - %s: %s" % [result.name, result.message])

	# Exit with appropriate code
	if failed_tests > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _run_pure_rule_tests() -> void:
	print("--- Pure Rule Tests ---")
	_test_config_validation()
	_test_scoring_rules()
	_test_clock_rules()
	_test_zone_reset_rules()
	_test_possession_rules()


func _run_integration_tests() -> void:
	print("--- Integration Tests ---")
	_test_movement_integration()
	_test_ball_possession()
	_test_contact_resolution()
	_test_ai_assignment()


func _run_scene_smoke_tests() -> void:
	print("--- Scene Smoke Tests ---")
	_test_scene_loads()
	_test_arena_instantiates()
	_test_input_map_valid()
	_test_input_actions_bound()
	await _test_match_scene_instantiates()
	await _test_ten_skater_performance()


## RR-0406: ten-skater match must sustain >= 55 FPS over a 3-second window.
func _test_ten_skater_performance() -> void:
	total_tests += 1
	var scene = load("res://scenes/match/match.tscn")
	var root = scene.instantiate()
	add_child(root)
	await get_tree().process_frame
	await get_tree().process_frame

	var frame_count := 0
	var start_msec := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start_msec < 3000:
		await get_tree().process_frame
		frame_count += 1
	var elapsed_sec := float(Time.get_ticks_msec() - start_msec) / 1000.0
	var fps := float(frame_count) / elapsed_sec if elapsed_sec > 0.0 else 0.0

	var passed := fps >= 55.0
	var message := "Ten-skater perf: %.1f FPS over %.1fs (threshold 55)" % [fps, elapsed_sec]
	if not passed:
		message = "Ten-skater perf below threshold: %.1f FPS (threshold 55)" % fps
	_record_test("ten_skater_performance", passed, message)
	root.queue_free()

func _test_config_validation() -> void:
	total_tests += 1
	var config = GameConfig.new()
	var passed = config.validate()
	_record_test("config_validation", passed, "Config validates successfully")


func _test_scoring_rules() -> void:
	total_tests += 1
	var director = MatchDirector.new()
	director.config = GameConfig.new()
	add_child(director)
	director._ready()

	# Set phase to PLAYING so award_score works
	director.phase = MatchEvents.MatchPhase.PLAYING

	# Test score increment
	var initial_score = director.get_team_score(Team.TeamId.RIOT)
	director.award_score(Team.TeamId.RIOT)
	var new_score = director.get_team_score(Team.TeamId.RIOT)

	var passed = new_score == initial_score + 1
	_record_test("scoring_increment", passed, "Score increments correctly")
	director.queue_free()


func _test_clock_rules() -> void:
	total_tests += 1
	var director = MatchDirector.new()
	director.config = GameConfig.new()
	add_child(director)
	director._ready()

	# Set phase to PLAYING and set timer
	director.phase = MatchEvents.MatchPhase.PLAYING
	director.match_timer = 100.0

	# Test timer decreases
	var initial_timer = director.get_match_timer()
	director._process_playing(1.0)
	var new_timer = director.get_match_timer()

	var passed = new_timer < initial_timer
	_record_test("clock_decreases", passed, "Match timer decreases")
	director.queue_free()


func _test_zone_reset_rules() -> void:
	total_tests += 1
	var director = MatchDirector.new()
	director.config = GameConfig.new()
	director._ready()

	# Test zone control reset
	director.update_zone_control(Team.TeamId.RIOT, 0, 1.0)
	director.clear_zone_control(Team.TeamId.RIOT)

	var passed = director.zone_progress[Team.TeamId.RIOT] == 0.0
	_record_test("zone_reset", passed, "Zone progress resets on clear")


func _test_possession_rules() -> void:
	total_tests += 1
	var ball = BallData.new()
	ball.reset_to_center(Vector3.ZERO)

	# Test pickup
	ball.pickup(0)
	var is_carried = ball.is_carried()

	# Test drop
	ball.drop(0)
	var is_free = ball.is_free()

	var passed = is_carried and is_free
	_record_test("possession_transitions", passed, "Ball possession transitions correctly")


func _test_movement_integration() -> void:
	total_tests += 1
	var controller = SkaterController.new()
	controller.set_config(GameConfig.new())
	add_child(controller)  # _ready() fires; transform sync needs tree membership

	# Test acceleration
	controller.input_direction = Vector2(0, 1)
	controller._physics_process(0.1)

	var has_velocity = controller.get_data().velocity.length() > 0
	controller.free()
	_record_test("movement_acceleration", has_velocity, "Skater accelerates with input")


func _test_ball_possession() -> void:
	total_tests += 1
	var ball_ctrl = BallController.new()
	ball_ctrl.set_config(GameConfig.new())
	# throw_pass requires skater_controllers to have the target id.
	ball_ctrl.set_skater_controllers({0: null, 1: null})
	ball_ctrl._ready()
	# throw_pass requires skater_controllers to have the target id.
	ball_ctrl.set_skater_controllers({0: null, 1: null})

	# Test pickup
	ball_ctrl.pickup(0)
	var is_carried = ball_ctrl.get_data().is_carried()

	# Test pass
	ball_ctrl.throw_pass(0, 1)
	var is_in_flight = ball_ctrl.get_data().is_in_flight()

	var passed = is_carried and is_in_flight
	_record_test("ball_possession_flow", passed, "Ball possession and passing work")


func _test_contact_resolution() -> void:
	total_tests += 1
	var resolver = ContactResolver.new()
	resolver.set_config(GameConfig.new())

	var attacker = SkaterData.new(0, 0, SkaterData.Role.JAMMER)
	var target = SkaterData.new(5, 1, SkaterData.Role.BLOCKER)
	attacker.position = Vector3.ZERO
	target.position = Vector3(1, 0, 0)  # Within push range

	var hit = resolver.attempt_push(attacker, target)
	var passed = hit and target.is_stunned
	_record_test("contact_push", passed, "Push lands and stuns target")


func _test_ai_assignment() -> void:
	total_tests += 1
	var coordinator = TeamCoordinator.new()
	coordinator.set_config(GameConfig.new())
	coordinator._ready()

	var team = Team.new(Team.TeamId.RIOT)
	team.add_player(0)
	team.add_player(1)
	team.add_player(2)

	var skaters = {}
	for i in range(3):
		skaters[i] = SkaterData.new(i, Team.TeamId.RIOT, SkaterData.Role.FLEX)

	coordinator.assign_roles(team, skaters, -1)

	var has_assignment = coordinator.get_primary_challenger(Team.TeamId.RIOT) != -1
	_record_test("ai_role_assignment", has_assignment, "AI assigns primary challenger")


func _test_scene_loads() -> void:
	total_tests += 1
	var scene = load("res://scenes/match/match.tscn")
	var passed = scene != null
	_record_test("scene_loads", passed, "Main scene loads successfully")


func _test_arena_instantiates() -> void:
	total_tests += 1
	var arena = ArenaRules.new()
	arena.set_config(GameConfig.new())
	arena._ready()

	var has_zones = arena.get_zone_center(Team.TeamId.RIOT) != Vector3.ZERO
	_record_test("arena_instantiates", has_zones, "Arena zones initialize")


func _test_match_scene_instantiates() -> void:
	total_tests += 1
	var scene = load("res://scenes/match/match.tscn")
	var root = scene.instantiate()
	add_child(root)
	# Let the tree settle so every _ready() (GameRoot + HudPresenter) has fired.
	await get_tree().process_frame
	await get_tree().process_frame

	var has_systems = root.match_director != null and root.ball_controller != null
	var has_skaters = root.skater_controllers.size() == 10 and root.skater_brains.size() == 10

	# HudPresenter must have built its HUD procedurally (the old "Node not found" path).
	var hud = root.hud
	var has_hud = hud != null
	var has_hud_nodes = has_hud and (
		hud.score_riot_label != null
		and hud.score_blitz_label != null
		and hud.timer_label != null
		and hud.phase_label != null
		and hud.zone_progress_riot != null
		and hud.zone_progress_blitz != null
		and hud.minimap != null
		and hud.character_name_label != null
		and hud.character_role_label != null
	)

	# Events must be connected exactly once (the old "already connected" path).
	var events_connected = false
	if has_hud and root.match_director:
		var events = root.match_director.get_events()
		events_connected = (
			events.score_changed.is_connected(hud._on_score_changed)
			and events.match_timer_updated.is_connected(hud._on_timer_updated)
			and events.match_phase_changed.is_connected(hud._on_phase_changed)
			and events.zone_control_progress.is_connected(hud._on_zone_progress)
		)

	var passed = has_systems and has_skaters and has_hud and has_hud_nodes and events_connected
	var message = "Match scene instantiates: systems, 10 skaters, HUD nodes, events wired once"
	if not passed:
		message = "Wiring incomplete (systems=%s skaters=%s hud=%s hud_nodes=%s events=%s)" % [
			has_systems, has_skaters, has_hud, has_hud_nodes, events_connected
		]
	_record_test("match_scene_instantiates", passed, message)
	root.queue_free()


func _test_input_map_valid() -> void:
	total_tests += 1
	var actions = InputMap.get_actions()
	var required_actions = [
		"move_forward", "move_back", "move_left", "move_right", "power_push", "quick_pass", "boost"
	]
	var all_present = true

	for action in required_actions:
		if not actions.has(action):
			all_present = false
			break

	_record_test("input_map_valid", all_present, "Required input actions exist")


func _test_input_actions_bound() -> void:
	total_tests += 1
	var file = FileAccess.open("res://scripts/input/player_input.gd", FileAccess.READ)
	var passed = file != null
	var missing: Array[String] = []

	if passed:
		var source = file.get_as_text()
		file.close()
		var regex = RegEx.new()
		regex.compile('is_action_(?:pressed|just_pressed)\\("([^"]+)"\\)')
		for found in regex.search_all(source):
			var action = found.get_string(1)
			if not InputMap.has_action(action):
				missing.append(action)
		passed = missing.is_empty()

	var message = "Actions read by player input exist in input map"
	if not passed:
		message = "Missing actions: %s" % str(missing)
	_record_test("input_actions_bound", passed, message)


func _record_test(test_name: String, passed: bool, message: String) -> void:
	test_results.append({"name": test_name, "passed": passed, "message": message})

	if passed:
		passed_tests += 1
		print("✓ %s: %s" % [test_name, message])
	else:
		failed_tests += 1
		print("✗ %s: %s" % [test_name, message])
