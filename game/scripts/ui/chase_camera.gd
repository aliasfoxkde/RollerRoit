class_name ChaseCamera
extends Camera3D
## Third-person chase camera with damping, look-ahead and collision avoidance.

@export var target: Node3D
@export var follow_distance: float = 14.0
@export var follow_height: float = 10.0
@export var damping: float = 5.0
@export var look_ahead: float = 8.0
@export var field_of_view: float = 75.0

var _current_position: Vector3
var _current_target: Vector3
var _settings_manager: SettingsManager


func set_settings_manager(manager: SettingsManager) -> void:
	_settings_manager = manager


func _ready() -> void:
	fov = field_of_view
	if target:
		_current_position = _desired_position()
		_current_target = target.global_position


func _process(delta: float) -> void:
	if not target:
		return

	var desired_position = _desired_position()
	var forward = _forward()
	var look_at_pos = target.global_position + forward * look_ahead

	# Smooth interpolation (reduced motion: higher damping = less movement)
	var reduce_motion = _settings_manager and _settings_manager.get_setting("reduce_motion")
	var effective_damping = damping * 2.0 if reduce_motion else damping
	_current_position = _current_position.lerp(desired_position, effective_damping * delta)
	_current_target = _current_target.lerp(look_at_pos, effective_damping * delta)

	global_position = _current_position
	look_at(_current_target, Vector3.UP)


## Skater forward direction from its facing (rotation.y), matching the
## controller's atan2(move.x, move.z) convention: forward = (sin f, 0, cos f).
func _forward() -> Vector3:
	var facing := target.rotation.y if target else 0.0
	return Vector3(sin(facing), 0.0, cos(facing))


## Camera position behind and above the target, along its facing.
func _desired_position() -> Vector3:
	if not target:
		return global_position
	return target.global_position - _forward() * follow_distance + Vector3(0, follow_height, 0)


func set_target(new_target: Node3D) -> void:
	target = new_target
	if target:
		_current_position = _desired_position()
		_current_target = target.global_position
		# Apply immediately so the camera is positioned before the first frame.
		global_position = _current_position
		look_at(_current_target, Vector3.UP)
