extends Node
## Debug helper: runs the match scene, waits for the match to be live, then
## captures viewport screenshots to build/screenshots/. Used with xvfb-run.

const OUT_DIR := "res://../build/screenshots"
var _shot_count := 0


func _ready() -> void:
	# Let the match scene initialize and the camera settle.
	await get_tree().create_timer(2.0).timeout
	_capture("match_start")
	# Simulate a few seconds of play so AI moves and ball is contested.
	await get_tree().create_timer(4.0).timeout
	_capture("match_mid")
	await get_tree().create_timer(4.0).timeout
	_capture("match_late")
	get_tree().quit(0)


func _capture(name: String) -> void:
	_shot_count += 1
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var path := ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, name])
	img.save_png(path)
	print("CAPTURED %s" % path)
