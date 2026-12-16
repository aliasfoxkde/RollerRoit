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
	if Input.is_action_pressed("move_back"):
		input_dir.y += 1
	if Input.is_action_pressed("move_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("move_right"):
		input_dir.x += 1

	target_skater.input_direction = input_dir

	# Boost using input action (route through controller API so boost_timer is set)
	if Input.is_action_pressed("boost"):
		target_skater.start_boost()
	else:
		target_skater.stop_boost()

	# Power push (Q / left mouse) and quick pass (E / right mouse) via input map actions
	if event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton:
		if Input.is_action_just_pressed("power_push"):
			target_skater.attempt_push()
		if Input.is_action_just_pressed("quick_pass"):
			target_skater.attempt_pass()
