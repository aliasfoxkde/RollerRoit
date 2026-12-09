class_name GameConfig
extends Resource
## Centralized tunable parameters for Roller Riot.
## All gameplay values are defined here and validated on load.

@export_group("Match")
@export_range(1, 20) var target_score: int = 5
@export_range(60, 600) var match_duration_seconds: float = 210.0
@export_range(30, 120) var overtime_duration_seconds: float = 60.0
@export_range(1.0, 10.0) var kickoff_countdown: float = 3.0

@export_group("Scoring")
@export_range(1.0, 10.0) var zone_hold_duration: float = 3.0
@export_range(1.0, 5.0) var score_reset_delay: float = 2.0

@export_group("Movement")
@export_range(1.0, 50.0) var acceleration: float = 25.0
@export_range(1.0, 30.0) var top_speed: float = 14.0
@export_range(0.1, 1.0) var turn_response: float = 0.4
@export_range(0.0, 1.0) var drift: float = 0.3
@export_range(0.1, 1.0) var brake_force: float = 0.6
@export_range(1.0, 3.0) var boost_multiplier: float = 1.8
@export_range(0.5, 5.0) var boost_duration: float = 2.0
@export_range(0.0, 100.0) var boost_recharge_rate: float = 15.0

@export_group("Contact")
@export_range(0.5, 5.0) var push_range: float = 2.0
@export_range(0.1, 3.0) var push_cooldown: float = 1.0
@export_range(1.0, 20.0) var knockback_force: float = 8.0
@export_range(0.1, 2.0) var recovery_duration: float = 0.5
@export_range(1.0, 20.0) var push_energy_cost: float = 20.0

@export_group("Ball")
@export_range(5.0, 50.0) var pass_speed: float = 20.0
@export_range(0.5, 5.0) var catch_radius: float = 1.5
@export_range(0.1, 2.0) var pass_travel_time: float = 0.8

@export_group("AI")
@export_range(0.0, 1.0) var ai_reaction_delay: float = 0.2
@export_range(0.0, 1.0) var ai_prediction_accuracy: float = 0.7

@export_group("Arena")
@export var arena_half_width: float = 30.0
@export var arena_half_length: float = 45.0
@export var zone_radius: float = 8.0
@export var zone_center_offset: float = 30.0

func _init() -> void:
	validate()

func validate() -> bool:
	if target_score < 1:
		push_error("target_score must be >= 1")
		return false
	if match_duration_seconds < 60:
		push_error("match_duration_seconds must be >= 60")
		return false
	if zone_hold_duration < 1:
		push_error("zone_hold_duration must be >= 1")
		return false
	if top_speed <= 0:
		push_error("top_speed must be > 0")
		return false
	return true
