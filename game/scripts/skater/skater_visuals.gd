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
const SKIN := Color("#A06B4A")
const HAIR := Color("#2A2028")
const MAGENTA := Color("#D946EF")
const DENIM := Color("#3B82F6")
const ORANGE := Color("#F97316")

var skater_id: int = 0
var team_id: int = 0
var settings_manager: SettingsManager
var config: GameConfig

var _team_color: Color
var _team_deep: Color
var _speed_lines: Array[MeshInstance3D] = []
var _speed_line_timer := 0.0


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

	build_visuals()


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
	var magenta := ToonMaterials.toon(MAGENTA, 3.0, 0.25)
	var denim := ToonMaterials.toon(DENIM, 3.0, 0.3)
	var orange := ToonMaterials.toon(ORANGE, 2.0, 0.3)
	var chalk := ToonMaterials.toon(CHALK, 2.0, 0.3)

	# --- skates: chunky team boots + 4 neon wheels each (reference: prominent
	# roller skates read at gameplay scale) ---
	for side in [-1.0, 1.0]:
		var x: float = side * 0.26
		# Boot: magenta shell with white laces (reference: pink derby boots).
		var boot := BoxMesh.new()
		boot.size = Vector3(0.24, 0.30, 0.44)
		_add(boot, Vector3(x, 0.24, 0.02), magenta, Vector3.ZERO, 0.015)
		var lace := BoxMesh.new()
		lace.size = Vector3(0.10, 0.16, 0.02)
		_add(lace, Vector3(x, 0.28, 0.23), chalk, Vector3.ZERO, 0.005)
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

	# --- legs: asymmetric leggings (one magenta, one ink) with ink knee
	# pads + white X marks (reference: sheet's mismatched leg colors) ---
	var thigh := BoxMesh.new()
	thigh.size = Vector3(0.16, 0.34, 0.18)
	var shin := BoxMesh.new()
	shin.size = Vector3(0.14, 0.32, 0.16)
	var knee := BoxMesh.new()
	knee.size = Vector3(0.18, 0.15, 0.20)
	var knee_x := BoxMesh.new()
	knee_x.size = Vector3(0.07, 0.07, 0.02)
	for side in [-1.0, 1.0]:
		var leg_mat: Material = magenta if side < 0.0 else ink
		_add(thigh, Vector3(side * 0.18, 0.72, 0.0), leg_mat, Vector3.ZERO, 0.015)
		_add(shin, Vector3(side * 0.18, 0.44, 0.0), leg_mat, Vector3.ZERO, 0.015)
		_add(knee, Vector3(side * 0.18, 0.56, 0.03), ink, Vector3.ZERO, 0.012)
		# White X marks on knee pads (reference: prominent X marks).
		_add(knee_x, Vector3(side * 0.18 - 0.035, 0.56, 0.14), chalk, Vector3(0, 0, 45), 0.005)
		_add(knee_x, Vector3(side * 0.18 + 0.035, 0.56, 0.14), chalk, Vector3(0, 0, -45), 0.005)

	# --- hips (blue denim shorts with ink belt + skull buckle) ---
	var hips := BoxMesh.new()
	hips.size = Vector3(0.42, 0.22, 0.26)
	_add(hips, Vector3(0, 0.94, 0), denim, Vector3.ZERO, 0.015)
	var hip_trim := BoxMesh.new()
	hip_trim.size = Vector3(0.44, 0.05, 0.28)
	_add(hip_trim, Vector3(0, 0.84, 0), deep, Vector3.ZERO, 0.01)
	var belt := BoxMesh.new()
	belt.size = Vector3(0.44, 0.05, 0.28)
	_add(belt, Vector3(0, 1.04, 0), ink, Vector3.ZERO, 0.008)
	# Skull belt buckle (reference: prominent skull belt buckle).
	var skull := BoxMesh.new()
	skull.size = Vector3(0.07, 0.07, 0.04)
	_add(skull, Vector3(0, 0.94, 0.14), chalk, Vector3.ZERO, 0.008)

	# --- torso: bare midriff + black crop top with orange trim (reference:
	# sheet shows skin at the waist under a cropped black tank) ---
	var waist := BoxMesh.new()
	waist.size = Vector3(0.32, 0.16, 0.22)
	_add(waist, Vector3(0, 1.12, 0), skin, Vector3.ZERO, 0.012)
	var torso := BoxMesh.new()
	torso.size = Vector3(0.44, 0.40, 0.28)
	_add(torso, Vector3(0, 1.40, 0), ink, Vector3.ZERO, 0.02)
	# Orange trim on tank top hem + neckline (reference: orange trim on black tank).
	var trim := BoxMesh.new()
	trim.size = Vector3(0.46, 0.04, 0.30)
	_add(trim, Vector3(0, 1.58, 0), orange, Vector3.ZERO, 0.008)
	var hem := BoxMesh.new()
	hem.size = Vector3(0.46, 0.04, 0.30)
	_add(hem, Vector3(0, 1.22, 0), orange, Vector3.ZERO, 0.008)
	# Chest plate: team-colored RR panel on the tank.
	var chest := BoxMesh.new()
	chest.size = Vector3(0.32, 0.26, 0.05)
	_add(chest, Vector3(0, 1.40, 0.15), deep, Vector3.ZERO, 0.01)

	# --- chest logo (RR, team color on black tank) ---
	var logo := Label3D.new()
	logo.text = "RR"
	logo.font_size = 56
	logo.pixel_size = 0.003
	logo.modulate = _team_color
	logo.outline_size = 8
	logo.outline_modulate = INK
	logo.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	logo.position = Vector3(0, 1.40, 0.19)
	add_child(logo)

	# --- arms: slim skin with ink elbow pads + ink spiked shoulder pad
	# (reference: black spiked pauldron with white spikes) ---
	var upper := BoxMesh.new()
	upper.size = Vector3(0.13, 0.30, 0.15)
	var fore := BoxMesh.new()
	fore.size = Vector3(0.11, 0.28, 0.13)
	var elbow := BoxMesh.new()
	elbow.size = Vector3(0.15, 0.13, 0.17)
	var shoulder := BoxMesh.new()
	shoulder.size = Vector3(0.20, 0.14, 0.20)
	var spike := PrismMesh.new()
	spike.size = Vector3(0.06, 0.12, 0.06)
	var glove := BoxMesh.new()
	glove.size = Vector3(0.12, 0.12, 0.14)
	var wrist := BoxMesh.new()
	wrist.size = Vector3(0.13, 0.08, 0.15)
	for side in [-1.0, 1.0]:
		# Ink shoulder pad with three white spikes (reference: spiked pauldron).
		_add(shoulder, Vector3(side * 0.32, 1.52, 0), ink, Vector3.ZERO, 0.012)
		_add(spike, Vector3(side * 0.32 - 0.06, 1.62, 0), chalk, Vector3(0, 0, 30), 0.005)
		_add(spike, Vector3(side * 0.32, 1.64, 0), chalk, Vector3.ZERO, 0.005)
		_add(spike, Vector3(side * 0.32 + 0.06, 1.62, 0), chalk, Vector3(0, 0, -30), 0.005)
		_add(upper, Vector3(side * 0.32, 1.34, 0), skin, Vector3.ZERO, 0.012)
		_add(elbow, Vector3(side * 0.32, 1.18, 0.02), ink, Vector3.ZERO, 0.01)
		_add(fore, Vector3(side * 0.32, 1.04, 0), skin, Vector3.ZERO, 0.012)
		# Ink wrist guard above blue fingerless glove (reference: blue gloves).
		_add(wrist, Vector3(side * 0.32, 0.96, 0), ink, Vector3.ZERO, 0.008)
		_add(glove, Vector3(side * 0.32, 0.88, 0), denim, Vector3.ZERO, 0.008)

	# --- head: skin sphere, helmet with white stripe, ponytail (reference look) ---
	var head := SphereMesh.new()
	head.radius = 0.23
	head.height = 0.46
	head.radial_segments = 16
	head.rings = 8
	_add(head, Vector3(0, 1.82, 0), skin, Vector3.ZERO, 0.015)

	# Helmet: team-colored dome with white stripe (reference: blue helmet with white stripe).
	var helmet := SphereMesh.new()
	helmet.radius = 0.24
	helmet.height = 0.30
	helmet.radial_segments = 16
	helmet.rings = 8
	_add(helmet, Vector3(0, 1.95, 0), team, Vector3.ZERO, 0.012)

	# Helmet white stripe (vertical stripe down the center).
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.06, 0.32, 0.26)
	_add(stripe, Vector3(0, 1.95, 0), ToonMaterials.toon(CHALK, 2.0, 0.3), Vector3.ZERO, 0.008)

	# Face: ink eyes + mouth (reference: stylized derby face reads at distance).
	var eye := BoxMesh.new()
	eye.size = Vector3(0.06, 0.04, 0.02)
	_add(eye, Vector3(-0.09, 1.84, 0.22), ink, Vector3.ZERO, 0.005)
	_add(eye, Vector3(0.09, 1.84, 0.22), ink, Vector3.ZERO, 0.005)
	var mouth := BoxMesh.new()
	mouth.size = Vector3(0.10, 0.03, 0.02)
	_add(mouth, Vector3(0, 1.74, 0.22), ink, Vector3.ZERO, 0.005)

	# Ponytail: magenta hair sticking out the back (reference: prominent
	# magenta ponytail + magenta side tufts framing the face).
	var ponytail := CylinderMesh.new()
	ponytail.top_radius = 0.09
	ponytail.bottom_radius = 0.04
	ponytail.height = 0.40
	ponytail.radial_segments = 8
	_add(ponytail, Vector3(0, 1.85, -0.26), magenta, Vector3(-30, 0, 0), 0.01)
	var tuft := PrismMesh.new()
	tuft.size = Vector3(0.08, 0.22, 0.08)
	_add(tuft, Vector3(-0.20, 1.86, -0.10), magenta, Vector3(-20, 0, 25), 0.008)
	_add(tuft, Vector3(0.20, 1.86, -0.10), magenta, Vector3(-20, 0, -25), 0.008)

	# Spiky hair: dark prisms fanning up/back from the crown (signature look).
	# Reference: hair is prominent and spiky, reads as a silhouette.
	var hair_spike: PrismMesh = PrismMesh.new()
	hair_spike.size = Vector3(0.16, 0.34, 0.16)
	for i in range(7):
		var t := float(i) / 6.0
		var sx := lerpf(-0.18, 0.18, t)
		var lean := lerpf(-45.0, 45.0, t)
		_add(hair_spike, Vector3(sx, 2.08, -0.06), hair, Vector3(-55.0, lean, 0), 0.008)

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

	# --- additional detail: choker with orange pendant (reference look) ---
	var choker := CylinderMesh.new()
	choker.top_radius = 0.16
	choker.bottom_radius = 0.16
	choker.height = 0.04
	choker.radial_segments = 12
	_add(choker, Vector3(0, 1.62, 0), ink, Vector3.ZERO, 0.006)
	var pendant := BoxMesh.new()
	pendant.size = Vector3(0.04, 0.04, 0.02)
	_add(pendant, Vector3(0, 1.60, 0.15), orange, Vector3.ZERO, 0.005)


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
