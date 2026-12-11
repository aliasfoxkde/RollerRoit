class_name PlayerInput
extends Node
## Handles keyboard/mouse input for the player's skater.

var target_skater: SkaterController
var camera: Camera3D

func _ready() -> void:
	set_process_unhandled_input(true)

func set_target(skater: SkaterController, cam: Camera3D) -> void:
	target_skater = skater
	camera = cam

func _unhandled_input(event: InputEvent) -> void:
	if not target_skater:
		return
	
	# Movement (WASD)
	var input_dir = Vector2.ZERO
	if Input.is_key_pressed(KEY_W):
		input_dir.y -= 1
	if Input.is_key_pressed(KEY_S):
		input_dir.y += 1
	if Input.is_key_pressed(KEY_A):
		input_dir.x -= 1
	if Input.is_key_pressed(KEY_D):
		input_dir.x += 1
	
	target_skater.input_direction = input_dir
	
	# Boost (Shift)
	target_skater.is_boosting = Input.is_key_pressed(KEY_SHIFT)
	
	# Power push (Left mouse button)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		target_skater.try_power_push()
	
	# Pass (Space)
	if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed:
		target_skater.try_pass()