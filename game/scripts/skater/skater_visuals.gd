class_name SkaterVisuals
extends Node3D
## Visual representation of a skater: capsule body, team color, direction indicator.

var skater_id: int = 0
var team_id: int = 0
var body_mesh: MeshInstance3D
var direction_indicator: MeshInstance3D


func _ready() -> void:
	build_visuals()


func build_visuals() -> void:
	# Body (capsule)
	var capsule = CapsuleMesh.new()
	capsule.radius = 0.4
	capsule.height = 1.8
	body_mesh = MeshInstance3D.new()
	body_mesh.mesh = capsule
	body_mesh.position = Vector3(0, 0.9, 0)

	var mat = StandardMaterial3D.new()
	if team_id == Team.TeamId.RIOT:
		mat.albedo_color = Color(1.0, 0.0, 0.4)  # Magenta
	else:
		mat.albedo_color = Color(0.4, 1.0, 0.2)  # Lime
	body_mesh.material_override = mat
	add_child(body_mesh)

	# Direction indicator (cone pointing forward)
	var cone = PrismMesh.new()
	cone.size = Vector3(0.3, 0.3, 0.6)
	direction_indicator = MeshInstance3D.new()
	direction_indicator.mesh = cone
	direction_indicator.position = Vector3(0, 1.2, 0.5)
	var cone_mat = StandardMaterial3D.new()
	cone_mat.albedo_color = Color(1, 1, 1, 0.8)
	direction_indicator.material_override = cone_mat
	add_child(direction_indicator)


func update_visuals(position: Vector3, facing: float) -> void:
	global_position = position
	rotation.y = facing
