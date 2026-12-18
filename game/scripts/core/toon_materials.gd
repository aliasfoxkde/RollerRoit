class_name ToonMaterials
extends RefCounted
## Shared comic-book material helpers: cel-shaded toon surfaces, neon emissive
## accents and inverted-hull ink outlines. Keeps every visual script on one
## consistent style per docs/art/art-bible.md.

const INK := Color("#101116")

static var _toon_shader: Shader
static var _outline_shader: Shader


static func _load_toon() -> Shader:
	if _toon_shader == null:
		_toon_shader = load("res://shaders/toon.gdshader")
	return _toon_shader


static func _load_outline() -> Shader:
	if _outline_shader == null:
		_outline_shader = load("res://shaders/outline.gdshader")
	return _outline_shader


## Cel-shaded surface material (banded diffuse + rim).
static func toon(color: Color, bands := 3.0, rim := 0.12) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _load_toon()
	m.set_shader_parameter("albedo", color)
	m.set_shader_parameter("bands", bands)
	m.set_shader_parameter("rim_strength", rim)
	return m

## Fatigue-adjusted toon material (darker when fatigued).
static func toon_fatigued(color: Color, fatigue: float, bands := 3.0, rim := 0.12) -> ShaderMaterial:
	var fatigue_factor := 1.0 - fatigue * 0.3
	var fatigued_color := color * fatigue_factor
	return toon(fatigued_color, bands, rim)

## Fatigue UI material (pulsing effect for fatigue indicator).
static func fatigue_ui_material(color: Color, opacity := 0.8, pulse_speed := 2.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color.a = opacity
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 0.5 * pulse_speed
	return m


## Unshaded emissive accent that feeds the environment glow (neon signage).
static func neon(color: Color, strength := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = strength
	return m

## Pulsing neon material for dynamic visual effects (comic book energy effect).
static func pulsing_neon(color: Color, strength := 1.0, pulse_speed := 2.0) -> StandardMaterial3D:
	var m := neon(color, strength)
	# Add pulsing effect by modulating emission energy over time.
	# This is a placeholder; actual pulsing would be implemented in the shader.
	m.emission_energy_multiplier = strength * (1.0 + 0.3 * sin(Time.get_ticks_msec() * 0.001 * pulse_speed))
	return m


## Flat unshaded ink (silhouettes, crowd, outlines base).
static func ink(color := INK) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m


static func outline_mat(size := 0.02) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _load_outline()
	m.set_shader_parameter("outline_size", size)
	return m


## Adds an inverted-hull ink outline shell to an existing mesh instance.
static func add_outline(inst: MeshInstance3D, size := 0.02) -> void:
	var shell := MeshInstance3D.new()
	shell.mesh = inst.mesh
	shell.material_override = outline_mat(size)
	shell.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shell.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	inst.add_child(shell)


## Builds a mesh instance under `parent` and gives it an ink outline.
static func outlined(
	parent: Node, mesh: Mesh, pos: Vector3, mat: Material, rot_deg := Vector3.ZERO, outline := 0.02
) -> MeshInstance3D:
	var inst := MeshInstance3D.new()
	inst.mesh = mesh
	inst.position = pos
	inst.rotation_degrees = rot_deg
	inst.material_override = mat
	parent.add_child(inst)
	if outline > 0.0:
		add_outline(inst, outline)
	return inst
