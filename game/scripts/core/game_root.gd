class_name GameRoot
extends Node
## Composition root: creates and wires all game systems.
## Lifecycle: setup -> kickoff -> match -> result -> restart.

var config: GameConfig
var match_director: MatchDirector
var arena_rules: ArenaRules
var contact_resolver: ContactResolver
var team_coordinator: TeamCoordinator
var ball_controller: BallController
var skater_controllers: Dictionary = {}  # player_id -> SkaterController
var skater_brains: Dictionary = {}  # player_id -> SkaterBrain
var skater_visuals: Dictionary = {}  # player_id -> SkaterVisuals
var hud: HudPresenter
var chase_camera: ChaseCamera
var arena_visuals: ArenaVisuals
var ball_visuals: BallVisuals
var player_input: PlayerInput

func _ready() -> void:
	_setup_config()
	_setup_systems()
	_setup_arena()
	_setup_skaters()
	_setup_ui()
	_setup_input()
	_connect_systems()
	_position_skaters()

func _setup_config() -> void:
	config = GameConfig.new()
	config.validate()

func _setup_systems() -> void:
	match_director = MatchDirector.new()
	match_director.config = config
	add_child(match_director)
	
	arena_rules = ArenaRules.new()
	arena_rules.set_config(config)
	add_child(arena_rules)
	
	contact_resolver = ContactResolver.new()
	contact_resolver.set_config(config)
	add_child(contact_resolver)
	
	team_coordinator = TeamCoordinator.new()
	team_coordinator.set_config(config)
	add_child(team_coordinator)
	
	ball_controller = BallController.new()
	ball_controller.set_config(config)
	add_child(ball_controller)

func _setup_arena() -> void:
	arena_visuals = ArenaVisuals.new()
	arena_visuals.set_config(config)
	add_child(arena_visuals)

func _setup_skaters() -> void:
	# Create 10 skater controllers and brains
	for i in range(10):
		var controller = SkaterController.new()
		controller.skater_id = i
		controller.team_id = i if i < 5 else 1  # 0-4 Riot, 5-9 Blitz
		controller.set_config(config)
		add_child(controller)
		skater_controllers[i] = controller
		
		var brain = SkaterBrain.new()
		brain.skater_id = i
		brain.team_id = controller.team_id
		brain.set_config(config)
		brain.set_coordinator(team_coordinator)
		add_child(brain)
		skater_brains[i] = brain
		
		# Add visual representation
		var visuals = SkaterVisuals.new()
		visuals.skater_id = i
		visuals.team_id = controller.team_id
		controller.add_child(visuals)
		skater_visuals[i] = visuals

func _setup_ui() -> void:
	hud = HudPresenter.new()
	hud.set_match_director(match_director)
	add_child(hud)
	
	# Ball visuals
	ball_visuals = BallVisuals.new()
	add_child(ball_visuals)
	
	chase_camera = ChaseCamera.new()
	add_child(chase_camera)
	# Camera follows player skater (id 0)
	chase_camera.set_target(skater_controllers[0])
	chase_camera.make_current()

func _setup_input() -> void:
	player_input = PlayerInput.new()
	add_child(player_input)
	player_input.set_target(skater_controllers[0], chase_camera)

func _position_skaters() -> void:
	# Position skaters at spawn locations
	for i in range(10):
		var controller = skater_controllers[i]
		var spawn_pos = _get_spawn_position(i)
		controller.global_position = spawn_pos

func _get_spawn_position(skater_id: int) -> Vector3:
	var team_id = skater_id if skater_id < 5 else 1
	var index_in_team = skater_id if skater_id < 5 else skater_id - 5
	
	var z_offset = -config.arena_half_length + 5.0 if team_id == Team.TeamId.RIOT else config.arena_half_length - 5.0
	var x_offset = (index_in_team - 2) * 3.0
	
	return Vector3(x_offset, 0, z_offset)

func _connect_systems() -> void:
	# Systems are wired through the update loop in _process()
	# AI brains receive updates via update_ai() calls
	# Ball and contact events are handled by their respective controllers
	pass

func _process(delta: float) -> void:
	# Update AI for all skaters
	for player_id in skater_brains:
		var brain = skater_brains[player_id]
		var controller = skater_controllers[player_id]
		brain.delta = delta
		brain.update_ai(controller.get_data(), ball_controller.get_data(), _get_all_skater_data())

	# Apply AI target positions to skater controllers (except player skater 0)
	for player_id in range(1, 10):
		var brain = skater_brains[player_id]
		var controller = skater_controllers[player_id]
		var target_pos = brain.get_target_position()
		if target_pos != Vector3.ZERO:
			var direction = (target_pos - controller.global_position).normalized()
			controller.input_direction = Vector2(direction.x, direction.z)

	# Update visuals
	for player_id in skater_visuals:
		var controller = skater_controllers[player_id]
		var visuals = skater_visuals[player_id]
		visuals.update_visuals(controller.global_position, controller.data.facing)

	# Update ball visual
	var ball_data = ball_controller.get_data()
	ball_visuals.update_position(ball_data.position)

func _get_all_skater_data() -> Dictionary:
	var result = {}
	for player_id in skater_controllers:
		result[player_id] = skater_controllers[player_id].get_data()
	return result

func restart_match() -> void:
	# Reset all systems for new match
	match_director._reset_for_kickoff()
	ball_controller.reset_ball()
	team_coordinator.clear_assignments()
