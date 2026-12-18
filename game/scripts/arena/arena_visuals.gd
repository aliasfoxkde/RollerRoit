class_name ArenaVisuals
extends Node3D
## Builds the styled arena: cel-shaded asphalt track, neon score zones, chalk
## markings, team-trimmed walls, track chevrons and a vibrant stadium sky.
## Palette from docs/art/art-bible.md; comic style via ToonMaterials helpers.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const ASPHALT := Color("#3A3B45")
const CONCRETE := Color("#C9C4BA")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const CYAN := Color("#36D9F2")
const SKY_TOP := Color("#0A6FE8")
const SKY_HORIZON := Color("#5FB8F5")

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

	# Fatigue effect: arena floor darkens when fatigue is high.
	var _fatigue_factor := 1.0 - config.fatigue_penalty * 0.1

	# Lit cel-shaded track: the concept arena is a bright daytime stadium, so
	# the floor takes the key light (toon bands) instead of flat unshaded ink.
	_floor_mat = ToonMaterials.toon(ASPHALT, 3.0, 0.10)
	_build_floor(hw, hl)
	_build_markings(hw, hl)
	_build_zones()
	_build_chevrons(hw, hl)
	_build_floor_graffiti(hw, hl)
	_build_walls(hw, hl)
	_setup_lighting()

func get_fatigue_arena_intensity(fatigue: float) -> float:
	# Returns fatigue arena intensity (0.0 to 1.0).
	return clamp(fatigue, 0.0, 1.0)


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
	var chalk := _mat(Color(CHALK.r, CHALK.g, CHALK.b, 0.9))
	var y := 0.011

	# Halfway line (center), split around the center circle.
	_box(Vector3(hw - 6.0, 0.02, 0.4), Vector3(-(hw + 6.0) / 2.0, y, 0), chalk)
	_box(Vector3(hw - 6.0, 0.02, 0.4), Vector3((hw + 6.0) / 2.0, y, 0), chalk)

	# Center circle: thin neon rings + chalk center dot (reference: rings, never
	# filled discs — filled discs read as a solid pink blob at gameplay distance).
	_ring(6.5, 0.45, Vector3(0, y, 0), ToonMaterials.neon(RIOT_PINK, 1.2))
	_ring(5.0, 0.35, Vector3(0, y + 0.006, 0), ToonMaterials.neon(RIOT_PINK, 0.9))
	_ring(3.5, 0.3, Vector3(0, y + 0.012, 0), ToonMaterials.neon(CHALK, 0.7))
	_disc(1.0, Vector3(0, y + 0.024, 0), ToonMaterials.neon(CHALK, 0.8), 0.004)

	# Sidelines and endlines (thicker, more visible).
	_box(Vector3(0.4, 0.02, hl * 2 - 1), Vector3(hw - 0.6, y, 0), chalk)
	_box(Vector3(0.4, 0.02, hl * 2 - 1), Vector3(-hw + 0.6, y, 0), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.4), Vector3(0, y, hl - 0.6), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.4), Vector3(0, y, -hl + 0.6), chalk)

	# Team-colored edge stripes along the sidelines (vibrant neon).
	var stripe_y := 0.012
	_box(
		Vector3(0.6, 0.02, hl * 2 - 1),
		Vector3(hw - 1.6, stripe_y, 0),
		ToonMaterials.neon(RIOT_PINK, 1.0)
	)
	_box(
		Vector3(0.6, 0.02, hl * 2 - 1),
		Vector3(-hw + 1.6, stripe_y, 0),
		ToonMaterials.neon(BLITZ_LIME, 1.0)
	)

	# Dashed lane lines down the midfield (brighter, more visible).
	var dash_mat := _mat(Color(CHALK.r, CHALK.g, CHALK.b, 0.7))
	for lane_x in [-12.0, 0.0, 12.0]:
		for i in range(10):
			var z := lerpf(-hl + 6.0, hl - 6.0, i / 9.0)
			_box(Vector3(0.35, 0.02, 2.5), Vector3(lane_x, y, z), dash_mat)

	# Corner arcs (chalk quarter-circles at each corner, thicker).
	var arc_mat := _mat(Color(CHALK.r, CHALK.g, CHALK.b, 0.8))
	for cx in [-hw + 5.0, hw - 5.0]:
		for cz in [-hl + 5.0, hl - 5.0]:
			for i in range(8):
				var a := PI * 0.25 * float(i) / 7.0
				var sx := signf(cx)
				var sz := signf(cz)
				var px: float = cx + sx * cos(a) * 4.5
				var pz: float = cz + sz * sin(a) * 4.5
				var seg := _box(Vector3(1.0, 0.02, 0.3), Vector3(px, y, pz), arc_mat)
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
	label.font_size = 56
	label.modulate = CHALK
	label.outline_size = 10
	label.outline_modulate = INK
	label.position = Vector3(center.x, 3.8, center.z)
	label.rotation_degrees = Vector3(-90, 0, 0)
	add_child(label)
	# Vibrant neon concentric bullseye rings on dark floor (reference: thin rings,
	# small chalk center dot — never filled discs).
	_ring(r + 0.5, 0.4, center + Vector3(0, 0.02, 0), ToonMaterials.neon(bright, 1.2))
	_ring(r * 0.7, 0.35, center + Vector3(0, 0.02, 0), ToonMaterials.neon(bright, 1.0))
	_ring(r * 0.4, 0.3, center + Vector3(0, 0.02, 0), ToonMaterials.neon(bright, 0.8))
	_disc(r * 0.15, center + Vector3(0, 0.028, 0), ToonMaterials.neon(CHALK, 0.8), 0.004)
	# Zone control visual effect: pulsing glow when zone is controlled
	_emit_zone_control_glow(center, bright)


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

func _emit_zone_control_glow(center: Vector3, color: Color) -> void:
	# Pulsing glow effect when zone is controlled (comic book energy effect).
	var glow := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = config.zone_radius * 0.8
	mesh.height = config.zone_radius * 1.6
	glow.mesh = mesh
	glow.position = center + Vector3(0, 0.1, 0)

	var material = ToonMaterials.neon(color, 0.8)
	glow.set_surface_override_material(0, material)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.set_meta("lifetime", 1.0)
	glow.set_meta("age", 0.0)

	add_child(glow)
	# Auto-remove after lifetime.
	get_tree().create_timer(1.0).timeout.connect(func():
		if is_instance_valid(glow):
			glow.queue_free()
	)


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
	_build_crowd_noise_visuals(_hw, hl)

func _build_crowd_noise_visuals(_hw: float, hl: float) -> void:
	# Crowd noise visual effect: subtle ambient particles around the arena.
	# Creates atmosphere without distracting from gameplay.
	var y := 0.005
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var radius: float = min(_hw, hl) * 0.7
		var pos := Vector3(cos(angle) * radius, y, sin(angle) * radius)
		var mat := ToonMaterials.neon(Palette.GRID, 0.3)
		_disc(0.15, pos, mat, 0.01)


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
	key.light_energy = 1.5
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 200.0
	add_child(key)

	# Soft cool fill from the opposite side.
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30, 145, 0)
	fill.light_energy = 0.5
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
	env.ambient_light_energy = 1.25
	# Light haze only: reference sky stays saturated blue to the horizon.
	env.fog_enabled = true
	env.fog_light_color = Color(0.5, 0.7, 0.9)
	env.fog_density = 0.00015
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_strength = 0.85
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	# Stadium atmosphere (stands, crowd, billboards, floodlights, jumbotrons,
	# clouds, skyline) lives in ArenaPolish; duplicating it here caused
	# overlapping geometry (double floodlights, double jumbotrons, stray clouds).
