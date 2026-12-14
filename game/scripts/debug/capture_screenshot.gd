extends Node
## Debug helper: runs the match scene, waits for N rendered frames, then
## captures viewport screenshots to user://screenshots/. Used with xvfb-run.

const OUT_DIR := "user://screenshots"
const FRAMES := 5
var _frames := 0
var _shot_count := 0


func _process(_delta: float) -> void:
	_frames += 1
	if _frames == FRAMES:
		var cam := get_viewport().get_camera_3d()
		if cam:
			print("CAPTURE: camera at ", cam.global_position)
		_capture("match_start")
		get_tree().quit(0)


func _capture(name: String) -> void:
	_shot_count += 1
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var path := ProjectSettings.globalize_path("%s/%s.png" % [OUT_DIR, name])
	img.save_png(path)
	print("CAPTURED %s" % path)
