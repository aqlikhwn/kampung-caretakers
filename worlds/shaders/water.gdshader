shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Stylised river / sea / fountain water with gentle waves and sparkles.
uniform vec4 deep_color : source_color = vec4(0.03, 0.36, 0.55, 1.0);
uniform vec4 shallow_color : source_color = vec4(0.22, 0.72, 0.86, 1.0);
uniform vec4 sparkle_color : source_color = vec4(0.92, 0.98, 1.0, 1.0);
uniform float wave_height = 0.025;
uniform float flow_speed = 0.35;
uniform vec2 flow_dir = vec2(0.2, 1.0);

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
	VERTEX.y += sin(world_pos.x * 1.3 + TIME * 1.6) * wave_height + cos(world_pos.z * 1.1 + TIME * 1.3) * wave_height * 0.8;
}

void fragment() {
	vec2 flow = normalize(flow_dir) * TIME * flow_speed;
	vec2 p = world_pos.xz * 0.45 + flow;
	float n = vnoise(p) * 0.6 + vnoise(p * 2.3 - flow * 1.7) * 0.4;
	vec3 col = mix(deep_color.rgb, shallow_color.rgb, smoothstep(0.25, 0.85, n));
	float sparkle = smoothstep(0.80, 0.96, vnoise(world_pos.xz * 2.4 + flow * 2.0));
	col = mix(col, sparkle_color.rgb, sparkle * 0.45);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	ALBEDO = col;
	ROUGHNESS = 0.08;
	SPECULAR = 0.65;
	EMISSION = col * 0.05 + shallow_color.rgb * fres * 0.18;
}
