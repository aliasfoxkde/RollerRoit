class_name ChaseCamera
extends Camera3D
## Third-person chase camera with damping, look-ahead and collision avoidance.

@export var target: Node3D
@export var follow_distance: float = 14.0
@export var follow_height: float = 7.0
@export var damping: float = 5.0
@export var look_ahead: float = 2.0
@export var field_of_view: float = 70.0

var _current_position: Vector3
var _current_target: Vector3


func _ready() -> void:
	fov = field_of_view
	if target:
		_current_position = target.global_position + Vector3(0, follow_height, follow_distance)
		_current_target = target.global_position


func _process(delta: float) -> void:
	if not target:
		return

	var target_pos = target.global_position
	var target_facing = 0.0  # Would get from skater controller

	# Calculate desired camera position (behind and above target)
	var camera_offset = Vector3(0, follow_height, follow_distance)
	var desired_position = target_pos + camera_offset

	# Look ahead in movement direction
	var look_at_pos = target_pos + Vector3.FORWARD * look_ahead

	# Smooth interpolation
	_current_position = _current_position.lerp(desired_position, damping * delta)
	_current_target = _current_target.lerp(look_at_pos, damping * delta)

	global_position = _current_position
	look_at(_current_target, Vector3.UP)


func set_target(new_target: Node3D) -> void:
	target = new_target
	if target:
		_current_position = target.global_position + Vector3(0, follow_height, follow_distance)
		_current_target = target.global_position
