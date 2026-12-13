class_name HudPresenter
extends CanvasLayer
## Read-only HUD matching the art reference: unified top scoreboard
## (Riot | timer + FIRST TO 5 | Blitz), bottom-left speed bar, bottom-right
## ability icons + circular boost gauge + leaderboard, center banner.
## Subscribes to match events; never mutates gameplay. Anchor-based layout.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const ASPHALT := Color("#25262D")
const ELECTRIC_CYAN := Color("#36D9F2")

# Required by tests/test_harness.gd (must stay non-null after _create_ui).
var score_riot_label: Label
var score_blitz_label: Label
var timer_label: Label
var phase_label: Label
var zone_progress_riot: ProgressBar
var zone_progress_blitz: ProgressBar
var zone_label_riot: Label
var zone_label_blitz: Label
var banner_label: Label
var minimap: Minimap
var character_name_label: Label
var character_role_label: Label
# Telemetry / reference-matching extras.
var speed_label: Label
var speed_bar: ProgressBar
var boost_gauge: BoostGauge
var boost_pct_label: Label
var leaderboard_riot: Label
var leaderboard_blitz: Label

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


func _make_progress(fill: Color, height := 18.0) -> ProgressBar:
	var pb := ProgressBar.new()
	pb.custom_minimum_size = Vector2(0, height)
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


# Small colored rounded box with a glyph, used for the ability-icon row.
func _make_icon_box(glyph: String, bg: Color, size := 40.0) -> Panel:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = Color(CHALK.r, CHALK.g, CHALK.b, 0.35)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(8)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(size, size)
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var glyph_label := _make_label(glyph, CHALK, int(size * 0.5), false)
	_apply_anchors(glyph_label, [0.0, 0.0, 1.0, 1.0], [0.0, 0.0, 0.0, 0.0])
	p.add_child(glyph_label)
	return p


# --- UI construction --------------------------------------------------------

func _create_ui() -> void:
	_create_scoreboard()
	_create_zone_bars()
	_create_phase()
	_create_speed_panel()
	_create_bottom_right()
	_create_minimap()
	_create_character_card()
	_create_banner()


# Unified top-center scoreboard: [Riot score] [timer + FIRST TO 5] [Blitz score].
func _create_scoreboard() -> void:
	var panel := _make_panel([0.5, 0.0, 0.5, 0.0], [-230.0, 12.0, 230.0, 98.0],
		Color(INK.r, INK.g, INK.b, 0.82), Color(CHALK.r, CHALK.g, CHALK.b, 0.3))
	panel.name = "ScorePanel"
	add_child(panel)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_anchors(row, [0.0, 0.0, 1.0, 1.0], [8.0, 6.0, -8.0, -6.0])
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	panel.add_child(row)

	# Riot score box (pink).
	var riot_box := _make_panel([0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 96.0, 0.0],
		RIOT_PINK, RIOT_DEEP)
	riot_box.custom_minimum_size = Vector2(96, 74)
	riot_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(riot_box)
	score_riot_label = _make_label("0", INK, 44)
	score_riot_label.name = "RiotScore"
	_apply_anchors(score_riot_label, [0.0, 0.0, 1.0, 1.0], [0.0, 0.0, 0.0, 0.0])
	riot_box.add_child(score_riot_label)

	# Center: timer + target score.
	var center := VBoxContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 0)
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(center)
	timer_label = _make_label("03:30", CHALK, 40)
	timer_label.name = "TimerLabel"
	center.add_child(timer_label)
	var target := _make_label("FIRST TO 5", CHALK, 14, false)
	target.add_theme_color_override("font_color", Color(CHALK.r, CHALK.g, CHALK.b, 0.7))
	center.add_child(target)

	# Blitz score box (lime).
	var blitz_box := _make_panel([0.0, 0.0, 0.0, 0.0], [0.0, 0.0, 96.0, 0.0],
		BLITZ_LIME, BLITZ_DEEP)
	blitz_box.custom_minimum_size = Vector2(96, 74)
	blitz_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(blitz_box)
	score_blitz_label = _make_label("0", INK, 44)
	score_blitz_label.name = "BlitzScore"
	_apply_anchors(score_blitz_label, [0.0, 0.0, 1.0, 1.0], [0.0, 0.0, 0.0, 0.0])
	blitz_box.add_child(score_blitz_label)


# Compact zone-hold progress bars directly under the scoreboard.
func _create_zone_bars() -> void:
	var panel := _make_panel([0.5, 0.0, 0.5, 0.0], [-190.0, 104.0, 190.0, 158.0],
		Color(INK.r, INK.g, INK.b, 0.6), Color(CHALK.r, CHALK.g, CHALK.b, 0.18))
	panel.name = "ZonePanel"
	add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_anchors(box, [0.0, 0.0, 1.0, 1.0], [12.0, 6.0, -12.0, -6.0])
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)

	zone_label_riot = _make_label("RIOT HOLD", RIOT_PINK, 13, false)
	zone_label_riot.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(zone_label_riot)
	zone_progress_riot = _make_progress(RIOT_PINK, 10.0)
	zone_progress_riot.name = "RiotProgress"
	box.add_child(zone_progress_riot)

	zone_label_blitz = _make_label("BLITZ HOLD", BLITZ_LIME, 13, false)
	zone_label_blitz.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	box.add_child(zone_label_blitz)
	zone_progress_blitz = _make_progress(BLITZ_LIME, 10.0)
	zone_progress_blitz.name = "BlitzProgress"
	box.add_child(zone_progress_blitz)


func _create_phase() -> void:
	var panel := _make_panel([0.0, 0.0, 0.0, 0.0], [16.0, 16.0, 214.0, 62.0],
		Color(INK.r, INK.g, INK.b, 0.75), Color(CHALK.r, CHALK.g, CHALK.b, 0.25))
	panel.name = "PhasePanel"
	add_child(panel)
	phase_label = _make_label("KICKOFF", CHALK, 24)
	phase_label.name = "PhaseLabel"
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_anchors(phase_label, [0.0, 0.0, 1.0, 1.0], [14.0, 4.0, -14.0, -4.0])
	panel.add_child(phase_label)


# Bottom-left speed readout: big KM/H number + horizontal bar.
func _create_speed_panel() -> void:
	var panel := _make_panel([0.0, 1.0, 0.0, 1.0], [16.0, -108.0, 300.0, -16.0],
		Color(INK.r, INK.g, INK.b, 0.75), Color(CHALK.r, CHALK.g, CHALK.b, 0.25))
	panel.name = "SpeedPanel"
	add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_anchors(box, [0.0, 0.0, 1.0, 1.0], [14.0, 8.0, -14.0, -8.0])
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)

	var head := HBoxContainer.new()
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_theme_constant_override("separation", 8)
	box.add_child(head)
	var cap := _make_label("SPEED", RIOT_PINK, 15, false)
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	head.add_child(cap)
	speed_label = _make_label("0 KM/H", CHALK, 30)
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speed_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(speed_label)

	speed_bar = _make_progress(RIOT_PINK, 12.0)
	speed_bar.max_value = 100.0
	box.add_child(speed_bar)


# Bottom-right cluster: ability icons, circular boost gauge, leaderboard.
func _create_bottom_right() -> void:
	var panel := _make_panel([1.0, 1.0, 1.0, 1.0], [-372.0, -168.0, -16.0, -16.0],
		Color(INK.r, INK.g, INK.b, 0.72), Color(CHALK.r, CHALK.g, CHALK.b, 0.22))
	panel.name = "StatusPanel"
	add_child(panel)
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_apply_anchors(box, [0.0, 0.0, 1.0, 1.0], [14.0, 10.0, -14.0, -10.0])
	box.add_theme_constant_override("separation", 10)
	panel.add_child(box)

	# Ability icon row.
	var icons := HBoxContainer.new()
	icons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icons.alignment = BoxContainer.ALIGNMENT_CENTER
	icons.add_theme_constant_override("separation", 8)
	box.add_child(icons)
	icons.add_child(_make_icon_box("»", RIOT_DEEP))       # push
	icons.add_child(_make_icon_box("+", BLITZ_DEEP))      # recover
	icons.add_child(_make_icon_box("★", Color("#C9A227")))  # trick
	icons.add_child(_make_icon_box("▲", ELECTRIC_CYAN))  # boost
	icons.add_child(_make_icon_box("●", ASPHALT))         # block

	# Bottom row: boost gauge + leaderboard.
	var bottom := HBoxContainer.new()
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_theme_constant_override("separation", 14)
	box.add_child(bottom)

	var gauge_wrap := VBoxContainer.new()
	gauge_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gauge_wrap.alignment = BoxContainer.ALIGNMENT_CENTER
	gauge_wrap.add_theme_constant_override("separation", 2)
	bottom.add_child(gauge_wrap)
	boost_gauge = BoostGauge.new()
	boost_gauge.custom_minimum_size = Vector2(76, 76)
	boost_gauge.fill_color = BLITZ_LIME
	gauge_wrap.add_child(boost_gauge)
	boost_pct_label = _make_label("100%", BLITZ_LIME, 16, false)
	gauge_wrap.add_child(boost_pct_label)

	var board := VBoxContainer.new()
	board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.alignment = BoxContainer.ALIGNMENT_CENTER
	board.add_theme_constant_override("separation", 4)
	board.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bottom.add_child(board)
	var board_cap := _make_label("STANDINGS", CHALK, 13, false)
	board_cap.add_theme_color_override("font_color", Color(CHALK.r, CHALK.g, CHALK.b, 0.7))
	board_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	board.add_child(board_cap)
	leaderboard_riot = _make_label("RIOT  0", RIOT_PINK, 18, false)
	leaderboard_riot.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	board.add_child(leaderboard_riot)
	leaderboard_blitz = _make_label("BLITZ  0", BLITZ_LIME, 18, false)
	leaderboard_blitz.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	board.add_child(leaderboard_blitz)


func _create_banner() -> void:
	banner_label = _make_label("", CHALK, 56)
	banner_label.name = "BannerLabel"
	_apply_anchors(banner_label, [0.0, 0.4, 1.0, 0.6], [0.0, 0.0, 0.0, 0.0])
	banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(banner_label)

# Top-right circular minimap (reference: arena oval, zone rings, team dots).
func _create_minimap() -> void:
	minimap = Minimap.new()
	minimap.name = "Minimap"
	minimap.custom_minimum_size = Vector2(120, 120)
	_apply_anchors(minimap, [1.0, 0.0, 1.0, 0.0], [-140.0, 16.0, -16.0, 136.0])
	add_child(minimap)

# Bottom-left character card (reference: name + role under portrait).
func _create_character_card() -> void:
	var panel := _make_panel([0.0, 1.0, 0.0, 1.0], [16.0, -176.0, 220.0, -116.0],
		Color(INK.r, INK.g, INK.b, 0.78), RIOT_PINK)
	panel.name = "CharacterPanel"
	add_child(panel)
	character_name_label = _make_label("VOLT", CHALK, 26)
	character_name_label.name = "CharacterName"
	character_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_anchors(character_name_label, [0.0, 0.0, 1.0, 0.6], [14.0, 6.0, -14.0, 0.0])
	panel.add_child(character_name_label)
	character_role_label = _make_label("SPEEDSTER", RIOT_PINK, 14, false)
	character_role_label.name = "CharacterRole"
	character_role_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_apply_anchors(character_role_label, [0.0, 0.6, 1.0, 1.0], [14.0, 0.0, -14.0, -6.0])
	panel.add_child(character_role_label)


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
		if leaderboard_riot:
			leaderboard_riot.text = "RIOT  %d" % new_score
	else:
		score_blitz_label.text = str(new_score)
		if leaderboard_blitz:
			leaderboard_blitz.text = "BLITZ  %d" % new_score


func _on_timer_updated(remaining: float) -> void:
	var minutes := int(remaining) / 60
	var seconds := int(remaining) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]


func _on_phase_changed(new_phase: MatchEvents.MatchPhase) -> void:
	match new_phase:
		MatchEvents.MatchPhase.KICKOFF:
			phase_label.text = "KICKOFF"
			phase_label.add_theme_color_override("font_color", CHALK)
			_set_banner("")
		MatchEvents.MatchPhase.PLAYING:
			phase_label.text = "PLAY"
			phase_label.add_theme_color_override("font_color", CHALK)
			_set_banner("")
		MatchEvents.MatchPhase.SCORE_PAUSE:
			phase_label.text = "SCORE!"
			phase_label.add_theme_color_override("font_color", CHALK)
			_set_banner("SCORE!")
		MatchEvents.MatchPhase.OVERTIME:
			phase_label.text = "OVERTIME"
			phase_label.add_theme_color_override("font_color", ELECTRIC_CYAN)
			_set_banner("OVERTIME")
		MatchEvents.MatchPhase.FINISHED:
			phase_label.text = "GAME OVER"
			phase_label.add_theme_color_override("font_color", CHALK)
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


# Per-frame telemetry from the player controller (read-only).
func update_telemetry(speed_kmh: float, boost: float) -> void:
	if speed_label:
		speed_label.text = "%d KM/H" % int(round(speed_kmh))
	if speed_bar:
		speed_bar.value = clampf(speed_kmh, 0.0, 100.0)
	if boost_gauge:
		boost_gauge.value = boost
		boost_gauge.queue_redraw()
	if boost_pct_label:
		boost_pct_label.text = "%d%%" % int(round(boost))

# Per-frame minimap feed from the game root (read-only positions).
func update_minimap(skater_positions: Dictionary, ball_position: Vector3) -> void:
	if minimap:
		minimap.skater_positions = skater_positions
		minimap.ball_position = ball_position
		minimap.queue_redraw()

func set_character(name: String, role: String) -> void:
	if character_name_label:
		character_name_label.text = name
	if character_role_label:
		character_role_label.text = role


# --- circular boost gauge ---------------------------------------------------

class BoostGauge extends Control:
	var value := 100.0
	var fill_color := Color("#B7F52B")
	var bg_color := Color(0.0, 0.0, 0.0, 0.55)

	func _draw() -> void:
		var c := size / 2.0
		var r := minf(size.x, size.y) / 2.0 - 8.0
		draw_arc(c, r, 0.0, TAU, 64, bg_color, 9.0, true)
		var frac := clampf(value / 100.0, 0.0, 1.0)
		if frac > 0.001:
			var start := -PI / 2.0
			draw_arc(c, r, start, start + TAU * frac, 64, fill_color, 9.0, true)

# --- circular arena minimap --------------------------------------------------

class Minimap extends Control:
	var skater_positions: Dictionary = {}
	var ball_position := Vector3.ZERO
	var arena_half_width := 30.0
	var arena_half_length := 45.0
	var zone_center_offset := 30.0
	var zone_radius := 8.0

	func _draw() -> void:
		var c := size / 2.0
		var r := minf(size.x, size.y) / 2.0 - 4.0
		# Backing disc + ink ring.
		draw_circle(c, r, Color(0.06, 0.07, 0.09, 0.72))
		draw_arc(c, r, 0.0, TAU, 48, Color(0.96, 0.94, 0.91, 0.5), 2.0, true)
		# World -> minimap: x maps to horizontal, z maps to vertical.
		var map_scale := (r - 6.0) / arena_half_length
		var to_map := func(p: Vector3) -> Vector2:
			return Vector2(c.x + p.x * map_scale, c.y + p.z * map_scale)
		# Zone rings (Riot pink at -z, Blitz lime at +z).
		draw_circle(to_map.call(Vector3(0, 0, -zone_center_offset)), zone_radius * map_scale,
			Color(1.0, 0.18, 0.57, 0.25))
		draw_circle(to_map.call(Vector3(0, 0, zone_center_offset)), zone_radius * map_scale,
			Color(0.72, 0.96, 0.17, 0.25))
		# Skater dots.
		for id in skater_positions:
			var pos: Vector3 = skater_positions[id]
			var col := Color(1.0, 0.18, 0.57) if id < 5 else Color(0.72, 0.96, 0.17)
			draw_circle(to_map.call(pos), 3.5, col)
		# Ball dot (chalk).
		draw_circle(to_map.call(ball_position), 3.0, Color(0.96, 0.94, 0.91))