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

@export_group("Visual Effects")
@export_range(0.0, 1.0) var speed_line_threshold: float = 0.8  # Speed ratio for speed lines
@export_range(0.0, 1.0) var ball_trail_threshold: float = 0.6  # Speed ratio for ball trail
@export_range(0.1, 2.0) var impact_shake_scale: float = 1.0  # Camera shake intensity multiplier
@export_range(0.0, 2.0) var combo_display_duration: float = 5.0  # Seconds to show combo counter

@export_group("Gameplay Tuning")
@export_range(0.0, 1.0) var streak_bonus_multiplier: float = 0.2  # Momentum bonus per streak level
@export_range(0.0, 1.0) var zone_momentum_bonus: float = 0.1  # Momentum bonus for zone control
@export_range(0.0, 1.0) var perfect_pass_threshold: float = 0.5  # Velocity dot product for perfect pass
@export_range(0.0, 1.0) var perfect_boost_threshold: float = 0.8  # Boost energy for perfect boost
@export_range(0.0, 1.0) var comeback_bonus_multiplier: float = 0.1  # Momentum bonus per deficit point
@export_range(0.0, 0.1) var fatigue_gain_rate: float = 0.01  # Fatigue gained per second while moving
@export_range(0.0, 0.1) var fatigue_recovery_rate: float = 0.02  # Fatigue lost per second while resting
@export_range(0.0, 1.0) var fatigue_threshold: float = 0.7  # Fatigue level where AI rests
@export_range(0.0, 0.5) var fatigue_penalty: float = 0.3  # Performance reduction at full fatigue
@export_range(0.0, 0.5) var fatigue_ball_wobble: float = 0.1  # Ball wobble amplitude when carrier fatigued
@export_range(0.0, 0.5) var fatigue_knockback_reduction: float = 0.3  # Knockback force reduction when attacker fatigued
@export_range(0.0, 0.5) var fatigue_zone_penalty: float = 0.2  # Zone effectiveness reduction when fatigued
@export_range(0.0, 1.0) var fatigue_reaction_penalty: float = 0.5  # Reaction speed reduction when fatigued
@export_range(0.0, 1.0) var fatigue_ui_opacity: float = 0.8  # Fatigue UI opacity
@export_range(0.0, 1.0) var fatigue_ui_pulse_speed: float = 2.0  # Fatigue UI pulse speed


func _init() -> void:
	validate()


func validate() -> bool:
	var ok := true
	# Match
	if not _check_range("target_score", target_score, 1, 20):
		ok = false
	if not _check_range("match_duration_seconds", match_duration_seconds, 60, 600):
		ok = false
	if not _check_range("overtime_duration_seconds", overtime_duration_seconds, 30, 120):
		ok = false
	if not _check_range("kickoff_countdown", kickoff_countdown, 1.0, 10.0):
		ok = false
	# Scoring
	if not _check_range("zone_hold_duration", zone_hold_duration, 1.0, 10.0):
		ok = false
	if not _check_range("score_reset_delay", score_reset_delay, 1.0, 5.0):
		ok = false
	# Movement
	if not _check_range("acceleration", acceleration, 1.0, 50.0):
		ok = false
	if not _check_range("top_speed", top_speed, 1.0, 30.0):
		ok = false
	if not _check_range("turn_response", turn_response, 0.1, 1.0):
		ok = false
	if not _check_range("drift", drift, 0.0, 1.0):
		ok = false
	if not _check_range("brake_force", brake_force, 0.1, 1.0):
		ok = false
	if not _check_range("boost_multiplier", boost_multiplier, 1.0, 3.0):
		ok = false
	if not _check_range("boost_duration", boost_duration, 0.5, 5.0):
		ok = false
	if not _check_range("boost_recharge_rate", boost_recharge_rate, 0.0, 100.0):
		ok = false
	# Contact
	if not _check_range("push_range", push_range, 0.5, 5.0):
		ok = false
	if not _check_range("push_cooldown", push_cooldown, 0.1, 3.0):
		ok = false
	if not _check_range("knockback_force", knockback_force, 1.0, 20.0):
		ok = false
	if not _check_range("recovery_duration", recovery_duration, 0.1, 2.0):
		ok = false
	if not _check_range("push_energy_cost", push_energy_cost, 1.0, 20.0):
		ok = false
	# Ball
	if not _check_range("pass_speed", pass_speed, 5.0, 50.0):
		ok = false
	if not _check_range("catch_radius", catch_radius, 0.5, 5.0):
		ok = false
	if not _check_range("pass_travel_time", pass_travel_time, 0.1, 2.0):
		ok = false
	# AI
	if not _check_range("ai_reaction_delay", ai_reaction_delay, 0.0, 1.0):
		ok = false
	if not _check_range("ai_prediction_accuracy", ai_prediction_accuracy, 0.0, 1.0):
		ok = false
	# Fatigue
	if not _check_range("fatigue_gain_rate", fatigue_gain_rate, 0.0, 0.1):
		ok = false
	if not _check_range("fatigue_recovery_rate", fatigue_recovery_rate, 0.0, 0.1):
		ok = false
	if not _check_range("fatigue_threshold", fatigue_threshold, 0.0, 1.0):
		ok = false
	if not _check_range("fatigue_penalty", fatigue_penalty, 0.0, 0.5):
		ok = false
	# Arena dimensions must be positive
	if not _check_positive("arena_half_width", arena_half_width):
		ok = false
	if not _check_positive("arena_half_length", arena_half_length):
		ok = false
	if not _check_positive("zone_radius", zone_radius):
		ok = false
	# Cross-field: scoring zones must sit inside the arena and clear of center
	if zone_center_offset - zone_radius < 0:
		push_error(
			(
				"zone_center_offset (%s) must be >= zone_radius (%s): zones overlap center"
				% [zone_center_offset, zone_radius]
			)
		)
		ok = false
	if zone_center_offset + zone_radius > arena_half_length:
		push_error(
			(
				"scoring zones (offset %s + radius %s) must fit within arena_half_length (%s)"
				% [zone_center_offset, zone_radius, arena_half_length]
			)
		)
		ok = false
	# Visual Effects
	if not _check_range("speed_line_threshold", speed_line_threshold, 0.0, 1.0):
		ok = false
	if not _check_range("ball_trail_threshold", ball_trail_threshold, 0.0, 1.0):
		ok = false
	if not _check_range("impact_shake_scale", impact_shake_scale, 0.1, 2.0):
		ok = false
	if not _check_range("combo_display_duration", combo_display_duration, 0.0, 10.0):
		ok = false
	return ok


func _check_range(field: String, value: float, lo: float, hi: float) -> bool:
	if value < lo or value > hi:
		push_error("%s must be in [%s, %s], got %s" % [field, lo, hi, value])
		return false
	return true


func _check_positive(field: String, value: float) -> bool:
	if value <= 0:
		push_error("%s must be > 0, got %s" % [field, value])
		return false
	return true
