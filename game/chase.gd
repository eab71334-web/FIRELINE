extends Node
# chase.gd - police pursuit extras: roadblocks, ramming, police helicopter with searchlight.
# Works on top of the cop code in main.gd; everything vanishes when the wanted level drops.

const BLOCK := 54.0


class PHeli extends CharacterBody3D:
	var hp := 450.0
	var rotor: Node3D
	var tail: Node3D
	var spot: SpotLight3D
	var beam: Node3D
	var beam_mesh: MeshInstance3D
	var snd: AudioStreamPlayer3D
	var mat_a: StandardMaterial3D
	var mat_b: StandardMaterial3D
	var ang := 0.0
	var fire_cd := 1.0
	var sight_t := 0.0
	var leaving := false
	var leave_t := 0.0
	var seen := false
	var dying := false
	var vy := 0.0
	var fx_t := 0.0
	var last_known := Vector3.ZERO
	var unseen_t := 0.0


var g
var rng := RandomNumberGenerator.new()
var heli: PHeli = null
var heli_cd := 5.0
var low_t := 0.0
var heli_seen := false
var blocks: Array = []
var block_cd := 8.0
var ram_cd := {}


func _ready() -> void:
	rng.randomize()


func _physics_process(delta: float) -> void:
	if g == null or g.menu_active or g.net_client:
		return
	var stars: int = g.stars
	_update_ram(delta, stars)
	_update_heli(delta, stars)
	_update_blocks(delta, stars)


# ---------------------------------------------------------------- ramming

func _update_ram(delta: float, stars: int) -> void:
	if ram_cd.size() > 40:
		ram_cd.clear()
	if stars <= 0 or g.dead or not g.in_car:
		return
	for c in g.cops:
		if not is_instance_valid(c) or c.dead or c.crew <= 0:
			continue
		var id: int = c.get_instance_id()
		var cd: float = float(ram_cd.get(id, 0.0)) - delta
		ram_cd[id] = cd
		if cd > 0.0:
			continue
		var local: Vector3 = c.global_transform.affine_inverse() * g.car.global_position
		if absf(local.x) > 3.0 or absf(local.z) > 5.6:
			continue
		var rv: Vector3 = c.velocity - g.car.velocity
		var rs := Vector2(rv.x, rv.z).length()
		if rs < 6.0:
			continue
		ram_cd[id] = 1.0
		var away: Vector3 = g.car.position - c.position
		away.y = 0.0
		away = away.normalized()
		g.car.position += away * 0.6
		g.car_speed *= 0.85
		c.speed *= 0.6
		g._car_damage(rs * 0.6)
		g._hurt_player(minf(rs * 0.2, 8.0))
		g.cam_shake = maxf(g.cam_shake, 0.5)
		var mid: Vector3 = (c.position + g.car.position) * 0.5 + Vector3(0, 0.9, 0)
		g._spark_burst(mid)
		g._sfx3d("crash", mid, 0.0, rng.randf_range(0.9, 1.2), 140.0)


# ---------------------------------------------------------------- roadblocks

func _clear_block(b: Dictionary) -> void:
	for c in b["cars"]:
		if is_instance_valid(c):
			c.queue_free()
	for o in b["officers"]:
		if is_instance_valid(o):
			o.queue_free()


func _update_blocks(delta: float, stars: int) -> void:
	block_cd -= delta
	var tgt3: Vector3 = g.car.position if g.in_car else g.player.position
	var tp := Vector2(tgt3.x, tgt3.z)
	var hostile: bool = stars > 0 and not g.dead
	for i in range(blocks.size() - 1, -1, -1):
		var b: Dictionary = blocks[i]
		if stars < 3:
			b["idle"] = float(b["idle"]) + delta
		else:
			b["idle"] = 0.0
		var center: Vector2 = b["pos"]
		if float(b["idle"]) > 5.0 or center.distance_to(tp) > 200.0:
			_clear_block(b)
			blocks.remove_at(i)
			continue
		var on: bool = int(g.time * 6.0) % 2 == 0
		for c in b["cars"]:
			if not is_instance_valid(c):
				continue
			if c.mat_a != null and c.mat_b != null:
				c.mat_a.emission_energy_multiplier = 4.0 if on else 0.2
				c.mat_b.emission_energy_multiplier = 0.2 if on else 4.0
			if stars > 0 and c.siren != null and c.siren.stream != null and not c.siren.playing:
				c.siren.play()
			elif stars == 0 and c.siren != null and c.siren.playing:
				c.siren.stop()
		for o in b["officers"]:
			if not is_instance_valid(o):
				continue
			if o.dead:
				o.dead_t += delta
				o.rotation.x = lerpf(o.rotation.x, -PI * 0.5, 1.0 - exp(-8.0 * delta))
				if o.dead_t > 6.0:
					o.queue_free()
				continue
			o.fire_t = maxf(o.fire_t - delta, 0.0)
			var op := Vector2(o.position.x, o.position.z)
			var d := op.distance_to(tp)
			o.aiming = hostile and d < 55.0
			o.moving = false
			o.shoot_cd -= delta
			if o.aiming:
				o.rotation.y = lerp_angle(o.rotation.y, atan2(-(tp.x - op.x), -(tp.y - op.y)), 1.0 - exp(-10.0 * delta))
				if o.shoot_cd <= 0.0:
					o.shoot_cd = rng.randf_range(0.7, 1.2)
					g._officer_shoot(o, tgt3)
			g._animate_officer(o, delta, 0.0)

	if stars >= 3 and block_cd <= 0.0 and blocks.size() < 2 and g.in_car and not g.dead:
		var v: Vector3 = g.car.velocity
		var hd := Vector2(v.x, v.z)
		block_cd = 4.0
		if hd.length() > 8.0:
			if _spawn_block(tp, hd.normalized()):
				block_cd = 16.0


func _spawn_block(tp: Vector2, hd: Vector2) -> bool:
	for dist in [95.0, 80.0, 110.0, 70.0, 125.0]:
		var cand: Vector2 = g._snap_to_road(tp + hd * dist)
		var rx := roundf(cand.x / BLOCK) * BLOCK
		var rz := roundf(cand.y / BLOCK) * BLOCK
		var along_z := absf(cand.x - rx) < absf(cand.y - rz)
		var axis := Vector2(0.0, 1.0) if along_z else Vector2(1.0, 0.0)
		if absf(hd.dot(axis)) < 0.6:
			continue
		var a := cand.y if along_z else cand.x
		var a0 := floorf(a / BLOCK) * BLOCK
		a = clampf(a0 + clampf(a - a0, 17.0, 37.0), -150.0, 150.0)
		var center := Vector2(rx, a) if along_z else Vector2(a, rz)
		var dd := center.distance_to(tp)
		if dd < 55.0 or dd > 150.0 or (center - tp).dot(hd) < 40.0:
			continue
		var clash := false
		for ob in blocks:
			var bc: Vector2 = ob["pos"]
			if bc.distance_to(center) < 60.0:
				clash = true
		if clash:
			continue
		_make_block(center, axis, hd)
		return true
	return false


func _make_block(center: Vector2, axis: Vector2, hd: Vector2) -> void:
	var lat := Vector2(axis.y, axis.x)
	var fwd := axis * (1.0 if hd.dot(axis) >= 0.0 else -1.0)
	var cars: Array = []
	var offs: Array = []
	for k in 2:
		var side := -1.0 if k == 0 else 1.0
		var c = g._make_cop()
		g.add_child(c)
		var p := center + lat * side * 3.3 + fwd * (1.0 if k == 0 else -0.6)
		c.position = Vector3(p.x, 0.1, p.y)
		c.rotation.y = atan2(-lat.x, -lat.y) + side * 0.22
		c.crew = 0
		if c.siren != null and c.siren.stream != null:
			c.siren.play()
		cars.append(c)
	for k in 2:
		var side2 := -1.0 if k == 0 else 1.0
		var o = g._make_officer()
		g.add_child(o)
		var p2 := center + fwd * 4.6 + lat * side2 * 2.2
		o.position = Vector3(p2.x, 0.2, p2.y)
		o.shoot_cd = rng.randf_range(0.5, 1.3)
		offs.append(o)
	blocks.append({"pos": center, "cars": cars, "officers": offs, "idle": 0.0})
	g._toast("ROADBLOCK AHEAD!", 2.5)
	g._sfx3d("radio", Vector3(center.x, 1.0, center.y), 0.0, 1.0, 200.0)


# ---------------------------------------------------------------- helicopter

func _build_heli() -> PHeli:
	var h := PHeli.new()
	h.set_meta("pheli", true)
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.8, 2.6, 6.2)
	col.shape = bx
	col.position = Vector3(0, 1.6, 0.8)
	h.add_child(col)
	var vis := Node3D.new()
	h.add_child(vis)

	var paint: StandardMaterial3D = g._mat(Color(0.07, 0.1, 0.22))
	paint.metallic = 0.5
	paint.roughness = 0.35
	var glass: StandardMaterial3D = g._mat(Color(0.55, 0.78, 0.95, 0.55))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.6
	glass.roughness = 0.1
	var dark: StandardMaterial3D = g._mat(Color(0.05, 0.05, 0.06))
	var white: StandardMaterial3D = g._mat(Color(0.92, 0.92, 0.95))

	var body: MeshInstance3D = g._part(vis, g._spherem(1.25), Vector3(0, 1.55, 0.0), paint)
	body.scale = Vector3(1.0, 0.95, 1.55)
	var cock: MeshInstance3D = g._part(vis, g._spherem(1.0), Vector3(0, 1.7, -1.15), glass)
	cock.scale = Vector3(0.95, 0.8, 1.0)
	g._part(vis, g._boxm(Vector3(0.4, 0.4, 3.8)), Vector3(0, 1.9, 3.0), paint)
	g._part(vis, g._boxm(Vector3(0.1, 1.2, 0.7)), Vector3(0, 2.45, 4.7), white)
	g._part(vis, g._boxm(Vector3(2.6, 0.08, 0.5)), Vector3(0, 1.75, 0.2), white)

	var ma: StandardMaterial3D = g._mat(Color(1, 0.1, 0.1))
	ma.emission_enabled = true
	ma.emission = Color(1, 0.1, 0.1)
	ma.emission_energy_multiplier = 4.0
	var mb: StandardMaterial3D = g._mat(Color(0.1, 0.2, 1))
	mb.emission_enabled = true
	mb.emission = Color(0.1, 0.25, 1)
	mb.emission_energy_multiplier = 0.2
	g._part(vis, g._boxm(Vector3(0.35, 0.18, 0.35)), Vector3(-0.5, 0.55, 0.4), ma)
	g._part(vis, g._boxm(Vector3(0.35, 0.18, 0.35)), Vector3(0.5, 0.55, 0.4), mb)
	h.mat_a = ma
	h.mat_b = mb

	h.tail = Node3D.new()
	h.tail.position = Vector3(0.22, 2.5, 4.7)
	vis.add_child(h.tail)
	g._part(h.tail, g._boxm(Vector3(0.05, 1.4, 0.14)), Vector3.ZERO, dark)
	g._part(h.tail, g._boxm(Vector3(0.05, 0.14, 1.4)), Vector3.ZERO, dark)

	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.12
	cyl.height = 0.5
	g._part(vis, cyl, Vector3(0, 2.85, 0), dark)
	h.rotor = Node3D.new()
	h.rotor.position = Vector3(0, 3.15, 0)
	vis.add_child(h.rotor)
	g._part(h.rotor, g._boxm(Vector3(9.0, 0.06, 0.32)), Vector3.ZERO, dark)
	g._part(h.rotor, g._boxm(Vector3(0.32, 0.06, 9.0)), Vector3.ZERO, dark)
	for sx in [-0.95, 0.95]:
		g._part(vis, g._boxm(Vector3(0.12, 0.12, 3.6)), Vector3(sx, 0.12, 0.2), dark)
		g._part(vis, g._boxm(Vector3(0.1, 0.9, 0.1)), Vector3(sx, 0.6, -0.6), dark)
		g._part(vis, g._boxm(Vector3(0.1, 0.9, 0.1)), Vector3(sx, 0.6, 1.0), dark)

	h.spot = SpotLight3D.new()
	h.spot.spot_range = 110.0
	h.spot.spot_angle = 13.0
	h.spot.light_energy = 6.0
	h.spot.light_color = Color(0.92, 0.96, 1.0)
	h.spot.shadow_enabled = false
	h.spot.position = Vector3(0, 0.8, -1.2)
	h.add_child(h.spot)

	h.beam = Node3D.new()
	h.beam.position = Vector3(0, 0.8, -1.2)
	h.add_child(h.beam)
	var cm := CylinderMesh.new()
	cm.top_radius = 0.15
	cm.bottom_radius = 7.0
	cm.height = 40.0
	cm.radial_segments = 16
	h.beam_mesh = MeshInstance3D.new()
	h.beam_mesh.mesh = cm
	h.beam_mesh.material_override = g._additive(Color(0.85, 0.92, 1.0, 0.035))
	h.beam_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	h.beam_mesh.rotation_degrees = Vector3(90, 0, 0)
	h.beam_mesh.position = Vector3(0, 0, -20.0)
	h.beam.add_child(h.beam_mesh)

	if g.sfx.has("heli"):
		h.snd = AudioStreamPlayer3D.new()
		h.snd.stream = g.sfx["heli"]
		h.snd.max_distance = 320.0
		h.snd.unit_size = 28.0
		h.snd.volume_db = 2.0
		h.add_child(h.snd)
		h.snd.finished.connect(h.snd.play)
	return h


func _spawn_heli(tgt3: Vector3) -> void:
	var h := _build_heli()
	g.add_child(h)
	var a := rng.randf() * TAU
	h.position = Vector3(tgt3.x + cos(a) * 170.0, 55.0, tgt3.z + sin(a) * 170.0)
	h.ang = a
	h.last_known = tgt3
	if h.snd != null:
		h.snd.play()
	heli = h
	g._toast("POLICE HELICOPTER!", 2.5)


func _update_heli(delta: float, stars: int) -> void:
	heli_cd = maxf(heli_cd - delta, 0.0)
	if heli != null and not is_instance_valid(heli):
		heli = null
	var tgt3: Vector3 = g.car.position if g.in_car else g.player.position
	if heli == null:
		heli_seen = false
		if stars >= 4 and heli_cd <= 0.0 and not g.dead:
			_spawn_heli(tgt3)
		return

	heli.rotor.rotation.y += 32.0 * delta
	heli.tail.rotation.x += 40.0 * delta
	var on: bool = int(g.time * 6.0) % 2 == 0
	heli.mat_a.emission_energy_multiplier = 4.0 if on else 0.2
	heli.mat_b.emission_energy_multiplier = 0.2 if on else 4.0

	if heli.dying:
		heli_seen = false
		heli.vy -= 22.0 * delta
		heli.position.y += heli.vy * delta
		heli.rotation.y += 5.0 * delta
		heli.rotation.z = lerpf(heli.rotation.z, 0.5, 1.0 - exp(-2.0 * delta))
		heli.beam.visible = false
		heli.spot.visible = false
		heli.fx_t -= delta
		if heli.fx_t <= 0.0:
			heli.fx_t = 0.12
			g._big_smoke(heli.position + Vector3(0, 1.5, 0), 2.2, 0.8)
			g._flame(heli.position + Vector3(0, 1.0, 0), 2.0)
		if heli.position.y <= 1.0:
			var gp := Vector3(heli.position.x, 0.5, heli.position.z)
			heli.queue_free()
			heli = null
			heli_cd = 40.0
			g._explode(gp, 10.0, 60.0)
		return

	if stars < 4:
		low_t += delta
	else:
		low_t = 0.0
	if (stars == 0 or low_t > 8.0) and not heli.leaving:
		heli.leaving = true
	if heli.leaving:
		heli_seen = false
		heli.seen = false
		heli.leave_t += delta
		heli.position += Vector3(cos(heli.ang) * 45.0, 14.0, sin(heli.ang) * 45.0) * delta
		heli.beam.visible = false
		heli.spot.visible = false
		if heli.leave_t > 7.0:
			heli.queue_free()
			heli = null
			heli_cd = 12.0
		return

	var tvel := Vector3.ZERO
	var trk := tgt3
	if heli.seen or heli.unseen_t < 2.5:
		if heli.seen:
			heli.last_known = tgt3
	else:
		trk = heli.last_known
	if g.in_car and trk == tgt3:
		tvel = g.car.velocity
		tvel.y = 0.0
	heli.ang += delta * 0.4
	var goal := Vector3(trk.x + cos(heli.ang) * 26.0, 48.0, trk.z + sin(heli.ang) * 26.0) + tvel * 0.9
	var dist := heli.position.distance_to(goal)
	heli.position = heli.position.move_toward(goal, clampf(dist * 1.2, 6.0, 55.0) * delta)
	var look := trk - heli.position
	heli.rotation.y = lerp_angle(heli.rotation.y, atan2(-look.x, -look.z), 1.0 - exp(-2.0 * delta))

	heli.sight_t -= delta
	if heli.sight_t <= 0.0:
		heli.sight_t = 0.3
		var q := PhysicsRayQueryParameters3D.create(heli.position, tgt3 + Vector3(0, 1.0, 0), 1)
		q.exclude = [heli.get_rid(), g.player.get_rid(), g.car.get_rid()]
		var res: Dictionary = heli.get_world_3d().direct_space_state.intersect_ray(q)
		heli.seen = res.is_empty() and heli.position.distance_to(tgt3) < 130.0
	heli_seen = heli.seen
	if heli.seen:
		heli.unseen_t = 0.0
	else:
		heli.unseen_t += delta

	var aim := trk + Vector3(0, 0.5, 0)
	var dv := aim - heli.beam.global_position
	if dv.length() > 2.0 and absf(dv.normalized().dot(Vector3.UP)) < 0.98:
		heli.spot.look_at(aim, Vector3.UP)
		heli.beam.look_at(aim, Vector3.UP)
		var k := dv.length() / 40.0
		heli.beam_mesh.scale = Vector3(1.0, k, 1.0)
		heli.beam_mesh.position = Vector3(0, 0, -20.0 * k)

	if stars >= 5 and heli.seen and not g.dead:
		heli.fire_cd -= delta
		if heli.fire_cd <= 0.0:
			heli.fire_cd = rng.randf_range(0.12, 0.2)
			var from := heli.position + Vector3(0, 0.6, 0)
			var spread := Vector3(rng.randf_range(-1.8, 1.8), rng.randf_range(0.0, 1.2), rng.randf_range(-1.8, 1.8))
			var to_p := aim + spread
			g._tracer(from, to_p, 2, false)
			g._sfx3d("smg", from, -2.0, rng.randf_range(0.8, 0.95), 220.0)
			if spread.length() < 1.5 and rng.randf() < 0.5:
				if g.in_car:
					g._car_damage(rng.randf_range(2.0, 4.0))
					if rng.randf() < 0.2:
						g._hurt_player(rng.randf_range(1.5, 3.0))
				else:
					g._hurt_player(rng.randf_range(2.0, 3.5))


func hit(h, dmg: float) -> void:
	if heli == null or h != heli or heli.dying:
		return
	heli.hp -= dmg
	if heli.hp <= 0.0:
		heli.dying = true
		heli.vy = 0.0
		g._add_wanted(1)
		if g.apps != null:
			g.apps.add_money(800)
		g._toast("POLICE HELICOPTER DOWN  +$800", 3.0)
