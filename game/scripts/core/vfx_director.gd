class_name VfxDirector
extends Node
## Subscribes to match events and drives presentation-only effects:
## impact particles on contact, score bursts, zone-start pulses, catch/drop puffs.
## Never mutates gameplay state (read-only event consumer).

var impact_vfx: ImpactVFX
var match_director: MatchDirector
var ball_controller: BallController
var contact_resolver: ContactResolver
var _events_connected := false

const RIOT_PINK := Color("#FF2E91")
const BLITZ_LIME := Color("#B7F52B")
const ELECTRIC_CYAN := Color("#36D9F2")
const CHALK := Color("#F4F0E8")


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


func set_contact_resolver(resolver: ContactResolver) -> void:
	contact_resolver = resolver
	if contact_resolver and is_inside_tree():
		if not contact_resolver.push_landed.is_connected(_on_push_landed):
			contact_resolver.push_landed.connect(_on_push_landed)


func _connect_events() -> void:
	if _events_connected or not match_director:
		return
	var events := match_director.get_events()
	if not events.score_changed.is_connected(_on_score_changed):
		events.score_changed.connect(_on_score_changed)
	if not events.zone_control_started.is_connected(_on_zone_started):
		events.zone_control_started.connect(_on_zone_started)
	_events_connected = true


func _team_color(team_id: int) -> Color:
	return RIOT_PINK if team_id == Team.TeamId.RIOT else BLITZ_LIME


func _on_push_landed(attacker_id: int, _target_id: int) -> void:
	var attacker_pos = _skater_position(attacker_id)
	if attacker_pos != Vector3.INF:
		impact_vfx.emit_impact(attacker_pos, ELECTRIC_CYAN, 1.2)


func _on_score_changed(team_id: int, _new_score: int) -> void:
	impact_vfx.emit_score_effect(Vector3.ZERO, _team_color(team_id))


func _on_zone_started(team_id: int, _player_id: int) -> void:
	impact_vfx.emit_impact(Vector3.ZERO, _team_color(team_id), 0.8)


func _on_ball_caught(player_id: int) -> void:
	var pos = _skater_position(player_id)
	if pos != Vector3.INF:
		impact_vfx.emit_impact(pos, CHALK, 0.6)


func _on_ball_dropped(player_id: int) -> void:
	var pos = _skater_position(player_id)
	if pos != Vector3.INF:
		impact_vfx.emit_impact(pos, CHALK, 0.6)


func _skater_position(skater_id: int) -> Vector3:
	if ball_controller == null:
		return Vector3.INF
	var controllers: Dictionary = ball_controller.skater_controllers
	if not controllers.has(skater_id):
		return Vector3.INF
	return controllers[skater_id].get_data().position