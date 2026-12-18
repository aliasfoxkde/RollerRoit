class_name AudioManager
extends Node
## Audio system for game sounds and music.

var sfx_players: Dictionary = {}
var sfx_volume: float = 1.0
var _sfx_cache: Dictionary = {}
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_setup_audio_players()
	_rng.seed = 12345


func _setup_audio_players() -> void:
	# Create SFX player pool
	for i in range(10):
		var player = AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % i
		add_child(player)
		sfx_players[i] = player



func play_sfx(sfx_name: String, position: Vector3 = Vector3.ZERO) -> void:
	# Find available player
	for player_id in sfx_players:
		var player = sfx_players[player_id]
		if not player.playing:
			player.global_position = position
			if not _sfx_cache.has(sfx_name):
				_sfx_cache[sfx_name] = _generate_sfx_stream(sfx_name)
			player.stream = _sfx_cache[sfx_name]
			player.volume_db = linear_to_db(sfx_volume)
			player.play()
			break

func play_fatigue_sound(position: Vector3 = Vector3.ZERO) -> void:
	# Plays a heavy breathing sound for fatigued skaters.
	play_sfx("fatigue_breath", position)

func get_fatigue_sound_intensity(fatigue: float) -> float:
	# Returns fatigue sound intensity (0.0 to 1.0).
	return clamp(fatigue, 0.0, 1.0)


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
		"boost":
			# Whoosh sound for boost activation
			stream.data = _generate_sweep(200.0, 600.0, 0.3, 0.2)
		"knockback":
			# Impact sound for knockback
			stream.data = _generate_noise(0.2, 0.4)
		"zone_start":
			# Alert sound for zone capture start
			stream.data = _generate_tone(660.0, 0.15, 0.3)
		"combo":
			# Success sound for combo counter
			stream.data = _generate_tone(880.0, 0.1, 0.25)
		"streak_bonus":
			# Celebratory sound for streak bonus
			stream.data = _generate_sweep(600.0, 1000.0, 0.35, 0.25)
		"fatigue":
			# Heavy breathing sound for fatigue
			stream.data = _generate_noise(0.3, 0.15)
		_:
			# Default: short noise
			stream.data = _generate_noise(0.1, 0.2)

	return stream


func _generate_noise(duration: float, amplitude: float) -> PackedByteArray:
	var samples = int(22050 * duration)
	var data = PackedByteArray()
	data.resize(samples * 2)

	for i in range(samples):
		var value = int((_rng.randf() * 2.0 - 1.0) * amplitude * 32767.0)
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


func _generate_sweep(
	start_freq: float, end_freq: float, duration: float, amplitude: float
) -> PackedByteArray:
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


func set_sfx_volume(volume: float) -> void:
	sfx_volume = clamp(volume, 0.0, 1.0)


