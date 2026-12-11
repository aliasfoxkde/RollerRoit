class_name TeamCoordinator
extends Node
## Team tactics and AI assignment coordination.
## Prevents clustering, assigns roles, manages defensive marks.

var config: GameConfig
var rng: RandomNumberGenerator

signal assignment_updated(player_id: int, new_role: String)

var _primary_challenger: Dictionary = {}  # team_id -> player_id
var _defensive_marks: Dictionary = {}  # player_id -> target_player_id

func _ready() -> void:
	rng = RandomNumberGenerator.new()
	rng.seed = 54321

func set_config(cfg: GameConfig) -> void:
	config = cfg

func assign_roles(team: Team, skaters: Dictionary, ball_carrier_id: int) -> void:
	## Assign tactical roles to prevent clustering.
	## One primary challenger, others support or defend.
	
	var players = team.players.duplicate()
	# Use seeded RNG for deterministic shuffle
	var shuffled = []
	var remaining = players.duplicate()
	while not remaining.is_empty():
		var idx = rng.randi_range(0, remaining.size() - 1)
		shuffled.append(remaining[idx])
		remaining.remove_at(idx)
	players = shuffled
	
	# First player becomes primary challenger if not carrying ball
	var primary = -1
	for player_id in players:
		if player_id != ball_carrier_id:
			primary = player_id
			break
	
	if primary != -1:
		_primary_challenger[team.id] = primary
		assignment_updated.emit(primary, "primary_challenger")
	
	# Remaining players: support or defend
	for player_id in players:
		if player_id == primary or player_id == ball_carrier_id:
			continue
		
		# Simple logic: assign to defend nearest opponent
		var nearest_opponent = _find_nearest_opponent(player_id, skaters, team.id)
		if nearest_opponent != -1:
			_defensive_marks[player_id] = nearest_opponent
			assignment_updated.emit(player_id, "defend_" + str(nearest_opponent))

func _find_nearest_opponent(player_id: int, skaters: Dictionary, team_id: int) -> int:
	var player = skaters.get(player_id)
	if not player:
		return -1
	
	var nearest_id = -1
	var nearest_dist = INF
	
	for other_id in skaters:
		var other = skaters[other_id]
		if other.team_id == team_id:
			continue  # Skip teammates
		
		var dist = player.position.distance_to(other.position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest_id = other_id
	
	return nearest_id

func get_primary_challenger(team_id: int) -> int:
	return _primary_challenger.get(team_id, -1)

func get_defensive_mark(player_id: int) -> int:
	return _defensive_marks.get(player_id, -1)

func clear_assignments() -> void:
	_primary_challenger.clear()
	_defensive_marks.clear()
