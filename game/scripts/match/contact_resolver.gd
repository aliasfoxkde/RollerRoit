class_name ContactResolver
extends Node
## Handles push/block contact resolution between skaters.

signal push_landed(attacker_id: int, target_id: int)
signal push_missed(attacker_id: int)
signal carrier_dropped(player_id: int)
signal impact_shake_requested(intensity: float)

var config: GameConfig


func attempt_push(attacker: SkaterData, target: SkaterData) -> bool:
	if not attacker.can_push():
		return false

	var distance = attacker.position.distance_to(target.position)
	var push_range = (
		(config.push_range) * attacker.get_role_modifier("push_range")
	)

	if distance > push_range:
		push_missed.emit(attacker.id)
		return false

	# Successful push: costs boost energy and sets the push cooldown.
	_apply_knockback(target, attacker.position, attacker)
	attacker.apply_boost_cost(config.push_energy_cost)
	attacker.push_cooldown = config.push_cooldown
	push_landed.emit(attacker.id, target.id)
	impact_shake_requested.emit(0.8)
	return true


func _apply_knockback(target: SkaterData, source_position: Vector3, attacker: SkaterData) -> void:
	var knockback_dir = (target.position - source_position).normalized()
	var knockback_force = (
		(config.knockback_force) * attacker.get_role_modifier("knockback")
	)
	# Fatigued attackers have reduced knockback force.
	knockback_force *= 1.0 - attacker.fatigue * config.fatigue_knockback_reduction
	target.velocity += knockback_dir * knockback_force

	# Stun target briefly
	var recovery_duration = config.recovery_duration
	target.start_stun(recovery_duration)

	# Drop ball if carrying
	if target.is_carrier:
		target.is_carrier = false
		carrier_dropped.emit(target.id)


func set_config(cfg: GameConfig) -> void:
	config = cfg
