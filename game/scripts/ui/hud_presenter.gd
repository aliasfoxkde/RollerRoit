class_name HudPresenter
extends CanvasLayer
## Read-only HUD display. Subscribes to match events; never mutates gameplay.

@onready var score_riot_label: Label = $ScorePanel/RiotScore
@onready var score_blitz_label: Label = $ScorePanel/BlitzScore
@onready var timer_label: Label = $TimerPanel/TimerLabel
@onready var phase_label: Label = $PhasePanel/PhaseLabel
@onready var zone_progress_riot: ProgressBar = $ZonePanel/RiotProgress
@onready var zone_progress_blitz: ProgressBar = $ZonePanel/BlitzProgress

var match_director: MatchDirector

func _ready() -> void:
	if match_director:
		_connect_events()

func _connect_events() -> void:
	var events = match_director.get_events()
	events.score_changed.connect(_on_score_changed)
	events.match_timer_updated.connect(_on_timer_updated)
	events.match_phase_changed.connect(_on_phase_changed)
	events.zone_control_progress.connect(_on_zone_progress)

func _on_score_changed(team_id: int, new_score: int) -> void:
	if team_id == Team.TeamId.RIOT:
		score_riot_label.text = str(new_score)
	else:
		score_blitz_label.text = str(new_score)

func _on_timer_updated(remaining: float) -> void:
	var minutes = int(remaining) / 60
	var seconds = int(remaining) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

func _on_phase_changed(new_phase: MatchEvents.MatchPhase) -> void:
	match new_phase:
		MatchEvents.MatchPhase.KICKOFF:
			phase_label.text = "KICKOFF"
		MatchEvents.MatchPhase.PLAYING:
			phase_label.text = "PLAY"
		MatchEvents.MatchPhase.SCORE_PAUSE:
			phase_label.text = "SCORE!"
		MatchEvents.MatchPhase.OVERTIME:
			phase_label.text = "OVERTIME"
		MatchEvents.MatchPhase.FINISHED:
			phase_label.text = "GAME OVER"

func _on_zone_progress(team_id: int, progress: float) -> void:
	if team_id == Team.TeamId.RIOT:
		zone_progress_riot.value = progress * 100.0
	else:
		zone_progress_blitz.value = progress * 100.0

func set_match_director(director: MatchDirector) -> void:
	match_director = director
	_connect_events()
