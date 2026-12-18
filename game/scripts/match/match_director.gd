class_name MatchDirector
extends Node
## Core match simulation: phases, clock, scoring, restart.
## Fixed-step deterministic simulation. Publishes events; never mutates UI.

signal events_ready

const ROLE_LINEUP := [
	SkaterData.Role.JAMMER,
	SkaterData.Role.ENFORCER,
	SkaterData.Role.PLAYMAKER,
	SkaterData.Role.BLOCKER,
	SkaterData.Role.FLEX
]

var config: GameConfig
var phase: MatchEvents.MatchPhase = MatchEvents.MatchPhase.KICKOFF
var match_timer: float = 0.0
var kickoff_timer: float = 0.0
var score_pause_timer: float = 0.0
var is_overtime: bool = false
var rng: RandomNumberGenerator

var teams: Dictionary = {}  # Team.TeamId -> Team
var skaters: Dictionary = {}  # int -> SkaterData
var zone_progress: Dictionary = {}  # team_id -> float (0..1)
var zone_controller: Dictionary = {}  # team_id -> int (player_id or -1)

# Momentum system: tracks team momentum from recent events.
var momentum: Dictionary = {}  # team_id -> float (-1.0 to 1.0)
var momentum_decay: float = 0.3  # Momentum decays over time

# Scoring streak tracking.
var _streak: Dictionary = {}  # team_id -> consecutive score count

var _events: MatchEvents


func _ready() -> void:
	_events = MatchEvents.new()
	rng = RandomNumberGenerator.new()
	rng.seed = 12345
	kickoff_timer = config.kickoff_countdown
	match_timer = config.match_duration_seconds
	momentum[Team.TeamId.RIOT] = 0.0
	momentum[Team.TeamId.BLITZ] = 0.0
	_setup_teams()
	_setup_zone_tracking()


func _physics_process(delta: float) -> void:
	# Decay momentum over time.
	for team_id in momentum:
		momentum[team_id] = move_toward(momentum[team_id], 0.0, momentum_decay * delta)

	match phase:
		MatchEvents.MatchPhase.KICKOFF:
			_process_kickoff(delta)
		MatchEvents.MatchPhase.PLAYING:
			_process_playing(delta)
		MatchEvents.MatchPhase.SCORE_PAUSE:
			_process_score_pause(delta)
		MatchEvents.MatchPhase.OVERTIME:
			_process_overtime(delta)
		MatchEvents.MatchPhase.FINISHED:
			pass


func _setup_teams() -> void:
	var riot = Team.new(Team.TeamId.RIOT)
	var blitz = Team.new(Team.TeamId.BLITZ)
	teams[Team.TeamId.RIOT] = riot
	teams[Team.TeamId.BLITZ] = blitz

	# Create 5 skaters per team
	var roles = ROLE_LINEUP

	for i in range(5):
		var riot_skater = SkaterData.new(i, Team.TeamId.RIOT, roles[i])
		var blitz_skater = SkaterData.new(i + 5, Team.TeamId.BLITZ, roles[i])
		skaters[i] = riot_skater
		skaters[i + 5] = blitz_skater
		riot.add_player(i)
		blitz.add_player(i + 5)


func _setup_zone_tracking() -> void:
	zone_progress[Team.TeamId.RIOT] = 0.0
	zone_progress[Team.TeamId.BLITZ] = 0.0
	zone_controller[Team.TeamId.RIOT] = -1
	zone_controller[Team.TeamId.BLITZ] = -1


func _process_kickoff(delta: float) -> void:
	kickoff_timer -= delta
	_events.match_timer_updated.emit(match_timer)
	if kickoff_timer <= 0.0:
		_start_playing()


func _start_playing() -> void:
	phase = MatchEvents.MatchPhase.PLAYING
	# Timer is initialized in _ready and reset only by overtime; kickoffs
	# must not restart the match clock.
	_events.match_phase_changed.emit(phase)
	_position_skaters_for_kickoff()


func _position_skaters_for_kickoff() -> void:
	if not config:
		return

	for i in range(5):
		var riot_skater = skaters[i]
		var blitz_skater = skaters[i + 5]

		riot_skater.reset_for_kickoff(ArenaRules.spawn_position(config, Team.TeamId.RIOT, i))
		blitz_skater.reset_for_kickoff(ArenaRules.spawn_position(config, Team.TeamId.BLITZ, i))


func _process_playing(delta: float) -> void:
	match_timer -= delta
	_events.match_timer_updated.emit(match_timer)

	if match_timer <= 0.0:
		_check_match_end()


func _check_match_end() -> void:
	var riot_score = teams[Team.TeamId.RIOT].score
	var blitz_score = teams[Team.TeamId.BLITZ].score

	if riot_score == blitz_score:
		_start_overtime()
	else:
		_finish_match()


func _start_overtime() -> void:
	is_overtime = true
	phase = MatchEvents.MatchPhase.OVERTIME
	match_timer = config.overtime_duration_seconds
	_events.match_phase_changed.emit(phase)


func _process_overtime(delta: float) -> void:
	match_timer -= delta
	_events.match_timer_updated.emit(match_timer)

	if match_timer <= 0.0:
		# Sudden death: first score wins, or draw
		_finish_match()


func _finish_match() -> void:
	phase = MatchEvents.MatchPhase.FINISHED
	_events.match_phase_changed.emit(phase)


func _process_score_pause(delta: float) -> void:
	score_pause_timer -= delta
	if score_pause_timer <= 0.0:
		_reset_for_kickoff()


func _reset_for_kickoff() -> void:
	phase = MatchEvents.MatchPhase.KICKOFF
	kickoff_timer = config.kickoff_countdown
	_position_skaters_for_kickoff()
	_reset_zone_progress()
	_events.match_phase_changed.emit(phase)


func _reset_zone_progress() -> void:
	for team_id in zone_progress:
		zone_progress[team_id] = 0.0
		zone_controller[team_id] = -1
		_events.zone_control_lost.emit(team_id)


func award_score(team_id: int) -> void:
	if phase != MatchEvents.MatchPhase.PLAYING and phase != MatchEvents.MatchPhase.OVERTIME:
		return

	var team: Team = teams[team_id]
	team.increment_score()
	_events.score_changed.emit(team_id, team.score)

	# Track scoring streak.
	if not _streak.has(team_id):
		_streak[team_id] = 0
	_streak[team_id] += 1

	# Reset opponent's streak.
	var other_team := Team.TeamId.BLITZ if team_id == Team.TeamId.RIOT else Team.TeamId.RIOT
	_streak[other_team] = 0

	# Scoring shifts momentum toward the scoring team.
	# Streak bonus: extra momentum for consecutive scores.
	var streak_bonus := 0.0
	if _streak[team_id] >= 2:
		streak_bonus = 0.2 * min(_streak[team_id] - 1, 3.0)  # Cap at 3x streak
		_events.streak_bonus.emit(team_id, _streak[team_id])

	# Comeback bonus: extra momentum for trailing team.
	var comeback_bonus: float = 0.0
	var score_diff: int = abs(team.score - teams[other_team].score)
	if score_diff >= 2:
		comeback_bonus = 0.1 * min(score_diff - 1, 3.0)  # Cap at 3x deficit

	# Fatigue bonus: extra momentum for team with fresher skaters.
	var fatigue_bonus: float = 0.0
	var team_fatigue: float = 0.0
	var team_skater_count: int = 0
	for skater_id in skaters:
		var skater = skaters[skater_id]
		if skater.team_id == team_id:
			team_fatigue += skater.fatigue
			team_skater_count += 1
	if team_skater_count > 0:
		team_fatigue /= team_skater_count
		# Fresh team (low fatigue) gets bonus; tired team gets less.
		fatigue_bonus = 0.1 * (1.0 - team_fatigue)

	momentum[team_id] = clamp(momentum[team_id] + 0.5 + streak_bonus + comeback_bonus + fatigue_bonus, -1.0, 1.0)
	momentum[other_team] = clamp(momentum[other_team] - 0.3, -1.0, 1.0)

	# Fatigue recovery: reduce fatigue for all skaters on scoring team.
	for skater_id in skaters:
		var skater = skaters[skater_id]
		if skater.team_id == team_id:
			skater.fatigue = max(0.0, skater.fatigue - 0.1)

	# Sudden death: first overtime score ends the match.
	if phase == MatchEvents.MatchPhase.OVERTIME:
		_finish_match()
		return

	# Check for win
	if team.score >= config.target_score:
		_finish_match()
		return

	# Score pause then reset
	phase = MatchEvents.MatchPhase.SCORE_PAUSE
	score_pause_timer = config.score_reset_delay
	_events.match_phase_changed.emit(phase)

func get_fatigue_match_intensity(fatigue: float) -> float:
	# Returns fatigue match intensity (0.0 to 1.0).
	return clamp(fatigue, 0.0, 1.0)


func update_zone_control(team_id: int, player_id: int, delta: float) -> void:
	if phase != MatchEvents.MatchPhase.PLAYING and phase != MatchEvents.MatchPhase.OVERTIME:
		return

	var current_controller = zone_controller[team_id]

	if current_controller == -1:
		# Zone control started
		zone_controller[team_id] = player_id
		zone_progress[team_id] = 0.0
		_events.zone_control_started.emit(team_id, player_id)
	elif current_controller != player_id:
		# Different player took control, reset progress
		zone_controller[team_id] = player_id
		zone_progress[team_id] = 0.0
		_events.zone_control_started.emit(team_id, player_id)

	# Update progress
	zone_progress[team_id] += delta / config.zone_hold_duration

	# Zone control momentum bonus: reward sustained control.
	if zone_progress[team_id] >= 0.5 and zone_progress[team_id] < 0.5 + delta / config.zone_hold_duration:
		# Crossed 50% threshold: small momentum boost.
		momentum[team_id] = clamp(momentum[team_id] + 0.1, -1.0, 1.0)
	# Zone control shifts momentum toward the controlling team.
	momentum[team_id] = clamp(momentum[team_id] + 0.1 * delta, -1.0, 1.0)

	_events.zone_control_progress.emit(team_id, zone_progress[team_id])

	# Check for score
	if zone_progress[team_id] >= 1.0:
		award_score(team_id)
		zone_progress[team_id] = 0.0
		zone_controller[team_id] = -1


func clear_zone_control(team_id: int) -> void:
	if zone_controller[team_id] != -1:
		zone_controller[team_id] = -1
		zone_progress[team_id] = 0.0
		_events.zone_control_lost.emit(team_id)


func get_events() -> MatchEvents:
	return _events


func get_momentum(team_id: int) -> float:
	return momentum.get(team_id, 0.0)


func get_team_score(team_id: int) -> int:
	return teams[team_id].score


func get_match_timer() -> float:
	return match_timer


func get_phase() -> MatchEvents.MatchPhase:
	return phase


func start_match() -> void:
	## Public wrapper for tests to skip kickoff countdown.
	_start_playing()
