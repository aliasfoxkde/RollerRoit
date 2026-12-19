extends Node
## Visual regression tool: capture or compare screenshots of the match scene.
##
## Capture mode (writes baselines, committed to repo):
##   xvfb-run -a godot --path game tools/visual_regression.tscn -- capture
##
## Compare mode (CI gate, fails on regression):
##   xvfb-run -a godot --path game tools/visual_regression.tscn -- compare [threshold_pct]
##
## Captures at fixed wall-clock offsets after boot. The simulation is seeded
## (skater brains, arena polish) so frames are stable across runs.

const BASELINE_DIR := "res://../assets/reports/visual-baseline"
const DIFF_DIR := "res://../assets/reports/visual-diff"
const CAPTURES := [
	{"name": "countdown", "delay": 1.5},
	{"name": "play", "delay": 6.0}
]
const DEFAULT_THRESHOLD := 0.5


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := "compare"
	var threshold := DEFAULT_THRESHOLD
	if args.size() > 0:
		mode = args[0]
	if args.size() > 1:
		threshold = float(args[1])

	# Boot the match scene as a child so the tool stays independent of main scene.
	var match_scene: Node = load("res://scenes/match/match.tscn").instantiate()
	add_child(match_scene)

	# SceneTreeTimer only ticks once the tree has processed a frame; awaiting
	# it directly in _ready would hang forever. Let one frame pass first.
	await get_tree().process_frame

	var shots := {}
	for capture in CAPTURES:
		await get_tree().create_timer(capture.delay).timeout
		var img := get_viewport().get_texture().get_image()
		if img == null:
			push_error("Viewport image is null; run under xvfb-run, not --headless")
			get_tree().quit(1)
			return
		shots[capture.name] = img

	if mode == "capture":
		_capture(shots)
	else:
		_compare(shots, threshold)
	get_tree().quit()


func _capture(shots: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BASELINE_DIR))
	for name in shots:
		var path := ProjectSettings.globalize_path(BASELINE_DIR + "/" + name + ".png")
		shots[name].save_png(path)
		print("Captured baseline: ", path)


func _compare(shots: Dictionary, threshold: float) -> void:
	var failed := false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIFF_DIR))
	for name in shots:
		var baseline_path := ProjectSettings.globalize_path(BASELINE_DIR + "/" + name + ".png")
		if not FileAccess.file_exists(baseline_path):
			print("FAIL: no baseline for '", name, "'. Run capture mode first.")
			failed = true
			continue
		var baseline := Image.load_from_file(baseline_path)
		var current: Image = shots[name]
		if baseline.get_size() != current.get_size():
			print("FAIL: '", name, "' size mismatch: baseline ", baseline.get_size(), " vs current ", current.get_size())
			failed = true
			continue
		# Downscale for fast comparison; full-res diff image for review.
		var small_a := _downscale(baseline)
		var small_b := _downscale(current)
		var diff_pct := _diff_percent(small_a, small_b)
		var diff_path := ProjectSettings.globalize_path(DIFF_DIR + "/" + name + "-diff.png")
		_make_diff_image(small_a, small_b).save_png(diff_path)
		if diff_pct > threshold:
			print("FAIL: '", name, "' diff ", diff_pct, "% > threshold ", threshold, "% (diff: ", diff_path, ")")
			failed = true
		else:
			print("PASS: '", name, "' diff ", diff_pct, "% <= ", threshold, "%")
	if failed:
		print("Visual regression FAILED")
		get_tree().quit(1)
	else:
		print("Visual regression PASSED")


func _downscale(img: Image) -> Image:
	var small := img.duplicate()
	small.resize(480, 270, Image.INTERPOLATE_NEAREST)
	return small


func _diff_percent(a: Image, b: Image) -> float:
	var total := a.get_width() * a.get_height()
	var differing := 0
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			if a.get_pixel(x, y) != b.get_pixel(x, y):
				differing += 1
	return 100.0 * float(differing) / float(total)


func _make_diff_image(a: Image, b: Image) -> Image:
	var diff := Image.create_empty(a.get_width(), a.get_height(), false, Image.FORMAT_RGB8)
	for y in range(a.get_height()):
		for x in range(a.get_width()):
			diff.set_pixel(x, y, Color.WHITE if a.get_pixel(x, y) == b.get_pixel(x, y) else Color.RED)
	return diff