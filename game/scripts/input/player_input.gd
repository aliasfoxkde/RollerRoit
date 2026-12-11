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
	
	# Movement using input actions
	var input_dir = Vector2.ZERO
	if Input.is_action_pressed("move_forward"):
		input_dir.y -= 1
	if Input.is_action_pressed("move_backward"):
		input_dir.y += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1

	target_skater.input_direction = input_dir

	# Boost using input action
	target_skater.is_boosting = Input.is_action_pressed("boost")
	
	# Power push (Left mouse button)
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		target_skater.attempt_push()

	# Pass (Space)
	if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed:
		target_skater.attempt_pass()