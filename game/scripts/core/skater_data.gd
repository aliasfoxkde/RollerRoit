class_name SkaterData
extends RefCounted
## Skater state and role data.

enum Role { JAMMER, ENFORCER, PLAYMAKER, BLOCKER, FLEX }

const ROLE_NAMES := {
	Role.JAMMER: "Jammer",
	Role.ENFORCER: "Enforcer",
	Role.PLAYMAKER: "Playmaker",
	Role.BLOCKER: "Blocker",
	Role.FLEX: "Flex"
}

## Role trade-offs (docs/roster.md): each role gains its strength and pays a
## cost elsewhere. Multipliers apply to base GameConfig values.
const ROLE_MODIFIERS := {
	Role.JAMMER:
	{
		"accel": 1.2,
		"top_speed": 1.1,
		"turn": 1.15,
		"push_range": 0.9,
		"knockback": 0.85,
		"catch": 1.0,
		"pass": 1.0,
		"boost_efficiency": 1.1,
		"stamina": 0.9,
		"accuracy": 0.9,
	},
	Role.ENFORCER:
	{
		"accel": 0.9,
		"top_speed": 0.95,
		"turn": 0.9,
		"push_range": 1.25,
		"knockback": 1.3,
		"catch": 1.0,
		"pass": 0.9,
		"boost_efficiency": 0.9,
		"stamina": 1.2,
		"accuracy": 0.85,
	},
	Role.PLAYMAKER:
	{
		"accel": 1.0,
		"top_speed": 1.0,
		"turn": 1.0,
		"push_range": 1.0,
		"knockback": 1.0,
		"catch": 1.25,
		"pass": 1.2,
		"boost_efficiency": 1.0,
		"stamina": 1.0,
		"accuracy": 1.3,
	},
	Role.BLOCKER:
	{
		"accel": 0.95,
		"top_speed": 0.9,
		"turn": 1.0,
		"push_range": 1.1,
		"knockback": 1.0,
		"catch": 0.9,
		"pass": 0.9,
		"boost_efficiency": 1.2,
		"stamina": 1.1,
		"accuracy": 0.9,
	},
	Role.FLEX:
	{
		"accel": 1.0,
		"top_speed": 1.0,
		"turn": 1.0,
		"push_range": 1.0,
		"knockback": 1.0,
		"catch": 1.0,
		"pass": 1.0,
		"boost_efficiency": 1.0,
		"stamina": 1.0,
		"accuracy": 1.0,
	},
}

var id: int
var team_id: int
var role: Role
var position: Vector3
var velocity: Vector3
var facing: float
var is_carrier: bool = false
var boost_meter: float = 100.0
var push_cooldown: float = 0.0
var is_stunned: bool = false
var stun_timer: float = 0.0
var fatigue: float = 0.0  # Fatigue level (0.0 to 1.0, affects performance)


func _init(skater_id: int, skater_team: int, skater_role: Role) -> void:
	id = skater_id
	team_id = skater_team
	role = skater_role

func get_fatigue_level() -> float:
	# Returns current fatigue level (0.0 to 1.0).
	return fatigue


func get_role_modifier(key: String) -> float:
	return ROLE_MODIFIERS[role].get(key, 1.0)


func can_push() -> bool:
	return push_cooldown <= 0.0 and not is_stunned


func can_boost() -> bool:
	return boost_meter > 10.0 and not is_stunned


func apply_boost_cost(amount: float) -> void:
	boost_meter = clampf(boost_meter - amount, 0.0, 100.0)


func recharge_boost(amount: float) -> void:
	boost_meter = clampf(boost_meter + amount, 0.0, 100.0)


func start_stun(duration: float) -> void:
	is_stunned = true
	stun_timer = duration


func update_stun(delta: float) -> void:
	if is_stunned:
		stun_timer -= delta
		if stun_timer <= 0.0:
			is_stunned = false
			stun_timer = 0.0

func is_fatigued() -> bool:
	# Returns true if skater is fatigued (>0.5 fatigue).
	return fatigue > 0.5


func reset_for_kickoff(spawn_pos: Vector3) -> void:
	position = spawn_pos
	velocity = Vector3.ZERO
	is_carrier = false
	is_stunned = false
	stun_timer = 0.0
	push_cooldown = 0.0
	boost_meter = 100.0
	# Face the ball at center so kickoff reads as "about to contest".
	var to_center = Vector3.ZERO - spawn_pos
	if to_center.length() > 0.01:
		facing = atan2(to_center.x, to_center.z)
