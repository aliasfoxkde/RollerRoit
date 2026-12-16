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
var arena_polish: ArenaPolish
var ball_visuals: BallVisuals
var vfx_director: VfxDirector
var audio_manager: AudioManager
var player_input: PlayerInput
var settings_manager: SettingsManager
var tutorial: TutorialSystem
var tutorial_panel: Panel
var tutorial_label: Label
var _polish_time := 0.0
var _tutorial_started := false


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
	# Persisted settings override match defaults before validation.
	settings_manager = SettingsManager.new()
	add_child(settings_manager)
	settings_manager.load_settings()
	config.match_duration_seconds = settings_manager.get_setting("match_duration")
	config.target_score = settings_manager.get_setting("target_score")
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

	vfx_director = VfxDirector.new()
	vfx_director.set_match_director(match_director)
	vfx_director.set_ball_controller(ball_controller)
	vfx_director.set_contact_resolver(contact_resolver)
	vfx_director.set_settings_manager(settings_manager)
	add_child(vfx_director)

	audio_manager = AudioManager.new()
	add_child(audio_manager)
	_connect_audio_events()
	_apply_audio_settings()


func _setup_arena() -> void:
	arena_visuals = ArenaVisuals.new()
	arena_visuals.set_config(config)
	arena_visuals.set_settings_manager(settings_manager)
	add_child(arena_visuals)

	arena_polish = ArenaPolish.new()
	arena_polish.set_config(config)
	arena_polish.set_settings_manager(settings_manager)
	add_child(arena_polish)


func _setup_skaters() -> void:
	# Create 10 skater controllers and brains
	for i in range(10):
		var controller = SkaterController.new()
		controller.skater_id = i
		controller.team_id = 0 if i < 5 else 1  # 0-4 Riot, 5-9 Blitz
		controller.set_config(config)
		add_child(controller)
		controller.get_data().role = MatchDirector.ROLE_LINEUP[i % 5]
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
		visuals.set_settings_manager(settings_manager)
		controller.add_child(visuals)
		skater_visuals[i] = visuals


func _setup_ui() -> void:
	hud = HudPresenter.new()
	hud.set_match_director(match_director)
	hud.set_settings_manager(settings_manager)
	hud.set_ball_controller(ball_controller)
	add_child(hud)
	hud.minimap.arena_half_width = config.arena_half_width
	hud.minimap.arena_half_length = config.arena_half_length
	_setup_tutorial_overlay()

	# Ball visuals
	ball_visuals = BallVisuals.new()
	add_child(ball_visuals)

	chase_camera = ChaseCamera.new()
	add_child(chase_camera)
	chase_camera.set_settings_manager(settings_manager)
	# Camera follows player skater (id 0)
	chase_camera.set_target(skater_controllers[0])
	chase_camera.make_current()


func _setup_input() -> void:
	player_input = PlayerInput.new()
	add_child(player_input)
	player_input.set_target(skater_controllers[0], chase_camera)


func _position_skaters() -> void:
	# Position skaters at spawn locations (data position drives AI and visuals).
	for i in range(10):
		var controller = skater_controllers[i]
		var spawn_pos = _get_spawn_position(i)
		controller.global_position = spawn_pos
		controller.get_data().position = spawn_pos
		controller.get_data().velocity = Vector3.ZERO


func _setup_tutorial_overlay() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	tutorial_panel = Panel.new()
	tutorial_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	tutorial_panel.offset_left = -420.0
	tutorial_panel.offset_top = 120.0
	tutorial_panel.offset_right = 420.0
	tutorial_panel.offset_bottom = 176.0
	tutorial_panel.visible = false
	layer.add_child(tutorial_panel)
	tutorial_label = Label.new()
	tutorial_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	tutorial_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tutorial_label.add_theme_font_size_override("font_size", 20)
	tutorial_panel.add_child(tutorial_label)
	tutorial = TutorialSystem.new()
	add_child(tutorial)
	tutorial.tutorial_step_changed.connect(_on_tutorial_step)
	tutorial.tutorial_completed.connect(_on_tutorial_completed)


func _on_tutorial_step(_step: int) -> void:
	tutorial_panel.visible = tutorial.is_tutorial_active()
	tutorial_label.text = tutorial.get_step_text()


func _on_tutorial_completed() -> void:
	tutorial_panel.visible = false
	settings_manager.set_setting("tutorial_done", true)
	settings_manager.save_settings()


func _get_spawn_position(skater_id: int) -> Vector3:
	var team_id = 0 if skater_id < 5 else 1
	var index_in_team = skater_id if skater_id < 5 else skater_id - 5

	var z_offset = (
		-config.zone_center_offset + config.zone_radius + 6.0
		if team_id == Team.TeamId.RIOT
		else config.zone_center_offset - config.zone_radius - 6.0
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

	# AI pass and push requests are routed to the ball controller and contact resolver.
	for player_id in skater_brains:
		skater_brains[player_id].pass_requested.connect(_on_ai_pass_requested)
		skater_brains[player_id].push_requested.connect(_on_ai_push_requested)

	# Player actions (skater 0): push and pass.
	var player_controller = skater_controllers[0]
	player_controller.push_requested.connect(_on_player_push_requested)
	player_controller.pass_requested.connect(_on_player_pass_requested)

	# Reset the live ball when a kickoff begins.
	match_director.get_events().match_phase_changed.connect(_on_match_phase_changed)


func _connect_audio_events() -> void:
	# Connect match events to audio
	var events = match_director.get_events()
	events.score_changed.connect(_on_score_audio)
	events.match_phase_changed.connect(_on_phase_audio)

	# Connect ball events
	ball_controller.ball_caught.connect(_on_ball_caught_audio)
	ball_controller.ball_dropped.connect(_on_ball_dropped_audio)

	# Connect contact events
	contact_resolver.push_landed.connect(_on_push_landed_audio)


func _on_score_audio(_team_id: int, _new_score: int) -> void:
	audio_manager.play_sfx("score", Vector3.ZERO)


func _on_phase_audio(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		audio_manager.play_sfx("whistle", Vector3.ZERO)


func _on_ball_caught_audio(_player_id: int) -> void:
	audio_manager.play_sfx("catch", Vector3.ZERO)


func _on_ball_dropped_audio(_player_id: int) -> void:
	audio_manager.play_sfx("catch", Vector3.ZERO)


func _on_push_landed_audio(_attacker_id: int, _target_id: int) -> void:
	audio_manager.play_sfx("push_hit", Vector3.ZERO)


func _apply_audio_settings() -> void:
	# Apply persisted audio settings to the audio manager.
	audio_manager.set_sfx_volume(settings_manager.get_setting("sfx_volume"))
	audio_manager.set_music_volume(settings_manager.get_setting("music_volume"))


func _on_ai_pass_requested(player_id: int, target_id: int) -> void:
	ball_controller.throw_pass(player_id, target_id)


func _on_ai_push_requested(player_id: int, target_id: int) -> void:
	var attacker = skater_controllers[player_id].get_data()
	contact_resolver.attempt_push(attacker, skater_controllers[target_id].get_data())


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


func _on_match_phase_changed(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		ball_controller.reset_ball()
	if new_phase == MatchEvents.MatchPhase.PLAYING and not _tutorial_started:
		_tutorial_started = true
		if not settings_manager.get_setting("tutorial_done"):
			tutorial.start_tutorial()


func _check_ball_pickup() -> void:
	if not ball_controller.get_data().is_free():
		return

	var ball_pos = ball_controller.get_data().position
	# Nearest skater in range claims the ball (no iteration-order bias).
	var nearest_id := -1
	var nearest_dist := INF
	for player_id in skater_controllers:
		var skater = skater_controllers[player_id].get_data()
		if skater.is_stunned:
			continue
		var dist = skater.position.distance_to(ball_pos)
		var catch_range = config.catch_radius * skater.get_role_modifier("catch")
		if dist < catch_range and dist < nearest_dist:
			nearest_dist = dist
			nearest_id = player_id
	if nearest_id != -1:
		ball_controller.pickup(nearest_id)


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
	# Overtime runs the full loop so sudden-death zone control can be won.
	if (
		match_director.phase == MatchEvents.MatchPhase.PLAYING
		or match_director.phase == MatchEvents.MatchPhase.OVERTIME
	):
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
		visuals.update_visuals(
			controller.global_position, controller.data.facing, controller.data.velocity
		)

	# Update ball visual
	var ball_data = ball_controller.get_data()
	ball_visuals.update_position(ball_data.position)

	# Animate the crowd.
	_polish_time += delta
	arena_polish.animate_crowd(_polish_time)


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
