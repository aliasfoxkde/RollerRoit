class_name GreyboxArena
extends Node3D
## Programmatic greybox arena geometry for testing and development.
## Symmetric layout with score zones, barriers, spawns and collision.

signal arena_ready

var config: GameConfig
var arena_nodes: Dictionary = {}


func _ready() -> void:
	if not config:
		config = GameConfig.new()
		config.validate()
	_build_arena()
	arena_ready.emit()


func set_config(cfg: GameConfig) -> void:
	config = cfg
	# Only rebuild now if already in the tree; _ready builds otherwise.
	if is_inside_tree():
		_build_arena()


func _build_arena() -> void:
	# Clear existing geometry immediately so rebuilds never double-build.
	for child in get_children():
		remove_child(child)
		child.free()
	arena_nodes.clear()

	if not config:
		return

	_build_floor()
	_build_walls()
	_build_score_zones()
	_build_spawn_areas()
	_build_center_marker()


func _build_floor() -> void:
	var floor_mesh = MeshInstance3D.new()
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(config.arena_half_width * 2, config.arena_half_length * 2)
	floor_mesh.mesh = mesh
	floor_mesh.name = "Floor"
	add_child(floor_mesh)
	arena_nodes["floor"] = floor_mesh

	# Add visual polish: grid lines for depth perception.
	var grid_material = StandardMaterial3D.new()
	grid_material.albedo_color = Color(0.15, 0.15, 0.18)
	grid_material.roughness = 0.8
	grid_material.metallic = 0.1
	floor_mesh.set_surface_override_material(0, grid_material)

	# Add collision
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = Vector3(config.arena_half_width * 2, 0.1, config.arena_half_length * 2)
	collision.shape = shape
	collision.name = "FloorCollision"
	add_child(collision)


func _build_walls() -> void:
	var wall_height = 3.0
	var wall_thickness = 0.5

	# North wall
	_create_wall(
		Vector3(0, wall_height / 2, -config.arena_half_length),
		Vector3(config.arena_half_width * 2, wall_height, wall_thickness),
		"NorthWall"
	)

	# South wall
	_create_wall(
		Vector3(0, wall_height / 2, config.arena_half_length),
		Vector3(config.arena_half_width * 2, wall_height, wall_thickness),
		"SouthWall"
	)

	# East wall
	_create_wall(
		Vector3(config.arena_half_width, wall_height / 2, 0),
		Vector3(wall_thickness, wall_height, config.arena_half_length * 2),
		"EastWall"
	)

	# West wall
	_create_wall(
		Vector3(-config.arena_half_width, wall_height / 2, 0),
		Vector3(wall_thickness, wall_height, config.arena_half_length * 2),
		"WestWall"
	)


func _create_wall(position: Vector3, size: Vector3, wall_name: String) -> void:
	var wall_mesh = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = size
	wall_mesh.mesh = mesh
	wall_mesh.position = position
	wall_mesh.name = wall_name
	add_child(wall_mesh)
	arena_nodes[wall_name] = wall_mesh

	# Add collision
	var collision = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	collision.position = position
	collision.name = wall_name + "Collision"
	add_child(collision)


func _build_score_zones() -> void:
	# Riot scores in positive Z zone
	_create_zone_marker(
		Vector3(0, 0.05, config.zone_center_offset),
		config.zone_radius,
		"RiotZone",
		Color(1, 0.18, 0.57, 0.3)
	)

	# Blitz scores in negative Z zone
	_create_zone_marker(
		Vector3(0, 0.05, -config.zone_center_offset),
		config.zone_radius,
		"BlitzZone",
		Color(0.72, 0.96, 0.17, 0.3)
	)


func _create_zone_marker(position: Vector3, radius: float, zone_name: String, color: Color) -> void:
	var zone_mesh = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = 0.1
	zone_mesh.mesh = mesh
	zone_mesh.position = position
	zone_mesh.name = zone_name
	add_child(zone_mesh)
	arena_nodes[zone_name] = zone_mesh

	# Add semi-transparent material
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	zone_mesh.material_override = mat


func _build_spawn_areas() -> void:
	for i in range(5):
		var riot_pos = ArenaRules.spawn_position(config, Team.TeamId.RIOT, i)
		_create_spawn_marker(Vector3(riot_pos.x, 0.05, riot_pos.z), "RiotSpawn%d" % i)
		var blitz_pos = ArenaRules.spawn_position(config, Team.TeamId.BLITZ, i)
		_create_spawn_marker(Vector3(blitz_pos.x, 0.05, blitz_pos.z), "BlitzSpawn%d" % i)


func _create_spawn_marker(position: Vector3, marker_name: String) -> void:
	var marker_mesh = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	mesh.size = Vector3(2, 0.1, 2)
	marker_mesh.mesh = mesh
	marker_mesh.position = position
	marker_mesh.name = marker_name
	add_child(marker_mesh)
	arena_nodes[marker_name] = marker_mesh

	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 0.2)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	marker_mesh.material_override = mat


func _build_center_marker() -> void:
	var center_mesh = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 2.0
	mesh.bottom_radius = 2.0
	mesh.height = 0.1
	center_mesh.mesh = mesh
	center_mesh.position = Vector3(0, 0.05, 0)
	center_mesh.name = "CenterMarker"
	add_child(center_mesh)
	arena_nodes["center"] = center_mesh

	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 0.5)
	center_mesh.material_override = mat


func get_arena_node(node_name: String) -> Node3D:
	return arena_nodes.get(node_name)


func is_node_in_arena(node_name: String) -> bool:
	return arena_nodes.has(node_name)
