class_name BallController
extends Node3D
## Ball physics and possession state management.

signal ball_state_changed(new_state: BallData.State)
signal ball_position_updated(position: Vector3)
signal ball_caught(player_id: int)
signal ball_dropped(player_id: int)
signal perfect_pass(player_id: int)

const CARRY_OFFSET := Vector3(0, 0.6, 0)

var data: BallData
var config: GameConfig
var skater_controllers: Dictionary = {}  # player_id -> SkaterController


func _ready() -> void:
	data = BallData.new()
	data.reset_to_center(Vector3.ZERO)


func _physics_process(delta: float) -> void:
	match data.state:
		BallData.State.FREE:
			_process_free_ball(delta)
		BallData.State.CARRIED:
			_process_carried_ball()
		BallData.State.IN_FLIGHT:
			_process_in_flight_ball(delta)
		BallData.State.RESETTING:
			_process_resetting_ball(delta)

	ball_position_updated.emit(data.position)


func _process_free_ball(delta: float) -> void:
	# Apply gravity and friction
	data.velocity.y -= 9.8 * delta
	data.position += data.velocity * delta

	# Ground collision
	if data.position.y <= 0:
		data.position.y = 0
		data.velocity.y = 0
		data.velocity = data.velocity.move_toward(Vector3.ZERO, 5.0 * delta)


func _process_carried_ball() -> void:
	# Ball rides with the carrier at carry height.
	var carrier = skater_controllers.get(data.carrier_id)
	if carrier == null:
		return
	data.position = carrier.global_position + CARRY_OFFSET
	# Fatigued carriers have reduced control: ball wobbles.
	var carrier_data = carrier.get_data()
	if carrier_data.fatigue > 0.5:
		var wobble: float = sin(Time.get_ticks_msec() * 0.02) * carrier_data.fatigue * config.fatigue_ball_wobble
		data.position.x += wobble
		data.position.z += wobble


func _process_in_flight_ball(delta: float) -> void:
	data.pass_timer -= delta

	var target = skater_controllers.get(data.pass_target_id)
	if target == null:
		# Target gone: ball falls free at its current position.
		data.set_free()
		ball_state_changed.emit(data.state)
		return

	# Home toward the catch point so the pass arrives where the target is.
	var to_target = target.global_position + CARRY_OFFSET - data.position
	var step = (config.pass_speed) * delta

	# Add curve to pass based on lateral velocity (spin effect).
	if data.velocity.length() > 0.1:
		var lateral = data.velocity.slide(Vector3(0, 1, 0)).normalized()
		var curve_strength = 0.3  # Tunable curve factor
		to_target += lateral * curve_strength * to_target.length() * delta

	if to_target.length() <= step:
		# Arrived: the catch completes the pass.
		data.set_carried(data.pass_target_id)
		ball_state_changed.emit(data.state)
		ball_caught.emit(data.pass_target_id)

		# Check for perfect pass: target moving toward ball trajectory.
		var target_velocity = target.get_data().velocity
		var ball_direction = to_target.normalized()
		var velocity_dot = target_velocity.dot(ball_direction)
		if velocity_dot > 0.5:  # Target moving toward ball
			perfect_pass.emit(data.pass_target_id)
		return

	data.position += to_target.normalized() * step

	if data.pass_timer <= 0.0:
		# Pass expired (e.g. deflected): ball goes free.
		data.set_free()
		ball_state_changed.emit(data.state)


func _process_resetting_ball(delta: float) -> void:
	data.reset_timer -= delta
	if data.reset_timer <= 0.0:
		data.reset_to_center(Vector3.ZERO)
		ball_state_changed.emit(data.state)


func set_config(cfg: GameConfig) -> void:
	config = cfg


func set_skater_controllers(controllers: Dictionary) -> void:
	skater_controllers = controllers


func pickup(player_id: int) -> void:
	if data.is_free():
		data.set_carried(player_id)
		ball_state_changed.emit(data.state)
		ball_caught.emit(player_id)


func drop(player_id: int) -> void:
	if data.is_carried() and data.carrier_id == player_id:
		data.set_free()
		ball_dropped.emit(player_id)
		ball_state_changed.emit(data.state)


func throw_pass(from_id: int, target_id: int) -> void:
	if not data.is_carried() or data.carrier_id != from_id:
		return
	# Unknown or self targets are ignored: in-flight follow needs a live controller.
	if target_id == from_id or not skater_controllers.has(target_id):
		return
	var passer = skater_controllers.get(from_id)
	var pass_mod = passer.get_data().get_role_modifier("pass") if passer else 1.0
	var accuracy_mod = passer.get_data().get_role_modifier("accuracy") if passer else 1.0
	var travel_time = (config.pass_travel_time) / pass_mod
	# Accuracy modifier affects pass travel time (higher accuracy = faster, more precise pass)
	travel_time /= accuracy_mod
	data.set_in_flight(from_id, target_id, travel_time)
	ball_state_changed.emit(data.state)


func reset_ball() -> void:
	var reset_duration = config.score_reset_delay
	data.set_resetting(reset_duration)
	ball_state_changed.emit(data.state)


func get_data() -> BallData:
	return data


func set_ball_position(pos: Vector3) -> void:
	data.position = pos
