class_name SkaterVisuals
extends Node3D
## Skater representation: team-colored body, deep-tone helmet, chalk facing
## cone and a carrier ring. Readability per docs/art/art-bible.md: team ID and
## possession must read at gameplay distance.

const CHALK := Color("#F4F0E8")

var skater_id: int = 0
var team_id: int = 0
var body_mesh: MeshInstance3D
var direction_indicator: MeshInstance3D
var carrier_ring: MeshInstance3D


func _ready() -> void:
	build_visuals()


func build_visuals() -> void:
	var team_color: Color = Team.TEAM_COLORS[team_id]
	var deep_color: Color = Team.TEAM_DEEP_COLORS[team_id]

	var capsule := CapsuleMesh.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	body_mesh = MeshInstance3D.new()
	body_mesh.mesh = capsule
	body_mesh.position = Vector3(0, 0.9, 0)
	body_mesh.material_override = _mat(team_color)
	add_child(body_mesh)

	var helmet := SphereMesh.new()
	helmet.radius = 0.24
	helmet.height = 0.48
	var head := MeshInstance3D.new()
	head.mesh = helmet
	head.position = Vector3(0, 1.85, 0)
	head.material_override = _mat(deep_color)
	add_child(head)

	var cone := PrismMesh.new()
	cone.size = Vector3(0.3, 0.3, 0.6)
	direction_indicator = MeshInstance3D.new()
	direction_indicator.mesh = cone
	direction_indicator.position = Vector3(0, 1.2, 0.5)
	direction_indicator.material_override = _mat(Color(1, 1, 1, 0.85))
	add_child(direction_indicator)

	var ring := TorusMesh.new()
	ring.inner_radius = 0.5
	ring.outer_radius = 0.62
	carrier_ring = MeshInstance3D.new()
	carrier_ring.mesh = ring
	carrier_ring.position = Vector3(0, 0.06, 0)
	carrier_ring.rotation_degrees = Vector3(-90, 0, 0)
	carrier_ring.material_override = _mat(CHALK)
	carrier_ring.visible = false
	add_child(carrier_ring)


func _mat(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	return mat


func update_visuals(position: Vector3, facing: float) -> void:
	global_position = position
	rotation.y = facing


func set_carrier(is_carrier: bool) -> void:
	carrier_ring.visible = is_carrier