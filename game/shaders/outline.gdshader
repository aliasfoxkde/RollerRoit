shader_type spatial;
render_mode cull_front, unshaded;

// Inverted-hull ink outline: renders back faces pushed out along the normal
// in a flat ink colour, giving characters/props a confident comic contour.

uniform float outline_size : hint_range(0.0, 0.2) = 0.02;
uniform vec3 outline_color : source_color = vec3(0.063, 0.067, 0.086);

void vertex() {
	// Godot 4 shading language: modify the VERTEX builtin; the engine applies
	// the model/view/projection transforms. (gl_Position is GLSL-only.)
	VERTEX += NORMAL * outline_size;
}

void fragment() {
	ALBEDO = outline_color;
}