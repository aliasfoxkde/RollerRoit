extends Node
## RR-0603 role balance suite: role trade-offs must be observable through the
## real systems (controller movement, contact resolver, ball pickup/pass).

var config: GameConfig
var contact: ContactResolver
var tests_passed: int = 0
var tests_failed: int = 0


func _ready() -> void:
	print("=== Role Balance Tests ===")

	config = GameConfig.new()
	contact = ContactResolver.new()
	contact.set_config(config)
	add_child(contact)

	_test_modifier_table()
	_test_jammer_faster_than_flex()
	_test_enforcer_push_reach_and_knockback()
	_test_playmaker_faster_pass()
	_test_blocker_tradeoffs()
	_test_flex_is_baseline()

	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)

	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _check(ok: bool, label: String) -> void:
	if ok:
		tests_passed += 1
	else:
		tests_failed += 1
		print("FAIL: %s" % label)


func _make_controller(role: int) -> SkaterController:
	var controller = SkaterController.new()
	controller.skater_id = 0
	controller.team_id = 0
	controller.set_config(config)
	add_child(controller)
	controller.get_data().role = role
	return controller


func _test_modifier_table() -> void:
	print("--- Modifier table ---")
	# Every role must have every key, and Flex must be the neutral baseline.
	for role in SkaterData.ROLE_MODIFIERS:
		var mods: Dictionary = SkaterData.ROLE_MODIFIERS[role]
		for key in ["accel", "top_speed", "turn", "push_range", "knockback", "catch", "pass"]:
			_check(mods.has(key), "role %d has key %s" % [role, key])
	var flex: SkaterData = SkaterData.new(0, 0, SkaterData.Role.FLEX)
	for key in ["accel", "top_speed", "turn", "push_range", "knockback", "catch", "pass"]:
		_check(flex.get_role_modifier(key) == 1.0, "flex %s is neutral" % key)


func _test_jammer_faster_than_flex() -> void:
	print("--- Jammer acceleration ---")
	var jammer = _make_controller(SkaterData.Role.JAMMER)
	var flex = _make_controller(SkaterData.Role.FLEX)
	jammer.input_direction = Vector2.UP
	flex.input_direction = Vector2.UP
	jammer._update_movement(0.1)
	flex._update_movement(0.1)
	_check(
		jammer.get_data().velocity.length() > flex.get_data().velocity.length(),
		"jammer accelerates faster than flex"
	)


func _test_enforcer_push_reach_and_knockback() -> void:
	print("--- Enforcer push ---")
	# Enforcer reaches farther: a target just outside base range is in range.
	var enforcer = SkaterData.new(0, 0, SkaterData.Role.ENFORCER)
	var flex = SkaterData.new(1, 1, SkaterData.Role.FLEX)
	var target = SkaterData.new(2, 1, SkaterData.Role.FLEX)
	var reach = config.push_range * 1.1  # between flex (1.0) and enforcer (1.25)
	enforcer.position = Vector3.ZERO
	target.position = Vector3(reach, 0, 0)
	enforcer.push_cooldown = 0.0
	_check(contact.attempt_push(enforcer, target), "enforcer reaches past base range")

	# Enforcer knockback is stronger than flex knockback.
	var enforcer2 = SkaterData.new(3, 0, SkaterData.Role.ENFORCER)
	var flex2 = SkaterData.new(4, 0, SkaterData.Role.FLEX)
	var target2 = SkaterData.new(5, 1, SkaterData.Role.FLEX)
	enforcer2.position = Vector3.ZERO
	target2.position = Vector3(1, 0, 0)
	enforcer2.push_cooldown = 0.0
	contact.attempt_push(enforcer2, target2)
	var enforcer_knock = target2.velocity.length()

	target2.velocity = Vector3.ZERO
	target2.is_stunned = false
	flex2.position = Vector3.ZERO
	flex2.push_cooldown = 0.0
	contact.attempt_push(flex2, target2)
	var flex_knock = target2.velocity.length()
	_check(enforcer_knock > flex_knock, "enforcer knockback exceeds flex")


func _test_playmaker_faster_pass() -> void:
	print("--- Playmaker pass speed ---")
	# Separate ball per case: a thrown ball is IN_FLIGHT, so drop/pickup
	# on the same ball would no-op and reuse the stale pass_timer.
	var ball_pm = BallController.new()
	ball_pm.set_config(config)
	add_child(ball_pm)
	ball_pm.set_skater_controllers({
		0: _make_controller(SkaterData.Role.PLAYMAKER),
		1: _make_controller(SkaterData.Role.FLEX),
	})
	ball_pm.pickup(0)
	ball_pm.throw_pass(0, 1)
	var playmaker_time = ball_pm.get_data().pass_timer

	var ball_flex = BallController.new()
	ball_flex.set_config(config)
	add_child(ball_flex)
	ball_flex.set_skater_controllers({
		0: _make_controller(SkaterData.Role.FLEX),
		1: _make_controller(SkaterData.Role.PLAYMAKER),
	})
	ball_flex.pickup(0)
	ball_flex.throw_pass(0, 1)
	var flex_time = ball_flex.get_data().pass_timer
	_check(playmaker_time < flex_time, "playmaker pass travels faster")


func _test_blocker_tradeoffs() -> void:
	print("--- Blocker trade-offs ---")
	var blocker = SkaterData.new(0, 0, SkaterData.Role.BLOCKER)
	_check(blocker.get_role_modifier("push_range") > 1.0, "blocker push reach bonus")
	_check(blocker.get_role_modifier("top_speed") < 1.0, "blocker pays with speed")
	_check(blocker.get_role_modifier("catch") < 1.0, "blocker pays with catch")


func _test_flex_is_baseline() -> void:
	print("--- Flex baseline ---")
	var flex = _make_controller(SkaterData.Role.FLEX)
	flex.input_direction = Vector2.UP
	# Align facing with the movement direction: drift then removes zero
	# lateral velocity, isolating acceleration from the drift term.
	flex.get_data().facing = atan2(0.0, -1.0)
	flex._update_movement(0.1)
	var expected = config.acceleration * 0.1
	_check(
		is_equal_approx(flex.get_data().velocity.length(), expected),
		"flex uses unmodified base acceleration"
	)