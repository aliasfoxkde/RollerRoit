class_name AudioManager
extends Node
## Audio system for game sounds and music.

var sfx_players: Dictionary = {}
var music_player: AudioStreamPlayer
var sfx_volume: float = 1.0
var music_volume: float = 0.7


func _ready() -> void:
	_setup_audio_players()


func _setup_audio_players() -> void:
	# Create SFX player pool
	for i in range(10):
		var player = AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % i
		add_child(player)
		sfx_players[i] = player

	# Create music player
	music_player = AudioStreamPlayer.new()
	music_player.name = "MusicPlayer"
	add_child(music_player)


func play_sfx(sfx_name: String, position: Vector3 = Vector3.ZERO) -> void:
	# Find available player
	for player_id in sfx_players:
		var player = sfx_players[player_id]
		if not player.playing:
			player.global_position = position
			# In real implementation, would load actual audio stream
			# For now, just log
			print("SFX: %s at %s" % [sfx_name, position])
			break


func play_music(music_name: String) -> void:
	print("Music: %s" % music_name)
	# In real implementation, would load and play actual music


func stop_music() -> void:
	music_player.stop()


func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)


func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
	music_player.volume_db = linear_to_db(music_volume)
