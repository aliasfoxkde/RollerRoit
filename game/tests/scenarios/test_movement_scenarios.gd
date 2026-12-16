extends Node
## RR-0106: scripted movement scenarios with fixed delta.
## Verifies acceleration, carving, braking, boost and boundary behaviour.

const DELTA := 1.0 / 60.0

var harness := AssertionHarness.new()


func _ready() -> void:
	print("=== Movement Scenario Tests ===")

	_test_acceleration()
	_test_deceleration()
	_test_carving()
	_test_boost()
	_test_boundary_clamp()
	_test_top_speed_cap()

	harness.print_summary()

	if harness.should_exit_success():
		get_tree().quit(0)
	else:
		get_tree().quit(1)


func _make_controller() -> SkaterController:
	var controller = SkaterController.new()
	controller.set_config(GameConfig.new())
	add_child(controller)
	return controller


func _step(controller: SkaterController, steps: int) -> void:
	for _i in range(steps):
		controller._physics_process(DELTA)


func _test_acceleration() -> void:
	var controller = _make_controller()
	controller.input_direction = Vector2(0, 1)  # forward (+z)
	_step(controller, 60)

	var velocity = controller.get_data().velocity
	harness.assert_bool("acceleration_forward", velocity.length() > 0.0 and velocity.z > 0.0)
	controller.queue_free()


func _test_deceleration() -> void:
	var controller = _make_controller()
	controller.input_direction = Vector2(0, 1)
	_step(controller, 60)  # 1 second of acceleration
	var speed_before = controller.get_data().velocity.length()

	controller.input_direction = Vector2.ZERO
	_step(controller, 60)  # 1 second of deceleration
	var speed_after = controller.get_data().velocity.length()

	harness.assert_bool("deceleration_no_input", speed_after < speed_before)
	controller.queue_free()


func _test_carving() -> void:
	var controller = _make_controller()
	controller.input_direction = Vector2(0, 1)
	_step(controller, 60)  # build speed forward
	var facing_before = controller.get_data().facing

	controller.input_direction = Vector2(1, 0)  # turn right (+x)
	_step(controller, 30)
	var facing_after = controller.get_data().facing

	# Facing should rotate toward +x (atan2(1, 0) = PI/2).
	harness.assert_bool("carving_turn", abs(facing_after) > abs(facing_before))
	controller.queue_free()


func _test_boost() -> void:
	var controller = _make_controller()
	controller.input_direction = Vector2(0, 1)
	_step(controller, 60)  # build speed
	var speed_normal = controller.get_data().velocity.length()

	controller.start_boost()
	_step(controller, 30)  # 0.5s of boost
	var speed_boosted = controller.get_data().velocity.length()

	harness.assert_bool("boost_increases_speed", speed_boosted > speed_normal)
	controller.queue_free()


func _test_boundary_clamp() -> void:
	var controller = _make_controller()
	var config = controller.config
	# Place skater near the +x wall and drive into it.
	controller.set_skater_position(Vector3(config.arena_half_width - 0.5, 0, 0))
	controller.input_direction = Vector2(1, 0)
	_step(controller, 120)

	var pos = controller.get_data().position
	harness.assert_bool("boundary_clamp_x", pos.x <= config.arena_half_width + 0.01)
	controller.queue_free()


func _test_top_speed_cap() -> void:
	var controller = _make_controller()
	controller.input_direction = Vector2(0, 1)
	_step(controller, 300)  # 5 seconds — well past top speed

	var speed = controller.get_data().velocity.length()
	var top_speed = controller.config.top_speed
	harness.assert_bool("top_speed_cap", speed <= top_speed + 0.01)
	controller.queue_free()


