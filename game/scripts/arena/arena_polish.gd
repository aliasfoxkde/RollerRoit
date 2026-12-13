class_name ArenaPolish
extends Node3D
## Stadium atmosphere: tiered stands ringing the arena, a colorful crowd,
## neon "ROLLER RIOT" billboards, jumbotron screens and a distant city
## skyline. Decorative only — never mutates gameplay state.

const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const RIOT := Color("#FF2E91")
const BLITZ := Color("#B7F52B")
const CYAN := Color("#36D9F2")
const CONCRETE := Color("#6E6A62")
const SKYLINE := Color("#1A2030")

# Match the greybox arena extents (see GameConfig defaults).
const ARENA_HALF_WIDTH := 30.0
const ARENA_HALF_LENGTH := 45.0

var crowd_instances: Array[Node3D] = []


func _ready() -> void:
	_create_stands()
	_create_crowd()
	_create_billboards()
	_create_skyline()


# --- tiered stands -----------------------------------------------------------

func _create_stands() -> void:
	# Concrete tiers rising outward/upward around the arena perimeter.
	var tiers := 5
	var tier_h := 1.1
	var tier_d := 2.4
	for t in range(tiers):
		var y := t * tier_h + tier_h / 2.0
		var out := 4.0 + t * tier_d
		# Long sides (east/west)
		var side_len := ARENA_HALF_LENGTH * 2 + out * 2
		_box(Vector3(tier_d, tier_h, side_len), Vector3(ARENA_HALF_WIDTH + out, y, 0), _concrete_mat())
		_box(Vector3(tier_d, tier_h, side_len), Vector3(-ARENA_HALF_WIDTH - out, y, 0), _concrete_mat())
		# Short ends (north/south)
		var end_len := ARENA_HALF_WIDTH * 2 + 2.0
		_box(Vector3(end_len, tier_h, tier_d), Vector3(0, y, ARENA_HALF_LENGTH + out), _concrete_mat())
		_box(Vector3(end_len, tier_h, tier_d), Vector3(0, y, -ARENA_HALF_LENGTH - out), _concrete_mat())


func _concrete_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = CONCRETE
	m.roughness = 0.95
	m.metallic = 0.0
	return m


func _box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.material_override = mat
	add_child(inst)
	return inst


# --- crowd -------------------------------------------------------------------

func _create_crowd() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	var palette := [RIOT, BLITZ, CYAN, CHALK, Color("#FFB13D"), Color("#9B5DE5")]
	# Long sides (east/west): rows of spectators on the tiers.
	for side in [-1.0, 1.0]:
		for row in range(4):
			var x: float = side * (ARENA_HALF_WIDTH + 4.5 + row * 2.4)
			var y: float = row * 1.1 + 0.4
			for i in range(16):
				var z := lerpf(-ARENA_HALF_LENGTH + 4.0, ARENA_HALF_LENGTH - 4.0, i / 15.0)
				_add_crowd(Vector3(x + rng.randf_range(-0.5, 0.5), y, z + rng.randf_range(-0.5, 0.5)),
						palette[rng.randi_range(0, palette.size() - 1)], rng)
	# Short ends (north/south).
	for side in [-1.0, 1.0]:
		for row in range(3):
			var z: float = side * (ARENA_HALF_LENGTH + 4.5 + row * 2.4)
			var y: float = row * 1.1 + 0.4
			for i in range(12):
				var x := lerpf(-ARENA_HALF_WIDTH + 4.0, ARENA_HALF_WIDTH - 4.0, i / 11.0)
				_add_crowd(Vector3(x + rng.randf_range(-0.5, 0.5), y, z + rng.randf_range(-0.5, 0.5)),
						palette[rng.randi_range(0, palette.size() - 1)], rng)


func _add_crowd(pos: Vector3, color: Color, _rng: RandomNumberGenerator) -> void:
	var member := Node3D.new()
	member.position = pos
	member.set_meta("base_y", pos.y)
	# Body: small colored capsule (team-color splash in the crowd).
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = color
	body_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.height = 1.0
	capsule.radius = 0.24
	body.mesh = capsule
	body.position = Vector3(0, 0.5, 0)
	body.material_override = body_mat
	member.add_child(body)
	# Head: ink sphere.
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.15
	sphere.height = 0.3
	head.mesh = sphere
	head.position = Vector3(0, 1.15, 0)
	head.material_override = ToonMaterials.ink(Color(0.15, 0.15, 0.18))
	member.add_child(head)
	add_child(member)
	crowd_instances.append(member)


# --- neon billboards + jumbotrons --------------------------------------------

func _create_billboards() -> void:
	# Large "ROLLER RIOT" neon signs mounted above the stands on the long sides.
	_add_billboard("ROLLER\nRIOT", RIOT, Vector3(ARENA_HALF_WIDTH + 14, 12, 0), -PI / 2.0)
	_add_billboard("ROLLER\nRIOT", BLITZ, Vector3(-ARENA_HALF_WIDTH - 14, 12, 0), PI / 2.0)
	# Team banners above each home end.
	_add_billboard("RIOT", RIOT, Vector3(0, 11, -ARENA_HALF_LENGTH - 8), 0.0)
	_add_billboard("BLITZ", BLITZ, Vector3(0, 11, ARENA_HALF_LENGTH + 8), PI)
	# Jumbotron screens at the corners.
	_add_jumbotron(Vector3(ARENA_HALF_WIDTH + 10, 10, ARENA_HALF_LENGTH + 6))
	_add_jumbotron(Vector3(-ARENA_HALF_WIDTH - 10, 10, -ARENA_HALF_LENGTH - 6))


func _add_billboard(text: String, color: Color, pos: Vector3, yaw: float) -> void:
	var sign_node := Node3D.new()
	sign_node.position = pos
	sign_node.rotation.y = yaw

	# Dark panel backing.
	var panel := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(14, 6, 0.4)
	panel.mesh = box
	panel.material_override = ToonMaterials.ink(INK)
	sign_node.add_child(panel)

	# Neon frame.
	var frame := MeshInstance3D.new()
	var fbox := BoxMesh.new()
	fbox.size = Vector3(14.6, 6.6, 0.3)
	frame.mesh = fbox
	frame.position = Vector3(0, 0, -0.1)
	frame.material_override = ToonMaterials.neon(color, 0.8)
	sign_node.add_child(frame)

	# Glowing text.
	var label := Label3D.new()
	label.text = text
	label.font_size = 110
	label.pixel_size = 0.025
	label.modulate = color
	label.outline_size = 14
	label.outline_modulate = INK
	label.position = Vector3(0, 0, 0.3)
	sign_node.add_child(label)

	add_child(sign_node)


func _add_jumbotron(pos: Vector3) -> void:
	var node := Node3D.new()
	node.position = pos
	# Screen backing.
	var screen := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(8, 5, 0.5)
	screen.mesh = box
	screen.material_override = ToonMaterials.ink(Color(0.05, 0.05, 0.08))
	node.add_child(screen)
	# Cyan glow border.
	var border := MeshInstance3D.new()
	var bbox := BoxMesh.new()
	bbox.size = Vector3(8.5, 5.5, 0.4)
	border.mesh = bbox
	border.position = Vector3(0, 0, -0.1)
	border.material_override = ToonMaterials.neon(CYAN, 0.7)
	node.add_child(border)
	# Support pole.
	var pole := MeshInstance3D.new()
	var pbox := BoxMesh.new()
	pbox.size = Vector3(0.5, 8, 0.5)
	pole.mesh = pbox
	pole.position = Vector3(0, -6.5, 0)
	pole.material_override = ToonMaterials.ink(Color(0.2, 0.2, 0.24))
	node.add_child(pole)
	add_child(node)


# --- city skyline ------------------------------------------------------------

func _create_skyline() -> void:
	# Distant building silhouettes with neon window dots, ringing the stadium.
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var building_mat := ToonMaterials.ink(SKYLINE)
	var window_colors := [RIOT, BLITZ, CYAN, Color("#FFB13D")]
	for i in range(40):
		var angle := (float(i) / 40.0) * TAU + rng.randf_range(-0.05, 0.05)
		var dist := rng.randf_range(120.0, 220.0)
		var x := cos(angle) * dist
		var z := sin(angle) * dist
		var h := rng.randf_range(20.0, 70.0)
		var w := rng.randf_range(8.0, 20.0)
		var d := rng.randf_range(8.0, 20.0)
		var b := _box(Vector3(w, h, d), Vector3(x, h / 2.0, z), building_mat)
		b.rotation.y = rng.randf_range(0, TAU)
		# A few neon window strips.
		var wins := rng.randi_range(1, 3)
		for wi in range(wins):
			var win := _box(Vector3(w * 0.8, 0.6, d * 0.8),
					Vector3(x, h * rng.randf_range(0.3, 0.9), z),
					ToonMaterials.neon(window_colors[rng.randi_range(0, window_colors.size() - 1)], 0.6))
			win.rotation.y = b.rotation.y


# --- animation ---------------------------------------------------------------

func animate_crowd(time: float) -> void:
	# Gentle bob around each member's tier so the crowd reads as alive.
	for i in range(crowd_instances.size()):
		var member := crowd_instances[i]
		var offset := float(i) * 0.37
		var base_y: float = member.get_meta("base_y")
		member.position.y = base_y + (sin(time * 2.0 + offset) * 0.5 + 0.5) * 0.12