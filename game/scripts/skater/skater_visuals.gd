class_name SkaterVisuals
extends Node3D
## Readable roller-derby skater: skates + wheels, legs, team-colored torso,
## helmeted head, back jersey number and a forward visor. Built facing +Z at
## local origin (feet on the ground). The parent SkaterController drives
## position and facing (rotation.y); this node only builds geometry.

const RIOT_PINK := Color("#FF2E91")
const RIOT_DEEP := Color("#8F1459")
const BLITZ_LIME := Color("#B7F52B")
const BLITZ_DEEP := Color("#527D16")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const SKIN := Color("#E8B892")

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


func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	m.metallic = 0.0
	return m


func _add(mesh: Mesh, pos: Vector3, mat: StandardMaterial3D, rot_deg := Vector3.ZERO) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.material_override = mat
	add_child(inst)
	return inst


func build_visuals() -> void:
	var ink := _mat(INK)
	var team := _mat(_team_color)
	var deep := _mat(_team_deep)
	var chalk := _mat(CHALK)
	var skin := _mat(SKIN)

	# --- skates: boot + 4 wheels each (left/right) ---
	for side in [-1.0, 1.0]:
		var x: float = side * 0.22
		# Boot
		_add(BoxMesh.new(), Vector3(x, 0.16, 0.02), deep)
		# Wheels (front/back pairs), cylinder axis along X so they roll forward.
		var wheel := CylinderMesh.new()
		wheel.top_radius = 0.07
		wheel.bottom_radius = 0.07
		wheel.height = 0.06
		wheel.radial_segments = 12
		for wz in [0.16, -0.16]:
			_add(wheel, Vector3(x, 0.07, wz), chalk, Vector3(0, 0, 90))

	# --- legs (short, ink) ---
	var leg := BoxMesh.new()
	leg.size = Vector3(0.16, 0.42, 0.18)
	for side in [-1.0, 1.0]:
		_add(leg, Vector3(side * 0.18, 0.48, 0.0), ink)

	# --- torso (team-colored jersey) ---
	var torso := CapsuleMesh.new()
	torso.radius = 0.32
	torso.height = 0.78
	_add(torso, Vector3(0, 1.02, 0), team)

	# --- shoulders (team deep) ---
	var shoulders := BoxMesh.new()
	shoulders.size = Vector3(0.62, 0.16, 0.34)
	_add(shoulders, Vector3(0, 1.32, 0), deep)

	# --- head + helmet ---
	var head := SphereMesh.new()
	head.radius = 0.2
	head.height = 0.4
	head.radial_segments = 16
	head.rings = 8
	_add(head, Vector3(0, 1.56, 0), skin)

	var helmet := SphereMesh.new()
	helmet.radius = 0.22
	helmet.height = 0.44
	helmet.radial_segments = 16
	helmet.rings = 8
	_add(helmet, Vector3(0, 1.62, 0), deep)

	# --- visor (forward direction cue, +Z) ---
	var visor := BoxMesh.new()
	visor.size = Vector3(0.26, 0.1, 0.06)
	_add(visor, Vector3(0, 1.54, 0.2), ink)

	# --- back jersey number (readable from behind / chase cam) ---
	var number := Label3D.new()
	number.text = str(skater_id + 1)
	number.font_size = 64
	number.pixel_size = 0.006
	number.modulate = CHALK
	number.outline_size = 8
	number.outline_modulate = INK
	number.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	number.position = Vector3(0, 1.05, -0.33)
	number.rotation_degrees = Vector3(0, 180, 0)
	add_child(number)


func update_visuals(position: Vector3, _facing: float) -> void:
	# Position sync. Facing is driven by the parent SkaterController
	# (rotation.y = data.facing); re-applying it here would double-rotate,
	# so this node keeps local rotation at zero and inherits the parent's.
	global_position = position