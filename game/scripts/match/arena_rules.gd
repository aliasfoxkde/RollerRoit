class_name ArenaRules
extends Node
## Arena boundaries, zones, and spatial queries.

signal skater_entered_zone(team_id: int, player_id: int)
signal skater_exited_zone(team_id: int, player_id: int)
signal skater_out_of_bounds(player_id: int)

var config: GameConfig
var _zone_centers: Dictionary = {}  # team_id -> Vector3
var _skater_in_zone: Dictionary = {}  # player_id -> bool


func _ready() -> void:
	_setup_zones()


func _setup_zones() -> void:
	if not config:
		return

	# Riot scores in Blitz zone (positive Z), Blitz scores in Riot zone (negative Z)
	_zone_centers[Team.TeamId.RIOT] = Vector3(0, 0, config.zone_center_offset)
	_zone_centers[Team.TeamId.BLITZ] = Vector3(0, 0, -config.zone_center_offset)


func set_config(cfg: GameConfig) -> void:
	config = cfg
	_setup_zones()


func is_in_zone(player_position: Vector3, team_id: int) -> bool:
	if not config:
		return false

	var zone_center = _zone_centers[team_id]
	var distance = player_position.distance_to(zone_center)
	return distance <= config.zone_radius


func is_out_of_bounds(position: Vector3) -> bool:
	if not config:
		return false

	return abs(position.x) > config.arena_half_width or abs(position.z) > config.arena_half_length


func clamp_to_arena(position: Vector3) -> Vector3:
	if not config:
		return position

	var clamped = position
	clamped.x = clampf(position.x, -config.arena_half_width, config.arena_half_width)
	clamped.z = clampf(position.z, -config.arena_half_length, config.arena_half_length)
	return clamped


func update_zone_tracking(player_id: int, team_id: int, position: Vector3) -> void:
	var was_in_zone = _skater_in_zone.get(player_id, false)
	var is_now_in_zone = is_in_zone(position, team_id)

	if is_now_in_zone and not was_in_zone:
		_skater_in_zone[player_id] = true
		skater_entered_zone.emit(team_id, player_id)
	elif not is_now_in_zone and was_in_zone:
		_skater_in_zone[player_id] = false
		skater_exited_zone.emit(team_id, player_id)

func get_fatigue_zone_penalty(fatigue: float) -> float:
	# Fatigued skaters have reduced zone effectiveness.
	return 1.0 - fatigue * 0.2


func get_zone_center(team_id: int) -> Vector3:
	return _zone_centers.get(team_id, Vector3.ZERO)


func get_spawn_position(team_id: int, player_index: int) -> Vector3:
	if not config:
		return Vector3.ZERO
	return spawn_position(config, team_id, player_index)


## Single owner of kickoff spawn slots: game_root, MatchDirector reset,
## greybox markers and tests all read this formula.
static func spawn_position(config: GameConfig, team_id: int, player_index: int) -> Vector3:
	var spawn_z = (
		-config.arena_half_length + 10.0
		if team_id == Team.TeamId.RIOT
		else config.arena_half_length - 10.0
	)
	var spawn_x = (player_index - 2) * 5.0
	return Vector3(spawn_x, 0, spawn_z)
