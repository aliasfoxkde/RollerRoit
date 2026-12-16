extends Node
## RR-0604 abuse/edge-case suite: malformed inputs and hostile states must not
## crash or corrupt match state.

var config: GameConfig
var director: MatchDirector
var rules: ArenaRules
var ball: BallController
var contact: ContactResolver
var tests_passed: int = 0
var tests_failed: int = 0


func _ready() -> void:
	print("=== Abuse Case Tests ===")

	config = GameConfig.new()
	director = MatchDirector.new()
	director.config = config
	add_child(director)

	rules = ArenaRules.new()
	rules.set_config(config)
	add_child(rules)

	ball = BallController.new()
	ball.set_config(config)
	add_child(ball)
	director.get_events().match_phase_changed.connect(_on_phase_changed)

	contact = ContactResolver.new()
	contact.set_config(config)
	add_child(contact)

	_test_push_out_of_range()
	_test_push_cooldown_and_stun()
	_test_stunned_carrier_drops()
	_test_bounds_and_clamp()
	_test_zone_tracking_signals()
	_test_zone_control_reset()
	_test_score_phase_gates()
	_test_pass_unknown_target()
	_test_match_finish_and_restart()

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


func _test_push_out_of_range() -> void:
	print("--- Push out of range ---")
	var attacker: SkaterData = director.skaters[0]
	var target: SkaterData = director.skaters[5]
	target.position = Vector3(0, 0, 0)
	attacker.position = Vector3(100, 0, 100)
	attacker.push_cooldown = 0.0
	attacker.is_stunned = false
	var missed: Array = []
	contact.push_missed.connect(func(_id: int) -> void: missed.append(1))
	_check(not contact.attempt_push(attacker, target), "far push rejected")
	_check(not missed.is_empty(), "far push emits push_missed")


func _test_push_cooldown_and_stun() -> void:
	print("--- Push cooldown and stun ---")
	var attacker: SkaterData = director.skaters[1]
	var target: SkaterData = director.skaters[6]
	attacker.position = Vector3(0, 0, 0)
	target.position = Vector3(1, 0, 0)
	attacker.push_cooldown = 0.0
	attacker.is_stunned = false
	target.is_stunned = false
	_check(contact.attempt_push(attacker, target), "close push lands")
	_check(target.is_stunned and target.stun_timer > 0.0, "target stunned")
	_check(attacker.push_cooldown > 0.0, "attacker on cooldown")
	_check(not contact.attempt_push(attacker, target), "cooldown blocks second push")
	attacker.is_stunned = true
	_check(not attacker.can_push(), "stunned skater cannot push")
	attacker.is_stunned = false


func _test_stunned_carrier_drops() -> void:
	print("--- Stunned carrier drops ball ---")
	var carrier: SkaterData = director.skaters[2]
	carrier.is_carrier = true
	carrier.is_stunned = false
	carrier.position = Vector3(0, 0, 0)
	var pusher: SkaterData = director.skaters[7]
	pusher.position = Vector3(1, 0, 0)
	pusher.push_cooldown = 0.0
	pusher.is_stunned = false
	var dropped: Array = []
	contact.carrier_dropped.connect(func(_id: int) -> void: dropped.append(1))
	contact.attempt_push(pusher, carrier)
	_check(not dropped.is_empty(), "carrier_dropped emitted")
	_check(not carrier.is_carrier, "carrier flag cleared")


func _test_bounds_and_clamp() -> void:
	print("--- Bounds and clamp ---")
	var outside := Vector3(0, 0, config.arena_half_length + 50.0)
	_check(rules.is_out_of_bounds(outside), "far position out of bounds")
	var clamped := rules.clamp_to_arena(outside)
	_check(not rules.is_out_of_bounds(clamped), "clamped position inside arena")
	_check(rules.is_out_of_bounds(Vector3.ZERO) == false, "center in bounds")


func _test_zone_tracking_signals() -> void:
	print("--- Zone tracking signals ---")
	var entered: Array = []
	var exited: Array = []
	rules.skater_entered_zone.connect(
		func(_t: int, _p: int) -> void: entered.append(1)
	)
	rules.skater_exited_zone.connect(
		func(_t: int, _p: int) -> void: exited.append(1)
	)
	var riot_center = rules.get_zone_center(Team.TeamId.RIOT)
	rules.update_zone_tracking(20, Team.TeamId.RIOT, riot_center)
	_check(not entered.is_empty(), "entering zone emits signal")
	rules.update_zone_tracking(20, Team.TeamId.RIOT, Vector3.ZERO)
	_check(not exited.is_empty(), "leaving zone emits signal")


func _test_zone_control_reset() -> void:
	print("--- Zone control reset ---")
	director.phase = MatchEvents.MatchPhase.PLAYING
	director.update_zone_control(Team.TeamId.RIOT, 0, 0.5)
	_check(director.zone_progress[Team.TeamId.RIOT] > 0.0, "progress accumulates")
	director.clear_zone_control(Team.TeamId.RIOT)
	_check(
		director.zone_progress[Team.TeamId.RIOT] == 0.0
		and director.zone_controller[Team.TeamId.RIOT] == -1,
		"clear resets progress and controller"
	)


func _test_score_phase_gates() -> void:
	print("--- Score phase gates ---")
	director.phase = MatchEvents.MatchPhase.KICKOFF
	var before: int = director.get_team_score(Team.TeamId.RIOT)
	director.award_score(Team.TeamId.RIOT)
	_check(
		director.get_team_score(Team.TeamId.RIOT) == before,
		"award ignored outside playing phase"
	)
	director.phase = MatchEvents.MatchPhase.PLAYING
	director.award_score(Team.TeamId.RIOT)
	_check(
		director.get_team_score(Team.TeamId.RIOT) == before + 1,
		"award counts during play"
	)
	_check(
		director.phase == MatchEvents.MatchPhase.SCORE_PAUSE,
		"score moves to pause phase"
	)


func _test_pass_unknown_target() -> void:
	print("--- Pass to unknown target ---")
	ball.set_skater_controllers({0: null, 1: null})
	ball.get_data().set_carried(0)
	ball.throw_pass(0, 99)
	_check(
		ball.get_data().is_carried() and ball.get_data().carrier_id == 0,
		"unknown target ignored, ball stays carried"
	)
	ball.throw_pass(0, 0)
	_check(
		ball.get_data().is_carried() and ball.get_data().carrier_id == 0,
		"self pass ignored"
	)
	ball.get_data().set_free()


func _test_match_finish_and_restart() -> void:
	print("--- Match finish and restart ---")
	director.phase = MatchEvents.MatchPhase.PLAYING
	for _i in range(config.target_score):
		director.award_score(Team.TeamId.BLITZ)
		if director.phase == MatchEvents.MatchPhase.SCORE_PAUSE:
			director.phase = MatchEvents.MatchPhase.PLAYING
	_check(
		director.phase == MatchEvents.MatchPhase.FINISHED,
		"target score finishes match"
	)
	director._reset_for_kickoff()
	_check(
		director.phase == MatchEvents.MatchPhase.KICKOFF
		and ball.data.position == Vector3.ZERO
		and director.zone_progress[Team.TeamId.BLITZ] == 0.0,
		"restart resets phase, ball and zone progress (scores persist)"
	)


func _on_phase_changed(new_phase: int) -> void:
	if new_phase == MatchEvents.MatchPhase.KICKOFF:
		ball.reset_ball()
