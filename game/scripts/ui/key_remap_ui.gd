class_name KeyRemapUI
extends Control
## Key remapping UI for input actions.
## Allows players to customize keyboard/controller bindings.

signal remap_completed(action: String, new_key: int)

const INPUT_ACTIONS := [
	"move_forward", "move_back", "move_left", "move_right",
	"power_push", "quick_pass", "trick", "boost", "switch_player", "pause"
]

var _current_action := ""
var _remap_button: Button


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	var vbox := VBoxContainer.new()
	add_child(vbox)

	var title := Label.new()
	title.text = "Key Bindings"
	vbox.add_child(title)

	for action in INPUT_ACTIONS:
		var hbox := HBoxContainer.new()
		vbox.add_child(hbox)

		var label := Label.new()
		label.text = action.replace("_", " ").capitalize()
		hbox.add_child(label)

		var button := Button.new()
		button.text = _get_key_name(action)
		button.pressed.connect(_on_remap_pressed.bind(action, button))
		hbox.add_child(button)


func _get_key_name(action: String) -> String:
	var events := InputMap.action_get_events(action)
	if events.is_empty():
		return "None"

	var event := events[0]
	if event is InputEventKey:
		return OS.get_keycode_string(event.physical_keycode)
	if event is InputEventJoypadButton:
		return "Button %d" % event.button_index
	if event is InputEventJoypadMotion:
		return "Axis %d" % event.axis

	return "Unknown"


func _on_remap_pressed(action: String, button: Button) -> void:
	_current_action = action
	_remap_button = button
	button.text = "Press key..."


func _input(event: InputEvent) -> void:
	if _current_action == "":
		return

	if event is InputEventKey and event.pressed:
		_remap_action(_current_action, event.physical_keycode)
		_remap_button.text = OS.get_keycode_string(event.physical_keycode)
		_current_action = ""
		_remap_button = null
		remap_completed.emit(_current_action, event.physical_keycode)
	if event is InputEventJoypadButton and event.pressed:
		_remap_action(_current_action, event.button_index)
		_remap_button.text = "Button %d" % event.button_index
		_current_action = ""
		_remap_button = null
		remap_completed.emit(_current_action, event.button_index)


func _remap_action(action: String, key: int) -> void:
	# Remove existing bindings
	InputMap.action_erase_events(action)

	# Add new binding
	var event := InputEventKey.new()
	event.physical_keycode = key
	InputMap.action_add_event(action, event)
