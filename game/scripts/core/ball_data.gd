class_name BallData
extends RefCounted
## Ball state and physics data.

enum State { FREE, CARRIED, IN_FLIGHT, RESETTING }

var state: State = State.FREE
var position: Vector3
var velocity: Vector3
var carrier_id: int = -1
var pass_from_id: int = -1
var pass_target_id: int = -1
var pass_timer: float = 0.0
var reset_timer: float = 0.0


func is_free() -> bool:
	return state == State.FREE


func is_carried() -> bool:
	return state == State.CARRIED


func is_in_flight() -> bool:
	return state == State.IN_FLIGHT


func set_free() -> void:
	state = State.FREE
	carrier_id = -1
	pass_from_id = -1
	pass_target_id = -1
	pass_timer = 0.0


func set_carried(player_id: int) -> void:
	state = State.CARRIED
	carrier_id = player_id
	pass_from_id = -1
	pass_target_id = -1


func set_in_flight(from_id: int, target_id: int, travel_time: float) -> void:
	state = State.IN_FLIGHT
	carrier_id = -1
	pass_from_id = from_id
	pass_target_id = target_id
	pass_timer = travel_time


func set_resetting(duration: float) -> void:
	state = State.RESETTING
	carrier_id = -1
	pass_from_id = -1
	pass_target_id = -1
	reset_timer = duration


func reset_to_center(center: Vector3) -> void:
	position = center
	velocity = Vector3.ZERO
	set_free()


func pickup(player_id: int) -> void:
	if is_free():
		set_carried(player_id)


func drop(player_id: int) -> void:
	if is_carried() and carrier_id == player_id:
		set_free()

func get_carrier_fatigue(carrier_fatigue: float) -> float:
	# Returns fatigue-adjusted ball control factor (1.0 = full control).
	return 1.0 - carrier_fatigue * 0.3

func get_fatigue_ball_intensity(fatigue: float) -> float:
	# Returns fatigue ball intensity (0.0 to 1.0).
	return clamp(fatigue, 0.0, 1.0)
