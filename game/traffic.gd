extends Node
# traffic.gd - living traffic: AI cars that drive the road grid, obey traffic lights,
# queue behind each other, brake for you and for pedestrians, and can be rammed / shot / blown up.

const BLOCK := 54.0
const GRID := 3
const LANE := 3.4          # lane centre offset from the road centre line
const STOP_DIST := 12.8    # car centre distance before a junction centre when waiting at a red light
const CYCLE := 22.0
const DIRS := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
const COLORS := [
	Color(0.75, 0.75, 0.78), Color(0.1, 0.1, 0.12), Color(0.55, 0.08, 0.1), Color(0.1, 0.25, 0.55),
	Color(0.85, 0.85, 0.85), Color(0.2, 0.4, 0.25), Color(0.9, 0.75, 0.15), Color(0.45, 0.3, 0.2),
	Color(0.3, 0.32, 0.36),
]


class TCar extends CharacterBody3D:
	var speed := 0.0
	var vmax := 13.0
	var node := Vector2i.ZERO    # junction we are driving towards
	var din := Vector2i(1, 0)    # direction of travel
	var dout := Vector2i(1, 0)   # direction we leave that junction in
	var stage := 0               # 0 = heading for the junction entry point, 1 = crossing the junction
	var hp := 90.0
	var dead := false
	var wreck_t := 0.0
	var smoke_t := 0.0
	var panic := 0.0
	var stuck_t := 0.0
	var block_t := 0.0
	var honk_cd := 0.0
	var hit_cd := 0.0
	var by_player := false
	var shove := Vector3.ZERO
	var wheels: Array[Node3D] = []
	var vis: Node3D


var g
var cars: Array[TCar] = []
var clock := 0.0
var spawn_cd := 1.0
var rng := RandomNumberGenerator.new()
var sig_mats: Array = []
var sig_last := [-1, -1]
var burnt: StandardMaterial3D


func _ready() -> void:
	rng.randomize()
	burnt = g._mat(Color(0.04, 0.035, 0.03))
	burnt.roughness = 1.0
	g.sfx["horn"] = _make_horn()
	_build_signals()


# ---------------------------------------------------------------- traffic lights

func _signal(axis: int) -> int:
	# axis 0 = travelling along x, axis 1 = travelling along z. 0 red, 1 yellow, 2 green
	var t := fmod(clock, CYCLE)
	if axis == 1:
		if t < 8.0:
			return 2
		if t < 10.0:
			return 1
		return 0
	if t >= 11.0 and t < 19.0:
		return 2
	if t >= 19.0 and t < 21.0:
		return 1
	return 0


func _multi(mesh: Mesh, xfs: Array, mat: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xfs.size()
	for i in xfs.size():
		mm.set_instance_transform(i, xfs[i])
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(mi)


func _build_signals() -> void:
	var pole_mesh := BoxMesh.new()
	pole_mesh.size = Vector3(0.22, 5.0, 0.22)
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.62, 0.9, 0.62)
	var lamp_x := BoxMesh.new()
	lamp_x.size = Vector3(0.08, 0.55, 0.42)
	var lamp_z := BoxMesh.new()
	lamp_z.size = Vector3(0.42, 0.55, 0.08)
	var poles: Array = []
	var heads: Array = []
	var lx: Array = []
	var lz: Array = []
	for ix in range(-GRID, GRID + 1):
		for iz in range(-GRID, GRID + 1):
			for sx in [-1.0, 1.0]:
				for sz in [-1.0, 1.0]:
					var px: float = float(ix) * BLOCK + float(sx) * 8.8
					var pz: float = float(iz) * BLOCK + float(sz) * 8.8
					poles.append(Transform3D(Basis.IDENTITY, Vector3(px, 2.5, pz)))
					heads.append(Transform3D(Basis.IDENTITY, Vector3(px, 5.2, pz)))
					lx.append(Transform3D(Basis.IDENTITY, Vector3(px + float(sx) * 0.34, 5.2, pz)))
					lz.append(Transform3D(Basis.IDENTITY, Vector3(px, 5.2, pz + float(sz) * 0.34)))
	var dark: StandardMaterial3D = g._mat(Color(0.1, 0.1, 0.12))
	_multi(pole_mesh, poles, dark)
	_multi(head_mesh, heads, dark)
	for a in 2:
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.12, 0.1)
		sig_mats.append(m)
	_multi(lamp_x, lx, sig_mats[0])
	_multi(lamp_z, lz, sig_mats[1])


func _update_signals() -> void:
	var cols := [Color(1.0, 0.12, 0.1), Color(1.0, 0.8, 0.1), Color(0.15, 1.0, 0.3)]
	for a in 2:
		var s := _signal(a)
		if s != sig_last[a]:
			sig_last[a] = s
			var m: StandardMaterial3D = sig_mats[a]
			m.albedo_color = cols[s]


# ---------------------------------------------------------------- geometry helpers

func _right(d: Vector2i) -> Vector2:
	return Vector2(-float(d.y), float(d.x))


func _wp(n: Vector2i) -> Vector2:
	return Vector2(float(n.x) * BLOCK, float(n.y) * BLOCK)


func _entry(c: TCar) -> Vector2:
	return _wp(c.node) + _right(c.din) * LANE - Vector2(c.din) * 7.5


func _exit_pt(c: TCar) -> Vector2:
	return _wp(c.node) + _right(c.dout) * LANE + Vector2(c.dout) * 7.5


func _pick_out(c: TCar) -> void:
	var back := -c.din
	var opts: Array[Vector2i] = []
	for d in DIRS:
		if d == back:
			continue
		var n: Vector2i = c.node + d
		if absi(n.x) > GRID or absi(n.y) > GRID:
			continue
		opts.append(d)
	if opts.is_empty():
		c.dout = back
		return
	if opts.has(c.din) and rng.randf() < 0.55:
		c.dout = c.din
	else:
		c.dout = opts[rng.randi() % opts.size()]


# ---------------------------------------------------------------- spawning

func _make_car(color: Color) -> TCar:
	var c := TCar.new()
	c.set_meta("tcar", true)
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.4, 1.6, 5.0)
	col.shape = bx
	col.position.y = 0.9
	c.add_child(col)
	var vis := Node3D.new()
	c.add_child(vis)
	c.vis = vis
	g._build_car_procedural(vis, color, false, c.wheels)
	c.vmax = rng.randf_range(10.5, 15.5)
	return c


func _spawn_one() -> void:
	var pp: Vector3 = g.car.position if g.in_car else g.player.position
	var pp2 := Vector2(pp.x, pp.z)
	for tries in 14:
		var start := Vector2i(rng.randi_range(-GRID, GRID), rng.randi_range(-GRID, GRID))
		var d: Vector2i = DIRS[rng.randi() % 4]
		var nxt := start + d
		if absi(nxt.x) > GRID or absi(nxt.y) > GRID:
			continue
		var along := rng.randf_range(8.0, 36.0)
		var w := _wp(start) + Vector2(d) * along + _right(d) * LANE
		if w.distance_to(pp2) < 55.0:
			continue
		var free := true
		for o in cars:
			if is_instance_valid(o) and Vector2(o.position.x, o.position.z).distance_to(w) < 11.0:
				free = false
				break
		if not free:
			continue
		var c := _make_car(COLORS[rng.randi() % COLORS.size()])
		c.node = nxt
		c.din = d
		c.stage = 0
		_pick_out(c)
		g.add_child(c)
		c.position = Vector3(w.x, 0.1, w.y)
		c.rotation.y = atan2(-float(d.x), -float(d.y))
		c.speed = c.vmax * 0.6
		cars.append(c)
		return


func _clear_all() -> void:
	for c in cars:
		if is_instance_valid(c):
			c.queue_free()
	cars.clear()


# ---------------------------------------------------------------- per frame

func _physics_process(delta: float) -> void:
	if g == null:
		return
	clock += delta
	_update_signals()
	if g.net_client:
		if not cars.is_empty():
			_clear_all()
		return
	var target: int = [5, 10, 16][clampi(int(g.gset["pop"]), 0, 2)]
	var alive := 0
	for c in cars:
		if is_instance_valid(c) and not c.dead:
			alive += 1
	spawn_cd -= delta
	if alive < target and spawn_cd <= 0.0:
		spawn_cd = 0.5
		_spawn_one()
	var pp: Vector3 = g.car.position if g.in_car else g.player.position
	for i in range(cars.size() - 1, -1, -1):
		var c: TCar = cars[i]
		if not is_instance_valid(c):
			cars.remove_at(i)
			continue
		c.hit_cd = maxf(c.hit_cd - delta, 0.0)
		if c.dead:
			if _update_wreck(c, delta):
				cars.remove_at(i)
			continue
		_drive(c, delta)
		if is_instance_valid(c) and not c.dead:
			_contact(c)
		if absf(c.position.x) > 300.0 or absf(c.position.z) > 300.0 or c.position.y < -20.0:
			c.queue_free()
			cars.remove_at(i)
			continue
		if c.stuck_t > 10.0 and Vector2(c.position.x, c.position.z).distance_to(Vector2(pp.x, pp.z)) > 45.0:
			c.queue_free()
			cars.remove_at(i)


func _gap_speed(rel: Vector2, f: Vector2, r: Vector2, look: float, half: float, clear: float) -> float:
	var ahead := rel.dot(f)
	if ahead < 0.5 or ahead > look:
		return 99.0
	if absf(rel.dot(r)) > half:
		return 99.0
	var gap := ahead - clear
	if gap < 0.8:
		return 0.0
	return sqrt(2.0 * 7.0 * (gap - 0.8))


func _obstacle(c: TCar, pos2: Vector2) -> float:
	var f := Vector2(-sin(c.rotation.y), -cos(c.rotation.y))
	var r := Vector2(-f.y, f.x)
	var look := 8.0 + absf(c.speed) * 1.3
	var best := 99.0
	c.by_player = false
	for o in cars:
		if o == c or not is_instance_valid(o):
			continue
		var rel := Vector2(o.position.x, o.position.z) - pos2
		best = minf(best, _gap_speed(rel, f, r, look, 2.6, 5.6))
	var cp: Vector3 = g.car.position
	var v := _gap_speed(Vector2(cp.x, cp.z) - pos2, f, r, look, 2.7, 5.6)
	if v < best:
		best = v
		c.by_player = true
	if not g.in_car:
		var pl: Vector3 = g.player.position
		var v2 := _gap_speed(Vector2(pl.x, pl.z) - pos2, f, r, look, 1.9, 2.6)
		if v2 < best:
			best = v2
			c.by_player = true
	for p in g.peds:
		if p.dead:
			continue
		var pd: Vector3 = p.position
		best = minf(best, _gap_speed(Vector2(pd.x, pd.z) - pos2, f, r, look, 1.9, 2.6))
	return best


func _drive(c: TCar, delta: float) -> void:
	c.honk_cd = maxf(c.honk_cd - delta, 0.0)
	c.panic = maxf(c.panic - delta, 0.0)
	var pos2 := Vector2(c.position.x, c.position.z)
	var target := _entry(c) if c.stage == 0 else _exit_pt(c)
	if pos2.distance_to(target) < 4.0:
		if c.stage == 0:
			c.stage = 1
		else:
			c.node += c.dout
			c.din = c.dout
			c.stage = 0
			_pick_out(c)
		target = _entry(c) if c.stage == 0 else _exit_pt(c)

	var tgt := c.vmax
	if c.panic > 0.0:
		tgt = c.vmax * 1.35
	var turning := c.dout != c.din
	if c.stage == 0:
		var dn := (_wp(c.node) - pos2).dot(Vector2(c.din))
		if c.panic <= 0.0 and dn > STOP_DIST - 1.5 and dn < 55.0:
			var st := _signal(0 if c.din.x != 0 else 1)
			var must_stop := st == 0 or (st == 1 and dn > 15.0)
			if must_stop:
				var room := dn - STOP_DIST
				if room > 0.3:
					tgt = minf(tgt, sqrt(2.0 * 6.0 * room) + 0.5)
				else:
					tgt = 0.0
		if turning and dn < 30.0:
			tgt = minf(tgt, 8.5)
	elif turning:
		tgt = minf(tgt, 8.0)

	var to := target - pos2
	var desired := atan2(-to.x, -to.y)
	var diff := wrapf(desired - c.rotation.y, -PI, PI)
	var rate := clampf(absf(c.speed) * 0.2 + 0.5, 0.5, 1.7)
	c.rotation.y += clampf(diff * 3.0, -rate, rate) * delta
	if absf(diff) > 0.6:
		tgt = minf(tgt, 7.0)

	tgt = minf(tgt, _obstacle(c, pos2))

	if c.by_player and c.speed < 0.6 and tgt < 0.5:
		c.block_t += delta
		if c.block_t > 2.5 and c.honk_cd <= 0.0:
			c.honk_cd = rng.randf_range(3.0, 5.0)
			g._sfx3d("horn", c.position + Vector3(0, 1.0, 0), 0.0, rng.randf_range(0.85, 1.15), 90.0)
	else:
		c.block_t = 0.0

	c.speed = move_toward(c.speed, tgt, (8.0 if tgt > c.speed else 16.0) * delta)
	var fw: Vector3 = -c.global_transform.basis.z
	c.velocity.x = fw.x * c.speed + c.shove.x
	c.velocity.z = fw.z * c.speed + c.shove.z
	c.shove = c.shove.move_toward(Vector3.ZERO, 14.0 * delta)
	if c.is_on_floor():
		c.velocity.y = -1.0
	else:
		c.velocity.y -= 25.0 * delta
	c.move_and_slide()
	var actual := c.velocity.dot(fw)
	if tgt > 3.0 and absf(actual) < 0.5:
		c.stuck_t += delta
	else:
		c.stuck_t = 0.0
	c.speed = actual

	var steer := clampf(diff, -0.5, 0.5)
	for i in c.wheels.size():
		var w := c.wheels[i]
		w.rotation.x = fmod(w.rotation.x - c.speed * delta / 0.475, TAU)
		if i < 2:
			w.rotation.y = -steer


# ---------------------------------------------------------------- collisions / damage

func _contact(c: TCar) -> void:
	if c.hit_cd > 0.0 or g.car_wreck_t > 0.0:
		return
	var local: Vector3 = c.global_transform.affine_inverse() * g.car.global_position
	if absf(local.x) > 2.9 or absf(local.z) > 5.6:
		return
	var rv: Vector3 = g.car.velocity - c.velocity
	var rs := Vector2(rv.x, rv.z).length()
	if rs < 5.0:
		return
	c.hit_cd = 0.7
	var away: Vector3 = c.position - g.car.position
	away.y = 0.0
	away = away.normalized()
	c.shove = away * minf(rs * 0.6, 10.0)
	c.speed *= 0.5
	c.panic = 8.0
	c.hp -= rs * 2.4
	g._car_damage(rs * 0.25)
	var mid: Vector3 = (c.position + g.car.position) * 0.5 + Vector3(0, 0.9, 0)
	g._spark_burst(mid)
	g._sfx3d("crash", mid, 0.0, rng.randf_range(0.9, 1.2), 140.0)
	if rs > 12.0:
		g._alarm(mid, 35.0)
	if c.hp <= 0.0:
		_destroy(c, true)


func hit(c: TCar, dmg: float) -> void:
	if c.dead:
		return
	c.hp -= dmg * 0.6
	c.panic = 10.0
	if c.hp <= 0.0:
		_destroy(c, true)


func blast(pos: Vector3, radius: float, dmg: float) -> void:
	var rr := radius * 1.2
	for c in cars.duplicate():
		if not is_instance_valid(c) or c.dead:
			continue
		var d: float = c.position.distance_to(pos)
		if d > rr:
			continue
		c.panic = 10.0
		var away: Vector3 = c.position - pos
		away.y = 0.0
		c.shove = away.normalized() * 8.0
		c.hp -= dmg * 3.0 * (1.0 - d / rr)
		if c.hp <= 0.0:
			_destroy(c, false)


func _burn(n: Node) -> void:
	if n is MeshInstance3D:
		(n as MeshInstance3D).material_override = burnt
	for ch in n.get_children():
		_burn(ch)


func _destroy(c: TCar, by_player: bool) -> void:
	if c.dead:
		return
	c.dead = true
	c.wreck_t = 14.0
	c.speed = 0.0
	c.shove = Vector3.ZERO
	c.velocity = Vector3.ZERO
	_burn(c.vis)
	g._explode(c.position + Vector3(0, 0.8, 0), 7.0, 40.0)
	if by_player:
		g._add_wanted(1)


func _update_wreck(c: TCar, delta: float) -> bool:
	c.wreck_t -= delta
	c.smoke_t -= delta
	if c.smoke_t <= 0.0:
		c.smoke_t = 0.5
		g._big_smoke(c.position + Vector3(0, 1.2, 0), 1.8, 0.55)
		if c.wreck_t > 8.0:
			g._flame(c.position + Vector3(rng.randf_range(-0.8, 0.8), 0.9, rng.randf_range(-1.5, 1.5)), 1.4)
	if c.wreck_t <= 0.0:
		c.queue_free()
		return true
	return false


# ---------------------------------------------------------------- horn

func _make_horn() -> AudioStreamWAV:
	var rate := 11025
	var n := int(float(rate) * 0.45)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / float(rate)
		var env := minf(t * 40.0, 1.0) * minf((0.45 - t) * 30.0, 1.0)
		var v := signf(sin(TAU * 420.0 * t)) * 0.35 + signf(sin(TAU * 525.0 * t)) * 0.3
		s[i] = v * env * 0.6
	return g._wav(s, rate, false)
