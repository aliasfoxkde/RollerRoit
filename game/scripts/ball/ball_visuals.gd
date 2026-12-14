class_name BallVisuals
extends Node3D
## The match ball: a glowing magenta puck with a star emblem and neon ring,
## reading clearly against the dark asphalt (per art reference "BALL / PUCK").

const PUCK := Color("#FF2E91")
const PUCK_DEEP := Color("#8F1459")
const INK := Color("#101116")
const CHALK := Color("#F4F0E8")

var ball_mesh: MeshInstance3D
var _glow_ring: MeshInstance3D


func _ready() -> void:
	build_visuals()


func build_visuals() -> void:
	# Main puck body: flat magenta cylinder, cel-shaded with neon glow.
	# Reference: the ball is a prominent pink star puck, readable at gameplay
	# distance. Scale up from 0.4 to 0.55 radius for visibility.
	var puck := CylinderMesh.new()
	puck.top_radius = 0.55
	puck.bottom_radius = 0.55
	puck.height = 0.22
	puck.radial_segments = 32
	ball_mesh = MeshInstance3D.new()
	ball_mesh.mesh = puck
	ball_mesh.position = Vector3(0, 0.22, 0)
	ball_mesh.material_override = ToonMaterials.toon(PUCK, 3.0, 0.5)
	ToonMaterials.add_outline(ball_mesh, 0.025)
	add_child(ball_mesh)

	# Deep magenta rim ring around the puck edge.
	var rim := CylinderMesh.new()
	rim.top_radius = 0.58
	rim.bottom_radius = 0.58
	rim.height = 0.14
	rim.radial_segments = 32
	var rim_inst := MeshInstance3D.new()
	rim_inst.mesh = rim
	rim_inst.position = Vector3(0, 0.22, 0)
	rim_inst.material_override = ToonMaterials.toon(PUCK_DEEP, 2.0, 0.3)
	add_child(rim_inst)

	# Star emblem on top (chalk, flat-facing up) — bright and readable.
	var star := Label3D.new()
	star.text = "★"
	star.font_size = 120
	star.pixel_size = 0.005
	star.modulate = CHALK
	star.outline_size = 8
	star.outline_modulate = INK
	star.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	star.position = Vector3(0, 0.33, 0)
	star.rotation_degrees = Vector3(-90, 0, 0)
	add_child(star)

	# Neon glow ring on the ground beneath the puck (soft halo).
	var glow := CylinderMesh.new()
	glow.top_radius = 0.75
	glow.bottom_radius = 0.75
	glow.height = 0.01
	glow.radial_segments = 32
	_glow_ring = MeshInstance3D.new()
	_glow_ring.mesh = glow
	_glow_ring.position = Vector3(0, 0.02, 0)
	_glow_ring.material_override = ToonMaterials.neon(PUCK, 0.6)
	add_child(_glow_ring)


func update_position(position: Vector3) -> void:
	global_position = position
