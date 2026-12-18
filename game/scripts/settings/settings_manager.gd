class_name SettingsManager
extends Node
## Game settings: video, audio, gameplay, accessibility.

signal setting_changed(key: String, value: Variant)

const KEYBIND_ACTIONS := [
	"move_forward", "move_back", "move_left", "move_right",
	"power_push", "quick_pass", "trick", "boost", "switch_player", "pause"
]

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
	"tutorial_done": false,
	# Fatigue
	"fatigue_enabled": true,  # Enable/disable fatigue system
	"fatigue_intensity": 1.0  # Fatigue intensity multiplier (0.0 to 2.0)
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


func save_keybinds(path: String = "user://keybinds.cfg") -> void:
	var config := ConfigFile.new()
	for action in KEYBIND_ACTIONS:
		var events := InputMap.action_get_events(action)
		var serialized: Array = []
		for event in events:
			serialized.append(_serialize_event(event))
		config.set_value("keybinds", action, serialized)
	config.save(path)


func load_keybinds(path: String = "user://keybinds.cfg") -> void:
	var config := ConfigFile.new()
	if config.load(path) != OK:
		return
	for action in KEYBIND_ACTIONS:
		if not config.has_section_key("keybinds", action):
			continue
		var serialized: Array = config.get_value("keybinds", action)
		InputMap.action_erase_events(action)
		for data in serialized:
			var event := _deserialize_event(data)
			if event != null:
				InputMap.action_add_event(action, event)


func _serialize_event(event: InputEvent) -> Dictionary:
	if event is InputEventKey:
		return {"type": "key", "physical_keycode": event.physical_keycode}
	if event is InputEventJoypadButton:
		return {"type": "joypad_button", "button_index": event.button_index}
	if event is InputEventJoypadMotion:
		return {"type": "joypad_motion", "axis": event.axis, "axis_value": event.axis_value}
	if event is InputEventMouseButton:
		return {"type": "mouse_button", "button_index": event.button_index}
	return {}


func _deserialize_event(data: Dictionary) -> InputEvent:
	match data.get("type", ""):
		"key":
			var event := InputEventKey.new()
			event.physical_keycode = data.get("physical_keycode", 0)
			return event
		"joypad_button":
			var event := InputEventJoypadButton.new()
			event.button_index = data.get("button_index", 0)
			return event
		"joypad_motion":
			var event := InputEventJoypadMotion.new()
			event.axis = data.get("axis", 0)
			event.axis_value = data.get("axis_value", 0.0)
			return event
		"mouse_button":
			var event := InputEventMouseButton.new()
			event.button_index = data.get("button_index", 0)
			return event
	return null
