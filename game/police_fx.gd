extends RefCounted
## How a police car arrives and deploys: drift stop, swinging front doors,
## officers stepping out behind them, roof lights and headlights.

var m: Node3D
var _bb := AABB()

const DOOR_OPEN := 1.15


func setup(main: Node3D) -> void:
	m = main


func _bounds(c: Node3D, holder: Node3D) -> AABB:
	if _bb.size == Vector3.ZERO:
		var acc: Array = []
		var vis: Node3D = holder.get_parent()
		m._collect_aabb(vis, Transform3D.IDENTITY, acc)
		_bb = acc[0] if not acc.is_empty() else AABB(Vector3(-1.0, 0.0, -2.6), Vector3(2.0, 1.5, 5.2))
	return _bb


func _glow(col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col * 0.6
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 0.2
	return mat


func dress(c, holder: Node3D) -> void:
	var bb := _bounds(c, holder)
	# doors, built the same way as the ones on the player's car
	var keep: AABB = m.car_bb
	m.car_bb = bb
	for di in 2:
		var d: Node3D = m._make_door(di == 0, Color(0.045, 0.05, 0.06))
		var panel := MeshInstance3D.new()
		panel.mesh = m._boxm(Vector3(0.09, bb.size.y * 0.26, m._door_len() * 0.86))
		panel.material_override = m._mat(Color(0.82, 0.83, 0.85))
		panel.position = Vector3((-0.005 if di == 0 else 0.005), bb.position.y + bb.size.y * 0.38, m._door_len() * 0.5)
		d.add_child(panel)
		c.add_child(d)
		c.doors.append(d)
	c.hinge_z = m._door_hinge_z()
	m.car_bb = keep
	# light bar
	var top := bb.position.y + bb.size.y
	var mats: Array = []
	for i in 2:
		var sx := -0.34 if i == 0 else 0.34
		var col := Color(1.0, 0.08, 0.06) if i == 0 else Color(0.1, 0.25, 1.0)
		var mi := MeshInstance3D.new()
		mi.mesh = m._boxm(Vector3(0.52, 0.11, 0.26))
		var mat := _glow(col)
		mi.material_override = mat
		mi.position = Vector3(sx, top + 0.03, 0.15)
		c.add_child(mi)
		mats.append(mat)
		var l := OmniLight3D.new()
		l.light_color = col
		l.omni_range = 13.0
		l.omni_attenuation = 1.3
		l.light_energy = 0.0
		l.position = Vector3(sx * 1.6, top + 0.45, 0.15)
		c.add_child(l)
		c.flash.append(l)
	if c.mat_a == null:
		c.mat_a = mats[0]
		c.mat_b = mats[1]
	var head := SpotLight3D.new()
	head.light_color = Color(1.0, 0.94, 0.82)
	head.light_energy = 6.0
	head.spot_range = 26.0
	head.spot_angle = 36.0
	head.position = Vector3(0, 0.75, bb.position.z - 0.1)
	head.rotation.x = -0.08
	c.add_child(head)
	for sx2 in [-0.68, 0.68]:
		var lamp := MeshInstance3D.new()
		lamp.mesh = m._boxm(Vector3(0.3, 0.1, 0.05))
		var hm := _glow(Color(1.0, 0.95, 0.85))
		hm.emission_energy_multiplier = 3.0
		lamp.material_override = hm
		lamp.position = Vector3(sx2, bb.position.y + bb.size.y * 0.46, bb.position.z + 0.04)
		c.add_child(lamp)


## Starts the sliding stop: the car swings sideways while it keeps its momentum.
func begin_park(c) -> void:
	c.park_t = 0.0
	c.park_dir = -c.global_transform.basis.z
	c.park_from = c.rotation.y
	c.park_to = c.rotation.y + (1.2 if randf() < 0.5 else -1.2)
	c.park_v = clampf(absf(c.speed), 9.0, 15.0)
	m._sfx3d("skid", c.position, 0.0, randf_range(0.9, 1.1), 120.0)


## Returns true while the car is still sliding.
func park_step(c, delta: float) -> bool:
	if c.park_t < 0.0 or c.park_t >= 1.0:
		return false
	c.park_t = minf(c.park_t + delta / 0.85, 1.0)
	var k := 1.0 - pow(1.0 - c.park_t, 2.0)
	c.rotation.y = lerp_angle(c.park_from, c.park_to, k)
	var v: float = c.park_v * (1.0 - c.park_t)
	c.velocity = Vector3(c.park_dir.x * v, -1.0, c.park_dir.z * v)
	c.move_and_slide()
	c.speed = 0.0
	c.smoke_t -= delta
	if c.smoke_t <= 0.0 and v > 2.0:
		c.smoke_t = 0.07
		var side := 1.0 if int(m.time * 14.0) % 2 == 0 else -1.0
		m._big_smoke(c.global_transform * Vector3(side * 0.9, 0.25, 1.7), 1.2, 0.35)
	return true


func update(c, delta: float, chasing: bool) -> void:
	# roof lights: two quick flashes per side
	var ph := fmod(m.time * 2.6, 1.0)
	var on_a := chasing and ph < 0.5 and fmod(ph, 0.2) < 0.12
	var on_b := chasing and ph >= 0.5 and fmod(ph - 0.5, 0.2) < 0.12
	if c.flash.size() == 2:
		c.flash[0].light_energy = 3.5 if on_a else 0.0
		c.flash[1].light_energy = 3.5 if on_b else 0.0
	var want := DOOR_OPEN if (c.crew == 0 and not c.outs.is_empty()) else 0.0
	if not is_equal_approx(c.door_a, want):
		if c.door_a == 0.0:
			m._sfx3d("door_open", c.position, 0.0, 1.0, 50.0)
		c.door_a = move_toward(c.door_a, want, 4.5 * delta)
		if c.door_a == 0.0:
			m._sfx3d("door_close", c.position, 0.0, 1.0, 50.0)
		for di in c.doors.size():
			var d: Node3D = c.doors[di]
			d.visible = c.door_a > 0.02
			d.rotation.y = (-1.0 if di == 0 else 1.0) * c.door_a


## The spot an officer holds behind his open door.
func cover_point(c, side: float) -> Vector3:
	return c.global_transform * Vector3(side * 1.55, 0.2, c.hinge_z + 1.0)
