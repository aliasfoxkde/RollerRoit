class_name ArenaVisuals
extends Node3D
## Builds the styled arena: asphalt floor, court markings, team-colored score
## zones, trimmed walls and dramatic lighting. Palette from docs/art/art-bible.md.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const ASPHALT := Color("#25262D")
const CONCRETE := Color("#B9B4AA")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const CYAN := Color("#36D9F2")

var config: GameConfig
var _floor_mat: StandardMaterial3D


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

	_floor_mat = _mat(ASPHALT)
	_build_floor(hw, hl)
	_build_markings(hw, hl)
	_build_zones()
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


func _box(size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	add_child(inst)
	return inst


func _disc(radius: float, pos: Vector3, mat: StandardMaterial3D, height := 0.02) -> MeshInstance3D:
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
	# Playing surface (asphalt) with a concrete apron border.
	_box(Vector3(hw * 2, 0.2, hl * 2), Vector3(0, -0.1, 0), _floor_mat)
	var apron := _mat(CONCRETE)
	apron.albedo_color = Color(CONCRETE.r * 0.55, CONCRETE.g * 0.55, CONCRETE.b * 0.55)
	# Apron strips just outside the walls.
	_box(Vector3(hw * 2 + 6, 0.15, 3), Vector3(0, -0.12, hl + 1.8), apron)
	_box(Vector3(hw * 2 + 6, 0.15, 3), Vector3(0, -0.12, -hl - 1.8), apron)
	_box(Vector3(3, 0.15, hl * 2), Vector3(hw + 1.8, -0.12, 0), apron)
	_box(Vector3(3, 0.15, hl * 2), Vector3(-hw - 1.8, -0.12, 0), apron)


# --- court markings ---------------------------------------------------------

func _build_markings(hw: float, hl: float) -> void:
	var chalk := _mat(CHALK)
	chalk.albedo_color = Color(CHALK.r, CHALK.g, CHALK.b, 0.85)
	var y := 0.011

	# Halfway line (center), split around the center circle.
	_box(Vector3(hw - 6.0, 0.02, 0.35), Vector3(-(hw + 6.0) / 2.0, y, 0), chalk)
	_box(Vector3(hw - 6.0, 0.02, 0.35), Vector3((hw + 6.0) / 2.0, y, 0), chalk)

	# Center circle: chalk ring (outer disc + asphalt punch-out).
	_disc(6.0, Vector3(0, y, 0), chalk)
	_disc(5.5, Vector3(0, y + 0.006, 0), _floor_mat)
	# Center dot.
	_disc(0.6, Vector3(0, y + 0.012, 0), chalk)

	# Sidelines and endlines.
	_box(Vector3(0.35, 0.02, hl * 2 - 1), Vector3(hw - 0.6, y, 0), chalk)
	_box(Vector3(0.35, 0.02, hl * 2 - 1), Vector3(-hw + 0.6, y, 0), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.35), Vector3(0, y, hl - 0.6), chalk)
	_box(Vector3(hw * 2 - 1, 0.02, 0.35), Vector3(0, y, -hl + 0.6), chalk)

	# Lane hash marks leading to each zone.
	var hash_mat := _mat(CHALK)
	hash_mat.albedo_color = Color(CHALK.r, CHALK.g, CHALK.b, 0.4)
	for i in range(-2, 3):
		if i == 0:
			continue
		var x := float(i) * 8.0
		_box(Vector3(0.3, 0.02, 10.0), Vector3(x, y, config.zone_center_offset - config.zone_radius - 6.0), hash_mat)
		_box(Vector3(0.3, 0.02, 10.0), Vector3(x, y, -config.zone_center_offset + config.zone_radius + 6.0), hash_mat)


# --- score zones -------------------------------------------------------------

func _build_zones() -> void:
	# Riot attacks +Z (north), Blitz attacks -Z (south).
	_build_zone(Vector3(0, 0, config.zone_center_offset), RIOT_PINK, RIOT_DEEP)
	_build_zone(Vector3(0, 0, -config.zone_center_offset), BLITZ_LIME, BLITZ_DEEP)


func _build_zone(center: Vector3, bright: Color, deep: Color) -> void:
	var r := config.zone_radius
	# Concentric bullseye, opaque so no muddying: bright boundary ring, deep base,
	# bright mid ring, chalk center dot (each disc covers the one below except its rim).
	_disc(r + 0.4, center + Vector3(0, 0.010, 0), _mat(bright))
	_disc(r, center + Vector3(0, 0.016, 0), _mat(deep))
	_disc(r * 0.66, center + Vector3(0, 0.022, 0), _mat(bright))
	_disc(r * 0.22, center + Vector3(0, 0.028, 0), _mat(CHALK))


# --- walls ------------------------------------------------------------------

func _build_walls(hw: float, hl: float) -> void:
	var wall_h := 2.4
	var t := 0.35
	var wall_mat := _mat(Color(ASPHALT.r * 0.7, ASPHALT.g * 0.7, ASPHALT.b * 0.75))
	var trim := 0.18

	# North (+Z, Riot end) and South (-Z, Blitz end) get team-colored trim.
	_wall_with_trim(Vector3(0, wall_h / 2, hl), Vector3(hw * 2, wall_h, t), RIOT_PINK, wall_mat, trim, true)
	_wall_with_trim(Vector3(0, wall_h / 2, -hl), Vector3(hw * 2, wall_h, t), BLITZ_LIME, wall_mat, trim, true)
	_wall_with_trim(Vector3(hw, wall_h / 2, 0), Vector3(t, wall_h, hl * 2), CYAN, wall_mat, trim, false)
	_wall_with_trim(Vector3(-hw, wall_h / 2, 0), Vector3(t, wall_h, hl * 2), CYAN, wall_mat, trim, false)


func _wall_with_trim(pos: Vector3, size: Vector3, trim_color: Color, wall_mat: StandardMaterial3D, trim: float, along_x: bool) -> void:
	_box(size, pos, wall_mat)
	var trim_size: Vector3
	var trim_pos: Vector3
	if along_x:
		trim_size = Vector3(size.x, trim, size.z + 0.06)
		trim_pos = pos + Vector3(0, size.y / 2 + trim / 2, 0)
	else:
		trim_size = Vector3(size.x + 0.06, trim, size.z)
		trim_pos = pos + Vector3(0, size.y / 2 + trim / 2, 0)
	_box(trim_size, trim_pos, _mat(trim_color))


# --- lighting ---------------------------------------------------------------

func _setup_lighting() -> void:
	# Strong key light with shadows for readable cel-style contrast.
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50, -35, 0)
	key.light_energy = 1.6
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 200.0
	add_child(key)

	# Soft cool fill from the opposite side.
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-30, 145, 0)
	fill.light_energy = 0.35
	add_child(fill)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = INK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.45, 0.47, 0.55)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_light_color = Color(0.08, 0.08, 0.11)
	env.fog_density = 0.004
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)