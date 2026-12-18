class_name HudPresenter
extends CanvasLayer
## In-match HUD built to the committed comp assets/source/hud-layout.svg (1440x810).
## Read-only presentation: subscribes to match events, polls skater/ball state
## for the live widgets (speed, boost, minimap). Never mutates gameplay.

const INK := Palette.INK
const CHALK := Palette.CHALK
const RIOT := Palette.RIOT
const BLITZ := Palette.BLITZ
const GRID := Palette.GRID
const CYAN := Palette.CYAN
const PANEL_TRACK := Palette.PANEL_TRACK
const WARNING := Palette.WARNING
const CB_PALETTES := Palette.CB_PALETTES

var match_director: MatchDirector
var settings_manager: SettingsManager
var ball_controller: BallController
var config: GameConfig

var riot_bug: Panel
var blitz_bug: Panel
var score_riot_chip: Label
var score_blitz_chip: Label
var score_riot_label: Label
var score_blitz_label: Label
var clock_label: Label
var zone_status_label: Label
var speed_label: Label
var boost_ring: BoostRing
var minimap: Minimap
var banner_label: Label
var banner_tween: Tween
var combo_label: Label
var momentum_bar: ProgressBar
var streak_label: Label
var fatigue_label: Label
var _combo_count: int = 0
var _combo_timer: float = 0.0

var _riot_color: Color = RIOT
var _blitz_color: Color = BLITZ


func set_config(cfg: GameConfig) -> void:
	config = cfg


func _ready() -> void:
	_build()


## Trapezoid clock plate, comp path M500 18 H940 L900 112 H540 Z.
class TrapezoidPlate:
	extends Control

	func _draw() -> void:
		var inset := 40.0
		var points := PackedVector2Array(
			[
				Vector2(0, 0),
				Vector2(size.x, 0),
				Vector2(size.x - inset, size.y),
				Vector2(inset, size.y),
			]
		)
		draw_polygon(points, PackedColorArray([HudPresenter.INK]))
		draw_polyline(
			PackedVector2Array(points + PackedVector2Array([points[0]])), HudPresenter.CHALK, 4.0
		)


## Circular boost meter, comp: r74 ring at bottom center.
class BoostRing:
	extends Control
	var value: float = 1.0

	func _draw() -> void:
		var center := size / 2.0
		var radius := minf(size.x, size.y) / 2.0 - 6.0
		draw_arc(center, radius, 0.0, TAU, 64, HudPresenter.PANEL_TRACK, 8.0, true)
		draw_arc(
			center,
			radius,
			-PI / 2.0,
			-PI / 2.0 + TAU * clampf(value, 0.0, 1.0),
			64,
			HudPresenter.BLITZ,
			8.0,
			true
		)
		# Lightning glyph inside the ring (reference comp).
		var c := center + Vector2(0, -14.0)
		var bolt := PackedVector2Array(
			[
				c + Vector2(4, -22),
				c + Vector2(-10, 4),
				c + Vector2(-1, 4),
				c + Vector2(-5, 22),
				c + Vector2(10, -4),
				c + Vector2(1, -4),
			]
		)
		draw_polygon(bolt, PackedColorArray([HudPresenter.BLITZ]))


## Flat character portrait for the card (reference: stylized derby face).
class Portrait:
	extends Control

	func _draw() -> void:
		var w := size.x
		var h := size.y
		# Pink backdrop panel.
		draw_rect(Rect2(Vector2.ZERO, size), HudPresenter.RIOT)
		# Head: skin circle, ink hair cap, pink headband stripe, ink eyes.
		var head_c := Vector2(w / 2.0, h * 0.55)
		draw_circle(head_c, w * 0.35, Palette.SKIN)
		draw_circle(head_c + Vector2(0, -w * 0.18), w * 0.32, Palette.HAIR)
		draw_rect(
			Rect2(head_c + Vector2(-w * 0.32, -w * 0.12), Vector2(w * 0.64, w * 0.12)),
			HudPresenter.RIOT
		)
		draw_circle(head_c + Vector2(-w * 0.12, 0), w * 0.05, HudPresenter.INK)
		draw_circle(head_c + Vector2(w * 0.12, 0), w * 0.05, HudPresenter.INK)
		# Mouth.
		draw_rect(
			Rect2(head_c + Vector2(-w * 0.08, w * 0.12), Vector2(w * 0.16, w * 0.04)),
			HudPresenter.INK
		)


## Circular action icon with a drawn glyph (reference comp icon row).
class ActionIcon:
	extends Control
	var kind: String = "boost"

	func _draw() -> void:
		var center := size / 2.0
		var radius := minf(size.x, size.y) / 2.0 - 3.0
		draw_circle(center, radius, HudPresenter.INK)
		draw_arc(center, radius, 0.0, TAU, 32, HudPresenter.CHALK, 3.0, true)
		match kind:
			"boost":
				var bolt := PackedVector2Array(
					[
						center + Vector2(3, -12),
						center + Vector2(-6, 2),
						center + Vector2(-1, 2),
						center + Vector2(-3, 12),
						center + Vector2(6, -2),
						center + Vector2(1, -2),
					]
				)
				draw_polygon(bolt, PackedColorArray([HudPresenter.BLITZ]))
			"dodge":
				for i in range(2):
					var ox := -6.0 + i * 8.0
					draw_polyline(
						PackedVector2Array(
							[
								center + Vector2(ox - 4, -8),
								center + Vector2(ox + 4, 0),
								center + Vector2(ox - 4, 8),
							]
						),
						HudPresenter.CYAN,
						3.0
					)
			"block":
				draw_arc(center, radius * 0.55, 0.0, TAU, 24, HudPresenter.CHALK, 3.0, true)
				draw_circle(center, radius * 0.25, HudPresenter.CHALK)
			"pass":
				draw_circle(center, radius * 0.45, HudPresenter.CHALK)
			"skill":
				var star := PackedVector2Array()
				for i in range(10):
					var a := -PI / 2.0 + TAU * float(i) / 10.0
					var r := radius * (0.6 if i % 2 == 0 else 0.26)
					star.append(center + Vector2(cos(a) * r, sin(a) * r))
				draw_polygon(star, PackedColorArray([HudPresenter.BLITZ]))

## Ability cooldown indicator with circular progress.
class AbilityCooldown:
	extends Control
	var index: int = 0
	var cooldown_progress: float = 1.0  # 0.0 to 1.0, 1.0 = ready

	func _draw() -> void:
		var center := size / 2.0
		var radius := minf(size.x, size.y) / 2.0 - 2.0
		# Background circle
		draw_circle(center, radius, HudPresenter.INK)
		# Cooldown arc (fills as ability becomes ready)
		var start_angle := -PI / 2.0
		var end_angle := start_angle + TAU * cooldown_progress
		draw_arc(center, radius, start_angle, end_angle, 32, HudPresenter.CYAN, 4.0, true)
		# Center indicator
		draw_circle(center, radius * 0.3, HudPresenter.CHALK if cooldown_progress >= 1.0 else HudPresenter.GRID)


## Tactical minimap, comp: r105 circle bottom right with pitch ellipse and dots.
class Minimap:
	extends Control
	var dots: Array = []  # {pos: Vector3, color: Color, carrier: bool, fatigued: bool}
	var ball_pos: Vector3 = Vector3.ZERO
	var arena_half_width: float = 30.0
	var arena_half_length: float = 45.0

	func _draw() -> void:
		var center := _center()
		var radius := size.x / 2.0 - 6.0
		draw_circle(center, radius, HudPresenter.INK)
		draw_arc(center, radius, 0.0, TAU, 64, HudPresenter.CHALK, 5.0, true)
		draw_polyline(_pitch_ellipse(center, radius), HudPresenter.GRID, 3.0)

		# Draw score zones (top and bottom).
		var zone_radius := radius * 0.3
		draw_circle(center + Vector2(0, -radius * 0.6), zone_radius, Color(HudPresenter.RIOT, 0.3))
		draw_circle(center + Vector2(0, radius * 0.6), zone_radius, Color(HudPresenter.BLITZ, 0.3))

		for dot in dots:
			var p := _to_map(dot.pos, center, radius)
			if dot.carrier:
				draw_arc(p, 11.0, 0.0, TAU, 24, HudPresenter.CHALK, 3.0, true)
			if dot.get("fatigued", false):
				# Fatigued skater: dimmed dot with warning ring.
				draw_circle(p, 7.0, Color(dot.color, 0.5))
				draw_arc(p, 9.0, 0.0, TAU, 24, HudPresenter.WARNING, 2.0, true)
			else:
				draw_circle(p, 7.0, dot.color)
		draw_circle(_to_map(ball_pos, center, radius), 5.0, HudPresenter.CYAN)

	func _center() -> Vector2:
		return Vector2(size.x / 2.0, size.y / 2.0 - 10.0)

	func _pitch_ellipse(center: Vector2, radius: float) -> PackedVector2Array:
		var points := PackedVector2Array()
		for i in range(48):
			var a := TAU * float(i) / 48.0
			points.append(center + Vector2(cos(a) * radius * 0.65, sin(a) * radius * 0.83))
		points.append(points[0])
		return points

	func _to_map(pos: Vector3, center: Vector2, radius: float) -> Vector2:
		return (
			center
			+ Vector2(
				pos.x / arena_half_width * radius * 0.65, pos.z / arena_half_length * radius * 0.83
			)
		)


func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# Team score bugs: 270x142 rounded panels, team-colored 5px border.
	riot_bug = _make_bug(Team.TeamId.RIOT, Control.PRESET_TOP_LEFT, Vector4(20, 18, 290, 160))
	blitz_bug = _make_bug(Team.TeamId.BLITZ, Control.PRESET_TOP_RIGHT, Vector4(-290, 18, -20, 160))
	root.add_child(riot_bug)
	root.add_child(blitz_bug)

	# Center clock plate: trapezoid with match clock and target score.
	var plate := TrapezoidPlate.new()
	plate.set_anchors_preset(Control.PRESET_CENTER_TOP)
	plate.offset_left = -220.0
	plate.offset_top = 18.0
	plate.offset_right = 220.0
	plate.offset_bottom = 112.0
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(plate)

	clock_label = _make_label("03:30", CHALK, 48)
	clock_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	clock_label.offset_top = -8.0
	plate.add_child(clock_label)

	var first_to := _make_label("FIRST TO 5", BLITZ, 15)
	first_to.set_anchors_preset(Control.PRESET_FULL_RECT)
	first_to.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	first_to.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	first_to.offset_bottom = -10.0
	plate.add_child(first_to)

	# Reference top-center bug: team score chips flank the clock plate.
	# Positioned outside the plate (plate is -220 to 220) to avoid overlap.
	var riot_chip := _make_label("0", RIOT, 40)
	riot_chip.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	riot_chip.offset_left = 240.0
	riot_chip.offset_top = 26.0
	riot_chip.offset_right = 300.0
	riot_chip.offset_bottom = 86.0
	riot_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	riot_chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_child(riot_chip)
	score_riot_chip = riot_chip
	var blitz_chip := _make_label("0", BLITZ, 40)
	blitz_chip.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	blitz_chip.offset_left = -300.0
	blitz_chip.offset_top = 26.0
	blitz_chip.offset_right = -240.0
	blitz_chip.offset_bottom = 86.0
	blitz_chip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blitz_chip.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	plate.add_child(blitz_chip)
	score_blitz_chip = blitz_chip

	# Score zone panel: right side, explains the scoring rule live.
	var zone_panel := _make_panel(RIOT, 3, 10)
	zone_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	zone_panel.offset_left = -330.0
	zone_panel.offset_top = 205.0
	zone_panel.offset_right = -30.0
	zone_panel.offset_bottom = 315.0
	root.add_child(zone_panel)

	var zone_box := VBoxContainer.new()
	zone_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	zone_box.offset_left = 20.0
	zone_box.offset_top = 14.0
	zone_box.offset_right = -20.0
	zone_box.offset_bottom = -14.0
	zone_box.add_theme_constant_override("separation", 6)
	zone_panel.add_child(zone_box)

	var zone_title := _make_label("SCORE ZONE", RIOT, 22)
	zone_box.add_child(zone_title)
	zone_status_label = _make_label("HOLD CONTROL FOR 3 SEC", CHALK, 17)
	zone_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	zone_box.add_child(zone_status_label)

	# Standings panel: roster names + roles (reference comp: ranked list).
	var standings := _make_panel(BLITZ, 3, 10)
	standings.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	standings.offset_left = -330.0
	standings.offset_top = 330.0
	standings.offset_right = -30.0
	standings.offset_bottom = 470.0
	root.add_child(standings)
	var stand_box := VBoxContainer.new()
	stand_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	stand_box.offset_left = 20.0
	stand_box.offset_top = 12.0
	stand_box.offset_right = -20.0
	stand_box.offset_bottom = -12.0
	stand_box.add_theme_constant_override("separation", 4)
	standings.add_child(stand_box)
	var stand_title := _make_label("STANDINGS", BLITZ, 18)
	stand_box.add_child(stand_title)

	# Character card: bottom left (reference comp: portrait + name + speed).
	var card := _make_panel(INK, 0, 10)
	card.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	card.offset_left = 20.0
	card.offset_top = -190.0
	card.offset_right = 255.0
	card.offset_bottom = -20.0
	root.add_child(card)

	var portrait := Portrait.new()
	portrait.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	portrait.offset_left = 10.0
	portrait.offset_top = 10.0
	portrait.offset_right = 100.0
	portrait.offset_bottom = -10.0
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(portrait)

	var card_box := VBoxContainer.new()
	card_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_box.offset_left = 110.0
	card_box.offset_top = 14.0
	card_box.offset_right = -12.0
	card_box.offset_bottom = -14.0
	card_box.add_theme_constant_override("separation", 6)
	card.add_child(card_box)

	# --- additional HUD polish: action icons, speed, phase banner, combo, momentum, streak, cooldowns ---
	_add_action_icons(root)
	_add_speed_indicator(root)
	_add_phase_banner(root)
	_add_combo_counter(root)
	_add_momentum_indicator(root)
	_add_streak_indicator(root)
	_add_ability_cooldowns(root)


func _add_combo_counter(root: Control) -> void:
	# Combo counter: top center, below clock (comic book "COMBO x3" style).
	combo_label = _make_label("", RIOT, 32)
	combo_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	combo_label.offset_left = -100.0
	combo_label.offset_top = 120.0
	combo_label.offset_right = 100.0
	combo_label.offset_bottom = 160.0
	combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	combo_label.visible = false
	root.add_child(combo_label)


func _add_momentum_indicator(root: Control) -> void:
	# Momentum bar: bottom center, shows team momentum (-1.0 to 1.0).
	var momentum_panel := _make_panel(INK, 0, 8)
	momentum_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	momentum_panel.offset_left = -150.0
	momentum_panel.offset_top = -80.0
	momentum_panel.offset_right = 150.0
	momentum_panel.offset_bottom = -50.0
	root.add_child(momentum_panel)

	var momentum_box := HBoxContainer.new()
	momentum_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	momentum_box.offset_left = 10.0
	momentum_box.offset_top = 8.0
	momentum_box.offset_right = -10.0
	momentum_box.offset_bottom = -8.0
	momentum_box.add_theme_constant_override("separation", 8)
	momentum_panel.add_child(momentum_box)

	var momentum_label := _make_label("MOMENTUM", CHALK, 14)
	momentum_box.add_child(momentum_label)

	momentum_bar = ProgressBar.new()
	momentum_bar.custom_minimum_size = Vector2(200, 16)
	momentum_bar.min_value = -1.0
	momentum_bar.max_value = 1.0
	momentum_bar.step = 0.01
	momentum_bar.show_percentage = false
	momentum_box.add_child(momentum_bar)

func _add_streak_indicator(root: Control) -> void:
	# Streak indicator: top center, below clock, shows scoring streak.
	streak_label = _make_label("", RIOT, 24)
	streak_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	streak_label.offset_left = -80.0
	streak_label.offset_top = 160.0
	streak_label.offset_right = 80.0
	streak_label.offset_bottom = 190.0
	streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	streak_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(streak_label)

	# Fatigue indicator: below the streak label.
	fatigue_label = _make_label("", CHALK, 18)
	fatigue_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	fatigue_label.offset_left = -80.0
	fatigue_label.offset_top = 192.0
	fatigue_label.offset_right = 80.0
	fatigue_label.offset_bottom = 216.0
	fatigue_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fatigue_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(fatigue_label)

func update_fatigue_ui(fatigue: float) -> void:
	# Updates fatigue UI with current fatigue level.
	if fatigue_label:
		fatigue_label.text = "FATIGUE: %.0f%%" % (fatigue * 100.0)
		fatigue_label.modulate.a = config.fatigue_ui_opacity


func _add_action_icons(root: Control) -> void:
	# Bottom-right action icon row (reference comp: boost, dodge, trick).
	var icon_row := HBoxContainer.new()
	icon_row.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	icon_row.offset_left = -280.0
	icon_row.offset_top = -100.0
	icon_row.offset_right = -20.0
	icon_row.offset_bottom = -20.0
	icon_row.add_theme_constant_override("separation", 12)
	root.add_child(icon_row)

	for kind in ["boost", "dodge", "trick"]:
		var icon := ActionIcon.new()
		icon.kind = kind
		icon.custom_minimum_size = Vector2(64, 64)
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		icon_row.add_child(icon)

func _add_ability_cooldowns(root: Control) -> void:
	# Bottom-left ability cooldown indicators.
	var cooldown_row := HBoxContainer.new()
	cooldown_row.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	cooldown_row.offset_left = 20.0
	cooldown_row.offset_top = -100.0
	cooldown_row.offset_right = 280.0
	cooldown_row.offset_bottom = -20.0
	cooldown_row.add_theme_constant_override("separation", 8)
	root.add_child(cooldown_row)

	for i in range(3):
		var cooldown := AbilityCooldown.new()
		cooldown.index = i
		cooldown.custom_minimum_size = Vector2(48, 48)
		cooldown.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cooldown_row.add_child(cooldown)


func _add_speed_indicator(root: Control) -> void:
	# Bottom-center speed readout (reference: dynamic velocity feedback).
	# Positioned below the boost ring (ring bottom is -46) to avoid overlap.
	speed_label = _make_label("0 KM/H", CHALK, 26)
	speed_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	speed_label.offset_left = -100.0
	speed_label.offset_top = -40.0
	speed_label.offset_right = 100.0
	speed_label.offset_bottom = -8.0
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	speed_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(speed_label)


func _add_phase_banner(root: Control) -> void:
	# Center-screen phase banner (KICKOFF, GOAL, etc).
	var banner_panel := _make_panel(CHALK, 3, 16)
	banner_panel.set_anchors_preset(Control.PRESET_CENTER)
	banner_panel.offset_left = -320.0
	banner_panel.offset_top = -80.0
	banner_panel.offset_right = 320.0
	banner_panel.offset_bottom = 80.0
	banner_panel.modulate.a = 0.0
	root.add_child(banner_panel)

	banner_label = _make_label("", CHALK, 64)
	banner_label.set_anchors_preset(Control.PRESET_CENTER)
	banner_label.offset_left = -300.0
	banner_label.offset_top = -60.0
	banner_label.offset_right = 300.0
	banner_label.offset_bottom = 60.0
	banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner_label.modulate.a = 0.0
	banner_panel.add_child(banner_label)

	# Boost ring: bottom center.
	boost_ring = BoostRing.new()
	boost_ring.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	boost_ring.offset_left = -74.0
	boost_ring.offset_top = -194.0
	boost_ring.offset_right = 74.0
	boost_ring.offset_bottom = -46.0
	boost_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(boost_ring)

	var boost_label := _make_label("100%", BLITZ, 30)
	boost_label.name = "BoostLabel"
	boost_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	boost_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boost_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	boost_label.offset_bottom = -16.0
	boost_ring.add_child(boost_label)
	boost_ring.set_meta("label", boost_label)

	# Tactical minimap: bottom right.
	minimap = Minimap.new()
	minimap.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	minimap.offset_left = -255.0
	minimap.offset_top = -255.0
	minimap.offset_right = -45.0
	minimap.offset_bottom = -15.0
	minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(minimap)

	var map_label := _make_label("TACTICAL MINIMAP", CHALK, 16)
	map_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	map_label.offset_bottom = -2.0
	minimap.add_child(map_label)



func _make_bug(team_id: int, preset: int, offsets: Vector4) -> Panel:
	var team_color: Color = _get_team_color(team_id)
	var bug := _make_panel(team_color, 5, 12)
	bug.set_anchors_preset(preset)
	bug.offset_left = offsets.x
	bug.offset_top = offsets.y
	bug.offset_right = offsets.z
	bug.offset_bottom = offsets.w
	bug.name = "Bug%s" % Team.TEAM_NAMES[team_id]

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 22.0
	box.offset_top = 14.0
	box.offset_right = -22.0
	box.offset_bottom = -14.0
	box.add_theme_constant_override("separation", 4)
	bug.add_child(box)

	var name_label := _make_label("TEAM %s" % Team.TEAM_NAMES[team_id].to_upper(), team_color, 25)
	box.add_child(name_label)

	var score_label := _make_label("0", CHALK, 34)
	box.add_child(score_label)
	if team_id == Team.TeamId.RIOT:
		score_riot_label = score_label
		riot_bug = bug
	else:
		score_blitz_label = score_label
		blitz_bug = bug
	return bug


func _get_team_color(team_id: int) -> Color:
	if settings_manager == null:
		return Team.TEAM_COLORS[team_id]
	var cb_mode: String = settings_manager.get_setting("colorblind_mode")
	return Team.get_color_for_mode(team_id, cb_mode)


func _make_panel(border_color: Color, border_width: int, radius: int) -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = INK
	style.set_corner_radius_all(radius)
	if border_width > 0:
		style.set_border_width_all(border_width)
		style.border_color = border_color
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return panel


func _make_label(text: String, color: Color, size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", color)
	label.add_theme_font_size_override("font_size", size)
	# The comp lettering is heavy (Arial 900); the default theme font is single
	# weight, so display text carries a same-color outline for weight.
	label.add_theme_constant_override("outline_size", 2)
	label.add_theme_color_override("font_outline_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func set_match_director(director: MatchDirector) -> void:
	match_director = director
	_connect_events()


func set_settings_manager(manager: SettingsManager) -> void:
	settings_manager = manager
	_apply_accessibility_settings()


func set_ball_controller(controller: BallController) -> void:
	ball_controller = controller


func _apply_accessibility_settings() -> void:
	if settings_manager == null:
		return
	# Colorblind mode: swap team palette before building widgets.
	var cb_mode: String = settings_manager.get_setting("colorblind_mode")
	if cb_mode != "none" and CB_PALETTES.has(cb_mode):
		_riot_color = CB_PALETTES[cb_mode]["riot"]
		_blitz_color = CB_PALETTES[cb_mode]["blitz"]
	# UI scale: scale the root control.
	var scale: float = settings_manager.get_setting("ui_scale")
	if scale and scale != 1.0:
		for child in get_children():
			if child is Control:
				child.scale = Vector2(scale, scale)
	# High contrast: increase outline weight on labels.
	if settings_manager.get_setting("high_contrast"):
		for child in get_children():
			if child is Control:
				_apply_high_contrast_recursive(child)


func _apply_high_contrast_recursive(node: Node) -> void:
	if node is Label:
		node.add_theme_constant_override("outline_size", 4)
	elif node is Panel:
		var style: StyleBox = node.get_theme_stylebox("panel")
		if style and style is StyleBoxFlat:
			style.border_width_left *= 2
			style.border_width_right *= 2
			style.border_width_top *= 2
			style.border_width_bottom *= 2
	for child in node.get_children():
		_apply_high_contrast_recursive(child)


func _connect_events() -> void:
	if match_director == null:
		return
	var events = match_director.get_events()
	events.score_changed.connect(_on_score_changed)
	events.match_timer_updated.connect(_on_timer_updated)
	events.match_phase_changed.connect(_on_phase_changed)
	events.zone_control_progress.connect(_on_zone_progress)


func _process(delta: float) -> void:
	if match_director == null or match_director.skaters.is_empty():
		return
	var player = match_director.skaters.get(0)
	if player != null:
		speed_label.text = "%d KM/H" % int(player.velocity.length() * 3.6)
		boost_ring.value = player.boost_meter / 100.0
		boost_ring.get_meta("label").text = "%d%%" % int(player.boost_meter)
		# Fatigue indicator: show when fatigue is significant.
		if player.fatigue > 0.1:
			fatigue_label.text = "FATIGUE %d%%" % int(player.fatigue * 100.0)
			fatigue_label.visible = true
			# Color code: yellow for moderate, red for high fatigue.
			if player.fatigue > 0.7:
				fatigue_label.add_theme_color_override("font_color", WARNING)
			else:
				fatigue_label.add_theme_color_override("font_color", CHALK)
		else:
			fatigue_label.visible = false

	# Combo timer decay.
	if _combo_count > 0:
		_combo_timer -= delta
		if _combo_timer <= 0.0:
			_combo_count = 0
			combo_label.visible = false

	# Update momentum bar (show player's team momentum).
	if momentum_bar and match_director:
		var player_team: int = match_director.skaters.get(0).team_id if match_director.skaters else Team.TeamId.RIOT
		momentum_bar.value = match_director.get_momentum(player_team)

	var dots: Array = []
	for player_id in match_director.skaters:
		var skater = match_director.skaters[player_id]
		(
			dots
			. append(
				{
					"pos": skater.position,
					"color": _get_team_color(skater.team_id),
					"carrier": skater.is_carrier,
					"fatigued": skater.fatigue > 0.5,
				}
			)
		)
	minimap.dots = dots
	minimap.ball_pos = ball_controller.get_data().position
	minimap.queue_redraw()
	boost_ring.queue_redraw()


func _on_score_changed(team_id: int, new_score: int) -> void:
	if team_id == Team.TeamId.RIOT:
		score_riot_label.text = str(new_score)
		score_riot_chip.text = str(new_score)
		_pulse(riot_bug)
	else:
		score_blitz_label.text = str(new_score)
		score_blitz_chip.text = str(new_score)
		_pulse(blitz_bug)
	_show_banner("%s SCORE" % Team.TEAM_NAMES[team_id].to_upper(), _get_team_color(team_id))
	# Combo: consecutive scores within configured duration.
	_combo_count += 1
	_combo_timer = config.combo_display_duration if config else 5.0
	if _combo_count > 1:
		combo_label.text = "COMBO x%d" % _combo_count
		combo_label.visible = true


func _on_timer_updated(remaining: float) -> void:
	var minutes := int(remaining) / 60
	var seconds := int(remaining) % 60
	clock_label.text = "%02d:%02d" % [minutes, seconds]


func _on_phase_changed(new_phase: MatchEvents.MatchPhase) -> void:
	match new_phase:
		MatchEvents.MatchPhase.KICKOFF:
			_show_banner("KICKOFF", CHALK)
		MatchEvents.MatchPhase.OVERTIME:
			_show_banner("OVERTIME", BLITZ)
		MatchEvents.MatchPhase.FINISHED:
			_show_banner("FULL TIME", CHALK, 3.0)


func _on_zone_progress(team_id: int, progress: float) -> void:
	if progress > 0.0:
		zone_status_label.text = (
			"%s HOLDING %.1fs / 3.0s" % [Team.TEAM_NAMES[team_id].to_upper(), progress * 3.0]
		)
	else:
		zone_status_label.text = "HOLD CONTROL FOR 3 SEC"


func _show_banner(text: String, color: Color, duration: float = 1.6) -> void:
	banner_label.text = text
	banner_label.add_theme_color_override("font_color", color)
	banner_label.add_theme_color_override("font_outline_color", color)
	if banner_tween != null and banner_tween.is_valid():
		banner_tween.kill()
	banner_label.modulate.a = 1.0
	banner_tween = create_tween()
	banner_tween.tween_interval(duration)
	banner_tween.tween_property(banner_label, "modulate:a", 0.0, 0.4)


func _pulse(bug: Panel) -> void:
	if bug == null:
		return
	var tween := bug.create_tween()
	tween.tween_property(bug, "scale", Vector2(1.08, 1.08), 0.08)
	tween.tween_property(bug, "scale", Vector2(1.0, 1.0), 0.16)
