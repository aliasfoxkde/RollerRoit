class_name VfxDirector
extends Node
## Subscribes to match events and drives presentation-only effects:
## impact particles on contact, score bursts, zone-start pulses, catch/drop puffs.
## Never mutates gameplay state (read-only event consumer).

const RIOT_PINK := Color("#FF2E91")
const BLITZ_LIME := Color("#B7F52B")
const ELECTRIC_CYAN := Color("#36D9F2")
const CHALK := Color("#F4F0E8")
const BOOST_TRAIL_INTERVAL := 0.1  # Emit trail every 100ms

var impact_vfx: ImpactVFX
var match_director: MatchDirector
var ball_controller: BallController
var contact_resolver: ContactResolver
var settings_manager: SettingsManager
var _events_connected := false
var _boost_trail_timer := 0.0


func _ready() -> void:
	impact_vfx = ImpactVFX.new()
	add_child(impact_vfx)
	if match_director:
		_connect_events()


func set_match_director(director: MatchDirector) -> void:
	match_director = director
	if is_inside_tree():
		_connect_events()


func set_ball_controller(controller: BallController) -> void:
	ball_controller = controller
	if ball_controller and is_inside_tree():
		if not ball_controller.ball_caught.is_connected(_on_ball_caught):
			ball_controller.ball_caught.connect(_on_ball_caught)
		if not ball_controller.ball_dropped.is_connected(_on_ball_dropped):
			ball_controller.ball_dropped.connect(_on_ball_dropped)
		if not ball_controller.ball_state_changed.is_connected(_on_ball_state_changed):
			ball_controller.ball_state_changed.connect(_on_ball_state_changed)


func set_contact_resolver(resolver: ContactResolver) -> void:
	contact_resolver = resolver
	if contact_resolver and is_inside_tree():
		if not contact_resolver.push_landed.is_connected(_on_push_landed):
			contact_resolver.push_landed.connect(_on_push_landed)


func set_settings_manager(manager: SettingsManager) -> void:
	settings_manager = manager


func _should_reduce_motion() -> bool:
	if settings_manager == null:
		return false
	return settings_manager.get_setting("reduce_flashing") or settings_manager.get_setting("reduce_motion")

func _should_reduce_fatigue_vfx(fatigue: float) -> bool:
	# Returns true if fatigue VFX should be reduced (fatigue < 0.5).
	return fatigue < 0.5

func get_fatigue_vfx_intensity(fatigue: float) -> float:
	# Returns fatigue VFX intensity (0.0 to 1.0).
	return clamp(fatigue, 0.0, 1.0)


func _connect_events() -> void:
	if _events_connected or not match_director:
		return
	var events := match_director.get_events()
	if not events.score_changed.is_connected(_on_score_changed):
		events.score_changed.connect(_on_score_changed)
	if not events.zone_control_started.is_connected(_on_zone_started):
		events.zone_control_started.connect(_on_zone_started)
	if not events.streak_bonus.is_connected(_on_streak_bonus):
		events.streak_bonus.connect(_on_streak_bonus)
	_events_connected = true


func _team_color(team_id: int) -> Color:
	if settings_manager == null:
		return RIOT_PINK if team_id == Team.TeamId.RIOT else BLITZ_LIME
	var cb_mode: String = settings_manager.get_setting("colorblind_mode")
	return Team.get_color_for_mode(team_id, cb_mode)


func _emit_screen_flash(color: Color, duration: float) -> void:
	# Brief screen flash for high-intensity impacts.
	var flash := ColorRect.new()
	flash.color = Color(color, 0.3)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	get_tree().root.add_child(flash)

	# Fade out and remove.
	var tween = flash.create_tween()
	tween.tween_property(flash, "color:a", 0.0, duration)
	tween.tween_callback(flash.queue_free)


func _on_push_landed(attacker_id: int, _target_id: int) -> void:
	var attacker_pos = _skater_position(attacker_id)
	if attacker_pos != Vector3.INF:
		var intensity = 0.6 if _should_reduce_motion() else 1.2
		impact_vfx.emit_impact(attacker_pos, ELECTRIC_CYAN, intensity)
		# Screen flash for high-intensity impacts.
		if intensity > 1.0:
			_emit_screen_flash(ELECTRIC_CYAN, 0.15)


func _on_score_changed(team_id: int, _new_score: int) -> void:
	var intensity = 1.0 if _should_reduce_motion() else 2.0
	impact_vfx.emit_impact(Vector3.ZERO, _team_color(team_id), intensity)


func _on_zone_started(team_id: int, _player_id: int) -> void:
	var intensity = 0.4 if _should_reduce_motion() else 0.8
	impact_vfx.emit_impact(Vector3.ZERO, _team_color(team_id), intensity)

func _on_streak_bonus(team_id: int, _streak_count: int) -> void:
	# Streak bonus - celebratory flash
	var color := _team_color(team_id)
	_emit_screen_flash(color, 0.25)


func _on_ball_caught(player_id: int) -> void:
	var pos = _skater_position(player_id)
	if pos != Vector3.INF:
		impact_vfx.emit_impact(pos, CHALK, 0.6)


func _on_ball_dropped(player_id: int) -> void:
	var pos = _skater_position(player_id)
	if pos != Vector3.INF:
		impact_vfx.emit_impact(pos, CHALK, 0.6)


func _on_ball_state_changed(new_state: BallData.State) -> void:
	# Emit pass trail when ball goes in flight
	if new_state == BallData.State.IN_FLIGHT and ball_controller:
		var ball_data = ball_controller.get_data()
		var from_pos = _skater_position(ball_data.pass_from_id)
		var to_pos = _skater_position(ball_data.pass_target_id)
		if from_pos != Vector3.INF and to_pos != Vector3.INF:
			var team_id = ball_controller.skater_controllers[ball_data.pass_from_id].team_id
			impact_vfx.emit_pass_trail(from_pos, to_pos, _team_color(team_id))


func _skater_position(skater_id: int) -> Vector3:
	if ball_controller == null:
		return Vector3.INF
	var controllers: Dictionary = ball_controller.skater_controllers
	if not controllers.has(skater_id):
		return Vector3.INF
	return controllers[skater_id].get_data().position


func _process(delta: float) -> void:
	_boost_trail_timer += delta
	if _boost_trail_timer < BOOST_TRAIL_INTERVAL:
		return
	_boost_trail_timer = 0.0

	if ball_controller == null:
		return

	# Check all skaters for boost state
	var controllers: Dictionary = ball_controller.skater_controllers
	for skater_id in controllers:
		var controller = controllers[skater_id]
		if controller.is_boosting:
			var pos = controller.get_data().position
			var team_id = controller.team_id
			# Emit low-intensity trail in team color
			impact_vfx.emit_impact(pos, _team_color(team_id), 0.3)
