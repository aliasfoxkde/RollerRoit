extends Node
## Greybox arena integration tests.
## Verifies arena geometry, zones, spawns and collision.

var config: GameConfig
var arena: GreyboxArena
var tests_passed: int = 0
var tests_failed: int = 0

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
	
	print("")
	print("=== Test Summary ===")
	print("Passed: %d" % tests_passed)
	print("Failed: %d" % tests_failed)
	
	if tests_failed > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _test_arena_structure() -> void:
	print("--- Arena Structure ---")
	
	_assert_bool("floor_exists", arena.is_node_in_arena("floor"))
	_assert_bool("north_wall_exists", arena.is_node_in_arena("NorthWall"))
	_assert_bool("south_wall_exists", arena.is_node_in_arena("SouthWall"))
	_assert_bool("east_wall_exists", arena.is_node_in_arena("EastWall"))
	_assert_bool("west_wall_exists", arena.is_node_in_arena("WestWall"))
	_assert_bool("center_marker_exists", arena.is_node_in_arena("center"))

func _test_score_zones() -> void:
	print("--- Score Zones ---")
	
	_assert_bool("riot_zone_exists", arena.is_node_in_arena("RiotZone"))
	_assert_bool("blitz_zone_exists", arena.is_node_in_arena("BlitzZone"))
	
	var riot_zone = arena.get_arena_node("RiotZone")
	var blitz_zone = arena.get_arena_node("BlitzZone")
	
	if riot_zone and blitz_zone:
		_assert_eq("riot_zone_position_z", riot_zone.position.z, config.zone_center_offset)
		_assert_eq("blitz_zone_position_z", blitz_zone.position.z, -config.zone_center_offset)
		_assert_bool("zones_symmetric", abs(riot_zone.position.z) == abs(blitz_zone.position.z))

func _test_spawn_areas() -> void:
	print("--- Spawn Areas ---")
	
	# Check all 10 spawn markers exist
	for i in range(5):
		_assert_bool("riot_spawn_%d_exists" % i, arena.is_node_in_arena("RiotSpawn%d" % i))
		_assert_bool("blitz_spawn_%d_exists" % i, arena.is_node_in_arena("BlitzSpawn%d" % i))
	
	# Check spawn positions are in correct halves
	var riot_spawn = arena.get_arena_node("RiotSpawn0")
	var blitz_spawn = arena.get_arena_node("BlitzSpawn0")
	
	if riot_spawn and blitz_spawn:
		_assert_bool("riot_spawns_negative_z", riot_spawn.position.z < 0)
		_assert_bool("blitz_spawns_positive_z", blitz_spawn.position.z > 0)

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
	
	_assert_bool("floor_collision_exists", has_floor_collision)
	_assert_bool("wall_collision_exists", has_wall_collision)

func _test_bounds() -> void:
	print("--- Bounds ---")
	
	var floor_node = arena.get_arena_node("floor")
	if floor_node:
		var mesh = floor_node.mesh as PlaneMesh
		if mesh:
			_assert_eq("floor_width", mesh.size.x, config.arena_half_width * 2)
			_assert_eq("floor_length", mesh.size.y, config.arena_half_length * 2)

func _assert_bool(test_name: String, value: bool) -> void:
	if value:
		tests_passed += 1
		print("✓ %s" % test_name)
	else:
		tests_failed += 1
		print("✗ %s" % test_name)

func _assert_eq(test_name: String, actual, expected) -> void:
	if actual == expected:
		tests_passed += 1
		print("✓ %s: %s == %s" % [test_name, actual, expected])
	else:
		tests_failed += 1
		print("✗ %s: expected %s, got %s" % [test_name, expected, actual])
