class_name ArenaVisuals
extends Node3D
## Builds visual arena geometry: floor, walls, zones, lighting.

var config: GameConfig


func _ready() -> void:
	build_arena()


func set_config(cfg: GameConfig) -> void:
	config = cfg
	build_arena()


func build_arena() -> void:
	if not config:
		return

	# Clear existing children
	for child in get_children():
		child.queue_free()

	var half_width = config.arena_half_width
	var half_length = config.arena_half_length

	# Floor
	var floor_mesh = BoxMesh.new()
	floor_mesh.size = Vector3(half_width * 2, 0.2, half_length * 2)
	var floor_instance = MeshInstance3D.new()
	floor_instance.mesh = floor_mesh
	floor_instance.position = Vector3(0, -0.1, 0)
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color(0.3, 0.3, 0.35)
	floor_instance.material_override = floor_mat
	add_child(floor_instance)

	# Walls (4 sides)
	var wall_height = 2.0
	var wall_thickness = 0.3

	# North wall (+Z)
	_create_wall(
		Vector3(0, wall_height / 2, half_length),
		Vector3(half_width * 2, wall_height, wall_thickness)
	)
	# South wall (-Z)
	_create_wall(
		Vector3(0, wall_height / 2, -half_length),
		Vector3(half_width * 2, wall_height, wall_thickness)
	)
	# East wall (+X)
	_create_wall(
		Vector3(half_width, wall_height / 2, 0),
		Vector3(wall_thickness, wall_height, half_length * 2)
	)
	# West wall (-X)
	_create_wall(
		Vector3(-half_width, wall_height / 2, 0),
		Vector3(wall_thickness, wall_height, half_length * 2)
	)

	# Score zones (circles on floor)
	_create_zone(
		Vector3(0, 0.05, config.zone_center_offset), config.zone_radius, Color(1, 0, 0.4, 0.3)
	)  # Riot zone (magenta)
	_create_zone(
		Vector3(0, 0.05, -config.zone_center_offset), config.zone_radius, Color(0.4, 1, 0.2, 0.3)
	)  # Blitz zone (lime)

	# Center line
	_create_wall(Vector3(0, 0.05, 0), Vector3(half_width * 2, 0.1, 0.2), Color(1, 1, 1, 0.5))

	# Lighting
	_setup_lighting()


func _create_wall(position: Vector3, size: Vector3, color: Color = Color(0.5, 0.5, 0.55)) -> void:
	var mesh = BoxMesh.new()
	mesh.size = size
	var instance = MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	instance.material_override = mat
	add_child(instance)


func _create_zone(position: Vector3, radius: float, color: Color) -> void:
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.1
	var instance = MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	instance.material_override = mat
	add_child(instance)


func _setup_lighting() -> void:
	# Directional light (sun)
	var dir_light = DirectionalLight3D.new()
	dir_light.rotation_degrees = Vector3(-45, -30, 0)
	dir_light.light_energy = 1.2
	add_child(dir_light)

	# Ambient light
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.1, 0.1, 0.15)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.4, 0.4, 0.5)
	env.ambient_light_energy = 0.6
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
