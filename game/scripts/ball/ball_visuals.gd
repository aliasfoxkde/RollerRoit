class_name BallVisuals
extends Node3D
## The match ball: a glowing gold sphere with a dark equatorial band so it
## reads clearly against the dark asphalt.

const GOLD := Color("#FFC53D")
const INK := Color("#101116")

var ball_mesh: MeshInstance3D


func _ready() -> void:
	build_visuals()


func build_visuals() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 0.3
	sphere.height = 0.6
	sphere.radial_segments = 24
	sphere.rings = 16
	ball_mesh = MeshInstance3D.new()
	ball_mesh.mesh = sphere
	ball_mesh.position = Vector3(0, 0.3, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = GOLD
	mat.emission_enabled = true
	mat.emission = GOLD
	mat.emission_energy_multiplier = 0.45
	mat.roughness = 0.4
	ball_mesh.material_override = mat
	add_child(ball_mesh)

	# Dark equatorial band (panel-line look), slightly larger than the ball.
	var band := CylinderMesh.new()
	band.top_radius = 0.305
	band.bottom_radius = 0.305
	band.height = 0.07
	band.radial_segments = 24
	var band_inst := MeshInstance3D.new()
	band_inst.mesh = band
	band_inst.position = Vector3(0, 0.3, 0)
	var band_mat := StandardMaterial3D.new()
	band_mat.albedo_color = INK
	band_mat.roughness = 0.9
	band_inst.material_override = band_mat
	add_child(band_inst)


func update_position(position: Vector3) -> void:
	global_position = position