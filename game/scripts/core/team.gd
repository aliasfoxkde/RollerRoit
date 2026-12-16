class_name Team
extends RefCounted
## Team data and identity.

enum TeamId { RIOT, BLITZ }

const TEAM_COLORS := {TeamId.RIOT: Color("#FF2E91"), TeamId.BLITZ: Color("#B7F52B")}

const TEAM_DEEP_COLORS := {TeamId.RIOT: Color("#8F1459"), TeamId.BLITZ: Color("#527D16")}

# Deep (shadow) variants of the colorblind palettes.
const TEAM_CB_DEEP_COLORS := {
	"protanopia": {TeamId.RIOT: Color("#004E7A"), TeamId.BLITZ: Color("#9C6D00")},
	"deuteranopia": {TeamId.RIOT: Color("#004E7A"), TeamId.BLITZ: Color("#9C6D00")},
	"tritanopia": {TeamId.RIOT: Color("#9C4200"), TeamId.BLITZ: Color("#3D7EA6")},
}

# Colorblind-safe palettes (Okabe-Ito): protanopia/deuteranopia use blue vs
# orange; tritanopia uses red vs cyan. Selected via SettingsManager.
const TEAM_CB_COLORS := {
	"protanopia": {TeamId.RIOT: Color("#0072B2"), TeamId.BLITZ: Color("#E69F00")},
	"deuteranopia": {TeamId.RIOT: Color("#0072B2"), TeamId.BLITZ: Color("#E69F00")},
	"tritanopia": {TeamId.RIOT: Color("#D55E00"), TeamId.BLITZ: Color("#56B4E9")},
}

const TEAM_NAMES := {TeamId.RIOT: "Riot", TeamId.BLITZ: "Blitz"}

var id: TeamId
var score: int = 0
var players: Array[int] = []


static func get_color_for_mode(team_id: TeamId, cb_mode: String) -> Color:
	if cb_mode != "none" and TEAM_CB_COLORS.has(cb_mode):
		return TEAM_CB_COLORS[cb_mode][team_id]
	return TEAM_COLORS[team_id]


static func get_deep_color_for_mode(team_id: TeamId, cb_mode: String) -> Color:
	if cb_mode != "none" and TEAM_CB_DEEP_COLORS.has(cb_mode):
		return TEAM_CB_DEEP_COLORS[cb_mode][team_id]
	return TEAM_DEEP_COLORS[team_id]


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
