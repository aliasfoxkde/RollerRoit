class_name ArenaPolish
extends Node3D
## Arena decoration and polish elements.

var graffiti_instances: Array[Node3D] = []
var signage_instances: Array[Node3D] = []
var crowd_instances: Array[Node3D] = []

func _ready() -> void:
	_create_graffiti()
	_create_signage()
	_create_crowd_silhouettes()

func _create_graffiti() -> void:
	# Create graffiti decals on walls
	var graffiti_textures = [
		preload("res://assets/source/roller-riot-logo.svg"),
		preload("res://assets/source/arena-topdown.svg")
	]
	
	for i in range(8):
		var sprite = Sprite3D.new()
		sprite.name = "Graffiti%d" % i
		
		# Position around arena walls
		var angle = (float(i) / 8.0) * TAU
		var radius = 28.0
		sprite.position = Vector3(
			cos(angle) * radius,
			2.0 + randf() * 2.0,
			sin(angle) * radius
		)
		sprite.rotation = Vector3(0, -angle + PI/2, 0)
		sprite.scale = Vector3(3, 3, 3)
		
		add_child(sprite)
		graffiti_instances.append(sprite)

func _create_signage() -> void:
	# Create team signage and score displays
	var riot_sign = _create_team_sign("RIOT", Color("#FF2E91"), Vector3(0, 8, -35))
	var blitz_sign = _create_team_sign("BLITZ", Color("#B7F52B"), Vector3(0, 8, 35))
	
	signage_instances.append(riot_sign)
	signage_instances.append(blitz_sign)

func _create_team_sign(team_name: String, color: Color, position: Vector3) -> Node3D:
	var sign_node = Node3D.new()
	sign_node.position = position
	
	var label = Label3D.new()
	label.text = team_name
	label.font_size = 64
	label.modulate = color
	label.outline_size = 8
	sign_node.add_child(label)
	
	return sign_node

func _create_crowd_silhouettes() -> void:
	# Create simple crowd silhouettes around arena
	for i in range(40):
		var silhouette = MeshInstance3D.new()
		silhouette.name = "Crowd%d" % i
		
		var mesh = CapsuleMesh.new()
		mesh.height = 1.5
		mesh.radius = 0.3
		silhouette.mesh = mesh
		
		# Position in stands around arena
		var angle = (float(i) / 40.0) * TAU
		var radius = 32.0 + randf() * 3.0
		silhouette.position = Vector3(
			cos(angle) * radius,
			1.0 + randf() * 2.0,
			sin(angle) * radius
		)
		
		var material = StandardMaterial3D.new()
		material.albedo_color = Color(0.2, 0.2, 0.2, 0.8)
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		silhouette.material_override = material
		
		add_child(silhouette)
		crowd_instances.append(silhouette)

func animate_crowd(time: float) -> void:
	# Simple crowd animation - bob up and down
	for i in range(crowd_instances.size()):
		var silhouette = crowd_instances[i]
		var offset = float(i) * 0.1
		silhouette.position.y = 1.0 + sin(time * 2.0 + offset) * 0.2
