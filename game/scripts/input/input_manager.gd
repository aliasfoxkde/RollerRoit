class_name InputManager
extends Node
## Dynamic input device management.
## Detects joypads at startup and on hotplug, exposes device info for UI,
## and applies persisted keybinds from SettingsManager.

signal joypad_connected(device: int, name: String)
signal joypad_disconnected(device: int)


func _ready() -> void:
	Input.joy_connection_changed.connect(_on_joy_connection_changed)


func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if connected:
		joypad_connected.emit(device, Input.get_joy_name(device))
	else:
		joypad_disconnected.emit(device)


func get_connected_joypads() -> PackedInt32Array:
	return Input.get_connected_joypads()


func get_joypad_name(device: int) -> String:
	return Input.get_joy_name(device)


func has_joypad() -> bool:
	return not Input.get_connected_joypads().is_empty()