shader_type spatial;
render_mode cull_back;

// Roller Riot comic-book cel-shading: banded diffuse, cool shadow tint,
// cel rim highlight. Palette-agnostic; colour is supplied per material.

uniform vec3 albedo : source_color = vec3(0.8, 0.8, 0.8);
uniform float bands : hint_range(2.0, 8.0) = 3.0;
uniform float rim_strength : hint_range(0.0, 2.0) = 0.30;
uniform vec3 rim_color : source_color = vec3(1.0, 1.0, 1.0);
uniform float shadow_mix : hint_range(0.0, 1.0) = 0.45;
uniform vec3 shadow_color : source_color = vec3(0.07, 0.08, 0.12);

varying vec3 v_normal;
varying vec3 v_view;

void vertex() {
	v_normal = NORMAL;
	vec4 vp = MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
	v_view = -vp.xyz;
}

void fragment() {
	vec3 N = normalize(v_normal);
	vec3 V = normalize(v_view);
	// Key light direction in view space (roughly matches the arena key light).
	vec3 L = normalize(vec3(0.45, 0.70, 0.55));
	float ndl = dot(N, L) * 0.5 + 0.5;
	// Quantise into deliberate tonal bands (comic cel shading).
	float banded = floor(ndl * bands) / max(bands - 1.0, 1.0);
	banded = clamp(banded, 0.0, 1.0);
	// Shadowed bands tint cool instead of going muddy black.
	vec3 lit = albedo;
	vec3 shadowed = mix(albedo, shadow_color, shadow_mix);
	vec3 col = mix(shadowed, lit, banded);
	// Cel rim highlight for silhouette pop.
	float r = pow(1.0 - clamp(dot(N, V), 0.0, 1.0), 3.0);
	col += rim_color * r * rim_strength;
	ALBEDO = col;
	METALLIC = 0.0;
	ROUGHNESS = 0.95;
}