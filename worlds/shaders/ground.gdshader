shader_type spatial;
render_mode diffuse_lambert_wrap, specular_schlick_ggx;

// Soft painterly ground used for grass lawns, dirt paths, sand and paddy beds.
uniform vec4 color_a : source_color = vec4(0.30, 0.55, 0.28, 1.0);
uniform vec4 color_b : source_color = vec4(0.40, 0.65, 0.32, 1.0);
uniform vec4 color_c : source_color = vec4(0.52, 0.72, 0.36, 1.0);
uniform float noise_scale = 0.16;
uniform float speckle_amount = 0.35;
uniform float roughness_value = 0.95;

varying vec3 world_pos;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = world_pos.xz * noise_scale;
	float n = vnoise(p) * 0.55 + vnoise(p * 2.6 + 3.1) * 0.30 + vnoise(p * 6.3 + 7.7) * 0.15;
	vec3 col = mix(color_a.rgb, color_b.rgb, smoothstep(0.30, 0.72, n));
	float speck = vnoise(world_pos.xz * 3.4);
	col = mix(col, color_c.rgb, smoothstep(0.68, 0.92, speck) * speckle_amount);
	ALBEDO = col;
	ROUGHNESS = roughness_value;
	SPECULAR = 0.25;
}
