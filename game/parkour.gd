extends RefCounted
## Climbing, vaulting and ladders. The body follows a scripted path while
## hands and feet are planted on the wall with two-bone IK.

var m: Node3D                      # main game
var kind := ""                     # "", "mantle", "vault", "ladder"
var t := 0.0
var dur := 1.0
var p0 := Vector3.ZERO
var hang := Vector3.ZERO           # body position against the wall
var p1 := Vector3.ZERO             # end position
var ledge := Vector3.ZERO          # grab point on the edge
var n := Vector3.BACK              # wall normal (towards the player)
var ladders: Array = []            # {base: Vector3, n: Vector3, top: float}
var ladder_dir := 1.0
var ready_kind := ""               # what the jump button would do now
var _scan_t := 0.0


func setup(main: Node3D) -> void:
	m = main


func active() -> bool:
	return kind != ""


func cancel() -> void:
	if kind == "":
		return
	kind = ""
	m.player_col.disabled = false
	m.model.rotation.x = 0.0


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	var ex: Array[RID] = [m.player.get_rid(), m.car.get_rid()]
	if m.heli != null:
		ex.append(m.heli.get_rid())
	q.exclude = ex
	return m.get_world_3d().direct_space_state.intersect_ray(q)


## Looks for something to climb in front of the player.
func detect(fwd: Vector3) -> Dictionary:
	var feet: Vector3 = m.player.position
	# ladders first: at the foot, or at the top edge to climb down
	for l in ladders:
		var base: Vector3 = l["base"]
		var ln: Vector3 = l["n"]
		var top: float = l["top"]
		var flat := Vector2(feet.x - base.x, feet.z - base.z)
		if flat.length() < 1.5 and feet.y < 1.0:
			return {"kind": "ladder", "l": l, "dir": 1.0}
		var edge := base - ln * 1.2
		if absf(feet.y - top) < 1.0 and Vector2(feet.x - edge.x, feet.z - edge.z).length() < 1.6:
			return {"kind": "ladder", "l": l, "dir": -1.0}
	var hit := {}
	for y in [0.45, 0.95, 1.55, 2.2]:
		var a: Vector3 = feet + Vector3(0, y, 0)
		hit = _ray(a, a + fwd * 1.15)
		if not hit.is_empty():
			break
	if hit.is_empty():
		return {}
	var wn: Vector3 = hit["normal"]
	wn.y = 0.0
	if wn.length() < 0.7:
		return {}
	wn = wn.normalized()
	var at: Vector3 = hit["position"]
	var over := at - wn * 0.12
	var down := _ray(Vector3(over.x, feet.y + 3.3, over.z), Vector3(over.x, feet.y + 0.2, over.z))
	if down.is_empty():
		return {}
	var top_y: float = down["position"].y
	var h := top_y - feet.y
	if h < 0.45 or h > 3.05:
		return {}
	var edge_pt := Vector3(at.x, top_y, at.z)
	if h <= 1.35:
		var far := edge_pt - wn * 1.25
		var g := _ray(far + Vector3(0, 0.3, 0), far - Vector3(0, 4.0, 0))
		if not g.is_empty():
			var gy: float = g["position"].y
			if gy < top_y - 0.4:
				if feet.y - gy > 2.5:
					return {}   # a long drop: leave it to a normal jump
				return {"kind": "vault", "ledge": edge_pt, "n": wn, "end": Vector3(far.x, gy, far.z)}
	# need head room on top
	var stand := edge_pt - wn * 0.45
	if not _ray(stand + Vector3(0, 0.15, 0), stand + Vector3(0, 1.6, 0)).is_empty():
		return {}
	return {"kind": "mantle", "ledge": edge_pt, "n": wn, "end": stand}


func scan(delta: float, fwd: Vector3) -> void:
	_scan_t -= delta
	if _scan_t > 0.0:
		return
	_scan_t = 0.15
	var d := detect(fwd)
	ready_kind = String(d.get("kind", ""))


func try_start(fwd: Vector3) -> bool:
	if kind != "" or not m.player.is_on_floor():
		return false
	var d := detect(fwd)
	if d.is_empty():
		return false
	p0 = m.player.position
	t = 0.0
	kind = d["kind"]
	if kind == "ladder":
		var l: Dictionary = d["l"]
		n = l["n"]
		ladder_dir = d["dir"]
		var base: Vector3 = l["base"]
		var top: float = l["top"]
		hang = base + n * 0.38
		ledge = Vector3(base.x, top, base.z)
		p1 = Vector3(base.x, top + 0.02, base.z) - n * 1.2
		dur = (top - 1.0) / 2.1 + 1.1
		if ladder_dir < 0.0:
			p1 = p0
	else:
		n = d["n"]
		ledge = d["ledge"]
		p1 = d["end"]
		hang = Vector3(ledge.x, maxf(p0.y, ledge.y - 1.55), ledge.z) + n * 0.42
		var h := ledge.y - p0.y
		dur = 0.75 if kind == "vault" else 0.6 + h * 0.28
	m.player_col.disabled = true
	m.player.velocity = Vector3.ZERO
	m.aim_t = 0.0
	m._sfx3d("step", m.player.position, -3.0, 0.8, 40.0)
	return true


static func _s(a: float, b: float, x: float) -> float:
	return smoothstep(a, b, x)


func step(delta: float) -> void:
	t += delta
	var u := clampf(t / dur, 0.0, 1.0)
	var pos := p0
	var lean := 0.0
	var y_before: float = m.player.position.y
	if kind == "mantle":
		if u < 0.28:
			pos = p0.lerp(hang, _s(0.0, 0.28, u))
			pos.y += sin(_s(0.0, 0.28, u) * PI) * 0.18
		elif u < 0.74:
			var k := _s(0.28, 0.74, u)
			pos = hang
			pos.y = lerpf(hang.y, ledge.y - 0.35, k)
			lean = 0.18 * k
		else:
			var k := _s(0.74, 1.0, u)
			var from := Vector3(hang.x, ledge.y - 0.35, hang.z)
			pos = from.lerp(p1, k)
			pos.y = lerpf(from.y, p1.y, _s(0.0, 0.6, k))
			lean = lerpf(0.18, 0.0, k) + sin(k * PI) * 0.35
	elif kind == "vault":
		var k := _s(0.0, 1.0, u)
		pos = p0.lerp(p1, k)
		var peak := ledge.y + 0.12
		var base_y := lerpf(p0.y, p1.y, k)
		pos.y = base_y + sin(u * PI) * maxf(peak - base_y, 0.3)
		lean = sin(u * PI) * 0.45
	else:  # ladder
		var top := ledge.y
		var up := ladder_dir > 0.0
		var w := u if up else 1.0 - u
		var climb_end := 1.0 - 0.6 / dur
		if w < 0.08:
			var foot := p0 if up else hang
			pos = foot.lerp(hang, _s(0.0, 0.08, w))
		elif w < climb_end:
			pos = hang
			pos.y = lerpf(hang.y, top - 0.9, (w - 0.08) / (climb_end - 0.08))
		else:
			var k := _s(climb_end, 1.0, w)
			var from := Vector3(hang.x, top - 0.9, hang.z)
			pos = from.lerp(p1, _s(0.35, 1.0, k))
			pos.y = lerpf(from.y, p1.y, _s(0.0, 0.55, k))
			lean = sin(k * PI) * 0.3
		if int(y_before / 0.6) != int(pos.y / 0.6):
			m._sfx3d("step", pos, -8.0, 1.5, 30.0)
	m.player.position = pos
	var yaw := atan2(n.x, n.z)    # model looks down -Z: face into the wall
	m.model.rotation.y = lerp_angle(m.model.rotation.y, yaw, 1.0 - exp(-16.0 * delta))
	m.model.rotation.x = -lean
	m.model.position = Vector3.ZERO
	m.speed = 0.0
	if u >= 1.0:
		m.player.position = hang if (kind == "ladder" and ladder_dir < 0.0) else p1
		cancel()


## Plants hands and feet. Called instead of the normal arm pose.
func pose(ik) -> void:
	var u := clampf(t / dur, 0.0, 1.0)
	var fwd := -n
	var right := fwd.cross(Vector3.UP).normalized()
	var w := 0.0
	var fw := 0.0
	var pos: Vector3 = m.player.position
	ik.fwd = fwd
	ik.side = right
	ik.torso_yaw = 0.0
	ik.torso_pitch = 0.0
	ik.leg_w = 0.0
	ik.grip_r = 0.0
	ik.grip_l = 0.0
	ik.head_w = 0.6
	ik.head_yaw = 0.0
	ik.head_pitch = 0.25
	if kind == "mantle":
		w = _s(0.02, 0.2, u) * (1.0 - _s(0.8, 0.95, u))
		fw = _s(0.12, 0.3, u) * (1.0 - _s(0.7, 0.9, u))
		var grab := ledge + Vector3(0, 0.04, 0) - n * 0.04
		ik.tgt_r = grab + right * 0.26
		ik.tgt_l = grab - right * 0.26
		var wall := Vector3(ledge.x, pos.y, ledge.z) + n * 0.1
		var k := _s(0.28, 0.74, u)
		ik.tgt_fr = wall + right * 0.16 + Vector3(0, 0.45 + sin(k * PI * 2.0) * 0.2, 0)
		ik.tgt_fl = wall - right * 0.16 + Vector3(0, 0.18 - sin(k * PI * 2.0) * 0.14, 0)
	elif kind == "vault":
		w = _s(0.05, 0.25, u) * (1.0 - _s(0.65, 0.85, u))
		fw = sin(clampf((u - 0.15) / 0.7, 0.0, 1.0) * PI)
		# one hand on the obstacle, legs swing over to the side
		ik.tgt_l = ledge - right * 0.3 + Vector3(0, 0.05, 0) - n * 0.15
		ik.tgt_r = pos + right * 0.55 + Vector3(0, 1.25, 0)
		ik.tgt_fr = pos + right * 0.55 + Vector3(0, 0.5, 0)
		ik.tgt_fl = pos + right * 0.4 + Vector3(0, 0.3, 0) - fwd * 0.25
	else:
		var climbing := pos.y < ledge.y - 0.85
		w = 1.0 if climbing else 0.6
		fw = 1.0 if climbing else 0.0
		var step_h := 0.6
		var ph := pos.y / step_h
		var a := floorf(ph) + _s(0.0, 1.0, ph - floorf(ph))
		var cyc := sin(a * PI)
		var rung := Vector3(ledge.x, 0, ledge.z) + n * 0.1
		var hy := minf(pos.y + 1.7, ledge.y + 0.05)
		ik.tgt_r = rung + right * 0.22 + Vector3(0, hy + cyc * 0.18, 0)
		ik.tgt_l = rung - right * 0.22 + Vector3(0, hy - cyc * 0.18, 0)
		ik.tgt_fr = rung + right * 0.16 + Vector3(0, pos.y + 0.28 - cyc * 0.18, 0)
		ik.tgt_fl = rung - right * 0.16 + Vector3(0, pos.y + 0.28 + cyc * 0.18, 0)
	ik.rmode = 5
	ik.lmode = 5
	ik.pole_r = right * 0.8 + Vector3.DOWN - fwd * 0.3
	ik.pole_l = -right * 0.8 + Vector3.DOWN - fwd * 0.3
	ik.rw = w
	ik.lw = w
	ik.feet_w = fw
