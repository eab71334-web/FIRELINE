class_name CityBuilder
# city.gd - textured downtown: facades, storefronts, cornices, roof plant, sidewalks.
# Everything static is merged into one mesh per material to keep draw calls low.

const TEX := "res://game/tex/city/"
const GROUND_H := 4.4        # shop floor height
const SIZE := 17.0           # building footprint

# facade: [texture name, tile width m, tile height m, lit windows]
const FACADES := [
	["brick_win", 16.8, 19.2], ["concrete_win", 16.8, 19.2], ["loft_win", 16.8, 19.2],
	["band_win", 17.0, 25.6], ["glass_win", 19.0, 31.0],
]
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
			col = 0.25 + 0.6 * vec3(hash(item), hash(item + 3.0), hash(item + 7.0));
			if (fract(h.y / 0.6) < 0.1) col = vec3(0.12);
		} else if (!shop && h.y < 1.1 && abs(h.x - 1.6) < 1.0) {
			col = vec3(0.16, 0.09, 0.07);
		} else if (!shop && abs(h.x - 2.9) < 0.45 && abs(h.y - 1.9) < 0.35) {
			col = vec3(0.2, 0.3, 0.42);
		}
	} else {
		col = wall * 0.75;
	}
	col *= 1.0 - 0.45 * clamp(h.z / size.z, 0.0, 1.0);
	// curtains and blinds in some flats
	if (!shop && id > 0.7 && (p.y > 2.2 || abs(p.x - 2.0) > 0.5)) col = vec3(0.6, 0.55, 0.47);
	float lit = step(0.45, hash(cell + 9.0));
	if (shop) lit = 1.0;
	ALBEDO = vec3(0.015, 0.018, 0.022);
	ROUGHNESS = 0.05;
	METALLIC = 0.2;
	SPECULAR = 0.8;
	EMISSION = col * mix(shop ? 0.7 : 0.38, lit * 0.9 + 0.03, night);
}
"""


func _interior_glass() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = GLASS_SHADER
	var m := ShaderMaterial.new()
	m.shader = sh
	return m


func setup(h: Node3D) -> void:
	host = h
	rng.seed = 11
	for i in FACADES.size():
		var n: String = FACADES[i][0]
		var m := surface(n, 1.0)
		m.uv1_triplanar = false
		m.uv1_world_triplanar = false
		m.uv1_scale = Vector3.ONE
		m.emission_enabled = true
		m.emission = Color.BLACK
		m.emission_texture = _tex(n + "_e")
		m.emission_energy_multiplier = 0.0
		if n == "glass_win" or n == "band_win":
			m.metallic = 0.45
			m.metallic_specular = 0.8
		mats["f%d" % i] = m
		facade_mats.append(m)
	mats["brick"] = surface("brick", 2.6)
	mats["concrete"] = surface("concrete", 4.0, Color(0.92, 0.9, 0.86))
	mats["dark"] = surface("concrete", 3.0, Color(0.34, 0.33, 0.33))
	mats["paving"] = surface("paving", 3.0, Color(0.9, 0.88, 0.85))
	mats["roof"] = surface("roof", 6.0, Color(0.55, 0.53, 0.5))
	mats["glass"] = _interior_glass()
	mats["frame"] = sabak("iron", 1.6, Color(0.32, 0.32, 0.34))
	mats["metal"] = sabak("steel", 1.8, Color(0.62, 0.64, 0.66))
	mats["rust"] = sabak("iron", 2.0, Color(0.9, 0.85, 0.8))
	mats["wood"] = sabak("wood", 1.4, Color(0.75, 0.62, 0.5))
	mats["p0"] = surface("plaster", 3.5, Color(0.95, 0.86, 0.68))
	mats["p1"] = surface("plaster", 3.5, Color(0.80, 0.55, 0.42))
	mats["p2"] = surface("plaster2", 3.5, Color(0.90, 0.90, 0.86))
	mats["p3"] = surface("plaster2", 3.5, Color(0.62, 0.72, 0.70))
	mats["tiles"] = surface("tiles", 1.2, Color(0.55, 0.72, 0.70))
	mats["lit"] = _plain(Color(0.9, 0.75, 0.5), 0.5)
	mats["lit"].emission_enabled = true
	mats["lit"].emission = Color(1.0, 0.72, 0.4)
	mats["lit"].emission_energy_multiplier = 0.35
	for i in AWNINGS.size():
		mats["a%d" % i] = _plain(AWNINGS[i], 0.85)


const CHUNK := 108.0

func _st(mat: String, at: Vector3) -> SurfaceTool:
	var key := "%s|%d|%d" % [mat, floori(at.x / CHUNK + 0.5), floori(at.z / CHUNK + 0.5)]
	if not tools.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[key] = st
	return tools[key]


# a quad given bottom-left, bottom-right, top-right, top-left as seen from outside
func _quad(key: String, a: Vector3, b: Vector3, c: Vector3, d: Vector3, u0 := 0.0, u1 := 1.0, v0 := 1.0, v1 := 0.0) -> void:
	var st := _st(key, (a + c) * 0.5)
	var n := (b - a).cross(d - a).normalized()
	var pts := [a, c, b, a, d, c]
	var uvs := [Vector2(u0, v0), Vector2(u1, v1), Vector2(u1, v0), Vector2(u0, v0), Vector2(u0, v1), Vector2(u1, v1)]
	for i in 6:
		st.set_normal(n)
		st.set_uv(uvs[i])
		st.add_vertex(pts[i])


func box(key: String, c: Vector3, s: Vector3, top := true) -> void:
	var h := s * 0.5
	var p := func(x: float, y: float, z: float) -> Vector3: return c + Vector3(x * h.x, y * h.y, z * h.z)
	_quad(key, p.call(-1, -1, 1), p.call(1, -1, 1), p.call(1, 1, 1), p.call(-1, 1, 1))
	_quad(key, p.call(1, -1, -1), p.call(-1, -1, -1), p.call(-1, 1, -1), p.call(1, 1, -1))
	_quad(key, p.call(1, -1, 1), p.call(1, -1, -1), p.call(1, 1, -1), p.call(1, 1, 1))
	_quad(key, p.call(-1, -1, -1), p.call(-1, -1, 1), p.call(-1, 1, 1), p.call(-1, 1, -1))
	if top:
		_quad(key, p.call(-1, 1, 1), p.call(1, 1, 1), p.call(1, 1, -1), p.call(-1, 1, -1))


func _walls(fi: int, c: Vector3, w: float, y0: float, y1: float) -> void:
	var tw: float = FACADES[fi][1]
	var th: float = FACADES[fi][2]
	var h := w * 0.5
	var corners := [Vector3(-h, 0, h), Vector3(h, 0, h), Vector3(h, 0, -h), Vector3(-h, 0, -h)]
	var u := float(rng.randi() % 6) / 6.0
	for i in 4:
		var a: Vector3 = c + corners[i]
		var b: Vector3 = c + corners[(i + 1) % 4]
		_quad("f%d" % fi, a + Vector3(0, y0, 0), b + Vector3(0, y0, 0), b + Vector3(0, y1, 0), a + Vector3(0, y1, 0),
			u, u + w / tw, (y1 - y0) / th, 0.0)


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
		var along := func(x: float, y: float, z: float) -> Vector3: return face + t * x + Vector3(0, y, 0) + n * z
		var oriented := func(sx: float, sy: float, sz: float) -> Vector3:
			return Vector3(sx, sy, sz) if side % 2 == 0 else Vector3(sz, sy, sx)
		for k in 5:   # piers
			box("tiles" if base_key == "dark" else base_key, along.call(-h + 0.4 + k * (SIZE - 0.8) / 4.0, 1.8, -0.15), oriented.call(0.8, 3.6, 0.5), false)
		box(base_key, along.call(0.0, 3.96, -0.15), oriented.call(SIZE, 0.72, 0.5))
		box("concrete", along.call(0.0, 0.2, -0.1), oriented.call(SIZE, 0.4, 0.5))
		box("concrete", along.call(0.0, GROUND_H + 0.04, 0.12), oriented.call(SIZE + 0.5, 0.24, 0.7))
		for k in 4:
			var x := -h + 0.4 + (k + 0.5) * (SIZE - 0.8) / 4.0
			box("frame", along.call(x, 1.8, -0.2), oriented.call(0.07, 3.2, 0.1), false)
			box("frame", along.call(x, 2.6, -0.2), oriented.call(3.2, 0.07, 0.1), false)
			if rng.randf() < 0.3:
				box("lit", along.call(x, 3.3, -0.22), oriented.call(2.6, 0.16, 0.05), false)
			if rng.randf() < 0.45:
				var a: String = "a%d" % (rng.randi() % AWNINGS.size())
				var half := 1.55
				var p0: Vector3 = along.call(-half + x, 2.75, 0.95)
				var p1: Vector3 = along.call(half + x, 2.75, 0.95)
				var p2: Vector3 = along.call(half + x, 3.45, 0.05)
				var p3: Vector3 = along.call(-half + x, 3.45, 0.05)
				_quad(a, p0, p1, p2, p3)
				_quad(a, p3, p2, p1, p0)
				box(a, along.call(x, 2.64, 0.95), oriented.call(3.1, 0.22, 0.04), false)
		if rng.randf() < 0.75:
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


func building(c: Vector3, height: float) -> void:
	var fi := rng.randi() % 3
	if height > 27.0:
		fi = [3, 4, 4, 1][rng.randi() % 4]
	var base_key: String = ["brick", "concrete", "dark"][rng.randi() % 3]
	if fi == 0:
		base_key = "brick"
	_storefront(c, base_key)
	var top := GROUND_H + maxf(3.2, roundf((height - GROUND_H) / 3.2) * 3.2)
	if height <= 14.0:   # low plastered walk-ups with real window openings
		_plaster_block(c, top)
		return
	if height > 30.0:
		var mid := GROUND_H + roundf((top - GROUND_H) * 0.68 / 3.2) * 3.2
		_walls(fi, c, SIZE, GROUND_H, mid)
		_roof(c, SIZE, mid)
		_walls(fi, c, SIZE - 5.0, mid, top)
		_roof(c, SIZE - 5.0, top)
	else:
		_walls(fi, c, SIZE, GROUND_H, top)
		_roof(c, SIZE, top)
		if fi == 0:
			_fire_escape(c, top)


func _side(c: Vector3, side: int) -> Array:
	var yaw := side * PI * 0.5
	var n := Vector3(sin(yaw), 0, cos(yaw))
	return [c + n * SIZE * 0.5, n, Vector3(cos(yaw), 0, -sin(yaw))]


func _sized(side: int, sx: float, sy: float, sz: float) -> Vector3:
	return Vector3(sx, sy, sz) if side % 2 == 0 else Vector3(sz, sy, sx)


func _plaster_block(c: Vector3, top: float) -> void:
	var key: String = "p%d" % (rng.randi() % 4)
	box(key, c + Vector3(0, (GROUND_H + top) * 0.5, 0), Vector3(SIZE, top - GROUND_H, SIZE), false)
	for side in 4:
		var f := _side(c, side)
		var face: Vector3 = f[0]
		var n: Vector3 = f[1]
		var t: Vector3 = f[2]
		var y := GROUND_H + 1.75
		while y < top - 0.8:
			for k in 4:
				var p := face + t * (-6.0 + k * 4.0) + Vector3(0, y, 0)
				box("glass", p + n * 0.02, _sized(side, 1.5, 1.8, 0.04), false)
				box("frame", p + n * 0.06, _sized(side, 0.07, 1.8, 0.05), false)
				box("concrete", p + Vector3(0, 0.98, 0) + n * 0.08, _sized(side, 1.85, 0.16, 0.16), false)
				box("concrete", p - Vector3(0, 0.98, 0) + n * 0.14, _sized(side, 1.85, 0.14, 0.3))
				for e in [-0.82, 0.82]:
					box("wood", p + t * e + n * 0.07, _sized(side, 0.14, 1.8, 0.1), false)
				if rng.randf() < 0.14:
					box("metal", p - Vector3(0, 1.3, 0) + n * 0.25, _sized(side, 0.8, 0.5, 0.45))
			y += 3.2
	_roof(c, SIZE, top)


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


# street furniture along one block edge
func sidewalk(c: Vector3) -> void:
	_quad("paving", c + Vector3(-20, 0.06, 20), c + Vector3(20, 0.06, 20), c + Vector3(20, 0.06, -20), c + Vector3(-20, 0.06, -20))
	for s in [-1.0, 1.0]:
		box("concrete", c + Vector3(0, 0.07, s * 20.15), Vector3(40.6, 0.14, 0.3))
		box("concrete", c + Vector3(s * 20.15, 0.07, 0), Vector3(0.3, 0.14, 40.0))
	for i in 4:
		var yaw := i * PI * 0.5
		var out := Vector3(sin(yaw), 0, cos(yaw))
		var t := Vector3(cos(yaw), 0, -sin(yaw))
		var p := c + out * 19.4 + t * rng.randf_range(-12.0, 12.0)
		if rng.randf() < 0.5:   # hydrant
			box("a0", p + Vector3(0, 0.38, 0), Vector3(0.3, 0.64, 0.3))
			box("a0", p + Vector3(0, 0.5, 0), Vector3(0.52, 0.16, 0.18))
		else:                   # litter bin
			box("wood", p + Vector3(0, 0.56, 0), Vector3(0.62, 1.0, 0.62))
			box("frame", p + Vector3(0, 1.1, 0), Vector3(0.7, 0.1, 0.7))


func commit() -> void:
	for chunk in tools.keys():
		var st: SurfaceTool = tools[chunk]
		var key: String = String(chunk).get_slice("|", 0)
		if key.begins_with("f") and key != "frame":
			st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mats[key]
		if key == "paving" or key == "roof":
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		host.add_child(mi)
	tools.clear()
