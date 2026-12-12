class_name GameRoot
extends Node
## Composition root: creates and wires all game systems.
## Lifecycle: setup -> kickoff -> match -> result -> restart.

var config: GameConfig
var match_director: MatchDirector
var arena_rules: ArenaRules
var contact_resolver: ContactResolver
var team_coordinator: TeamCoordinator
var ball_controller: BallController
var skater_controllers: Dictionary = {}  # player_id -> SkaterController
var skater_brains: Dictionary = {}  # player_id -> SkaterBrain
var skater_visuals: Dictionary = {}  # player_id -> SkaterVisuals
var hud: HudPresenter
var chase_camera: ChaseCamera
var arena_visuals: ArenaVisuals
var ball_visuals: BallVisuals
var impact_vfx: ImpactVFX
var player_input: PlayerInput


func _ready() -> void:
	_setup_config()
	_setup_systems()
	_setup_arena()
	_setup_skaters()
	_setup_ui()
	_setup_input()
	_connect_systems()
	_position_skaters()


func _setup_config() -> void:
	config = GameConfig.new()
	config.validate()


func _setup_systems() -> void:
	match_director = MatchDirector.new()
	match_director.config = config
	add_child(match_director)

	arena_rules = ArenaRules.new()
	arena_rules.set_config(config)
	add_child(arena_rules)

	contact_resolver = ContactResolver.new()
	contact_resolver.set_config(config)
	add_child(contact_resolver)

	team_coordinator = TeamCoordinator.new()
	team_coordinator.set_config(config)
	add_child(team_coordinator)

	ball_controller = BallController.new()
	ball_controller.set_config(config)
	add_child(ball_controller)


func _setup_arena() -> void:
	arena_visuals = ArenaVisuals.new()
	arena_visuals.set_config(config)
	add_child(arena_visuals)


func _setup_skaters() -> void:
	# Create 10 skater controllers and brains
	for i in range(10):
		var controller = SkaterController.new()
		controller.skater_id = i
		controller.team_id = Team.TeamId.RIOT if i < 5 else Team.TeamId.BLITZ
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

		# Add visual representation
		var visuals = SkaterVisuals.new()
		visuals.skater_id = i
		visuals.team_id = controller.team_id
		controller.add_child(visuals)
		skater_visuals[i] = visuals


func _setup_ui() -> void:
	hud = HudPresenter.new()
	hud.set_match_director(match_director)
	add_child(hud)

	# Ball visuals
	ball_visuals = BallVisuals.new()
	add_child(ball_visuals)

	# Impact/score/pass VFX
	impact_vfx = ImpactVFX.new()
	add_child(impact_vfx)

	chase_camera = ChaseCamera.new()
	add_child(chase_camera)
	# Camera follows player skater (id 0)
	chase_camera.set_target(skater_controllers[0])
	chase_camera.make_current()


func _setup_input() -> void:
	player_input = PlayerInput.new()
	add_child(player_input)
	player_input.set_target(skater_controllers[0], chase_camera)


func _position_skaters() -> void:
	# Position skaters at spawn locations
	for i in range(10):
		var controller = skater_controllers[i]
		var spawn_pos = _get_spawn_position(i)
		controller.global_position = spawn_pos
		controller.get_data().position = spawn_pos
		controller.get_data().velocity = Vector3.ZERO


func _get_spawn_position(skater_id: int) -> Vector3:
	var team_id = Team.TeamId.RIOT if skater_id < 5 else Team.TeamId.BLITZ
	var index_in_team = skater_id if skater_id < 5 else skater_id - 5

	var z_offset = (
		-config.arena_half_length + 5.0
		if team_id == Team.TeamId.RIOT
		else config.arena_half_length - 5.0
	)
	var x_offset = (index_in_team - 2) * 3.0

	return Vector3(x_offset, 0, z_offset)


func _connect_systems() -> void:
	# Ball controller needs live skater positions for carry/pass follow.
	ball_controller.set_skater_controllers(skater_controllers)

	# Director operates on the live skater data (kickoff repositioning, scoring).
	for player_id in skater_controllers:
		match_director.skaters[player_id] = skater_controllers[player_id].get_data()

	# Possession flags derive from ball state (single source of truth).
	ball_controller.ball_state_changed.connect(_sync_carrier_flags)
	contact_resolver.carrier_dropped.connect(_on_carrier_dropped)
	contact_resolver.push_landed.connect(_on_push_landed)
	match_director.get_events().score_changed.connect(_on_score_vfx)

	# AI pass requests are routed to the ball controller.
	for player_id in skater_brains:
		skater_brains[player_id].pass_requested.connect(_on_ai_pass_requested)

	# Player actions (skater 0): push and pass.
	var player_controller = skater_controllers[0]
	player_controller.push_requested.connect(_on_player_push_requested)
	player_controller.pass_requested.connect(_on_player_pass_requested)

	# Reset the live ball when a kickoff begins.
	match_director.get_events().match_phase_changed.connect(_on_match_phase_changed)


func _on_ai_pass_requested(player_id: int, target_id: int) -> void:
	ball_controller.throw_pass(player_id, target_id)
	_emit_pass_trail(player_id, target_id)


func _on_player_push_requested(player_id: int, _direction: Vector3) -> void:
	var attacker = skater_controllers[player_id].get_data()
	var target_id = _find_nearest_opponent(player_id)
	if target_id != -1:
		contact_resolver.attempt_push(attacker, skater_controllers[target_id].get_data())


func _find_nearest_opponent(player_id: int) -> int:
	var skater = skater_controllers[player_id].get_data()
	var push_range = config.push_range if config else 2.0
	var best_id = -1
	var best_dist = push_range
	for other_id in skater_controllers:
		if skater_controllers[other_id].team_id == skater.team_id:
			continue
		var d = skater_controllers[other_id].get_data().position.distance_to(skater.position)
		if d < best_dist:
			best_dist = d
			best_id = other_id
	return best_id


func _on_player_pass_requested(player_id: int) -> void:
	var target_id = _select_pass_target(player_id)
	if target_id != -1:
		ball_controller.throw_pass(player_id, target_id)
		_emit_pass_trail(player_id, target_id)


func _emit_pass_trail(from_id: int, to_id: int) -> void:
	var from_pos = skater_controllers[from_id].global_position
	var to_pos = skater_controllers[to_id].global_position
	var team_id: int = skater_controllers[from_id].team_id
	impact_vfx.emit_pass_trail(
		from_pos + Vector3(0, 1.0, 0), to_pos + Vector3(0, 1.0, 0), Team.TEAM_COLORS[team_id]
	)


func _on_push_landed(attacker_id: int, target_id: int) -> void:
	var target = skater_controllers[target_id]
	var attacker_team: int = skater_controllers[attacker_id].team_id
	impact_vfx.emit_impact(
		target.global_position + Vector3(0, 1.0, 0), Team.TEAM_COLORS[attacker_team], 1.2
	)


func _on_score_vfx(team_id: int, _score: int) -> void:
	var zone_center = arena_rules.get_zone_center(team_id)
	impact_vfx.emit_score_effect(
		Vector3(zone_center.x, 1.0, zone_center.z), Team.TEAM_COLORS[team_id]
	)


func _select_pass_target(passer_id: int) -> int:
	var passer = skater_controllers[passer_id]
	var passer_pos = passer.get_data().position
	var passer_team = passer.team_id
	var cam_forward = -chase_camera.global_transform.basis.z if chase_camera else Vector3.FORWARD

	# Prefer a teammate in the camera's aim cone; break ties by proximity.
	var best_id = -1
	var best_score = -INF
	for player_id in skater_controllers:
		if player_id == passer_id or skater_controllers[player_id].team_id != passer_team:
			continue
		var to_teammate = skater_controllers[player_id].get_data().position - passer_pos
		var distance = to_teammate.length()
		if distance < 0.1:
			continue
		var alignment = to_teammate.normalized().dot(cam_forward)
		if alignment <= 0.0:
			continue
		var score = alignment - distance * 0.01
		if score > best_score:
			best_score = score
			best_id = player_id

	if best_id == -1:
		# No teammate in cone: fall back to the nearest teammate.
		var nearest_dist = INF
		for player_id in skater_controllers:
			if player_id == passer_id or skater_controllers[player_id].team_id != passer_team:
				continue
			var d = skater_controllers[player_id].get_data().position.distance_to(passer_pos)
			if d < nearest_dist:
				nearest_dist = d
				best_id = player_id

	return best_id


func _sync_carrier_flags(_new_state: BallData.State) -> void:
	var ball = ball_controller.get_data()
	for player_id in skater_controllers:
		skater_controllers[player_id].get_data().is_carrier = (
			ball.is_carried() and ball.carrier_id == player_id
		)


func _on_carrier_dropped(player_id: int) -> void:
	ball_controller.drop(player_id)
	impact_vfx.emit_impact(
		ball_controller.get_data().position, Color("#F4F0E8"), 0.6
	)


func _on_match_phase_changed(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		ball_controller.reset_ball()


func _check_ball_pickup() -> void:
	if not ball_controller.get_data().is_free():
		return

	var ball_pos = ball_controller.get_data().position
	for player_id in skater_controllers:
		var skater = skater_controllers[player_id].get_data()
		if skater.position.distance_to(ball_pos) < config.catch_radius:
			ball_controller.pickup(player_id)
			break


func _check_zone_control(delta: float) -> void:
	if not ball_controller.get_data().is_carried():
		return

	var carrier_id = ball_controller.get_data().carrier_id
	var carrier = skater_controllers[carrier_id].get_data()
	var team_id = carrier.team_id
	var zone_center = arena_rules.get_zone_center(team_id)

	if carrier.position.distance_to(zone_center) <= config.zone_radius:
		match_director.update_zone_control(team_id, carrier_id, delta)
	else:
		match_director.clear_zone_control(team_id)


func _process(delta: float) -> void:
	# Countdown and post-whistle phases hold positions: no AI, no pickup.
	if match_director.phase == MatchEvents.MatchPhase.PLAYING:
		# Update AI for all skaters
		for player_id in skater_brains:
			var brain = skater_brains[player_id]
			var controller = skater_controllers[player_id]
			brain.update_ai(
				controller.get_data(), ball_controller.get_data(), _get_all_skater_data(), delta
			)

		# Apply AI target positions to skater controllers (except player skater 0)
		for player_id in range(1, 10):
			var brain = skater_brains[player_id]
			var controller = skater_controllers[player_id]
			var target_pos = brain.get_target_position()
			if target_pos != Vector3.ZERO:
				var direction = (target_pos - controller.global_position).normalized()
				controller.input_direction = Vector2(direction.x, direction.z)

		# Ball pickup and zone control (match loop).
		_check_ball_pickup()
		_check_zone_control(delta)

	# Update visuals
	for player_id in skater_visuals:
		var controller = skater_controllers[player_id]
		var visuals = skater_visuals[player_id]
		visuals.update_visuals(controller.global_position, controller.data.facing)
		visuals.set_carrier(controller.get_data().is_carrier)

	# Update ball visual
	var ball_data = ball_controller.get_data()
	ball_visuals.update_position(ball_data.position)


func _get_all_skater_data() -> Dictionary:
	var result = {}
	for player_id in skater_controllers:
		result[player_id] = skater_controllers[player_id].get_data()
	return result


func restart_match() -> void:
	# Reset all systems for new match
	match_director._reset_for_kickoff()
	ball_controller.reset_ball()
	team_coordinator.clear_assignments()
