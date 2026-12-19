class_name SkaterBrain
extends Node
## AI decision-making for a single skater.
## Explicit states: Recover, FindBall, Carry, Pass, SupportCarrier, AttackZone,
## DefendZone, MarkOpponent, Intercept, Screen, RecoverFromHit.

signal ai_decision_made(player_id: int, new_state: AIState, target_pos: Vector3)
signal pass_requested(player_id: int, target_id: int)
signal push_requested(player_id: int, target_id: int)

enum AIState {
	RECOVER,
	FIND_BALL,
	CARRY,
	PASS,
	SUPPORT_CARRIER,
	ATTACK_ZONE,
	DEFEND_ZONE,
	MARK_OPPONENT,
	INTERCEPT,
	SCREEN,
	RECOVER_FROM_HIT
}

var skater_id: int
var team_id: int
var state: AIState = AIState.FIND_BALL
var state_timer: float = 0.0
var reaction_delay: float = 0.0
var target_position: Vector3 = Vector3.ZERO
var target_player_id: int = -1

var config: GameConfig
var rng: RandomNumberGenerator

# Personality traits (0.0 to 1.0) for varied AI behavior.
var aggression: float = 0.5  # Likelihood to push/attack
var supportiveness: float = 0.5  # Likelihood to support carrier
var risk_tolerance: float = 0.5  # Willingness to take risky paths
var clutch: float = 0.5  # Performance in high-pressure situations
var leadership: float = 0.5  # Likelihood to organize teammates


func _ready() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = skater_id * 1000 + 777


func set_config(cfg: GameConfig) -> void:
	config = cfg
	reaction_delay = cfg.ai_reaction_delay if cfg else 0.2
	# rng may be accessed before _ready (set_config runs pre-add_child), so
	# ensure it exists here rather than relying on _ready having run.
	if rng == null:
		rng = RandomNumberGenerator.new()
	# Assign personality based on skater ID (deterministic variety).
	rng.seed = skater_id * 1000 + 777
	aggression = rng.randf_range(0.3, 0.8)
	supportiveness = rng.randf_range(0.3, 0.8)
	risk_tolerance = rng.randf_range(0.3, 0.8)
	clutch = rng.randf_range(0.3, 0.8)


func update_ai(skater: SkaterData, ball: BallData, all_skaters: Dictionary, delta: float) -> void:
	if skater.is_stunned:
		_set_state(AIState.RECOVER_FROM_HIT)
		return

	# Fatigued skaters rest instead of chasing (unless carrying the ball).
	if skater.fatigue > config.fatigue_threshold and not skater.is_carrier:
		_set_state(AIState.RECOVER)
		return

	# Fatigued skaters have reduced reaction speed.
	if skater.fatigue > 0.5:
		reaction_delay = config.ai_reaction_delay * (1.0 + skater.fatigue * config.fatigue_reaction_penalty)
	else:
		reaction_delay = config.ai_reaction_delay

	state_timer -= delta

	# State machine
	match state:
		AIState.RECOVER:
			_process_recover(skater, ball, all_skaters)
		AIState.FIND_BALL:
			_process_find_ball(skater, ball, all_skaters)
		AIState.CARRY:
			_process_carry(skater, ball, all_skaters)
		AIState.PASS:
			_process_pass(skater, ball, all_skaters)
		AIState.SUPPORT_CARRIER:
			_process_support_carrier(skater, ball, all_skaters)
		AIState.ATTACK_ZONE:
			_process_attack_zone(skater, ball, all_skaters)
		AIState.DEFEND_ZONE:
			_process_defend_zone(skater, ball, all_skaters)
		AIState.MARK_OPPONENT:
			_process_mark_opponent(skater, ball, all_skaters)
		AIState.INTERCEPT:
			_process_intercept(skater, ball, all_skaters)
		AIState.SCREEN:
			_process_screen(skater, ball, all_skaters)
		AIState.RECOVER_FROM_HIT:
			_process_recover_from_hit(skater, ball, all_skaters)


func _set_state(new_state: AIState) -> void:
	if state != new_state:
		state = new_state
		state_timer = reaction_delay
		ai_decision_made.emit(skater_id, new_state, target_position)


func _process_recover(skater: SkaterData, _ball: BallData, _all_skaters: Dictionary) -> void:
	# Move to safe position, recharge
	target_position = skater.position  # Stay put for now
	if state_timer <= 0.0:
		_set_state(AIState.FIND_BALL)


func _process_find_ball(skater: SkaterData, ball: BallData, all_skaters: Dictionary) -> void:
	if ball.is_free():
		# Prioritize ball acquisition - move directly toward ball
		target_position = ball.position
	elif ball.is_carried():
		var carrier_id = ball.carrier_id
		if carrier_id == skater.id:
			_set_state(AIState.CARRY)
		elif _is_teammate(carrier_id, all_skaters):
			# Support teammate with ball
			_set_state(AIState.SUPPORT_CARRIER)
		else:
			# Opponent has the ball: the nearest teammate is the primary
			# challenger; the rest guard their own zone.
			var carrier = all_skaters.get(carrier_id)
			if carrier == null:
				_set_state(AIState.FIND_BALL)
				return
			var dist_to_carrier = skater.position.distance_to(carrier.position)
			var closer_teammates := 0
			for other_id in all_skaters:
				var other = all_skaters[other_id]
				if (
					other.team_id == team_id
					and other_id != skater.id
					and other.position.distance_to(carrier.position) < dist_to_carrier
				):
					closer_teammates += 1
			if closer_teammates < 1:
				target_player_id = carrier_id
				_set_state(AIState.MARK_OPPONENT)
			else:
				_set_state(AIState.DEFEND_ZONE)
	elif ball.is_in_flight():
		# Try to intercept pass
		target_position = ball.position
		_set_state(AIState.INTERCEPT)


func _process_carry(skater: SkaterData, _ball: BallData, all_skaters: Dictionary) -> void:
	# Move toward enemy zone (Riot scores in positive Z, Blitz scores in negative Z)
	if config:
		var enemy_zone_center = (
			Vector3(0, 0, config.zone_center_offset)
			if team_id == Team.TeamId.RIOT
			else Vector3(0, 0, -config.zone_center_offset)
		)
		target_position = enemy_zone_center

	# Check if should pass (supportiveness trait influences pass frequency).
	var nearest_teammate = _find_nearest_teammate(skater.id, all_skaters)
	var pass_chance := 0.2 + supportiveness * 0.3  # 20-50% based on personality
	if nearest_teammate != -1 and rng.randf() < pass_chance:
		_set_state(AIState.PASS)
		target_player_id = nearest_teammate


func _process_pass(_skater: SkaterData, _ball: BallData, _all_skaters: Dictionary) -> void:
	# Request the pass once; the match root routes it to the ball controller.
	if target_player_id != -1:
		pass_requested.emit(skater_id, target_player_id)
		target_player_id = -1

	if state_timer <= 0.0:
		_set_state(AIState.CARRY)


func _process_support_carrier(_skater: SkaterData, ball: BallData, all_skaters: Dictionary) -> void:
	# Move to support position near carrier
	var carrier_id = ball.carrier_id
	var carrier = all_skaters.get(carrier_id)
	if carrier:
		var support_offset = Vector3(5, 0, 0)  # Simplified
		target_position = carrier.position + support_offset
	else:
		_set_state(AIState.FIND_BALL)


func _process_attack_zone(_skater: SkaterData, _ball: BallData, _all_skaters: Dictionary) -> void:
	# Move toward zone center
	if config:
		var zone_center = (
			Vector3(0, 0, config.zone_center_offset)
			if team_id == Team.TeamId.RIOT
			else Vector3(0, 0, -config.zone_center_offset)
		)
		target_position = zone_center


func _process_defend_zone(_skater: SkaterData, _ball: BallData, _all_skaters: Dictionary) -> void:
	# Guard own scoring zone (Riot +Z, Blitz -Z) against the enemy carrier.
	if config:
		var zone_center = (
			Vector3(0, 0, config.zone_center_offset)
			if team_id == Team.TeamId.RIOT
			else Vector3(0, 0, -config.zone_center_offset)
		)
		target_position = zone_center


func _process_mark_opponent(skater: SkaterData, ball: BallData, all_skaters: Dictionary) -> void:
	if not ball.is_carried():
		_set_state(AIState.FIND_BALL)
		return
	if target_player_id == -1:
		_set_state(AIState.FIND_BALL)
		return
	var target = all_skaters.get(target_player_id)
	if not target:
		_set_state(AIState.FIND_BALL)
		return
	target_position = target.position
	# Push the carrier when in range (aggression trait influences push frequency).
	var push_range = config.push_range
	if skater.position.distance_to(target.position) <= push_range and skater.can_push():
		# Aggressive AI pushes more often; passive AI waits.
		if rng.randf() < aggression:
			push_requested.emit(skater_id, target_player_id)


func _process_intercept(skater: SkaterData, ball: BallData, _all_skaters: Dictionary) -> void:
	if ball.is_in_flight():
		# Lead the ball along its velocity; accuracy scales the lead so an
		# imperfect predictor aims short of the true intercept point.
		var accuracy: float = config.ai_prediction_accuracy
		var speed := ball.velocity.length()
		if speed > 0.01:
			var lead_time := skater.position.distance_to(ball.position) / speed
			target_position = ball.position + ball.velocity * lead_time * accuracy
		else:
			target_position = ball.position
	else:
		_set_state(AIState.FIND_BALL)


func _process_screen(skater: SkaterData, _ball: BallData, _all_skaters: Dictionary) -> void:
	# Position between carrier and target
	# Simplified: move to midpoint
	target_position = skater.position  # Stay put for now
	if state_timer <= 0.0:
		_set_state(AIState.SUPPORT_CARRIER)


func _process_recover_from_hit(
	skater: SkaterData, _ball: BallData, _all_skaters: Dictionary
) -> void:
	if not skater.is_stunned:
		_set_state(AIState.RECOVER)


func _is_teammate(player_id: int, all_skaters: Dictionary) -> bool:
	var skater = all_skaters.get(player_id)
	return skater and skater.team_id == team_id


func _find_nearest_teammate(player_id: int, all_skaters: Dictionary) -> int:
	var skater = all_skaters.get(player_id)
	if not skater:
		return -1

	var nearest_id = -1
	var nearest_dist = INF

	for other_id in all_skaters:
		var other = all_skaters[other_id]
		if other.team_id != team_id or other_id == player_id:
			continue

		var dist = skater.position.distance_to(other.position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest_id = other_id

	return nearest_id


func get_state() -> AIState:
	return state


func get_target_position() -> Vector3:
	return target_position
