class_name KeyRemapUI
extends Control
## Key remapping UI for input actions.
## Supports keyboard, mouse, and joystick (buttons + axes).
## Multiple bindings per action; reset to defaults available.

signal remap_completed(action: String, event: InputEvent)

const INPUT_ACTIONS := [
	"move_forward", "move_back", "move_left", "move_right",
	"power_push", "quick_pass", "trick", "boost", "switch_player", "pause"
]

# Default bindings matching project.godot input map.
const DEFAULTS := {
	"move_forward": [{"type": "key", "physical_keycode": 87}, {"type": "joypad_motion", "axis": 1, "axis_value": -1.0}],
	"move_back": [{"type": "key", "physical_keycode": 83}, {"type": "joypad_motion", "axis": 1, "axis_value": 1.0}],
	"move_left": [{"type": "key", "physical_keycode": 65}, {"type": "joypad_motion", "axis": 0, "axis_value": -1.0}],
	"move_right": [{"type": "key", "physical_keycode": 68}, {"type": "joypad_motion", "axis": 0, "axis_value": 1.0}],
	"power_push": [
		{"type": "key", "physical_keycode": 81},
		{"type": "mouse_button", "button_index": 1},
		{"type": "joypad_button", "button_index": 4}
	],
	"quick_pass": [
		{"type": "key", "physical_keycode": 69},
		{"type": "joypad_button", "button_index": 5},
		{"type": "mouse_button", "button_index": 2}
	],
	"trick": [{"type": "key", "physical_keycode": 32}, {"type": "joypad_button", "button_index": 3}],
	"boost": [{"type": "key", "physical_keycode": 4194325}, {"type": "joypad_button", "button_index": 0}],
	"switch_player": [{"type": "key", "physical_keycode": 4194306}],
	"pause": [{"type": "key", "physical_keycode": 4194305}, {"type": "joypad_button", "button_index": 6}],
}

var _current_action := ""
var _current_binding_index := -1
var _binding_buttons: Dictionary = {}  # action -> Array of Buttons
var _action_rows: Dictionary = {}  # action -> HBoxContainer
var _cancel_btn: Button


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)

	var title := Label.new()
	title.text = "Key Bindings"
	title.add_theme_font_size_override("font_size", 24)
	vbox.add_child(title)

	for action in INPUT_ACTIONS:
		var row := HBoxContainer.new()
		vbox.add_child(row)
		_action_rows[action] = row

		var label := Label.new()
		label.text = action.replace("_", " ").capitalize()
		label.custom_minimum_size = Vector2(150, 0)
		row.add_child(label)

		var bindings_box := HBoxContainer.new()
		bindings_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(bindings_box)
		_binding_buttons[action] = []

		_refresh_binding_buttons(action)

		var add_btn := Button.new()
		add_btn.text = "+"
		add_btn.tooltip_text = "Add binding"
		add_btn.focus_mode = Control.FOCUS_ALL
		add_btn.pressed.connect(_on_add_binding.bind(action))
		row.add_child(add_btn)

	var reset_btn := Button.new()
	reset_btn.text = "Reset All to Defaults"
	reset_btn.focus_mode = Control.FOCUS_ALL
	reset_btn.pressed.connect(_on_reset_all)
	vbox.add_child(reset_btn)

	_cancel_btn = Button.new()
	_cancel_btn.text = "Cancel Remap (Esc)"
	_cancel_btn.focus_mode = Control.FOCUS_ALL
	_cancel_btn.visible = false
	_cancel_btn.pressed.connect(_cancel_remap)
	vbox.add_child(_cancel_btn)


func _refresh_binding_buttons(action: String) -> void:
	var bindings_box: HBoxContainer = _action_rows[action].get_child(1)
	for child in bindings_box.get_children():
		child.queue_free()

	var events := InputMap.action_get_events(action)
	var buttons: Array = _binding_buttons[action]
	buttons.clear()

	for i in range(events.size()):
		var btn := Button.new()
		btn.text = _event_to_string(events[i])
		btn.focus_mode = Control.FOCUS_ALL
		btn.pressed.connect(_on_remap_pressed.bind(action, i, btn))
		btn.tooltip_text = "Activate to rebind; use the × button to remove"
		btn.gui_input.connect(_on_binding_gui_input.bind(action, i))
		bindings_box.add_child(btn)
		buttons.append(btn)

		var remove_btn := Button.new()
		remove_btn.text = "×"
		remove_btn.tooltip_text = "Remove binding"
		remove_btn.focus_mode = Control.FOCUS_ALL
		remove_btn.pressed.connect(_remove_binding.bind(action, i))
		bindings_box.add_child(remove_btn)


func _event_to_string(event: InputEvent) -> String:
	if event is InputEventKey:
		return OS.get_keycode_string(event.physical_keycode)
	if event is InputEventJoypadButton:
		return "Button %d" % event.button_index
	if event is InputEventJoypadMotion:
		var axis_name := "Left Stick" if event.axis == 0 else "Right Stick"
		var direction := "+" if event.axis_value > 0 else "-"
		return "%s %s" % [axis_name, direction]
	if event is InputEventMouseButton:
		return "Mouse %d" % event.button_index
	return "Unknown"


func _on_remap_pressed(action: String, binding_index: int, button: Button) -> void:
	_current_action = action
	_current_binding_index = binding_index
	button.text = "Press key..."
	_cancel_btn.visible = true
	_cancel_btn.grab_focus()


func _cancel_remap() -> void:
	if _current_action != "":
		_refresh_binding_buttons(_current_action)
	_current_action = ""
	_current_binding_index = -1
	_cancel_btn.visible = false


func _on_binding_gui_input(event: InputEvent, action: String, binding_index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		_remove_binding(action, binding_index)


func _on_add_binding(action: String) -> void:
	var events := InputMap.action_get_events(action)
	# Add a placeholder key event, then immediately enter remap mode.
	var placeholder := InputEventKey.new()
	placeholder.physical_keycode = 0
	InputMap.action_add_event(action, placeholder)
	_refresh_binding_buttons(action)
	_on_remap_pressed(action, events.size(), _binding_buttons[action][-1])


func _remove_binding(action: String, binding_index: int) -> void:
	var events := InputMap.action_get_events(action)
	if binding_index < events.size():
		InputMap.action_erase_event(action, events[binding_index])
	_refresh_binding_buttons(action)


func _on_reset_all() -> void:
	for action in INPUT_ACTIONS:
		InputMap.action_erase_events(action)
		for data in DEFAULTS[action]:
			var event := _data_to_event(data)
			if event != null:
				InputMap.action_add_event(action, event)
		_refresh_binding_buttons(action)


func _data_to_event(data: Dictionary) -> InputEvent:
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


func _input(event: InputEvent) -> void:
	if _current_action == "":
		return

	var captured: InputEvent = null
	if event is InputEventKey and event.pressed:
		if event.physical_keycode == KEY_ESCAPE:
			_cancel_remap()
			return
		captured = InputEventKey.new()
		captured.physical_keycode = event.physical_keycode
	elif event is InputEventJoypadButton and event.pressed:
		captured = InputEventJoypadButton.new()
		captured.button_index = event.button_index
	elif event is InputEventJoypadMotion:
		captured = InputEventJoypadMotion.new()
		captured.axis = event.axis
		captured.axis_value = event.axis_value
	elif event is InputEventMouseButton and event.pressed:
		captured = InputEventMouseButton.new()
		captured.button_index = event.button_index

	if captured == null:
		return

	# Update the binding at the captured index.
	var events := InputMap.action_get_events(_current_action)
	if _current_binding_index < events.size():
		InputMap.action_erase_event(_current_action, events[_current_binding_index])
	InputMap.action_add_event(_current_action, captured)

	_refresh_binding_buttons(_current_action)
	remap_completed.emit(_current_action, captured)
	_current_action = ""
	_current_binding_index = -1
	_cancel_btn.visible = false