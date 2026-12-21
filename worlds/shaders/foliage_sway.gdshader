shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_disabled;

// Wind-swaying grass / rice / flower foliage. Colour comes from vertex + MultiMesh instance colour.
uniform float sway_strength = 0.07;
uniform float sway_speed = 1.8;
uniform float sway_height = 0.45;
uniform float tip_brightness = 1.25;

varying float tip_mix;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y / sway_height, 0.0, 1.0);
	tip_mix = h;
	float t = TIME * sway_speed;
	VERTEX.x += sin(t + wp.x * 0.7 + wp.z * 0.45) * sway_strength * h;
	VERTEX.z += cos(t * 0.85 + wp.z * 0.6) * sway_strength * 0.6 * h;
}

void fragment() {
	vec3 col = COLOR.rgb * mix(0.62, tip_brightness, tip_mix);
	ALBEDO = col;
	ROUGHNESS = 0.9;
	BACKLIGHT = col * 0.35;
}
