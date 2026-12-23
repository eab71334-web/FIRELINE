class_name WeaponRig
extends Node3D
## One held weapon: PBR materials, moving parts, recoil spring and reload motion.
## Weapon space: -Z = muzzle, +Y = up, +X = right, origin = trigger-hand grip.

const DIR := "res://game/weapons/"
const NAMES := ["", "pistol", "smg", "shotgun", "rifle"]
# recoil impulse: back (m/s), rise (rad/s), roll, yaw ; spring stiffness / damping
const KICK := [{}, {"back": 1.6, "rise": 5.5, "roll": 1.2, "yaw": 0.8, "k": 260.0, "c": 21.0},
	{"back": 0.8, "rise": 1.6, "roll": 0.9, "yaw": 0.9, "k": 300.0, "c": 22.0},
	{"back": 3.2, "rise": 7.0, "roll": 1.4, "yaw": 0.7, "k": 150.0, "c": 17.0},
	{"back": 1.1, "rise": 2.0, "roll": 0.7, "yaw": 0.6, "k": 280.0, "c": 22.0}]
const RELOAD_T := [0.0, 1.5, 1.8, 2.6, 2.1]
const CASE := ["", "9mm", "9mm", "12g", "556"]

static var _mats := {}

var id := 1
var parts := {}
var rest := {}
var marks := {}
var back := 0.0
var rise := 0.0
var roll := 0.0
var yaw := 0.0
var v_back := 0.0
var v_rise := 0.0
var v_roll := 0.0
var v_yaw := 0.0
var shot_t := 9.0
var reload_p := -1.0
var empty := false


static func material(n: String) -> StandardMaterial3D:
	if _mats.has(n):
		return _mats[n]
	var m := StandardMaterial3D.new()
	var tex := ""
	var tile := 0.22
	match n:
		"steel", "steel_bright":
			tex = "steel"
			m.metallic = 0.82
			if n == "steel_bright":
				m.albedo_color = Color(2.6, 2.6, 2.7)
				m.metallic = 0.95
		"polymer", "rubber":
			tex = "polymer"
			tile = 0.09 if n == "polymer" else 0.045
			if n == "rubber":
				m.albedo_color = Color(0.7, 0.7, 0.7)
		"wood":
			tex = "wood"
			tile = 0.30
		"brass":
			m.albedo_color = Color(0.86, 0.66, 0.30)
			m.metallic = 1.0
			m.roughness = 0.28
		"copper":
			m.albedo_color = Color(0.80, 0.45, 0.28)
			m.metallic = 1.0
			m.roughness = 0.32
		"shell":
			m.albedo_color = Color(0.55, 0.03, 0.02)
			m.roughness = 0.4
		"bore":
			m.albedo_color = Color(0.008, 0.008, 0.008)
			m.roughness = 0.9
		"tritium":
			m.albedo_color = Color(0.1, 0.9, 0.3)
			m.emission_enabled = true
			m.emission = Color(0.1, 1.0, 0.3)
			m.emission_energy_multiplier = 1.6
	if tex != "":
		m.albedo_texture = load(DIR + "tex/%s_albedo.jpg" % tex)
		m.roughness_texture = load(DIR + "tex/%s_rough.jpg" % tex)
		m.roughness = 1.0
		m.normal_enabled = true
		m.normal_texture = load(DIR + "tex/%s_normal.jpg" % tex)
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE / tile
	_mats[n] = m
	return m


static func dress(root: Node) -> void:
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(i)
			if src != null:
				mi.set_surface_override_material(i, material(src.resource_name))
	for c in root.get_children():
		dress(c)


static func ammo(kind: String) -> Node3D:
	var n := (load("res://game/ammo/%s.glb" % kind) as PackedScene).instantiate() as Node3D
	dress(n)
	return n


static func make(w: int) -> WeaponRig:
	var r := WeaponRig.new()
	r.id = w
	var inst := (load(DIR + NAMES[w] + ".glb") as PackedScene).instantiate() as Node3D
	r.add_child(inst)
	dress(inst)
	for c in inst.get_children():
		var n := String(c.name)
		if c is MeshInstance3D:
			r.parts[n] = c
			r.rest[n] = (c as Node3D).position
		else:
			r.marks[n] = (c as Node3D).position
	return r


func mark(n: String) -> Vector3:
	return marks.get(n, Vector3.ZERO)


func fire(last_round: bool) -> void:
	var k: Dictionary = KICK[id]
	v_back += float(k["back"]) * randf_range(0.9, 1.1)
	v_rise += float(k["rise"]) * randf_range(0.85, 1.15)
	v_roll += float(k["roll"]) * randf_range(-1.0, 1.0)
	v_yaw += float(k["yaw"]) * randf_range(-1.0, 1.0)
	shot_t = 0.0
	empty = last_round


func _offset(n: String, v: Vector3) -> void:
	if parts.has(n):
		(parts[n] as Node3D).position = (rest[n] as Vector3) + v


func _process(delta: float) -> void:
	step(delta)


func step(delta: float) -> void:
	var k: Dictionary = KICK[id]
	var dt := minf(delta, 0.05) / 3.0
	for i in 3:
		v_back += (-float(k["k"]) * back - float(k["c"]) * v_back) * dt
		v_rise += (-float(k["k"]) * rise - float(k["c"]) * v_rise) * dt
		v_roll += (-float(k["k"]) * roll - float(k["c"]) * v_roll) * dt
		v_yaw += (-float(k["k"]) * yaw - float(k["c"]) * v_yaw) * dt
		back += v_back * dt
		rise += v_rise * dt
		roll += v_roll * dt
		yaw += v_yaw * dt
	shot_t += delta
	var cyc := _pulse(shot_t, 0.0, 0.085)
	match id:
		1:
			var s := cyc * 0.034
			if empty and shot_t > 0.04:
				s = 0.028
			var rack := 0.0 if reload_p < 0.0 else _pulse(reload_p, 0.80, 0.93) * 0.034
			_offset("slide", Vector3(0, 0, maxf(s, rack)))
			if parts.has("hammer"):
				(parts["hammer"] as Node3D).rotation.x = -0.7 * cyc
		2, 4:
			var rk := 0.0 if reload_p < 0.0 else _pulse(reload_p, 0.80, 0.94)
			_offset("bolt", Vector3(0, 0, maxf(cyc * 0.045, rk * 0.055)))
		3:
			_offset("pump", Vector3(0, 0, pump_pos()))
	if parts.has("trigger"):
		(parts["trigger"] as Node3D).rotation.x = -0.35 * _pulse(shot_t, -0.01, 0.16)
	# magazine drops out, then a fresh one comes up with the support hand
	if parts.has("mag"):
		var mg := parts["mag"] as Node3D
		mg.visible = true
		var off := Vector3.ZERO
		if reload_p >= 0.0:
			off = mag_offset()
			mg.visible = not (reload_p > 0.34 and reload_p < 0.44)
		_offset("mag", off)


static func _pulse(t: float, a: float, b: float) -> float:
	if t <= a or t >= b:
		return 0.0
	return sin((t - a) / (b - a) * PI)


func pump_pos() -> float:
	# rack back and forward after the recoil has settled
	return _pulse(shot_t, 0.22, 0.62) * 0.085


func mag_offset() -> Vector3:
	var down := smoothstep(0.18, 0.34, reload_p) - smoothstep(0.44, 0.68, reload_p)
	return Vector3(-0.05, -0.30, 0.06) * down


## Support hand during a reload, in weapon space. Returns [position, weight of the reload pose].
func reload_hand() -> Array:
	var p := reload_p
	var w := smoothstep(0.02, 0.18, p) * (1.0 - smoothstep(0.90, 1.0, p))
	if id == 3:
		# shells are pushed into the loading port one by one
		var c := fposmod((p - 0.1) / 0.8 * 4.0, 1.0)
		var up := smoothstep(0.0, 0.55, c) * (1.0 - smoothstep(0.75, 1.0, c))
		var belt := Vector3(-0.10, -0.27, 0.05)
		return [belt.lerp(mark("magwell") + Vector3(0, -0.035, 0.02), up), w]
	var at := mark("magwell") + mag_offset()
	var rack := smoothstep(0.70, 0.80, p)
	var handle := {1: Vector3(0.0, 0.07, 0.02), 2: Vector3(-0.04, 0.10, -0.26), 4: Vector3(-0.015, 0.095, 0.085)}
	var h: Vector3 = handle[id]
	if id != 1:
		h.z += _pulse(p, 0.80, 0.94) * 0.055
	else:
		h.z += _pulse(p, 0.80, 0.93) * 0.034
	return [at.lerp(h, rack), w]
