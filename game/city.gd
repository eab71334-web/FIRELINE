class_name CityBuilder
# city.gd - textured downtown: facades, storefronts, cornices, roof plant, sidewalks.
# Everything static is merged into one mesh per material to keep draw calls low.

const TEX := "res://game/tex/city/"
const GROUND_H := 4.4        # shop floor height
const SIZE := 17.0           # building footprint

const SHOPS := [
	"مقهى الأمل", "CITY BANK", "مخبز المدينة", "AMMU ARMS", "صيدلية الشفاء", "BURGER YARD",
	"سوق الخضرة", "24/7 MARKET", "حلاق الأناقة", "PAWN & GOLD", "مطعم البحر", "AUTO PARTS",
	"LIQUOR", "هواتف السلام", "HOTEL LUX", "TATTOO", "قرطاسية النور", "PIZZA KING",
]
const AWNINGS := [Color(0.42, 0.08, 0.07), Color(0.07, 0.22, 0.16), Color(0.08, 0.12, 0.26), Color(0.45, 0.28, 0.07), Color(0.09, 0.09, 0.1)]

var host: Node3D
var rng := RandomNumberGenerator.new()
var tools := {}
var mats := {}
var facade_mats: Array[StandardMaterial3D] = []
var _layer := ""          # "d" = close-up detail, hidden far away


static func _tex(n: String) -> Texture2D:
	var p := TEX + n + ".jpg"
	return load(p) as Texture2D if ResourceLoader.exists(p) else null


static func surface(n: String, tile: float, tint := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = _tex(n + "_c")
	var nt := _tex(n + "_n")
	if nt != null:
		m.normal_enabled = true
		m.normal_texture = nt
	var rt := _tex(n + "_r")
	if rt != null:
		m.roughness_texture = rt
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE / tile
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


# metal / wood from the Sabak engine: glTF packing, G = roughness, B = metallic
static func sabak(n: String, tile: float, tint := Color.WHITE) -> StandardMaterial3D:
	var m := surface("sabak_" + n, tile, tint)
	var mr := _tex("sabak_" + n + "_mr")
	if mr != null:
		m.roughness_texture = mr
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic = 1.0
		m.metallic_texture = mr
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
	return m


func _plain(c: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


# Interior mapping: every window shows a furnished room with real parallax, without
# any geometry behind it.
const GLASS_SHADER := """
shader_type spatial;
uniform float night = 0.0;
uniform float mirror = 0.0;
varying vec3 wpos;
varying vec3 wnorm;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnorm = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
}

void fragment() {
	vec3 n = normalize(wnorm);
	vec3 t = vec3(n.z, 0.0, -n.x);
	vec3 d = normalize(wpos - CAMERA_POSITION_WORLD);
	vec3 ld = vec3(dot(d, t), d.y, -dot(d, n));
	bool shop = wpos.y < 4.4;
	vec3 size = shop ? vec3(4.0, 4.4, 4.5) : vec3(4.0, 3.2, 4.0);
	vec2 uv = vec2(dot(wpos, t) + 2.0, shop ? wpos.y : wpos.y - 4.4);
	vec2 cell = floor(uv / size.xy);
	vec3 p = vec3(uv - cell * size.xy, 0.0);
	vec3 safe = sign(ld) * max(abs(ld), vec3(0.0005));
	vec3 far_side = step(vec3(0.0), safe) * size;
	vec3 k = (far_side - p) / safe;
	float dist = min(min(k.x, k.y), k.z);
	vec3 h = p + safe * dist;
	float id = hash(cell + n.xz * 17.0);
	vec3 wall = mix(vec3(0.55, 0.45, 0.33), vec3(0.34, 0.42, 0.45), step(0.5, hash(cell * 3.1 + 1.0)));
	vec3 col = wall;
	if (k.y <= dist + 0.001) {
		if (safe.y > 0.0) {
			col = vec3(0.5);
			if (abs(h.x - 2.0) < 0.7 && abs(h.z - 2.0) < 0.5) col = vec3(1.7, 1.55, 1.3);
		} else {
			col = vec3(0.22, 0.15, 0.1) * (0.8 + 0.2 * step(0.5, fract(h.x * 2.0)));
		}
	} else if (k.z <= dist + 0.001) {
		if (shop && h.y < 2.8 && h.x > 0.4 && h.x < 3.6) {
			vec2 item = floor(vec2(h.x * 4.0, h.y / 0.6));
			col = mix(wall * 0.6, 0.15 + 0.5 * vec3(hash(item), hash(item + 3.0), hash(item + 7.0)), 0.4 * step(0.35, hash(item + 5.0)));
			if (fract(h.y / 0.6) < 0.1) col = vec3(0.12);
		} else if (!shop && h.y < 1.1 && abs(h.x - 1.6) < 1.0) {
			col = vec3(0.16, 0.09, 0.07);
		} else if (!shop && abs(h.x - 2.9) < 0.45 && abs(h.y - 1.9) < 0.35) {
			col = vec3(0.2, 0.3, 0.42);
		}
	} else {
		col = wall * 0.75;
		if (shop && h.y < 2.6 && h.z > 0.6) {
			vec2 item = floor(vec2(h.z * 3.5, h.y / 0.55));
			col = mix(wall * 0.55, 0.15 + 0.45 * vec3(hash(item + 11.0), hash(item + 13.0), hash(item + 17.0)), 0.35 * step(0.4, hash(item + 19.0)));
			if (fract(h.y / 0.55) < 0.12) col = vec3(0.1);
		}
	}
	col *= 1.0 - 0.45 * clamp(h.z / size.z, 0.0, 1.0);
	// curtains and blinds in some flats
	if (!shop && id > 0.7 && (p.y > 2.2 || abs(p.x - 2.0) > 0.5)) col = vec3(0.6, 0.55, 0.47);
	float lit = step(0.3, hash(cell + 9.0));
	if (shop) lit = 1.0;
	ALBEDO = mix(vec3(0.015, 0.018, 0.022), vec3(0.22, 0.31, 0.38), mirror);
	ROUGHNESS = 0.05;
	METALLIC = mix(0.2, 0.9, mirror);
	SPECULAR = 0.8;
	EMISSION = col * mix(shop ? 0.7 : 0.38, lit * 0.9 + 0.03, night) * (1.0 - 0.85 * mirror * (1.0 - night));
}
"""


func _interior_glass() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = GLASS_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


# Walls: photo material plus dirt at street level, rain streaks and large scale
# tone changes, so no two metres of a facade look the same.
const WALL_SHADER := """
shader_type spatial;
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec4 tint : source_color = vec4(1.0);
uniform float tile = 3.0;
varying vec3 wpos;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void vertex() {
	wpos = VERTEX;
	vec3 n = NORMAL;
	if (abs(n.y) > 0.5) { TANGENT = vec3(1, 0, 0); BINORMAL = vec3(0, 0, 1); UV = VERTEX.xz; }
	else if (abs(n.x) > 0.5) { TANGENT = vec3(0, 0, -sign(n.x)); BINORMAL = vec3(0, -1, 0); UV = vec2(-sign(n.x) * VERTEX.z, -VERTEX.y); }
	else { TANGENT = vec3(sign(n.z), 0, 0); BINORMAL = vec3(0, -1, 0); UV = vec2(sign(n.z) * VERTEX.x, -VERTEX.y); }
}

void fragment() {
	vec2 uv = UV / tile;
	vec3 col = texture(albedo_tex, uv).rgb * tint.rgb;
	float along = UV.x;
	float big = noise(vec2(along, wpos.y) * 0.23);
	float fine = noise(vec2(along, wpos.y) * 1.7);
	col *= 0.82 + 0.3 * big + 0.08 * (fine - 0.5);
	float streak = smoothstep(0.55, 0.95, noise(vec2(along * 3.1, wpos.y * 0.18))) * noise(vec2(along * 9.0, wpos.y * 0.6));
	col *= 1.0 - 0.38 * streak;
	float base = 1.0 - smoothstep(0.0, 1.3 + fine, wpos.y);
	col = mix(col, col * vec3(0.45, 0.40, 0.34), base);
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rough_tex, uv).r + 0.08 * (big - 0.5), 0.05, 1.0);
	NORMAL_MAP = texture(normal_tex, uv).rgb;
	NORMAL_MAP_DEPTH = 1.4;
}
"""

var _wall_shader: Shader


func _wall(n: String, tile: float, tint := Color.WHITE) -> ShaderMaterial:
	if _wall_shader == null:
		_wall_shader = Shader.new()
		_wall_shader.code = WALL_SHADER
	var m := ShaderMaterial.new()
	m.shader = _wall_shader
	m.set_shader_parameter("albedo_tex", _tex(n + "_c"))
	m.set_shader_parameter("normal_tex", _tex(n + "_n"))
	var r := _tex(n + "_r")
	if r != null:
		m.set_shader_parameter("rough_tex", r)
	m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("tint", tint)
	return m


# soft darkening where walls meet the pavement
func _contact_shade() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
varying vec3 wpos;
void vertex() { wpos = VERTEX; }
void fragment() {
	vec2 local = mod(wpos.xz, 54.0) - 27.0;
	vec2 q = abs(abs(local) - 10.0) - 8.5;
	float d = length(max(q, 0.0));
	ALBEDO = vec3(0.0);
	ALPHA = 0.55 * pow(1.0 - clamp(d / 1.3, 0.0, 1.0), 2.0);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


# cups, cans and paper blown against kerbs and walls
func _litter(c: Vector3) -> void:
	_layer = "d"
	for i in 26:
		var side := rng.randi() % 4
		var yaw := side * PI * 0.5
		var out := Vector3(sin(yaw), 0, cos(yaw))
		var t := Vector3(cos(yaw), 0, -sin(yaw))
		var edge := 18.75 if rng.randf() < 0.45 else 19.85
		var p := c + out * (edge + rng.randf_range(-0.2, 0.2)) + t * rng.randf_range(-18.0, 18.0)
		var a := rng.randf() * TAU
		var u := Vector3(cos(a), 0, sin(a)) * rng.randf_range(0.07, 0.2)
		var v := Vector3(-u.z, 0, u.x) * rng.randf_range(0.5, 0.9)
		if rng.randf() < 0.75:
			p.y = 0.075 + rng.randf() * 0.01
			_quad("paper", p - u + v, p + u + v, p + u - v + Vector3(0, rng.randf() * 0.05, 0), p - u - v)
		else:
			box("a%d" % (rng.randi() % AWNINGS.size()) if rng.randf() < 0.5 else "metal", p + Vector3(0, 0.12, 0), Vector3(0.09, 0.13, 0.09))
	_layer = ""


func setup(h: Node3D) -> void:
	host = h
	rng.seed = 11
	mats["brick"] = _wall("brick", 2.6)
	mats["brick2"] = _wall("brick", 2.6, Color(0.72, 0.68, 0.66))
	mats["concrete"] = _wall("concrete", 4.0, Color(0.92, 0.9, 0.86))
	mats["stone"] = _wall("concrete", 3.2, Color(0.95, 0.84, 0.66))
	mats["dark"] = _wall("concrete", 3.0, Color(0.34, 0.33, 0.33))
	mats["paving"] = surface("paving", 3.0, Color(0.9, 0.88, 0.85))
	mats["roof"] = surface("roof", 6.0, Color(0.55, 0.53, 0.5))
	mats["glass"] = _interior_glass()
	mats["glass_t"] = _interior_glass()
	mats["glass_t"].set_shader_parameter("mirror", 0.8)
	mats["frame"] = sabak("iron", 1.6, Color(0.32, 0.32, 0.34))
	mats["metal"] = sabak("steel", 1.8, Color(0.62, 0.64, 0.66))
	mats["rust"] = sabak("iron", 2.0, Color(0.9, 0.85, 0.8))
	mats["wood"] = sabak("wood", 1.4, Color(0.75, 0.62, 0.5))
	mats["shutter"] = sabak("wood", 1.0, Color(0.28, 0.46, 0.44))
	mats["shutter"].metallic = 0.0
	mats["shutter"].metallic_texture = null
	mats["bark"] = sabak("wood", 0.9, Color(0.55, 0.47, 0.36))
	mats["bark"].metallic = 0.0
	mats["bark"].metallic_texture = null
	mats["leaf"] = _plain(Color(0.13, 0.27, 0.07), 0.65)
	mats["leaf"].cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["leaf"].backlight_enabled = true
	mats["leaf"].backlight = Color(0.16, 0.24, 0.04)
	mats["p0"] = _wall("plaster", 3.5, Color(0.95, 0.86, 0.68))
	mats["p1"] = _wall("plaster", 3.5, Color(0.80, 0.55, 0.42))
	mats["p2"] = _wall("plaster2", 3.5, Color(0.90, 0.90, 0.86))
	mats["p3"] = _wall("plaster2", 3.5, Color(0.62, 0.72, 0.70))
	mats["tiles"] = _wall("tiles", 1.2, Color(0.62, 0.66, 0.62))
	mats["ao"] = _contact_shade()
	mats["paper"] = _plain(Color(0.62, 0.6, 0.55), 0.9)
	mats["paper"].cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["lit"] = _plain(Color(0.9, 0.75, 0.5), 0.5)
	mats["lit"].emission_enabled = true
	mats["lit"].emission = Color(1.0, 0.72, 0.4)
	mats["lit"].emission_energy_multiplier = 0.35
	for i in AWNINGS.size():
		mats["a%d" % i] = _plain(AWNINGS[i], 0.85)


const CHUNK := 108.0
const DETAIL_CHUNK := 54.0

func _buf(mat: String, at: Vector3) -> Array:
	var size := DETAIL_CHUNK if _layer == "d" else CHUNK
	var key := "%s|%d|%d|%s" % [mat, floori(at.x / size), floori(at.z / size), _layer]
	if not tools.has(key):
		tools[key] = [PackedVector3Array(), PackedVector3Array()]
	return tools[key]


# a quad given bottom-left, bottom-right, top-right, top-left as seen from outside
func _quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	var buf := _buf(key, (a + c) * 0.5)
	var n := (b - a).cross(d - a).normalized()
	# packed arrays are copied on read, so append through the container
	var v: PackedVector3Array = buf[0]
	var nn: PackedVector3Array = buf[1]
	buf[0] = null
	buf[1] = null
	v.append(a); v.append(c); v.append(b); v.append(a); v.append(d); v.append(c)
	for i in 6:
		nn.append(n)
	buf[0] = v
	buf[1] = nn


func box(key: String, c: Vector3, s: Vector3, top := true) -> void:
	var x := s.x * 0.5
	var y := s.y * 0.5
	var z := s.z * 0.5
	var a := c + Vector3(-x, -y, z)
	var b := c + Vector3(x, -y, z)
	var cc := c + Vector3(x, y, z)
	var d := c + Vector3(-x, y, z)
	var e := c + Vector3(-x, -y, -z)
	var f := c + Vector3(x, -y, -z)
	var g := c + Vector3(x, y, -z)
	var h := c + Vector3(-x, y, -z)
	_quad(key, a, b, cc, d)
	_quad(key, f, e, h, g)
	_quad(key, b, f, g, cc)
	_quad(key, e, a, d, h)
	if top:
		_quad(key, d, cc, g, h)


func _sign(text: String, pos: Vector3, yaw: float) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 72
	l.pixel_size = 0.0075
	l.outline_size = 0
	l.modulate = Color(0.96, 0.92, 0.82)
	l.position = pos
	l.rotation.y = yaw
	l.visibility_range_end = 70.0
	l.double_sided = false
	host.add_child(l)


func _storefront(c: Vector3, base_key: String) -> void:
	var h := SIZE * 0.5
	# recessed glass core
	box("glass", c + Vector3(0, 1.8, 0), Vector3(SIZE - 0.5, 3.6, SIZE - 0.5), false)
	for side in 4:
		var yaw := side * PI * 0.5
		var n := Vector3(sin(yaw), 0, cos(yaw))
		var t := Vector3(cos(yaw), 0, -sin(yaw))
		var face := c + n * h
		# nothing sticks out into the narrow climbing passage
		var alley_side := (absf(face.x - 27.0) < 1.6 or absf(face.z - 27.0) < 1.6) and Vector2(face.x - 27.0, face.z - 27.0).length() < 20.0
		var along := func(x: float, y: float, z: float) -> Vector3: return face + t * x + Vector3(0, y, 0) + n * z
		var oriented := func(sx: float, sy: float, sz: float) -> Vector3:
			return Vector3(sx, sy, sz) if side % 2 == 0 else Vector3(sz, sy, sx)
		for k in 5:   # piers
			box("stone" if base_key == "dark" else base_key, along.call(-h + 0.4 + k * (SIZE - 0.8) / 4.0, 1.8, -0.15), oriented.call(0.8, 3.6, 0.5), false)
		box(base_key, along.call(0.0, 3.96, -0.15), oriented.call(SIZE, 0.72, 0.5))
		box("concrete", along.call(0.0, 0.2, -0.1), oriented.call(SIZE, 0.4, 0.5))
		box("concrete", along.call(0.0, GROUND_H + 0.04, 0.12), oriented.call(SIZE + 0.5, 0.24, 0.7))
		for k in 4:
			var x := -h + 0.4 + (k + 0.5) * (SIZE - 0.8) / 4.0
			box("frame", along.call(x, 1.8, -0.2), oriented.call(0.07, 3.2, 0.1), false)
			box("frame", along.call(x, 2.6, -0.2), oriented.call(3.2, 0.07, 0.1), false)
			if rng.randf() < 0.3:
				box("lit", along.call(x, 3.3, -0.22), oriented.call(2.6, 0.16, 0.05), false)
			if rng.randf() < 0.45 and not alley_side:
				var a: String = "a%d" % (rng.randi() % AWNINGS.size())
				var half := 1.55
				var p0: Vector3 = along.call(-half + x, 2.75, 0.95)
				var p1: Vector3 = along.call(half + x, 2.75, 0.95)
				var p2: Vector3 = along.call(half + x, 3.45, 0.05)
				var p3: Vector3 = along.call(-half + x, 3.45, 0.05)
				_quad(a, p0, p1, p2, p3)
				_quad(a, p3, p2, p1, p0)
				box(a, along.call(x, 2.64, 0.95), oriented.call(3.1, 0.22, 0.04), false)
		if rng.randf() < 0.75 and not alley_side:
			var sx := rng.randf_range(-3.0, 3.0)
			box("frame", along.call(sx, 3.96, 0.14), oriented.call(5.0, 0.62, 0.08))
			_sign(SHOPS[rng.randi() % SHOPS.size()], along.call(sx, 3.96, 0.2), yaw)


func _roof(c: Vector3, w: float, y: float) -> void:
	var h := w * 0.5
	_quad("roof", c + Vector3(-h, y, h), c + Vector3(h, y, h), c + Vector3(h, y, -h), c + Vector3(-h, y, -h))
	for s in [-1.0, 1.0]:
		box("concrete", c + Vector3(0, y + 0.45, s * (h - 0.05)), Vector3(w + 0.35, 0.9, 0.4))
		box("concrete", c + Vector3(s * (h - 0.05), y + 0.45, 0), Vector3(0.4, 0.9, w - 0.3))
	for k in rng.randi_range(2, 4):   # air conditioners
		var p := c + Vector3(rng.randf_range(-h + 2, h - 2), y + 0.55, rng.randf_range(-h + 2, h - 2))
		box("metal", p, Vector3(1.7, 1.1, 1.2))
		box("frame", p + Vector3(0, 0.6, 0), Vector3(1.0, 0.1, 0.8))
	if rng.randf() < 0.35:   # water tank on legs
		var p := c + Vector3(rng.randf_range(-3, 3), y, rng.randf_range(-3, 3))
		for lx in [-0.9, 0.9]:
			for lz in [-0.9, 0.9]:
				box("frame", p + Vector3(lx, 1.0, lz), Vector3(0.16, 2.0, 0.16), false)
		box("dark", p + Vector3(0, 3.0, 0), Vector3(2.4, 2.1, 2.4))
		box("metal", p + Vector3(0, 4.15, 0), Vector3(2.6, 0.2, 2.6))
	if rng.randf() < 0.4:
		box("frame", c + Vector3(h - 2.0, y + 3.5, -h + 2.0), Vector3(0.12, 7.0, 0.12), false)


# one face of a building: o = middle of its foot, n = outward, t = to the right
class Face:
	var o: Vector3
	var n: Vector3
	var t: Vector3
	var side: int
	var w: float
	func p(x: float, y: float, z := 0.0) -> Vector3:
		return o + t * x + Vector3(0, y, 0) + n * z
	func s(sx: float, sy: float, sz: float) -> Vector3:
		return Vector3(sx, sy, sz) if side % 2 == 0 else Vector3(sz, sy, sx)


func _face(c: Vector3, w: float, side: int) -> Face:
	var f := Face.new()
	var yaw := side * PI * 0.5
	f.n = Vector3(sin(yaw), 0, cos(yaw)).round()
	f.t = Vector3(cos(yaw), 0, -sin(yaw)).round()
	f.o = c + f.n * w * 0.5
	f.side = side
	f.w = w
	return f


func _flat(key: String, f: Face, x0: float, x1: float, y0: float, y1: float, z := 0.0) -> void:
	_quad(key, f.p(x0, y0, z), f.p(x1, y0, z), f.p(x1, y1, z), f.p(x0, y1, z))


func _bx(key: String, f: Face, x: float, y: float, z: float, sx: float, sy: float, sz: float) -> void:
	box(key, f.p(x, y, z), f.s(sx, sy, sz))


# wall section with a real, recessed opening
func _window(wall: String, glass: String, f: Face, x0: float, x1: float, y0: float, y1: float, wx: float, ww: float, sill: float, wh: float, r: float) -> void:
	var a := wx - ww * 0.5
	var b := wx + ww * 0.5
	var lo := y0 + sill
	var hi := lo + wh
	_flat(wall, f, x0, a, y0, y1)
	_flat(wall, f, b, x1, y0, y1)
	_flat(wall, f, a, b, y0, lo)
	_flat(wall, f, a, b, hi, y1)
	_quad(wall, f.p(a, lo), f.p(a, lo, -r), f.p(a, hi, -r), f.p(a, hi))
	_quad(wall, f.p(b, lo, -r), f.p(b, lo), f.p(b, hi), f.p(b, hi, -r))
	_quad("concrete", f.p(a, lo), f.p(b, lo), f.p(b, lo, -r), f.p(a, lo, -r))
	_quad(wall, f.p(a, hi, -r), f.p(b, hi, -r), f.p(b, hi), f.p(a, hi))
	_flat(glass, f, a, b, lo, hi, -r)


# mullions and surround just in front of the pane
func _frames(f: Face, wx: float, ww: float, lo: float, wh: float, r: float, cols: int, key := "frame") -> void:
	var z := -r + 0.02
	var a := wx - ww * 0.5
	for i in cols + 1:
		var x := a + ww * i / cols
		_flat(key, f, x - 0.04, x + 0.04, lo, lo + wh, z)
	for y in [lo + 0.04, lo + wh * 0.68, lo + wh - 0.04]:
		_flat(key, f, a, a + ww, y - 0.04, y + 0.04, z + 0.005)


func _brick_face(f: Face, wall: String, y0: float, floors: int) -> void:
	var bays := 5 if f.w > 14.0 else 3
	var bw := f.w / bays
	for fl in floors:
		var y := y0 + fl * 3.2
		for i in bays:
			var x0 := -f.w * 0.5 + i * bw
			var wx := x0 + bw * 0.5
			_window(wall, "glass", f, x0, x0 + bw, y, y + 3.2, wx, 1.5, 0.65, 2.1, 0.28)
			_layer = "d"
			_bx("concrete", f, wx, y + 2.89, 0.05, 1.86, 0.28, 0.14)
			_bx("concrete", f, wx, y + 2.94, 0.09, 0.26, 0.4, 0.14)
			_bx("concrete", f, wx, y + 0.6, 0.07, 1.8, 0.12, 0.28)
			_frames(f, wx, 1.5, y + 0.65, 2.1, 0.28, 2)
			if rng.randf() < 0.08:
				_bx("metal", f, wx, y + 0.3, 0.22, 0.85, 0.5, 0.42)
			_layer = ""
		if fl % 3 == 2:
			_bx("concrete", f, 0.0, y + 3.2, 0.08, f.w + 0.2, 0.22, 0.2)
	var top := y0 + floors * 3.2
	_bx("concrete", f, 0.0, top - 0.12, 0.2, f.w + 0.5, 0.24, 0.45)
	_bx("stone", f, 0.0, top - 0.36, 0.1, f.w + 0.25, 0.24, 0.24)
	_layer = "d"
	var x := -f.w * 0.5
	while x < f.w * 0.5:   # dentils
		_bx("concrete", f, x + 0.25, top - 0.34, 0.27, 0.18, 0.2, 0.14)
		x += 0.55
	_layer = ""
	for e in [-1.0, 1.0]:
		_bx(wall, f, e * (f.w * 0.5 - 0.22), y0 + floors * 1.6, 0.06, 0.44, floors * 3.2 - 0.5, 0.14)


func _home_face(f: Face, wall: String, y0: float, floors: int) -> void:
	var bays := 4
	var bw := f.w / bays
	var balc := rng.randi() % bays
	for fl in floors:
		var y := y0 + fl * 3.2
		for i in bays:
			var x0 := -f.w * 0.5 + i * bw
			var wx := x0 + bw * 0.5
			var door := i == balc or (i == bays - 1 - balc and fl % 2 == 1)
			var ww := 1.5
			var sill := 0.12 if door else 0.85
			var wh := 2.6 if door else 1.75
			_window(wall, "glass", f, x0, x0 + bw, y, y + 3.2, wx, ww, sill, wh, 0.2)
			_layer = "d"
			_frames(f, wx, ww, y + sill, wh, 0.2, 2, "wood")
			if door:
				_bx("concrete", f, wx, y + 0.04, 0.55, 2.7, 0.16, 1.1)
				_bx("frame", f, wx, y + 1.12, 1.06, 2.7, 0.07, 0.07)
				for k in 12:
					_flat("frame", f, wx - 1.34 + k * 0.243, wx - 1.31 + k * 0.243, y + 0.1, y + 1.1, 1.06)
				for e in [-1.33, 1.33]:
					_bx("frame", f, wx + e, y + 1.12, 0.54, 0.06, 0.06, 1.06)
					_bx("frame", f, wx + e, y + 0.6, 1.06, 0.06, 1.04, 0.06)
				if rng.randf() < 0.3:
					_bx("a%d" % (rng.randi() % AWNINGS.size()), f, wx + rng.randf_range(-0.6, 0.6), y + 0.75, 1.1, 0.55, 0.65, 0.03)
			else:
				_bx("concrete", f, wx, y + sill - 0.05, 0.08, 1.75, 0.1, 0.24)
				if rng.randf() < 0.75:
					for e in [-1.0, 1.0]:
						_bx("shutter", f, wx + e * 1.12, y + sill + wh * 0.5, 0.05, 0.68, wh, 0.07)
				if rng.randf() < 0.15:
					_bx("metal", f, wx, y + 0.42, 0.2, 0.82, 0.48, 0.38)
			_layer = ""
	_bx("concrete", f, 0.0, y0 + floors * 3.2 - 0.1, 0.15, f.w + 0.4, 0.2, 0.34)
	_layer = "d"   # drain pipe
	_bx("metal", f, f.w * 0.5 - 0.35, y0 + floors * 1.6, 0.1, 0.13, floors * 3.2, 0.13)
	_layer = ""


func _office_face(f: Face, wall: String, y0: float, floors: int) -> void:
	var bays := 5 if f.w > 14.0 else 3
	var bw := f.w / bays
	for fl in floors:
		var y := y0 + fl * 3.2
		for i in bays:
			var x0 := -f.w * 0.5 + i * bw
			var wx := x0 + bw * 0.5
			_window(wall, "glass", f, x0, x0 + bw, y, y + 3.2, wx, bw - 0.7, 0.3, 2.65, 0.45)
			_layer = "d"
			_bx("metal", f, wx, y + 0.72, -0.38, bw - 0.72, 0.78, 0.08)
			_frames(f, wx, bw - 0.7, y + 1.12, 1.82, 0.45, 2)
			_layer = ""
		_bx(wall, f, 0.0, y + 0.06, 0.07, f.w, 0.18, 0.16)
	for i in bays + 1:   # full height pilasters
		var x := -f.w * 0.5 + i * bw
		x = clampf(x, -f.w * 0.5 + 0.24, f.w * 0.5 - 0.24)
		_bx(wall, f, x, y0 + floors * 1.6, 0.14, 0.46, floors * 3.2, 0.32)
	_bx(wall, f, 0.0, y0 + floors * 3.2 - 0.2, 0.22, f.w + 0.55, 0.45, 0.5)


func _curtain_face(f: Face, y0: float, floors: int) -> void:
	_flat("glass_t", f, -f.w * 0.5, f.w * 0.5, y0, y0 + floors * 3.2)
	for fl in floors + 1:
		_bx("metal" if fl % 4 == 0 else "frame", f, 0.0, y0 + fl * 3.2, 0.03, f.w + 0.1, 0.42, 0.08)
	var cols := int(f.w / 1.4)
	for i in cols + 1:
		var x := -f.w * 0.5 + f.w * i / cols
		_bx("metal", f, x, y0 + floors * 1.6, 0.08, 0.07, floors * 3.2, 0.16)
	_layer = "d"
	for fl in floors:
		_flat("frame", f, -f.w * 0.5, f.w * 0.5, y0 + fl * 3.2 + 2.45, y0 + fl * 3.2 + 2.5, 0.03)
	_layer = ""


func _ribbon_face(f: Face, wall: String, y0: float, floors: int) -> void:
	for fl in floors:
		var y := y0 + fl * 3.2
		_window(wall, "glass", f, -f.w * 0.5, f.w * 0.5, y, y + 3.2, 0.0, f.w - 1.4, 0.95, 1.85, 0.3)
		_bx("concrete", f, 0.0, y + 0.02, 0.22, f.w + 0.45, 0.2, 0.46)
		_layer = "d"
		_frames(f, 0.0, f.w - 1.4, y + 0.95, 1.85, 0.3, int(f.w / 1.6))
		_bx("metal", f, 0.0, y + 0.92, 0.04, f.w - 1.3, 0.07, 0.14)
		_layer = ""


func _storey_block(c: Vector3, w: float, style: int, wall: String, y0: float, y1: float) -> void:
	var floors := int(roundf((y1 - y0) / 3.2))
	if floors < 1:
		return
	for side in 4:
		var f := _face(c, w, side)
		match style:
			0: _brick_face(f, wall, y0, floors)
			1: _home_face(f, wall, y0, floors)
			2: _office_face(f, wall, y0, floors)
			3: _curtain_face(f, y0, floors)
			4: _ribbon_face(f, wall, y0, floors)
	_roof(c, w, y1)


func building(c: Vector3, height: float) -> void:
	_quad("ao", c + Vector3(-9.9, 0.072, 9.9), c + Vector3(9.9, 0.072, 9.9), c + Vector3(9.9, 0.072, -9.9), c + Vector3(-9.9, 0.072, -9.9))
	var style: int
	if height > 30.0:
		style = [3, 3, 2, 0][rng.randi() % 4]
	elif height > 14.0:
		style = [0, 1, 2, 4, 3, 0][rng.randi() % 6]
	else:
		style = [1, 1, 0, 4][rng.randi() % 4]
	var wall: String
	match style:
		0: wall = ["brick", "brick2"][rng.randi() % 2]
		1: wall = "p%d" % (rng.randi() % 4)
		2: wall = ["stone", "concrete", "dark"][rng.randi() % 3]
		3: wall = "dark"
		_: wall = ["tiles", "p2", "stone"][rng.randi() % 3]
	_storefront(c, "brick" if style == 0 else ("dark" if style >= 3 else "concrete"))
	var top := GROUND_H + maxf(3.2, roundf((height - GROUND_H) / 3.2) * 3.2)
	if height > 30.0:
		var mid := GROUND_H + roundf((top - GROUND_H) * 0.68 / 3.2) * 3.2
		_storey_block(c, SIZE, style, wall, GROUND_H, mid)
		_storey_block(c, SIZE - 5.0, style, wall, mid, top)
	else:
		_storey_block(c, SIZE, style, wall, GROUND_H, top)
		if style == 0:
			_layer = "d"
			_fire_escape(c, top)
			_layer = ""


func _side(c: Vector3, side: int) -> Array:
	var yaw := side * PI * 0.5
	var n := Vector3(sin(yaw), 0, cos(yaw))
	return [c + n * SIZE * 0.5, n, Vector3(cos(yaw), 0, -sin(yaw))]


func _sized(side: int, sx: float, sy: float, sz: float) -> Vector3:
	return Vector3(sx, sy, sz) if side % 2 == 0 else Vector3(sz, sy, sx)


func _fire_escape(c: Vector3, top: float) -> void:
	var side := rng.randi() % 4
	var f := _side(c, side)
	var face: Vector3 = f[0]
	var n: Vector3 = f[1]
	var t: Vector3 = f[2]
	var x := rng.randf_range(-4.0, 4.0)
	var y := GROUND_H + 3.2
	var flip := 1.0
	while y < top - 1.0:
		var p := face + t * x + n * 0.6 + Vector3(0, y, 0)
		box("rust", p, _sized(side, 3.4, 0.08, 1.2))
		box("frame", p + n * 0.58 + Vector3(0, 1.0, 0), _sized(side, 3.4, 0.07, 0.07), false)
		for k in 9:
			box("frame", p + n * 0.58 + t * (-1.68 + k * 0.42) + Vector3(0, 0.5, 0), Vector3(0.05, 1.0, 0.05), false)
		for k in 10:   # stair down to the landing below
			box("rust", p + t * flip * (1.2 - k * 0.26) - Vector3(0, k * 0.32, 0), _sized(side, 0.28, 0.06, 0.6), false)
		flip = -flip
		y += 3.2


# date palm: ringed leaning trunk and drooping fronds made of separate leaflets
func palm(at: Vector3) -> void:
	_layer = ""
	var height := rng.randf_range(5.0, 7.5)
	var lean := Vector3(rng.randf_range(-0.6, 0.6), 0, rng.randf_range(-0.6, 0.6))
	var segs := 12
	for i in segs:
		var k0 := float(i) / segs
		var k1 := float(i + 1) / segs
		var p0 := at + lean * k0 * k0 + Vector3(0, height * k0, 0)
		var p1 := at + lean * k1 * k1 + Vector3(0, height * k1, 0)
		var r0 := lerpf(0.25, 0.16, k0)
		var r1 := r0 * 0.82   # each ring flares at its foot, like old frond bases
		for j in 7:
			var a0 := TAU * j / 7.0 + i * 0.45
			var a1 := TAU * (j + 1) / 7.0 + i * 0.45
			var d0 := Vector3(cos(a0), 0, sin(a0))
			var d1 := Vector3(cos(a1), 0, sin(a1))
			_quad("bark", p0 + d1 * r0, p0 + d0 * r0, p1 + d0 * r1, p1 + d1 * r1)
	var crown := at + lean + Vector3(0, height, 0)
	box("bark", crown, Vector3(0.4, 0.45, 0.4))
	var n := 13
	for i in n:
		var a := TAU * i / n + rng.randf_range(-0.2, 0.2)
		var out := Vector3(cos(a), 0, sin(a))
		var across := Vector3(-out.z, 0, out.x)
		var rise := rng.randf_range(0.2, 1.5)
		var reach := rng.randf_range(2.4, 3.3)
		var prev := crown
		for j in range(1, 11):
			var k := j / 10.0
			var p := crown + out * reach * k + Vector3(0, rise * sin(k * 2.2) - 1.5 * k * k, 0)
			var wid := 0.75 * sin(PI * minf(k * 0.85 + 0.1, 1.0))
			for sgn in [-1.0, 1.0]:
				var tip: Vector3 = p + across * sgn * wid + out * 0.3 - Vector3(0, wid * 0.45, 0)
				_quad("leaf", prev, tip, tip + out * 0.05, p)
			prev = p


# street furniture along one block edge
func sidewalk(c: Vector3) -> void:
	_litter(c)
	_quad("paving", c + Vector3(-20, 0.06, 20), c + Vector3(20, 0.06, 20), c + Vector3(20, 0.06, -20), c + Vector3(-20, 0.06, -20))
	for s in [-1.0, 1.0]:
		box("concrete", c + Vector3(0, 0.07, s * 20.15), Vector3(40.6, 0.14, 0.3))
		box("concrete", c + Vector3(s * 20.15, 0.07, 0), Vector3(0.3, 0.14, 40.0))
	for i in 4:
		var yaw := i * PI * 0.5
		var out := Vector3(sin(yaw), 0, cos(yaw))
		var t := Vector3(cos(yaw), 0, -sin(yaw))
		for off in [-14.0, 0.0, 14.0]:
			if rng.randf() < 0.6:
				var q: Vector3 = c + out * 19.0 + t * (off + rng.randf_range(-1.5, 1.5))
				if q.distance_to(Vector3(27, 0, 8)) > 4.0:   # keep the alley mouth clear
					box("concrete", q + Vector3(0, 0.14, 0), Vector3(1.3, 0.16, 1.3))
					palm(q)
		var p := c + out * 19.4 + t * rng.randf_range(-12.0, 12.0)
		if rng.randf() < 0.5:   # hydrant
			box("a0", p + Vector3(0, 0.38, 0), Vector3(0.3, 0.64, 0.3))
			box("a0", p + Vector3(0, 0.5, 0), Vector3(0.52, 0.16, 0.18))
		else:                   # litter bin
			box("wood", p + Vector3(0, 0.56, 0), Vector3(0.62, 1.0, 0.62))
			box("frame", p + Vector3(0, 1.1, 0), Vector3(0.7, 0.1, 0.7))


func commit() -> void:
	for chunk in tools.keys():
		var buf: Array = tools[chunk]
		var parts: PackedStringArray = String(chunk).split("|")
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = buf[0]
		arr[Mesh.ARRAY_NORMAL] = buf[1]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mats[parts[0]]
		if parts[0] in ["paving", "roof", "glass", "glass_t", "ao", "paper"]:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if parts[3] == "d":
			mi.visibility_range_end = 95.0
			mi.visibility_range_end_margin = 8.0
		host.add_child(mi)
	tools.clear()
