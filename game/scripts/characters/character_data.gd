class_name CharacterData
extends Resource
## Character definition with role, stats and visual properties.

@export var character_id: int
@export var character_name: String
@export var role: String  # Blocker, Jammer, Enforcer, Playmaker, Flex
@export var team_id: int

# Visual properties
@export var primary_color: Color
@export var secondary_color: Color
@export var accent_color: Color
@export var silhouette_scale: float = 1.0

# Gameplay stats (role-specific)
@export var acceleration_multiplier: float = 1.0
@export var top_speed_multiplier: float = 1.0
@export var push_force_multiplier: float = 1.0
@export var recovery_multiplier: float = 1.0

# Description
@export var description: String
@export var playstyle: String


func _init() -> void:
	pass


func get_role_display_name() -> String:
	match role:
		"Blocker":
			return "Blocker"
		"Jammer":
			return "Jammer"
		"Enforcer":
			return "Enforcer"
		"Playmaker":
			return "Playmaker"
		"Flex":
			return "Flex"
		_:
			return role


func get_stat_summary() -> String:
	return (
		"Acc: %.1f | Speed: %.1f | Push: %.1f | Recovery: %.1f"
		% [
			acceleration_multiplier,
			top_speed_multiplier,
			push_force_multiplier,
			recovery_multiplier
		]
	)
