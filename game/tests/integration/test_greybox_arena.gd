extends Node
## Greybox arena integration tests.
## Verifies arena geometry, zones, spawns and collision.

var config: GameConfig
var arena: GreyboxArena
var harness := AssertionHarness.new()


func _ready() -> void:
	print("=== Greybox Arena Tests ===")

	config = GameConfig.new()
	arena = GreyboxArena.new()
	arena.set_config(config)
	add_child(arena)

	# Wait for arena to build
	await get_tree().process_frame

	_test_arena_structure()
	_test_score_zones()
	_test_spawn_areas()
	_test_collision()
	_test_bounds()

	harness.print_summary()

	if harness.should_exit_success():
		get_tree().quit(0)
	else:
		get_tree().quit(1)


func _test_arena_structure() -> void:
	print("--- Arena Structure ---")

	harness.assert_bool("floor_exists", arena.is_node_in_arena("floor"))
	harness.assert_bool("north_wall_exists", arena.is_node_in_arena("NorthWall"))
	harness.assert_bool("south_wall_exists", arena.is_node_in_arena("SouthWall"))
	harness.assert_bool("east_wall_exists", arena.is_node_in_arena("EastWall"))
	harness.assert_bool("west_wall_exists", arena.is_node_in_arena("WestWall"))
	harness.assert_bool("center_marker_exists", arena.is_node_in_arena("center"))


func _test_score_zones() -> void:
	print("--- Score Zones ---")

	harness.assert_bool("riot_zone_exists", arena.is_node_in_arena("RiotZone"))
	harness.assert_bool("blitz_zone_exists", arena.is_node_in_arena("BlitzZone"))

	var riot_zone = arena.get_arena_node("RiotZone")
	var blitz_zone = arena.get_arena_node("BlitzZone")

	if riot_zone and blitz_zone:
		harness.assert_eq("riot_zone_position_z", riot_zone.position.z, config.zone_center_offset)
		harness.assert_eq("blitz_zone_position_z", blitz_zone.position.z, -config.zone_center_offset)
		harness.assert_bool("zones_symmetric", abs(riot_zone.position.z) == abs(blitz_zone.position.z))


func _test_spawn_areas() -> void:
	print("--- Spawn Areas ---")

	# Check all 10 spawn markers exist
	for i in range(5):
		harness.assert_bool("riot_spawn_%d_exists" % i, arena.is_node_in_arena("RiotSpawn%d" % i))
		harness.assert_bool("blitz_spawn_%d_exists" % i, arena.is_node_in_arena("BlitzSpawn%d" % i))

	# Check spawn positions are in correct halves
	var riot_spawn = arena.get_arena_node("RiotSpawn0")
	var blitz_spawn = arena.get_arena_node("BlitzSpawn0")

	if riot_spawn and blitz_spawn:
		harness.assert_bool("riot_spawns_negative_z", riot_spawn.position.z < 0)
		harness.assert_bool("blitz_spawns_positive_z", blitz_spawn.position.z > 0)


func _test_collision() -> void:
	print("--- Collision ---")

	# Check collision shapes exist as children
	var has_floor_collision = false
	var has_wall_collision = false

	for child in arena.get_children():
		if child is CollisionShape3D:
			if child.name == "FloorCollision":
				has_floor_collision = true
			elif child.name.ends_with("WallCollision"):
				has_wall_collision = true

	harness.assert_bool("floor_collision_exists", has_floor_collision)
	harness.assert_bool("wall_collision_exists", has_wall_collision)


func _test_bounds() -> void:
	print("--- Bounds ---")

	var floor_node = arena.get_arena_node("floor")
	if floor_node:
		var mesh = floor_node.mesh as PlaneMesh
		if mesh:
			harness.assert_eq("floor_width", mesh.size.x, config.arena_half_width * 2)
			harness.assert_eq("floor_length", mesh.size.y, config.arena_half_length * 2)


