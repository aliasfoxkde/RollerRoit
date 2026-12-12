class_name ArenaPolish
extends Node3D
## Arena atmosphere: crowd silhouettes ringing the stands, team banners above
## each home end, and coloured graffiti panels on the wall faces. Decorative
## only — never mutates gameplay state.

const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const RIOT := Color("#FF2E91")
const BLITZ := Color("#B7F52B")
const CYAN := Color("#36D9F2")

# Match the greybox arena extents (see GameConfig defaults).
const ARENA_HALF_WIDTH := 30.0
const ARENA_HALF_LENGTH := 45.0

var crowd_instances: Array[Node3D] = []


func _ready() -> void:
	_create_crowd()
	_create_signage()
	_create_graffiti()


func _create_crowd() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	# Long sides (east/west): rows of spectators running along z.
	for side in [-1.0, 1.0]:
		for row in range(3):
			var x: float = side * (ARENA_HALF_WIDTH + 3.0 + row * 2.2)
			for i in range(15):
				var z := lerpf(-ARENA_HALF_LENGTH + 5.0, ARENA_HALF_LENGTH - 5.0, i / 14.0)
				_add_crowd(Vector3(x + rng.randf_range(-0.6, 0.6), 0.0, z + rng.randf_range(-0.6, 0.6)), rng)
	# Short ends (north/south): rows of spectators running along x.
	for side in [-1.0, 1.0]:
		for row in range(2):
			var z: float = side * (ARENA_HALF_LENGTH + 3.0 + row * 2.2)
			for i in range(11):
				var x := lerpf(-ARENA_HALF_WIDTH + 5.0, ARENA_HALF_WIDTH - 5.0, i / 10.0)
				_add_crowd(Vector3(x + rng.randf_range(-0.6, 0.6), 0.0, z + rng.randf_range(-0.6, 0.6)), rng)


func _add_crowd(pos: Vector3, _rng: RandomNumberGenerator) -> void:
	var member := Node3D.new()
	member.position = pos
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.13, 0.13, 0.16)
	body_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.4
	capsule.radius = 0.28
	body.mesh = capsule
	body.position = Vector3(0, 0.7, 0)
	body.material_override = body_mat
	member.add_child(body)

	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.18
	sphere.height = 0.36
	head.mesh = sphere
	head.position = Vector3(0, 1.55, 0)
	head.material_override = body_mat
	member.add_child(head)

	add_child(member)
	crowd_instances.append(member)


func _create_signage() -> void:
	# Team banners above each home end, facing the arena centre.
	_add_sign("RIOT", RIOT, Vector3(0, 9, -ARENA_HALF_LENGTH - 2.0), 0.0)
	_add_sign("BLITZ", BLITZ, Vector3(0, 9, ARENA_HALF_LENGTH + 2.0), PI)


func _add_sign(team_name: String, color: Color, pos: Vector3, yaw: float) -> void:
	var sign_node := Node3D.new()
	sign_node.position = pos
	sign_node.rotation.y = yaw

	var panel := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(11, 3.2, 0.3)
	panel.mesh = box
	var panel_mat := StandardMaterial3D.new()
	panel_mat.albedo_color = INK
	panel.material_override = panel_mat
	sign_node.add_child(panel)

	var label := Label3D.new()
	label.text = team_name
	label.font_size = 96
	label.pixel_size = 0.02
	label.modulate = color
	label.outline_size = 12
	label.outline_modulate = INK
	label.position = Vector3(0, 0, 0.2)
	sign_node.add_child(label)

	add_child(sign_node)


func _create_graffiti() -> void:
	# Coloured accent panels on the inner wall faces (procedural graffiti).
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var palette := [RIOT, BLITZ, CYAN, CHALK]
	for i in range(14):
		var panel := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(rng.randf_range(1.5, 3.5), rng.randf_range(1.0, 2.5), 0.1)
		panel.mesh = box

		var y := rng.randf_range(1.5, 4.0)
		var t := rng.randf()
		var pos: Vector3
		var rot_y: float
		match i % 4:
			0:  # east wall, inner face points -x
				pos = Vector3(ARENA_HALF_WIDTH - 0.1, y, lerpf(-ARENA_HALF_LENGTH + 5.0, ARENA_HALF_LENGTH - 5.0, t))
				rot_y = PI / 2.0
			1:  # west wall, inner face points +x
				pos = Vector3(-ARENA_HALF_WIDTH + 0.1, y, lerpf(-ARENA_HALF_LENGTH + 5.0, ARENA_HALF_LENGTH - 5.0, t))
				rot_y = -PI / 2.0
			2:  # north wall, inner face points -z
				pos = Vector3(lerpf(-ARENA_HALF_WIDTH + 5.0, ARENA_HALF_WIDTH - 5.0, t), y, ARENA_HALF_LENGTH - 0.1)
				rot_y = PI
			_:  # south wall, inner face points +z
				pos = Vector3(lerpf(-ARENA_HALF_WIDTH + 5.0, ARENA_HALF_WIDTH - 5.0, t), y, -ARENA_HALF_LENGTH + 0.1)
				rot_y = 0.0

		panel.position = pos
		panel.rotation.y = rot_y
		var color: Color = palette[i % palette.size()]
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 0.3
		panel.material_override = mat
		add_child(panel)


func animate_crowd(time: float) -> void:
	# Gentle bob so the crowd reads as alive; never dips below the floor.
	for i in range(crowd_instances.size()):
		var member := crowd_instances[i]
		var offset := float(i) * 0.37
		member.position.y = (sin(time * 2.0 + offset) * 0.5 + 0.5) * 0.2