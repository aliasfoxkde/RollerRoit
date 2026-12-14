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
			player.stream = _generate_sfx_stream(sfx_name)
			player.volume_db = linear_to_db(sfx_volume)
			player.play()
			break


func _generate_sfx_stream(sfx_name: String) -> AudioStreamWAV:
	# Generate simple procedural audio streams
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	
	match sfx_name:
		"push_hit":
			# Short noise burst
			stream.data = _generate_noise(0.15, 0.3)
		"score":
			# Rising tone
			stream.data = _generate_tone(440.0, 0.3, 0.4)
		"catch":
			# Short click
			stream.data = _generate_noise(0.05, 0.2)
		"whistle":
			# Sine sweep
			stream.data = _generate_sweep(800.0, 1200.0, 0.4, 0.3)
		_:
			# Default: short noise
			stream.data = _generate_noise(0.1, 0.2)
	
	return stream


func _generate_noise(duration: float, amplitude: float) -> PackedByteArray:
	var samples = int(22050 * duration)
	var data = PackedByteArray()
	data.resize(samples * 2)
	
	for i in range(samples):
		var value = int((randf() * 2.0 - 1.0) * amplitude * 32767.0)
		data.encode_s16(i * 2, value)
	
	return data


func _generate_tone(frequency: float, duration: float, amplitude: float) -> PackedByteArray:
	var samples = int(22050 * duration)
	var data = PackedByteArray()
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = float(i) / 22050.0
		var envelope = 1.0 - (t / duration)  # Simple fade out
		var value = int(sin(t * frequency * TAU) * amplitude * envelope * 32767.0)
		data.encode_s16(i * 2, value)
	
	return data


func _generate_sweep(start_freq: float, end_freq: float, duration: float, amplitude: float) -> PackedByteArray:
	var samples = int(22050 * duration)
	var data = PackedByteArray()
	data.resize(samples * 2)
	
	for i in range(samples):
		var t = float(i) / 22050.0
		var freq = lerpf(start_freq, end_freq, t / duration)
		var envelope = 1.0 - (t / duration)
		var value = int(sin(t * freq * TAU) * amplitude * envelope * 32767.0)
		data.encode_s16(i * 2, value)
	
	return data


func play_music(music_name: String) -> void:
	# Music generation is expensive; only generate if not already playing
	if not music_player.playing:
		music_player.stream = _generate_music_stream(music_name)
		music_player.volume_db = linear_to_db(music_volume)
		music_player.play()


func _generate_music_stream(music_name: String) -> AudioStreamWAV:
	# Generate simple procedural music loop
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	
	match music_name:
		"match_theme":
			# Simple 4-bar loop with bass and lead
			stream.data = _generate_music_loop(8.0, 0.25)
		_:
			stream.data = _generate_music_loop(4.0, 0.2)
	
	return stream


func _generate_music_loop(duration: float, amplitude: float) -> PackedByteArray:
	var samples = int(22050 * duration)
	var data = PackedByteArray()
	data.resize(samples * 2)
	
	# Simple chord progression: C, G, Am, F (each 1 bar)
	var chords = [
		[261.63, 329.63, 392.00],  # C major
		[196.00, 246.94, 293.66],  # G major
		[220.00, 261.63, 329.63],  # A minor
		[174.61, 220.00, 261.63]   # F major
	]
	
	var bar_duration = duration / 4.0
	
	for i in range(samples):
		var t = float(i) / 22050.0
		var bar_index = int(t / bar_duration) % 4
		var chord = chords[bar_index]
		
		var value = 0.0
		# Bass (root note, octave down)
		value += sin(t * chord[0] * 0.5 * TAU) * 0.3
		# Lead (chord tones)
		for freq in chord:
			value += sin(t * freq * TAU) * 0.15
		
		value *= amplitude
		var int_value = int(clamp(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, int_value)
	
	return data


func stop_music() -> void:
	music_player.stop()


func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)


func set_music_volume(volume: float) -> void:
	music_volume = clamp(volume, 0.0, 1.0)
	music_player.volume_db = linear_to_db(music_volume)
