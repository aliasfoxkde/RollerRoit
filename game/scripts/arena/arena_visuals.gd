class_name ArenaVisuals
extends Node3D
## Builds the styled arena: cel-shaded asphalt track, neon score zones, chalk
## markings, team-trimmed walls, track chevrons and a vibrant stadium sky.
## Palette from docs/art/art-bible.md; comic style via ToonMaterials helpers.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const ASPHALT := Color("#2E303C")
const CONCRETE := Color("#B9B4AA")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const CYAN := Color("#36D9F2")
const SKY_TOP := Color("#3E7CD6")
const SKY_HORIZON := Color("#A8D8F0")

var config: GameConfig
var _floor_mat: Material


func _ready() -> void:
	build_arena()


func set_config(cfg: GameConfig) -> void:
	config = cfg
	build_arena()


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


# --- floor ------------------------------------------------------------------

func _build_floor(hw: float, hl: float) -> void:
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

	# Center circle: chalk ring (outer disc + asphalt punch-out) + center dot.
	_disc(6.0, Vector3(0, y, 0), chalk)
	_disc(5.5, Vector3(0, y + 0.006, 0), _floor_mat)
	_disc(0.6, Vector3(0, y + 0.012, 0), chalk)

	# Sidelines and endlines.
	_box(Vector3(0.35, 0.02, hl * 2 - 1), Vector3(hw - 0.6, y, 0), chalk)
	_box(Vector3(0.35, 0.02, hl * 2 - 1), Vector3(-hw + 0.6, y, 0), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.35), Vector3(0, y, hl - 0.6), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.35), Vector3(0, y, -hl + 0.6), chalk)

	# Team-colored edge stripes along the sidelines (reference: pink/lime track
	# markings framing the dark asphalt).
	var stripe_y := 0.012
	_box(Vector3(0.5, 0.02, hl * 2 - 1), Vector3(hw - 1.6, stripe_y, 0), ToonMaterials.neon(RIOT_PINK, 0.5))
	_box(Vector3(0.5, 0.02, hl * 2 - 1), Vector3(-hw + 1.6, stripe_y, 0), ToonMaterials.neon(BLITZ_LIME, 0.5))


# --- score zones (neon bullseye) ---------------------------------------------

func _build_zones() -> void:
	# Riot attacks +Z (north), Blitz attacks -Z (south).
	_build_zone(Vector3(0, 0, config.zone_center_offset), RIOT_PINK, RIOT_DEEP, "RIOT ZONE")
	_build_zone(Vector3(0, 0, -config.zone_center_offset), BLITZ_LIME, BLITZ_DEEP, "BLITZ ZONE")


func _build_zone(center: Vector3, bright: Color, deep: Color, label_text: String) -> void:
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
	# Neon concentric bullseye: glowing boundary ring, deep base, glowing mid
	# ring, chalk center dot. Emissive so the zones read as neon signage.
	_disc(r + 0.4, center + Vector3(0, 0.010, 0), ToonMaterials.neon(bright, 0.9))
	_disc(r, center + Vector3(0, 0.016, 0), ToonMaterials.toon(deep, 2.0, 0.2))
	_disc(r * 0.66, center + Vector3(0, 0.022, 0), ToonMaterials.neon(bright, 0.7))
	_disc(r * 0.22, center + Vector3(0, 0.028, 0), ToonMaterials.neon(CHALK, 0.5))


# --- track chevrons (directional arrows toward each zone) --------------------

func _build_chevrons(hw: float, hl: float) -> void:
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

func _build_floor_graffiti(hw: float, hl: float) -> void:
	# Scattered neon paint splashes, arrows and team marks on the asphalt so the
	# floor reads as a lived-in underground derby court, not a blank slab.
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var palette := [RIOT_PINK, BLITZ_LIME, CYAN, Color("#FFB13D"), Color("#9B5DE5")]
	var y := 0.008
	# Paint splashes: flat neon discs of varying size.
	for i in range(26):
		var x := rng.randf_range(-hw + 4.0, hw - 4.0)
		var z := rng.randf_range(-hl + 4.0, hl - 4.0)
		var r := rng.randf_range(0.5, 1.6)
		var c: Color = palette[rng.randi_range(0, palette.size() - 1)]
		_disc(r, Vector3(x, y, z), ToonMaterials.neon(c, 0.35), 0.012)
	# Directional spray strokes: thin neon bars at random angles.
	for i in range(18):
		var x := rng.randf_range(-hw + 5.0, hw - 5.0)
		var z := rng.randf_range(-hl + 5.0, hl - 5.0)
		var c: Color = palette[rng.randi_range(0, palette.size() - 1)]
		var bar := _box(Vector3(rng.randf_range(1.5, 3.5), 0.012, 0.22), Vector3(x, y, z), ToonMaterials.neon(c, 0.4))
		bar.rotation.y = rng.randf_range(0, TAU)
	# Team crown marks near each end.
	_crown_mark(Vector3(0, y, hl - 6.0), RIOT_PINK)
	_crown_mark(Vector3(0, y, -hl + 6.0), BLITZ_LIME)


func _crown_mark(pos: Vector3, color: Color) -> void:
	# Simple 3-spike crown silhouette in neon, evoking the RR logo motif.
	var mat := ToonMaterials.neon(color, 0.7)
	_box(Vector3(2.2, 0.014, 0.3), pos, mat)
	for i in range(3):
		var spike := _box(Vector3(0.3, 0.014, 0.9), pos + Vector3((i - 1) * 0.8, 0, -0.5), mat)
		spike.rotation.y = 0.0


# --- walls ------------------------------------------------------------------

func _build_walls(hw: float, hl: float) -> void:
	var wall_h := 2.4
	var t := 0.35
	var wall_mat := ToonMaterials.toon(Color(ASPHALT.r * 0.7, ASPHALT.g * 0.7, ASPHALT.b * 0.8), 2.0, 0.15)
	var trim := 0.18

	# North (+Z, Riot end) and South (-Z, Blitz end) get team-colored neon trim.
	_wall_with_trim(Vector3(0, wall_h / 2, hl), Vector3(hw * 2, wall_h, t), RIOT_PINK, wall_mat, trim, true)
	_wall_with_trim(Vector3(0, wall_h / 2, -hl), Vector3(hw * 2, wall_h, t), BLITZ_LIME, wall_mat, trim, true)
	_wall_with_trim(Vector3(hw, wall_h / 2, 0), Vector3(t, wall_h, hl * 2), CYAN, wall_mat, trim, false)
	_wall_with_trim(Vector3(-hw, wall_h / 2, 0), Vector3(t, wall_h, hl * 2), CYAN, wall_mat, trim, false)


func _wall_with_trim(pos: Vector3, size: Vector3, trim_color: Color, wall_mat: Material, trim: float, along_x: bool) -> void:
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
	# Daytime haze: light blue fog so the skyline reads through the distance.
	env.fog_enabled = true
	env.fog_light_color = Color(0.72, 0.82, 0.92)
	env.fog_density = 0.0008
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)