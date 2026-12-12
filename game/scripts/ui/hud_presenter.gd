class_name HudPresenter
extends CanvasLayer
## Read-only HUD display. Subscribes to match events; never mutates gameplay.

var score_riot_label: Label
var score_blitz_label: Label
var timer_label: Label
var phase_label: Label
var zone_progress_riot: ProgressBar
var zone_progress_blitz: ProgressBar

var match_director: MatchDirector


func _ready() -> void:
	# Create UI nodes programmatically
	_create_ui()


func set_match_director(director: MatchDirector) -> void:
	match_director = director
	_connect_events()


func _create_ui() -> void:
	# Score panel
	var score_panel = Panel.new()
	score_panel.name = "ScorePanel"
	score_panel.offset_left = 20.0
	score_panel.offset_top = 20.0
	score_panel.offset_right = 300.0
	score_panel.offset_bottom = 100.0
	add_child(score_panel)

	score_riot_label = Label.new()
	score_riot_label.name = "RiotScore"
	score_riot_label.offset_left = 20.0
	score_riot_label.offset_top = 10.0
	score_riot_label.offset_right = 120.0
	score_riot_label.offset_bottom = 40.0
	score_riot_label.text = "RIOT: 0"
	score_panel.add_child(score_riot_label)

	score_blitz_label = Label.new()
	score_blitz_label.name = "BlitzScore"
	score_blitz_label.offset_left = 140.0
	score_blitz_label.offset_top = 10.0
	score_blitz_label.offset_right = 240.0
	score_blitz_label.offset_bottom = 40.0
	score_blitz_label.text = "BLITZ: 0"
	score_panel.add_child(score_blitz_label)

	# Timer panel
	var timer_panel = Panel.new()
	timer_panel.name = "TimerPanel"
	timer_panel.offset_left = 320.0
	timer_panel.offset_top = 20.0
	timer_panel.offset_right = 500.0
	timer_panel.offset_bottom = 100.0
	add_child(timer_panel)

	timer_label = Label.new()
	timer_label.name = "TimerLabel"
	timer_label.offset_left = 20.0
	timer_label.offset_top = 10.0
	timer_label.offset_right = 160.0
	timer_label.offset_bottom = 40.0
	timer_label.text = "03:30"
	timer_panel.add_child(timer_label)

	# Phase panel
	var phase_panel = Panel.new()
	phase_panel.name = "PhasePanel"
	phase_panel.offset_left = 520.0
	phase_panel.offset_top = 20.0
	phase_panel.offset_right = 700.0
	phase_panel.offset_bottom = 100.0
	add_child(phase_panel)

	phase_label = Label.new()
	phase_label.name = "PhaseLabel"
	phase_label.offset_left = 20.0
	phase_label.offset_top = 10.0
	phase_label.offset_right = 160.0
	phase_label.offset_bottom = 40.0
	phase_label.text = "KICKOFF"
	phase_panel.add_child(phase_label)

	# Zone panel
	var zone_panel = Panel.new()
	zone_panel.name = "ZonePanel"
	zone_panel.offset_left = 20.0
	zone_panel.offset_top = 120.0
	zone_panel.offset_right = 300.0
	zone_panel.offset_bottom = 200.0
	add_child(zone_panel)

	zone_progress_riot = ProgressBar.new()
	zone_progress_riot.name = "RiotProgress"
	zone_progress_riot.offset_left = 20.0
	zone_progress_riot.offset_top = 10.0
	zone_progress_riot.offset_right = 260.0
	zone_progress_riot.offset_bottom = 30.0
	zone_progress_riot.max_value = 100.0
	zone_panel.add_child(zone_progress_riot)

	zone_progress_blitz = ProgressBar.new()
	zone_progress_blitz.name = "BlitzProgress"
	zone_progress_blitz.offset_left = 20.0
	zone_progress_blitz.offset_top = 40.0
	zone_progress_blitz.offset_right = 260.0
	zone_progress_blitz.offset_bottom = 60.0
	zone_progress_blitz.max_value = 100.0
	zone_panel.add_child(zone_progress_blitz)


func _connect_events() -> void:
	var events = match_director.get_events()
	events.score_changed.connect(_on_score_changed)
	events.match_timer_updated.connect(_on_timer_updated)
	events.match_phase_changed.connect(_on_phase_changed)
	events.zone_control_progress.connect(_on_zone_progress)


func _on_score_changed(team_id: int, new_score: int) -> void:
	if team_id == Team.TeamId.RIOT:
		score_riot_label.text = "RIOT: %d" % new_score
	else:
		score_blitz_label.text = "BLITZ: %d" % new_score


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
