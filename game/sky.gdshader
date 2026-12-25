shader_type sky;
// gradient sky with a lit cloud layer and stars at night; also lights and reflects the city
uniform vec3 top : source_color = vec3(0.2, 0.42, 0.82);
uniform vec3 hor : source_color = vec3(0.64, 0.72, 0.84);
uniform float day = 1.0;
uniform float cover = 0.45;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
	float v = 0.0; float a = 0.5;
	for (int i = 0; i < 5; i++) { v += a * noise(p); p = p * 2.07 + 11.3; a *= 0.5; }
	return v;
}

void sky() {
	float h = clamp(EYEDIR.y, 0.0, 1.0);
	vec3 col = mix(hor, top, pow(h, 0.55));
	if (EYEDIR.y > 0.0) {
		vec2 uv = EYEDIR.xz / (EYEDIR.y + 0.12) * 1.3;
		float n = fbm(uv);
		float c = smoothstep(1.0 - cover - 0.1, 1.0 - cover + 0.3, n + 0.35 * fbm(uv * 3.0) - 0.15);
		vec3 sun = LIGHT0_ENABLED ? LIGHT0_COLOR * LIGHT0_ENERGY : vec3(0.0);
		float facing = LIGHT0_ENABLED ? max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0) : 0.0;
		float thick = smoothstep(0.45, 0.85, fbm(uv + 0.4));
		vec3 cloud = mix(hor * 1.15, vec3(1.0) * (0.04 + 0.9 * day), 0.7) * (1.0 - 0.35 * thick);
		cloud += sun * pow(facing, 8.0) * 0.35 * (1.0 - thick);
		col = mix(col, cloud, c * smoothstep(0.02, 0.22, EYEDIR.y));
		col += sun * (pow(facing, 1200.0) * 8.0 + pow(facing, 24.0) * 0.18) * (1.0 - c);
		float star = step(0.9975, hash(floor(EYEDIR.xz / (EYEDIR.y + 0.4) * 260.0)));
		col += vec3(star) * (1.0 - day) * (1.0 - c) * 0.6;
	} else {
		col = hor * mix(1.0, 0.5, clamp(-EYEDIR.y * 3.0, 0.0, 1.0));
	}
	COLOR = col;
}
