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


func _init(skater_id: int, skater_team: int, skater_role: Role) -> void:
	id = skater_id
	team_id = skater_team
	role = skater_role


func get_role_name() -> String:
	return ROLE_NAMES[role]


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
