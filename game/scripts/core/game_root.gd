class_name GameRoot
extends Node
## Composition root: creates and wires all game systems.
## Lifecycle: setup -> kickoff -> match -> result -> restart.

var config: GameConfig
var match_director: MatchDirector
var match_loop: MatchLoop
var arena_rules: ArenaRules
var contact_resolver: ContactResolver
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
var input_manager: InputManager
var settings_manager: SettingsManager
var tutorial: TutorialSystem
var tutorial_panel: Panel
var tutorial_label: Label
var pause_overlay: CanvasLayer
var key_remap_ui: KeyRemapUI
var _polish_time := 0.0
var _tutorial_started := false
var _paused := false
var _impact_shake_pending: bool = false
var _impact_shake_intensity: float = 1.0
var _fatigue_audio_cooldown: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_config()
	_setup_systems()
	_setup_arena()
	_setup_skaters()
	_setup_ui()
	_setup_input()
	_setup_pause_overlay()
	_connect_systems()
	_position_skaters()


func _setup_config() -> void:
	config = GameConfig.new()
	# Persisted settings override match defaults before validation.
	settings_manager = SettingsManager.new()
	add_child(settings_manager)
	settings_manager.load_settings()
	settings_manager.load_keybinds()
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



	ball_controller = BallController.new()
	ball_controller.set_config(config)
	add_child(ball_controller)

	match_loop = MatchLoop.new()
	match_loop.set_config(config)
	match_loop.set_director(match_director)
	match_loop.set_arena_rules(arena_rules)
	match_loop.set_ball_controller(ball_controller)
	add_child(match_loop)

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

	# Initialize pulsing neon materials for dynamic visual effects
	_initialize_pulsing_materials()


func _setup_arena() -> void:
	arena_visuals = ArenaVisuals.new()
	arena_visuals.set_config(config)
	arena_visuals.set_settings_manager(settings_manager)
	add_child(arena_visuals)

	arena_polish = ArenaPolish.new()
	arena_polish.set_config(config)
	arena_polish.set_settings_manager(settings_manager)
	add_child(arena_polish)

func _initialize_pulsing_materials() -> void:
	# Initialize pulsing neon materials for dynamic visual effects.
	# This is a placeholder; actual pulsing materials would be applied to specific objects.
	var pulsing_material = ToonMaterials.pulsing_neon(Palette.CYAN, 1.0, 2.0)
	# Store for later use by other systems
	set_meta("pulsing_material", pulsing_material)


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
		add_child(brain)
		skater_brains[i] = brain

		# Add visual representation
		var visuals = SkaterVisuals.new()
		visuals.skater_id = i
		visuals.team_id = controller.team_id
		visuals.set_settings_manager(settings_manager)
		visuals.set_config(config)
		controller.add_child(visuals)
		skater_visuals[i] = visuals

func _update_fatigue(delta: float) -> void:
	## Update fatigue for all skaters based on activity.
	## Fatigue increases with movement and decreases with rest.
	for skater_id in skater_controllers:
		var controller = skater_controllers[skater_id]
		var data = controller.get_data()
		var velocity_magnitude = data.velocity.length()
		var prev_fatigue = data.fatigue
		# Fatigue increases with movement (rate from config)
		if velocity_magnitude > 1.0:
			data.fatigue = min(data.fatigue + config.fatigue_gain_rate * delta, 1.0)
		# Fatigue decreases when resting (rate from config)
		else:
			data.fatigue = max(data.fatigue - config.fatigue_recovery_rate * delta, 0.0)
		# Play fatigue sound when crossing threshold (with cooldown)
		if prev_fatigue < config.fatigue_threshold and data.fatigue >= config.fatigue_threshold:
			if not _fatigue_audio_cooldown.has(skater_id) or _fatigue_audio_cooldown[skater_id] <= 0.0:
				audio_manager.play_sfx("fatigue", data.position)
				_fatigue_audio_cooldown[skater_id] = 3.0  # 3 second cooldown
		# Update fatigue visual effect (darkens skater when fatigued)
		if skater_visuals.has(skater_id):
			var visuals = skater_visuals[skater_id]
			if visuals.has_method("set_fatigue"):
				visuals.set_fatigue(data.fatigue)
		# Update cooldown
		if _fatigue_audio_cooldown.has(skater_id):
			_fatigue_audio_cooldown[skater_id] -= delta


func _setup_ui() -> void:
	hud = HudPresenter.new()
	hud.set_match_director(match_director)
	hud.set_settings_manager(settings_manager)
	hud.set_ball_controller(ball_controller)
	hud.set_config(config)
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
	chase_camera.set_config(config)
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


func _setup_pause_overlay() -> void:
	input_manager = InputManager.new()
	add_child(input_manager)

	pause_overlay = CanvasLayer.new()
	pause_overlay.layer = 10
	pause_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_overlay)

	var panel := Panel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -300.0
	panel.offset_top = -200.0
	panel.offset_right = 300.0
	panel.offset_bottom = 200.0
	pause_overlay.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(vbox)

	var title := Label.new()
	title.text = "Paused"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	vbox.add_child(title)

	var resume_btn := Button.new()
	resume_btn.text = "Resume"
	resume_btn.focus_mode = Control.FOCUS_ALL
	resume_btn.pressed.connect(_toggle_pause)
	vbox.add_child(resume_btn)

	var controls_btn := Button.new()
	controls_btn.text = "Controls"
	controls_btn.focus_mode = Control.FOCUS_ALL
	controls_btn.pressed.connect(_show_controls)
	vbox.add_child(controls_btn)

	key_remap_ui = KeyRemapUI.new()
	key_remap_ui.visible = false
	key_remap_ui.remap_completed.connect(_on_remap_completed)
	pause_overlay.add_child(key_remap_ui)

	pause_overlay.visible = false


func _toggle_pause() -> void:
	_paused = not _paused
	pause_overlay.visible = _paused
	get_tree().paused = _paused


func _show_controls() -> void:
	key_remap_ui.visible = not key_remap_ui.visible


func _on_remap_completed(_action: String, _event: InputEvent) -> void:
	settings_manager.save_keybinds()


func _get_spawn_position(skater_id: int) -> Vector3:
	var team_id = Team.TeamId.RIOT if skater_id < 5 else Team.TeamId.BLITZ
	var index_in_team = skater_id if skater_id < 5 else skater_id - 5
	return arena_rules.get_spawn_position(team_id, index_in_team)


func _connect_systems() -> void:
	# Ball controller needs live skater positions for carry/pass follow.
	ball_controller.set_skater_controllers(skater_controllers)
	match_loop.set_skater_controllers(skater_controllers)
	match_loop.set_skater_brains(skater_brains)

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
	events.streak_bonus.connect(_on_streak_bonus_audio)

	# Connect ball events
	ball_controller.ball_caught.connect(_on_ball_caught_audio)
	ball_controller.ball_dropped.connect(_on_ball_dropped_audio)

	# Connect contact events
	contact_resolver.push_landed.connect(_on_push_landed_audio)
	contact_resolver.impact_shake_requested.connect(_on_impact_shake)


func _on_score_audio(_team_id: int, _new_score: int) -> void:
	audio_manager.play_sfx("score", Vector3.ZERO)

func _on_streak_bonus_audio(_team_id: int, _streak_count: int) -> void:
	audio_manager.play_sfx("streak_bonus", Vector3.ZERO)


func _on_phase_audio(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		audio_manager.play_sfx("whistle", Vector3.ZERO)


func _on_ball_caught_audio(_player_id: int) -> void:
	audio_manager.play_sfx("catch", Vector3.ZERO)


func _on_ball_dropped_audio(_player_id: int) -> void:
	audio_manager.play_sfx("catch", Vector3.ZERO)


func _on_impact_shake(intensity: float) -> void:
	_impact_shake_pending = true
	_impact_shake_intensity = intensity


func _on_push_landed_audio(_attacker_id: int, _target_id: int) -> void:
	audio_manager.play_sfx("push_hit", Vector3.ZERO)


func _apply_audio_settings() -> void:
	# Apply persisted audio settings to the audio manager.
	audio_manager.set_sfx_volume(settings_manager.get_setting("sfx_volume"))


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
	var push_range = config.push_range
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


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if _paused:
		return
	# Countdown and post-whistle phases hold positions: no AI, no pickup.
	# Overtime runs the full loop so sudden-death zone control can be won.
	match_loop.tick(delta)
	_update_fatigue(delta)

	# Update visuals
	for player_id in skater_visuals:
		var controller = skater_controllers[player_id]
		var visuals = skater_visuals[player_id]
		visuals.update_visuals(
			controller.global_position, controller.data.facing, controller.data.velocity
		)

	# Camera shake on impacts
	if chase_camera and _impact_shake_pending:
		chase_camera.trigger_shake(_impact_shake_intensity)
		_impact_shake_pending = false
		_impact_shake_intensity = 1.0

	# Update ball visual
	var ball_data = ball_controller.get_data()
	ball_visuals.update_position(ball_data.position)

	# Animate the crowd.
	_polish_time += delta
	arena_polish.animate_crowd(_polish_time)


func restart_match() -> void:
	# Reset all systems for new match
	match_director._reset_for_kickoff()
	ball_controller.reset_ball()
