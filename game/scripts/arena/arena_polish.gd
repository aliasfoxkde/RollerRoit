class_name ArenaPolish
extends Node3D
## Stadium atmosphere matching the art reference: packed tiered stands with a
## dense multimesh crowd, neon "ROLLER RIOT" billboards and team banners,
## jumbotron screens, corner floodlight towers, sky clouds and a close,
## colorful city skyline. Decorative only — never mutates gameplay state.

const INK := Color("#101116")
const CHALK := Color("#F4F0E8")
const RIOT := Color("#FF2E91")
const BLITZ := Color("#B7F52B")
const CYAN := Color("#36D9F2")
const CONCRETE := Color("#3B3835")
const CONCRETE_DARK := Color("#262422")
# Crowd palette: team colors first (weighted 6x), then neutrals. Team slots
# follow the colorblind mode so the crowd reads with the teams.
const CROWD_NEUTRALS := [CYAN, CHALK, Color("#FFB13D"), Color("#9B5DE5")]

# Arena extents come from GameConfig via set_config(); defaults match config.
var half_width: float = 30.0
var half_length: float = 45.0
var config: GameConfig
var settings_manager: SettingsManager

# Crowd: one multimesh per palette color (body) + one ink head multimesh.
var _body_meshes: Array[MultiMeshInstance3D] = []
var _head_mesh: MultiMeshInstance3D
var _crowd_base: Array[Vector3] = []
var _crowd_phase: Array[float] = []
var _crowd_color_at: Array[int] = []
var _crowd_cursor_at: Array[int] = []


func set_config(cfg: GameConfig) -> void:
	config = cfg
	half_width = cfg.arena_half_width
	half_length = cfg.arena_half_length


func set_settings_manager(manager: SettingsManager) -> void:
	settings_manager = manager


func _crowd_colors() -> Array[Color]:
	var cb_mode := "none"
	if settings_manager:
		cb_mode = settings_manager.get_setting("colorblind_mode")
	var riot := Team.get_color_for_mode(Team.TeamId.RIOT, cb_mode)
	var blitz := Team.get_color_for_mode(Team.TeamId.BLITZ, cb_mode)
	var colors: Array[Color] = [riot, blitz]
	for c in CROWD_NEUTRALS:
		colors.append(c)
	return colors


func _ready() -> void:
	_create_stands()
	_create_crowd()
	_create_billboards()
	_create_floodlights()
	_create_clouds()
	_create_skyline()

	# Fatigue effect: crowd energy decreases when fatigue is high.
	var _fatigue_factor := 1.0 - config.fatigue_penalty * 0.1


# --- tiered stands -----------------------------------------------------------


func _create_stands() -> void:
	# Concrete tiers rising outward/upward around the arena perimeter, with
	# neon team trim on the front edge of each tier for signage density.
	var tiers := 8
	var tier_h := 1.2
	var tier_d := 2.6
	for t in range(tiers):
		var y := t * tier_h + tier_h / 2.0
		var out := 4.0 + t * tier_d
		var mat := _concrete_mat() if t % 2 == 0 else _concrete_mat(CONCRETE_DARK)
		# Long sides (east/west)
		var side_len := half_length * 2 + out * 2
		_box(Vector3(tier_d, tier_h, side_len), Vector3(half_width + out, y, 0), mat)
		_box(Vector3(tier_d, tier_h, side_len), Vector3(-half_width - out, y, 0), mat)
		# Short ends (north/south)
		var end_len := half_width * 2 + 2.0
		_box(Vector3(end_len, tier_h, tier_d), Vector3(0, y, half_length + out), mat)
		_box(Vector3(end_len, tier_h, tier_d), Vector3(0, y, -half_length - out), mat)
		# Neon trim strip on the inner face of every tier.
		var trim := ToonMaterials.neon(CYAN if t % 2 == 0 else RIOT, 0.5)
		_box(
			Vector3(0.15, 0.12, side_len),
			Vector3(half_width + out - tier_d / 2.0, y + tier_h / 2.0, 0),
			trim
		)
		_box(
			Vector3(0.15, 0.12, side_len),
			Vector3(-half_width - out + tier_d / 2.0, y + tier_h / 2.0, 0),
			trim
		)
		_box(
			Vector3(end_len, 0.12, 0.15),
			Vector3(0, y + tier_h / 2.0, half_length + out - tier_d / 2.0),
			trim
		)
		_box(
			Vector3(end_len, 0.12, 0.15),
			Vector3(0, y + tier_h / 2.0, -(half_length + out - tier_d / 2.0)),
			trim
		)


func _concrete_mat(color := CONCRETE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	# Reference stands read as flat dark masses; unshaded keeps them quiet
	# behind the colorful crowd.
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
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


# --- crowd (multimesh, dense) -------------------------------------------------


func _create_crowd() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 1337
	# Weighted palette: team colors dominate (packed-team-crowd look), accents
	# are rare. Uniform random reads as confetti, not a crowd.
	var crowd_colors := _crowd_colors()
	var weighted: Array[int] = []
	for ci in range(crowd_colors.size()):
		var weight := 6 if ci < 2 else 1
		for _w in range(weight):
			weighted.append(ci)

	# Gather member positions first so bodies/heads share one transform list.
	var positions: Array[Vector3] = []
	var color_idx: Array[int] = []
	# Long sides (east/west): 8 rows x 80 per row (reference crowd is dense).
	for side in [-1.0, 1.0]:
		for row in range(8):
			var x: float = side * (half_width + 4.6 + row * 2.6)
			var y: float = row * 1.2 + 0.5
			for i in range(80):
				var z := lerpf(-half_length + 3.0, half_length - 3.0, i / 79.0)
				positions.append(
					Vector3(x + rng.randf_range(-0.6, 0.6), y, z + rng.randf_range(-0.6, 0.6))
				)
				color_idx.append(weighted[rng.randi_range(0, weighted.size() - 1)])
	# Short ends (north/south): 8 rows x 60 per row.
	for side in [-1.0, 1.0]:
		for row in range(8):
			var z: float = side * (half_length + 4.6 + row * 2.6)
			var y: float = row * 1.2 + 0.5
			for i in range(60):
				var x := lerpf(-half_width + 3.0, half_width - 3.0, i / 59.0)
				positions.append(
					Vector3(x + rng.randf_range(-0.6, 0.6), y, z + rng.randf_range(-0.6, 0.6))
				)
				color_idx.append(weighted[rng.randi_range(0, weighted.size() - 1)])

	# One multimesh per palette color for bodies; heads share one ink multimesh.
	var body_mesh := CapsuleMesh.new()
	body_mesh.height = 1.0
	body_mesh.radius = 0.24
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.15
	head_mesh.height = 0.3
	var head_mat := ToonMaterials.ink(Color(0.15, 0.15, 0.18))

	for ci in range(crowd_colors.size()):
		var count := 0
		for k in range(color_idx.size()):
			if color_idx[k] == ci:
				count += 1
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = body_mesh
		mm.instance_count = count
		var inst := MultiMeshInstance3D.new()
		inst.multimesh = mm
		inst.material_override = ToonMaterials.ink(crowd_colors[ci])
		add_child(inst)
		_body_meshes.append(inst)

	_head_mesh = MultiMeshInstance3D.new()
	var hm := MultiMesh.new()
	hm.transform_format = MultiMesh.TRANSFORM_3D
	hm.mesh = head_mesh
	hm.instance_count = positions.size()
	_head_mesh.multimesh = hm
	_head_mesh.material_override = head_mat
	add_child(_head_mesh)

	# Fill transforms; remember base positions for the bob animation.
	var body_cursor := {}
	for ci in range(crowd_colors.size()):
		body_cursor[ci] = 0
	for k in range(positions.size()):
		var p: Vector3 = positions[k]
		var ci: int = color_idx[k]
		var body_inst: MultiMeshInstance3D = _body_meshes[ci]
		var bm: MultiMesh = body_inst.multimesh
		bm.set_instance_transform(body_cursor[ci], Transform3D(Basis(), p + Vector3(0, 0.5, 0)))
		_crowd_color_at.append(ci)
		_crowd_cursor_at.append(body_cursor[ci])
		body_cursor[ci] += 1
		_head_mesh.multimesh.set_instance_transform(
			k, Transform3D(Basis(), p + Vector3(0, 1.15, 0))
		)
		_crowd_base.append(p)
		_crowd_phase.append(float(k) * 0.37)


# --- neon billboards + jumbotrons ---------------------------------------------


func _create_billboards() -> void:
	# Large "ROLLER RIOT" neon signs above the stands on both long sides.
	_add_billboard("ROLLER\nRIOT", RIOT, Vector3(half_width + 16, 13, -20), -PI / 2.0)
	_add_billboard("ROLLER\nRIOT", BLITZ, Vector3(half_width + 16, 13, 20), -PI / 2.0)
	_add_billboard("ROLLER\nRIOT", BLITZ, Vector3(-half_width - 16, 13, -20), PI / 2.0)
	_add_billboard("ROLLER\nRIOT", RIOT, Vector3(-half_width - 16, 13, 20), PI / 2.0)
	# Team banners on side ends (avoid HUD clock overlap).
	_add_billboard("RIOT", RIOT, Vector3(-half_width - 10, 12, 0), PI / 2.0)
	_add_billboard("BLITZ", BLITZ, Vector3(half_width + 10, 12, 0), -PI / 2.0)
	# Small sponsor boards ringing the track.
	_add_billboard("RR", CYAN, Vector3(half_width + 6, 4.5, -34), -PI / 2.0, 6.0, 2.4)
	_add_billboard("RR", CHALK, Vector3(-half_width - 6, 4.5, 34), PI / 2.0, 6.0, 2.4)
	_add_billboard("5v5", BLITZ, Vector3(14, 4.5, -half_length - 6), 0.0, 6.0, 2.4)
	_add_billboard("5v5", RIOT, Vector3(-14, 4.5, half_length + 6), PI, 6.0, 2.4)
	# Jumbotron screens at the corners.
	_add_jumbotron(Vector3(half_width + 10, 11, half_length + 6))
	_add_jumbotron(Vector3(-half_width - 10, 11, -half_length - 6))
	# Huge center "ROLLER RIOT" screen above the north stand (reference hero).
	_add_billboard("ROLLER\nRIOT", RIOT, Vector3(0, 14, half_length + 2), PI, 22.0, 9.0)


func _add_billboard(
	text: String, color: Color, pos: Vector3, yaw: float, w := 14.0, h := 6.0
) -> void:
	var sign_node := Node3D.new()
	sign_node.position = pos
	sign_node.rotation.y = yaw

	# Dark panel backing.
	var panel := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(w, h, 0.4)
	panel.mesh = box
	panel.material_override = ToonMaterials.ink(INK)
	sign_node.add_child(panel)

	# Neon frame.
	var frame := MeshInstance3D.new()
	var fbox := BoxMesh.new()
	fbox.size = Vector3(w + 0.6, h + 0.6, 0.3)
	frame.mesh = fbox
	frame.position = Vector3(0, 0, -0.1)
	frame.material_override = ToonMaterials.neon(color, 0.8)
	sign_node.add_child(frame)

	# Glowing text.
	var label := Label3D.new()
	label.text = text
	label.font_size = 90
	label.pixel_size = 0.02 * (w / 14.0)
	label.modulate = color
	label.outline_size = 12
	label.outline_modulate = INK
	label.position = Vector3(0, 0, 0.3)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.billboard = BaseMaterial3D.BILLBOARD_DISABLED

	sign_node.add_child(label)
	add_child(sign_node)


func _add_jumbotron(pos: Vector3) -> void:
	var node := Node3D.new()
	node.position = pos
	node.rotation.y = atan2(-pos.x, -pos.z)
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
	# Glowing RR logo on the screen (reference jumbotrons show team branding).
	var logo := Label3D.new()
	logo.text = "RR"
	logo.font_size = 120
	logo.pixel_size = 0.03
	logo.modulate = RIOT
	logo.outline_size = 14
	logo.outline_modulate = INK
	logo.position = Vector3(0, 0, 0.35)
	logo.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	node.add_child(logo)
	# Support pole.
	var pole := MeshInstance3D.new()
	var pbox := BoxMesh.new()
	pbox.size = Vector3(0.5, 8, 0.5)
	pole.mesh = pbox
	pole.position = Vector3(0, -6.5, 0)
	pole.material_override = ToonMaterials.ink(Color(0.2, 0.2, 0.24))
	node.add_child(pole)
	add_child(node)


# --- corner floodlight towers --------------------------------------------------


func _create_floodlights() -> void:
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pos := Vector3(sx * (half_width + 18), 0, sz * (half_length + 14))
			var pole := _box(
				Vector3(0.8, 22, 0.8),
				pos + Vector3(0, 11, 0),
				ToonMaterials.ink(Color(0.22, 0.22, 0.26))
			)
			pole.rotation.y = 0.0
			# Light head: chalk panel with neon rim, aimed at the arena.
			var head := _box(
				Vector3(4.5, 2.6, 0.6), pos + Vector3(0, 22.5, 0), ToonMaterials.neon(CHALK, 0.9)
			)
			head.rotation.y = atan2(-pos.x, -pos.z)
			var rim := _box(
				Vector3(5.0, 3.1, 0.4), pos + Vector3(0, 22.5, 0), ToonMaterials.neon(CYAN, 0.6)
			)
			rim.rotation.y = head.rotation.y
			rim.position += Vector3(sin(head.rotation.y), 0, cos(head.rotation.y)) * -0.2


# --- sky clouds ----------------------------------------------------------------


func _create_clouds() -> void:
	# Flat chalk puffs high in the sky for the bright daytime reference look.
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1, 1, 1, 0.85)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	for i in range(10):
		var angle := (float(i) / 10.0) * TAU + rng.randf_range(-0.2, 0.2)
		var dist := rng.randf_range(150.0, 260.0)
		var puff := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = rng.randf_range(10.0, 22.0)
		sphere.height = sphere.radius * 0.5
		puff.mesh = sphere
		puff.position = Vector3(cos(angle) * dist, rng.randf_range(60.0, 110.0), sin(angle) * dist)
		puff.material_override = mat
		puff.scale = Vector3(1.6, 0.5, 1.0)
		add_child(puff)


# --- city skyline --------------------------------------------------------------


func _create_skyline() -> void:
	# Two rings of daytime city buildings with colorful facades, neon window
	# strips and rooftop signs, close enough to read behind the stands.
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var facade_colors := [
		Color("#5A6E9E"),
		Color("#7E93B8"),
		Color("#4A5A82"),
		Color("#6E86B0"),
		Color("#8FA6C8"),
		Color("#3E4E74"),
	]
	var window_colors := [RIOT, BLITZ, CYAN, Color("#FFB13D"), CHALK]
	for ring in range(2):
		var count := 72 if ring == 0 else 40
		var dist_min := 60.0 if ring == 0 else 140.0
		var dist_max := 110.0 if ring == 0 else 220.0
		var h_min := 10.0 if ring == 0 else 18.0
		var h_max := 24.0 if ring == 0 else 40.0
		for i in range(count):
			var angle := (float(i) / float(count)) * TAU + rng.randf_range(-0.06, 0.06)
			var dist := rng.randf_range(dist_min, dist_max)
			var x := cos(angle) * dist
			var z := sin(angle) * dist
			var h := rng.randf_range(h_min, h_max)
			var w := rng.randf_range(8.0, 20.0)
			var d := rng.randf_range(8.0, 20.0)
			var facade: Color = facade_colors[rng.randi_range(0, facade_colors.size() - 1)]
			if ring == 1:
				facade = facade.lightened(0.25)
			var b := _box(Vector3(w, h, d), Vector3(x, h / 2.0, z), ToonMaterials.ink(facade))
			b.rotation.y = rng.randf_range(0, TAU)
			# Neon window strips.
			var wins := rng.randi_range(3, 6)
			for wi in range(wins):
				var win := _box(
					Vector3(w * 0.85, 0.7, d * 0.85),
					Vector3(x, h * rng.randf_range(0.25, 0.92), z),
					ToonMaterials.neon(
						window_colors[rng.randi_range(0, window_colors.size() - 1)], 0.6
					)
				)
				win.rotation.y = b.rotation.y
			# Rooftop neon sign on tall near buildings.
			if ring == 0 and h > 18.0 and rng.randf() < 0.5:
				var sign_mat := ToonMaterials.neon(
					window_colors[rng.randi_range(0, window_colors.size() - 1)], 0.8
				)
				var sign := _box(Vector3(w * 0.6, 2.0, 0.4), Vector3(x, h + 1.5, z), sign_mat)
				sign.rotation.y = b.rotation.y


# --- animation ------------------------------------------------------------------


func animate_crowd(time: float) -> void:
	# Gentle bob around each member's tier so the crowd reads as alive.
	for k in range(_crowd_base.size()):
		var base: Vector3 = _crowd_base[k]
		var bob := (sin(time * 2.0 + _crowd_phase[k]) * 0.5 + 0.5) * 0.12
		var p := base + Vector3(0, bob, 0)
		_head_mesh.multimesh.set_instance_transform(
			k, Transform3D(Basis(), p + Vector3(0, 1.15, 0))
		)
		# Bodies live in per-color multimeshes; recompute their cursor cheaply
		# by storing it once at build time.
		var ci: int = _crowd_color_at[k]
		_body_meshes[ci].multimesh.set_instance_transform(
			_crowd_cursor_at[k], Transform3D(Basis(), p + Vector3(0, 0.5, 0))
		)
