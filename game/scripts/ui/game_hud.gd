class_name GameHUD
extends CanvasLayer
## In-game HUD displaying score, timer, zone progress and phase info.

var match_director: MatchDirector
var score_riot_label: Label
var score_blitz_label: Label
var timer_label: Label
var phase_label: Label
var riot_progress_bar: ProgressBar
var blitz_progress_bar: ProgressBar

func _ready() -> void:
	_build_hud()
	_connect_events()

func _build_hud() -> void:
	# Score panel (top center)
	var score_panel = PanelContainer.new()
	score_panel.position = Vector2(860, 20)
	score_panel.custom_minimum_size = Vector2(200, 60)
	add_child(score_panel)
	
	var score_hbox = HBoxContainer.new()
	score_panel.add_child(score_hbox)
	
	score_riot_label = Label.new()
	score_riot_label.text = "0"
	score_riot_label.add_theme_color_override("font_color", Color("#FF2E91"))
	score_riot_label.add_theme_font_size_override("font_size", 32)
	score_hbox.add_child(score_riot_label)
	
	var vs_label = Label.new()
	vs_label.text = " - "
	vs_label.add_theme_font_size_override("font_size", 32)
	score_hbox.add_child(vs_label)
	
	score_blitz_label = Label.new()
	score_blitz_label.text = "0"
	score_blitz_label.add_theme_color_override("font_color", Color("#B7F52B"))
	score_blitz_label.add_theme_font_size_override("font_size", 32)
	score_hbox.add_child(score_blitz_label)
	
	# Timer (top right)
	timer_label = Label.new()
	timer_label.position = Vector2(1700, 20)
	timer_label.add_theme_font_size_override("font_size", 28)
	timer_label.text = "03:30"
	add_child(timer_label)
	
	# Phase label (top left)
	phase_label = Label.new()
	phase_label.position = Vector2(20, 20)
	phase_label.add_theme_font_size_override("font_size", 24)
	phase_label.text = "KICKOFF"
	add_child(phase_label)
	
	# Zone progress bars (bottom)
	var progress_panel = PanelContainer.new()
	progress_panel.position = Vector2(760, 980)
	progress_panel.custom_minimum_size = Vector2(400, 60)
	add_child(progress_panel)
	
	var progress_vbox = VBoxContainer.new()
	progress_panel.add_child(progress_vbox)
	
	var riot_label = Label.new()
	riot_label.text = "Riot Zone"
	riot_label.add_theme_color_override("font_color", Color("#FF2E91"))
	progress_vbox.add_child(riot_label)
	
	riot_progress_bar = ProgressBar.new()
	riot_progress_bar.custom_minimum_size = Vector2(400, 20)
	riot_progress_bar.max_value = 1.0
	riot_progress_bar.show_percentage = false
	progress_vbox.add_child(riot_progress_bar)
	
	var blitz_label = Label.new()
	blitz_label.text = "Blitz Zone"
	blitz_label.add_theme_color_override("font_color", Color("#B7F52B"))
	progress_vbox.add_child(blitz_label)
	
	blitz_progress_bar = ProgressBar.new()
	blitz_progress_bar.custom_minimum_size = Vector2(400, 20)
	blitz_progress_bar.max_value = 1.0
	blitz_progress_bar.show_percentage = false
	progress_vbox.add_child(blitz_progress_bar)

func _connect_events() -> void:
	if match_director:
		var events = match_director.get_events()
		events.score_changed.connect(_on_score_changed)
		events.match_timer_updated.connect(_on_timer_updated)
		events.match_phase_changed.connect(_on_phase_changed)
		events.zone_control_progress.connect(_on_zone_progress)

func set_match_director(director: MatchDirector) -> void:
	match_director = director
	_connect_events()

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
		riot_progress_bar.value = progress
	else:
		blitz_progress_bar.value = progress
