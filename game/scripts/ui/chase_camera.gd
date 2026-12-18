class_name ChaseCamera
extends Camera3D
## Third-person chase camera with damping, look-ahead and collision avoidance.

@export var target: Node3D
@export var follow_distance: float = 14.0
@export var follow_height: float = 10.0
@export var damping: float = 5.0
@export var look_ahead: float = 8.0
@export var field_of_view: float = 75.0
@export var fov_kick_amount: float = 8.0
@export var shake_intensity: float = 0.15

var config: GameConfig
var _current_position: Vector3
var _current_target: Vector3
var _settings_manager: SettingsManager
var _shake_time: float = 0.0
var _shake_intensity: float = 1.0
var _shake_offset: Vector3 = Vector3.ZERO


func set_config(cfg: GameConfig) -> void:
	config = cfg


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

	# Fatigue effect: camera FOV narrows when fatigued.
	var _fatigue_factor := 1.0 - config.fatigue_penalty * 0.1

	# Smooth interpolation (reduced motion: higher damping = less movement)
	var reduce_motion = _settings_manager and _settings_manager.get_setting("reduce_motion")
	var effective_damping = damping * 2.0 if reduce_motion else damping
	_current_position = _current_position.lerp(desired_position, effective_damping * delta)
	_current_target = _current_target.lerp(look_at_pos, effective_damping * delta)

	# Camera shake on impacts (decays over time; disabled under reduce motion)
	if _shake_time > 0.0:
		_shake_time -= delta
		if reduce_motion:
			_shake_offset = Vector3.ZERO
		else:
			var shake_amount = shake_intensity * _shake_intensity * (_shake_time / 0.3)
			_shake_offset = Vector3(
				randf_range(-shake_amount, shake_amount),
				randf_range(-shake_amount, shake_amount),
				randf_range(-shake_amount, shake_amount)
			)
	else:
		_shake_offset = Vector3.ZERO

	global_position = _current_position + _shake_offset
	look_at(_current_target, Vector3.UP)

	# Dynamic FOV: widen with speed for sense of velocity
	var speed = target.data.velocity.length() if target.data else 0.0
	var target_fov = field_of_view + (speed / 20.0) * fov_kick_amount
	fov = lerp(fov, target_fov, 3.0 * delta)


func trigger_shake(intensity: float = 1.0) -> void:
	var scale := 1.0
	if config:
		scale = config.impact_shake_scale
	_shake_time = 0.3 * intensity * scale
	_shake_intensity = intensity * scale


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
