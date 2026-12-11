extends Node

func _ready():
	print("=== Visual Layer Verification ===")
	
	# Check if GameRoot exists
	var game_root = get_node_or_null("/root/Match")
	if not game_root:
		print("ERROR: GameRoot not found")
		return
	
	print("✓ GameRoot found")
	
	# Check arena visuals
	if game_root.arena_visuals:
		print("✓ ArenaVisuals exists")
		print("  - Children: ", game_root.arena_visuals.get_children().size())
	else:
		print("✗ ArenaVisuals is null")
	
	# Check skater visuals
	print("✓ Skater visuals count: ", game_root.skater_visuals.size())
	if game_root.skater_visuals.size() > 0:
		var first = game_root.skater_visuals[0]
		print("  - First skater visual children: ", first.get_children().size())
		print("  - First skater position: ", game_root.skater_controllers[0].global_position)
	
	# Check ball visuals
	if game_root.ball_visuals:
		print("✓ BallVisuals exists")
		print("  - Children: ", game_root.ball_visuals.get_children().size())
	else:
		print("✗ BallVisuals is null")
	
	# Check camera
	if game_root.chase_camera:
		print("✓ ChaseCamera exists")
		print("  - Is current: ", game_root.chase_camera.is_current())
		print("  - Target: ", game_root.chase_camera.target)
		print("  - Position: ", game_root.chase_camera.global_position)
	else:
		print("✗ ChaseCamera is null")
	
	# Check input
	if game_root.player_input:
		print("✓ PlayerInput exists")
	else:
		print("✗ PlayerInput is null")
	
	print("=== Verification Complete ===")
