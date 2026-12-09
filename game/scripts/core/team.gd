class_name Team
extends RefCounted
## Team data and identity.

enum TeamId { RIOT, BLITZ }

const TEAM_COLORS := {
	TeamId.RIOT: Color("#FF2E91"),
	TeamId.BLITZ: Color("#B7F52B")
}

const TEAM_DEEP_COLORS := {
	TeamId.RIOT: Color("#8F1459"),
	TeamId.BLITZ: Color("#527D16")
}

const TEAM_NAMES := {
	TeamId.RIOT: "Riot",
	TeamId.BLITZ: "Blitz"
}

var id: TeamId
var score: int = 0
var players: Array[int] = []

func _init(team_id: TeamId) -> void:
	id = team_id

func get_color() -> Color:
	return TEAM_COLORS[id]

func get_deep_color() -> Color:
	return TEAM_DEEP_COLORS[id]

func get_name() -> String:
	return TEAM_NAMES[id]

func add_player(player_id: int) -> void:
	if not players.has(player_id):
		players.append(player_id)

func remove_player(player_id: int) -> void:
	players.erase(player_id)

func reset_score() -> void:
	score = 0

func increment_score() -> void:
	score += 1
