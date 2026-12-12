class_name BallVisuals
extends Node3D
## Visual representation of the ball.

var ball_mesh: MeshInstance3D


func _ready() -> void:
	build_visuals()


func build_visuals() -> void:
	var sphere = SphereMesh.new()
	sphere.radius = 0.3
	sphere.height = 0.6
	ball_mesh = MeshInstance3D.new()
	ball_mesh.mesh = sphere
	ball_mesh.position = Vector3(0, 0.3, 0)

	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.8, 0.0)  # Gold/yellow
	ball_mesh.material_override = mat
	add_child(ball_mesh)


func update_position(position: Vector3) -> void:
	global_position = position
