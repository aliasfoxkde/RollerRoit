class_name SkaterController
extends Node3D
## Locomotion and action controller for a skater.
## Arcade skating physics with momentum, carving, drift, boost.

signal movement_updated(position: Vector3, velocity: Vector3, facing: float)
signal push_requested(skater_id: int, direction: Vector3)
signal pass_requested(skater_id: int)
signal perfect_boost(skater_id: int)

@export var skater_id: int = 0
@export var team_id: int = 0

var data: SkaterData
var config: GameConfig
var input_direction: Vector2 = Vector2.ZERO
var is_boosting: bool = false
var boost_timer: float = 0.0
var push_timer: float = 0.0


func _ready() -> void:
	data = SkaterData.new(skater_id, team_id, SkaterData.Role.FLEX)

func get_streak_count() -> int:
	# Returns the current scoring streak count for this skater's team.
	# This is a placeholder that returns 0; actual streak tracking would be
	# implemented in the match director and queried here.
	return 0


func _physics_process(delta: float) -> void:
	if data.is_stunned:
		data.update_stun(delta)
		return

	_update_boost(delta)
	_update_movement(delta)
	_update_cooldowns(delta)

	# Sync node transform with data position
	global_position = data.position
	rotation.y = data.facing

	movement_updated.emit(data.position, data.velocity, data.facing)


func _update_boost(delta: float) -> void:
	if is_boosting and data.can_boost():
		data.apply_boost_cost(config.boost_recharge_rate * delta)
		boost_timer -= delta
		if boost_timer <= 0.0:
			is_boosting = false
	else:
		# Recharge boost when not boosting (role modifier affects recharge rate).
		var recharge_rate = config.boost_recharge_rate * data.get_role_modifier("boost_efficiency")
		data.recharge_boost(recharge_rate * delta)


func _update_movement(delta: float) -> void:
	var accel = (config.acceleration) * data.get_role_modifier("accel")
	var top_speed = (config.top_speed) * data.get_role_modifier("top_speed")
	var turn_resp = (config.turn_response) * data.get_role_modifier("turn")
	var stamina = data.get_role_modifier("stamina")
	var fatigue_factor = 1.0 - data.fatigue * config.fatigue_penalty  # Fatigue reduces performance
	# Fatigued skaters have reduced acceleration.
	accel *= fatigue_factor

	if is_boosting:
		top_speed *= config.boost_multiplier

	# Apply input direction
	var move_dir = Vector3(input_direction.x, 0, input_direction.y).normalized()

	if move_dir.length() > 0.1:
		# Accelerate in input direction
		data.velocity += move_dir * accel * delta

		# Update facing toward movement direction
		var target_facing = atan2(move_dir.x, move_dir.z)
		data.facing = lerp_angle(data.facing, target_facing, turn_resp)
	else:
		# Decelerate when no input
		data.velocity = data.velocity.move_toward(Vector3.ZERO, accel * delta)

	# Active braking: input against current velocity gets brake_force scaling.
	if move_dir.length() > 0.1 and data.velocity.length() > 0.1:
		if move_dir.dot(data.velocity.normalized()) < -0.3:
			var brake: float = accel * (config.brake_force)
			data.velocity = data.velocity.move_toward(Vector3.ZERO, brake * delta)

	# Apply drift
	var drift_factor = config.drift
	var lateral_vel = data.velocity.slide(
		Vector3(sin(data.facing), 0, cos(data.facing)).normalized()
	)
	data.velocity -= lateral_vel * drift_factor * delta

	# Clamp to top speed (stamina and fatigue modifiers affect top speed)
	if data.velocity.length() > top_speed * stamina * fatigue_factor:
		data.velocity = data.velocity.normalized() * top_speed * stamina * fatigue_factor

	# Update position
	data.position += data.velocity * delta

	# Arena bounds from config (walls clamp position; velocity keeps direction).
	var half_w = config.arena_half_width
	var half_l = config.arena_half_length
	data.position.x = clampf(data.position.x, -half_w, half_w)
	data.position.z = clampf(data.position.z, -half_l, half_l)


func _update_cooldowns(delta: float) -> void:
	if data.push_cooldown > 0.0:
		data.push_cooldown -= delta


func start_boost() -> void:
	if data.can_boost():
		is_boosting = true
		boost_timer = config.boost_duration

		# Check for perfect boost: high energy level.
		if data.boost_energy > 0.8:
			perfect_boost.emit(skater_id)


func stop_boost() -> void:
	is_boosting = false


func attempt_push() -> bool:
	if data.can_push():
		data.push_cooldown = config.push_cooldown
		push_requested.emit(skater_id, Vector3.FORWARD)
		return true
	return false


func attempt_pass() -> bool:
	if data.is_carrier:
		pass_requested.emit(skater_id)
		return true
	return false


func set_config(cfg: GameConfig) -> void:
	config = cfg


func get_data() -> SkaterData:
	return data


func set_skater_position(pos: Vector3) -> void:
	data.position = pos


func set_velocity(vel: Vector3) -> void:
	data.velocity = vel
