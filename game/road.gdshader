shader_type spatial;
// worn asphalt: patched repairs, cracks, tyre polish, oil, manholes and rain puddles
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float wet = 0.0;
varying vec3 wpos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = wpos.xz;
	vec2 uv = p / 4.0;
	vec3 col = texture(albedo_tex, uv).rgb * 0.46;
	float rough = texture(rough_tex, uv).r;
	float big = noise(p * 0.11) * 0.65 + noise(p * 0.47) * 0.35;
	col *= 0.72 + 0.55 * big;
	// distance to the road centre lines (roads every 54 m)
	vec2 road = abs(mod(p + 27.0, 54.0) - 27.0);
	float across = min(road.x, road.y);
	float lane = 1.0 - smoothstep(0.15, 0.6, abs(abs(across - 3.4) - 1.0));
	col *= 1.0 - 0.16 * lane;
	rough -= 0.12 * lane;
	float oil = smoothstep(0.62, 0.85, noise(p * 0.9)) * (1.0 - smoothstep(0.2, 0.9, abs(across - 3.4)));
	col *= 1.0 - 0.45 * oil;
	rough -= 0.3 * oil;
	vec2 cell = floor(p / vec2(6.0, 9.0));
	vec2 in_cell = fract(p / vec2(6.0, 9.0));
	float patched = step(0.82, hash(cell)) * step(0.1, in_cell.x) * step(in_cell.x, 0.7) * step(0.15, in_cell.y) * step(in_cell.y, 0.6);
	col = mix(col, col * 0.62, patched);
	vec2 q = p * 0.55 + vec2(noise(p * 1.3), noise(p * 1.3 + 7.0)) * 1.4;
	float crack = 1.0 - smoothstep(0.0, 0.018, abs(noise(q) - 0.5));
	crack *= smoothstep(0.5, 0.75, noise(p * 0.21 + 3.0));
	col *= 1.0 - 0.6 * crack;
	vec2 mc = floor(p / 27.0);
	vec2 centre = (mc + vec2(0.3) + 0.4 * vec2(hash(mc), hash(mc + 5.0))) * 27.0;
	float d = length(p - centre);
	float metal = 0.0;
	if (d < 0.42) {
		float rings = step(0.5, fract(d * 14.0)) * step(0.3, fract((p.x + p.y) * 7.0));
		col = vec3(0.07, 0.06, 0.055) * (1.0 + rings) * (d > 0.36 ? 0.4 : 1.0);
		rough = 0.45;
		metal = 0.6;
	}
	float puddle = smoothstep(0.55, 0.68, noise(p * 0.19 + 20.0)) * wet;
	col *= 1.0 - 0.3 * wet - 0.3 * puddle;
	rough = mix(mix(rough, 0.28, wet), 0.03, puddle);
	ALBEDO = col;
	ROUGHNESS = clamp(rough, 0.03, 1.0);
	METALLIC = metal;
	SPECULAR = 0.5;
	NORMAL_MAP = mix(texture(normal_tex, uv).rgb, vec3(0.5, 0.5, 1.0), puddle);
}
