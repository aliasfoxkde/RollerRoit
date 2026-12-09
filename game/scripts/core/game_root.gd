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
var hud: HudPresenter
var chase_camera: ChaseCamera

func _ready() -> void:
	_setup_config()
	_setup_systems()
	_setup_arena()
	_setup_skaters()
	_setup_ui()
	_connect_systems()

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
	# Arena geometry would be instantiated here
	# For now, using programmatic arena from ArenaRules
	pass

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

func _setup_ui() -> void:
	hud = HudPresenter.new()
	hud.set_match_director(match_director)
	add_child(hud)
	
	chase_camera = ChaseCamera.new()
	add_child(chase_camera)

func _connect_systems() -> void:
	# Wire ball controller to match director
	# Wire contact resolver to skater controllers
	# Wire AI brains to skater controllers
	pass

func _process(delta: float) -> void:
	# Update AI for all skaters
	for player_id in skater_brains:
		var brain = skater_brains[player_id]
		var controller = skater_controllers[player_id]
		brain.delta = delta
		brain.update_ai(controller.get_data(), ball_controller.get_data(), _get_all_skater_data())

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
