class_name HudPresenter
extends CanvasLayer
## Read-only HUD display. Subscribes to match events; never mutates gameplay.
## Layout is anchor-based so it adapts to any resolution (no hardcoded pixels).
## Theme uses the art-bible palette: Riot Pink, Blitz Lime, Ink, Chalk.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const ASPHALT := Color("#25262D")

var score_riot_label: Label
var score_blitz_label: Label
var timer_label: Label
var phase_label: Label
var zone_progress_riot: ProgressBar
var zone_progress_blitz: ProgressBar
var zone_label_riot: Label
var zone_label_blitz: Label
var banner_label: Label

var match_director: MatchDirector
var _events_connected := false


func _ready() -> void:
	_create_ui()
	if match_director:
		_connect_events()


func set_match_director(director: MatchDirector) -> void:
	match_director = director
	if is_inside_tree():
		_connect_events()


# --- theme helpers ---------------------------------------------------------

func _panel_style(bg: Color, border: Color, border_width := 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_width)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 14.0
	sb.content_margin_right = 14.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	return sb


func _make_panel(anchors: Array, offsets: Array, bg: Color, border: Color) -> Panel:
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", _panel_style(bg, border))
	_apply_anchors(p, anchors, offsets)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


func _apply_anchors(c: Control, anchors: Array, offsets: Array) -> void:
	c.anchor_left = anchors[0]
	c.anchor_top = anchors[1]
	c.anchor_right = anchors[2]
	c.anchor_bottom = anchors[3]
	c.offset_left = offsets[0]
	c.offset_top = offsets[1]
	c.offset_right = offsets[2]
	c.offset_bottom = offsets[3]


func _make_label(text: String, color: Color, font_size: int, outline := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_color_override("font_color", color)
	l.add_theme_font_size_override("font_size", font_size)
	if outline:
		l.add_theme_color_override("font_outline_color", INK)
		l.add_theme_constant_override("outline_size", 4)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l


# --- UI construction --------------------------------------------------------

func _create_ui() -> void:
	# Phase (top-left)
	var phase_panel := _make_panel([0.0, 0.0, 0.0, 0.0], [16.0, 16.0, 230.0, 74.0],
		Color(INK.r, INK.g, INK.b, 0.75), Color(CHALK.r, CHALK.g, CHALK.b, 0.25))
	phase_panel.name = "PhasePanel"
	add_child(phase_panel)
	phase_label = _make_label("KICKOFF", CHALK, 26)
	phase_label.name = "PhaseLabel"
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_anchors(phase_label, [0.0, 0.0, 1.0, 1.0], [14.0, 6.0, -14.0, -6.0])
	phase_panel.add_child(phase_label)

	# Score (top-center)
	var score_panel := _make_panel([0.5, 0.0, 0.5, 0.0], [-190.0, 16.0, 190.0, 78.0],
		Color(INK.r, INK.g, INK.b, 0.8), Color(CHALK.r, CHALK.g, CHALK.b, 0.3))
	score_panel.name = "ScorePanel"
	add_child(score_panel)
	var score_box := HBoxContainer.new()
	score_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_anchors(score_box, [0.0, 0.0, 1.0, 1.0], [10.0, 4.0, -10.0, -4.0])
	score_box.alignment = BoxContainer.ALIGNMENT_CENTER
	score_box.add_theme_constant_override("separation", 10)
	score_panel.add_child(score_box)

	var riot_name := _make_label("RIOT", RIOT_PINK, 24)
	riot_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	score_box.add_child(riot_name)
	score_riot_label = _make_label("0", RIOT_PINK, 40)
	score_riot_label.name = "RiotScore"
	score_box.add_child(score_riot_label)
	var dash := _make_label("–", CHALK, 32, false)
	score_box.add_child(dash)
	score_blitz_label = _make_label("0", BLITZ_LIME, 40)
	score_blitz_label.name = "BlitzScore"
	score_box.add_child(score_blitz_label)
	var blitz_name := _make_label("BLITZ", BLITZ_LIME, 24)
	blitz_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	score_box.add_child(blitz_name)

	# Timer (top-right)
	var timer_panel := _make_panel([1.0, 0.0, 1.0, 0.0], [-206.0, 16.0, -16.0, 74.0],
		Color(INK.r, INK.g, INK.b, 0.75), Color(CHALK.r, CHALK.g, CHALK.b, 0.25))
	timer_panel.name = "TimerPanel"
	add_child(timer_panel)
	timer_label = _make_label("03:30", CHALK, 34)
	timer_label.name = "TimerLabel"
	_apply_anchors(timer_label, [0.0, 0.0, 1.0, 1.0], [10.0, 4.0, -10.0, -4.0])
	timer_panel.add_child(timer_label)

	# Zone control (bottom-center)
	var zone_panel := _make_panel([0.5, 1.0, 0.5, 1.0], [-240.0, -132.0, 240.0, -16.0],
		Color(INK.r, INK.g, INK.b, 0.7), Color(CHALK.r, CHALK.g, CHALK.b, 0.2))
	zone_panel.name = "ZonePanel"
	add_child(zone_panel)
	var zone_box := VBoxContainer.new()
	zone_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_anchors(zone_box, [0.0, 0.0, 1.0, 1.0], [14.0, 8.0, -14.0, -8.0])
	zone_box.add_theme_constant_override("separation", 6)
	zone_panel.add_child(zone_box)

	zone_label_riot = _make_label("RIOT ZONE HOLD", RIOT_PINK, 16, false)
	zone_label_riot.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	zone_box.add_child(zone_label_riot)
	zone_progress_riot = _make_progress(RIOT_PINK, RIOT_DEEP)
	zone_progress_riot.name = "RiotProgress"
	zone_box.add_child(zone_progress_riot)

	zone_label_blitz = _make_label("BLITZ ZONE HOLD", BLITZ_LIME, 16, false)
	zone_label_blitz.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	zone_box.add_child(zone_label_blitz)
	zone_progress_blitz = _make_progress(BLITZ_LIME, BLITZ_DEEP)
	zone_progress_blitz.name = "BlitzProgress"
	zone_box.add_child(zone_progress_blitz)

	# Center banner (score / overtime / game-over announcements)
	banner_label = _make_label("", CHALK, 56)
	banner_label.name = "BannerLabel"
	_apply_anchors(banner_label, [0.0, 0.4, 1.0, 0.6], [0.0, 0.0, 0.0, 0.0])
	banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner_label)


func _make_progress(fill: Color, deep: Color) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(452, 18)
	pb.max_value = 100.0
	pb.show_percentage = false
	pb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(ASPHALT.r, ASPHALT.g, ASPHALT.b, 0.9)
	bg.border_color = Color(fill.r, fill.g, fill.b, 0.4)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("background", bg)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill
	fg.set_corner_radius_all(4)
	pb.add_theme_stylebox_override("fill", fg)
	return pb


# --- event wiring (idempotent) ---------------------------------------------

func _connect_events() -> void:
	if _events_connected or not match_director:
		return
	var events := match_director.get_events()
	if not events.score_changed.is_connected(_on_score_changed):
		events.score_changed.connect(_on_score_changed)
	if not events.match_timer_updated.is_connected(_on_timer_updated):
		events.match_timer_updated.connect(_on_timer_updated)
	if not events.match_phase_changed.is_connected(_on_phase_changed):
		events.match_phase_changed.connect(_on_phase_changed)
	if not events.zone_control_progress.is_connected(_on_zone_progress):
		events.zone_control_progress.connect(_on_zone_progress)
	_events_connected = true


func _on_score_changed(team_id: int, new_score: int) -> void:
	if team_id == Team.TeamId.RIOT:
		score_riot_label.text = str(new_score)
	else:
		score_blitz_label.text = str(new_score)


func _on_timer_updated(remaining: float) -> void:
	var minutes := int(remaining) / 60
	var seconds := int(remaining) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]


func _on_phase_changed(new_phase: MatchEvents.MatchPhase) -> void:
	match new_phase:
		MatchEvents.MatchPhase.KICKOFF:
			phase_label.text = "KICKOFF"
			_set_banner("")
		MatchEvents.MatchPhase.PLAYING:
			phase_label.text = "PLAY"
			_set_banner("")
		MatchEvents.MatchPhase.SCORE_PAUSE:
			phase_label.text = "SCORE!"
			phase_label.add_theme_color_override("font_color", CHALK)
			_set_banner("SCORE!")
		MatchEvents.MatchPhase.OVERTIME:
			phase_label.text = "OVERTIME"
			phase_label.add_theme_color_override("font_color", Color("#36D9F2"))
			_set_banner("OVERTIME")
		MatchEvents.MatchPhase.FINISHED:
			phase_label.text = "GAME OVER"
			_set_banner("GAME OVER")


func _set_banner(text: String) -> void:
	if banner_label:
		banner_label.text = text
		banner_label.visible = text != ""


func _on_zone_progress(team_id: int, progress: float) -> void:
	if team_id == Team.TeamId.RIOT:
		zone_progress_riot.value = progress * 100.0
	else:
		zone_progress_blitz.value = progress * 100.0