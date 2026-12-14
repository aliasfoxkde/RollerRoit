extends Node
## Debug helper: runs the match scene, waits for the match to be live, then
## captures viewport screenshots to build/screenshots/. Used with xvfb-run.

const OUT_DIR := "user://screenshots"
var _shot_count := 0


func _ready() -> void:
	print("CAPTURE: _ready called")
	# Capture after one frame.
	await get_tree().process_frame
	# Debug: check camera
	var cam := get_viewport().get_camera_3d()
	if cam:
		print("CAPTURE: camera at ", cam.global_position, " current=", cam.is_current())
	else:
		print("CAPTURE: no camera")
	_capture("match_start")
	get_tree().quit(0)


func _capture(name: String) -> void:
	_shot_count += 1
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var path := ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, name])
	img.save_png(path)
	print("CAPTURED %s" % path)
