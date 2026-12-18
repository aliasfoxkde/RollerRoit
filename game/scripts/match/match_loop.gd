class_name MatchLoop
extends Node
## Owns the per-tick match rules: AI routing, ball pickup, zone control.
## Extracted from GameRoot so the shipped loop has a testable interface.
## GameRoot shrinks to pure wiring; tests drive this module directly.

var config: GameConfig
var match_director: MatchDirector
var arena_rules: ArenaRules
var ball_controller: BallController
var skater_controllers: Dictionary = {}  # player_id -> SkaterController
var skater_brains: Dictionary = {}  # player_id -> SkaterBrain


func set_config(cfg: GameConfig) -> void:
	config = cfg


func set_director(director: MatchDirector) -> void:
	match_director = director


func set_arena_rules(rules: ArenaRules) -> void:
	arena_rules = rules


func set_ball_controller(controller: BallController) -> void:
	ball_controller = controller


func set_skater_controllers(controllers: Dictionary) -> void:
	skater_controllers = controllers


func set_skater_brains(brains: Dictionary) -> void:
	skater_brains = brains


func tick(delta: float) -> void:
	## Advance the live match loop by one frame. Only runs during PLAYING/OVERTIME.
	if (
		match_director.phase == MatchEvents.MatchPhase.PLAYING
		or match_director.phase == MatchEvents.MatchPhase.OVERTIME
	):
		_route_ai(delta)
		_check_ball_pickup()
		_check_zone_control(delta)
		_update_momentum_decay(delta)

func _update_momentum_decay(delta: float) -> void:
	## Momentum decays toward zero over time when no events occur.
	## Creates dynamic momentum swings and prevents momentum from staying locked.
	var decay_rate := 0.1  # Momentum decay per second
	for team_id in match_director.momentum:
		var current: float = match_director.momentum[team_id]
		if abs(current) > 0.01:
			match_director.momentum[team_id] = move_toward(current, 0.0, decay_rate * delta)
		else:
			match_director.momentum[team_id] = 0.0


func _route_ai(delta: float) -> void:
	## Update AI for all skaters, then apply target positions to controllers.
	var all_skaters := _get_all_skater_data()
	for player_id in skater_brains:
		var brain: SkaterBrain = skater_brains[player_id]
		var controller: SkaterController = skater_controllers[player_id]
		brain.update_ai(controller.get_data(), ball_controller.get_data(), all_skaters, delta)

	# Apply AI target positions to skater controllers.
	for player_id in skater_brains:
		var brain: SkaterBrain = skater_brains[player_id]
		var controller: SkaterController = skater_controllers[player_id]
		var target_pos := brain.get_target_position()
		var skater_pos: Vector3 = controller.get_data().position
		var direction := target_pos - skater_pos
		if direction.length() > 0.1:
			var dir_norm := direction.normalized()
			controller.input_direction = Vector2(dir_norm.x, dir_norm.z)
		else:
			controller.input_direction = Vector2.ZERO


func _check_ball_pickup() -> void:
	## Nearest skater in range claims the ball (no iteration-order bias).
	if not ball_controller.get_data().is_free():
		return

	var ball_pos := ball_controller.get_data().position
	var nearest_id := -1
	var nearest_dist := INF
	for player_id in skater_controllers:
		var skater: SkaterData = skater_controllers[player_id].get_data()
		var dist := skater.position.distance_to(ball_pos)
		var catch_range := config.catch_radius * skater.get_role_modifier("catch")
		if dist < catch_range and dist < nearest_dist:
			nearest_dist = dist
			nearest_id = player_id
	if nearest_id != -1:
		ball_controller.pickup(nearest_id)
		skater_controllers[nearest_id].get_data().is_carrier = true


func _check_zone_control(delta: float) -> void:
	## Carrier in their scoring zone advances zone progress; otherwise clear it.
	if not ball_controller.get_data().is_carried():
		return

	var carrier_id: int = ball_controller.get_data().carrier_id
	var carrier: SkaterData = skater_controllers[carrier_id].get_data()
	var team_id: int = carrier.team_id
	var zone_center := arena_rules.get_zone_center(team_id)

	if carrier.position.distance_to(zone_center) <= config.zone_radius:
		match_director.update_zone_control(team_id, carrier_id, delta)
	else:
		match_director.clear_zone_control(team_id)


func _get_all_skater_data() -> Dictionary:
	var result := {}
	for player_id in skater_controllers:
		result[player_id] = skater_controllers[player_id].get_data()
	return result
