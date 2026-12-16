class_name SettingsManager
extends Node
## Game settings: video, audio, gameplay, accessibility.

signal setting_changed(key: String, value: Variant)

var settings: Dictionary = {
	# Video
	"fullscreen": false,
	"vsync": true,
	"resolution": Vector2i(1920, 1080),
	"quality": "high",
	# Audio
	"master_volume": 1.0,
	"music_volume": 0.7,
	"sfx_volume": 1.0,
	# Gameplay
	"difficulty": "normal",
	"match_duration": 210.0,
	"target_score": 5,
	# Controls
	"invert_y": false,
	"controller_deadzone": 0.15,
	"vibration": true,
	# Accessibility
	"colorblind_mode": "none",  # none, protanopia, deuteranopia, tritanopia
	"ui_scale": 1.0,
	"reduce_flashing": false,
	"reduce_motion": false,
	"high_contrast": false,
	"tutorial_done": false
}


func get_setting(key: String) -> Variant:
	return settings.get(key)


func set_setting(key: String, value: Variant) -> void:
	if settings.has(key):
		settings[key] = value
		setting_changed.emit(key, value)
		_apply_setting(key, value)


func _apply_setting(key: String, value: Variant) -> void:
	match key:
		"fullscreen":
			DisplayServer.window_set_mode(
				(
					DisplayServer.WINDOW_MODE_FULLSCREEN
					if value
					else DisplayServer.WINDOW_MODE_WINDOWED
				)
			)
		"vsync":
			DisplayServer.window_set_vsync_mode(
				DisplayServer.VSYNC_ENABLED if value else DisplayServer.VSYNC_DISABLED
			)
		"resolution":
			DisplayServer.window_set_size(value)
		"master_volume":
			AudioServer.set_bus_volume_db(0, linear_to_db(value))
		"music_volume":
			# Audio manager reads this via get_setting; bus volume is set by audio_manager.
			pass
		"sfx_volume":
			# Audio manager reads this via get_setting; bus volume is set by audio_manager.
			pass


func save_settings(path: String = "user://settings.cfg") -> void:
	var config = ConfigFile.new()
	for key in settings:
		config.set_value("settings", key, settings[key])
	config.save(path)


func load_settings(path: String = "user://settings.cfg") -> void:
	var config = ConfigFile.new()
	var err = config.load(path)
	if err == OK:
		for key in settings:
			if config.has_section_key("settings", key):
				settings[key] = config.get_value("settings", key)
				_apply_setting(key, settings[key])


func reset_to_defaults() -> void:
	settings = {
		"fullscreen": false,
		"vsync": true,
		"resolution": Vector2i(1920, 1080),
		"quality": "high",
		"master_volume": 1.0,
		"music_volume": 0.7,
		"sfx_volume": 1.0,
		"difficulty": "normal",
		"match_duration": 210.0,
		"target_score": 5,
		"invert_y": false,
		"controller_deadzone": 0.15,
		"vibration": true,
		"colorblind_mode": "none",
		"ui_scale": 1.0,
		"reduce_flashing": false,
		"reduce_motion": false,
		"high_contrast": false,
		"tutorial_done": false
	}
