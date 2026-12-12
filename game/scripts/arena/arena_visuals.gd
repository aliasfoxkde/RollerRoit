class_name ArenaVisuals
extends Node3D
## Visual arena built to the committed comp assets/source/arena-topdown.svg and
## the docs/art/art-bible.md palette. Visuals only: collision and gameplay
## geometry live in GreyboxArena and the test suites, which stay unchanged.

const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const RIOT := Color("#FF2E91")
const BLITZ := Color("#B7F52B")
const ASPHALT := Color("#25262D")
const CONCRETE := Color("#B9B4AA")
const SURROUND := Color("#202128")
const FLOOR := Color("#34343C")

var config: GameConfig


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

	# Surround apron beyond the boards, then the play floor.
	_add_box(Vector3(0, -0.2, 0), Vector3(hw * 4.0, 0.1, hl * 4.0), SURROUND)
	_add_box(Vector3(0, -0.05, 0), Vector3(hw * 2.0, 0.1, hl * 2.0), FLOOR)

	# Concrete board band around the floor edge with a chalk boundary line.
	var band := 2.0
	_add_box(Vector3(0, 0.01, hl - band * 0.5), Vector3(hw * 2.0, 0.02, band), CONCRETE)
	_add_box(Vector3(0, 0.01, -hl + band * 0.5), Vector3(hw * 2.0, 0.02, band), CONCRETE)
	_add_box(Vector3(hw - band * 0.5, 0.01, 0), Vector3(band, 0.02, hl * 2.0), CONCRETE)
	_add_box(Vector3(-hw + band * 0.5, 0.01, 0), Vector3(band, 0.02, hl * 2.0), CONCRETE)
	var line_inset := band + 0.3
	_add_box(Vector3(0, 0.02, hl - line_inset), Vector3(hw * 2.0 - line_inset * 2.0, 0.02, 0.3), CHALK)
	_add_box(Vector3(0, 0.02, -hl + line_inset), Vector3(hw * 2.0 - line_inset * 2.0, 0.02, 0.3), CHALK)
	_add_box(Vector3(hw - line_inset, 0.02, 0), Vector3(0.3, 0.02, hl * 2.0 - line_inset * 2.0), CHALK)
	_add_box(Vector3(-hw + line_inset, 0.02, 0), Vector3(0.3, 0.02, hl * 2.0 - line_inset * 2.0), CHALK)

	# Walls: ink boards with a chalk top stripe.
	var wall_height := 2.0
	_add_box(Vector3(0, wall_height * 0.5, hl + 0.15), Vector3(hw * 2.0 + 0.6, wall_height, 0.3), INK)
	_add_box(Vector3(0, wall_height + 0.06, hl + 0.15), Vector3(hw * 2.0 + 0.6, 0.12, 0.3), CHALK)
	_add_box(Vector3(0, wall_height * 0.5, -hl - 0.15), Vector3(hw * 2.0 + 0.6, wall_height, 0.3), INK)
	_add_box(Vector3(0, wall_height + 0.06, -hl - 0.15), Vector3(hw * 2.0 + 0.6, 0.12, 0.3), CHALK)
	_add_box(Vector3(hw + 0.15, wall_height * 0.5, 0), Vector3(0.3, wall_height, hl * 2.0), INK)
	_add_box(Vector3(hw + 0.15, wall_height + 0.06, 0), Vector3(0.3, 0.12, hl * 2.0), CHALK)
	_add_box(Vector3(-hw - 0.15, wall_height * 0.5, 0), Vector3(0.3, wall_height, hl * 2.0), INK)
	_add_box(Vector3(-hw - 0.15, wall_height + 0.06, 0), Vector3(0.3, 0.12, hl * 2.0), CHALK)

	# Dashed center line along X.
	var dash := 2.5
	var gap := 1.5
	var count := int((hw * 2.0 - 6.0) / (dash + gap))
	var start_x := -(count - 1) * (dash + gap) * 0.5
	for i in range(count):
		_add_box(
			Vector3(start_x + i * (dash + gap), 0.02, 0),
			Vector3(dash, 0.02, 0.35), CHALK
		)

	# Center circle: chalk ring, asphalt fill, blitz dot.
	_add_cylinder(Vector3(0, 0.02, 0), 3.4, 0.02, CHALK)
	_add_cylinder(Vector3(0, 0.03, 0), 3.0, 0.04, ASPHALT)
	_add_cylinder(Vector3(0, 0.04, 0), 0.8, 0.06, BLITZ)

	# Dashed team-colored oval ring around the center, per the comp.
	_add_dashed_oval(hw * 0.62, hl * 0.5, RIOT)

	# Score zones: team tint, team ring, world-space label.
	_add_zone(Vector3(0, 0, config.zone_center_offset), RIOT, "RIOT ZONE")
	_add_zone(Vector3(0, 0, -config.zone_center_offset), BLITZ, "BLITZ ZONE")

	_setup_lighting()


func _add_box(position: Vector3, size: Vector3, color: Color, alpha: float = 1.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _mat(color, alpha)
	add_child(instance)


func _add_cylinder(position: Vector3, radius: float, height: float, color: Color, alpha: float = 1.0) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.material_override = _mat(color, alpha)
	add_child(instance)


func _add_dashed_oval(rx: float, rz: float, color: Color) -> void:
	var segments := 40
	for i in range(segments):
		if i % 2 == 1:
			continue
		var a := TAU * float(i) / float(segments)
		var pos := Vector3(cos(a) * rx, 0.02, sin(a) * rz)
		# Tangent direction of the ellipse at this angle.
		var tangent := Vector3(-rx * sin(a), 0, rz * cos(a))
		var yaw := atan2(-tangent.z, tangent.x)
		var mesh := BoxMesh.new()
		mesh.size = Vector3(1.8, 0.02, 0.45)
		var instance := MeshInstance3D.new()
		instance.mesh = mesh
		instance.position = pos
		instance.rotation.y = yaw
		instance.material_override = _mat(color)
		add_child(instance)


func _add_zone(center: Vector3, color: Color, label_text: String) -> void:
	# Translucent tint disc plus a solid team-colored ring edge, per the comp.
	_add_cylinder(Vector3(center.x, 0.02, center.z), config.zone_radius + 0.25, 0.02, color, 0.30)
	var ring := TorusMesh.new()
	ring.outer_radius = config.zone_radius + 0.25
	ring.inner_radius = config.zone_radius
	ring.ring_segments = 64
	var ring_instance := MeshInstance3D.new()
	ring_instance.mesh = ring
	ring_instance.position = Vector3(center.x, 0.06, center.z)
	ring_instance.material_override = _mat(color)
	add_child(ring_instance)
	var label := Label3D.new()
	label.text = label_text
	label.font_size = 48
	label.modulate = CHALK
	label.outline_size = 8
	label.outline_modulate = INK
	label.position = Vector3(center.x, 3.4, center.z)
	label.rotation_degrees = Vector3(-90, 0, 0)
	add_child(label)


func _mat(color: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, alpha)
	if alpha < 1.0:
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return mat


func _setup_lighting() -> void:
	var dir_light := DirectionalLight3D.new()
	dir_light.rotation_degrees = Vector3(-50, -35, 0)
	dir_light.light_energy = 1.4
	add_child(dir_light)

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = SURROUND
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#2A2B33")
	env.ambient_light_energy = 0.7
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)