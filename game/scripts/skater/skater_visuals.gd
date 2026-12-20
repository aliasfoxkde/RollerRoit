class_name SkaterVisuals
extends Node3D
## Comic cel-shaded roller-derby skater matching the art reference:
## black tank top with team-colored RR logo, team shorts, skin legs with
## ink knee/elbow pads, team headband over spiky hair, team-colored skate
## boots with neon wheels. Built facing +Z at local origin (feet on ground).
## The parent SkaterController drives position and facing (rotation.y); this
## node only builds geometry. Ink outlines via ToonMaterials for the comic look.

const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const SKIN := Color("#E8B892")
const HAIR := Color("#2A2028")

var skater_id: int = 0
var team_id: int = 0
var settings_manager: SettingsManager
var config: GameConfig

var _team_color: Color
var _team_deep: Color
var _speed_lines: Array[MeshInstance3D] = []
var _speed_line_timer := 0.0
var _model_loaded := false
var _model_scene: PackedScene


func set_settings_manager(manager: SettingsManager) -> void:
	settings_manager = manager


func set_config(cfg: GameConfig) -> void:
	config = cfg


func _ready() -> void:
	var cb_mode := "none"
	if settings_manager:
		cb_mode = settings_manager.get_setting("colorblind_mode")
	_team_color = Team.get_color_for_mode(team_id, cb_mode)
	_team_deep = Team.get_deep_color_for_mode(team_id, cb_mode)
	# Scale up for readability at gameplay distance (reference: characters
	# read at quarter-screen height). 1.4 was too small; 1.8 matches the
	# reference proportion where skaters dominate the frame.
	scale = Vector3(2.2, 2.2, 2.2)

	# Try to load Sculta-generated model, fall back to procedural
	if not _load_model():
		build_visuals()


func _load_model() -> bool:
	# Map role to model path
	var role = SkaterData.Role.JAMMER
	if get_parent() and get_parent().has_method("get_data"):
		role = get_parent().get_data().role
	var role_name: String
	match role:
		SkaterData.Role.JAMMER:
			role_name = "jammer"
		SkaterData.Role.ENFORCER:
			role_name = "enforcer"
		SkaterData.Role.PLAYMAKER:
			role_name = "playmaker"
		SkaterData.Role.BLOCKER:
			role_name = "blocker"
		SkaterData.Role.FLEX:
			role_name = "flex"
		_:
			role_name = "jammer"

	var model_path := "res://assets/generated/char_%s_v2.glb" % role_name
	if ResourceLoader.exists(model_path):
		_model_scene = load(model_path)
		if _model_scene:
			var model_instance = _model_scene.instantiate()
			add_child(model_instance)
			_model_loaded = true
			return true
	return false


func _add(
	mesh: Mesh, pos: Vector3, mat: Material, rot_deg := Vector3.ZERO, outline := 0.0
) -> MeshInstance3D:
	return ToonMaterials.outlined(self, mesh, pos, mat, rot_deg, outline)


func build_visuals() -> void:
	var ink := ToonMaterials.ink(INK)
	var team := ToonMaterials.toon(_team_color, 3.0, 0.35)
	var deep := ToonMaterials.toon(_team_deep, 3.0, 0.25)
	var skin := ToonMaterials.toon(SKIN, 3.0, 0.2)
	var hair := ToonMaterials.toon(HAIR, 2.0, 0.15)
	var neon_team := ToonMaterials.neon(_team_color, 0.7)
	var metal := ToonMaterials.toon(Color("#8A8A92"), 2.0, 0.4)

	# --- skates: chunky team boots + 4 neon wheels each (reference: prominent
	# roller skates read at gameplay scale) ---
	for side in [-1.0, 1.0]:
		var x: float = side * 0.26
		# Boot: tall team-colored shell with ink sole plate.
		var boot := BoxMesh.new()
		boot.size = Vector3(0.26, 0.30, 0.46)
		_add(boot, Vector3(x, 0.24, 0.02), team, Vector3.ZERO, 0.015)
		var sole := BoxMesh.new()
		sole.size = Vector3(0.26, 0.07, 0.50)
		_add(sole, Vector3(x, 0.075, 0.0), ink, Vector3.ZERO, 0.01)
		# Toe stop (front, ink).
		var stop := BoxMesh.new()
		stop.size = Vector3(0.10, 0.08, 0.10)
		_add(stop, Vector3(x, 0.06, 0.28), ink, Vector3.ZERO, 0.008)
		# Wheels: 2x2 per skate, cylinder axis along X so they roll forward.
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.085
		wheel.bottom_radius = 0.085
		wheel.height = 0.08
		wheel.radial_segments = 12
		for wz in [0.17, -0.17]:
			for wx in [-0.10, 0.10]:
				_add(wheel, Vector3(x + wx, 0.085, wz), neon_team, Vector3(0, 0, 90), 0.01)

	# --- legs: skin thighs + shins with ink knee pads ---
	var thigh := BoxMesh.new()
	thigh.size = Vector3(0.19, 0.34, 0.21)
	var shin := BoxMesh.new()
	shin.size = Vector3(0.16, 0.32, 0.18)
	var knee := BoxMesh.new()
	knee.size = Vector3(0.21, 0.16, 0.23)
	for side in [-1.0, 1.0]:
		_add(thigh, Vector3(side * 0.20, 0.72, 0.0), skin, Vector3.ZERO, 0.015)
		_add(shin, Vector3(side * 0.20, 0.44, 0.0), skin, Vector3.ZERO, 0.015)
		_add(knee, Vector3(side * 0.20, 0.56, 0.03), ink, Vector3.ZERO, 0.012)

	# --- hips (team shorts with deep trim) ---
	var hips := BoxMesh.new()
	hips.size = Vector3(0.48, 0.24, 0.28)
	_add(hips, Vector3(0, 0.94, 0), team, Vector3.ZERO, 0.015)
	var hip_trim := BoxMesh.new()
	hip_trim.size = Vector3(0.50, 0.06, 0.30)
	_add(hip_trim, Vector3(0, 0.84, 0), deep, Vector3.ZERO, 0.01)

	# --- torso: black tank top (tapered box reads better than a capsule) ---
	var torso := BoxMesh.new()
	torso.size = Vector3(0.52, 0.52, 0.32)
	_add(torso, Vector3(0, 1.32, 0), ink, Vector3.ZERO, 0.02)
	# Chest plate: team-colored RR panel on the tank.
	var chest := BoxMesh.new()
	chest.size = Vector3(0.36, 0.30, 0.05)
	_add(chest, Vector3(0, 1.36, 0.17), deep, Vector3.ZERO, 0.01)

	# --- chest logo (RR, team color on black tank) ---
	var logo := Label3D.new()
	logo.text = "RR"
	logo.font_size = 56
	logo.pixel_size = 0.0045
	logo.modulate = _team_color
	logo.outline_size = 8
	logo.outline_modulate = INK
	logo.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	logo.position = Vector3(0, 1.38, 0.21)
	add_child(logo)

	# --- arms: skin with ink elbow pads + team shoulder pads ---
	var upper := BoxMesh.new()
	upper.size = Vector3(0.15, 0.30, 0.17)
	var fore := BoxMesh.new()
	fore.size = Vector3(0.13, 0.28, 0.15)
	var elbow := BoxMesh.new()
	elbow.size = Vector3(0.17, 0.13, 0.19)
	var shoulder := BoxMesh.new()
	shoulder.size = Vector3(0.22, 0.14, 0.22)
	for side in [-1.0, 1.0]:
		_add(shoulder, Vector3(side * 0.36, 1.52, 0), team, Vector3.ZERO, 0.012)
		_add(upper, Vector3(side * 0.36, 1.34, 0), skin, Vector3.ZERO, 0.012)
		_add(elbow, Vector3(side * 0.36, 1.18, 0.02), ink, Vector3.ZERO, 0.01)
		_add(fore, Vector3(side * 0.36, 1.04, 0), skin, Vector3.ZERO, 0.012)

	# --- head: skin sphere, team headband, big spiky hair (reference look) ---
	var head := SphereMesh.new()
	head.radius = 0.23
	head.height = 0.46
	head.radial_segments = 16
	head.rings = 8
	_add(head, Vector3(0, 1.82, 0), skin, Vector3.ZERO, 0.015)

	# Face: ink eyes + mouth (reference: stylized derby face reads at distance).
	var eye := BoxMesh.new()
	eye.size = Vector3(0.06, 0.04, 0.02)
	_add(eye, Vector3(-0.09, 1.84, 0.22), ink, Vector3.ZERO, 0.005)
	_add(eye, Vector3(0.09, 1.84, 0.22), ink, Vector3.ZERO, 0.005)
	var mouth := BoxMesh.new()
	mouth.size = Vector3(0.10, 0.03, 0.02)
	_add(mouth, Vector3(0, 1.74, 0.22), ink, Vector3.ZERO, 0.005)

	# Headband (team color) around the forehead.
	var band := CylinderMesh.new()
	band.top_radius = 0.235
	band.bottom_radius = 0.235
	band.height = 0.08
	band.radial_segments = 16
	_add(band, Vector3(0, 1.92, 0), neon_team, Vector3.ZERO, 0.01)

	# Spiky hair: dark prisms fanning up/back from the crown (signature look).
	# Reference: hair is prominent and spiky, reads as a silhouette.
	var spike: PrismMesh = PrismMesh.new()
	spike.size = Vector3(0.18, 0.40, 0.18)
	for i in range(7):
		var t := float(i) / 6.0
		var sx := lerpf(-0.20, 0.20, t)
		var lean := lerpf(-45.0, 45.0, t)
		_add(spike, Vector3(sx, 2.10, -0.06), hair, Vector3(-55.0, lean, 0), 0.008)

	# --- back jersey number (readable from behind / chase cam) ---
	var number := Label3D.new()
	number.text = str(skater_id + 1)
	number.font_size = 64
	number.pixel_size = 0.006
	number.modulate = CHALK
	number.outline_size = 8
	number.outline_modulate = INK
	number.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	number.position = Vector3(0, 1.32, -0.17)
	number.rotation_degrees = Vector3(0, 180, 0)
	add_child(number)

	# --- additional detail: wrist guards, neck gaiter, belt ---
	var wrist := BoxMesh.new()
	wrist.size = Vector3(0.14, 0.10, 0.16)
	for side in [-1.0, 1.0]:
		_add(wrist, Vector3(side * 0.36, 0.92, 0), ink, Vector3.ZERO, 0.008)

	var neck := CylinderMesh.new()
	neck.top_radius = 0.18
	neck.bottom_radius = 0.20
	neck.height = 0.12
	neck.radial_segments = 12
	_add(neck, Vector3(0, 1.62, 0), deep, Vector3.ZERO, 0.01)

	var belt := BoxMesh.new()
	belt.size = Vector3(0.50, 0.08, 0.30)
	_add(belt, Vector3(0, 1.08, 0), metal, Vector3.ZERO, 0.01)


func update_visuals(position: Vector3, _facing: float, velocity: Vector3 = Vector3.ZERO) -> void:
	# Position sync. Facing is driven by the parent SkaterController
	# (rotation.y = data.facing); re-applying it here would double-rotate,
	# so this node keeps local rotation at zero and inherits the parent's.
	global_position = position

	# Motion animation: lean into movement, bob with speed (reference:
	# dynamic poses read as velocity). Speed drives lean angle and bob.
	var speed := Vector2(velocity.x, velocity.z).length()
	if speed > 0.1:
		# Lean forward proportional to speed (max ~15 degrees at top speed).
		var lean_deg := clampf(speed * 1.5, 0.0, 15.0)
		rotation_degrees.x = -lean_deg
		# Bob up/down with a stride frequency tied to speed.
		var bob := sin(Time.get_ticks_msec() * 0.01 * (1.0 + speed * 0.3)) * 0.03 * speed
		position.y = bob
		# Speed lines at high velocity (comic book motion effect).
		var threshold := 12.0
		if config:
			threshold = config.top_speed * config.speed_line_threshold
		if speed > threshold:
			_speed_line_timer += get_process_delta_time()
			if _speed_line_timer > 0.05:
				_speed_line_timer = 0.0
				_emit_speed_line(velocity.normalized())

		# Boost glow effect when boosting (check parent controller).
		var parent = get_parent()
		if parent and parent.has_method("is_boosting"):
			if parent.is_boosting():
				_emit_boost_glow()

		# Streak glow effect when on scoring streak (check parent controller).
		if parent and parent.has_method("get_streak_count"):
			var streak_count = parent.get_streak_count()
			if streak_count >= 2:
				_emit_streak_glow(streak_count)

		# Fatigue effect: droop posture when tired (check parent controller).
		if parent and parent.has_method("get_data"):
			var data = parent.get_data()
			if data.fatigue > 0.5:
				rotation_degrees.x += data.fatigue * 10.0  # Extra droop when fatigued
			# Recovery effect: sparkles when resting and recovering.
			elif data.fatigue > 0.1 and speed < 0.5:
				_emit_recovery_sparkle()
	else:
		rotation_degrees.x = 0.0
		position.y = 0.0


func _emit_boost_glow() -> void:
	# Neon glow effect when boosting (comic book energy effect).
	var glow := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.3
	mesh.height = 0.6
	glow.mesh = mesh
	glow.position = Vector3(0, 0.5, 0)

	var material = ToonMaterials.neon(_team_color, 1.2)
	glow.set_surface_override_material(0, material)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.set_meta("lifetime", 0.2)
	glow.set_meta("age", 0.0)

	add_child(glow)
	# Auto-remove after lifetime.
	get_tree().create_timer(0.2).timeout.connect(func():
		if is_instance_valid(glow):
			glow.queue_free()
	)

func _emit_streak_glow(streak_count: int) -> void:
	# Streak glow effect when on scoring streak (comic book energy effect).
	var glow := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	# Scale glow size with streak count (max 3x streak)
	var scale_factor = 1.0 + min(streak_count - 1, 3) * 0.2
	mesh.radius = 0.4 * scale_factor
	mesh.height = 0.8 * scale_factor
	glow.mesh = mesh
	glow.position = Vector3(0, 0.5, 0)

	var material = ToonMaterials.neon(_team_color, 1.5 * scale_factor)
	glow.set_surface_override_material(0, material)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.set_meta("lifetime", 0.3)
	glow.set_meta("age", 0.0)

	add_child(glow)
	# Auto-remove after lifetime.
	get_tree().create_timer(0.3).timeout.connect(func():
		if is_instance_valid(glow):
			glow.queue_free()
	)


func _emit_recovery_sparkle() -> void:
	# Recovery sparkle effect when resting and recovering fatigue.
	var sparkle := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = 0.1
	mesh.height = 0.2
	sparkle.mesh = mesh
	sparkle.position = Vector3(randf_range(-0.3, 0.3), randf_range(0.8, 1.2), randf_range(-0.3, 0.3))

	var material = ToonMaterials.neon(CHALK, 0.8)
	sparkle.set_surface_override_material(0, material)
	sparkle.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sparkle.set_meta("lifetime", 0.2)
	sparkle.set_meta("age", 0.0)

	add_child(sparkle)
	# Auto-remove after lifetime.
	get_tree().create_timer(0.2).timeout.connect(func():
		if is_instance_valid(sparkle):
			sparkle.queue_free()
	)


func _emit_speed_line(direction: Vector3) -> void:
	# Brief chalk streak behind the skater (comic motion lines).
	var line := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 0.05, 1.2)
	line.mesh = mesh
	line.material_override = ToonMaterials.neon(CHALK, 0.6)
	get_parent().add_child(line)
	# global_position requires the node to be inside the tree.
	line.global_position = global_position - direction * 1.5 + Vector3(0, 1.0, 0)
	_speed_lines.append(line)
	# Auto-remove after brief lifetime.
	get_tree().create_timer(0.15).timeout.connect(func():
		if is_instance_valid(line):
			line.queue_free()
		_speed_lines.erase(line)
	)
