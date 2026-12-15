class_name ArenaVisuals
extends Node3D
## Builds the styled arena: cel-shaded asphalt track, neon score zones, chalk
## markings, team-trimmed walls, track chevrons and a vibrant stadium sky.
## Palette from docs/art/art-bible.md; comic style via ToonMaterials helpers.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const ASPHALT := Color("#25262D")
const CONCRETE := Color("#B9B4AA")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const CYAN := Color("#36D9F2")
const SKY_TOP := Color("#0A5FD9")
const SKY_HORIZON := Color("#4AA8F0")

var config: GameConfig
var settings_manager: SettingsManager
var _floor_mat: Material


func _ready() -> void:
	if config:
		build_arena()


func set_config(cfg: GameConfig) -> void:
	config = cfg
	if is_inside_tree():
		build_arena()


func set_settings_manager(manager: SettingsManager) -> void:
	settings_manager = manager
	if config and is_inside_tree():
		build_arena()


func _get_team_color(team_id: int) -> Color:
	if settings_manager == null:
		return RIOT_PINK if team_id == Team.TeamId.RIOT else BLITZ_LIME
	var cb_mode: String = settings_manager.get_setting("colorblind_mode")
	return Team.get_color_for_mode(team_id, cb_mode)


func build_arena() -> void:
	if not config:
		return
	for child in get_children():
		child.queue_free()

	var hw := config.arena_half_width
	var hl := config.arena_half_length

	# Reference floor is a flat dark charcoal mass (no shading gradient):
	# unshaded ink keeps the painted markings the only bright elements.
	_floor_mat = ToonMaterials.ink(ASPHALT)
	_build_floor(hw, hl)
	_build_markings(hw, hl)
	_build_zones()
	_build_chevrons(hw, hl)
	_build_floor_graffiti(hw, hl)
	_build_walls(hw, hl)
	_setup_lighting()


# --- geometry helpers -------------------------------------------------------


func _mat(color: Color, transparency := BaseMaterial3D.TRANSPARENCY_DISABLED) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.transparency = transparency
	m.roughness = 0.95
	m.metallic = 0.0
	return m


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	add_child(inst)
	return inst


func _disc(radius: float, pos: Vector3, mat: Material, height := 0.02) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 48
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	add_child(inst)
	return inst


func _ring(radius: float, thickness: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	# Thin annulus via torus, laid flat (reference zones are rings, not discs).
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thickness / 2.0
	mesh.outer_radius = radius + thickness / 2.0
	mesh.rings = 48
	mesh.ring_segments = 8
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	# TorusMesh lies in the XZ plane by default: no rotation needed.
	inst.material_override = mat
	add_child(inst)
	return inst


# --- floor ------------------------------------------------------------------


func _build_floor(hw: float, hl: float) -> void:
	# Base ground plane so the frame never shows void beyond the arena.
	_box(
		Vector3(hw * 2 + 120, 0.2, hl * 2 + 120),
		Vector3(0, -0.35, 0),
		_mat(Color(ASPHALT.r * 0.6, ASPHALT.g * 0.6, ASPHALT.b * 0.65))
	)
	# Playing surface (cel-shaded asphalt) with a concrete apron border.
	_box(Vector3(hw * 2, 0.2, hl * 2), Vector3(0, -0.1, 0), _floor_mat)
	var apron := _mat(Color(CONCRETE.r * 0.5, CONCRETE.g * 0.5, CONCRETE.b * 0.55))
	_box(Vector3(hw * 2 + 6, 0.15, 3), Vector3(0, -0.12, hl + 1.8), apron)
	_box(Vector3(hw * 2 + 6, 0.15, 3), Vector3(0, -0.12, -hl - 1.8), apron)
	_box(Vector3(3, 0.15, hl * 2), Vector3(hw + 1.8, -0.12, 0), apron)
	_box(Vector3(3, 0.15, hl * 2), Vector3(-hw - 1.8, -0.12, 0), apron)


# --- court markings ---------------------------------------------------------


func _build_markings(hw: float, hl: float) -> void:
	var chalk := _mat(Color(CHALK.r, CHALK.g, CHALK.b, 0.85))
	var y := 0.011

	# Halfway line (center), split around the center circle.
	_box(Vector3(hw - 6.0, 0.02, 0.35), Vector3(-(hw + 6.0) / 2.0, y, 0), chalk)
	_box(Vector3(hw - 6.0, 0.02, 0.35), Vector3((hw + 6.0) / 2.0, y, 0), chalk)

	# Center circle: pink concentric bullseye (reference "NEON DISTRICT" floor).
	_disc(6.0, Vector3(0, y, 0), ToonMaterials.neon(RIOT_PINK, 0.8), 0.004)
	_disc(5.2, Vector3(0, y + 0.006, 0), ToonMaterials.toon(RIOT_DEEP, 2.0, 0.2), 0.004)
	_disc(3.6, Vector3(0, y + 0.012, 0), ToonMaterials.neon(RIOT_PINK, 0.6), 0.004)
	_disc(1.8, Vector3(0, y + 0.018, 0), ToonMaterials.toon(RIOT_DEEP, 2.0, 0.2), 0.004)
	_disc(0.6, Vector3(0, y + 0.024, 0), ToonMaterials.neon(CHALK, 0.5), 0.004)

	# Sidelines and endlines.
	_box(Vector3(0.35, 0.02, hl * 2 - 1), Vector3(hw - 0.6, y, 0), chalk)
	_box(Vector3(0.35, 0.02, hl * 2 - 1), Vector3(-hw + 0.6, y, 0), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.35), Vector3(0, y, hl - 0.6), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.35), Vector3(0, y, -hl + 0.6), chalk)

	# Team-colored edge stripes along the sidelines (reference: pink/lime track
	# markings framing the dark asphalt).
	var stripe_y := 0.012
	_box(
		Vector3(0.5, 0.02, hl * 2 - 1),
		Vector3(hw - 1.6, stripe_y, 0),
		ToonMaterials.neon(RIOT_PINK, 0.5)
	)
	_box(
		Vector3(0.5, 0.02, hl * 2 - 1),
		Vector3(-hw + 1.6, stripe_y, 0),
		ToonMaterials.neon(BLITZ_LIME, 0.5)
	)

	# Dashed lane lines down the midfield (reference: dense track markings).
	var dash_mat := _mat(Color(CHALK.r, CHALK.g, CHALK.b, 0.5))
	for lane_x in [-10.0, 10.0]:
		for i in range(8):
			var z := lerpf(-hl + 8.0, hl - 8.0, i / 7.0)
			_box(Vector3(0.3, 0.02, 2.2), Vector3(lane_x, y, z), dash_mat)

	# Corner arcs (chalk quarter-circles at each corner).
	var arc_mat := _mat(Color(CHALK.r, CHALK.g, CHALK.b, 0.6))
	for cx in [-hw + 5.0, hw - 5.0]:
		for cz in [-hl + 5.0, hl - 5.0]:
			for i in range(6):
				var a := PI * 0.25 * float(i) / 5.0
				var sx := signf(cx)
				var sz := signf(cz)
				var px: float = cx + sx * cos(a) * 4.0
				var pz: float = cz + sz * sin(a) * 4.0
				var seg := _box(Vector3(0.8, 0.02, 0.25), Vector3(px, y, pz), arc_mat)
				# Align the segment's long axis with the arc tangent.
				seg.rotation.y = atan2(-sz * cos(a), -sx * sin(a))


# --- score zones (neon bullseye) ---------------------------------------------


func _build_zones() -> void:
	# Riot attacks +Z (north), Blitz attacks -Z (south).
	_build_zone(
		Vector3(0, 0, config.zone_center_offset),
		_get_team_color(Team.TeamId.RIOT),
		RIOT_DEEP,
		"RIOT ZONE"
	)
	_build_zone(
		Vector3(0, 0, -config.zone_center_offset),
		_get_team_color(Team.TeamId.BLITZ),
		BLITZ_DEEP,
		"BLITZ ZONE"
	)


func _build_zone(center: Vector3, bright: Color, _deep: Color, label_text: String) -> void:
	var r := config.zone_radius
	var label := Label3D.new()
	label.text = label_text
	label.font_size = 48
	label.modulate = CHALK
	label.outline_size = 8
	label.outline_modulate = INK
	label.position = Vector3(center.x, 3.4, center.z)
	label.rotation_degrees = Vector3(-90, 0, 0)
	add_child(label)
	# Neon concentric bullseye rings on dark floor (reference: thin rings,
	# small chalk center dot — never filled discs).
	_ring(r + 0.4, 0.35, center + Vector3(0, 0.02, 0), ToonMaterials.neon(bright, 0.9))
	_ring(r * 0.66, 0.28, center + Vector3(0, 0.02, 0), ToonMaterials.neon(bright, 0.7))
	_disc(r * 0.16, center + Vector3(0, 0.028, 0), ToonMaterials.neon(CHALK, 0.5), 0.004)


# --- track chevrons (directional arrows toward each zone) --------------------


func _build_chevrons(_hw: float, _hl: float) -> void:
	# Pink chevrons point +Z (Riot attack direction), lime point -Z.
	var y := 0.013
	var pink := ToonMaterials.neon(RIOT_PINK, 0.6)
	var lime := ToonMaterials.neon(BLITZ_LIME, 0.6)
	for lane_x in [-14.0, 0.0, 14.0]:
		for i in range(3):
			var z_n := config.zone_center_offset - config.zone_radius - 4.0 - i * 3.0
			var z_s := -config.zone_center_offset + config.zone_radius + 4.0 + i * 3.0
			_chevron(Vector3(lane_x, y, z_n), 0.0, pink)
			_chevron(Vector3(lane_x, y, z_s), PI, lime)


func _chevron(pos: Vector3, yaw: float, mat: Material) -> void:
	# Two angled bars forming a ">" arrow pointing along +Z (rotated by yaw).
	for side in [-1.0, 1.0]:
		var bar := _box(Vector3(0.35, 0.02, 1.6), pos, mat)
		bar.rotation.y = yaw + side * 0.6
		bar.position += Vector3(sin(yaw) * 0, 0, 0)
		# Offset each bar sideways so they form a V/arrow shape.
		var offset := Vector3(cos(yaw) * side * 0.55, 0, -sin(yaw) * side * 0.55)
		bar.position += offset


# --- neon floor graffiti (scattered decals for density) ----------------------


func _build_floor_graffiti(_hw: float, hl: float) -> void:
	# Sparse, deliberate team marks only. Random splashes read as garbage pills.
	var y := 0.008
	_crown_mark(Vector3(0, y, hl - 6.0), _get_team_color(Team.TeamId.RIOT))
	_crown_mark(Vector3(0, y, -hl + 6.0), _get_team_color(Team.TeamId.BLITZ))


func _crown_mark(pos: Vector3, color: Color) -> void:
	# Simple 3-spike crown silhouette in neon, evoking the RR logo motif.
	var mat := ToonMaterials.neon(color, 0.7)
	_box(Vector3(2.2, 0.014, 0.3), pos, mat)
	for i in range(3):
		var spike := _box(Vector3(0.3, 0.014, 0.9), pos + Vector3((i - 1) * 0.8, 0, -0.5), mat)
		spike.rotation.y = 0.0


# --- walls ------------------------------------------------------------------


func _build_walls(hw: float, hl: float) -> void:
	var wall_h := 3.2
	var t := 0.4
	var wall_mat := ToonMaterials.toon(
		Color(ASPHALT.r * 0.7, ASPHALT.g * 0.7, ASPHALT.b * 0.8), 2.0, 0.15
	)
	var trim := 0.18

	# North (+Z, Riot end) and South (-Z, Blitz end) get team-colored neon trim.
	_wall_with_trim(
		Vector3(0, wall_h / 2, hl),
		Vector3(hw * 2, wall_h, t),
		_get_team_color(Team.TeamId.RIOT),
		wall_mat,
		trim,
		true
	)
	_wall_with_trim(
		Vector3(0, wall_h / 2, -hl),
		Vector3(hw * 2, wall_h, t),
		_get_team_color(Team.TeamId.BLITZ),
		wall_mat,
		trim,
		true
	)
	_wall_with_trim(
		Vector3(hw, wall_h / 2, 0), Vector3(t, wall_h, hl * 2), CYAN, wall_mat, trim, false
	)
	_wall_with_trim(
		Vector3(-hw, wall_h / 2, 0), Vector3(t, wall_h, hl * 2), CYAN, wall_mat, trim, false
	)
	_add_wall_signage(hw, hl, wall_h, t)


# Reference walls carry dense signage panels on the inner face.
func _add_wall_signage(hw: float, hl: float, wall_h: float, t: float) -> void:
	var accents: Array[Color] = [CYAN, RIOT_PINK, BLITZ_LIME, CHALK]
	var i := 0
	for x in range(-int(hw) + 4, int(hw) - 3, 6):
		var c := accents[i % accents.size()]
		i += 1
		_box(
			Vector3(2.4, 1.1, 0.08),
			Vector3(x, wall_h * 0.55, hl - t / 2 - 0.05),
			ToonMaterials.neon(c, 0.7)
		)
		_box(
			Vector3(2.4, 1.1, 0.08),
			Vector3(x, wall_h * 0.55, -hl + t / 2 + 0.05),
			ToonMaterials.neon(c, 0.7)
		)
	for z in range(-int(hl) + 4, int(hl) - 3, 6):
		var c2 := accents[i % accents.size()]
		i += 1
		_box(
			Vector3(0.08, 1.1, 2.4),
			Vector3(hw - t / 2 - 0.05, wall_h * 0.55, z),
			ToonMaterials.neon(c2, 0.7)
		)
		_box(
			Vector3(0.08, 1.1, 2.4),
			Vector3(-hw + t / 2 + 0.05, wall_h * 0.55, z),
			ToonMaterials.neon(c2, 0.7)
		)


func _wall_with_trim(
	pos: Vector3, size: Vector3, trim_color: Color, wall_mat: Material, trim: float, along_x: bool
) -> void:
	_box(size, pos, wall_mat)
	var trim_size: Vector3
	var trim_pos: Vector3
	if along_x:
		trim_size = Vector3(size.x, trim, size.z + 0.06)
		trim_pos = pos + Vector3(0, size.y / 2 + trim / 2, 0)
	else:
		trim_size = Vector3(size.x + 0.06, trim, size.z)
		trim_pos = pos + Vector3(0, size.y / 2 + trim / 2, 0)
	_box(trim_size, trim_pos, ToonMaterials.neon(trim_color, 0.8))


# --- lighting + sky ----------------------------------------------------------


func _setup_lighting() -> void:
	# Bright daytime key light with shadows for readable cel-style contrast.
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50, -35, 0)
	key.light_energy = 1.1
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 200.0
	add_child(key)

	# Soft cool fill from the opposite side.
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30, 145, 0)
	fill.light_energy = 0.35
	add_child(fill)

	var env := Environment.new()
	# Vibrant stadium sky: gradient from horizon haze to deep blue zenith.
	var sky := Sky.new()
	var proc := ProceduralSkyMaterial.new()
	proc.sky_top_color = SKY_TOP
	proc.sky_horizon_color = SKY_HORIZON
	proc.ground_bottom_color = Color(ASPHALT.r * 0.6, ASPHALT.g * 0.6, ASPHALT.b * 0.7)
	proc.ground_horizon_color = SKY_HORIZON
	sky.sky_material = proc
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 1.0
	# Light haze only: reference sky stays saturated blue to the horizon.
	env.fog_enabled = true
	env.fog_light_color = Color(0.45, 0.65, 0.85)
	env.fog_density = 0.0002
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true
	env.glow_intensity = 0.25
	env.glow_strength = 0.7
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	# Cloud layer: white semi-transparent boxes at high altitude.
	_add_clouds()


func _add_clouds() -> void:
	var cloud_mat := ToonMaterials.ink(Color(1, 1, 1, 0.6))
	for i in range(18):
		var cloud := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(randf_range(10, 20), randf_range(2.5, 5), randf_range(8, 14))
		cloud.mesh = box
		cloud.position = Vector3(
			randf_range(-160, 160), randf_range(22, 35), randf_range(-160, 160)
		)
		cloud.material_override = cloud_mat
		add_child(cloud)

	# --- additional arena detail: corner floodlight towers, jumbotron screens ---
	var hw := config.arena_half_width
	var hl := config.arena_half_length
	_add_floodlights(hw, hl)
	_add_jumbotron(hw, hl)


func _add_floodlights(hw: float, hl: float) -> void:
	# Four corner towers with floodlight arrays (reference: stadium atmosphere).
	var tower_mat := ToonMaterials.toon(Color("#3B3835"), 2.0, 0.2)
	var light_mat := ToonMaterials.neon(Color("#FFF4E0"), 0.9)
	for cx in [-hw - 8.0, hw + 8.0]:
		for cz in [-hl - 8.0, hl + 8.0]:
			# Tower shaft.
			var shaft := BoxMesh.new()
			shaft.size = Vector3(1.2, 18.0, 1.2)
			var inst := MeshInstance3D.new()
			inst.mesh = shaft
			inst.position = Vector3(cx, 9.0, cz)
			inst.material_override = tower_mat
			add_child(inst)
			# Light array at top.
			var array := BoxMesh.new()
			array.size = Vector3(3.5, 1.5, 0.8)
			var arr_inst := MeshInstance3D.new()
			arr_inst.mesh = array
			arr_inst.position = Vector3(cx, 18.5, cz)
			arr_inst.material_override = light_mat
			add_child(arr_inst)


func _add_jumbotron(hw: float, _hl: float) -> void:
	# Two large screens at mid-court (reference: stadium spectacle).
	var frame_mat := ToonMaterials.ink(INK)
	var screen_mat := ToonMaterials.neon(CYAN, 0.8)
	for side in [-1.0, 1.0]:
		var frame := BoxMesh.new()
		frame.size = Vector3(8.0, 5.0, 0.6)
		var frame_inst := MeshInstance3D.new()
		frame_inst.mesh = frame
		frame_inst.position = Vector3(side * (hw + 4.0), 12.0, 0)
		frame_inst.material_override = frame_mat
		add_child(frame_inst)
		var screen := BoxMesh.new()
		screen.size = Vector3(7.2, 4.2, 0.1)
		var screen_inst := MeshInstance3D.new()
		screen_inst.mesh = screen
		screen_inst.position = Vector3(side * (hw + 4.0), 12.0, side * 0.35)
		screen_inst.material_override = screen_mat
		add_child(screen_inst)
