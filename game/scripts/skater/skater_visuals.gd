class_name SkaterVisuals
extends Node3D
## Comic cel-shaded roller-derby skater: skates + wheels, padded legs,
## team-colored jersey torso, shoulder pads, helmeted head with visor, back
## jersey number. Built facing +Z at local origin (feet on the ground).
## The parent SkaterController drives position and facing (rotation.y); this
## node only builds geometry. Ink outlines via ToonMaterials for the comic look.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const SKIN := Color("#E8B892")
const SKIN_SHADE := Color("#C99873")
const METAL := Color("#8A8F9C")

var skater_id: int = 0
var team_id: int = 0

var _team_color: Color
var _team_deep: Color


func _ready() -> void:
	if team_id == Team.TeamId.RIOT:
		_team_color = RIOT_PINK
		_team_deep = RIOT_DEEP
	else:
		_team_color = BLITZ_LIME
		_team_deep = BLITZ_DEEP
	build_visuals()


func _add(mesh: Mesh, pos: Vector3, mat: Material, rot_deg := Vector3.ZERO,
		outline := 0.0) -> MeshInstance3D:
	return ToonMaterials.outlined(self, mesh, pos, mat, rot_deg, outline)


func build_visuals() -> void:
	var ink := ToonMaterials.ink(INK)
	var team := ToonMaterials.toon(_team_color, 3.0, 0.35)
	var deep := ToonMaterials.toon(_team_deep, 3.0, 0.25)
	var chalk := ToonMaterials.toon(CHALK, 2.0, 0.2)
	var skin := ToonMaterials.toon(SKIN, 3.0, 0.2)
	var skin_shade := ToonMaterials.toon(SKIN_SHADE, 3.0, 0.15)
	var metal := ToonMaterials.toon(METAL, 2.0, 0.4)
	var neon_team := ToonMaterials.neon(_team_color, 0.7)

	# --- skates: boot + 4 wheels each (left/right) ---
	for side in [-1.0, 1.0]:
		var x: float = side * 0.24
		# Boot (team deep with chalk toe cap)
		_add(BoxMesh.new(), Vector3(x, 0.18, 0.02), deep, Vector3.ZERO, 0.015)
		var toe := BoxMesh.new()
		toe.size = Vector3(0.2, 0.12, 0.14)
		_add(toe, Vector3(x, 0.14, 0.16), chalk, Vector3.ZERO, 0.012)
		# Wheels (front/back pairs), cylinder axis along X so they roll forward.
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.075
		wheel.bottom_radius = 0.075
		wheel.height = 0.07
		wheel.radial_segments = 12
		for wz in [0.18, -0.18]:
			_add(wheel, Vector3(x, 0.075, wz), neon_team, Vector3(0, 0, 90), 0.01)

	# --- legs: skin with team shorts and knee pads (reference look) ---
	var leg := BoxMesh.new()
	leg.size = Vector3(0.17, 0.44, 0.19)
	var knee := BoxMesh.new()
	knee.size = Vector3(0.19, 0.14, 0.21)
	for side in [-1.0, 1.0]:
		_add(leg, Vector3(side * 0.19, 0.50, 0.0), skin, Vector3.ZERO, 0.015)
		_add(knee, Vector3(side * 0.19, 0.42, 0.02), team, Vector3.ZERO, 0.012)

	# --- hips (team-colored shorts) ---
	var hips := BoxMesh.new()
	hips.size = Vector3(0.44, 0.2, 0.26)
	_add(hips, Vector3(0, 0.74, 0), deep, Vector3.ZERO, 0.015)

	# --- torso (team-colored jersey, cel-shaded) ---
	var torso := CapsuleMesh.new()
	torso.radius = 0.33
	torso.height = 0.72
	_add(torso, Vector3(0, 1.06, 0), team, Vector3.ZERO, 0.02)

	# --- chest stripe (chalk accent) ---
	var stripe := BoxMesh.new()
	stripe.size = Vector3(0.5, 0.1, 0.36)
	_add(stripe, Vector3(0, 1.12, 0), chalk, Vector3.ZERO, 0.012)

	# --- chest logo (RR, chalk on team jersey) ---
	var logo := Label3D.new()
	logo.text = "RR"
	logo.font_size = 48
	logo.pixel_size = 0.004
	logo.modulate = CHALK
	logo.outline_size = 6
	logo.outline_modulate = INK
	logo.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	logo.position = Vector3(0, 1.22, 0.34)
	add_child(logo)

	# --- shoulder pads (team deep) ---
	var shoulders := BoxMesh.new()
	shoulders.size = Vector3(0.66, 0.18, 0.36)
	_add(shoulders, Vector3(0, 1.36, 0), deep, Vector3.ZERO, 0.018)

	# --- arms (skin with elbow pads) ---
	var arm := BoxMesh.new()
	arm.size = Vector3(0.13, 0.4, 0.15)
	var elbow := BoxMesh.new()
	elbow.size = Vector3(0.15, 0.12, 0.17)
	for side in [-1.0, 1.0]:
		_add(arm, Vector3(side * 0.42, 1.12, 0), skin, Vector3.ZERO, 0.012)
		_add(elbow, Vector3(side * 0.42, 1.0, 0.02), deep, Vector3.ZERO, 0.01)

	# --- head: skin sphere, team headband, spiky hair (reference look) ---
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.4
	head.radial_segments = 16
	head.rings = 8
	_add(head, Vector3(0, 1.60, 0), skin, Vector3.ZERO, 0.015)

	# Headband (team color) around the forehead.
	var band := CylinderMesh.new()
	band.top_radius = 0.205
	band.bottom_radius = 0.205
	band.height = 0.07
	band.radial_segments = 16
	_add(band, Vector3(0, 1.70, 0), neon_team, Vector3.ZERO, 0.01)

	# Spiky hair: ink cones fanning back from the crown.
	var spike: PrismMesh = PrismMesh.new()
	spike.size = Vector3(0.12, 0.22, 0.12)
	var hair := ToonMaterials.ink(Color(0.16, 0.14, 0.18))
	for i in range(5):
		var t := float(i) / 4.0
		var sx := lerpf(-0.14, 0.14, t)
		var lean := lerpf(-35.0, 35.0, t)
		_add(spike, Vector3(sx, 1.82, -0.04), hair, Vector3(-55.0, lean, 0), 0.008)

	# --- eyes (ink, forward direction cue, +Z) ---
	var eye := BoxMesh.new()
	eye.size = Vector3(0.05, 0.06, 0.03)
	_add(eye, Vector3(-0.08, 1.62, 0.18), ink, Vector3.ZERO, 0.006)
	_add(eye, Vector3(0.08, 1.62, 0.18), ink, Vector3.ZERO, 0.006)

	# --- mouth guard (chalk, below eyes) ---
	var guard := BoxMesh.new()
	guard.size = Vector3(0.14, 0.05, 0.04)
	_add(guard, Vector3(0, 1.52, 0.18), chalk, Vector3.ZERO, 0.008)

	# --- back jersey number (readable from behind / chase cam) ---
	var number := Label3D.new()
	number.text = str(skater_id + 1)
	number.font_size = 64
	number.pixel_size = 0.006
	number.modulate = CHALK
	number.outline_size = 8
	number.outline_modulate = INK
	number.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	number.position = Vector3(0, 1.08, -0.34)
	number.rotation_degrees = Vector3(0, 180, 0)
	add_child(number)


func update_visuals(position: Vector3, _facing: float) -> void:
	# Position sync. Facing is driven by the parent SkaterController
	# (rotation.y = data.facing); re-applying it here would double-rotate,
	# so this node keeps local rotation at zero and inherits the parent's.
	global_position = position