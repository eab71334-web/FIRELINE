extends Node3D

# اجعلها true لو تبي ترجع رسالة التشخيص (IK / ANIM) فوق الشاشة
const DEBUG_OVERLAY := false

# ===================== الملفات (كلها اختيارية) =====================
const GLB_PATH := "res://game/character.glb"
const GLB_YAW := PI
const CHAR_HEIGHT := 1.8
const CHAR_SCALE_MANUAL := 0.0
const CAR_GLB_PATH := "res://game/car.glb"
const CAR_GLB_YAW := PI
const POLICE_GLB_PATH := "res://game/police.glb"
const POLICE_GLB_YAW := PI
const OFFICER_GLB_PATH := "res://game/peds/officer.glb"
const PED_GLB_COUNT := 8
const PED_GLB_YAW := PI
const BULLET_DIR := "res://game/bullets/"
const BULLET_GLB_YAW := 0.0
const BULLET_GLB_SPEED := 90.0
const BULLET_LEN := 0.35
const PHONE_GLB_PATH := "res://game/phone.glb"
const PHONE_GLB_YAW := 0.0
const PHONE_HAND_POS := Vector3(0.0, 0.07, 0.03)
const PHONE_HAND_ROT := Vector3(0.0, 0.0, 0.0)
const PHONE_X_FRAC := 0.70
const ANIM_DIR := "res://game/anims/"
const SND_DIR := "res://game/sounds/"
const GUN_HAND_POS := Vector3(0.0, 0.08, 0.02)
const GUN_HAND_ROT := Vector3(90.0, 0.0, 0.0)
const WEAPON_ANIM_TAGS := [[], ["pistol", "w1"], ["smg", "w2"], ["shotgun", "w3"], ["rifle", "w4"]]
const ARM_POSE := [[0.0, 0.0, 0.0], [1.5, 0.2, 0.0], [1.45, 1.2, 0.08], [1.3, 1.0, 0.1], [1.55, 1.35, 0.12]]

const CAR_LENGTH := 5.4
const POLICE_LENGTH := 5.2
const CAR_SCALE := 1.25
const WHEEL_R := 0.475

const MAX_SPEED := 8.5
const RUN_SPEED := 4.5
# weapon handling, indexed by weapon (0 = fists): heavier guns move and turn slower
const AIM_SPEED := [8.5, 4.8, 4.3, 3.4, 3.8]    # top speed with the gun up
const FIRE_SPEED := [8.5, 2.8, 2.3, 1.5, 1.9]   # top speed while shooting
const AIM_TURN := [14.0, 16.0, 14.0, 9.0, 11.0]  # how fast the body follows the camera
const JUMP_V := 9.0
const GRAVITY := 25.0
const RADIUS := 110.0
const BLOCK := 54.0
const ROAD_MAX := 162.0

const CAR_MAX := 45.0
const CAR_ACCEL := 16.0
const CAR_BRAKE := 32.0
const WHEELBASE := 4.2
const GAUGE_MAX := 220.0
const MAP_HALF := 180.0
const MINI_W := 300.0
const MINI_H := 300.0
const MINI_VIEW := 170.0

const HELI_SPEED := 34.0
const HELI_MAX_ALT := 130.0
const WHEEL_SLOWMO := 0.3

const PED_COUNT := 24
const MAX_STARS := 5
const COP_MAX := 31.0
const BULLET_SPEED := 260.0

const WEAPON_FILES := ["", "pistol", "smg", "shotgun", "rifle"]
const WEAPONS := [
	{"name": "FISTS", "dmg": 15.0, "rate": 0.36, "auto": true, "pellets": 1, "spread": 0.0, "range": 2.4, "len": 0.0},
	{"name": "PISTOL", "dmg": 26.0, "rate": 0.28, "auto": false, "pellets": 1, "spread": 0.012, "range": 80.0, "len": 0.3},
	{"name": "SMG", "dmg": 11.0, "rate": 0.075, "auto": true, "pellets": 1, "spread": 0.045, "range": 70.0, "len": 0.5},
	{"name": "SHOTGUN", "dmg": 13.0, "rate": 0.85, "auto": false, "pellets": 8, "spread": 0.09, "range": 35.0, "len": 0.8},
	{"name": "RIFLE", "dmg": 20.0, "rate": 0.11, "auto": true, "pellets": 1, "spread": 0.02, "range": 110.0, "len": 0.9},
]
# Grip per weapon (aim space: x = right, y = up, z = forward, measured from the right shoulder).
# pos = where the weapon sits, rg/lg = right/left hand on the weapon (weapon local), pe = elbow flare,
# kz/kr = recoil kick back / muzzle rise. Tweak these numbers to fine-tune the hold.
const HOLD := [
	{},
	{"pos": Vector3(-0.13, 0.03, 0.50), "pe": 0.35, "blade": -0.08},
	{"pos": Vector3(-0.07, -0.04, 0.30), "pe": 0.55, "blade": -0.26},
	{"pos": Vector3(-0.05, -0.05, 0.34), "pe": 0.65, "blade": -0.42},
	{"pos": Vector3(-0.06, -0.01, 0.29), "pe": 0.75, "blade": -0.38},
]
# Hands on the weapon (weapon space): f = wrist->knuckles, n = palm normal, at = wrist offset from the grip marker.
const GRIP_R := {"f": Vector3(0.0, -0.25, -1.0), "n": Vector3(-1.0, 0.0, 0.0), "at": Vector3(0.033, 0.014, 0.056)}
const GRIP_L_PISTOL := {"f": Vector3(0.30, -0.35, -1.0), "n": Vector3(1.0, 0.1, 0.0), "at": Vector3(-0.052, 0.012, 0.052)}
const GRIP_L_LONG := {"f": Vector3(1.0, 0.12, -0.50), "n": Vector3(0.0, 1.0, 0.0), "at": Vector3(-0.056, -0.034, 0.028)}
# finger curl in degrees: thumb, index, middle, ring, pinky (three joints each)
const CURL_R := [[8, 18, 20], [20, 50, 36], [68, 82, 52], [72, 84, 52], [76, 84, 52]]
const CURL_FIRE := [[0, 0, 0], [10, 18, 12], [3, 3, 0], [3, 3, 0], [3, 3, 0]]
const CURL_L_PISTOL := [[0, 8, 8], [52, 68, 40], [58, 72, 45], [62, 74, 45], [66, 74, 45]]
const CURL_L_LONG := [[4, 12, 12], [58, 66, 40], [64, 72, 44], [68, 74, 46], [70, 74, 46]]
const CURL_L_HOLD := [[12, 22, 22], [30, 45, 30], [42, 55, 35], [50, 60, 38], [56, 62, 40]]
const CAM_KICK := [0.0, 0.011, 0.005, 0.034, 0.008]
const MAG_SIZE := [0, 12, 30, 6, 30]
const DEFAULT_RES := [0, 60, 180, 24, 120]
const RECOIL := [0.0, 0.035, 0.012, 0.06, 0.02]
const FLASH_SIZE := [0.0, 0.5, 0.55, 0.9, 0.65]
const TRACER_COL := [Color.WHITE, Color(1.0, 0.85, 0.45), Color(1.0, 0.7, 0.3), Color(1.0, 0.9, 0.6), Color(1.0, 0.95, 0.7)]


const Parkour := preload("res://game/parkour.gd")
const PoliceFx := preload("res://game/police_fx.gd")


class ArmIK extends SkeletonModifier3D:
	var feet_w := 0.0
	var tgt_fr := Vector3.ZERO
	var tgt_fl := Vector3.ZERO
	var ok := false
	var legs_ok := false
	var b_ur := -1
	var b_fr := -1
	var b_hr := -1
	var b_ul := -1
	var b_fl := -1
	var b_hl := -1
	var b_tr := -1
	var b_cr := -1
	var b_pr := -1
	var b_tl := -1
	var b_cl := -1
	var b_pl := -1
	var rmode := 0
	var lmode := 0
	var rw := 0.0
	var lw := 0.0
	var leg_w := 0.0
	var phase := 0.0
	var swing := 0.5
	var aim_dir := Vector3.FORWARD
	var fwd := Vector3.FORWARD
	var side := Vector3.RIGHT
	var b_head := -1
	var b_neck := -1
	var head_w := 0.0
	var head_pitch := 0.0
	var head_yaw := 0.0
	var tgt_r := Vector3.ZERO
	var tgt_l := Vector3.ZERO
	var pole_r := Vector3.DOWN
	var pole_l := Vector3.DOWN
	var grip_r := 0.0
	var grip_l := 0.0
	var hand_f_r := Vector3.FORWARD
	var hand_n_r := Vector3.DOWN
	var hand_f_l := Vector3.FORWARD
	var hand_n_l := Vector3.DOWN
	var curl_r: Array = []
	var curl_l: Array = []
	var fingers := [{}, {}]
	var b_spine := -1
	var torso_yaw := 0.0
	var torso_pitch := 0.0

	func _assign_bone(is_right: bool, role: String, i: int) -> void:
		if is_right:
			if role == "u" and b_ur < 0: b_ur = i
			elif role == "f" and b_fr < 0: b_fr = i
			elif role == "h" and b_hr < 0: b_hr = i
			elif role == "t" and b_tr < 0: b_tr = i
			elif role == "c" and b_cr < 0: b_cr = i
			elif role == "p" and b_pr < 0: b_pr = i
		else:
			if role == "u" and b_ul < 0: b_ul = i
			elif role == "f" and b_fl < 0: b_fl = i
			elif role == "h" and b_hl < 0: b_hl = i
			elif role == "t" and b_tl < 0: b_tl = i
			elif role == "c" and b_cl < 0: b_cl = i
			elif role == "p" and b_pl < 0: b_pl = i

	func setup(sk: Skeleton3D) -> void:
		var re := RegEx.new()
		re.compile("[_.]\\d{3}$")
		var fre := RegEx.new()
		fre.compile("(thumb|index|middle|ring|pinky)_?0?([123])(\\D|$)")
		var sre := RegEx.new()
		sre.compile("finger([1-5])[-_]([123])")
		for i in sk.get_bone_count():
			var raw := sk.get_bone_name(i).to_lower()
			var side_i := 0 if (raw.contains("right") or raw.ends_with("_r") or raw.ends_with(".r")) else 1
			var fm := fre.search(raw)
			if fm != null:
				var fi: int = ["thumb", "index", "middle", "ring", "pinky"].find(fm.get_string(1))
				fingers[side_i][fi * 3 + int(fm.get_string(2)) - 1] = i
			else:
				var sm := sre.search(raw)
				if sm != null:
					fingers[side_i][(int(sm.get_string(1)) - 1) * 3 + int(sm.get_string(2)) - 1] = i
			if raw.contains("spine"):
				b_spine = i
			var l := re.sub(sk.get_bone_name(i).to_lower(), "")
			if l.contains("thumb") or l.contains("index") or l.contains("middle") or l.contains("ring") or l.contains("pinky") or l.contains("finger"):
				continue
			if l.contains("twist") or l.contains("roll") or l.contains("helper") or l.contains("shoulder") or l.contains("clav") or l.contains("toe"):
				continue
			if l.contains("head") and not (l.contains("top") or l.contains("end")):
				if b_head < 0:
					b_head = i
				continue
			if l.contains("neck"):
				if b_neck < 0:
					b_neck = i
				continue
			var right := l.contains("right") or l.ends_with("_r") or l.ends_with(".r") or l.contains("_r_")
			var left := l.contains("left") or l.ends_with("_l") or l.ends_with(".l") or l.contains("_l_")
			if not right and not left:
				continue
			var role := ""
			if l.contains("forearm") or l.contains("lowerarm") or l.contains("fore_arm"):
				role = "f"
			elif l.contains("hand") or l.contains("wrist"):
				role = "h"
			elif l.contains("upleg") or l.contains("thigh") or l.contains("upperleg"):
				role = "t"
			elif l.contains("foot"):
				role = "p"
			elif l.contains("leg") or l.contains("calf") or l.contains("shin"):
				role = "c"
			elif l.contains("arm"):
				role = "u"
			if role == "":
				continue
			_assign_bone(right, role, i)
		ok = b_ur >= 0 and b_fr >= 0 and b_hr >= 0
		legs_ok = b_tr >= 0 and b_cr >= 0 and b_pr >= 0 and b_tl >= 0 and b_cl >= 0 and b_pl >= 0

	func _process_modification() -> void:
		_run()

	func _process_modification_with_delta(_delta: float) -> void:
		_run()

	func _run() -> void:
		var sk := get_skeleton()
		if sk == null:
			return
		if ok:
			if b_spine >= 0 and (absf(torso_yaw) > 0.001 or absf(torso_pitch) > 0.001):
				var binv := sk.global_transform.basis.inverse()
				_turn(sk, b_spine, (binv * Vector3.UP).normalized(), torso_yaw, (binv * side).normalized(), torso_pitch)
			if rmode == 5:
				_arm_ik(sk, b_ur, b_fr, b_hr, tgt_r, pole_r, rw)
			else:
				_arm(sk, b_ur, b_fr, b_hr, rmode, rw, false)
			if lmode == 5:
				_arm_ik(sk, b_ul, b_fl, b_hl, tgt_l, pole_l, lw)
			else:
				_arm(sk, b_ul, b_fl, b_hl, lmode, lw, true)
		if ok and rmode == 5 and grip_r > 0.01:
			_grip(sk, true, b_fr, b_hr, hand_f_r, hand_n_r, curl_r, grip_r * rw)
		if ok and lmode == 5 and grip_l > 0.01:
			_grip(sk, false, b_fl, b_hl, hand_f_l, hand_n_l, curl_l, grip_l * lw)
		if legs_ok and leg_w > 0.01:
			_leg(sk, b_tr, b_cr, b_pr, phase, leg_w)
			_leg(sk, b_tl, b_cl, b_pl, phase + PI, leg_w)
		if legs_ok and feet_w > 0.01:
			_arm_ik(sk, b_tr, b_cr, b_pr, tgt_fr, fwd + side * 0.3, feet_w)
			_arm_ik(sk, b_tl, b_cl, b_pl, tgt_fl, fwd - side * 0.3, feet_w)
		_head(sk)

	func _frame(f: Vector3, n: Vector3) -> Basis:
		var x := f.normalized()
		var y := (n - x * n.dot(x)).normalized()
		return Basis(x, y, x.cross(y))

	# turn the whole hand to the grip, share the twist with the forearm, then wrap the fingers
	func _grip(sk: Skeleton3D, right: bool, bf: int, bh: int, f_w: Vector3, n_w: Vector3, curl: Array, w: float) -> void:
		var fg: Dictionary = fingers[0 if right else 1]
		if not (fg.has(3) and fg.has(6) and fg.has(12)) or curl.is_empty():
			return
		var hr := sk.get_bone_global_rest(bh)
		var f0: Vector3 = (sk.get_bone_global_rest(fg[6]).origin - hr.origin).normalized()
		var across: Vector3 = (sk.get_bone_global_rest(fg[3]).origin - sk.get_bone_global_rest(fg[12]).origin).normalized()
		var n0 := (across.cross(f0) if right else f0.cross(across)).normalized()
		var inv := sk.global_transform.basis.orthonormalized().inverse()
		var rot := _frame(inv * f_w, inv * n_w) * _frame(f0, n0).inverse()
		var want := (rot * hr.basis.orthonormalized()).orthonormalized()
		var hand := sk.get_bone_global_pose(bh)
		var fore := sk.get_bone_global_pose(bf)
		var axis := (hand.origin - fore.origin).normalized()
		var dq := Quaternion(want * hand.basis.orthonormalized().inverse())
		var proj := axis * Vector3(dq.x, dq.y, dq.z).dot(axis)
		var tw := Quaternion(proj.x, proj.y, proj.z, dq.w)
		if tw.length() > 0.001:
			tw = tw.normalized()
			var ang := wrapf(2.0 * atan2(Vector3(tw.x, tw.y, tw.z).dot(axis), tw.w), -PI, PI)
			var fsc := fore.basis.get_scale()
			var fb := Basis(axis, ang * 0.55 * w) * fore.basis.orthonormalized()
			fore.basis = Basis(fb.x * fsc.x, fb.y * fsc.y, fb.z * fsc.z)
			sk.set_bone_global_pose(bf, fore)
		hand = sk.get_bone_global_pose(bh)
		var sc := hand.basis.get_scale()
		var hb := hand.basis.orthonormalized().slerp(want, w)
		hand.basis = Basis(hb.x * sc.x, hb.y * sc.y, hb.z * sc.z)
		sk.set_bone_global_pose(bh, hand)
		for k in fg:
			var bone: int = fg[k]
			var fi: int = k / 3
			var j: int = k % 3
			var g := sk.get_bone_global_rest(bone)
			var kids := sk.get_bone_children(bone)
			var dir: Vector3 = (sk.get_bone_global_rest(kids[0]).origin - g.origin).normalized() if kids.size() > 0 else f0
			var ax := dir.cross(n0).normalized()
			if ax.length() < 0.5:
				continue
			var q := sk.get_bone_rest(bone).basis.get_rotation_quaternion()
			var local_ax: Vector3 = (g.basis.orthonormalized().inverse() * ax).normalized()
			var tq := q * Quaternion(local_ax, deg_to_rad(float(curl[fi][j])))
			sk.set_bone_pose_rotation(bone, sk.get_bone_pose_rotation(bone).slerp(tq, w))

	func _head(sk: Skeleton3D) -> void:
		if head_w <= 0.01 or b_head < 0:
			return
		var inv := sk.global_transform.basis.inverse()
		var ax := (inv * side).normalized()
		var up := (inv * Vector3.UP).normalized()
		if b_neck >= 0:
			_turn(sk, b_neck, up, head_yaw * head_w * 0.4, ax, head_pitch * head_w * 0.4)
		_turn(sk, b_head, up, head_yaw * head_w * 0.6, ax, head_pitch * head_w * 0.6)

	func _turn(sk: Skeleton3D, b: int, up: Vector3, ay: float, ax: Vector3, ap: float) -> void:
		var pose: Transform3D = sk.get_bone_global_pose(b)
		var sc := pose.basis.get_scale()
		var rb := Basis(up, ay) * Basis(ax, ap) * pose.basis.orthonormalized()
		pose.basis = Basis(rb.x * sc.x, rb.y * sc.y, rb.z * sc.z)
		sk.set_bone_global_pose(b, pose)

	func _arm(sk: Skeleton3D, bu: int, bf: int, bh: int, mode: int, w: float, is_left: bool) -> void:
		if w <= 0.01 or mode == 0 or bu < 0 or bf < 0 or bh < 0:
			return
		var inv := sk.global_transform.basis.inverse()
		var du := Vector3.DOWN
		var df := Vector3.DOWN
		if mode == 1:
			du = aim_dir
			df = aim_dir
			if is_left:
				du = (aim_dir + side * 0.18).normalized()
				df = (aim_dir + side * 0.1).normalized()
		elif mode == 2:
			var sd := -0.12 if is_left else 0.12
			du = (Vector3.DOWN + side * sd).normalized()
			df = (Vector3.DOWN + side * sd * 0.5 + fwd * 0.12).normalized()
		elif mode == 4:
			var sgn := -1.0 if is_left else 1.0
			var a := sin(phase + (0.0 if is_left else PI)) * swing * 0.7
			var a2 := a + 0.25 + swing * 0.55
			du = (Vector3.DOWN * cos(a) + fwd * sin(a) + side * sgn * 0.12).normalized()
			df = (Vector3.DOWN * cos(a2) + fwd * sin(a2) + side * sgn * 0.06).normalized()
		else:
			du = (Vector3.DOWN * 0.8 + fwd * 0.5).normalized()
			df = (Vector3.UP * 0.7 + fwd * 0.6 - side * 0.3).normalized()
		_point(sk, bu, bf, (inv * du).normalized(), w)
		_point(sk, bf, bh, (inv * df).normalized(), w)

	func joint_world(sk: Skeleton3D, b: int) -> Vector3:
		return sk.global_transform * sk.get_bone_global_pose(b).origin

	func reach_world(sk: Skeleton3D, bu: int, bf: int, bh: int) -> float:
		var u := joint_world(sk, bu)
		var f := joint_world(sk, bf)
		var h := joint_world(sk, bh)
		return (f - u).length() + (h - f).length()

	func _arm_ik(sk: Skeleton3D, bu: int, bf: int, bh: int, tgt_world: Vector3, pole_world: Vector3, w: float) -> void:
		if w <= 0.01 or bu < 0 or bf < 0 or bh < 0:
			return
		var inv := sk.global_transform.affine_inverse()
		var tl := inv * tgt_world
		var u := sk.get_bone_global_pose(bu).origin
		var f := sk.get_bone_global_pose(bf).origin
		var h := sk.get_bone_global_pose(bh).origin
		var l1 := (f - u).length()
		var l2 := (h - f).length()
		if l1 < 0.001 or l2 < 0.001:
			return
		var d := tl - u
		if d.length() < 0.001:
			return
		var dist := clampf(d.length(), absf(l1 - l2) + 0.01, l1 + l2 - 0.005)
		var a := d.normalized()
		var x := (l1 * l1 - l2 * l2 + dist * dist) / (2.0 * dist)
		var hgt := sqrt(maxf(l1 * l1 - x * x, 0.0))
		var pole := (inv.basis * pole_world).normalized()
		pole = pole - a * pole.dot(a)
		if pole.length() < 0.001:
			pole = Vector3.DOWN - a * Vector3.DOWN.dot(a)
		pole = pole.normalized()
		var elbow := u + a * x + pole * hgt
		_point(sk, bu, bf, (elbow - u).normalized(), w)
		var elb := sk.get_bone_global_pose(bf).origin
		_point(sk, bf, bh, (tl - elb).normalized(), w)

	func _leg(sk: Skeleton3D, bt: int, bc: int, bp: int, ph: float, w: float) -> void:
		var inv := sk.global_transform.basis.inverse()
		var a := sin(ph) * swing * 0.9
		var bend := maxf(cos(ph), 0.0) * (0.35 + swing * 0.9)
		var b := a - bend
		var du := (Vector3.DOWN * cos(a) + fwd * sin(a)).normalized()
		var df := (Vector3.DOWN * cos(b) + fwd * sin(b)).normalized()
		_point(sk, bt, bc, (inv * du).normalized(), w)
		_point(sk, bc, bp, (inv * df).normalized(), w)

	func _point(sk: Skeleton3D, b: int, child: int, target: Vector3, w: float) -> void:
		var pose: Transform3D = sk.get_bone_global_pose(b)
		var cp: Transform3D = sk.get_bone_global_pose(child)
		var cur := cp.origin - pose.origin
		if cur.length() < 0.0001:
			return
		cur = cur.normalized()
		var q := Quaternion(cur, target)
		var sc := pose.basis.get_scale()
		var ob := pose.basis.orthonormalized()
		var nb := (Basis(q) * ob).orthonormalized()
		var rb := ob.slerp(nb, w)
		pose.basis = Basis(rb.x * sc.x, rb.y * sc.y, rb.z * sc.z)
		sk.set_bone_global_pose(b, pose)


class Ped extends CharacterBody3D:
	var has_shadow := true
	var nid := 0
	var midx := -1
	var puppet := false
	var tpos := Vector3.ZERO
	var tyaw := 0.0
	var pflags := 0
	var hp := 40.0
	var dead := false
	var dead_t := 0.0
	var a_ix := 0
	var a_iz := 0
	var b_ix := 0
	var b_iz := 0
	var t := 0.0
	var lane := 5.5
	var panic := 0.0
	var walk_t := 0.0
	var leg_l: Node3D
	var leg_r: Node3D
	var arm_l: Node3D
	var arm_r: Node3D
	var anim: AnimationPlayer
	var anims := {}
	var a_walk := ""
	var a_run := ""
	var a_idle := ""
	var a_jog := ""
	var a_aim := ""
	var sabak := false   # character built with Sabak Engine: ships its own clips
	var a_cur := ""
	var anim_ok := false
	var ckey := ""
	var ik: ArmIK
	var prop: Node3D
	var prop_par: Node3D


class Cop extends CharacterBody3D:
	var hp := 160.0
	var dead := false
	var speed := 0.0
	var path := PackedVector2Array()
	var path_i := 0
	var repath := 0.0
	var stuck_t := 0.0
	var reverse_t := 0.0
	var leave_t := 0.0
	var abandon_t := 0.0
	var crew := 2
	var outs: Array = []
	var siren: AudioStreamPlayer3D
	var mat_a: StandardMaterial3D
	var mat_b: StandardMaterial3D
	var doors: Array = []
	var door_a := 0.0
	var hinge_z := -0.5
	var flash: Array = []
	var park_t := -1.0
	var park_from := 0.0
	var park_to := 0.0
	var park_v := 0.0
	var park_dir := Vector3.ZERO
	var smoke_t := 0.0


class Officer extends Ped:
	var home: Cop
	var shoot_cd := 1.0
	var leave_t := 0.0
	var far_t := 0.0
	var fire_t := 0.0
	var aiming := false
	var moving := false
	var side := 1.0
	var hold_t := 0.0
	var out_t := 0.0


class RemotePed extends Ped:
	var net_id := 0
	var spd := 0.0
	var label: Label3D


var player: CharacterBody3D
var player_col: CollisionShape3D
var model: Node3D
var char_skeleton: Skeleton3D
var player_ik: ArmIK
var hold_parent: Node3D
var hand_scaled := false
var gun_node: Node3D
var gun_mesh: MeshInstance3D
var gun_visuals: Array[Node3D] = []
var phone_node: Node3D
var cam: Camera3D
var ui: Control
var mini_panel: Panel
var mini: Control
var mini_glass: ColorRect
var mini_top: Control
var big_blur: ColorRect
var mini_view := 170.0
var glass_shader: Shader
var sb_plate: StyleBoxFlat
var sb_key: StyleBoxFlat
var sb_key_dn: StyleBoxFlat
var sb_gas_dn: StyleBoxFlat
var sb_brk_dn: StyleBoxFlat
var big: Control
var wheel: Control
var pc: Control
var pc_top: Control
var app_clip: Panel
var app_draw: Control
var sb_app: StyleBoxFlat

var cam_yaw := 0.0
var cam_pitch := 0.18
var aim_pitch := 0.1
var aim_blend := 0.0
var recoil := 0.0
var fire_slow_t := 0.0     # > 0 for a moment after each shot
var fire_w := 0.0          # smoothed 0..1 "is shooting" weight
var leg_off := 0.0         # hips turned towards the walking direction while aiming
var backpedal := false
var stick_id := -1
var look_id := -1
var jump_id := -1
var fire_id := -1
var down_id := -1
var stick_origin := Vector2.ZERO
var stick_vec := Vector2.ZERO
var want_jump := false
var want_slide := false
var pk_serial := -1
var parkour := Parkour.new()
var police := PoliceFx.new()
var speed := 0.0
var anim_t := 0.0
var time := 0.0
var ik_phase := 0.0

var hips: Node3D
var torso: Node3D
var arm_l: Node3D
var arm_r: Node3D
var leg_l: Node3D
var leg_r: Node3D

var anim_player: AnimationPlayer
var a_idle := ""
var a_walk := ""
var a_run := ""
var a_jump := ""
var a_aim := ""
var a_cur := ""
var weapon_anims := {}
var fire_anim_t := 0.0
var raise_t := 0.0
var prev_armed := false
var hand_bone_name := ""
var char_scale_dbg := ""
var anim_files := 0
var anim_total := 0
var anim_kept := 0
var anim_src := {}
var anim_rest := {}
var anim_cache := {}
var anim_flags := {}
var anim_stats := {}
var anim_miss := {}
var suffix_re := RegEx.new()

var car: CharacterBody3D
var car_visual: Node3D
var car_wheels: Array[Node3D] = []
var car_speed := 0.0
var car_steer := 0.0
var car_accel_s := 0.0
var in_car := false
var near_car := false

# ---- helicopter ----
var heli: CharacterBody3D
var heli_vis: Node3D
var heli_rotor: Node3D
var heli_tail: Node3D
var heli_speed := 0.0
var heli_vy := 0.0
var rotor_rpm := 0.0
var heli_snd: AudioStreamPlayer
var in_heli := false
var near_heli := false

var map_open := false
var wheel_open := false
var wheel_a := 0.0
var phone_open := false
var phone_t := 0.0
var phone_scale := 0.8
var phone_raise_t := 0.0
var bld_rects: Array[Rect2] = []
var block_rects: Array[Rect2] = []
var dest_set := false
var dest := Vector2.ZERO
var route: Array[Vector2] = []
var route_timer := 0.0
var astar := AStar2D.new()
var dest_marker: MeshInstance3D
var arrived_t := 0.0
var toast_msg := ""
var toast_t := 0.0

var hp := 100.0
var dead := false
var wasted_t := 0.0
var hurt_flash := 0.0

var cur_weapon := 1
var ammo_mag: Array[int] = [0, 12, 30, 6, 30]
var ammo_res: Array[int] = [0, 60, 180, 24, 120]
var fire_cd := 0.0
var fire_queued := false
var reloading := false
var reload_t := 0.0
var aim_t := 0.0
var punch_t := 0.0
var shot_count := 0
var cam_kick := 0.0
var case_t := -1.0

var peds: Array[Ped] = []
var cops: Array[Cop] = []
var officers: Array[Officer] = []
var stars := 0
var wanted_cool := 0.0
var evade_t := 0.0
var spawn_t := 0.0
var ped_spawn_t := 0.0

var fx: Array[Dictionary] = []
var tr_mat_c: StandardMaterial3D
var tracer_mats: Array[StandardMaterial3D] = []
var bullet_tmpl: Array[Node3D] = []
var flash_mat: StandardMaterial3D
var spark_mat: StandardMaterial3D
var brass_mat: StandardMaterial3D
var flash_cone: CylinderMesh
var flash_core: SphereMesh
var spark_mesh: SphereMesh
var smoke_mesh: SphereMesh

var sfx := {}
var engine_snd: AudioStreamPlayer
var skid_snd: AudioStreamPlayer
var step_t := 0.0
var scream_cd := 0.0
var crash_cd := 0.0

var ped_torso_mesh: BoxMesh
var ped_head_mesh: SphereMesh
var ped_leg_mesh: BoxMesh
var ped_arm_mesh: BoxMesh
var shirt_mats: Array[StandardMaterial3D] = []
var skin_mats: Array[StandardMaterial3D] = []
var pant_mat: StandardMaterial3D
var off_shirt: StandardMaterial3D
var off_pants: StandardMaterial3D
var ped_glbs: Array[String] = []
var glb_keep := {}

var sb_body: StyleBoxFlat
var sb_bezel: StyleBoxFlat
var sb_frame: StyleBoxFlat
var sb_notch: StyleBoxFlat
var sb_homebar: StyleBoxFlat
var sb_pill: StyleBoxFlat
var sb_btn: StyleBoxFlat
var sb_map: StyleBoxFlat
var sb_mini: StyleBoxFlat
var sb_mini_shadow: StyleBoxFlat
var sb_hp_bg: StyleBoxFlat
var sb_hp_fill: StyleBoxFlat
var sb_hp_shine: StyleBoxFlat
var apps = null
var traffic = null
var chase = null
var police_called := 0.0

var net = null
var menu = null
var menu_active := false
var menu_cam := 1
var cam_ease := 0.0
var cam_look := Vector3.ZERO
var net_client := false
var net_autostart := false
var menu_t := 0.0
var menu_checked := false
var prof := {}
var gset := {"pop": 1, "quality": 1, "fpscap": 1, "police": 1, "pvp": 1, "lan": 1, "sens": 1.0}
var skin_path := GLB_PATH
var player_ckey := "player"
var ped_count := 24
var ped_seq := 1
var is_passenger := false
var car_seat := -1
var last_attacker := 0
var remotes := {}
var puppet_peds := {}
var car_tpos := Vector3.ZERO
var car_tyaw := 0.0
var car_tspeed := 0.0
var car_tsteer := 0.0
var car_t_ok := false
var msg_edit: LineEdit
var sun_light: DirectionalLight3D

# ---- fire / weather / missions ----
var car_hp := 100.0
var car_warned := false
var car_wreck_t := 0.0
var car_fx_t := 0.0
var car_head: SpotLight3D
var car_fire_light: OmniLight3D
var fire_spots: Array[Dictionary] = []
var fire_mesh: SphereMesh
var cam_shake := 0.0
var world_env: Environment
var sky_mat: ShaderMaterial
var ground_mat: ShaderMaterial
var rain: GPUParticles3D
var rain_snd: AudioStreamPlayer
var day_t := 0.70      # start in the late afternoon
var night_k := 0.0
var rain_i := 0.0
var rain_target := 0.0
var weather_t := 70.0
var flash_t := 0.0
var lamp_mat: StandardMaterial3D
var lamp_spots: Array[Vector3] = []   # places that can receive a real warm light
var warm_lights: Array[OmniLight3D] = []
var warm_t := 0.0
var lamp_pool_mat: StandardMaterial3D
var bld_mats: Array[StandardMaterial3D] = []
var city_glass: ShaderMaterial
var city_glass_t: ShaderMaterial
var bld_mat_k: Array[float] = []
var mis_state := 0
var mis_type := 0
var mis_name := ""
var mis_reward := 0
var mis_dist := 0.0
var mis_time := 0.0
var mis_left := 0.0
var mis_cd := 45.0
var mis_offer_t := 0.0
var mis_pick := Vector2.ZERO
var mis_drop := Vector2.ZERO
var gun_free := false
var punch_dur := 0.3
var punch_kind := 0
var punch_i := 0
var punch_idle := 9.0
var punch_pending := false
var punch_hit_t := 0.0
var soft_tex: ImageTexture
var quad_mesh: QuadMesh
var hit_marker_t := 0.0
var vig_tex: GradientTexture2D
var car_bb := AABB()
var doors: Array[Node3D] = [null, null]
var door_open: Array[float] = [0.0, 0.0]
var door_tgt: Array[float] = [0.0, 0.0]
var scene_di := 0
var trunk_pivot: Node3D
var trunk_bay: MeshInstance3D
var trunk_open := 0.0
var trunk_target := 0.0
var bag_node: Node3D
var bag_carried := false
var supply_cd := 0.0
var fp_dash: Node3D
var fp_wheel: MeshInstance3D
var fp_view := false
var near_trunk := false
var scene_kind := 0
var scene_ph := 0
var scene_t := 0.0
var scene_ik_r := false
var scene_ik_l := false
var scene_lunge := 0.0
var left_id := -1
var right_id := -1
var gas_id := -1
var rev_id := -1
var radio_i := 0
var radio_snd: AudioStreamPlayer
var radio_cache := {}
var radio_names := ["OFF", "ASH FM", "LOS CITY NIGHTS", "RETRO WAVE", "BASS CITY"]


func _ready() -> void:
	randomize()
	_load_profile()
	suffix_re.compile("[_.]\\d{3}$")
	_init_assets()
	_load_anim_sources()
	_build_sounds()
	_build_bullet_templates()
	_build_world()
	_build_city()
	_build_player()
	_build_car()
	_build_ui()
	_build_marker()
	_set_weapon(1, false)
	for i in ped_count:
		_spawn_ped()
	if DEBUG_OVERLAY:
		var ikt := "IK: YES" if (player_ik != null and player_ik.ok) else "IK: NO"
		var lgt := "LEGS: YES" if (player_ik != null and player_ik.legs_ok) else "LEGS: NO"
		var lines: Array[String] = []
		lines.append("%s | %s | HAND: %s | %s" % [ikt, lgt, hand_bone_name if hand_bone_name != "" else "NOT FOUND", char_scale_dbg])
		lines.append("ANIM FILES: %d | TRACKS: %d/%d" % [anim_files, anim_kept, anim_total])
		var st: Dictionary = anim_stats.get("player", {})
		for k in ["0_idle", "0_walk", "0_run"]:
			if st.has(k):
				lines.append("%s  %s" % [k, st[k]])
			else:
				lines.append("%s  MISSING" % k)
		var miss: Dictionary = anim_miss.get("player", {})
		if miss.has("0_walk") and not (miss["0_walk"] as Array).is_empty():
			lines.append("WALK MISS: " + ", ".join(PackedStringArray(miss["0_walk"])))
		if char_skeleton != null:
			var names: Array[String] = []
			for i in char_skeleton.get_bone_count():
				var bn := char_skeleton.get_bone_name(i)
				var lw := bn.to_lower()
				if (lw.contains("arm") or lw.contains("leg")) and names.size() < 4:
					names.append(bn)
			lines.append("CHAR BONES: " + ", ".join(PackedStringArray(names)))
		_toast("\n".join(PackedStringArray(lines)), 16.0)
	if ResourceLoader.exists("res://game/apps.gd"):
		var sc = load("res://game/apps.gd")
		if sc != null:
			apps = Node.new()
			apps.set_script(sc)
			apps.set("g", self)
			add_child(apps)
	if ResourceLoader.exists("res://game/traffic.gd"):
		var tsc = load("res://game/traffic.gd")
		if tsc != null:
			traffic = Node.new()
			traffic.set_script(tsc)
			traffic.set("g", self)
			add_child(traffic)
	if ResourceLoader.exists("res://game/chase.gd"):
		var csc = load("res://game/chase.gd")
		if csc != null:
			chase = Node.new()
			chase.set_script(csc)
			chase.set("g", self)
			add_child(chase)
	_init_net_menu()


# ---------------------------------------------------------------- helpers

func _mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m


func _unshaded(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	return m


func _additive(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = c
	return m


func _key_style(bg: Color, border: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(40)
	sb.border_color = border
	sb.set_border_width_all(3)
	sb.shadow_color = Color(0, 0, 0, 0.28)
	sb.shadow_size = 14
	sb.shadow_offset = Vector2(0, 6)
	return sb


func _glass_mat(tint_col: Color, tint: float, blur: float) -> ShaderMaterial:
	if glass_shader == null:
		glass_shader = Shader.new()
		glass_shader.code = """shader_type canvas_item;
uniform sampler2D screen_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec4 tint_col : source_color = vec4(0.97, 0.98, 1.0, 1.0);
uniform float tint : hint_range(0.0, 1.0) = 0.5;
uniform float blur : hint_range(0.0, 7.0) = 3.0;
void fragment() {
	vec3 bg = textureLod(screen_tex, SCREEN_UV, blur).rgb;
	float l = dot(bg, vec3(0.299, 0.587, 0.114));
	bg = mix(bg, vec3(l), 0.45);
	vec3 col = mix(bg, tint_col.rgb, tint);
	col += 0.05 - UV.y * 0.08;
	COLOR = vec4(col, 1.0);
}
"""
	var m := ShaderMaterial.new()
	m.shader = glass_shader
	m.set_shader_parameter("tint_col", tint_col)
	m.set_shader_parameter("tint", tint)
	m.set_shader_parameter("blur", blur)
	return m


func _vp() -> Vector2:
	return get_viewport().get_visible_rect().size


func _can_slide() -> bool:
	return not in_car and not in_heli and not near_car and not near_heli and speed > 5.5 and parkour.has_clips


func _jump_center() -> Vector2:
	if in_car and not is_passenger:
		return _vp() - Vector2(380, 385)
	return _vp() - Vector2(170, 170)


func _act_center() -> Vector2:
	if in_car and not is_passenger:
		return _vp() - Vector2(150, 465)
	return _vp() - Vector2(350, 130)


func _fire_center() -> Vector2:
	return _vp() - Vector2(170, 390)


func _wpn_center() -> Vector2:
	return _vp() - Vector2(370, 310)


func _phone_btn_center() -> Vector2:
	return Vector2(100, 110)


func _mini_rect() -> Rect2:
	var s := _vp()
	return Rect2(s.x - MINI_W - 64.0, 46.0, MINI_W, MINI_H)


func _big_rect() -> Rect2:
	var s := _vp()
	var d := s.y - 48.0
	return Rect2((s.x - d) / 2.0, 24.0, d, d)


func _close_rect() -> Rect2:
	return Rect2(_vp().x - 280.0, 30.0, 240.0, 90.0)


func _clear_rect() -> Rect2:
	return Rect2(_vp().x - 280.0, 140.0, 240.0, 90.0)


func _prect() -> Rect2:
	var s := _vp()
	var sz := Vector2(440.0, 900.0) * phone_scale
	var k := phone_t * phone_t * (3.0 - 2.0 * phone_t)
	var y := lerpf(s.y + 30.0, s.y - sz.y - 20.0, k)
	return Rect2(s.x * PHONE_X_FRAC - sz.x * 0.5, y, sz.x, sz.y)


func _wheel_pos(i: int) -> Vector2:
	var a := -PI * 0.5 + TAU * float(i) / float(WEAPONS.size())
	return _vp() * 0.5 + Vector2(cos(a), sin(a)) * 250.0


func _cur_yaw() -> float:
	if in_heli and heli != null:
		return heli.rotation.y
	if in_car:
		return car.rotation.y
	return model.rotation.y


func _txt(c: Control, t: String, p: Vector2, size: int, col: Color = Color.WHITE) -> void:
	c.draw_string(ThemeDB.fallback_font, p + Vector2(-150.0, size * 0.35), t, HORIZONTAL_ALIGNMENT_CENTER, 300, size, col)


func _toast(m: String, t: float = 2.5) -> void:
	toast_msg = m
	toast_t = t


func _box(pos: Vector3, size: Vector3, mat: Material, solid: bool) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	var mi := MeshInstance3D.new()
	mi.mesh = bm
	mi.material_override = mat
	if solid:
		var sb := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bx := BoxShape3D.new()
		bx.size = size
		cs.shape = bx
		sb.position = pos
		sb.add_child(mi)
		sb.add_child(cs)
		add_child(sb)
	else:
		mi.position = pos
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _boxm(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


func _spherem(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	return s


func _limb(parent: Node3D, pivot_pos: Vector3, r: float, h: float, mat: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	parent.add_child(pivot)
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = h
	_part(pivot, cm, Vector3(0, -h / 2.0, 0), mat)
	return pivot


func _pivot_mesh(parent: Node3D, pos: Vector3, mesh: Mesh, off_y: float, mat: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	_part(pivot, mesh, Vector3(0, -off_y, 0), mat)
	return pivot


func _nid(ix: int, iz: int) -> int:
	return (ix + 3) * 7 + (iz + 3)


func _node_for(p: Vector2) -> int:
	return _nid(clampi(roundi(p.x / BLOCK), -3, 3), clampi(roundi(p.y / BLOCK), -3, 3))


func _neighbors(ix: int, iz: int) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	if ix > -3:
		r.append(Vector2i(ix - 1, iz))
	if ix < 3:
		r.append(Vector2i(ix + 1, iz))
	if iz > -3:
		r.append(Vector2i(ix, iz - 1))
	if iz < 3:
		r.append(Vector2i(ix, iz + 1))
	return r


func _snap_to_road(w: Vector2) -> Vector2:
	var rx := clampf(roundf(w.x / BLOCK) * BLOCK, -ROAD_MAX, ROAD_MAX)
	var rz := clampf(roundf(w.y / BLOCK) * BLOCK, -ROAD_MAX, ROAD_MAX)
	if absf(w.x - rx) < absf(w.y - rz):
		return Vector2(rx, clampf(w.y, -ROAD_MAX, ROAD_MAX))
	return Vector2(clampf(w.x, -ROAD_MAX, ROAD_MAX), rz)


func _first(list: Array) -> String:
	for s in list:
		if String(s) != "":
			return String(s)
	return ""


func _init_assets() -> void:
	tr_mat_c = _additive(Color(1.0, 0.45, 0.25))
	for i in WEAPONS.size():
		tracer_mats.append(_additive(TRACER_COL[i]))
	flash_mat = _additive(Color(1.0, 0.8, 0.45, 0.95))
	spark_mat = _additive(Color(1.0, 0.8, 0.35))
	brass_mat = _mat(Color(0.85, 0.65, 0.2))
	brass_mat.metallic = 0.9
	brass_mat.roughness = 0.3
	flash_cone = CylinderMesh.new()
	flash_cone.top_radius = 0.0
	flash_cone.bottom_radius = 0.08
	flash_cone.height = 0.3
	flash_core = _spherem(0.07)
	spark_mesh = _spherem(0.022)
	smoke_mesh = _spherem(0.07)

	ped_torso_mesh = _boxm(Vector3(0.42, 0.6, 0.24))
	ped_head_mesh = _spherem(0.13)
	ped_leg_mesh = _boxm(Vector3(0.16, 0.85, 0.18))
	ped_arm_mesh = _boxm(Vector3(0.11, 0.55, 0.13))
	var shirts := [
		Color(0.8, 0.2, 0.2), Color(0.2, 0.5, 0.8), Color(0.9, 0.8, 0.2), Color(0.3, 0.7, 0.4),
		Color(0.7, 0.4, 0.8), Color(0.9, 0.5, 0.2), Color(0.85, 0.85, 0.85), Color(0.2, 0.2, 0.25)
	]
	for c in shirts:
		shirt_mats.append(_mat(c))
	for c in [Color(0.87, 0.67, 0.52), Color(0.65, 0.45, 0.32), Color(0.45, 0.3, 0.22)]:
		skin_mats.append(_mat(c))
	pant_mat = _mat(Color(0.15, 0.17, 0.25))
	off_shirt = _mat(Color(0.1, 0.18, 0.45))
	off_pants = _mat(Color(0.05, 0.07, 0.15))
	for i in range(1, PED_GLB_COUNT + 1):
		var path := "res://game/peds/ped%d.glb" % i
		if ResourceLoader.exists(path):
			ped_glbs.append(path)
	# load every model that can appear mid-fight now, not at the first gunshot
	for path in ped_glbs + [OFFICER_GLB_PATH, POLICE_GLB_PATH]:
		if ResourceLoader.exists(path):
			glb_keep[path] = load(path)

	# ---- شكل الهاتف (حواف سوداء رفيعة + إطار فضي + جزيرة) ----
	sb_body = StyleBoxFlat.new()
	sb_body.bg_color = Color(0.02, 0.02, 0.03)
	sb_body.set_corner_radius_all(66)
	sb_bezel = StyleBoxFlat.new()
	sb_bezel.draw_center = false
	sb_bezel.border_color = Color(0.02, 0.02, 0.03)
	sb_bezel.set_border_width_all(20)
	sb_bezel.set_corner_radius_all(66)
	sb_frame = StyleBoxFlat.new()
	sb_frame.draw_center = false
	sb_frame.border_color = Color(0.66, 0.67, 0.74)
	sb_frame.set_border_width_all(5)
	sb_frame.set_corner_radius_all(66)
	sb_notch = StyleBoxFlat.new()
	sb_notch.bg_color = Color(0.0, 0.0, 0.0)
	sb_notch.set_corner_radius_all(17)
	sb_homebar = StyleBoxFlat.new()
	sb_homebar.bg_color = Color(1, 1, 1, 0.85)
	sb_homebar.set_corner_radius_all(3)

	sb_pill = StyleBoxFlat.new()
	sb_pill.bg_color = Color(0.05, 0.06, 0.08, 0.7)
	sb_pill.set_corner_radius_all(22)
	sb_pill.border_color = Color(1, 1, 1, 0.8)
	sb_pill.set_border_width_all(2)
	sb_btn = StyleBoxFlat.new()
	sb_btn.bg_color = Color(1, 1, 1, 0.12)
	sb_btn.set_corner_radius_all(26)
	sb_btn.border_color = Color(1, 1, 1, 0.9)
	sb_btn.set_border_width_all(3)
	sb_map = StyleBoxFlat.new()
	sb_map.bg_color = Color(0.05, 0.06, 0.08, 0.96)
	sb_map.set_corner_radius_all(28)
	sb_map.border_color = Color(1, 1, 1, 0.9)
	sb_map.set_border_width_all(4)

	sb_key = _key_style(Color(1, 1, 1, 0.13), Color(1, 1, 1, 0.82))
	sb_key_dn = _key_style(Color(1, 1, 1, 0.32), Color(1, 1, 1, 1.0))
	sb_gas_dn = _key_style(Color(0.2, 0.85, 1.0, 0.42), Color(0.72, 0.96, 1.0, 1.0))
	sb_brk_dn = _key_style(Color(1.0, 0.3, 0.28, 0.42), Color(1.0, 0.78, 0.74, 1.0))
	sb_plate = StyleBoxFlat.new()
	sb_plate.bg_color = Color(1, 1, 1, 0.93)
	sb_plate.set_corner_radius_all(30)
	sb_plate.border_color = Color(1, 1, 1, 0.95)
	sb_plate.set_border_width_all(3)
	sb_plate.shadow_color = Color(0, 0, 0, 0.35)
	sb_plate.shadow_size = 28

	# ---- الخريطة المصغرة (دائرة زجاجية بيضاء شفافة) ----
	sb_mini = StyleBoxFlat.new()
	sb_mini.draw_center = false
	sb_mini.border_color = Color(0.16, 0.18, 0.24)
	sb_mini.set_border_width_all(4)
	sb_mini.set_corner_radius_all(26)
	sb_mini_shadow = StyleBoxFlat.new()
	sb_mini_shadow.bg_color = Color(0, 0, 0, 0.3)
	sb_mini_shadow.set_corner_radius_all(28)

	# ---- شريط الدم (أحمر) ----
	sb_hp_bg = StyleBoxFlat.new()
	sb_hp_bg.bg_color = Color(0.12, 0.02, 0.03, 0.75)
	sb_hp_bg.set_corner_radius_all(15)
	sb_hp_bg.border_color = Color(1, 1, 1, 0.9)
	sb_hp_bg.set_border_width_all(2)
	sb_hp_fill = StyleBoxFlat.new()
	sb_hp_fill.bg_color = Color(0.88, 0.08, 0.1)
	sb_hp_fill.set_corner_radius_all(11)
	sb_hp_shine = StyleBoxFlat.new()
	sb_hp_shine.bg_color = Color(1, 1, 1, 0.25)
	sb_hp_shine.set_corner_radius_all(3)


func _build_bullet_templates() -> void:
	bullet_tmpl.append(null)
	for i in range(1, WEAPONS.size()):
		var path := BULLET_DIR + String(WEAPON_FILES[i]) + ".glb"
		bullet_tmpl.append(_fit_glb(path, BULLET_GLB_YAW, BULLET_LEN, false, false))


# ---------------------------------------------------------------- glb helpers

func _collect_aabb(n: Node, xf: Transform3D, acc: Array) -> void:
	var t := xf
	if n is Node3D:
		t = xf * (n as Node3D).transform
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh != null:
			var a: AABB = t * mi.mesh.get_aabb()
			if acc.is_empty():
				acc.append(a)
			else:
				acc[0] = (acc[0] as AABB).merge(a)
	for c in n.get_children():
		_collect_aabb(c, t, acc)


func _fit_glb(path: String, yaw: float, target: float, by_height: bool, ground: bool) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var scn := glb_keep.get(path) as PackedScene
	if scn == null:
		scn = load(path) as PackedScene
		if scn == null:
			return null
		glb_keep[path] = scn   # stays in memory: no reload hitch when police or peds respawn
	var inst := scn.instantiate() as Node3D
	if inst == null:
		return null
	var acc: Array = []
	_collect_aabb(inst, Transform3D.IDENTITY, acc)
	var holder := Node3D.new()
	holder.add_child(inst)
	if acc.is_empty():
		return holder
	var bb: AABB = acc[0]
	var base_yaw := 0.0
	var len := bb.size.y
	if not by_height:
		len = bb.size.z
		if bb.size.x > bb.size.z:
			base_yaw = PI * 0.5
			len = bb.size.x
	var s := target / maxf(len, 0.001)
	var py := -bb.position.y
	if not ground:
		py = -(bb.position.y + bb.size.y * 0.5)
	inst.position = Vector3(-(bb.position.x + bb.size.x * 0.5), py, -(bb.position.z + bb.size.z * 0.5))
	holder.scale = Vector3.ONE * s
	holder.rotation.y = base_yaw + yaw
	return holder


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for c in n.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null


func _bone_range(sk: Skeleton3D, holder: Node3D) -> Vector2:
	var xf := Transform3D.IDENTITY
	var n: Node = sk
	var stop := holder.get_parent()
	while n != null and n != stop:
		if n is Node3D:
			xf = (n as Node3D).transform * xf
		n = n.get_parent()
	var mn := 1e9
	var mx := -1e9
	for i in sk.get_bone_count():
		var y := (xf * sk.get_bone_global_rest(i).origin).y
		mn = minf(mn, y)
		mx = maxf(mx, y)
	return Vector2(mn, mx)


func _fit_by_bones(holder: Node3D, sk: Skeleton3D, target_h: float) -> void:
	if sk == null:
		return
	var pad := 1.07
	for i in sk.get_bone_count():
		var l := sk.get_bone_name(i).to_lower()
		if l.contains("headtop") or l.contains("head_end") or l.contains("headend"):
			pad = 1.0
	var mm := _bone_range(sk, holder)
	var h := mm.y - mm.x
	if h < 0.0001:
		return
	holder.scale *= target_h / (h * pad)
	var mm2 := _bone_range(sk, holder)
	holder.position.y -= mm2.x


func _find_hand_bone(sk: Skeleton3D) -> String:
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		var l := n.to_lower()
		if not (l.contains("hand") or l.begins_with("wrist")):
			continue
		if l.contains("thumb") or l.contains("index") or l.contains("middle") or l.contains("ring") or l.contains("pinky") or l.contains("finger"):
			continue
		var right := l.contains("right") or l.ends_with("_r") or l.ends_with(".r") or l.contains("r_hand") or l.contains("hand_r") or l.contains("hand.r")
		if right:
			return n
	return ""


func _find_anim(ap: AnimationPlayer, keys: Array) -> String:
	for n in ap.get_animation_list():
		var l := String(n).to_lower()
		for k in keys:
			if l.contains(k):
				return String(n)
	return ""


func _set_loop(ap: AnimationPlayer, n: String) -> void:
	if n != "":
		ap.get_animation(n).loop_mode = Animation.LOOP_LINEAR


# ---------------------------------------------------------------- animations (FBX / GLB files)

func canon(n: String) -> String:
	var l := n.to_lower()
	if l.contains(":"):
		l = l.get_slice(":", l.get_slice_count(":") - 1)
	for pre in ["mixamorig", "bip001", "bip01", "def-", "def_", "cc_base_", "jnt_"]:
		l = l.replace(pre, "")
	l = suffix_re.sub(l, "")
	var side := ""
	if l.contains("left"):
		side = "l"
		l = l.replace("left", "")
	elif l.contains("right"):
		side = "r"
		l = l.replace("right", "")
	else:
		for suf in ["_l", ".l", "-l"]:
			if l.ends_with(suf):
				side = "l"
				l = l.trim_suffix(suf)
		for suf in ["_r", ".r", "-r"]:
			if l.ends_with(suf):
				side = "r"
				l = l.trim_suffix(suf)
	var o := ""
	for ch in l:
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			o += ch
	for pair in [["upperarm01", "arm"], ["lowerarm01", "forearm"], ["upperleg01", "upleg"], ["lowerleg01", "leg"], ["wrist", "hand"], ["upperarm", "arm"], ["lowerarm", "forearm"], ["clavicle", "shoulder"], ["pelvis", "hips"], ["thigh", "upleg"], ["upperleg", "upleg"], ["calf", "leg"], ["shin", "leg"], ["lowerleg", "leg"], ["spine01", "spine"], ["spine02", "spine1"], ["spine03", "spine2"], ["neck01", "neck"], ["toes", "toebase"], ["ball", "toebase"]]:
		if o == pair[0]:
			o = pair[1]
	return side + o


func _anim_parse(low: String) -> Array:
	if low.contains("guard") or low.contains("boxing_idle") or low.contains("fight_idle"):
		return [0, "guard"]
	if low.contains("uppercut"):
		return [0, "upper"]
	if low.contains("hook"):
		return [0, "hook"]
	if low.contains("cross"):
		return [0, "cross"]
	if low.contains("jab") or low.contains("punch"):
		return [0, "jab"]
	var skip := ["crouch", "offset", "d90", "u90", "root_motion", "bwd", "back", "left", "right", "strafe", "turn"]
	for s in skip:
		if low.contains(s):
			return []
	var widx := 0
	for i in range(1, WEAPONS.size()):
		for tag in WEAPON_ANIM_TAGS[i]:
			if low.contains(String(tag)):
				widx = i
	if low.contains("phone") or low.contains("call") or low.contains("text"):
		widx = 9
	var base := ""
	if low.contains("raise") or low.contains("draw") or low.contains("equip") or low.contains("unholster"):
		base = "raise"
	elif low.contains("fire") or low.contains("shoot"):
		base = "fire"
	elif low.contains("aim"):
		base = "aim"
	elif low.contains("idle"):
		base = "idle"
	elif low.contains("jump") or low.contains("fall"):
		base = "jump"
	elif low.contains("sprint") or low.contains("run") or low.contains("jog"):
		base = "run"
	elif low.contains("walk"):
		base = "walk"
	if base == "" and widx == 9:
		base = "raise"
	if base == "" and widx > 0:
		base = "aim"
	if base == "":
		return []
	return [widx, base]


func _load_anim_sources() -> void:
	var da := DirAccess.open(ANIM_DIR)
	if da == null:
		return
	var seen := {}
	for f in da.get_files():
		var fn := String(f)
		if fn.ends_with(".import"):
			fn = fn.trim_suffix(".import")
		elif fn.ends_with(".remap"):
			fn = fn.trim_suffix(".remap")
		var low := fn.to_lower()
		if not (low.ends_with(".fbx") or low.ends_with(".glb") or low.ends_with(".gltf")):
			continue
		if seen.has(fn):
			continue
		seen[fn] = true
		var parsed := _anim_parse(low)
		if parsed.is_empty():
			continue
		var key := "%d_%s" % [parsed[0], parsed[1]]
		if anim_src.has(key):
			continue
		var scn := load(ANIM_DIR + fn) as PackedScene
		if scn == null:
			continue
		var inst := scn.instantiate()
		var src := inst.find_child("AnimationPlayer", true, false) as AnimationPlayer
		if src != null:
			var best: Animation = null
			for n in src.get_animation_list():
				if String(n) == "RESET":
					continue
				var a := src.get_animation(n)
				if best == null or a.length > best.length:
					best = a
			if best != null:
				anim_src[key] = best
				anim_files += 1
				var ssk := _find_skeleton(inst)
				if ssk != null:
					anim_rest[key] = _capture_rest(ssk, inst)
		inst.free()


# ---- rest pose data: lets us retarget animations between skeletons with different bone axes
func _chain_rot(n: Node, top: Node) -> Quaternion:
	var q := Quaternion.IDENTITY
	var cur := n
	while cur != null:
		if cur is Node3D:
			q = (cur as Node3D).transform.basis.orthonormalized().get_rotation_quaternion() * q
		if cur == top:
			break
		cur = cur.get_parent()
	return q


func _capture_rest(sk: Skeleton3D, top: Node) -> Dictionary:
	return {"rot": _chain_rot(sk, top), "full": _rest_data(sk, top)}


func _retarget(ap: AnimationPlayer, sk: Skeleton3D, ckey: String, top: Node = null) -> Dictionary:
	var result := {}
	if sk == null or anim_src.is_empty():
		return result
	if not ap.has_animation_library(""):
		ap.add_animation_library("", AnimationLibrary.new())
	var lib := ap.get_animation_library("")
	if anim_cache.has(ckey):
		var cached: Dictionary = anim_cache[ckey]
		for k in cached.keys():
			lib.add_animation("x_" + String(k), cached[k])
			result[k] = "x_" + String(k)
		return result

	var base := ap.get_node(ap.root_node)
	if top == null:
		top = base
	var sk_path := str(base.get_path_to(sk))
	var bone_map := {}
	var hips_i := -1
	for i in sk.get_bone_count():
		var bn := sk.get_bone_name(i)
		var cn := canon(bn)
		bone_map[cn] = bn
		if cn == "hips" and hips_i < 0:
			hips_i = i

	# Only the ROOT (hips) needs a frame fix: children copy 1:1, the hips are re-based
	# on the idle pose so the character stands upright whatever the export axes were.
	var trot := _chain_rot(sk, top)
	var tpar := trot
	var t_hips_loc := Quaternion.IDENTITY
	if hips_i >= 0:
		t_hips_loc = sk.get_bone_rest(hips_i).basis.orthonormalized().get_rotation_quaternion()
		var par := sk.get_bone_parent(hips_i)
		if par >= 0:
			tpar = trot * sk.get_bone_global_rest(par).basis.orthonormalized().get_rotation_quaternion()
	var q0 := Quaternion.IDENTITY
	var have_q0 := false
	var idle_a: Animation = anim_src.get("0_idle", null)
	if idle_a == null:
		for kk in anim_src.keys():
			idle_a = anim_src[kk]
			break
	if idle_a != null:
		for ti in idle_a.get_track_count():
			if idle_a.track_get_type(ti) != Animation.TYPE_ROTATION_3D:
				continue
			var ptp := idle_a.track_get_path(ti)
			if ptp.get_subname_count() > 0 and canon(ptp.get_subname(0)) == "hips":
				q0 = idle_a.rotation_track_interpolate(ti, 0.0)
				have_q0 = true
				break

	var tdata := _rest_data(sk, top)
	var sdata := {}
	for kk0 in anim_rest.keys():
		sdata = (anim_rest[kk0] as Dictionary).get("full", {})
		break
	var generic := _needs_generic(sdata, tdata)
	var store := {}
	var flags := {}
	var stats := {}
	var misses := {}
	for k in anim_src.keys():
		var anim := (anim_src[k] as Animation).duplicate() as Animation
		var srest: Dictionary = anim_rest.get(k, {})
		var srot: Quaternion = srest.get("rot", Quaternion.IDENTITY)
		var sfull: Dictionary = srest.get("full", {})
		var tot := anim.get_track_count()
		var arm_n := 0
		var leg_n := 0
		var miss: Array = []
		for t in range(tot - 1, -1, -1):
			var ttype := anim.track_get_type(t)
			var tp := anim.track_get_path(t)
			if ttype != Animation.TYPE_ROTATION_3D or tp.get_subname_count() == 0:
				anim.remove_track(t)
				continue
			var raw := tp.get_subname(0)
			var nb := canon(raw)
			if not bone_map.has(nb):
				if miss.size() < 4:
					miss.append(raw)
				anim.remove_track(t)
				continue
			if nb in ["rarm", "larm", "rforearm", "lforearm"]:
				arm_n += 1
			elif nb in ["rupleg", "lupleg", "rleg", "lleg"]:
				leg_n += 1
			if generic:
				_retarget_track(anim, t, nb, sfull, tdata)
			elif nb == "hips" and have_q0 and hips_i >= 0:
				for ki in anim.track_get_key_count(t):
					var qv: Quaternion = anim.track_get_key_value(t, ki)
					var w := srot * qv * q0.inverse() * srot.inverse()
					anim.track_set_key_value(t, ki, (tpar.inverse() * w * tpar * t_hips_loc).normalized())
			anim.track_set_path(t, NodePath(sk_path + ":" + String(bone_map[nb])))
		var kept := anim.get_track_count()
		var arms := arm_n >= 2
		var legs := leg_n >= 2
		stats[k] = "%d/%d A:%s L:%s%s" % [kept, tot, "Y" if arms else "N", "Y" if legs else "N", " GEN" if generic else ""]
		misses[k] = miss
		if ckey.begins_with("player"):
			anim_total += tot
			anim_kept += kept
		if kept < 6:
			continue
		var base_name := String(k).get_slice("_", 1)
		var looped := base_name in ["idle", "aim", "walk", "run", "guard"]
		anim.loop_mode = Animation.LOOP_LINEAR if looped else Animation.LOOP_NONE
		var aname := "x_" + String(k)
		lib.add_animation(aname, anim)
		store[k] = anim
		flags[aname] = [arms, legs]
		result[k] = aname
	anim_cache[ckey] = store
	anim_flags[ckey] = flags
	anim_stats[ckey] = stats
	anim_miss[ckey] = misses
	return result


func _flags(ckey: String, aname: String) -> Array:
	if aname == "":
		return [false, false]
	var d: Dictionary = anim_flags.get(ckey, {})
	if d.has(aname):
		return d[aname]
	return [true, true]


func _wa(w: int, base: String) -> String:
	return String(weapon_anims.get("%d_%s" % [w, base], ""))


func _any(base: String) -> String:
	for i in range(1, WEAPONS.size()):
		var n := _wa(i, base)
		if n != "":
			return n
	return ""


func _wx(w: int, base: String) -> String:
	return _first([_wa(w, base), _wa(0, base), _any(base)])


func _setup_anim(p: Ped, root: Node3D, ckey: String) -> void:
	p.ckey = ckey
	var sk := _find_skeleton(root)
	_fit_by_bones(root, sk, 1.8)
	p.anim = root.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if p.anim == null and sk != null:
		p.anim = AnimationPlayer.new()
		root.add_child(p.anim)
	if p.anim == null:
		return
	if sk != null and p.anim.has_animation("ash_walk"):
		_setup_sabak(p, sk)
		return
	p.a_walk = _find_anim(p.anim, ["walk"])
	p.a_run = _find_anim(p.anim, ["run", "sprint", "jog"])
	p.a_idle = _find_anim(p.anim, ["idle", "stand"])
	_set_loop(p.anim, p.a_walk)
	_set_loop(p.anim, p.a_run)
	_set_loop(p.anim, p.a_idle)
	var res := _retarget(p.anim, sk, ckey, root.get_child(0) if root.get_child_count() > 0 else root)
	if not res.is_empty():
		p.anims = res
		var g := String(res.get("0_idle", ""))
		if g != "":
			p.a_idle = g
		g = String(res.get("0_walk", ""))
		if g != "":
			p.a_walk = g
		g = String(res.get("0_run", ""))
		if g != "":
			p.a_run = g
	if p.a_run == "":
		p.a_run = p.a_walk
	p.anim_ok = p.a_idle != "" or p.a_walk != ""
	if sk != null:
		var ik := ArmIK.new()
		sk.add_child(ik)
		ik.setup(sk)
		p.ik = ik
		if p is Officer:
			_give_gun(p, sk)


# Sabak characters: clips are already authored on their own skeleton, so no retargeting
const SABAK_WALK_SPEED := 1.6   # m/s each clip was built for (measured by the engine)
const SABAK_JOG_SPEED := 3.3
const SABAK_RUN_SPEED := 6.0


func _setup_sabak(p: Ped, sk: Skeleton3D) -> void:
	p.sabak = true
	p.a_walk = "ash_walk"
	p.a_jog = "ash_jog"
	p.a_run = "ash_run"
	p.a_idle = "idle_calm"
	p.a_aim = "aim_pistol"
	for n in [p.a_walk, p.a_jog, p.a_run, p.a_idle, p.a_aim]:
		_set_loop(p.anim, n)
	p.anim_ok = true
	var ik := ArmIK.new()
	sk.add_child(ik)
	ik.setup(sk)
	p.ik = ik
	if p is Officer:
		_give_gun(p, sk)
	# desynchronise the crowd
	p.anim.play(p.a_idle)
	p.anim.seek(randf() * 2.0, true)


# picks the gait that matches the ground speed and scales playback so feet do not slide
func _sabak_move(p: Ped, spd: float) -> void:
	var want := p.a_walk
	var ref := SABAK_WALK_SPEED
	if spd > 4.6:
		want = p.a_run
		ref = SABAK_RUN_SPEED
	elif spd > 2.4:
		want = p.a_jog
		ref = SABAK_JOG_SPEED
	_ped_play(p, want)
	p.anim.speed_scale = spd / ref


# model-space rotation of a bone at the start of a clip
func _clip_bone_rot(clip: Animation, sk: Skeleton3D, bone: int) -> Quaternion:
	var out := Quaternion.IDENTITY
	var i := bone
	while i >= 0:
		var local := sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion()
		for t in clip.get_track_count():
			var path := clip.track_get_path(t)
			if clip.track_get_type(t) == Animation.TYPE_ROTATION_3D and path.get_subname_count() > 0 and String(path.get_subname(0)) == sk.get_bone_name(i):
				local = clip.rotation_track_interpolate(t, 0.0)
				break
		out = local * out
		i = sk.get_bone_parent(i)
	return out.normalized()


func _give_gun(p: Ped, sk: Skeleton3D) -> void:
	var hb := _find_hand_bone(sk)
	if hb == "":
		return
	var att := BoneAttachment3D.new()
	sk.add_child(att)
	att.bone_name = hb
	var holder := Node3D.new()
	holder.rotation_degrees = Vector3(90, 0, 0)
	att.add_child(holder)
	if p.sabak and p.anim != null:
		# keep the barrel level and pointing forward in the aim pose (model space +Z).
		# The character is not in the tree yet, so the pose is read from the clip tracks.
		var hinv := _clip_bone_rot(p.anim.get_animation(p.a_aim), sk, sk.find_bone(hb)).inverse()
		holder.basis = Basis.looking_at(hinv * Vector3(0, 0, 1), hinv * Vector3.UP)
		holder.position = hinv * Vector3(0.03, 0.0, 0.07)
	holder.add_child(WeaponRig.make(1))
	p.prop = holder
	p.prop_par = att


func _ped_play(p: Ped, want: String) -> void:
	if p.anim == null or want == "" or want == p.a_cur:
		return
	p.a_cur = want
	p.anim.play(want, 0.2)


# ---------------------------------------------------------------- sounds (synth + optional files)

func _wav(samples: PackedFloat32Array, rate: int, loop: bool) -> AudioStreamWAV:
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 30000.0))
	w.data = bytes
	if loop:
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = samples.size()
	return w


func _synth_shot(dur: float, vol: float, cutoff: float, dscale: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(dur * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var a := clampf(cutoff / float(rate) * 2.0, 0.02, 0.95)
	for i in n:
		var t := float(i) / rate
		var noise := randf() * 2.0 - 1.0
		lp += (noise - lp) * a
		var env := exp(-t / (dur * dscale))
		var thump := sin(TAU * 70.0 * t) * exp(-t * 18.0) * 0.8
		var crack := noise * exp(-t * 90.0) * 0.6
		s[i] = (lp * env * 1.3 + thump + crack) * vol
	return _wav(s, rate, false)


func _synth_step() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.13 * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / rate
		lp += ((randf() * 2.0 - 1.0) - lp) * 0.18
		s[i] = (lp * exp(-t * 38.0) * 0.9 + sin(TAU * 95.0 * t) * exp(-t * 45.0) * 0.5) * 0.7
	return _wav(s, rate, false)


func _synth_crash() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.7 * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / rate
		lp += ((randf() * 2.0 - 1.0) - lp) * 0.35
		var ring := sin(TAU * 310.0 * t) * 0.25 + sin(TAU * 437.0 * t) * 0.2
		s[i] = (lp * exp(-t * 7.0) * 1.1 + sin(TAU * 52.0 * t) * exp(-t * 9.0) + ring * exp(-t * 6.0)) * 0.8
	return _wav(s, rate, false)


func _synth_scream() -> AudioStreamWAV:
	var rate := 22050
	var dur := 0.8
	var n := int(dur * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / rate
		var f := 620.0 + 380.0 * sin(t * 5.0) + 260.0 * t
		ph += TAU * f / rate
		var env := pow(sin(PI * t / dur), 0.6)
		var v := sin(ph) + 0.5 * sin(ph * 2.0) + 0.3 * sin(ph * 3.0) + (randf() * 2.0 - 1.0) * 0.12
		s[i] = v * env * 0.3
	return _wav(s, rate, false)


func _synth_siren() -> AudioStreamWAV:
	var rate := 22050
	var dur := 1.6
	var n := int(dur * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	var ph := 0.0
	for i in n:
		var t := float(i) / rate
		var f := 760.0 + 420.0 * (0.5 - 0.5 * cos(TAU * t / dur))
		ph += TAU * f / rate
		s[i] = (sin(ph) + 0.35 * sin(ph * 3.0) + 0.15 * sin(ph * 5.0)) * 0.3
	return _wav(s, rate, true)


func _synth_engine() -> AudioStreamWAV:
	var rate := 22050
	var n := rate
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / rate
		var v := 0.0
		for k in range(1, 7):
			v += sin(TAU * 55.0 * float(k) * t) / float(k)
		lp += ((randf() * 2.0 - 1.0) - lp) * 0.1
		var am := 0.75 + 0.25 * sin(TAU * 11.0 * t)
		s[i] = (v * 0.28 * am + lp * 0.07)
	return _wav(s, rate, true)


func _synth_heli() -> AudioStreamWAV:
	var rate := 22050
	var n := rate
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / rate
		lp += ((randf() * 2.0 - 1.0) - lp) * 0.08
		var chop := pow(absf(sin(PI * 12.0 * t)), 3.0)
		s[i] = (lp * chop * 1.4 + sin(TAU * 38.0 * t) * 0.18 * chop) * 0.7
	return _wav(s, rate, true)


func _synth_skid() -> AudioStreamWAV:
	var rate := 22050
	var n := rate
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	for i in n:
		var x := randf() * 2.0 - 1.0
		lp += (x - lp) * 0.25
		s[i] = (x - lp) * 0.35
	return _wav(s, rate, true)


func _synth_click(count: int) -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.55 * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	for c in count:
		var start := int(float(c) * 0.28 * rate)
		for i in range(0, int(0.02 * rate)):
			if start + i < n:
				s[start + i] = (randf() * 2.0 - 1.0) * exp(-float(i) / (0.004 * rate)) * 0.8
	return _wav(s, rate, false)


func _synth_door(closing: bool) -> AudioStreamWAV:
	var rate := 22050
	var dur := 0.34 if closing else 0.24
	var n := int(dur * float(rate))
	var sm := PackedFloat32Array()
	sm.resize(n)
	var lp := 0.0
	for i in n:
		var t := float(i) / float(rate)
		var nz := randf() * 2.0 - 1.0
		var v := 0.0
		if closing:
			lp += (nz - lp) * 0.16
			v = lp * exp(-t / 0.05) * 1.3 + sin(TAU * 68.0 * t) * exp(-t / 0.09) * 0.9
			if t > 0.08 and t < 0.11:
				v += (randf() * 2.0 - 1.0) * 0.5 * exp(-(t - 0.08) / 0.006)
		else:
			lp += (nz - lp) * 0.3
			v = nz * exp(-t / 0.004) * 0.7 + lp * exp(-t / 0.06) * 0.35 + sin(TAU * 110.0 * t) * exp(-t / 0.05) * 0.4
		sm[i] = v * 0.8
	return _wav(sm, rate, false)


func _synth_radio() -> AudioStreamWAV:
	var rate := 22050
	var n := int(0.4 * rate)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / rate
		var f := 1250.0 if t < 0.12 else (900.0 if t < 0.24 else 0.0)
		var tone := sin(TAU * f * t) * 0.35 if f > 0.0 else 0.0
		s[i] = tone + (randf() * 2.0 - 1.0) * 0.06 * exp(-t * 4.0)
	return _wav(s, rate, false)


func _make_loop(s: AudioStream) -> void:
	if s is AudioStreamWAV:
		var w := s as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * float(w.mix_rate))
	elif s is AudioStreamOggVorbis:
		(s as AudioStreamOggVorbis).loop = true
	elif s is AudioStreamMP3:
		(s as AudioStreamMP3).loop = true


func _load_sound_file(key: String) -> AudioStream:
	for ext in ["ogg", "wav", "mp3"]:
		var p := "%s%s.%s" % [SND_DIR, key, ext]
		if ResourceLoader.exists(p):
			var s := load(p) as AudioStream
			if s != null:
				if key in ["engine", "siren", "skid", "heli"]:
					_make_loop(s)
				return s
	return null


func _build_sounds() -> void:
	sfx["pistol"] = _synth_shot(0.28, 0.9, 1800.0, 0.35)
	sfx["smg"] = _synth_shot(0.18, 0.8, 2600.0, 0.5)
	sfx["shotgun"] = _synth_shot(0.55, 1.0, 900.0, 0.2)
	sfx["rifle"] = _synth_shot(0.4, 1.0, 1400.0, 0.25)
	sfx["step"] = _synth_step()
	sfx["crash"] = _synth_crash()
	sfx["scream"] = _synth_scream()
	sfx["siren"] = _synth_siren()
	sfx["engine"] = _synth_engine()
	sfx["skid"] = _synth_skid()
	sfx["heli"] = _synth_heli()
	sfx["reload"] = _synth_click(2)
	sfx["reload_pistol"] = sfx["reload"]
	sfx["reload_smg"] = sfx["reload"]
	sfx["reload_rifle"] = sfx["reload"]
	sfx["shell_insert"] = _synth_click(1)
	sfx["pump"] = _synth_click(2)
	sfx["dry"] = _synth_click(1)
	sfx["door_open"] = _synth_door(false)
	sfx["door_close"] = _synth_door(true)
	sfx["radio"] = _synth_radio()
	sfx["rain"] = _synth_rain()
	for k in sfx.keys():
		var f := _load_sound_file(String(k))
		if f != null:
			sfx[k] = f
	# extras that only play once their file exists
	for k in ["casing", "shell_drop", "impact", "draw"]:
		var f := _load_sound_file(k)
		if f != null:
			sfx[k] = f
	engine_snd = AudioStreamPlayer.new()
	engine_snd.stream = sfx["engine"]
	engine_snd.volume_db = -80.0
	add_child(engine_snd)
	skid_snd = AudioStreamPlayer.new()
	skid_snd.stream = sfx["skid"]
	skid_snd.volume_db = -12.0
	add_child(skid_snd)
	heli_snd = AudioStreamPlayer.new()
	heli_snd.stream = sfx["heli"]
	heli_snd.volume_db = -80.0
	add_child(heli_snd)
	rain_snd = AudioStreamPlayer.new()
	rain_snd.stream = sfx["rain"]
	rain_snd.volume_db = -80.0
	add_child(rain_snd)
	radio_snd = AudioStreamPlayer.new()
	radio_snd.volume_db = -10.0
	add_child(radio_snd)


func _sfx3d(key: String, pos: Vector3, vol_db: float = 0.0, pitch: float = 1.0, maxd: float = 140.0) -> void:
	if not sfx.has(key):
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = sfx[key]
	p.volume_db = vol_db
	p.pitch_scale = pitch
	p.max_distance = maxd
	p.unit_size = 12.0
	add_child(p)
	p.global_position = pos
	p.finished.connect(p.queue_free)
	p.play()


func _update_car_audio(delta: float, throttle: float, hb: bool, prev_speed: float) -> void:
	crash_cd = maxf(crash_cd - delta, 0.0)
	scream_cd = maxf(scream_cd - delta, 0.0)
	if in_car and engine_snd.stream != null:
		if not engine_snd.playing:
			engine_snd.play()
		var r := clampf(absf(car_speed) / CAR_MAX, 0.0, 1.0)
		engine_snd.pitch_scale = 0.65 + r * 1.9 + absf(throttle) * 0.15
		engine_snd.volume_db = -13.0 + absf(throttle) * 5.0 + r * 3.0
	elif engine_snd.playing:
		engine_snd.stop()
	var want_skid := in_car and hb and absf(car_speed) > 10.0
	if want_skid and not skid_snd.playing and skid_snd.stream != null:
		skid_snd.play()
	elif not want_skid and skid_snd.playing:
		skid_snd.stop()
	if prev_speed - car_speed > 9.0 and absf(prev_speed) > 10.0 and crash_cd <= 0.0:
		crash_cd = 0.8
		_sfx3d("crash", car.position, 2.0, randf_range(0.9, 1.1), 160.0)
		_car_damage((prev_speed - car_speed) * 1.4)


# ---------------------------------------------------------------- effects

func _fx_add(n: Node3D, life: float, g: float = 0.0, v: Vector3 = Vector3.ZERO, grav: float = 0.0, mat: StandardMaterial3D = null, a0: float = 1.0, spin: Vector3 = Vector3.ZERO, on_floor: bool = false) -> void:
	fx.append({"n": n, "t": life, "life": maxf(life, 0.001), "g": g, "v": v, "grav": grav, "mat": mat, "a0": a0, "spin": spin, "floor": on_floor})


func _update_fx(delta: float) -> void:
	for i in range(fx.size() - 1, -1, -1):
		var f: Dictionary = fx[i]
		var n: Node3D = f["n"]
		if not is_instance_valid(n):
			fx.remove_at(i)
			continue
		f["t"] = float(f["t"]) - delta
		var v: Vector3 = f["v"]
		var grav := float(f["grav"])
		if v != Vector3.ZERO or grav != 0.0:
			v.y -= grav * delta
			f["v"] = v
			n.position += v * delta
		var g := float(f["g"])
		if g > 0.0:
			n.scale += Vector3.ONE * g * delta
		var spin: Vector3 = f["spin"]
		if spin != Vector3.ZERO:
			n.rotation += spin * delta
		var m = f["mat"]
		if m != null:
			var c: Color = (m as StandardMaterial3D).albedo_color
			c.a = float(f["a0"]) * clampf(float(f["t"]) / float(f["life"]), 0.0, 1.0)
			(m as StandardMaterial3D).albedo_color = c
		var dead_fx := float(f["t"]) <= 0.0
		if bool(f["floor"]) and n.position.y < 0.03:
			dead_fx = true
		if dead_fx:
			n.queue_free()
			fx.remove_at(i)


func _tracer(from: Vector3, to: Vector3, widx: int, player_shot: bool) -> void:
	var d := to - from
	var l := d.length()
	if l < 0.05:
		return
	var dir := d / l
	var mi: Node3D
	var spd := BULLET_SPEED
	if player_shot and widx > 0 and bullet_tmpl[widx] != null:
		mi = bullet_tmpl[widx].duplicate() as Node3D
		spd = BULLET_GLB_SPEED
	else:
		var m := MeshInstance3D.new()
		m.mesh = _boxm(Vector3(0.012, 0.012, 1.2 if widx != 3 else 0.6))
		m.material_override = tracer_mats[widx] if player_shot else tr_mat_c
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi = m
		if player_shot and widx > 0 and widx != 3:
			var head := WeaponRig.ammo("round_" + String(WeaponRig.CASE[widx]))
			head.position.z = -0.62
			m.add_child(head)
	add_child(mi)
	mi.global_position = from
	var up := Vector3.UP
	if absf(dir.y) > 0.98:
		up = Vector3.RIGHT
	mi.look_at(from + dir, up)
	_fx_add(mi, maxf(l / spd, 0.03), 0.0, dir * spd)


func _muzzle_flash(pos: Vector3, dir: Vector3, size: float) -> void:
	var n := Node3D.new()
	add_child(n)
	n.global_position = pos
	var up := Vector3.UP
	if absf(dir.y) > 0.98:
		up = Vector3.RIGHT
	n.look_at(pos + dir, up)
	n.scale = Vector3.ONE * size
	var cone := MeshInstance3D.new()
	cone.mesh = flash_cone
	cone.material_override = flash_mat
	cone.rotation_degrees = Vector3(-90, 0, 0)
	cone.position = Vector3(0, 0, -0.15)
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(cone)
	var core := MeshInstance3D.new()
	core.mesh = flash_core
	core.material_override = flash_mat
	core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(core)
	for k in 3:
		var blade := MeshInstance3D.new()
		blade.mesh = _boxm(Vector3(0.012, 0.16, 0.05))
		blade.material_override = flash_mat
		blade.rotation_degrees.z = 60.0 * k + randf_range(-15, 15)
		blade.position.z = -0.05
		blade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(blade)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.72, 0.35)
	lamp.light_energy = 2.0
	lamp.omni_range = 6.0
	n.add_child(lamp)
	_fx_add(n, 0.05)


func _smoke(pos: Vector3, dir: Vector3, size: float, alpha: float) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.75, 0.75, 0.78, alpha)
	var mi := MeshInstance3D.new()
	mi.mesh = smoke_mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3.ONE * size
	_fx_add(mi, 0.7, size * 3.0, dir * 0.8 + Vector3(0, 0.5, 0), 0.0, m, alpha)


func _reload_sound() -> void:
	# the pump gun is loaded shell by shell, timed in _try_fire
	if cur_weapon != 3:
		_sfx3d("reload_" + String(WEAPON_FILES[cur_weapon]), player.position, -4.0)


func _eject_case() -> void:
	if cur_weapon < 1 or gun_node == null:
		return
	var rig := gun_visuals[cur_weapon] as WeaponRig
	var xf := gun_node.global_transform
	var case := WeaponRig.ammo("case_" + String(WeaponRig.CASE[cur_weapon]))
	add_child(case)
	case.global_transform = Transform3D(xf.basis.orthonormalized().scaled(Vector3.ONE * 1.3), xf * rig.mark("eject"))
	var v := xf.basis.x * randf_range(1.3, 2.3) + Vector3(0, randf_range(1.4, 2.4), 0) + xf.basis.z * randf_range(0.2, 0.8)
	var drop := "shell_drop" if cur_weapon == 3 else "casing"
	var lands := Vector3(player.position.x, 0.0, player.position.z) + xf.basis.x
	get_tree().create_timer(0.55).timeout.connect(func() -> void: _sfx3d(drop, lands, -10.0, randf_range(0.92, 1.08), 25.0))
	_fx_add(case, 1.6, 0.0, v, 12.0, null, 1.0, Vector3(randf_range(-18, 18), randf_range(-18, 18), randf_range(-18, 18)), true)


func _impact(pos: Vector3, normal: Vector3, soft: bool) -> void:
	var count := 2 if soft else 4
	for i in count:
		var mi := MeshInstance3D.new()
		mi.mesh = spark_mesh
		mi.material_override = spark_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.global_position = pos
		var v := normal * randf_range(2.0, 4.0) + Vector3(randf_range(-2, 2), randf_range(0.5, 2.5), randf_range(-2, 2))
		_fx_add(mi, 0.25, 0.0, v, 12.0)
	_smoke(pos + normal * 0.1, normal, 0.05 if soft else 0.09, 0.45)


# ---------------------------------------------------------------- world

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = load("res://game/sky.gdshader")
	sky.radiance_size = Sky.RADIANCE_SIZE_256
	sky.sky_material = sky_mat
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.15
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.14
	e.adjustment_saturation = 1.18
	e.glow_enabled = true
	e.glow_intensity = 0.45
	e.glow_bloom = 0.02
	e.glow_hdr_threshold = 1.1
	e.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	e.ambient_light_energy = 0.6
	e.fog_enabled = true
	e.fog_light_color = Color(0.7, 0.8, 0.9)
	e.fog_density = 0.0014
	e.fog_sky_affect = 0.35
	env.environment = e
	world_env = e
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	sun_light = sun
	sun.light_energy = 0.75
	sun.directional_shadow_max_distance = 140.0
	sun.directional_shadow_blend_splits = true
	sun.shadow_blur = 1.2
	add_child(sun)

	var ground := StaticBody3D.new()
	var gm := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(600, 600)
	gm.mesh = pm
	ground_mat = ShaderMaterial.new()
	ground_mat.shader = load("res://game/road.gdshader")
	ground_mat.set_shader_parameter("albedo_tex", CityBuilder._tex("asphalt_c"))
	ground_mat.set_shader_parameter("normal_tex", CityBuilder._tex("asphalt_n"))
	ground_mat.set_shader_parameter("rough_tex", CityBuilder._tex("asphalt_r"))
	gm.material_override = ground_mat
	var gc := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(600, 1, 600)
	gc.shape = bs
	gc.position.y = -0.5
	ground.add_child(gm)
	ground.add_child(gc)
	add_child(ground)
	_build_rain()


func _build_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var city := CityBuilder.new()
	city.setup(self)

	for i in range(-3, 3):
		for j in range(-3, 3):
			var c := Vector3(i * BLOCK + BLOCK / 2.0, 0, j * BLOCK + BLOCK / 2.0)
			city.sidewalk(c)
			block_rects.append(Rect2(c.x - 20.0, c.z - 20.0, 40.0, 40.0))
			for sx in [-10.0, 10.0]:
				for sz in [-10.0, 10.0]:
					var alley := i == 0 and j == 0   # the climbing alley keeps its walls
					if rng.randf() < 0.12 and not alley:
						continue
					var h := rng.randf_range(10.0, 45.0)
					if rng.randf() < 0.25:
						h = rng.randf_range(8.0, 12.0)
					if alley and sx > 0.0 and sz < 0.0:
						h = 7.6
					city.building(c + Vector3(sx, 0, sz), h)
					var roof_y := CityBuilder.GROUND_H + maxf(3.2, roundf((h - CityBuilder.GROUND_H) / 3.2) * 3.2)
					var sb := StaticBody3D.new()
					var cs := CollisionShape3D.new()
					var bx := BoxShape3D.new()
					bx.size = Vector3(17, roof_y, 17)
					cs.shape = bx
					sb.position = c + Vector3(sx, roof_y / 2.0, sz)
					sb.add_child(cs)
					add_child(sb)
					bld_rects.append(Rect2(c.x + sx - 8.5, c.z + sz - 8.5, 17.0, 17.0))
	_build_alley(city)
	city.commit()
	city_glass = city.mats["glass"]
	city_glass_t = city.mats["glass_t"]

	var line_mat := _mat(Color(0.72, 0.56, 0.16))
	for k in range(-3, 4):
		for off in [-0.17, 0.17]:
			_box(Vector3(k * BLOCK + off, 0.02, 0), Vector3(0.14, 0.02, 340), line_mat, false)
			_box(Vector3(0, 0.02, k * BLOCK + off), Vector3(340, 0.02, 0.14), line_mat, false)

	for ix in range(-3, 4):
		for iz in range(-3, 4):
			astar.add_point(_nid(ix, iz), Vector2(ix * BLOCK, iz * BLOCK))
	for ix in range(-3, 4):
		for iz in range(-3, 4):
			if ix < 3:
				astar.connect_points(_nid(ix, iz), _nid(ix + 1, iz))
			if iz < 3:
				astar.connect_points(_nid(ix, iz), _nid(ix, iz + 1))

	var pole_mat := _mat(Color(0.12, 0.12, 0.14))
	lamp_mat = StandardMaterial3D.new()
	lamp_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lamp_mat.albedo_color = Color(0.25, 0.25, 0.27)
	lamp_pool_mat = _additive(Color(1.0, 0.8, 0.45, 0.0))
	var pool_mesh := CylinderMesh.new()
	pool_mesh.top_radius = 5.5
	pool_mesh.bottom_radius = 5.5
	pool_mesh.height = 0.02
	for li in range(-3, 3):
		for lj in range(-3, 3):
			for corner in [7.2, 46.8]:
				var lp := Vector3(li * BLOCK + corner, 0.0, lj * BLOCK + corner)
				_box(lp + Vector3(0, 3.5, 0), Vector3(0.2, 7.0, 0.2), pole_mat, false)
				_box(lp + Vector3(0, 7.1, 0), Vector3(0.8, 0.25, 0.8), lamp_mat, false)
				lamp_spots.append(lp + Vector3(0, 6.6, 0))
				var pool := MeshInstance3D.new()
				pool.mesh = pool_mesh
				pool.material_override = lamp_pool_mat
				pool.position = lp + Vector3(0, 0.09, 0)
				pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(pool)

	var zebra := MultiMesh.new()
	zebra.transform_format = MultiMesh.TRANSFORM_3D
	var zlist: Array[Transform3D] = []
	for zi in range(-3, 4):
		for zj in range(-3, 4):
			var zc := Vector3(zi * BLOCK, 0.035, zj * BLOCK)
			for sgn in [-1.0, 1.0]:
				for zk in range(-2, 3):
					zlist.append(Transform3D(Basis.IDENTITY, zc + Vector3(sgn * 8.6, 0.0, zk * 2.4)))
					zlist.append(Transform3D(Basis(Vector3.UP, PI * 0.5), zc + Vector3(zk * 2.4, 0.0, sgn * 8.6)))
	zebra.mesh = _boxm(Vector3(3.0, 0.02, 0.9))
	zebra.instance_count = zlist.size()
	for zn in zlist.size():
		zebra.set_instance_transform(zn, zlist[zn])
	var zmi := MultiMeshInstance3D.new()
	zmi.multimesh = zebra
	zmi.material_override = _mat(Color(0.62, 0.62, 0.6))
	zmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(zmi)


func _build_marker() -> void:
	dest_marker = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.2
	cm.bottom_radius = 1.2
	cm.height = 120.0
	dest_marker.mesh = cm
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.78, 0.35, 1.0, 0.35)
	dest_marker.material_override = m
	dest_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dest_marker.visible = false
	add_child(dest_marker)


# ---------------------------------------------------------------- climbing alley

func _solid(city: CityBuilder, mat: String, c: Vector3, size: Vector3) -> void:
	city.box(mat, c, size)
	var sb := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = size
	cs.shape = bx
	sb.position = c
	sb.add_child(cs)
	add_child(sb)


## The 3 m passage between the two buildings nearest the start point.
func _build_alley(city: CityBuilder) -> void:
	parkour.setup(self)
	# high wall to climb
	_solid(city, "brick2", Vector3(27.0, 1.1, 14.0), Vector3(3.0, 2.2, 0.36))
	city.box("concrete", Vector3(27.0, 2.23, 14.0), Vector3(3.0, 0.08, 0.46))
	# low barrier to jump over
	_solid(city, "concrete", Vector3(27.0, 0.52, 18.5), Vector3(3.0, 1.04, 0.3))
	# wooden crates: a step up
	_solid(city, "wood", Vector3(26.1, 0.45, 23.4), Vector3(0.9, 0.9, 0.9))
	_solid(city, "wood", Vector3(26.0, 0.3, 22.4), Vector3(0.6, 0.6, 0.6))
	# ladder up the low building (its face is at x = 28.5)
	var top := 7.6
	for dz in [-0.3, 0.3]:
		city.box("rust", Vector3(28.38, (top + 1.0) * 0.5, 21.0 + dz), Vector3(0.06, top + 1.0, 0.06))
	var y := 0.35
	while y < top:
		city.box("rust", Vector3(28.38, y, 21.0), Vector3(0.05, 0.05, 0.62))
		y += 0.3
	parkour.ladders.append({"base": Vector3(28.4, 0.0, 21.0), "n": Vector3(-1, 0, 0), "top": top})
	_dress_alley(city)


## Painted walls, rubbish and warm doorway lamps in the passage.
func _dress_alley(city: CityBuilder) -> void:
	# solid painted ground floor on both sides of the passage
	city.box("p2", Vector3(25.53, 1.85, 17.0), Vector3(0.06, 3.7, 16.9))
	city.box("brick", Vector3(28.47, 1.85, 17.0), Vector3(0.06, 3.7, 16.9))
	city.box("concrete", Vector3(25.57, 3.74, 17.0), Vector3(0.14, 0.12, 16.9))
	city.box("concrete", Vector3(28.43, 3.74, 17.0), Vector3(0.14, 0.12, 16.9))
	var paint: Array[StandardMaterial3D] = []
	for i in 3:
		var mat := StandardMaterial3D.new()
		mat.albedo_texture = load("res://game/tex/street/graf%d.png" % i)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.75
		paint.append(mat)
	# x, z, width, which piece, facing
	for g in [[25.57, 11.2, 4.4, 0, 1.0], [25.57, 17.4, 4.0, 1, 1.0], [25.57, 22.8, 3.8, 2, 1.0],
			[28.43, 11.8, 4.0, 2, -1.0], [28.43, 16.6, 3.6, 0, -1.0]]:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(g[2], float(g[2]) * 0.5)
		q.mesh = qm
		q.material_override = paint[g[3]]
		q.position = Vector3(g[0], 1.45, g[1])
		q.rotation.y = PI * 0.5 * float(g[4])
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(q)
	# rubbish bags, bins and scraps along the walls
	var bag := _mat(Color(0.035, 0.035, 0.04))
	bag.roughness = 0.82
	var bin := _mat(Color(0.1, 0.16, 0.14))
	var lid := _mat(Color(0.06, 0.08, 0.08))
	var ball := SphereMesh.new()
	ball.radius = 0.5
	ball.height = 1.0
	ball.radial_segments = 10
	ball.rings = 6
	var rr := RandomNumberGenerator.new()
	rr.seed = 218
	for spot in [Vector2(25.95, 9.8), Vector2(28.05, 13.0), Vector2(25.95, 20.2)]:
		for k in 3:
			var mi := MeshInstance3D.new()
			mi.mesh = ball
			mi.material_override = bag
			var sz := rr.randf_range(0.45, 0.7)
			mi.scale = Vector3(sz, sz * rr.randf_range(0.7, 0.95), sz)
			mi.position = Vector3(spot.x + rr.randf_range(-0.12, 0.12), sz * 0.36, spot.y + (k - 1) * 0.42)
			mi.rotation = Vector3(rr.randf_range(-0.3, 0.3), rr.randf() * TAU, rr.randf_range(-0.3, 0.3))
			add_child(mi)
	for z in [15.6, 16.4]:
		_box(Vector3(28.05, 0.55, z), Vector3(0.6, 1.1, 0.68), bin, false)
		_box(Vector3(28.05, 1.13, z), Vector3(0.66, 0.08, 0.74), lid, false)
	var scraps := [_mat(Color(0.75, 0.73, 0.66)), _mat(Color(0.45, 0.32, 0.18)), _mat(Color(0.6, 0.1, 0.08))]
	for i in 90:
		var x := rr.randf_range(25.7, 28.3)
		if i % 3 != 0:
			x = rr.randf_range(25.65, 26.1) if i % 2 == 0 else rr.randf_range(27.9, 28.35)
		var sc := MeshInstance3D.new()
		sc.mesh = _boxm(Vector3(rr.randf_range(0.07, 0.22), 0.008, rr.randf_range(0.05, 0.16)))
		sc.material_override = scraps[rr.randi() % 3]
		sc.position = Vector3(x, 0.17, rr.randf_range(8.6, 25.4))
		sc.rotation.y = rr.randf() * TAU
		add_child(sc)
	# doorway lamps
	var bulb := StandardMaterial3D.new()
	bulb.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bulb.albedo_color = Color(1.0, 0.78, 0.45)
	for l in [Vector3(25.66, 3.2, 14.6), Vector3(28.34, 3.2, 19.2), Vector3(25.66, 3.2, 24.6), Vector3(28.34, 3.2, 9.6)]:
		_box(l, Vector3(0.16, 0.2, 0.3), bulb, false)
		lamp_spots.append(l + Vector3(0.35 if l.x < 27.0 else -0.35, -0.15, 0))


## Real warm light only where the player can see it: the few nearest lamps.
func _update_warm_lights(night: float, delta: float) -> void:
	if warm_lights.is_empty():
		for i in 5:
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.68, 0.34)
			l.omni_range = 12.0
			l.omni_attenuation = 1.2
			add_child(l)
			warm_lights.append(l)
	warm_t -= delta
	if warm_t > 0.0:
		return
	warm_t = 0.4
	var at := car.position if in_car else player.position
	var near := lamp_spots.duplicate()
	near.sort_custom(func(a: Vector3, b: Vector3) -> bool: return a.distance_squared_to(at) < b.distance_squared_to(at))
	for i in warm_lights.size():
		var l := warm_lights[i]
		l.visible = night > 0.05 and i < near.size()
		if l.visible:
			l.position = near[i]
			var doorway: bool = near[i].y < 4.0
			l.omni_range = 8.0 if doorway else 13.0
			l.light_energy = night * (1.3 if doorway else 2.6)


# ---------------------------------------------------------------- player

func _build_player() -> void:
	player = CharacterBody3D.new()
	player_col = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	player_col.shape = cap
	player_col.position.y = 0.9
	player.add_child(player_col)
	model = Node3D.new()
	player.add_child(model)
	player.position = Vector3(0, 0.1, 0)
	add_child(player)

	if ResourceLoader.exists(skin_path):
		_build_glb()
	else:
		_build_rig()

	_attach_holdables()

	cam = Camera3D.new()
	cam.far = 600.0
	cam.position = Vector3(0, 3, 6)
	add_child(cam)
	cam.current = true


func _build_rig() -> void:
	var skin := _mat(Color(0.87, 0.67, 0.52))
	var shirt := _mat(Color(0.15, 0.35, 0.7))
	var pants := _mat(Color(0.18, 0.18, 0.22))
	var shoe := _mat(Color(0.95, 0.95, 0.95))
	var dark := _mat(Color(0.05, 0.05, 0.05))

	hips = Node3D.new()
	hips.position.y = 0.95
	model.add_child(hips)
	torso = Node3D.new()
	hips.add_child(torso)

	_part(torso, _boxm(Vector3(0.5, 0.6, 0.28)), Vector3(0, 0.3, 0), shirt)
	_part(torso, _spherem(0.14), Vector3(0, 0.78, 0), skin)
	_part(torso, _boxm(Vector3(0.22, 0.05, 0.05)), Vector3(0, 0.8, -0.12), dark)

	arm_l = _limb(torso, Vector3(-0.33, 0.52, 0), 0.07, 0.55, shirt)
	arm_r = _limb(torso, Vector3(0.33, 0.52, 0), 0.07, 0.55, shirt)
	_part(arm_l, _spherem(0.07), Vector3(0, -0.56, 0), skin)
	_part(arm_r, _spherem(0.07), Vector3(0, -0.56, 0), skin)

	leg_l = _limb(hips, Vector3(-0.13, 0, 0), 0.09, 0.9, pants)
	leg_r = _limb(hips, Vector3(0.13, 0, 0), 0.09, 0.9, pants)
	_part(leg_l, _boxm(Vector3(0.16, 0.1, 0.3)), Vector3(0, -0.9, -0.05), shoe)
	_part(leg_r, _boxm(Vector3(0.16, 0.1, 0.3)), Vector3(0, -0.9, -0.05), shoe)


func _build_glb() -> void:
	var holder := _fit_glb(skin_path, GLB_YAW, CHAR_HEIGHT, true, true)
	if holder == null:
		_build_rig()
		return
	model.add_child(holder)
	char_skeleton = _find_skeleton(holder)
	if CHAR_SCALE_MANUAL > 0.0:
		holder.scale = Vector3.ONE * CHAR_SCALE_MANUAL
	else:
		_fit_by_bones(holder, char_skeleton, CHAR_HEIGHT)
	char_scale_dbg = "SCALE %.4f" % holder.scale.x
	if char_skeleton != null:
		player_ik = ArmIK.new()
		char_skeleton.add_child(player_ik)
		player_ik.setup(char_skeleton)
	anim_player = holder.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if anim_player == null and char_skeleton != null:
		anim_player = AnimationPlayer.new()
		holder.add_child(anim_player)
	if anim_player == null:
		return
	parkour.attach(anim_player, char_skeleton)
	a_idle = _find_anim(anim_player, ["idle"])
	a_walk = _find_anim(anim_player, ["walk"])
	a_run = _find_anim(anim_player, ["run", "sprint", "jog"])
	a_jump = _find_anim(anim_player, ["jump", "fall"])
	a_aim = _find_anim(anim_player, ["aim", "shoot", "fire", "pistol", "rifle", "gun"])
	for n in [a_idle, a_walk, a_run, a_aim]:
		_set_loop(anim_player, n)
	weapon_anims = _retarget(anim_player, char_skeleton, player_ckey, holder.get_child(0))
	var g := _wa(0, "idle")
	if g != "":
		a_idle = g
	g = _wa(0, "walk")
	if g != "":
		a_walk = g
	g = _wa(0, "run")
	if g != "":
		a_run = g
	g = _wa(0, "jump")
	if g != "":
		a_jump = g
	g = _wa(0, "aim")
	if g != "":
		a_aim = g
	if a_run == "":
		a_run = a_walk


func _attach_holdables() -> void:
	var parent: Node3D = model
	var pos := Vector3(0.25, 1.2, -0.3)
	var rot := Vector3.ZERO
	if char_skeleton != null:
		var hb := _find_hand_bone(char_skeleton)
		if hb != "":
			var att := BoneAttachment3D.new()
			char_skeleton.add_child(att)
			att.bone_name = hb
			parent = att
			pos = GUN_HAND_POS
			rot = GUN_HAND_ROT
			hand_scaled = true
			hand_bone_name = hb
	elif arm_r != null:
		parent = arm_r
		pos = Vector3(0, -0.52, 0)
		rot = Vector3(-90, 0, 0)
	hold_parent = parent

	gun_free = player_ik != null and player_ik.ok
	gun_node = Node3D.new()
	if gun_free:
		model.add_child(gun_node)
	else:
		gun_node.position = pos
		gun_node.rotation_degrees = rot
		parent.add_child(gun_node)
	gun_mesh = MeshInstance3D.new()
	gun_mesh.mesh = _boxm(Vector3(0.09, 0.14, 0.4))
	gun_mesh.material_override = _mat(Color(0.12, 0.12, 0.14))
	gun_node.add_child(gun_mesh)
	gun_visuals.append(null)
	for i in range(1, WEAPONS.size()):
		var gv := WeaponRig.make(i)
		gv.visible = false
		gun_node.add_child(gv)
		gun_visuals.append(gv)

	phone_node = Node3D.new()
	phone_node.position = PHONE_HAND_POS if hand_scaled else pos
	phone_node.rotation_degrees = PHONE_HAND_ROT if hand_scaled else rot
	phone_node.visible = false
	parent.add_child(phone_node)
	var pv := _fit_glb(PHONE_GLB_PATH, PHONE_GLB_YAW, 0.15, false, false)
	if pv != null:
		phone_node.add_child(pv)
	else:
		var pm := MeshInstance3D.new()
		pm.mesh = _boxm(Vector3(0.075, 0.15, 0.012))
		pm.material_override = _mat(Color(0.05, 0.05, 0.07))
		phone_node.add_child(pm)


func _fix_hold_scale() -> void:
	if not hand_scaled or hold_parent == null:
		return
	var ps := hold_parent.global_transform.basis.get_scale()
	if ps.x > 0.0001 and ps.y > 0.0001 and ps.z > 0.0001:
		var inv := Vector3(1.0 / ps.x, 1.0 / ps.y, 1.0 / ps.z)
		if not gun_free:
			gun_node.scale = inv
		phone_node.scale = inv


func _update_player_ik(delta: float) -> void:
	if player_ik == null:
		return
	if parkour.active():
		parkour.pose(player_ik)
		return
	player_ik.feet_w = 0.0
	if parkour.move != "":
		aim_t = 0.0
	var armed := aim_t > 0.0 and cur_weapon > 0 and not in_car and not in_heli and not dead and not phone_open
	var phone_hold := phone_open and not in_car and not in_heli and not dead
	var yaw := model.rotation.y
	player_ik.fwd = Vector3(-sin(yaw), 0.0, -cos(yaw))
	player_ik.side = Vector3(cos(yaw), 0.0, -sin(yaw))
	var fl := _flags(player_ckey, a_cur)
	var arms_ok: bool = fl[0]
	var legs_ok: bool = fl[1]
	var moving := speed > 0.5 and not in_car and not in_heli and not dead
	player_ik.swing = clampf(speed / MAX_SPEED, 0.12, 1.0)
	if anim_player != null and a_cur != "" and legs_ok and anim_player.is_playing():
		var ln := anim_player.current_animation_length
		if ln > 0.05:
			ik_phase = anim_player.current_animation_position / ln * TAU
	else:
		ik_phase += delta * TAU * (0.8 + speed * 0.2)
	player_ik.phase = ik_phase
	player_ik.grip_r = 0.0
	player_ik.grip_l = 0.0
	if not armed:
		player_ik.torso_yaw = lerpf(player_ik.torso_yaw, 0.0, 1.0 - exp(-10.0 * delta))
		player_ik.torso_pitch = 0.0

	var tr := 0.0
	var tl := 0.0
	var fighting := aim_t > 0.0 and cur_weapon == 0 and not in_car and not in_heli and not dead and not phone_open
	var lunge := 0.0
	if scene_kind != 0 and (scene_ik_r or scene_ik_l):
		tr = 1.0 if scene_ik_r else 0.0
		tl = 1.0 if scene_ik_l else 0.0
		player_ik.rmode = 5
		player_ik.lmode = 5
	elif armed:
		# the body squares up to where the camera aims
		model.rotation.y = cam_yaw if fp_view else lerp_angle(model.rotation.y, cam_yaw + leg_off, 1.0 - exp(-float(AIM_TURN[cur_weapon]) * delta))
		var shoulder := player.position + Vector3(0, 1.4, 0)
		var d := _aim_point(60.0) - shoulder
		if d.length() > 1.0:
			player_ik.aim_dir = player_ik.aim_dir.slerp(d.normalized(), 1.0 - exp(-14.0 * delta))
		if _gun_anim_on():
			_set_gun_free(false)
		else:
			_set_gun_free(true)
			if not _hold_pose(delta):
				player_ik.rmode = 1
				player_ik.lmode = 1 if cur_weapon >= 2 else 2
			tr = 1.0
			tl = 1.0
	elif fighting and not _fist_anim_on() and _fight_pose(delta):
		tr = 1.0
		tl = 1.0
		if punch_t > 0.0:
			lunge = sin(clampf(1.0 - punch_t / punch_dur, 0.0, 1.0) * PI) * 0.14
	elif phone_hold:
		var raising := phone_raise_t > 0.0 and _wa(9, "raise") != ""
		var has_anim := _wa(9, "idle") != "" or _wa(9, "walk") != ""
		if not raising and not has_anim:
			player_ik.rmode = 3
			tr = 1.0
	elif not arms_ok and not in_car and not in_heli and not dead:
		if moving:
			player_ik.rmode = 4
			player_ik.lmode = 4
		else:
			player_ik.rmode = 2
			player_ik.lmode = 2
		tr = 1.0
		tl = 1.0
	model.position = Vector3(-sin(yaw), 0.0, -cos(yaw)) * (lunge + scene_lunge)
	var look_src := aim_pitch if aim_blend > 0.5 else cam_pitch
	player_ik.head_pitch = -clampf(look_src - 0.08, -0.3, 0.75)
	player_ik.head_yaw = clampf(wrapf(cam_yaw - model.rotation.y, -PI, PI), -1.0, 1.0)
	player_ik.head_w = move_toward(player_ik.head_w, 0.0 if (in_car or in_heli or dead) else 1.0, delta * 5.0)
	player_ik.rw = move_toward(player_ik.rw, tr, delta * 6.0)
	player_ik.lw = move_toward(player_ik.lw, tl, delta * 6.0)
	var tgl := 1.0 if (moving and not legs_ok) else 0.0
	player_ik.leg_w = move_toward(player_ik.leg_w, tgl, delta * 6.0)


func _actors(delta: float) -> void:
	var all: Array = []
	all.append_array(officers)
	all.append_array(peds)
	var ppos := player.position
	for a in all:
		var p := a as Ped
		if p == null or not is_instance_valid(p) or p.ik == null:
			continue
		if p.position.distance_to(ppos) > 80.0:
			continue
		var ik := p.ik
		var off := p as Officer
		var aiming := off != null and off.aiming and not off.dead
		if p.prop != null and p.prop_par != null:
			var ps := p.prop_par.global_transform.basis.get_scale()
			if ps.x > 0.0001 and ps.y > 0.0001 and ps.z > 0.0001:
				p.prop.scale = Vector3(1.0 / ps.x, 1.0 / ps.y, 1.0 / ps.z)
			p.prop.visible = aiming
		if p.dead:
			ik.rw = move_toward(ik.rw, 0.0, delta * 6.0)
			ik.lw = ik.rw
			ik.leg_w = move_toward(ik.leg_w, 0.0, delta * 6.0)
			continue
		var yaw := p.rotation.y
		ik.fwd = Vector3(-sin(yaw), 0.0, -cos(yaw))
		ik.side = Vector3(cos(yaw), 0.0, -sin(yaw))
		var an := ""
		if p.anim != null:
			an = String(p.anim.current_animation)
		var fl := _flags(p.ckey, an)
		var arms_ok: bool = fl[0]
		var legs_ok: bool = fl[1]
		var spd_est := 0.0
		if off != null:
			spd_est = 6.5 if off.moving else 0.0
		else:
			spd_est = 5.8 if p.panic > 0.0 else 1.7
		p.walk_t += delta * TAU * (0.8 + spd_est * 0.2)
		ik.swing = clampf(spd_est / MAX_SPEED, 0.12, 1.0)
		ik.phase = p.walk_t
		var tr := 0.0
		if aiming and not (p.sabak and not off.moving):
			var tgt := car.position if in_car else player.position
			var chest := p.position + Vector3(0, 1.4, 0)
			ik.aim_dir = (tgt + Vector3(0, 1.1, 0) - chest).normalized()
			ik.rmode = 1
			ik.lmode = 1
			tr = 1.0
		elif not arms_ok:
			ik.rmode = 4 if spd_est > 0.5 else 2
			ik.lmode = ik.rmode
			tr = 1.0
		ik.rw = move_toward(ik.rw, tr, delta * 6.0)
		ik.lw = ik.rw
		var tgl := 1.0 if (spd_est > 0.5 and not legs_ok) else 0.0
		ik.leg_w = move_toward(ik.leg_w, tgl, delta * 6.0)


# ---------------------------------------------------------------- vehicles

func _build_car_procedural(vis: Node3D, paint_col: Color, police: bool, wheels_out: Array[Node3D]) -> Array:
	vis.scale = Vector3.ONE * CAR_SCALE
	var paint := _mat(paint_col)
	paint.metallic = 0.6
	paint.roughness = 0.35
	var glass := _mat(Color(0.08, 0.1, 0.14))
	glass.metallic = 0.8
	glass.roughness = 0.1
	var dark := _mat(Color(0.05, 0.05, 0.05))
	var hl := _mat(Color(1, 1, 0.85))
	hl.emission_enabled = true
	hl.emission = Color(1, 0.95, 0.7)
	hl.emission_energy_multiplier = 2.0
	var tl := _mat(Color(1, 0.1, 0.1))
	tl.emission_enabled = true
	tl.emission = Color(1, 0.05, 0.05)
	tl.emission_energy_multiplier = 1.5

	_part(vis, _boxm(Vector3(1.9, 0.55, 4.3)), Vector3(0, 0.62, 0), paint)
	_part(vis, _boxm(Vector3(1.65, 0.5, 2.1)), Vector3(0, 1.14, 0.35), glass)
	_part(vis, _boxm(Vector3(1.7, 0.06, 1.9)), Vector3(0, 1.42, 0.35), paint)
	_part(vis, _boxm(Vector3(1.95, 0.2, 0.2)), Vector3(0, 0.4, -2.15), dark)
	_part(vis, _boxm(Vector3(1.95, 0.2, 0.2)), Vector3(0, 0.4, 2.15), dark)
	for sx in [-0.65, 0.65]:
		_part(vis, _boxm(Vector3(0.4, 0.15, 0.08)), Vector3(sx, 0.72, -2.16), hl)
		_part(vis, _boxm(Vector3(0.4, 0.15, 0.08)), Vector3(sx, 0.72, 2.16), tl)

	var res: Array = []
	if police:
		_part(vis, _boxm(Vector3(1.92, 0.22, 2.4)), Vector3(0, 0.58, 0.2), dark)
		var ma := _mat(Color(1, 0.1, 0.1))
		ma.emission_enabled = true
		ma.emission = Color(1, 0.1, 0.1)
		ma.emission_energy_multiplier = 4.0
		var mb := _mat(Color(0.1, 0.2, 1))
		mb.emission_enabled = true
		mb.emission = Color(0.1, 0.25, 1)
		mb.emission_energy_multiplier = 0.2
		_part(vis, _boxm(Vector3(0.7, 0.14, 0.3)), Vector3(-0.38, 1.52, 0.35), ma)
		_part(vis, _boxm(Vector3(0.7, 0.14, 0.3)), Vector3(0.38, 1.52, 0.35), mb)
		res.append(ma)
		res.append(mb)

	var wpos := [
		Vector3(-1.0, 0.38, -1.35), Vector3(1.0, 0.38, -1.35),
		Vector3(-1.0, 0.38, 1.35), Vector3(1.0, 0.38, 1.35)
	]
	for wp in wpos:
		var pivot := Node3D.new()
		pivot.position = wp
		vis.add_child(pivot)
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.38
		cyl.bottom_radius = 0.38
		cyl.height = 0.3
		var mi := MeshInstance3D.new()
		mi.mesh = cyl
		mi.material_override = dark
		mi.rotation_degrees = Vector3(0, 0, 90)
		pivot.add_child(mi)
		wheels_out.append(pivot)
	return res


func _build_car() -> void:
	car = CharacterBody3D.new()
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.4, 1.6, CAR_LENGTH - 0.4)
	col.shape = bx
	col.position.y = 0.9
	car.add_child(col)
	car_visual = Node3D.new()
	car.add_child(car_visual)

	var holder := _fit_glb(CAR_GLB_PATH, CAR_GLB_YAW, CAR_LENGTH, false, true)
	if holder != null:
		car_visual.add_child(holder)
	else:
		_build_car_procedural(car_visual, Color(0.8, 0.08, 0.08), false, car_wheels)

	car.position = Vector3(5, 0.1, -9)
	add_child(car)
	_build_car_lights()
	_build_car_extras()


func _make_cop() -> Cop:
	police.setup(self)
	var c := Cop.new()
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.3, 1.5, POLICE_LENGTH - 0.5)
	col.shape = bx
	col.position.y = 0.85
	c.add_child(col)
	var vis := Node3D.new()
	c.add_child(vis)
	var holder := _fit_glb(POLICE_GLB_PATH, POLICE_GLB_YAW, POLICE_LENGTH, false, true)
	if holder != null:
		vis.add_child(holder)
	else:
		var tmp: Array[Node3D] = []
		var lights := _build_car_procedural(vis, Color(0.92, 0.92, 0.95), true, tmp)
		if lights.size() >= 2:
			c.mat_a = lights[0]
			c.mat_b = lights[1]
	if sfx.has("siren"):
		c.siren = AudioStreamPlayer3D.new()
		c.siren.stream = sfx["siren"]
		c.siren.max_distance = 220.0
		c.siren.unit_size = 25.0
		c.siren.volume_db = -4.0
		c.add_child(c.siren)
	if holder != null:
		police.dress(c, holder)
	return c


# ---------------------------------------------------------------- helicopter

func _build_heli() -> void:
	heli = CharacterBody3D.new()
	var col := CollisionShape3D.new()
	var bx := BoxShape3D.new()
	bx.size = Vector3(2.6, 2.4, 6.0)
	col.shape = bx
	col.position = Vector3(0, 1.2, 0.8)
	heli.add_child(col)
	heli_vis = Node3D.new()
	heli.add_child(heli_vis)

	var paint := _mat(Color(0.12, 0.22, 0.6))
	paint.metallic = 0.5
	paint.roughness = 0.35
	var glass := _mat(Color(0.55, 0.78, 0.95, 0.55))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.6
	glass.roughness = 0.1
	var dark := _mat(Color(0.06, 0.06, 0.07))
	var white := _mat(Color(0.92, 0.92, 0.95))

	var body := _part(heli_vis, _spherem(1.25), Vector3(0, 1.55, 0.0), paint)
	body.scale = Vector3(1.0, 0.95, 1.55)
	var cock := _part(heli_vis, _spherem(1.0), Vector3(0, 1.7, -1.15), glass)
	cock.scale = Vector3(0.95, 0.8, 1.0)
	_part(heli_vis, _boxm(Vector3(0.4, 0.4, 3.8)), Vector3(0, 1.9, 3.0), paint)
	_part(heli_vis, _boxm(Vector3(0.1, 1.2, 0.7)), Vector3(0, 2.45, 4.7), white)

	heli_tail = Node3D.new()
	heli_tail.position = Vector3(0.22, 2.5, 4.7)
	heli_vis.add_child(heli_tail)
	_part(heli_tail, _boxm(Vector3(0.05, 1.4, 0.14)), Vector3.ZERO, dark)
	_part(heli_tail, _boxm(Vector3(0.05, 0.14, 1.4)), Vector3.ZERO, dark)

	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.12
	cyl.bottom_radius = 0.12
	cyl.height = 0.5
	_part(heli_vis, cyl, Vector3(0, 2.85, 0), dark)
	heli_rotor = Node3D.new()
	heli_rotor.position = Vector3(0, 3.15, 0)
	heli_vis.add_child(heli_rotor)
	_part(heli_rotor, _boxm(Vector3(9.0, 0.06, 0.32)), Vector3.ZERO, dark)
	_part(heli_rotor, _boxm(Vector3(0.32, 0.06, 9.0)), Vector3.ZERO, dark)

	for sx in [-0.95, 0.95]:
		_part(heli_vis, _boxm(Vector3(0.12, 0.12, 3.6)), Vector3(sx, 0.12, 0.2), dark)
		_part(heli_vis, _boxm(Vector3(0.1, 0.9, 0.1)), Vector3(sx, 0.6, -0.6), dark)
		_part(heli_vis, _boxm(Vector3(0.1, 0.9, 0.1)), Vector3(sx, 0.6, 1.0), dark)
	add_child(heli)


func spawn_heli() -> void:
	if in_heli:
		_toast("YOU ARE IN THE HELICOPTER")
		return
	if heli == null:
		_build_heli()
	var base := player.position
	var f := Vector2(-sin(cam_yaw), -cos(cam_yaw))
	var tgt := _snap_to_road(Vector2(base.x, base.z) + f * 14.0)
	heli.position = Vector3(tgt.x, 0.1, tgt.y)
	heli.rotation = Vector3(0, cam_yaw, 0)
	heli.velocity = Vector3.ZERO
	heli_speed = 0.0
	heli_vy = 0.0
	_toast("HELICOPTER READY", 2.5)


func _fly(delta: float, input: Vector2, driven: bool, up: bool, down: bool) -> void:
	var thr := -input.y if driven else 0.0
	var yaw_in := input.x if driven else 0.0
	heli_speed = move_toward(heli_speed, thr * HELI_SPEED, 20.0 * delta)
	heli.rotation.y -= yaw_in * 1.5 * delta
	var vt := 0.0
	if driven:
		vt = (8.0 if up else 0.0) - (8.0 if down else 0.0)
	elif heli.position.y > 0.3:
		vt = -7.0
	heli_vy = move_toward(heli_vy, vt, 16.0 * delta)
	if heli.position.y >= HELI_MAX_ALT and heli_vy > 0.0:
		heli_vy = 0.0
	var f := -heli.global_transform.basis.z
	heli.velocity = f * heli_speed + Vector3(0, heli_vy, 0)
	heli.move_and_slide()
	if heli.position.y < 0.0:
		heli.position.y = 0.0
		heli_vy = maxf(heli_vy, 0.0)
	heli_speed = heli.velocity.dot(f)

	var k := 1.0 - exp(-6.0 * delta)
	heli_vis.rotation.x = lerpf(heli_vis.rotation.x, -thr * 0.12, k)
	heli_vis.rotation.z = lerpf(heli_vis.rotation.z, -yaw_in * 0.2, k)

	var want_rpm := 30.0 if (driven or heli.position.y > 0.5) else 0.0
	rotor_rpm = move_toward(rotor_rpm, want_rpm, 12.0 * delta)
	heli_rotor.rotation.y += rotor_rpm * delta
	heli_tail.rotation.x += rotor_rpm * 1.5 * delta

	if rotor_rpm > 3.0:
		if not heli_snd.playing:
			heli_snd.play()
		heli_snd.pitch_scale = 0.7 + rotor_rpm / 30.0 * 0.5
		var near_d := player.position.distance_to(heli.position)
		heli_snd.volume_db = -8.0 if in_heli else clampf(-14.0 - near_d * 0.25, -60.0, -14.0)
	elif heli_snd.playing:
		heli_snd.stop()


func _toggle_heli() -> void:
	fire_id = -1
	down_id = -1
	if in_heli:
		if heli.position.y > 3.0:
			_toast("LAND FIRST")
			return
		in_heli = false
		player.position = heli.position + heli.global_transform.basis.x * 4.0 + Vector3(0, 0.3, 0)
		player.velocity = Vector3.ZERO
		player.visible = true
		player_col.set_deferred("disabled", false)
		model.rotation.y = heli.rotation.y
	else:
		in_heli = true
		player.visible = false
		player_col.set_deferred("disabled", true)
		cam_yaw = heli.rotation.y
	cam_pitch = 0.25
	_set_weapon(cur_weapon, false)


# ---------------------------------------------------------------- peds

func _build_ped_visual(p: Ped, shirt: Material, skin: Material, pants: Material, gun: bool) -> void:
	_part(p, ped_torso_mesh, Vector3(0, 1.15, 0), shirt)
	_part(p, ped_head_mesh, Vector3(0, 1.62, 0), skin)
	p.leg_l = _pivot_mesh(p, Vector3(-0.1, 0.85, 0), ped_leg_mesh, 0.425, pants)
	p.leg_r = _pivot_mesh(p, Vector3(0.1, 0.85, 0), ped_leg_mesh, 0.425, pants)
	p.arm_l = _pivot_mesh(p, Vector3(-0.28, 1.4, 0), ped_arm_mesh, 0.275, shirt)
	p.arm_r = _pivot_mesh(p, Vector3(0.28, 1.4, 0), ped_arm_mesh, 0.275, shirt)
	if gun:
		_part(p.arm_r, _boxm(Vector3(0.06, 0.1, 0.28)), Vector3(0, -0.55, -0.12), _mat(Color(0.08, 0.08, 0.1)))


func _ped_capsule(p: Ped) -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	p.add_child(col)


func _make_ped(idx: int = -1) -> Ped:
	var p := Ped.new()
	p.collision_layer = 2
	p.collision_mask = 0
	_ped_capsule(p)
	if not ped_glbs.is_empty():
		var pick_i: int = idx % ped_glbs.size() if idx >= 0 else randi() % ped_glbs.size()
		p.midx = pick_i
		var path: String = ped_glbs[pick_i]
		var h := _fit_glb(path, PED_GLB_YAW, 1.8, true, true)
		if h != null:
			p.add_child(h)
			_setup_anim(p, h, "ped:" + path)
			return p
	var shirt: StandardMaterial3D = shirt_mats[randi() % shirt_mats.size()]
	var skin: StandardMaterial3D = skin_mats[randi() % skin_mats.size()]
	_build_ped_visual(p, shirt, skin, pant_mat, false)
	return p


func _spawn_ped() -> void:
	var p := _make_ped()
	p.nid = ped_seq
	ped_seq += 1
	var ix := randi_range(-3, 3)
	var iz := randi_range(-3, 3)
	var nbs := _neighbors(ix, iz)
	var pick: Vector2i = nbs[randi() % nbs.size()]
	p.a_ix = ix
	p.a_iz = iz
	p.b_ix = pick.x
	p.b_iz = pick.y
	p.t = randf()
	p.lane = 5.5 if randf() < 0.5 else -5.5
	add_child(p)
	peds.append(p)
	_place_ped(p)


func _place_ped(p: Ped) -> void:
	var a := Vector2(p.a_ix * BLOCK, p.a_iz * BLOCK)
	var b := Vector2(p.b_ix * BLOCK, p.b_iz * BLOCK)
	var dir := (b - a).normalized()
	var perp := Vector2(-dir.y, dir.x) * p.lane
	var pos := a.lerp(b, p.t) + perp
	p.position = Vector3(pos.x, 0.1, pos.y)
	p.rotation.y = atan2(-dir.x, -dir.y)


func _update_peds(delta: float) -> void:
	if net_client:
		_update_puppets(delta)
		return
	for i in range(peds.size() - 1, -1, -1):
		var p := peds[i]
		if p.dead:
			p.dead_t += delta
			p.rotation.x = lerpf(p.rotation.x, -PI * 0.5, 1.0 - exp(-8.0 * delta))
			if p.dead_t > 8.0:
				p.queue_free()
				peds.remove_at(i)
			continue
		var spd := 5.8 if p.panic > 0.0 else 1.7
		p.panic = maxf(p.panic - delta, 0.0)
		p.t += spd * delta / BLOCK
		while p.t >= 1.0:
			p.t -= 1.0
			var nbs := _neighbors(p.b_ix, p.b_iz)
			var opts: Array[Vector2i] = []
			for n in nbs:
				if not (n.x == p.a_ix and n.y == p.a_iz):
					opts.append(n)
			if opts.is_empty():
				opts = nbs
			var pick: Vector2i = opts[randi() % opts.size()]
			p.a_ix = p.b_ix
			p.a_iz = p.b_iz
			p.b_ix = pick.x
			p.b_iz = pick.y
		_place_ped(p)
		# far away people cost a full skinned mesh each: hide them, and skip shadows past 30 m
		var far := p.position.distance_squared_to(cam.position)
		p.visible = far < 85.0 * 85.0
		if p.anim != null:
			p.anim.active = p.visible
		var near_shadow := far < 30.0 * 30.0
		if near_shadow != p.has_shadow:
			p.has_shadow = near_shadow
			_cast_shadows(p, near_shadow)
		if not p.visible:
			continue
		if p.anim != null:
			if p.sabak:
				_sabak_move(p, spd)
			else:
				_ped_play(p, p.a_run if p.panic > 0.0 else p.a_walk)
				p.anim.speed_scale = 1.0 if spd < 3.0 else 1.3
		elif p.leg_l != null:
			p.walk_t += delta * spd * 2.2
			var sw := sin(p.walk_t) * (0.5 if spd < 3.0 else 0.9)
			p.leg_l.rotation.x = sw
			p.leg_r.rotation.x = -sw
			p.arm_l.rotation.x = -sw * 0.8
			p.arm_r.rotation.x = sw * 0.8
	ped_spawn_t -= delta
	if ped_spawn_t <= 0.0 and peds.size() < ped_count:
		ped_spawn_t = 1.5
		_spawn_ped()


func _cast_shadows(n: Node, on: bool) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c in n.get_children():
		_cast_shadows(c, on)


func _alarm(pos: Vector3, radius: float) -> void:
	for p in peds:
		if not p.dead and p.position.distance_to(pos) < radius:
			if p.panic <= 0.0 and scream_cd <= 0.0:
				scream_cd = 0.6
				_sfx3d("scream", p.position + Vector3(0, 1.5, 0), -2.0, randf_range(0.8, 1.3), 90.0)
			p.panic = maxf(p.panic, 6.0)


func _damage_ped(p: Ped, dmg: float, remote_id: int = 0) -> void:
	if p.dead:
		return
	if p.puppet:
		if net != null:
			net.send_srv("c_hit_ped", {"nid": p.nid, "dmg": dmg})
		p.panic = 4.0
		return
	p.hp -= dmg
	p.panic = 8.0
	if p.hp <= 0.0:
		_kill_ped(p, remote_id)


func _kill_ped(p: Ped, remote_id: int = 0) -> void:
	if p.dead:
		return
	p.dead = true
	p.dead_t = 0.0
	p.collision_layer = 0
	p.collision_mask = 0
	if p.anim != null:
		p.anim.stop()
	_alarm(p.position, 30.0)
	if remote_id == 0 or remote_id == 1:
		if p is Officer:
			_add_wanted(2)
		else:
			_add_wanted(1)
		if apps != null:
			apps.add_money(60 if p is Officer else 40)
	elif net != null:
		net.send_to(remote_id, "h_reward", {"n": 60 if p is Officer else 40})


# ---------------------------------------------------------------- officers

func _make_officer() -> Officer:
	var o := Officer.new()
	o.hp = 60.0
	o.collision_layer = 2
	o.collision_mask = 1
	_ped_capsule(o)
	var h := _fit_glb(OFFICER_GLB_PATH, PED_GLB_YAW, 1.8, true, true)
	if h != null:
		o.add_child(h)
		_setup_anim(o, h, "officer")
	else:
		_build_ped_visual(o, off_shirt, skin_mats[0], off_pants, true)
	return o


func _release_crew(c: Cop) -> void:
	var n := c.crew
	c.crew = 0
	var f := -c.global_transform.basis.z
	for i in n:
		var side := -1.0 if i % 2 == 0 else 1.0
		var o := _make_officer()
		o.home = c
		o.side = side
		o.shoot_cd = randf_range(1.0, 1.7)
		add_child(o)
		o.position = police.cover_point(c, side)
		o.rotation.y = c.rotation.y
		o.visible = false          # appears once the door has swung open
		o.out_t = 0.3 + 0.15 * float(i)
		officers.append(o)
		c.outs.append(o)
	_sfx3d("radio", c.position, -2.0, 1.0, 80.0)


func _officer_gone(o: Officer, enter: bool) -> void:
	if is_instance_valid(o.home):
		o.home.outs.erase(o)
		if enter:
			o.home.crew += 1


func _officer_shoot(o: Officer, tgt3: Vector3) -> void:
	var from := o.position + Vector3(0, 1.4, 0)
	var to := tgt3 + Vector3(0, 1.0, 0)
	var q := PhysicsRayQueryParameters3D.create(from, to + (to - from).normalized() * 1.0, 1)
	q.exclude = [o.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return
	var col = hit["collider"]
	if col == player or col == car:
		if in_car:
			_car_damage(randf_range(2.5, 5.0))
		o.fire_t = 0.3
		o.a_cur = ""
		var muzzle := from + (to - from).normalized() * 0.6
		_tracer(muzzle, hit["position"], 1, false)
		_muzzle_flash(muzzle, (to - from).normalized(), 0.7)
		_sfx3d("pistol", from, -3.0, randf_range(0.9, 1.1), 160.0)
		if randf() < 0.6:
			_hurt_player(randf_range(4.0, 7.0))


func _fleeing() -> bool:
	return in_car and absf(car_speed) > 5.0


func _stopped() -> bool:
	return (not in_car) or absf(car_speed) < 2.5


func _update_officers(delta: float) -> void:
	var tgt3 := car.position if in_car else player.position
	var tp := Vector2(tgt3.x, tgt3.z)
	var chasing := (stars > 0 or police_called > 0.0) and not dead
	var hostile := stars > 0 and not dead
	var go_home := (not chasing) or _fleeing()
	for i in range(officers.size() - 1, -1, -1):
		var o := officers[i]
		o.fire_t = maxf(o.fire_t - delta, 0.0)
		if o.dead:
			o.dead_t += delta
			o.rotation.x = lerpf(o.rotation.x, -PI * 0.5, 1.0 - exp(-8.0 * delta))
			if o.dead_t > 6.0:
				_officer_gone(o, false)
				o.queue_free()
				officers.remove_at(i)
			continue

		if o.out_t > 0.0:
			o.out_t -= delta
			if o.out_t <= 0.0:
				o.visible = true
			continue

		var op := Vector2(o.position.x, o.position.z)
		var d := op.distance_to(tp)
		var goal := Vector2.ZERO
		var has_goal := false
		var spd := 6.5
		o.aiming = false

		if go_home:
			if is_instance_valid(o.home) and not o.home.dead:
				var hp2 := Vector2(o.home.position.x, o.home.position.z)
				if op.distance_to(hp2) < 3.6:
					_officer_gone(o, true)
					o.queue_free()
					officers.remove_at(i)
					continue
				goal = hp2
				has_goal = true
				spd = 7.5
			elif not chasing:
				o.leave_t += delta
				if o.leave_t > 5.0:
					_officer_gone(o, false)
					o.queue_free()
					officers.remove_at(i)
					continue
			elif d > 11.0:
				goal = tp
				has_goal = true
		else:
			o.leave_t = 0.0
			o.hold_t += delta
			# hold behind the open door at first, push forward if it drags on
			var covering := is_instance_valid(o.home) and not o.home.dead and o.hold_t < 7.0 and d < 26.0
			if covering:
				var cp2 := police.cover_point(o.home, o.side)
				var cv := Vector2(cp2.x, cp2.z)
				if op.distance_to(cv) > 0.5:
					goal = cv
					has_goal = true
					spd = 3.0
			elif d > 11.0:
				goal = tp
				has_goal = true
			o.aiming = hostile and d < 36.0
			o.shoot_cd -= delta
			if o.aiming and o.shoot_cd <= 0.0:
				o.shoot_cd = randf_range(0.7, 1.2)
				_officer_shoot(o, tgt3)

		if d > 100.0:
			o.far_t += delta
			if o.far_t > 10.0:
				_officer_gone(o, false)
				o.queue_free()
				officers.remove_at(i)
				continue
		else:
			o.far_t = 0.0

		var vel := Vector3.ZERO
		if has_goal:
			var v2 := (goal - op).normalized()
			vel = Vector3(v2.x, 0, v2.y) * spd
		var fsp := _fire_pos_near(o.position, 14.0)
		if fsp != Vector3.INF:
			var aw := Vector2(o.position.x - fsp.x, o.position.z - fsp.z).normalized()
			vel = Vector3(aw.x, 0, aw.y) * 7.5
			has_goal = true
			o.aiming = false
		o.velocity.x = vel.x
		o.velocity.z = vel.z
		if o.is_on_floor():
			o.velocity.y = -1.0
		else:
			o.velocity.y -= GRAVITY * delta
		o.move_and_slide()
		o.moving = has_goal

		var face := vel
		if o.aiming:
			face = Vector3(tp.x - op.x, 0, tp.y - op.y)
		if face.length() > 0.1:
			o.rotation.y = lerp_angle(o.rotation.y, atan2(-face.x, -face.z), 1.0 - exp(-10.0 * delta))
		_animate_officer(o, delta, spd)


func _animate_officer(o: Officer, delta: float, spd: float) -> void:
	if o.anim != null and o.sabak:
		if o.moving:
			_sabak_move(o, spd)
		else:
			o.anim.speed_scale = 1.0
			_ped_play(o, o.a_aim if o.aiming else o.a_idle)
		return
	if o.anim != null:
		var A := o.anims
		var want := ""
		if o.fire_t > 0.0 and A.has("1_fire"):
			want = String(A["1_fire"])
		elif o.aiming and o.moving:
			want = _first([A.get("1_run", ""), A.get("1_walk", ""), o.a_run, o.a_walk])
		elif o.aiming:
			want = _first([A.get("1_aim", ""), A.get("1_idle", ""), o.a_idle])
		elif o.moving:
			want = _first([o.a_run if spd > 6.0 else o.a_walk, o.a_walk, o.a_run])
		else:
			want = o.a_idle
		_ped_play(o, want)
		return
	if o.leg_l == null:
		return
	var k := 1.0 - exp(-14.0 * delta)
	var sw := 0.0
	if o.moving:
		o.walk_t += delta * spd * 2.0
		sw = sin(o.walk_t) * 0.9
	o.leg_l.rotation.x = lerpf(o.leg_l.rotation.x, sw, k)
	o.leg_r.rotation.x = lerpf(o.leg_r.rotation.x, -sw, k)
	var al := -sw * 0.8
	var ar := sw * 0.8
	if o.aiming:
		ar = 1.5
		al = 1.2
	o.arm_l.rotation.x = lerpf(o.arm_l.rotation.x, al, k)
	o.arm_r.rotation.x = lerpf(o.arm_r.rotation.x, ar, k)


# ---------------------------------------------------------------- wanted / police cars

func _add_wanted(n: int) -> void:
	if int(gset["police"]) == 0 or net_client:
		return
	evade_t = 0.0
	if stars == 0:
		stars = 1
		wanted_cool = 4.0
		spawn_t = 0.5
	elif wanted_cool <= 0.0:
		stars = mini(MAX_STARS, stars + n)
		wanted_cool = 4.0


func _active_cops() -> int:
	var n := 0
	for c in cops:
		if c.crew > 0 or not c.outs.is_empty():
			n += 1
	return n


func _spawn_cop() -> void:
	var p3 := car.position if in_car else player.position
	var pp := Vector2(p3.x, p3.z)
	var pos := Vector2.ZERO
	var found := false
	for tries in 14:
		var ix := randi_range(-3, 3)
		var iz := randi_range(-3, 3)
		pos = Vector2(ix * BLOCK, iz * BLOCK)
		if pos.distance_to(pp) > 95.0:
			found = true
			break
	if not found:
		return
	var c := _make_cop()
	c.position = Vector3(pos.x + 3.5, 0.1, pos.y)
	c.rotation.y = atan2(-(pp.x - pos.x), -(pp.y - pos.y))
	add_child(c)
	cops.append(c)
	_sfx3d("radio", player.position, -4.0, 1.0, 400.0)


func _damage_cop(c: Cop, dmg: float) -> void:
	if c.dead:
		return
	c.hp -= dmg
	if c.hp <= 0.0:
		c.dead = true
		var cpos := c.position
		_add_wanted(2)
		c.queue_free()
		cops.erase(c)
		_explode(cpos, 9.0, 45.0)


func _spark_burst(pos: Vector3) -> void:
	var m := _soft_mat(Color(1.0, 0.62, 0.22, 0.9), true)
	var mi := MeshInstance3D.new()
	mi.mesh = _quad()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3.ONE * 3.0
	_fx_add(mi, 0.4, 16.0, Vector3.ZERO, 0.0, m, 0.9)
	_big_smoke(pos + Vector3(0, 1, 0), 2.5, 0.7)


func _update_cops(delta: float) -> void:
	for i in range(cops.size() - 1, -1, -1):
		var c := cops[i]
		_update_cop(c, delta)
		var remove := false
		if stars == 0 and c.leave_t > 6.0 and c.outs.is_empty():
			remove = true
		if c.crew == 0 and c.outs.is_empty():
			c.abandon_t += delta
			if c.abandon_t > 25.0:
				remove = true
		if remove:
			c.queue_free()
			cops.remove_at(i)


func _los(from: Vector3, to: Vector3, rid: RID) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to, 1)
	q.exclude = [rid, car.get_rid(), player.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _ray_dist(origin: Vector3, dir: Vector3, length: float, rid: RID) -> float:
	var q := PhysicsRayQueryParameters3D.create(origin, origin + dir * length, 1)
	q.exclude = [rid, car.get_rid(), player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return length
	return origin.distance_to(hit["position"])


func _update_cop(c: Cop, delta: float) -> void:
	var tgt3 := car.position if in_car else player.position
	var tp := Vector2(tgt3.x, tgt3.z)
	var cp := Vector2(c.position.x, c.position.z)
	var d := cp.distance_to(tp)
	var hostile := stars > 0 and not dead
	var chasing := (stars > 0 or police_called > 0.0) and not dead

	if c.mat_a != null and c.mat_b != null:
		var on := int(time * 6.0) % 2 == 0
		c.mat_a.emission_energy_multiplier = 4.0 if on else 0.2
		c.mat_b.emission_energy_multiplier = 0.2 if on else 4.0
	if c.siren != null and c.siren.stream != null:
		if chasing and not c.siren.playing:
			c.siren.play()
		elif not chasing and c.siren.playing:
			c.siren.stop()

	police.update(c, delta, chasing)
	if police.park_step(c, delta):
		return

	# arriving: swing in sideways, then everybody out
	if chasing and c.crew > 0 and _stopped() and d < 25.0 and d > 10.0 and absf(c.speed) > 6.0 and c.park_t < 0.0 \
			and _los(c.position + Vector3(0, 1.0, 0), tgt3 + Vector3(0, 1.0, 0), c.get_rid()):
		police.begin_park(c)
		return
	if chasing and c.crew > 0 and _stopped() and d < 30.0 and absf(c.speed) < 3.0:
		_release_crew(c)

	var drive := chasing and c.crew > 0 and not (_stopped() and d < 16.0)
	if drive:
		c.park_t = -1.0
	var target_speed := 0.0
	if not chasing:
		c.leave_t += delta
	if drive:
		var eye := c.position + Vector3(0, 1.0, 0)
		var aim := tp
		var direct := d < 70.0 and _los(eye, tgt3 + Vector3(0, 1.0, 0), c.get_rid())
		if direct and stars >= 2 and in_car:
			var cvel := Vector2(car.velocity.x, car.velocity.z)
			aim = tp + cvel * clampf(d / 30.0, 0.0, 1.0) * 0.9
		if not direct:
			c.repath -= delta
			if c.repath <= 0.0:
				c.repath = 1.0
				c.path = astar.get_point_path(_node_for(cp), _node_for(tp))
				c.path_i = 0
			while c.path_i < c.path.size() and cp.distance_to(c.path[c.path_i]) < 10.0:
				c.path_i += 1
			if c.path_i < c.path.size():
				aim = c.path[c.path_i]
		var vec := aim - cp
		var desired := atan2(-vec.x, -vec.y)
		var diff := wrapf(desired - c.rotation.y, -PI, PI)
		var fwd := -c.global_transform.basis.z
		var org := c.position + Vector3(0, 0.8, 0)
		var dc := _ray_dist(org, fwd, 14.0, c.get_rid())
		var dl := _ray_dist(org, fwd.rotated(Vector3.UP, 0.55), 10.0, c.get_rid())
		var dr := _ray_dist(org, fwd.rotated(Vector3.UP, -0.55), 10.0, c.get_rid())
		var w := clampf(1.0 - dc / 14.0, 0.0, 1.0)
		var avoid := clampf((dl - dr) / 10.0, -1.0, 1.0)
		if c.reverse_t > 0.0:
			c.reverse_t -= delta
			target_speed = -9.0
			c.rotation.y -= clampf(diff, -1.0, 1.0) * 1.5 * delta
		else:
			var turn := clampf(diff, -2.6 * delta, 2.6 * delta) * (1.0 - w) + avoid * 2.4 * delta * w
			c.rotation.y += turn
			target_speed = COP_MAX * (1.0 + 0.1 * float(maxi(stars - 1, 0))) * clampf(dc / 14.0, 0.25, 1.0)
			if absf(diff) > 0.8:
				target_speed = minf(target_speed, 12.0)
			if d < 8.0:
				target_speed = 4.0

	if drive and _fire_pos_near(c.position, 22.0) != Vector3.INF:
		target_speed = -10.0
	c.speed = move_toward(c.speed, target_speed, 16.0 * delta)
	var f := -c.global_transform.basis.z
	c.velocity.x = f.x * c.speed
	c.velocity.z = f.z * c.speed
	if c.is_on_floor():
		c.velocity.y = -1.0
	else:
		c.velocity.y -= GRAVITY * delta
	c.move_and_slide()
	var actual := c.velocity.dot(f)

	if drive and c.reverse_t <= 0.0 and target_speed > 8.0 and absf(actual) < 2.5:
		c.stuck_t += delta
		if c.stuck_t > 1.2:
			c.reverse_t = 1.0
			c.stuck_t = 0.0
	else:
		c.stuck_t = 0.0
	c.speed = actual

	if hostile and drive and d < 3.4 and absf(c.speed) > 5.0:
		_hurt_player(30.0 * delta)
		if in_car:
			_car_damage(18.0 * delta)


func _update_wanted(delta: float) -> void:
	wanted_cool = maxf(wanted_cool - delta, 0.0)
	if stars <= 0:
		evade_t = 0.0
		return
	spawn_t -= delta
	var cop_goal := stars + (1 if stars >= 4 else 0)
	if _active_cops() < cop_goal and cops.size() < 5 and spawn_t <= 0.0:
		_spawn_cop()
		spawn_t = 2.5 if stars < 3 else 1.8
	var p3 := car.position if in_car else player.position
	var pp := Vector2(p3.x, p3.z)
	var near := false
	for c in cops:
		if Vector2(c.position.x, c.position.z).distance_to(pp) < 60.0:
			near = true
	for o in officers:
		if not o.dead and Vector2(o.position.x, o.position.z).distance_to(pp) < 60.0:
			near = true
	if chase != null and chase.heli_seen:
		near = true
	if near:
		evade_t = 0.0
	else:
		evade_t += delta
		if evade_t > 10.0 + 2.0 * float(stars):
			stars = maxi(stars - 1, 0)
			evade_t = 0.0
			if stars == 0:
				_toast("WANTED LEVEL LOST", 3.0)
			for c in cops:
				c.leave_t = 0.0


# ---------------------------------------------------------------- health

func _hurt_player(amount: float) -> void:
	if dead:
		return
	hp -= amount
	hurt_flash = 0.3
	if hp <= 0.0:
		hp = 0.0
		dead = true
		wasted_t = 3.0
		_clear_touch_ids()
		_set_phone(false)
		_set_wheel(false)
		if net != null and net.active:
			net.send_srv("c_died", {"killer": last_attacker})
		last_attacker = 0


func _respawn() -> void:
	if apps != null:
		apps.add_money(-500)
	dead = false
	hp = 100.0
	stars = 0
	evade_t = 0.0
	_scene_reset()
	for c in cops:
		c.queue_free()
	cops.clear()
	for o in officers:
		o.queue_free()
	officers.clear()
	if in_car:
		if net != null and net.active:
			net.request_car_exit()
		in_car = false
		is_passenger = false
		car_seat = -1
		player.visible = true
		player_col.set_deferred("disabled", false)
	if in_heli:
		in_heli = false
		player.visible = true
		player_col.set_deferred("disabled", false)
	player.position = Vector3(0, 0.1, 0)
	player.velocity = Vector3.ZERO
	cam_pitch = 0.18
	for i in ammo_res.size():
		ammo_res[i] = maxi(ammo_res[i], DEFAULT_RES[i])
	_set_weapon(cur_weapon, false)


# ---------------------------------------------------------------- weapons

func _set_weapon(i: int, show: bool = true) -> void:
	if show and phone_open:
		_set_phone(false)
	cur_weapon = i
	reloading = false
	reload_t = 0.0
	fire_cd = 0.2
	case_t = -1.0
	gun_mesh.visible = false
	for v in gun_visuals:
		if v != null:
			v.visible = false
	if i > 0:
		var w: Dictionary = WEAPONS[i]
		var l := float(w["len"])
		if gun_visuals[i] != null:
			gun_visuals[i].visible = true
		else:
			(gun_mesh.mesh as BoxMesh).size = Vector3(0.09, 0.14, l)
			gun_mesh.position = Vector3(0, 0, -l * 0.3)
			gun_mesh.visible = true
		if show:
			aim_t = 3.0
			prev_armed = false
			_sfx3d("draw", player.position, -6.0, 1.0, 30.0)


func _aim_point(rng: float) -> Vector3:
	var c := _vp() * 0.5
	var ro := cam.project_ray_origin(c)
	var rd := cam.project_ray_normal(c)
	var far := ro + rd * (rng + 12.0)
	var q := PhysicsRayQueryParameters3D.create(ro, far, 3)
	q.exclude = [player.get_rid(), car.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return far
	return hit["position"]


func _assist_target(origin: Vector3, dir: Vector3, maxd: float, cone: float) -> Node3D:
	var best: Node3D = null
	var best_a := cone
	var all: Array = []
	all.append_array(peds)
	all.append_array(officers)
	all.append_array(cops)
	for n in all:
		if "dead" in n and bool(n.dead):
			continue
		var v: Vector3 = (n as Node3D).position + Vector3(0, 1.1, 0) - origin
		var dd := v.length()
		if dd > maxd or dd < 0.5:
			continue
		var ang := dir.angle_to(v / dd)
		if ang < best_a:
			best_a = ang
			best = n
	return best


func _try_fire(delta: float) -> void:
	fire_cd -= delta
	if case_t > 0.0:
		case_t -= delta
		if case_t <= 0.0:
			_sfx3d("pump", player.position, -3.0, 1.0, 60.0)
			_eject_case()
	if reloading:
		aim_t = maxf(aim_t, 0.5)
		var before := 1.0 - reload_t / float(WeaponRig.RELOAD_T[cur_weapon])
		reload_t -= delta
		var after := 1.0 - reload_t / float(WeaponRig.RELOAD_T[cur_weapon])
		if cur_weapon == 3:
			for k in 4:
				var at := 0.22 + 0.2 * k
				if before < at and after >= at:
					_sfx3d("shell_insert", player.position, -5.0, randf_range(0.95, 1.05), 40.0)
		if reload_t <= 0.0:
			reloading = false
			var need := int(MAG_SIZE[cur_weapon]) - ammo_mag[cur_weapon]
			var n := mini(need, ammo_res[cur_weapon])
			ammo_mag[cur_weapon] += n
			ammo_res[cur_weapon] -= n
	if (in_car and not is_passenger) or in_heli or dead or map_open or wheel_open or menu_active or scene_kind != 0:
		fire_queued = false
		return

	var w: Dictionary = WEAPONS[cur_weapon]
	var go := false
	if fire_cd <= 0.0 and not reloading:
		if bool(w["auto"]) and fire_id != -1:
			go = true
		elif fire_queued:
			go = true
	fire_queued = false
	if not go:
		return

	if cur_weapon > 0 and ammo_mag[cur_weapon] <= 0:
		if ammo_res[cur_weapon] > 0:
			reloading = true
			reload_t = float(WeaponRig.RELOAD_T[cur_weapon])
			_reload_sound()
		else:
			_sfx3d("dry", player.position, -6.0, 1.0, 30.0)
		fire_cd = 0.3
		return

	fire_cd = float(w["rate"])
	var origin := player.position + Vector3(0, 1.35, 0)
	var rng := float(w["range"])
	var dir := Vector3(-sin(cam_yaw), 0, -cos(cam_yaw))
	if cur_weapon > 0:
		var to_aim := _aim_point(rng) - origin
		if to_aim.length() > 2.0:
			dir = to_aim.normalized()
		var assist := _assist_target(origin, dir, rng, 0.1)
		if assist != null:
			dir = (assist.position + Vector3(0, 1.15, 0) - origin).normalized()
	model.rotation.y = atan2(-dir.x, -dir.z) + (leg_off if cur_weapon > 0 and not fp_view else 0.0)
	aim_t = 3.0

	if cur_weapon == 0:
		_start_punch(dir)
		return

	fire_anim_t = 0.3
	fire_slow_t = maxf(float(w["rate"]) + 0.12, 0.35)
	if _wx(cur_weapon, "fire") != "":
		a_cur = ""
	ammo_mag[cur_weapon] -= 1
	shot_count += 1
	recoil += float(RECOIL[cur_weapon])
	_alarm(player.position, 30.0)

	var rig := gun_visuals[cur_weapon] as WeaponRig
	var muzzle := gun_node.global_transform * rig.mark("muzzle")
	rig.fire(ammo_mag[cur_weapon] <= 0)
	cam_kick += float(CAM_KICK[cur_weapon])
	_muzzle_flash(muzzle, -gun_node.global_transform.basis.z, float(FLASH_SIZE[cur_weapon]))
	_sfx3d(String(WEAPON_FILES[cur_weapon]), muzzle, 0.0, randf_range(0.95, 1.05), 200.0)
	# the pump gun throws its shell when the action is racked
	if cur_weapon == 3:
		case_t = 0.38
	else:
		_eject_case()
	if cur_weapon != 2 or shot_count % 3 == 0:
		_smoke(muzzle, dir, 0.05, 0.35)

	for i in int(w["pellets"]):
		var jitter := Vector3(randf_range(-1, 1), randf_range(-1, 1) * 0.5, randf_range(-1, 1)) * float(w["spread"])
		_bullet(origin + dir * 0.6, (dir + jitter).normalized(), rng, float(w["dmg"]), muzzle)
	if ammo_mag[cur_weapon] <= 0 and ammo_res[cur_weapon] > 0:
		reloading = true
		reload_t = float(WeaponRig.RELOAD_T[cur_weapon])
		_reload_sound()


func _bullet(from: Vector3, dir: Vector3, rng: float, dmg: float, vis_from: Vector3) -> void:
	var to := from + dir * rng
	var q := PhysicsRayQueryParameters3D.create(from, to, 3)
	var bex: Array[RID] = [player.get_rid()]
	if in_car:
		bex.append(car.get_rid())
	q.exclude = bex
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var end := to
	if not hit.is_empty():
		end = hit["position"]
		var normal: Vector3 = hit["normal"]
		var col = hit["collider"]
		if col is Ped or col is Cop:
			hit_marker_t = 0.2
		if col is RemotePed:
			_hit_remote(col as RemotePed, dmg)
			_impact(end, normal, true)
		elif col is Ped:
			_damage_ped(col as Ped, dmg)
			_impact(end, normal, true)
		elif col is Cop:
			_damage_cop(col as Cop, dmg)
			_impact(end, normal, false)
		elif col is Node and (col as Node).has_meta("tcar") and traffic != null:
			traffic.hit(col, dmg)
			hit_marker_t = 0.2
			_impact(end, normal, false)
		elif col is Node and (col as Node).has_meta("pheli") and chase != null:
			chase.hit(col, dmg)
			hit_marker_t = 0.2
			_impact(end, normal, false)
		elif col == car:
			_car_damage(dmg * 0.8)
			_impact(end, normal, false)
		else:
			_impact(end, normal, false)
			if cur_weapon != 3 or randf() < 0.25:
				_sfx3d("impact", end, -8.0, randf_range(0.9, 1.1), 60.0)
	_tracer(vis_from, end, cur_weapon, true)
	if net != null and net.active:
		net.send_srv("c_shot", {"from": vis_from, "to": end, "w": cur_weapon}, false)


# ---------------------------------------------------------------- UI

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	ui = Control.new()
	ui.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.draw.connect(_draw_ui)
	layer.add_child(ui)

	mini_panel = Panel.new()
	mini_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sbm := StyleBoxFlat.new()
	sbm.bg_color = Color(1, 1, 1, 1)
	sbm.set_corner_radius_all(int(MINI_W * 0.5))
	mini_panel.add_theme_stylebox_override("panel", sbm)
	mini_panel.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	layer.add_child(mini_panel)
	mini_glass = ColorRect.new()
	mini_glass.set_anchors_preset(Control.PRESET_FULL_RECT)
	mini_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_glass.material = _glass_mat(Color(0.98, 0.99, 1.0), 0.72, 3.0)
	mini_panel.add_child(mini_glass)
	mini = Control.new()
	mini.set_anchors_preset(Control.PRESET_FULL_RECT)
	mini.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini.draw.connect(_draw_mini)
	mini_panel.add_child(mini)
	mini_top = Control.new()
	mini_top.set_anchors_preset(Control.PRESET_FULL_RECT)
	mini_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mini_top.draw.connect(_draw_mini_top)
	layer.add_child(mini_top)

	pc = Control.new()
	pc.set_anchors_preset(Control.PRESET_FULL_RECT)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.draw.connect(_draw_phone)
	pc.visible = false
	layer.add_child(pc)

	sb_app = StyleBoxFlat.new()
	sb_app.bg_color = Color(0, 0, 0)
	sb_app.set_corner_radius_all(14)
	app_clip = Panel.new()
	app_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	app_clip.add_theme_stylebox_override("panel", sb_app)
	app_clip.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	app_clip.visible = false
	layer.add_child(app_clip)
	app_draw = Control.new()
	app_draw.set_anchors_preset(Control.PRESET_FULL_RECT)
	app_draw.mouse_filter = Control.MOUSE_FILTER_IGNORE
	app_draw.draw.connect(_draw_app_layer)
	app_clip.add_child(app_draw)

	pc_top = Control.new()
	pc_top.set_anchors_preset(Control.PRESET_FULL_RECT)
	pc_top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc_top.draw.connect(_draw_phone_top)
	pc_top.visible = false
	layer.add_child(pc_top)

	big_blur = ColorRect.new()
	big_blur.set_anchors_preset(Control.PRESET_FULL_RECT)
	big_blur.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big_blur.material = _glass_mat(Color(0.03, 0.05, 0.09), 0.5, 3.5)
	big_blur.visible = false
	layer.add_child(big_blur)
	big = Control.new()
	big.set_anchors_preset(Control.PRESET_FULL_RECT)
	big.mouse_filter = Control.MOUSE_FILTER_IGNORE
	big.draw.connect(_draw_big)
	big.visible = false
	layer.add_child(big)

	wheel = Control.new()
	wheel.set_anchors_preset(Control.PRESET_FULL_RECT)
	wheel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wheel.draw.connect(_draw_wheel)
	wheel.visible = false
	layer.add_child(wheel)

	msg_edit = LineEdit.new()
	msg_edit.visible = false
	msg_edit.max_length = 140
	msg_edit.add_theme_font_size_override("font_size", 18)
	msg_edit.add_theme_color_override("font_color", Color.WHITE)
	msg_edit.add_theme_color_override("caret_color", Color.WHITE)
	msg_edit.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.4))
	msg_edit.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
	msg_edit.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	msg_edit.text_submitted.connect(_on_msg_submit)
	layer.add_child(msg_edit)

	add_child(layer)


func _process(delta: float) -> void:
	var rd := delta / maxf(Engine.time_scale, 0.05)
	_update_daynight(delta)
	ui.visible = not menu_active
	mini_panel.visible = not menu_active
	if menu != null and menu_active and not menu_checked:
		menu_t += delta
		if menu_t > 7.0:
			menu_checked = true
			if not menu.is_ok():
				menu_active = false
				_toast("MENU PROBLEM - send me a screenshot\n" + menu.report(), 60.0)
	_update_msg_edit()
	var r := _mini_rect()
	mini_panel.position = r.position
	mini_panel.size = r.size
	mini_top.visible = not menu_active
	var mv := MINI_VIEW
	if in_heli:
		mv = MINI_VIEW * 1.8
	elif in_car and not is_passenger:
		mv = lerpf(MINI_VIEW, MINI_VIEW * 1.65, clampf(absf(car_speed) / CAR_MAX, 0.0, 1.0))
	mini_view = lerpf(mini_view, mv, 1.0 - exp(-3.0 * delta))
	mini.queue_redraw()
	mini_top.queue_redraw()
	ui.queue_redraw()
	if map_open:
		big.queue_redraw()

	# عجلة الأسلحة: حركة بطيئة (slow-mo) + ظهور ناعم
	wheel_a = move_toward(wheel_a, 1.0 if wheel_open else 0.0, rd * 5.0)
	wheel.visible = wheel_a > 0.001
	if wheel.visible:
		wheel.queue_redraw()
	var ts_target := WHEEL_SLOWMO if wheel_open else 1.0
	Engine.time_scale = move_toward(Engine.time_scale, ts_target, rd * 3.0)
	AudioServer.playback_speed_scale = Engine.time_scale

	phone_t = move_toward(phone_t, 1.0 if phone_open else 0.0, delta * 3.6)
	pc.visible = phone_t > 0.001
	pc_top.visible = pc.visible
	var show_app: bool = pc.visible and apps != null and apps.app_visible()
	app_clip.visible = show_app
	if pc.visible:
		pc.queue_redraw()
		pc_top.queue_redraw()
	if show_app:
		var pr := _prect()
		var ar: Rect2 = apps.anim_rect()
		app_clip.position = pr.position + ar.position * phone_scale
		app_clip.size = ar.size * phone_scale
		sb_app.set_corner_radius_all(int(float(apps.anim_radius()) * phone_scale))
		app_draw.queue_redraw()
	if arrived_t > 0.0:
		arrived_t -= delta
	if toast_t > 0.0:
		toast_t -= delta
	_update_fx(delta)


func _star_pts(c: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var ang := -PI * 0.5 + float(i) * PI / 5.0
		var rad := r if i % 2 == 0 else r * 0.45
		pts.append(c + Vector2(cos(ang), sin(ang)) * rad)
	return pts


func _icon(c: Control, kind: String, p: Vector2, u: float) -> void:
	var w := Color(1, 1, 1, 0.95)
	if kind == "fire":
		c.draw_arc(p, u * 0.85, 0.0, TAU, 32, w, 3.0, true)
		c.draw_line(p + Vector2(-u * 1.2, 0), p + Vector2(-u * 0.55, 0), w, 3.0)
		c.draw_line(p + Vector2(u * 1.2, 0), p + Vector2(u * 0.55, 0), w, 3.0)
		c.draw_line(p + Vector2(0, -u * 1.2), p + Vector2(0, -u * 0.55), w, 3.0)
		c.draw_line(p + Vector2(0, u * 1.2), p + Vector2(0, u * 0.55), w, 3.0)
		c.draw_circle(p, u * 0.14, w)
	elif kind == "punch":
		c.draw_rect(Rect2(p + Vector2(-0.7, -0.35) * u, Vector2(1.4, 0.95) * u), w)
		for i in 4:
			c.draw_circle(p + Vector2(-0.52 + 0.35 * float(i), -0.45) * u, u * 0.2, w)
		c.draw_rect(Rect2(p + Vector2(-0.95, 0.0) * u, Vector2(0.3, 0.5) * u), w)
	elif kind == "jump":
		c.draw_polyline(PackedVector2Array([p + Vector2(-0.8, 0.05) * u, p + Vector2(0, -0.6) * u, p + Vector2(0.8, 0.05) * u]), w, 5.0, true)
		c.draw_polyline(PackedVector2Array([p + Vector2(-0.8, 0.65) * u, p + Vector2(0, 0.0) * u, p + Vector2(0.8, 0.65) * u]), w, 5.0, true)
	elif kind == "down":
		c.draw_polyline(PackedVector2Array([p + Vector2(-0.8, -0.05) * u, p + Vector2(0, 0.6) * u, p + Vector2(0.8, -0.05) * u]), w, 5.0, true)
		c.draw_polyline(PackedVector2Array([p + Vector2(-0.8, -0.65) * u, p + Vector2(0, 0.0) * u, p + Vector2(0.8, -0.65) * u]), w, 5.0, true)
	elif kind == "heli":
		c.draw_circle(p + Vector2(-0.2, 0.1) * u, u * 0.55, w)
		c.draw_line(p + Vector2(0.2, 0.0) * u, p + Vector2(1.1, -0.2) * u, w, 3.0)
		c.draw_line(p + Vector2(-0.9, -0.65) * u, p + Vector2(0.7, -0.65) * u, w, 3.0)
		c.draw_line(p + Vector2(-0.2, -0.4) * u, p + Vector2(-0.2, -0.65) * u, w, 3.0)
		c.draw_line(p + Vector2(-0.7, 0.75) * u, p + Vector2(0.4, 0.75) * u, w, 3.0)
	elif kind == "brake":
		c.draw_arc(p, u * 0.8, 0.0, TAU, 32, w, 3.0, true)
		_txt(c, "P", p, int(u * 1.2), w)
	elif kind == "guns":
		var q := p + Vector2(0, -u * 0.3)
		c.draw_rect(Rect2(q + Vector2(-1.0, -0.4) * u, Vector2(2.0, 0.55) * u), w)
		c.draw_colored_polygon(PackedVector2Array([q + Vector2(-0.45, 0.15) * u, q + Vector2(0.15, 0.15) * u, q + Vector2(-0.05, 1.05) * u, q + Vector2(-0.6, 1.05) * u]), w)
	elif kind == "car":
		c.draw_rect(Rect2(p + Vector2(-1.1, -0.05) * u, Vector2(2.2, 0.6) * u), w)
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.65, -0.05) * u, p + Vector2(-0.35, -0.55) * u, p + Vector2(0.4, -0.55) * u, p + Vector2(0.75, -0.05) * u]), w)
		for sx in [-0.65, 0.65]:
			c.draw_circle(p + Vector2(sx, 0.58) * u, u * 0.26, w)
			c.draw_circle(p + Vector2(sx, 0.58) * u, u * 0.12, Color(0.1, 0.1, 0.12))
	elif kind == "phone":
		c.draw_rect(Rect2(p + Vector2(-0.45, -0.8) * u, Vector2(0.9, 1.6) * u), w, false, 3.0)
		c.draw_line(p + Vector2(-0.15, -0.6) * u, p + Vector2(0.15, -0.6) * u, w, 3.0)
		c.draw_circle(p + Vector2(0, 0.6) * u, u * 0.1, w)
	elif kind == "aU":
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -0.85) * u, p + Vector2(0.85, 0.6) * u, p + Vector2(-0.85, 0.6) * u]), w)
	elif kind == "aD":
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(0, 0.85) * u, p + Vector2(-0.85, -0.6) * u, p + Vector2(0.85, -0.6) * u]), w)
	elif kind == "aL":
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(-0.85, 0) * u, p + Vector2(0.6, 0.85) * u, p + Vector2(0.6, -0.85) * u]), w)
	elif kind == "aR":
		c.draw_colored_polygon(PackedVector2Array([p + Vector2(0.85, 0) * u, p + Vector2(-0.6, -0.85) * u, p + Vector2(-0.6, 0.85) * u]), w)
	elif kind == "eye":
		c.draw_arc(p, u * 0.95, 0.0, TAU, 28, w, 3.0, true)
		c.draw_circle(p, u * 0.38, w)
	elif kind == "radio":
		c.draw_rect(Rect2(p + Vector2(-0.9, -0.35) * u, Vector2(1.8, 1.1) * u), w, false, 3.0)
		c.draw_circle(p + Vector2(0.35, 0.2) * u, u * 0.28, w)
		c.draw_line(p + Vector2(-0.6, -0.35) * u, p + Vector2(0.5, -1.0) * u, w, 3.0)
	elif kind == "bag":
		c.draw_rect(Rect2(p + Vector2(-0.9, -0.2) * u, Vector2(1.8, 1.0) * u), w)
		c.draw_arc(p + Vector2(0, -0.2) * u, u * 0.5, PI, TAU, 16, w, 3.0, true)


func _btn(c: Control, center: Vector2, r: float, pressed: bool, kind: String, caption: String) -> void:
	var rr := r * (0.94 if pressed else 1.0)
	c.draw_circle(center + Vector2(0, 6), rr + 4.0, Color(0, 0, 0, 0.15))
	c.draw_circle(center, rr, Color(1, 1, 1, 0.32 if pressed else 0.13))
	c.draw_arc(center, rr - 4.0, deg_to_rad(205.0), deg_to_rad(335.0), 24, Color(1, 1, 1, 0.35), 2.5, true)
	c.draw_arc(center, rr, 0.0, TAU, 48, Color(1, 1, 1, 1.0 if pressed else 0.82), 3.0, true)
	var shift := -rr * 0.12 if caption != "" else 0.0
	_icon(c, kind, center + Vector2(0, shift), rr * 0.42)
	if caption != "":
		_txt(c, caption, center + Vector2(0, rr * 0.62), 17, Color(1, 1, 1, 0.92))


func _mini_rot() -> float:
	var yaw := _cur_yaw()
	var hd := Vector2(-sin(yaw), -cos(yaw))
	return -PI * 0.5 - hd.angle()


func _draw_heart(c: Control, p: Vector2, u: float, col: Color) -> void:
	c.draw_circle(p + Vector2(-0.5, -0.35) * u, u * 0.55, col)
	c.draw_circle(p + Vector2(0.5, -0.35) * u, u * 0.55, col)
	c.draw_colored_polygon(PackedVector2Array([p + Vector2(-1.02, -0.1) * u, p + Vector2(1.02, -0.1) * u, p + Vector2(0, 1.0) * u]), col)


func _draw_ui() -> void:
	var s := _vp()
	if hurt_flash > 0.0:
		ui.draw_rect(Rect2(Vector2.ZERO, s), Color(1, 0, 0, hurt_flash * 0.45))

	if stick_id != -1 and not map_open:
		ui.draw_circle(stick_origin, RADIUS, Color(1, 1, 1, 0.06))
		ui.draw_arc(stick_origin, RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.45), 2.5, true)
		var kp := stick_origin + stick_vec * RADIUS
		ui.draw_circle(kp, 46.0, Color(1, 1, 1, 0.4))
		ui.draw_arc(kp, 46.0, 0.0, TAU, 32, Color(1, 1, 1, 0.9), 3.0, true)

	var up_kind := "jump"
	var up_cap := "JUMP"
	if in_car and not is_passenger:
		up_kind = "brake"
		up_cap = "E-BRAKE"
	elif in_heli:
		up_cap = "UP"
	elif parkour.ready_kind != "" or parkour.active():
		up_cap = "CLIMB"
	_btn(ui, _jump_center(), 70.0, jump_id != -1, up_kind, up_cap)
	if _can_slide():
		_btn(ui, _act_center(), 62.0, false, "down", "SLIDE")

	var use_heli := in_heli or (near_heli and not in_car and not near_car)
	if in_car or near_car or in_heli or near_heli:
		_btn(ui, _act_center(), 70.0, false, "heli" if use_heli else "car", "EXIT" if (in_car or in_heli) else "ENTER")
	if in_heli:
		_btn(ui, _fire_center(), 90.0, down_id != -1, "down", "DOWN")
	elif (not in_car) or is_passenger:
		_btn(ui, _fire_center(), 90.0, fire_id != -1, "punch" if cur_weapon == 0 else "fire", "")
		_btn(ui, _wpn_center(), 62.0, false, "guns", "")
	_btn(ui, _view_center(), 42.0, fp_view, "eye", "")
	if in_car and not is_passenger:
		_btn(ui, _radio_center(), 42.0, radio_i > 0, "radio", "")
		if radio_i > 0:
			ui.draw_string(ThemeDB.fallback_font, Vector2(30.0, 440.0), String(radio_names[radio_i]), HORIZONTAL_ALIGNMENT_LEFT, 320, 20, Color(1, 1, 1, 0.85))
		_steer_btn(ui, "L", left_id != -1)
		_steer_btn(ui, "R", right_id != -1)
		_pedal(ui, "U", gas_id != -1)
		_pedal(ui, "D", rev_id != -1)
	if near_trunk and not in_car and scene_kind == 0:
		_btn(ui, _trunk_center(), 62.0, false, "bag", "TRUNK")
	_btn(ui, _phone_btn_center(), 52.0, phone_open, "phone", "")

	if in_car and not is_passenger:
		_draw_gauge()
	if in_heli:
		_txt(ui, "ALT %d m" % int(heli.position.y), Vector2(s.x * 0.5, s.y - 150.0), 44)
		_txt(ui, "%d KM/H" % int(absf(heli_speed) * 3.6), Vector2(s.x * 0.5, s.y - 100.0), 28, Color(1, 1, 1, 0.75))

	var mr := _mini_rect()
	# ظل ناعم للخريطة الدائرية
	var mcen := mr.get_center()
	for si in 9:
		ui.draw_circle(mcen + Vector2(0, 6), mr.size.x * 0.5 + 2.0 + float(si) * 2.6, Color(0, 0, 0, 0.04))

	# ---- شريط الدم (أحمر) ----
	var hb := Rect2(mr.position.x, mr.end.y + 24.0, mr.size.x, 30.0)
	ui.draw_style_box(sb_hp_bg, hb)
	var hf := clampf(hp / 100.0, 0.0, 1.0)
	if hf > 0.0:
		var low := hf < 0.3 and (int(time * 4.0) % 2 == 0)
		sb_hp_fill.bg_color = Color(1.0, 0.22, 0.22) if low else Color(0.88, 0.08, 0.1)
		var fw := maxf((hb.size.x - 8.0) * hf, 22.0)
		ui.draw_style_box(sb_hp_fill, Rect2(hb.position + Vector2(4, 4), Vector2(fw, hb.size.y - 8.0)))
		if fw > 30.0:
			ui.draw_style_box(sb_hp_shine, Rect2(hb.position + Vector2(10, 7), Vector2(fw - 12.0, 6)))
	_draw_heart(ui, hb.position + Vector2(24, 15), 7.0, Color(1, 1, 1, 0.95))
	_txt(ui, "%d" % int(hp), hb.position + hb.size * 0.5 + Vector2(10, 0), 17)

	var w: Dictionary = WEAPONS[cur_weapon]
	var pill := Rect2(mr.position.x, mr.end.y + 66.0, mr.size.x, 46.0)
	ui.draw_style_box(sb_pill, pill)
	ui.draw_string(ThemeDB.fallback_font, pill.position + Vector2(18, 32), String(w["name"]), HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	if cur_weapon > 0:
		var am := "%d | %d" % [ammo_mag[cur_weapon], ammo_res[cur_weapon]]
		if reloading:
			am = "RELOAD"
		ui.draw_string(ThemeDB.fallback_font, pill.position + Vector2(pill.size.x - 150.0, 32), am, HORIZONTAL_ALIGNMENT_RIGHT, 132, 26, Color(1, 1, 1, 0.95))

	var blink := evade_t > 0.0 and (int(time * 4.0) % 2 == 0)
	for i in MAX_STARS:
		var cpos := Vector2(s.x * 0.5 + (float(i) - 2.0) * 72.0, 60.0)
		var pts := _star_pts(cpos, 30.0)
		if i < stars and not blink:
			ui.draw_colored_polygon(pts, Color(1, 0.95, 0.75))
		else:
			var cl := PackedVector2Array(pts)
			cl.append(pts[0])
			ui.draw_polyline(cl, Color(1, 1, 1, 0.4), 3.0, true)

	if cur_weapon > 0 and ((not in_car) or is_passenger) and not in_heli and not dead and aim_blend > 0.2:
		var cc := s * 0.5
		var ca := Color(1, 1, 1, 0.9 * aim_blend)
		ui.draw_circle(cc, 3.0, ca)
		ui.draw_line(cc + Vector2(-24, 0), cc + Vector2(-9, 0), ca, 3.0)
		ui.draw_line(cc + Vector2(24, 0), cc + Vector2(9, 0), ca, 3.0)
		ui.draw_line(cc + Vector2(0, -24), cc + Vector2(0, -9), ca, 3.0)
		ui.draw_line(cc + Vector2(0, 24), cc + Vector2(0, 9), ca, 3.0)

	if hit_marker_t > 0.0:
		var hc := s * 0.5
		var hcol := Color(1.0, 0.35, 0.2, clampf(hit_marker_t / 0.2, 0.0, 1.0))
		for sx in [-1.0, 1.0]:
			for sy in [-1.0, 1.0]:
				ui.draw_line(hc + Vector2(sx * 9.0, sy * 9.0), hc + Vector2(sx * 20.0, sy * 20.0), hcol, 3.0)
	if hp < 40.0 and not dead:
		var va := clampf((40.0 - hp) / 40.0, 0.0, 1.0) * (0.55 + 0.45 * sin(time * 5.0))
		ui.draw_texture_rect(_vignette_tex(), Rect2(Vector2.ZERO, s), false, Color(1, 1, 1, va))
	if dest_set:
		_txt(ui, "%d m" % int(_route_len()), Vector2(mr.position.x + mr.size.x * 0.5, mr.end.y + 142.0), 30, Color(0.55, 0.82, 1.0))
	if arrived_t > 0.0:
		_txt(ui, "ARRIVED", Vector2(s.x * 0.5, 150.0), 60, Color(1, 1, 1))
	if toast_t > 0.0:
		var lines := toast_msg.split("\n")
		for i in lines.size():
			ui.draw_string(ThemeDB.fallback_font, Vector2(s.x * 0.5 - 600.0, 250.0 + float(i) * 40.0), lines[i], HORIZONTAL_ALIGNMENT_CENTER, 1200, 30, Color(1, 1, 1, clampf(toast_t, 0.0, 1.0)))

	if net != null and net.active and net.players.size() > 1:
		var ly := 330.0
		for pid in net.players.keys():
			var pn := String(net.players[pid]["name"])
			ui.draw_string(ThemeDB.fallback_font, Vector2(30, ly), "%s%s" % [pn, " (you)" if int(pid) == net.my_id else ""], HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Color(0.5, 1, 0.6, 0.9))
			ly += 28.0
	var clk_h := int(day_t * 24.0) % 24
	var clk_m := int(fmod(day_t * 24.0, 1.0) * 60.0)
	_txt(ui, "%02d:%02d" % [clk_h, clk_m], Vector2(s.x * 0.5 - 300.0, 62.0), 26, Color(1, 1, 1, 0.85))
	if rain_i > 0.3:
		_txt(ui, "RAIN", Vector2(s.x * 0.5 - 300.0, 90.0), 18, Color(0.6, 0.8, 1.0, 0.9))
	if in_car and car_hp < 30.0 and car_wreck_t <= 0.0 and (int(time * 4.0) % 2 == 0):
		_txt(ui, "ENGINE ON FIRE!", Vector2(s.x * 0.5, 175.0), 38, Color(1.0, 0.45, 0.1))
	_draw_mission(s)
	if apps != null:
		apps.draw_hud(ui)
	if dead:
		ui.draw_rect(Rect2(Vector2.ZERO, s), Color(0.4, 0, 0, 0.5))
		_txt(ui, "WASTED", s * 0.5, 130, Color(0.9, 0.1, 0.1))


func _draw_phone() -> void:
	var r := _prect()
	var vs := _vp()
	if r.position.y > vs.y:
		return
	pc.draw_set_transform(r.position, 0.0, Vector2(phone_scale, phone_scale))
	pc.draw_style_box(sb_body, Rect2(0, 0, 440, 900))
	pc.draw_rect(Rect2(20, 20, 400, 860), Color(0, 0, 0))
	if apps != null:
		apps.draw_bg(pc, false)
		apps.draw_home(pc)
		apps.draw_home_dim(pc)
	pc.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_app_layer() -> void:
	if apps == null:
		return
	var A: Rect2 = apps.anim_rect()
	var tot := A.size.x / 400.0 * phone_scale
	var off := app_draw.size * 0.5 - Vector2(220, 450) * tot
	app_draw.draw_set_transform(off, 0.0, Vector2(tot, tot))
	apps.draw_bg(app_draw, true)
	apps.draw(app_draw)
	app_draw.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	apps.draw_launch_overlay(app_draw)


func _draw_phone_top() -> void:
	var r := _prect()
	var vs := _vp()
	if r.position.y > vs.y:
		return
	pc_top.draw_set_transform(r.position, 0.0, Vector2(phone_scale, phone_scale))
	pc_top.draw_style_box(sb_bezel, Rect2(0, 0, 440, 900))
	pc_top.draw_style_box(sb_frame, Rect2(0, 0, 440, 900))
	pc_top.draw_style_box(sb_notch, Rect2(160, 32, 120, 34))
	pc_top.draw_circle(Vector2(256, 49), 6.0, Color(0.08, 0.1, 0.18))
	var t := Time.get_time_dict_from_system()
	pc_top.draw_string(ThemeDB.fallback_font, Vector2(56, 57), "%02d:%02d" % [t["hour"], t["minute"]], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	for i in 4:
		var bh := 6.0 + float(i) * 4.0
		pc_top.draw_rect(Rect2(298.0 + float(i) * 8.0, 56.0 - bh, 5.0, bh), Color(1, 1, 1, 0.95))
	pc_top.draw_string(ThemeDB.fallback_font, Vector2(336, 57), "5G", HORIZONTAL_ALIGNMENT_LEFT, -1, 20, Color(1, 1, 1, 0.85))
	pc_top.draw_rect(Rect2(366, 40, 34, 17), Color(1, 1, 1, 0.9), false, 2.0)
	pc_top.draw_rect(Rect2(369, 43, 28, 11), Color(0.4, 0.9, 0.5))
	pc_top.draw_rect(Rect2(401, 45, 3, 7), Color(1, 1, 1, 0.9))
	pc_top.draw_style_box(sb_homebar, Rect2(150, 854, 140, 6))
	pc_top.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw_wheel() -> void:
	var s := _vp()
	var a := wheel_a * wheel_a * (3.0 - 2.0 * wheel_a)
	var ctr := s * 0.5
	var tt := float(Time.get_ticks_msec()) / 1000.0
	# خلفية زرقاء خفيفة (تأثير الحركة البطيئة) — تقدر تشوف اللعبة وتمشي
	wheel.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.06, 0.16, 0.42 * a))
	wheel.draw_arc(ctr, 250.0 * a, 0.0, TAU, 72, Color(1, 1, 1, 0.16 * a), 2.0, true)
	for i in WEAPONS.size():
		var pos := ctr + (_wheel_pos(i) - ctr) * a
		var sel := i == cur_weapon
		var rr := 84.0 * lerpf(0.5, 1.0, a)
		if sel:
			var pulse := 6.0 * (0.5 + 0.5 * sin(tt * 5.0))
			wheel.draw_circle(pos, rr + 10.0 + pulse, Color(0.3, 0.6, 1.0, 0.25 * a))
		wheel.draw_circle(pos + Vector2(0, 4), rr, Color(0, 0, 0, 0.35 * a))
		wheel.draw_circle(pos, rr, Color(0.22, 0.5, 0.95, 0.92 * a) if sel else Color(0.1, 0.13, 0.2, 0.9 * a))
		wheel.draw_arc(pos, rr, 0.0, TAU, 40, Color(1, 1, 1, (0.95 if sel else 0.4) * a), 4.0, true)
		var w: Dictionary = WEAPONS[i]
		_icon(wheel, "punch" if i == 0 else "guns", pos + Vector2(0, -30) * a, 20.0 * a)
		_txt(wheel, String(w["name"]), pos + Vector2(0, 20) * a, int(24.0 * a) + 1)
		if i > 0:
			_txt(wheel, "%d / %d" % [ammo_mag[i], ammo_res[i]], pos + Vector2(0, 48) * a, int(19.0 * a) + 1, Color(1, 1, 1, 0.8))
	wheel.draw_circle(ctr, 70.0 * a, Color(0.05, 0.07, 0.12, 0.85 * a))
	wheel.draw_arc(ctr, 70.0 * a, 0.0, TAU, 40, Color(1, 1, 1, 0.6 * a), 3.0, true)
	_txt(wheel, "WEAPONS", ctr + Vector2(0, -8), int(24.0 * a) + 1)
	_txt(wheel, "TAP TO CLOSE", ctr + Vector2(0, 18), int(14.0 * a) + 1, Color(1, 1, 1, 0.6))


func _draw_gauge() -> void:
	var s := _vp()
	var c := Vector2(s.x * 0.5, s.y - 150.0)
	var r := 120.0
	var kmh := absf(car_speed) * 3.6
	var ratio := clampf(kmh / GAUGE_MAX, 0.0, 1.0)
	var a0 := deg_to_rad(135.0)
	var sweep := deg_to_rad(270.0)

	# قرص زجاجي داكن مع ظل ناعم
	for i in 7:
		ui.draw_circle(c + Vector2(0, 7), r + 26.0 + float(i) * 2.2, Color(0, 0, 0, 0.035))
	ui.draw_circle(c, r + 24.0, Color(0.03, 0.05, 0.09, 0.66))
	ui.draw_circle(c, r - 22.0, Color(1, 1, 1, 0.035))
	ui.draw_arc(c, r + 24.0, 0.0, TAU, 96, Color(1, 1, 1, 0.4), 2.5, true)
	ui.draw_arc(c, r - 24.0, a0, a0 + sweep, 64, Color(1, 1, 1, 0.14), 1.5, true)

	# حلقة LED مقسمة: سماوي ثم كهرماني ثم أحمر
	var nseg := 45
	var step := sweep / float(nseg)
	for i in nseg:
		var f := float(i) / float(nseg - 1)
		var lit := (float(i) + 0.5) / float(nseg) <= ratio
		var col := Color(0.2, 0.85, 1.0).lerp(Color(1.0, 0.75, 0.2), clampf((f - 0.5) / 0.25, 0.0, 1.0)).lerp(Color(1.0, 0.2, 0.2), clampf((f - 0.75) / 0.2, 0.0, 1.0))
		var cc := Color(1, 1, 1, 0.13)
		if lit:
			cc = col
		elif f > 0.8:
			cc = Color(1.0, 0.25, 0.25, 0.2)
		var s0 := a0 + step * float(i) + step * 0.12
		var s1 := a0 + step * float(i) + step * 0.88
		if lit:
			ui.draw_arc(c, r, s0, s1, 4, Color(col.r, col.g, col.b, 0.28), 19.0, true)
		ui.draw_arc(c, r, s0, s1, 4, cc, 12.0, true)

	# أرقام السرعة
	for i in range(0, 12, 2):
		var f2 := float(i) / 11.0
		var ang := a0 + sweep * f2
		var dir := Vector2(cos(ang), sin(ang))
		_txt(ui, str(i * 20), c + dir * (r - 30.0), 16, Color(1, 1, 1, 0.62))

	# مؤشر الرأس
	var na := a0 + sweep * ratio
	var nd := Vector2(cos(na), sin(na))
	ui.draw_circle(c + nd * (r + 20.0), 6.0, Color(1, 1, 1, 0.95))

	# ناقل الحركة
	var g := "N"
	var gc := Color(1, 1, 1, 0.6)
	if car_speed > 0.8:
		g = "D"
		gc = Color(0.3, 1, 0.5)
	elif car_speed < -0.8:
		g = "R"
		gc = Color(1, 0.6, 0.2)
	var gp := c + Vector2(0, -50.0)
	ui.draw_circle(gp, 20.0, Color(gc.r, gc.g, gc.b, 0.16))
	ui.draw_arc(gp, 20.0, 0.0, TAU, 28, Color(gc.r, gc.g, gc.b, 0.85), 2.5, true)
	_txt(ui, g, gp, 26, gc)
	_txt(ui, str(int(kmh)), c + Vector2(0, 12.0), 66)
	_txt(ui, "KM/H", c + Vector2(0, 54.0), 17, Color(1, 1, 1, 0.55))

	# صحة السيارة: 10 شرائح
	var chf := clampf(car_hp / 100.0, 0.0, 1.0)
	var hcol := Color(1.0, 0.25, 0.2).lerp(Color(0.3, 0.95, 0.5), chf)
	for i in 10:
		var on := float(i) < ceilf(chf * 10.0)
		var rx := c.x - 49.0 + float(i) * 10.0
		ui.draw_rect(Rect2(rx, c.y + 74.0, 8.0, 7.0), hcol if on else Color(1, 1, 1, 0.14))


func _mp(w: Vector2, origin: Vector2, w_off: Vector2, sc: float, rot: float) -> Vector2:
	return origin + ((w + w_off) * sc).rotated(rot)


func _wrect(c: Control, r: Rect2, o: Vector2, wo: Vector2, sc: float, rot: float, col: Color) -> void:
	var pts := PackedVector2Array([
		_mp(r.position, o, wo, sc, rot),
		_mp(r.position + Vector2(r.size.x, 0), o, wo, sc, rot),
		_mp(r.end, o, wo, sc, rot),
		_mp(r.position + Vector2(0, r.size.y), o, wo, sc, rot)
	])
	c.draw_colored_polygon(pts, col)


func _clamp_blip(p: Vector2, origin: Vector2, circle_r: float, bounds: Rect2) -> Vector2:
	if circle_r > 0.0:
		return origin + (p - origin).limit_length(circle_r)
	return Vector2(clampf(p.x, bounds.position.x + 12.0, bounds.end.x - 12.0), clampf(p.y, bounds.position.y + 12.0, bounds.end.y - 12.0))


func _arrow_pts(pp: Vector2, d: Vector2, perp: Vector2, k: float) -> PackedVector2Array:
	return PackedVector2Array([
		pp + d * 18.0 * k,
		pp - d * 11.0 * k + perp * 11.5 * k,
		pp - d * 5.0 * k,
		pp - d * 11.0 * k - perp * 11.5 * k
	])


func _blip_dot(c: Control, p: Vector2, r: float, col: Color) -> void:
	c.draw_circle(p + Vector2(0, 1.5), r + 2.5, Color(0, 0, 0, 0.18))
	c.draw_circle(p, r + 2.5, Color(1, 1, 1, 0.97))
	c.draw_circle(p, r, col)


func _draw_map_content(c: Control, o: Vector2, wo: Vector2, sc: float, k: float, rot: float, circle_r: float, bounds: Rect2, cull: float) -> void:
	var pc2 := -wo
	for r in block_rects:
		if cull > 0.0 and (r.get_center() - pc2).length() > cull:
			continue
		_wrect(c, r, o, wo, sc, rot, Color(0.58, 0.65, 0.76, 0.24))
	for r in bld_rects:
		if cull > 0.0 and (r.get_center() - pc2).length() > cull:
			continue
		_wrect(c, r, o, wo, sc, rot, Color(0.36, 0.44, 0.58, 0.42))
	var lc := Color(0.95, 0.72, 0.2, 0.5)
	for i in range(-3, 4):
		var a := float(i) * BLOCK
		c.draw_line(_mp(Vector2(a, -ROAD_MAX), o, wo, sc, rot), _mp(Vector2(a, ROAD_MAX), o, wo, sc, rot), lc, 1.2 * k)
		c.draw_line(_mp(Vector2(-ROAD_MAX, a), o, wo, sc, rot), _mp(Vector2(ROAD_MAX, a), o, wo, sc, rot), lc, 1.2 * k)

	if route.size() >= 2:
		var pts := PackedVector2Array()
		for v in route:
			pts.append(_mp(v, o, wo, sc, rot))
		c.draw_polyline(pts, Color(1, 1, 1, 0.95), 9.0 * k, true)
		c.draw_polyline(pts, Color(0.08, 0.48, 1.0), 5.0 * k, true)

	if dest_set:
		var dp := _clamp_blip(_mp(dest, o, wo, sc, rot), o, circle_r, bounds)
		var pulse := fmod(time, 1.4) / 1.4
		c.draw_arc(dp, (11.0 + 18.0 * pulse) * k, 0.0, TAU, 32, Color(0.95, 0.2, 0.4, (1.0 - pulse) * 0.7), 2.5 * k, true)
		_blip_dot(c, dp, 8.0 * k, Color(0.95, 0.2, 0.4))
		c.draw_circle(dp, 3.0 * k, Color.WHITE)

	var flash := int(time * 4.0) % 2 == 0
	var pol := Color(0.2, 0.45, 1.0) if flash else Color(1.0, 0.18, 0.18)
	for cop in cops:
		var cpp := _clamp_blip(_mp(Vector2(cop.position.x, cop.position.z), o, wo, sc, rot), o, circle_r, bounds)
		_blip_dot(c, cpp, 6.5 * k, pol)
	for off in officers:
		if not off.dead:
			var opp := _clamp_blip(_mp(Vector2(off.position.x, off.position.z), o, wo, sc, rot), o, circle_r, bounds)
			c.draw_circle(opp, 5.0 * k, Color(1, 1, 1, 0.95))
			c.draw_circle(opp, 3.4 * k, pol)

	if not in_car:
		var cp := _clamp_blip(_mp(Vector2(car.position.x, car.position.z), o, wo, sc, rot), o, circle_r, bounds)
		_blip_dot(c, cp, 6.0 * k, Color(0.15, 0.62, 1.0))
		c.draw_circle(cp, 2.2 * k, Color(1, 1, 1, 0.9))
	if heli != null and not in_heli:
		var hpp := _clamp_blip(_mp(Vector2(heli.position.x, heli.position.z), o, wo, sc, rot), o, circle_r, bounds)
		_blip_dot(c, hpp, 6.0 * k, Color(1.0, 0.6, 0.15))
	if chase != null and chase.heli != null and is_instance_valid(chase.heli):
		var php := _clamp_blip(_mp(Vector2(chase.heli.position.x, chase.heli.position.z), o, wo, sc, rot), o, circle_r, bounds)
		_blip_dot(c, php, 7.0 * k, pol)

	var p3 := car.position if in_car else player.position
	var pp := _mp(Vector2(p3.x, p3.z), o, wo, sc, rot)
	var yaw := _cur_yaw()
	var d := Vector2(-sin(yaw), -cos(yaw)).rotated(rot)
	var perp := Vector2(-d.y, d.x)
	# مخروط الرؤية
	var cone := PackedVector2Array([pp])
	var ccols := PackedColorArray([Color(0.1, 0.5, 1.0, 0.5)])
	for i in 11:
		var ang := -0.55 + 1.1 * float(i) / 10.0
		cone.append(pp + d.rotated(ang) * 82.0 * k)
		ccols.append(Color(0.1, 0.5, 1.0, 0.0))
	c.draw_polygon(cone, ccols)
	# السهم
	var sh := _arrow_pts(pp + Vector2(1.5, 2.5) * k, d, perp, k * 1.25)
	c.draw_colored_polygon(sh, Color(0, 0, 0, 0.25))
	c.draw_colored_polygon(_arrow_pts(pp, d, perp, k * 1.28), Color(1, 1, 1, 1))
	c.draw_colored_polygon(_arrow_pts(pp, d, perp, k * 0.98), Color(0.08, 0.45, 1.0))


func _draw_mini() -> void:
	var sz := mini.size
	var ctr := sz * 0.5
	var rad := sz.x * 0.5
	var p3 := car.position if in_car else player.position
	var ppos := Vector2(p3.x, p3.z)
	var sc := sz.x / mini_view
	var rot := _mini_rot()
	_draw_map_content(mini, ctr, -ppos, sc, 1.0, rot, rad - 18.0, Rect2(Vector2.ZERO, sz), rad / sc + 45.0)


func _draw_mini_top() -> void:
	var mr := _mini_rect()
	var ctr := mr.get_center()
	var rad := mr.size.x * 0.5
	var rot := _mini_rot()
	var ring := Color(1, 1, 1, 0.95)
	if stars > 0 and not dead:
		ring = Color(0.25, 0.5, 1.0, 0.98) if int(time * 4.0) % 2 == 0 else Color(1.0, 0.25, 0.25, 0.98)
	# حافة زجاجية
	mini_top.draw_arc(ctr, rad - 1.5, 0.0, TAU, 128, Color(1, 1, 1, 0.55), 2.0, true)
	mini_top.draw_arc(ctr, rad + 2.5, 0.0, TAU, 128, ring, 5.0, true)
	mini_top.draw_arc(ctr, rad + 6.5, 0.0, TAU, 128, Color(0, 0, 0, 0.16), 2.0, true)
	# علامات الاتجاهات (تدور مع الخريطة)
	for i in 36:
		var dir := Vector2(0, -1).rotated(TAU * float(i) / 36.0 + rot)
		var long := i % 9 == 0
		var r0 := rad - (13.0 if long else 9.0)
		mini_top.draw_line(ctr + dir * r0, ctr + dir * (rad - 3.0), Color(0.12, 0.16, 0.24, 0.55 if long else 0.32), 2.0 if long else 1.5, true)
	var cards := ["N", "E", "S", "W"]
	for i in 4:
		var cd := Vector2(0, -1).rotated(float(i) * PI * 0.5 + rot)
		var cpos := ctr + cd * (rad - 27.0)
		if i == 0:
			mini_top.draw_circle(cpos, 14.0, Color(1, 1, 1, 0.95))
			mini_top.draw_arc(cpos, 14.0, 0.0, TAU, 24, Color(0.9, 0.15, 0.15, 0.9), 2.0, true)
			_txt(mini_top, cards[i], cpos, 19, Color(0.9, 0.15, 0.15))
		else:
			_txt(mini_top, cards[i], cpos, 16, Color(0.12, 0.16, 0.24, 0.75))
	# زر التكبير
	var ec := ctr + Vector2(1, 1).normalized() * (rad - 4.0)
	mini_top.draw_circle(ec + Vector2(0, 2), 19.0, Color(0, 0, 0, 0.2))
	mini_top.draw_circle(ec, 19.0, Color(0.1, 0.14, 0.22, 0.94))
	mini_top.draw_arc(ec, 19.0, 0.0, TAU, 28, Color(1, 1, 1, 0.9), 2.0, true)
	mini_top.draw_line(ec + Vector2(-7, 0), ec + Vector2(7, 0), Color.WHITE, 3.0)
	mini_top.draw_line(ec + Vector2(0, -7), ec + Vector2(0, 7), Color.WHITE, 3.0)


func _draw_big() -> void:
	var s := _vp()
	var br := _big_rect()
	var sc := br.size.x / (MAP_HALF * 2.0)
	big.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.04, 0.08, 0.28))
	big.draw_style_box(sb_plate, br.grow(10.0))
	_draw_map_content(big, br.position, Vector2(MAP_HALF, MAP_HALF), sc, 1.7, 0.0, -1.0, br, -1.0)
	# شارة الشمال
	var nb := br.position + Vector2(44, 44)
	big.draw_circle(nb + Vector2(0, 2), 24.0, Color(0, 0, 0, 0.2))
	big.draw_circle(nb, 24.0, Color(1, 1, 1, 0.97))
	big.draw_arc(nb, 24.0, 0.0, TAU, 32, Color(0.9, 0.15, 0.15, 0.9), 2.5, true)
	_txt(big, "N", nb, 26, Color(0.9, 0.15, 0.15))
	# مقياس 100 متر
	var bx := br.position.x + 28.0
	var by := br.end.y - 30.0
	var bl := 100.0 * sc
	var dk := Color(0.12, 0.16, 0.24, 0.8)
	big.draw_line(Vector2(bx, by), Vector2(bx + bl, by), dk, 4.0, true)
	big.draw_line(Vector2(bx, by - 8.0), Vector2(bx, by + 8.0), dk, 3.0)
	big.draw_line(Vector2(bx + bl, by - 8.0), Vector2(bx + bl, by + 8.0), dk, 3.0)
	_txt(big, "100 m", Vector2(bx + bl * 0.5, by - 22.0), 20, dk)

	var cr := _close_rect()
	big.draw_style_box(sb_btn, cr)
	_txt(big, "CLOSE", cr.position + cr.size * 0.5, 36)
	var kr := _clear_rect()
	big.draw_style_box(sb_btn, kr)
	_txt(big, "CLEAR", kr.position + kr.size * 0.5, 36)

	var lx := br.position.x * 0.5
	_txt(big, "TAP THE MAP", Vector2(lx, 200.0), 40)
	_txt(big, "TO SET A WAYPOINT", Vector2(lx, 250.0), 28, Color(1, 1, 1, 0.7))
	if dest_set:
		_txt(big, "%d m" % int(_route_len()), Vector2(lx, 340.0), 64, Color(0.55, 0.82, 1.0))


# ---------------------------------------------------------------- map / phone logic

func _clear_touch_ids() -> void:
	stick_id = -1
	stick_vec = Vector2.ZERO
	look_id = -1
	jump_id = -1
	fire_id = -1
	down_id = -1
	_clear_drive_ids()


func _set_map(open: bool) -> void:
	map_open = open
	big.visible = open
	big_blur.visible = open
	if open:
		_clear_touch_ids()


func _set_wheel(open: bool) -> void:
	if open == wheel_open:
		return
	wheel_open = open
	# ما نمسح اللمسات: تقدر تمشي وتتحرك وانت تختار السلاح (الحركة بطيئة)


func _set_phone(open: bool) -> void:
	if open == phone_open:
		return
	phone_open = open
	a_cur = ""
	if open:
		aim_t = 0.0
		phone_raise_t = 0.0
		var rn := _wa(9, "raise")
		if rn != "" and anim_player != null and not in_car and not in_heli:
			phone_raise_t = clampf(anim_player.get_animation(rn).length, 0.3, 2.5)


func _phone_touch(p: Vector2) -> void:
	var r := _prect()
	var lp := (p - r.position) / phone_scale
	if apps != null:
		apps.touch(lp)
		return
	if lp.distance_to(Vector2(220, 845)) < 40.0:
		_set_phone(false)


func _phone_app(i: int) -> void:
	if i == 0:
		_set_phone(false)
		_set_map(true)
	elif i == 1:
		if in_car:
			_toast("YOU ARE IN THE CAR")
			return
		var f := Vector2(-sin(cam_yaw), -cos(cam_yaw))
		var tgt := _snap_to_road(Vector2(player.position.x, player.position.z) + f * 10.0)
		car.position = Vector3(tgt.x, 0.3, tgt.y)
		car.velocity = Vector3.ZERO
		car_speed = 0.0
		car.rotation.y = snappedf(cam_yaw, PI * 0.5)
		_car_repair()
		_toast("YOUR CAR IS HERE")
		_set_phone(false)
	elif i == 2:
		_set_phone(false)
		_set_wheel(true)
	elif i == 3:
		if not dest_set:
			_toast("SET A WAYPOINT ON THE MAP")
			return
		var tgt2 := _snap_to_road(dest)
		var np := Vector3(tgt2.x, 0.3, tgt2.y)
		if in_car:
			car.position = np
			car.velocity = Vector3.ZERO
			car_speed = 0.0
			player.position = np
		elif in_heli:
			heli.position = Vector3(np.x, 12.0, np.z)
			player.position = heli.position
		else:
			player.position = np
			player.velocity = Vector3.ZERO
		cam.position = np + Vector3(0, 3, 6)
		_clear_route()
		arrived_t = 3.0
		_set_phone(false)
	elif apps != null:
		apps.open_app(i)
	else:
		_toast("COMING SOON")


func _set_dest(w: Vector2) -> void:
	dest = Vector2(clampf(w.x, -MAP_HALF, MAP_HALF), clampf(w.y, -MAP_HALF, MAP_HALF))
	dest_set = true
	dest_marker.position = Vector3(dest.x, 60.0, dest.y)
	dest_marker.visible = true
	_update_route()


func _clear_route() -> void:
	dest_set = false
	route.clear()
	dest_marker.visible = false


func _update_route() -> void:
	if not dest_set:
		return
	var p3 := car.position if in_car else player.position
	var p := Vector2(p3.x, p3.z)
	var path := astar.get_point_path(_node_for(p), _node_for(dest))
	route.clear()
	route.append(p)
	var start_i := 0
	if path.size() >= 2:
		var seg := path[1] - path[0]
		var t := (p - path[0]).dot(seg) / seg.length_squared()
		if t > 0.0 and t < 1.0 and (path[0] + seg * t).distance_to(p) < 9.0:
			start_i = 1
	for i in range(start_i, path.size()):
		route.append(path[i])
	route.append(dest)


func _route_len() -> float:
	var total := 0.0
	for i in range(route.size() - 1):
		total += route[i].distance_to(route[i + 1])
	return total


# ---------------------------------------------------------------- input

func _input(event: InputEvent) -> void:
	if menu_active:
		return
	var half := _vp().x * 0.5
	if event is InputEventScreenTouch:
		var p: Vector2 = event.position
		if event.pressed:
			if map_open:
				if _close_rect().has_point(p):
					_set_map(false)
				elif _clear_rect().has_point(p):
					_clear_route()
				elif _big_rect().has_point(p):
					var sc := _big_rect().size.x / (MAP_HALF * 2.0)
					_set_dest((p - _big_rect().position) / sc - Vector2(MAP_HALF, MAP_HALF))
				return
			if wheel_open:
				for i in WEAPONS.size():
					if p.distance_to(_wheel_pos(i)) < 90.0:
						_set_weapon(i)
						_set_wheel(false)
						return
				if p.distance_to(_vp() * 0.5) < 80.0:
					_set_wheel(false)
					return
				# باقي اللمسات تكمل عادي (تمشي وانت تختار)
			if phone_t > 0.35 and _prect().has_point(p):
				_phone_touch(p)
				return
			if dead:
				return
			if mis_state == 1:
				if _mis_accept_rect().has_point(p):
					_mis_accept()
					return
				if _mis_skip_rect().has_point(p):
					mis_state = 0
					mis_cd = 25.0
					return
			if p.distance_to(_view_center()) < 55.0:
				_toggle_view()
				return
			if in_car and p.distance_to(_radio_center()) < 55.0:
				_radio_next()
				return
			if in_car and not is_passenger and scene_kind == 0:
				var ah := _arrow_hit(p)
				if ah == "L":
					left_id = event.index
				elif ah == "R":
					right_id = event.index
				elif ah == "U":
					gas_id = event.index
				elif ah == "D":
					rev_id = event.index
				if ah != "":
					return
			if near_trunk and not in_car and p.distance_to(_trunk_center()) < 80.0:
				_scene_start(3)
				return
			if p.distance_to(_mini_rect().get_center()) < MINI_W * 0.5 + 12.0:
				_set_map(true)
				return
			if p.distance_to(_phone_btn_center()) < 70.0:
				_set_phone(not phone_open)
				return
			if (in_car or near_car or in_heli or near_heli) and p.distance_to(_act_center()) < 95.0:
				var use_heli := in_heli
				if not use_heli and near_heli and not in_car:
					use_heli = (not near_car) or (player.position.distance_to(heli.position) < player.position.distance_to(car.position))
				if use_heli:
					_toggle_heli()
				else:
					_toggle_car()
				return
			if in_heli:
				if p.distance_to(_fire_center()) < 115.0:
					down_id = event.index
					return
			elif (not in_car) or is_passenger:
				if p.distance_to(_fire_center()) < 115.0:
					if phone_open:
						_set_phone(false)
					fire_id = event.index
					fire_queued = true
					return
				if p.distance_to(_wpn_center()) < 85.0:
					_set_wheel(true)
					return
			if _can_slide() and p.distance_to(_act_center()) < 80.0:
				want_slide = true
				return
			if p.distance_to(_jump_center()) < 100.0:
				jump_id = event.index
				if not in_car and not in_heli:
					want_jump = true
				return
			if p.x < half and stick_id == -1 and not (in_car and not is_passenger):
				stick_id = event.index
				stick_origin = p
				stick_vec = Vector2.ZERO
			elif p.x >= half and look_id == -1:
				look_id = event.index
		else:
			if event.index == stick_id:
				stick_id = -1
				stick_vec = Vector2.ZERO
			elif event.index == look_id:
				look_id = -1
			elif event.index == jump_id:
				jump_id = -1
			elif event.index == fire_id:
				fire_id = -1
			elif event.index == down_id:
				down_id = -1
			elif event.index == left_id:
				left_id = -1
			elif event.index == right_id:
				right_id = -1
			elif event.index == gas_id:
				gas_id = -1
			elif event.index == rev_id:
				rev_id = -1
	elif event is InputEventScreenDrag:
		if map_open:
			return
		if event.index == stick_id:
			stick_vec = (event.position - stick_origin).limit_length(RADIUS) / RADIUS
		elif event.index == look_id or event.index == fire_id:
			var fine := 0.72 if (aim_t > 0.0 and cur_weapon > 0 and not in_car) else 1.0
			cam_yaw -= event.relative.x * 0.005 * float(gset["sens"]) * fine
			if aim_t > 0.0 and cur_weapon > 0 and not in_car and not in_heli and not fp_view:
				aim_pitch = clampf(aim_pitch + event.relative.y * 0.004 * float(gset["sens"]) * fine, -0.2, 0.7)
			else:
				cam_pitch = clampf(cam_pitch + event.relative.y * 0.004 * float(gset["sens"]), -0.9 if fp_view else -0.1, 0.9 if fp_view else 0.8)


# ---------------------------------------------------------------- physics

func _physics_process(delta: float) -> void:
	time += delta
	aim_t = maxf(aim_t - delta, 0.0)
	punch_t = maxf(punch_t - delta, 0.0)
	hurt_flash = maxf(hurt_flash - delta, 0.0)
	hit_marker_t = maxf(hit_marker_t - delta, 0.0)
	fire_anim_t = maxf(fire_anim_t - delta, 0.0)
	raise_t = maxf(raise_t - delta, 0.0)
	phone_raise_t = maxf(phone_raise_t - delta, 0.0)
	recoil = move_toward(recoil, 0.0, 0.6 * delta)
	fire_slow_t = maxf(fire_slow_t - delta, 0.0)
	police_called = maxf(police_called - delta, 0.0)

	var armed_now := aim_t > 0.0 and cur_weapon > 0 and not in_car and not in_heli and not phone_open
	if armed_now and not prev_armed:
		raise_t = 0.5
		a_cur = ""
	prev_armed = armed_now

	var input := stick_vec
	if input == Vector2.ZERO:
		input = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if in_car and not is_passenger:
		var ax := (1.0 if right_id != -1 else 0.0) - (1.0 if left_id != -1 else 0.0)
		var ay := (1.0 if rev_id != -1 else 0.0) - (1.0 if gas_id != -1 else 0.0)
		if ax != 0.0 or ay != 0.0:
			input = Vector2(ax, ay)
	if scene_kind != 0:
		input = Vector2.ZERO
	if dead:
		input = Vector2.ZERO

	near_car = (not in_car) and (not in_heli) and (not dead) and car_wreck_t <= 0.0 and player.position.distance_to(car.position) < 6.0
	near_heli = heli != null and (not in_heli) and (not in_car) and (not dead) and player.position.distance_to(heli.position) < 7.0
	near_trunk = (not in_car) and (not in_heli) and (not dead) and car_wreck_t <= 0.0 and scene_kind == 0 and player.position.distance_to(car.global_transform * Vector3(0.0, 0.0, car_bb.position.z + car_bb.size.z + 0.5)) < 3.2

	if not in_car and not in_heli and look_id == -1 and not armed_now and not dead:
		cam_yaw -= input.x * 1.3 * clampf(-input.y, 0.0, 1.0) * delta

	if in_heli:
		_fly(delta, input, not dead, jump_id != -1, down_id != -1)
		player.position = heli.position
		_car_step(delta, Vector2.ZERO, false, true)
	elif in_car:
		if is_passenger:
			_car_step(delta, Vector2.ZERO, false, true)
		else:
			_car_step(delta, input, not dead, jump_id != -1)
		player.position = car.position
		if heli != null:
			_fly(delta, Vector2.ZERO, false, false, false)
	else:
		_car_step(delta, Vector2.ZERO, false, true)
		if scene_kind == 0:
			_walk(delta, input)
		else:
			_scene_step(delta)
		if heli != null:
			_fly(delta, Vector2.ZERO, false, false, false)

	if in_car or in_heli or dead or scene_kind != 0:
		parkour.cancel()
		parkour.ready_kind = ""
	_update_player_ik(delta)
	_actors(delta)
	_fix_hold_scale()
	gun_node.visible = cur_weapon > 0 and not in_car and not in_heli and aim_t > 0.0 and not phone_open and not parkour.active()
	phone_node.visible = phone_open and not in_car and not in_heli and phone_t > 0.3

	_update_punch(delta)
	_try_fire(delta)
	_update_peds(delta)
	_update_remotes(delta)
	_update_cops(delta)
	_update_officers(delta)
	_update_wanted(delta)
	_update_car_fx(delta)
	_update_fire_spots(delta)
	_update_mission(delta)
	_update_car_extras(delta)
	_update_radio()
	_update_camera(delta)

	if in_car and absf(car_speed) > 7.0 and not dead:
		for p in peds:
			if not p.dead and p.position.distance_to(car.position) < 2.8:
				_kill_ped(p)

	if dead:
		wasted_t -= delta
		if wasted_t <= 0.0:
			_respawn()
	elif stars == 0 and hp < 100.0:
		hp = minf(hp + 2.0 * delta, 100.0)

	route_timer += delta
	if dest_set and route_timer > 0.4:
		route_timer = 0.0
		_update_route()
		var p3 := car.position if in_car else player.position
		if Vector2(p3.x, p3.z).distance_to(dest) < 10.0:
			_clear_route()
			arrived_t = 3.0


func _walk(delta: float, input: Vector2) -> void:
	if dead:
		parkour.cancel()
	var face := Vector3(0, 0, -1).rotated(Vector3.UP, model.rotation.y)
	if input.length() > 0.3:
		face = Vector3(input.x, 0, input.y).rotated(Vector3.UP, cam_yaw).normalized()
	if not parkour.active() and (want_jump or Input.is_action_just_pressed("ui_accept")):
		parkour.try_start(face)
	if parkour.active():
		want_jump = false
		parkour.step(delta)
		_animate(delta, true)
		return
	parkour.scan(delta, face)
	if want_slide:
		parkour.slide(speed)
		want_slide = false
	var mag := minf(input.length(), 1.0)
	var dir := Vector3(input.x, 0, input.y).rotated(Vector3.UP, cam_yaw)

	var armed := aim_t > 0.0 and cur_weapon > 0 and not phone_open
	# slows quickly when the shooting starts, picks up again gradually
	var firing := fire_slow_t > 0.0 or reloading and fire_id != -1
	fire_w = lerpf(fire_w, 1.0 if (armed and firing) else 0.0, 1.0 - exp(-(16.0 if firing else 3.5) * delta))
	var top := MAX_SPEED
	var move_rel := 0.0
	if mag > 0.05:
		move_rel = wrapf(atan2(-dir.x, -dir.z) - cam_yaw, -PI, PI)
	if armed:
		top = lerpf(float(AIM_SPEED[cur_weapon]), float(FIRE_SPEED[cur_weapon]), fire_w)
		# side steps and backing away are slower than walking forward
		top *= lerpf(1.0, 0.72, clampf((absf(move_rel) - 0.5) / 2.0, 0.0, 1.0))
		if reloading:
			top *= 0.85

	var target := Vector3.ZERO
	if mag > 0.05:
		target = dir.normalized() * (top * mag * mag)

	var hv := Vector3(player.velocity.x, 0, player.velocity.z)
	# weight: ramp up slower than stopping
	var rate := 22.0 if armed else 30.0
	if target.length() < hv.length():
		rate = 30.0 if armed else 42.0
	hv = hv.move_toward(target, rate * delta)

	# hips follow the steps while the chest stays on the target
	var want_off := 0.0
	backpedal = false
	if armed and not fp_view and mag > 0.05 and hv.length() > 0.5:
		var rel := move_rel
		if absf(rel) > 1.85:
			backpedal = true
			rel = wrapf(rel - PI, -PI, PI)
		want_off = clampf(rel, -1.0, 1.0)
	leg_off = lerpf(leg_off, want_off, 1.0 - exp(-9.0 * delta))
	var forced := parkour.forced_speed()
	if forced >= 0.0:
		var f := Vector3(0, 0, -1).rotated(Vector3.UP, model.rotation.y)
		hv = f * forced
		target = hv
		want_jump = false
	player.velocity.x = hv.x
	player.velocity.z = hv.z

	if player.is_on_floor():
		player.velocity.y = -1.0
		if want_jump or Input.is_action_just_pressed("ui_accept"):
			player.velocity.y = JUMP_V
	else:
		player.velocity.y -= GRAVITY * delta
	want_jump = false
	var vy_before := player.velocity.y
	player.move_and_slide()

	speed = hv.length()
	parkour.moves(delta, player.is_on_floor(), vy_before, speed)
	if speed > 0.8 and player.is_on_floor():
		step_t -= delta * clampf(speed, 0.0, 8.0) / 1.8
		if step_t <= 0.0:
			step_t = 1.0
			_sfx3d("step", player.position, -9.0 + clampf(speed, 0.0, 8.0) * 0.5, randf_range(0.85, 1.15), 40.0)
	if forced >= 0.0:
		pass
	elif aim_t > 0.0 or fp_view:
		var turn := float(AIM_TURN[cur_weapon])
		model.rotation.y = lerp_angle(model.rotation.y, cam_yaw + leg_off, 1.0 - exp(-turn * delta))
	elif target.length() > 0.1:
		var want_yaw := atan2(-target.x, -target.z)
		model.rotation.y = lerp_angle(model.rotation.y, want_yaw, 1.0 - exp(-14.0 * delta))

	_animate(delta, player.is_on_floor())


func _drive(delta: float, input: Vector2, driven: bool, handbrake: bool) -> void:
	var prev_speed := car_speed
	var ratio := clampf(absf(car_speed) / CAR_MAX, 0.0, 1.0)
	var throttle := -input.y if driven else 0.0
	var steer_in := input.x if driven else 0.0
	steer_in = steer_in * 0.6 + steer_in * absf(steer_in) * 0.4

	if throttle > 0.05:
		if car_speed < -0.5:
			car_speed = move_toward(car_speed, 0.0, CAR_BRAKE * delta)
		else:
			car_speed += CAR_ACCEL * throttle * (1.0 - ratio * ratio) * delta
	elif throttle < -0.05:
		if car_speed > 0.5:
			car_speed = move_toward(car_speed, 0.0, CAR_BRAKE * (-throttle) * delta)
		else:
			car_speed = move_toward(car_speed, -12.0 * (-throttle), 8.0 * delta)
	else:
		car_speed = move_toward(car_speed, 0.0, 5.0 * delta)

	if handbrake:
		car_speed = move_toward(car_speed, 0.0, (28.0 if driven else 14.0) * delta)
	car_speed = clampf(car_speed, -14.0, CAR_MAX)

	var max_steer := lerpf(0.55, 0.09, pow(ratio, 0.6))
	car_steer = lerpf(car_steer, steer_in * max_steer, 1.0 - exp(-10.0 * delta))
	var rot_rate := car_speed / WHEELBASE * tan(car_steer)
	if handbrake and driven and absf(car_speed) > 8.0:
		rot_rate *= 1.6
	car.rotation.y -= rot_rate * delta

	var f := -car.global_transform.basis.z
	car.velocity.x = f.x * car_speed
	car.velocity.z = f.z * car_speed
	if car.is_on_floor():
		car.velocity.y = -1.0
	else:
		car.velocity.y -= GRAVITY * delta
	car.move_and_slide()
	car_speed = car.velocity.dot(f)

	var accel := (car_speed - prev_speed) / maxf(delta, 0.0001)
	car_accel_s = lerpf(car_accel_s, clampf(accel, -30.0, 30.0), 1.0 - exp(-6.0 * delta))
	car_visual.rotation.x = car_accel_s * 0.0035
	car_visual.rotation.z = lerpf(car_visual.rotation.z, car_steer * ratio * 0.25, 1.0 - exp(-8.0 * delta))

	for i in car_wheels.size():
		var w := car_wheels[i]
		w.rotation.x = fmod(w.rotation.x - car_speed * delta / WHEEL_R, TAU)
		if i < 2:
			w.rotation.y = -car_steer

	_update_car_audio(delta, throttle, handbrake and driven, prev_speed)


func _update_camera(delta: float) -> void:
	if menu_active:
		_menu_camera(delta)
		return
	if fp_view and not in_heli:
		_fp_camera(delta)
		return
	var cratio := clampf(absf(car_speed) / CAR_MAX, 0.0, 1.0)
	var run_f := clampf(speed / MAX_SPEED, 0.0, 1.0)
	var base := player.position
	if in_car:
		base = car.position
	elif in_heli:
		base = heli.position
	var aiming := aim_t > 0.0 and cur_weapon > 0 and ((not in_car) or is_passenger) and not in_heli and not dead and not phone_open
	aim_blend = move_toward(aim_blend, 1.0 if aiming else 0.0, 4.0 * delta)

	var dist := 3.6
	var h := 1.55
	var shoulder := 0.55
	var follow := 14.0
	var pitch := cam_pitch
	if in_heli:
		dist = 15.0 + clampf(absf(heli_speed) / HELI_SPEED, 0.0, 1.0) * 4.0
		h = 4.0
		shoulder = 0.0
		follow = 10.0
		if look_id == -1:
			cam_yaw = lerp_angle(cam_yaw, heli.rotation.y, 1.0 - exp(-2.0 * delta))
	elif in_car:
		dist = 5.6 + cratio * 1.8
		h = 1.75
		shoulder = 0.0
		follow = 16.0
		if look_id == -1:
			cam_yaw = lerp_angle(cam_yaw, car.rotation.y, 1.0 - exp(-2.5 * delta))
	else:
		dist = lerpf(3.6 + run_f * 0.9, 2.3, aim_blend)
		h = lerpf(1.55, 1.6, aim_blend)
		shoulder = lerpf(0.55, 0.85, aim_blend)
		pitch = lerpf(cam_pitch, aim_pitch, aim_blend)
	pitch += recoil

	var tgt := base + Vector3(0, h, 0)
	var right := Vector3(cos(cam_yaw), 0, -sin(cam_yaw))
	tgt += right * shoulder
	var off := Vector3(0, 0, dist).rotated(Vector3.RIGHT, -pitch).rotated(Vector3.UP, cam_yaw)
	var desired := tgt + off

	var q := PhysicsRayQueryParameters3D.create(tgt, desired, 1)
	var ex: Array[RID] = [player.get_rid(), car.get_rid()]
	if heli != null:
		ex.append(heli.get_rid())
	q.exclude = ex
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	var kf := follow
	if not hit.is_empty():
		desired = hit["position"] + (tgt - desired).normalized() * 0.35
		kf = 30.0
	if cam_shake > 0.01:
		desired += Vector3(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * cam_shake * 0.35
		cam_shake = move_toward(cam_shake, 0.0, delta * 1.8)
	if cam_ease > 0.0:
		cam_ease = maxf(cam_ease - delta, 0.0)
		var er := cam_ease / 1.6
		kf = lerpf(kf, 2.2, er)
		cam_look = cam_look.lerp(tgt, 1.0 - exp(-lerpf(30.0, 3.0, er) * delta))
	else:
		cam_look = tgt
	cam.position = cam.position.lerp(desired, 1.0 - exp(-kf * delta))
	cam.look_at(cam_look)
	cam.rotate_object_local(Vector3.RIGHT, cam_kick)
	cam_kick *= exp(-11.0 * delta)

	var fov_t := 68.0 + run_f * 10.0 - 14.0 * aim_blend
	if in_car:
		fov_t = 66.0 + cratio * 26.0
	elif in_heli:
		fov_t = 70.0 + clampf(absf(heli_speed) / HELI_SPEED, 0.0, 1.0) * 14.0
	cam.fov = lerpf(cam.fov, fov_t, 1.0 - exp(-4.0 * delta))


# ---------------------------------------------------------------- animation

func _animate(delta: float, on_floor: bool) -> void:
	if anim_player != null:
		_animate_glb(on_floor)
		return
	if hips == null:
		return

	var k := 1.0 - exp(-18.0 * delta)
	var ka := 1.0 - exp(-9.0 * delta)

	if not on_floor:
		leg_l.rotation.x = lerpf(leg_l.rotation.x, 0.9, k)
		leg_r.rotation.x = lerpf(leg_r.rotation.x, -0.4, k)
		arm_l.rotation.x = lerpf(arm_l.rotation.x, 2.3, k)
		arm_r.rotation.x = lerpf(arm_r.rotation.x, 2.3, k)
		torso.rotation.x = lerpf(torso.rotation.x, -0.1, k)
		hips.position.y = lerpf(hips.position.y, 0.95, k)
		return

	var ratio := clampf(speed / MAX_SPEED, 0.0, 1.0)
	var swing := 0.0
	var lean := 0.0
	var twist := 0.0
	var sway := sin(time * 1.8) * 0.04
	if speed > 0.4:
		anim_t += delta * (5.0 + speed * 1.3)
		var amp := 0.35 + ratio * 0.7
		swing = sin(anim_t) * amp
		lean = ratio * 0.3
		twist = sin(anim_t) * 0.12 * ratio
		sway = 0.0

	var arm_l_t := -swing * 1.1 + sway
	var arm_r_t := swing * 1.1 - sway
	if aim_t > 0.0 and cur_weapon > 0:
		var pose: Array = ARM_POSE[cur_weapon]
		arm_r_t = float(pose[0]) + fire_anim_t * 0.5
		arm_l_t = float(pose[1]) + fire_anim_t * 0.3
		lean = maxf(lean, float(pose[2]))
	if phone_open:
		arm_r_t = 1.2
	if punch_t > 0.0:
		arm_r_t = 1.6

	leg_l.rotation.x = lerpf(leg_l.rotation.x, swing, k)
	leg_r.rotation.x = lerpf(leg_r.rotation.x, -swing, k)
	arm_l.rotation.x = lerpf(arm_l.rotation.x, arm_l_t, ka)
	arm_r.rotation.x = lerpf(arm_r.rotation.x, arm_r_t, ka)
	torso.rotation.x = lerpf(torso.rotation.x, -lean, k)
	torso.rotation.y = lerpf(torso.rotation.y, twist, k)
	hips.position.y = 0.95 * cos(leg_l.rotation.x)


func _animate_glb(on_floor: bool) -> void:
	var w := cur_weapon
	var holding_phone := phone_open and not in_car and not in_heli
	var armed := aim_t > 0.0 and w > 0 and not phone_open
	var run := speed > RUN_SPEED
	var walk := speed > 0.5
	var want := ""

	if parkour.anim != "":
		if pk_serial != parkour.serial:
			pk_serial = parkour.serial
			anim_player.play(parkour.anim, 0.12)
			anim_player.seek(parkour.anim_from, true)
		a_cur = parkour.anim
		anim_player.speed_scale = parkour.anim_speed
		return

	if holding_phone:
		if phone_raise_t > 0.0:
			want = _wa(9, "raise")
		if want == "":
			if run:
				want = _first([_wa(9, "run"), _wa(9, "walk"), a_run, a_walk])
			elif walk:
				want = _first([_wa(9, "walk"), _wa(9, "run"), a_walk, a_run])
			else:
				want = _first([_wa(9, "idle"), a_idle])
	elif w == 0 and aim_t > 0.0 and not phone_open and _fist_anims_exist():
		want = _fist_want(walk, run)
	elif armed:
		if raise_t > 0.0:
			want = _wx(w, "raise")
		if want == "" and fire_anim_t > 0.0:
			want = _wx(w, "fire")
		if want == "":
			if run:
				want = _first([_wx(w, "run"), _wx(w, "walk"), a_run, a_walk])
			elif walk:
				want = _first([_wx(w, "walk"), _wx(w, "run"), a_walk, a_run])
			else:
				want = _first([_wx(w, "aim"), _wx(w, "idle"), a_aim, a_idle])

	# flat-out running uses the captured sprint
	var sprinting := want == "" and parkour.has_clips and on_floor and speed > 6.2 and not armed and not holding_phone
	if sprinting:
		want = "pk/Sprint"

	if want == "":
		if not on_floor and a_jump != "":
			want = a_jump
		elif run:
			want = _first([a_run, a_walk, _any("run"), _any("walk")])
		elif walk:
			want = _first([a_walk, a_run, _any("walk"), _any("run")])
		else:
			want = _first([a_idle, _any("idle"), _any("aim")])

	var frozen := false
	if want == "":
		want = _first([a_walk, a_run, _any("walk"), _any("run")])
		frozen = want != "" and not walk

	if want != "" and want != a_cur:
		a_cur = want
		anim_player.play(want, 0.15)
		if frozen:
			anim_player.seek(0.0, true)

	if frozen:
		anim_player.speed_scale = 0.0
	elif a_cur == "pk/Sprint":
		anim_player.speed_scale = clampf(speed / 7.5, 0.85, 1.25)
	elif _is_punch_anim(a_cur):
		anim_player.speed_scale = clampf(anim_player.current_animation_length / 0.38, 0.8, 3.0)
	elif a_cur != "" and (a_cur == a_walk or a_cur == _wx(w, "walk") or a_cur == _wa(9, "walk")):
		anim_player.speed_scale = clampf(speed / 2.2, 0.6, 1.8)
	elif a_cur != "" and (a_cur == a_run or a_cur == _wx(w, "run") or a_cur == _wa(9, "run")):
		anim_player.speed_scale = clampf(speed / 6.5, 0.8, 1.5)
	else:
		anim_player.speed_scale = 1.0
	if backpedal and armed and walk:
		anim_player.speed_scale = -anim_player.speed_scale


# ---------------------------------------------------------------- profile / settings / menu

func _gen_number() -> String:
	var s := "7"
	for i in 7:
		s += str(randi() % 10)
	return s


func fmt_num(n: String) -> String:
	if n.length() == 8:
		return n.substr(0, 4) + "-" + n.substr(4)
	return n


func skin_paths() -> Array[String]:
	var out: Array[String] = []
	if ResourceLoader.exists(GLB_PATH):
		out.append(GLB_PATH)
	for i in range(1, PED_GLB_COUNT + 1):
		var path := "res://game/peds/ped%d.glb" % i
		if ResourceLoader.exists(path):
			out.append(path)
	if out.is_empty():
		out.append(GLB_PATH)
	return out


func _load_profile() -> void:
	var cf := ConfigFile.new()
	var ok := cf.load("user://profile.cfg") == OK
	prof = {"name": "Player%d" % (randi() % 900 + 100), "skin": 0, "number": _gen_number()}
	if ok:
		prof["name"] = String(cf.get_value("p", "name", prof["name"]))
		prof["skin"] = int(cf.get_value("p", "skin", 0))
		prof["number"] = String(cf.get_value("p", "number", prof["number"]))
		for k in gset.keys():
			gset[k] = cf.get_value("s", k, gset[k])
	var sp := skin_paths()
	prof["skin"] = clampi(int(prof["skin"]), 0, sp.size() - 1)
	skin_path = sp[int(prof["skin"])]
	player_ckey = "player:" + skin_path
	ped_count = [10, 24, 48][clampi(int(gset["pop"]), 0, 2)]
	if not ok:
		save_profile()


func save_profile() -> void:
	var cf := ConfigFile.new()
	cf.set_value("p", "name", prof["name"])
	cf.set_value("p", "skin", prof["skin"])
	cf.set_value("p", "number", prof["number"])
	for k in gset.keys():
		cf.set_value("s", k, gset[k])
	cf.save("user://profile.cfg")


func apply_gset() -> void:
	ped_count = [10, 24, 48][clampi(int(gset["pop"]), 0, 2)]
	if not net_client:
		while peds.size() > ped_count:
			var p: Ped = peds.pop_back()
			p.queue_free()
	var q := clampi(int(gset["quality"]), 0, 2)
	if world_env != null:
		world_env.glow_enabled = q >= 1
	var vp := get_viewport()
	vp.scaling_3d_scale = [0.75, 1.0, 1.0][q]
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][q]
	if sun_light != null:
		sun_light.directional_shadow_max_distance = [60.0, 100.0, 140.0][q]
	Engine.max_fps = [30, 60, 120][clampi(int(gset["fpscap"]), 0, 2)]
	if net != null:
		net.pvp = int(gset["pvp"]) == 1
		if not net_client and not net.connecting:
			if int(gset["lan"]) == 1 and not net.active and net_autostart:
				net.start_host()
			elif int(gset["lan"]) == 0 and net.is_host and net.players.size() <= 1:
				net.stop_host()


func cycle_skin(d: int) -> void:
	var sp := skin_paths()
	prof["skin"] = posmod(int(prof["skin"]) + d, sp.size())
	skin_path = sp[int(prof["skin"])]
	player_ckey = "player:" + skin_path
	rebuild_player_model()
	save_profile()


func rebuild_player_model() -> void:
	for ch in model.get_children():
		ch.queue_free()
	gun_visuals.clear()
	char_skeleton = null
	player_ik = null
	anim_player = null
	hand_scaled = false
	hand_bone_name = ""
	weapon_anims = {}
	a_idle = ""
	a_walk = ""
	a_run = ""
	a_jump = ""
	a_aim = ""
	a_cur = ""
	hips = null
	if ResourceLoader.exists(skin_path):
		_build_glb()
	else:
		_build_rig()
	_attach_holdables()
	_set_weapon(cur_weapon, false)
	if apps != null:
		apps._set_player_layers(model)


func _init_net_menu() -> void:
	var ns = load("res://game/net.gd")
	if ns != null:
		net = ns.new()
		net.g = self
		net.name = "Net"
		add_child(net)
	var ms = load("res://game/menu.gd")
	if ms != null and net != null:
		menu = ms.new()
		menu.g = self
		menu.name = "Menu"
		add_child(menu)
		menu.setup()
		menu_active = true
	apply_gset()


func open_menu() -> void:
	if menu != null:
		menu.open_again()


func net_on() -> bool:
	return net != null and net.active


func _menu_camera(delta: float) -> void:
	if menu_cam == 2:
		var tgt := player.position + Vector3(0, 1.0, 0)
		model.rotation.y += delta * 0.7
		var want := player.position + Vector3(0.0, 1.35, 3.6)
		cam.position = cam.position.lerp(want, 1.0 - exp(-3.0 * delta))
		cam_look = cam_look.lerp(tgt, 1.0 - exp(-6.0 * delta))
		cam.look_at(cam_look)
		cam.fov = lerpf(cam.fov, 40.0, 1.0 - exp(-3.0 * delta))
	else:
		var ang := time * 0.1 + 0.5
		var rad := 95.0 + 25.0 * sin(time * 0.07)
		var hh := 38.0 + 14.0 * sin(time * 0.13)
		var ctr := Vector3(0, 10, 0)
		var want2 := ctr + Vector3(cos(ang) * rad, hh, sin(ang) * rad)
		cam.position = cam.position.lerp(want2, 1.0 - exp(-1.5 * delta))
		cam_look = cam_look.lerp(ctr, 1.0 - exp(-3.0 * delta))
		cam.look_at(cam_look)
		cam.fov = lerpf(cam.fov, 58.0, 1.0 - exp(-3.0 * delta))


# ---------------------------------------------------------------- car (multiplayer aware)

func _enter_car(seat: int) -> void:
	_clear_drive_ids()
	in_car = true
	is_passenger = seat > 0
	car_seat = seat
	player.visible = false
	player_col.set_deferred("disabled", true)
	cam_yaw = car.rotation.y
	cam_pitch = 0.2
	_set_weapon(cur_weapon, false)


func _exit_car() -> void:
	_clear_drive_ids()
	var side := -2.4 if car_seat <= 0 else 2.4
	in_car = false
	is_passenger = false
	car_seat = -1
	player.position = car.position + car.global_transform.basis.x * side + Vector3(0, 0.3, 0)
	player.velocity = Vector3.ZERO
	player.visible = true
	player_col.set_deferred("disabled", false)
	model.rotation.y = car.rotation.y
	cam_pitch = 0.2
	_set_weapon(cur_weapon, false)


func _toggle_car() -> void:
	fire_id = -1
	if scene_kind != 0:
		return
	if net != null and net.active:
		if in_car:
			net.request_car_exit()
			_exit_car()
		else:
			net.request_car_enter()
		return
	if in_car:
		if absf(car_speed) < 4.0 and not dead:
			_scene_start(2)
		else:
			_exit_car()
	else:
		_scene_start(1)


func _car_step(delta: float, input: Vector2, driven: bool, handbrake: bool) -> void:
	if car_wreck_t > 0.0:
		return
	if net != null and net.active and net.car_owner != net.my_id:
		_car_puppet(delta)
	else:
		_drive(delta, input, driven, handbrake)


func _car_puppet(delta: float) -> void:
	if not car_t_ok:
		car.velocity = Vector3.ZERO
		return
	var k := 1.0 - exp(-12.0 * delta)
	car.position = car.position.lerp(car_tpos, k)
	car.rotation.y = lerp_angle(car.rotation.y, car_tyaw, k)
	car_speed = car_tspeed
	car_steer = lerpf(car_steer, car_tsteer, k)
	car.velocity = Vector3.ZERO
	for i in car_wheels.size():
		var w := car_wheels[i]
		w.rotation.x = fmod(w.rotation.x - car_speed * delta / WHEEL_R, TAU)
		if i < 2:
			w.rotation.y = -car_steer


# ---------------------------------------------------------------- multiplayer world

func net_local_state() -> Dictionary:
	var f := 0
	if dead:
		f |= 1
	if in_car:
		f |= 2
	var d := {"p": player.position, "y": (cam_yaw if aim_t > 0.0 and cur_weapon > 0 and not in_car else model.rotation.y), "f": f, "s": speed, "hp": hp, "w": cur_weapon}
	if net != null and net.car_owner == net.my_id:
		d["car"] = PackedFloat32Array([car.position.x, car.position.y, car.position.z, car.rotation.y, car_speed, car_steer])
	return d


func net_collect_peds() -> PackedFloat32Array:
	var a := PackedFloat32Array()
	for p in peds:
		var fl := 0
		if p.dead:
			fl |= 1
		if p.panic > 0.0:
			fl |= 2
		a.append_array(PackedFloat32Array([float(p.nid), p.position.x, p.position.z, p.rotation.y, float(fl), float(p.midx)]))
	return a


func net_apply_snapshot(pl: PackedFloat32Array, pds: PackedFloat32Array, car_a: PackedFloat32Array, apply_peds: bool) -> void:
	for i in range(0, pl.size(), 9):
		var id := int(pl[i])
		if net == null or id == net.my_id:
			continue
		var r := _get_remote(id)
		if r == null:
			continue
		r.tpos = Vector3(pl[i + 1], pl[i + 2], pl[i + 3])
		r.tyaw = pl[i + 4]
		r.pflags = int(pl[i + 5])
		r.spd = pl[i + 6]
		if not r.has_meta("i"):
			r.position = r.tpos
			r.set_meta("i", true)
	if car_a.size() >= 6 and net != null and net.car_owner != net.my_id:
		car_tpos = Vector3(car_a[0], car_a[1], car_a[2])
		car_tyaw = car_a[3]
		car_tspeed = car_a[4]
		car_tsteer = car_a[5]
		if not car_t_ok:
			car.position = car_tpos
			car.rotation.y = car_tyaw
		car_t_ok = true
	if apply_peds:
		_apply_ped_snapshot(pds)


func _apply_ped_snapshot(a: PackedFloat32Array) -> void:
	var seen := {}
	for i in range(0, a.size(), 6):
		var nid := int(a[i])
		seen[nid] = true
		var p: Ped = puppet_peds.get(nid, null)
		if p == null or not is_instance_valid(p):
			p = _make_ped(int(a[i + 5]))
			p.nid = nid
			p.puppet = true
			add_child(p)
			p.position = Vector3(a[i + 1], 0.1, a[i + 2])
			puppet_peds[nid] = p
		p.tpos = Vector3(a[i + 1], 0.1, a[i + 2])
		p.tyaw = a[i + 3]
		p.pflags = int(a[i + 4])
	for nid in puppet_peds.keys():
		if not seen.has(nid):
			var q = puppet_peds[nid]
			if is_instance_valid(q):
				q.queue_free()
			puppet_peds.erase(nid)


func _update_puppets(delta: float) -> void:
	for nid in puppet_peds.keys():
		var p: Ped = puppet_peds[nid]
		if not is_instance_valid(p):
			puppet_peds.erase(nid)
			continue
		var k := 1.0 - exp(-10.0 * delta)
		p.position = p.position.lerp(p.tpos, k)
		p.rotation.y = lerp_angle(p.rotation.y, p.tyaw, k)
		if (p.pflags & 1) != 0:
			if not p.dead:
				p.dead = true
				p.collision_layer = 0
				if p.anim != null:
					p.anim.stop()
			p.rotation.x = lerpf(p.rotation.x, -PI * 0.5, 1.0 - exp(-8.0 * delta))
		elif p.anim != null:
			if p.sabak:
				_sabak_move(p, 5.8 if (p.pflags & 2) != 0 else 1.7)
			else:
				_ped_play(p, p.a_run if (p.pflags & 2) != 0 else p.a_walk)


func _get_remote(id: int) -> RemotePed:
	if remotes.has(id) and is_instance_valid(remotes[id]):
		return remotes[id]
	if net == null or not net.players.has(id):
		return null
	var info: Dictionary = net.players[id]
	var r := _make_remote(id, String(info["name"]), int(info["skin"]))
	remotes[id] = r
	return r


func _make_remote(id: int, pname: String, skin_i: int) -> RemotePed:
	var r := RemotePed.new()
	r.collision_layer = 2
	r.collision_mask = 0
	r.net_id = id
	_ped_capsule(r)
	var sp := skin_paths()
	var path: String = sp[clampi(skin_i, 0, sp.size() - 1)]
	var h := _fit_glb(path, GLB_YAW, CHAR_HEIGHT, true, true)
	if h != null:
		r.add_child(h)
		_setup_anim(r, h, "remote:" + path)
	else:
		_build_ped_visual(r, shirt_mats[id % shirt_mats.size()], skin_mats[0], pant_mat, false)
	var lb := Label3D.new()
	lb.text = pname
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.no_depth_test = true
	lb.pixel_size = 0.006
	lb.font_size = 56
	lb.outline_size = 12
	lb.position = Vector3(0, 2.15, 0)
	if apps != null and apps.sys_font != null:
		lb.font = apps.sys_font
	r.add_child(lb)
	r.label = lb
	add_child(r)
	return r


func _update_remotes(delta: float) -> void:
	for id in remotes.keys():
		var r: RemotePed = remotes[id]
		if not is_instance_valid(r):
			remotes.erase(id)
			continue
		var k := 1.0 - exp(-12.0 * delta)
		r.position = r.position.lerp(r.tpos, k)
		r.rotation.y = lerp_angle(r.rotation.y, r.tyaw, k)
		var dead_r := (r.pflags & 1) != 0
		r.visible = (r.pflags & 2) == 0
		r.dead = dead_r
		r.collision_layer = 0 if (dead_r or not r.visible) else 2
		if dead_r:
			r.rotation.x = lerpf(r.rotation.x, -PI * 0.5, 1.0 - exp(-8.0 * delta))
			if r.anim != null:
				r.anim.stop()
				r.a_cur = ""
		else:
			r.rotation.x = lerpf(r.rotation.x, 0.0, k)
			if r.sabak:
				if r.spd > 0.6:
					_sabak_move(r, r.spd)
				else:
					r.anim.speed_scale = 1.0
					_ped_play(r, r.a_idle)
				continue
			var want := r.a_idle
			if r.spd > RUN_SPEED:
				want = r.a_run
			elif r.spd > 0.6:
				want = r.a_walk
			_ped_play(r, want)


func _hit_remote(r: RemotePed, dmg: float) -> void:
	if net != null:
		net.send_srv("c_hit_player", {"target": r.net_id, "dmg": dmg})


func begin_client() -> void:
	net_client = true
	for p in peds:
		p.queue_free()
	peds.clear()
	for c in cops:
		c.queue_free()
	cops.clear()
	for o in officers:
		o.queue_free()
	officers.clear()
	stars = 0
	car_t_ok = false


func end_client() -> void:
	net_client = false
	for k in puppet_peds.keys():
		if is_instance_valid(puppet_peds[k]):
			puppet_peds[k].queue_free()
	puppet_peds.clear()
	for k in remotes.keys():
		if is_instance_valid(remotes[k]):
			remotes[k].queue_free()
	remotes.clear()
	if apps != null:
		apps.friends.clear()
	for i in ped_count:
		_spawn_ped()


func net_joined(plist: Dictionary) -> void:
	begin_client()
	if menu != null:
		menu.on_joined()
	for id in plist.keys():
		if int(id) != net.my_id:
			_get_remote(int(id))
			if apps != null:
				apps.friend_added(int(id), plist[id])
	_toast("Connected", 2.0)


func net_lost(why: String) -> void:
	if net_client:
		end_client()
	if in_car:
		_exit_car()
	car_t_ok = false
	if why != "":
		_toast(why, 3.5)
	if menu != null:
		menu.on_lost(why)


func net_player_joined(id: int, info: Dictionary) -> void:
	_get_remote(id)
	if apps != null:
		apps.friend_added(id, info)
	_toast("%s joined the game" % String(info["name"]), 3.0)
	if menu != null and menu_active:
		menu.on_lost("%s joined your game" % String(info["name"]))


func net_player_left(id: int, nm: String) -> void:
	if remotes.has(id) and is_instance_valid(remotes[id]):
		remotes[id].queue_free()
	remotes.erase(id)
	if apps != null:
		apps.friend_removed(id)
	_toast("%s left the game" % nm, 3.0)


func net_damage(dmg: float, by: int) -> void:
	last_attacker = by
	_hurt_player(dmg)


func net_remote_shot(from: Vector3, to: Vector3, w: int) -> void:
	if w < 1 or w >= WEAPONS.size():
		return
	var dir := (to - from).normalized()
	_tracer(from, to, w, true)
	_muzzle_flash(from, dir, float(FLASH_SIZE[w]))
	_sfx3d(String(WEAPON_FILES[w]), from, -2.0, randf_range(0.95, 1.05), 200.0)


func net_kill_feed(killer: String, victim: String) -> void:
	if killer == "":
		_toast("%s died" % victim, 3.0)
	else:
		_toast("%s killed %s" % [killer, victim], 3.5)


func net_host_hit_ped(nid: int, dmg: float, shooter: int) -> void:
	for p in peds:
		if p.nid == nid:
			_damage_ped(p, dmg, shooter)
			return


func msg_send_current() -> void:
	if apps != null and msg_edit != null:
		apps.compose_submit(msg_edit.text)
		msg_edit.clear()


func _on_msg_submit(t: String) -> void:
	if apps != null:
		apps.compose_submit(t)
	msg_edit.clear()


func _update_msg_edit() -> void:
	var ci: Dictionary = {}
	if apps != null and pc.visible:
		ci = apps.composer_info()
	if ci.is_empty():
		if msg_edit.visible:
			msg_edit.visible = false
			msg_edit.release_focus()
			msg_edit.clear()
		return
	var pr := _prect()
	var rr: Rect2 = ci["rect"]
	msg_edit.position = pr.position + (rr.position + Vector2(14, 6)) * phone_scale
	msg_edit.size = Vector2(rr.size.x - 28.0, rr.size.y - 12.0) * phone_scale
	msg_edit.add_theme_font_size_override("font_size", maxi(int(20.0 * phone_scale), 12))
	msg_edit.placeholder_text = String(ci["ph"])
	msg_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER if bool(ci["num"]) else LineEdit.KEYBOARD_TYPE_DEFAULT
	msg_edit.visible = true


# ================================================================
# ASHFALL: fire & explosions
# ================================================================

func _dim(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


func _txtw(c: Control, t: String, p: Vector2, size: int, col: Color, w: float) -> void:
	c.draw_string(ThemeDB.fallback_font, p + Vector2(-w * 0.5, size * 0.35), t, HORIZONTAL_ALIGNMENT_CENTER, w, size, col)


func _soft_tex() -> ImageTexture:
	if soft_tex != null:
		return soft_tex
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var dd := Vector2(float(x) - 31.5, float(y) - 31.5).length() / 31.5
			var a := pow(clampf(1.0 - dd, 0.0, 1.0), 1.8)
			img.set_pixel(x, y, Color(1, 1, 1, a))
	soft_tex = ImageTexture.create_from_image(img)
	return soft_tex


func _quad() -> QuadMesh:
	if quad_mesh == null:
		quad_mesh = QuadMesh.new()
		quad_mesh.size = Vector2(1, 1)
	return quad_mesh


func _soft_mat(col: Color, add: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if add:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = _soft_tex()
	m.albedo_color = col
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m


func _flame(pos: Vector3, size: float) -> void:
	var m := _soft_mat(Color(1.0, randf_range(0.35, 0.65), 0.1, 0.9), true)
	var mi := MeshInstance3D.new()
	mi.mesh = _quad()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3.ONE * size * 1.3
	_fx_add(mi, 0.5, 0.0, Vector3(randf_range(-0.5, 0.5), randf_range(1.8, 3.2), randf_range(-0.5, 0.5)), 0.0, m, 0.9)


func _big_smoke(pos: Vector3, size: float, alpha: float) -> void:
	var gc := randf_range(0.1, 0.28)
	var m := _soft_mat(Color(gc, gc, gc, alpha), false)
	var mi := MeshInstance3D.new()
	mi.mesh = _quad()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.global_position = pos
	mi.scale = Vector3.ONE * size * 1.2
	_fx_add(mi, 1.6, size * 1.6, Vector3(randf_range(-0.5, 0.5), randf_range(2.0, 3.2), randf_range(-0.5, 0.5)), 0.0, m, alpha)


func _fling(p: Node3D, away: Vector3) -> void:
	var dir := Vector3.RIGHT
	if away.length() > 0.1:
		dir = away.normalized()
	var tw := create_tween().set_parallel(true)
	tw.tween_property(p, "position:x", p.position.x + dir.x * 8.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "position:z", p.position.z + dir.z * 8.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	var tw2 := create_tween()
	tw2.tween_property(p, "position:y", 3.5, 0.3).set_ease(Tween.EASE_OUT)
	tw2.tween_property(p, "position:y", 0.1, 0.4).set_ease(Tween.EASE_IN)


func _explode(pos: Vector3, radius: float, dmg: float, from_car: bool = false) -> void:
	_spark_burst(pos + Vector3(0, 1.0, 0))
	var ring := MeshInstance3D.new()
	var rm := CylinderMesh.new()
	rm.top_radius = 1.0
	rm.bottom_radius = 1.0
	rm.height = 0.05
	ring.mesh = rm
	var rmat := _additive(Color(1.0, 0.8, 0.5, 0.6))
	ring.material_override = rmat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	ring.global_position = pos + Vector3(0, 0.3, 0)
	_fx_add(ring, 0.45, radius * 2.2, Vector3.ZERO, 0.0, rmat, 0.6)
	for i in 16:
		_flame(pos + Vector3(randf_range(-2.5, 2.5), randf_range(0.2, 2.0), randf_range(-2.5, 2.5)), randf_range(1.6, 3.2))
	for i in 10:
		_big_smoke(pos + Vector3(randf_range(-2.0, 2.0), randf_range(0.8, 2.5), randf_range(-2.0, 2.0)), randf_range(1.5, 2.6), 0.75)
	var dm := _mat(Color(0.08, 0.08, 0.09))
	for i in 10:
		var chunk := MeshInstance3D.new()
		chunk.mesh = _boxm(Vector3(randf_range(0.2, 0.6), randf_range(0.08, 0.25), randf_range(0.2, 0.6)))
		chunk.material_override = dm
		add_child(chunk)
		chunk.global_position = pos + Vector3(0, 0.8, 0)
		var dv := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized() * randf_range(5.0, 13.0) + Vector3(0, randf_range(8.0, 15.0), 0)
		_fx_add(chunk, 3.0, 0.0, dv, 22.0, null, 1.0, Vector3(randf_range(-12.0, 12.0), randf_range(-12.0, 12.0), randf_range(-12.0, 12.0)), true)
	var lt := OmniLight3D.new()
	lt.light_color = Color(1.0, 0.6, 0.25)
	lt.light_energy = 10.0
	lt.omni_range = radius * 2.5
	add_child(lt)
	lt.global_position = pos + Vector3(0, 2.0, 0)
	_fx_add(lt, 0.35)

	_sfx3d("crash", pos, 10.0, 0.5, 400.0)
	_sfx3d("shotgun", pos, 8.0, 0.45, 400.0)
	_alarm(pos, radius * 3.5)
	if cam != null:
		cam_shake = maxf(cam_shake, clampf(1.0 - cam.position.distance_to(pos) / 70.0, 0.0, 1.0) * 1.2)

	for p in peds:
		if p.dead:
			continue
		var dp := p.position.distance_to(pos)
		if dp < radius:
			var away := p.position - pos
			away.y = 0.0
			_kill_ped(p)
			_fling(p, away)
	for ob in officers.duplicate():
		var o := ob as Officer
		if o == null or o.dead:
			continue
		var dof := o.position.distance_to(pos)
		if dof < radius:
			var away2 := o.position - pos
			away2.y = 0.0
			_damage_ped(o, 300.0)
			_fling(o, away2)
	for cb in cops.duplicate():
		var cc := cb as Cop
		if cc == null or cc.dead:
			continue
		var dcp := cc.position.distance_to(pos)
		if dcp < radius:
			_damage_cop(cc, dmg * (1.0 - dcp / radius) * 4.0 + 40.0)
	if int(gset["pvp"]) == 1:
		for rid in remotes.keys():
			var rp: RemotePed = remotes[rid]
			if is_instance_valid(rp) and not rp.dead:
				var drp := rp.position.distance_to(pos)
				if drp < radius:
					_hit_remote(rp, dmg * (1.0 - drp / radius))
	var ppos := car.position if in_car else player.position
	var dpl := ppos.distance_to(pos)
	if dpl < radius and not dead:
		_hurt_player(dmg * (1.0 - dpl / radius))
	if not from_car and car_wreck_t <= 0.0:
		var dcar := car.position.distance_to(pos)
		if dcar < radius:
			_car_damage(dmg * 1.3 * (1.0 - dcar / radius))
	if radius >= 8.0:
		fire_spots.append({"p": pos, "t": 10.0, "e": 0.0, "d": 0.0})
	if traffic != null:
		traffic.blast(pos, radius, dmg)


func _car_damage(amount: float) -> void:
	if car_wreck_t > 0.0 or amount <= 0.0:
		return
	if net != null and net.active and net.car_owner != net.my_id:
		return
	car_hp -= amount
	if car_hp < 30.0 and not car_warned:
		car_warned = true
		if in_car:
			_toast("ENGINE ON FIRE - GET OUT!", 3.5)
	if car_hp <= 0.0:
		_blow_car()


func _blow_car() -> void:
	if car_wreck_t > 0.0:
		return
	var pos := car.position
	car_hp = 0.0
	car_wreck_t = 14.0
	var was_in := in_car
	car.visible = false
	car.collision_layer = 0
	car.collision_mask = 0
	car.velocity = Vector3.ZERO
	car_speed = 0.0
	if car_fire_light != null:
		car_fire_light.visible = false
	_explode(pos, 15.0, 75.0, true)
	if was_in:
		if net != null and net.active:
			net.request_car_exit()
		_exit_car()
		var away := Vector3(randf_range(-1.0, 1.0), 0.0, randf_range(-1.0, 1.0)).normalized()
		player.velocity = away * 7.0 + Vector3(0, 8.0, 0)
	_toast("YOUR CAR EXPLODED", 3.0)


func _car_repair() -> void:
	car_hp = 100.0
	car_warned = false
	car_wreck_t = 0.0
	car.visible = true
	car.collision_layer = 1
	car.collision_mask = 1
	if car_fire_light != null:
		car_fire_light.visible = false


func _fire_pos_near(p: Vector3, r: float) -> Vector3:
	for f in fire_spots:
		var fp: Vector3 = f["p"]
		if fp.distance_to(p) < r:
			return fp
	if car_hp < 30.0 and car_wreck_t <= 0.0 and car.position.distance_to(p) < r:
		return car.position
	return Vector3.INF


func _update_car_fx(delta: float) -> void:
	if car_wreck_t > 0.0:
		car_wreck_t -= delta
		if car_wreck_t <= 0.0:
			car.position = Vector3(5, 0.1, -9)
			car.rotation = Vector3.ZERO
			car.velocity = Vector3.ZERO
			car_speed = 0.0
			_car_repair()
		return
	var burning := car_hp < 30.0
	if car_fire_light != null:
		car_fire_light.visible = burning
		if burning:
			car_fire_light.light_energy = randf_range(2.0, 5.0)
	if car_hp >= 60.0:
		return
	car_fx_t -= delta
	if car_fx_t <= 0.0:
		car_fx_t = 0.05 if burning else 0.2
		if cam != null and cam.position.distance_to(car.position) < 120.0:
			var hood := car.global_transform * Vector3(randf_range(-0.5, 0.5), 1.0, -1.6)
			if burning:
				_flame(hood, randf_range(0.8, 1.4))
				if randf() < 0.4:
					_big_smoke(hood + Vector3(0, 0.6, 0), 0.9, 0.55)
			else:
				_big_smoke(hood, 0.6, 0.4)
	if burning:
		if in_car and not dead:
			_hurt_player(2.0 * delta)
		_car_damage(3.0 * delta)


func _update_fire_spots(delta: float) -> void:
	for i in range(fire_spots.size() - 1, -1, -1):
		var f: Dictionary = fire_spots[i]
		f["t"] = float(f["t"]) - delta
		if float(f["t"]) <= 0.0:
			fire_spots.remove_at(i)
			continue
		var fp: Vector3 = f["p"]
		f["e"] = float(f["e"]) - delta
		if float(f["e"]) <= 0.0:
			f["e"] = 0.09
			if cam != null and cam.position.distance_to(fp) < 90.0:
				_flame(fp + Vector3(randf_range(-2.0, 2.0), 0.2, randf_range(-2.0, 2.0)), randf_range(0.9, 1.7))
				if randf() < 0.25:
					_big_smoke(fp + Vector3(0, 1.5, 0), 1.4, 0.5)
		f["d"] = float(f["d"]) - delta
		if float(f["d"]) <= 0.0:
			f["d"] = 0.25
			var ppos := car.position if in_car else player.position
			if not dead and ppos.distance_to(fp) < 3.2:
				_hurt_player(3.0)
			for p in peds:
				if not p.dead and p.position.distance_to(fp) < 3.0:
					_kill_ped(p)


func _build_car_lights() -> void:
	car_head = SpotLight3D.new()
	car_head.position = Vector3(0.0, 1.0, -2.2)
	car_head.rotation_degrees = Vector3(-7.0, 0.0, 0.0)
	car_head.spot_range = 55.0
	car_head.spot_angle = 34.0
	car_head.spot_attenuation = 0.6
	car_head.light_energy = 4.0
	car_head.light_color = Color(1.0, 0.95, 0.8)
	car_head.visible = false
	car.add_child(car_head)
	car_fire_light = OmniLight3D.new()
	car_fire_light.position = Vector3(0.0, 1.4, -1.2)
	car_fire_light.omni_range = 12.0
	car_fire_light.light_color = Color(1.0, 0.5, 0.15)
	car_fire_light.light_energy = 3.0
	car_fire_light.visible = false
	car.add_child(car_fire_light)


# ================================================================
# ASHFALL: day / night + rain
# ================================================================

func _synth_rain() -> AudioStreamWAV:
	var rate := 22050
	var n := rate * 2
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	for i in n:
		var x := randf() * 2.0 - 1.0
		lp += (x - lp) * 0.35
		lp2 += (lp - lp2) * 0.2
		s[i] = (lp - lp2) * 0.9 + x * 0.05
	return _wav(s, rate, true)


func _build_rain() -> void:
	rain = GPUParticles3D.new()
	rain.amount = 3500
	rain.lifetime = 0.7
	rain.emitting = false
	rain.local_coords = false
	rain.visibility_aabb = AABB(Vector3(-40, -30, -40), Vector3(80, 60, 80))
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(18.0, 0.5, 18.0)
	pm.direction = Vector3(0.08, -1.0, 0.0)
	pm.spread = 1.5
	pm.initial_velocity_min = 26.0
	pm.initial_velocity_max = 32.0
	pm.gravity = Vector3(0.0, -6.0, 0.0)
	rain.process_material = pm
	var rm := BoxMesh.new()
	rm.size = Vector3(0.014, 0.7, 0.014)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.78, 0.85, 1.0, 0.5)
	rm.material = mat
	rain.draw_pass_1 = rm
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain)


func _update_daynight(delta: float) -> void:
	if world_env == null or sun_light == null or cam == null or sky_mat == null:
		return
	day_t = fposmod(day_t + delta / 600.0, 1.0)
	weather_t -= delta
	if weather_t <= 0.0:
		rain_target = 1.0 if randf() < 0.4 else 0.0
		weather_t = randf_range(50.0, 110.0)
	rain_i = move_toward(rain_i, rain_target, delta * 0.15)
	var wet := rain_i
	var sun_h := sin((day_t - 0.25) * TAU)
	var day := smoothstep(-0.12, 0.3, sun_h)
	night_k = 1.0 - day
	var dusk := clampf(1.0 - absf(sun_h) / 0.3, 0.0, 1.0)

	var top := Color(0.01, 0.015, 0.05).lerp(Color(0.2, 0.42, 0.82), day)
	var hor := Color(0.03, 0.04, 0.09).lerp(Color(0.64, 0.72, 0.84), day)
	hor = hor.lerp(Color(0.95, 0.5, 0.25), dusk * 0.55 * (1.0 - wet * 0.7))
	var grey := _dim(Color(0.42, 0.45, 0.5), 0.15 + 0.85 * day)
	top = top.lerp(grey, wet * 0.75)
	hor = hor.lerp(grey, wet * 0.75)
	sky_mat.set_shader_parameter("top", top)
	sky_mat.set_shader_parameter("hor", hor)
	sky_mat.set_shader_parameter("day", day)
	world_env.tonemap_exposure = lerpf(1.75, 1.15, day)
	sky_mat.set_shader_parameter("cover", lerpf(0.42, 0.85, wet))
	world_env.fog_light_color = hor
	world_env.fog_density = lerpf(0.0009, 0.005, wet)
	world_env.ambient_light_energy = lerpf(2.6, 0.36, day) * (1.0 - 0.25 * wet)
	world_env.ambient_light_color = Color(0.42, 0.46, 0.62)
	world_env.ambient_light_sky_contribution = lerpf(0.15, 1.0, day)

	var sun_c := Color(0.55, 0.65, 1.0).lerp(Color(1.0, 0.87, 0.68), day).lerp(Color(1.0, 0.65, 0.4), dusk * 0.6)
	sun_light.light_color = sun_c
	sun_light.light_energy = lerpf(0.08, 1.45, day) * (1.0 - 0.55 * wet)
	sun_light.rotation_degrees = Vector3(-(18.0 + 52.0 * maxf(sun_h, 0.0)), 30.0 + (day_t - 0.5) * 170.0, 0.0)
	if night_k > 0.4 or wet > 0.5:
		sun_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	else:
		sun_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_AND_SKY

	if wet > 0.75 and flash_t <= 0.0 and randf() < delta * 0.05:
		flash_t = 0.35
		get_tree().create_timer(randf_range(0.6, 1.8)).timeout.connect(func() -> void: _sfx3d("crash", cam.position, -4.0, 0.3, 900.0))
	if flash_t > 0.0:
		flash_t = maxf(flash_t - delta, 0.0)
		var fk := flash_t / 0.35
		world_env.ambient_light_energy += fk * fk * 2.5
		sun_light.light_energy += fk * fk * 2.0

	var lights := clampf(night_k + 0.4 * wet, 0.0, 1.0)
	for i in bld_mats.size():
		bld_mats[i].emission_energy_multiplier = lights * 1.1 * bld_mat_k[i]
	if city_glass != null:
		city_glass.set_shader_parameter("night", clampf(lights, 0.0, 1.0))
		city_glass_t.set_shader_parameter("night", clampf(lights, 0.0, 1.0))
	if lamp_mat != null:
		lamp_mat.albedo_color = Color(0.25, 0.25, 0.27).lerp(Color(1.0, 0.86, 0.5), clampf(lights * 1.5, 0.0, 1.0))
	if lamp_pool_mat != null:
		lamp_pool_mat.albedo_color = Color(1.0, 0.8, 0.45, 0.28 * lights)
	_update_warm_lights(clampf(lights * 1.5, 0.0, 1.0), delta)
	if car_head != null:
		car_head.visible = lights > 0.3
	if ground_mat != null:
		ground_mat.set_shader_parameter("wet", wet)

	if rain != null:
		rain.emitting = wet > 0.25
		rain.global_position = cam.global_position + Vector3(0, 12.0, 0)
	if rain_snd != null:
		rain_snd.volume_db = lerpf(-50.0, -14.0, wet)
		if wet > 0.05 and not rain_snd.playing:
			rain_snd.play()
		elif wet <= 0.02 and rain_snd.playing:
			rain_snd.stop()


# ================================================================
# ASHFALL: phone jobs (courier / getaway)
# ================================================================

func _mis_rect() -> Rect2:
	return Rect2(30.0, 260.0, 600.0, 190.0)


func _mis_accept_rect() -> Rect2:
	return Rect2(55.0, 350.0, 270.0, 80.0)


func _mis_skip_rect() -> Rect2:
	return Rect2(335.0, 350.0, 270.0, 80.0)


func _mis_offer() -> void:
	var p3 := car.position if in_car else player.position
	var pp := Vector2(p3.x, p3.z)
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	for tries in 20:
		a = Vector2(randi_range(-3, 3), randi_range(-3, 3)) * BLOCK
		if a.distance_to(pp) > 70.0 and a.distance_to(pp) < 220.0:
			break
	for tries in 20:
		b = Vector2(randi_range(-3, 3), randi_range(-3, 3)) * BLOCK
		if b.distance_to(a) > 130.0:
			break
	mis_type = 1 if randf() < 0.35 else 0
	mis_name = "GETAWAY" if mis_type == 1 else "COURIER"
	mis_pick = a
	mis_drop = b
	mis_dist = a.distance_to(b)
	mis_time = (45.0 if mis_type == 1 else 30.0) + mis_dist / 13.0
	var rw := 300.0 + mis_dist * 3.5
	if mis_type == 1:
		rw *= 2.2
	mis_reward = int(round(rw / 50.0)) * 50
	mis_state = 1
	mis_offer_t = 18.0
	_sfx3d("radio", player.position, 0.0, 0.8, 60.0)


func _mis_accept() -> void:
	mis_state = 2
	_set_dest(mis_pick)
	_toast("%s ACCEPTED - FOLLOW THE ROUTE" % mis_name, 3.0)


func _mis_end(ok: bool) -> void:
	if ok:
		if apps != null:
			apps.add_money(mis_reward)
		_toast("JOB COMPLETE  +$%d" % mis_reward, 3.5)
		mis_cd = 40.0
		if mis_type == 1:
			stars = 0
			evade_t = 0.0
	else:
		_toast("JOB FAILED", 3.0)
		mis_cd = 25.0
	mis_state = 0
	_clear_route()


func _update_mission(delta: float) -> void:
	if menu_active or net_client:
		return
	if dead:
		if mis_state >= 2:
			_mis_end(false)
		return
	if mis_state == 0:
		mis_cd -= delta
		if mis_cd <= 0.0 and stars == 0:
			_mis_offer()
	elif mis_state == 1:
		mis_offer_t -= delta
		if mis_offer_t <= 0.0:
			mis_state = 0
			mis_cd = 30.0
	else:
		var p3 := car.position if in_car else player.position
		var pp := Vector2(p3.x, p3.z)
		if mis_state == 2:
			if pp.distance_to(mis_pick) < 12.0:
				mis_state = 3
				mis_left = mis_time
				_set_dest(mis_drop)
				if mis_type == 1 and int(gset["police"]) == 1:
					stars = 3
					wanted_cool = 4.0
					spawn_t = 0.5
					evade_t = 0.0
					_toast("GO GO GO - POLICE ARE ON YOU!", 3.0)
				else:
					_toast("PACKAGE PICKED UP - DELIVER IT", 3.0)
				_sfx3d("radio", player.position, 0.0, 1.0, 60.0)
		else:
			mis_left -= delta
			if pp.distance_to(mis_drop) < 12.0:
				_mis_end(true)
			elif mis_left <= 0.0:
				_mis_end(false)


func _draw_mission(s: Vector2) -> void:
	if mis_state == 1:
		var r := _mis_rect()
		ui.draw_style_box(sb_map, r)
		_txtw(ui, "NEW JOB: " + mis_name, r.position + Vector2(r.size.x * 0.5, 40.0), 34, Color(1.0, 0.85, 0.4), 560.0)
		_txtw(ui, "REWARD $%d   |   %d m" % [mis_reward, int(mis_dist)], r.position + Vector2(r.size.x * 0.5, 90.0), 26, Color.WHITE, 560.0)
		var a := _mis_accept_rect()
		ui.draw_style_box(sb_btn, a)
		_txtw(ui, "ACCEPT", a.position + a.size * 0.5, 30, Color(0.4, 1.0, 0.55), 260.0)
		var k := _mis_skip_rect()
		ui.draw_style_box(sb_btn, k)
		_txtw(ui, "SKIP", k.position + k.size * 0.5, 30, Color.WHITE, 260.0)
	elif mis_state >= 2:
		var tgt := mis_pick if mis_state == 2 else mis_drop
		var p3 := car.position if in_car else player.position
		var dd := Vector2(p3.x, p3.z).distance_to(tgt)
		var line := "%s: GO TO PICKUP  %d m" % [mis_name, int(dd)]
		if mis_state == 3:
			line = "%s: DELIVER  %d m   %d s" % [mis_name, int(dd), int(maxf(mis_left, 0.0))]
		_txtw(ui, line, Vector2(s.x * 0.5, 215.0), 26, Color(0.85, 0.5, 1.0), 900.0)


# ================================================================
# ASHFALL: per-weapon grips (two-hand IK) + boxing
# ================================================================

func _hold_pose(_delta: float) -> bool:
	if player_ik == null or not player_ik.ok or char_skeleton == null or not gun_free or cur_weapon < 1:
		return false
	var rig := gun_visuals[cur_weapon] as WeaponRig
	if rig == null:
		return false
	var sk := char_skeleton
	var ik := player_ik
	var fw := ik.aim_dir.normalized()
	var rt := fw.cross(Vector3.UP)
	if rt.length() < 0.05:
		rt = Vector3(cos(cam_yaw), 0.0, -sin(cam_yaw))
	rt = rt.normalized()
	var up := rt.cross(fw).normalized()
	var gb := Basis(rt, up, -fw)
	var hold: Dictionary = HOLD[cur_weapon]
	var rload := 0.0
	var rhand: Array = []
	if reloading:
		rig.reload_p = clampf(1.0 - reload_t / float(WeaponRig.RELOAD_T[cur_weapon]), 0.0, 1.0)
		rhand = rig.reload_hand()
		rload = smoothstep(0.0, 0.15, rig.reload_p) * (1.0 - smoothstep(0.85, 1.0, rig.reload_p))
	else:
		rig.reload_p = -1.0
	# bladed stance for long guns; the chest rocks back with each shot
	var blade := float(hold["blade"])
	ik.torso_yaw = lerpf(ik.torso_yaw, blade - (0.0 if fp_view else leg_off), 0.3)
	ik.torso_pitch = rig.rise * 0.22
	var rsh := ik.joint_world(sk, ik.b_ur)
	var lsh := ik.joint_world(sk, ik.b_ul)
	var mid := (rsh + lsh) * 0.5
	rsh = mid + (rsh - mid).rotated(Vector3.UP, ik.torso_yaw)
	lsh = mid + (lsh - mid).rotated(Vector3.UP, ik.torso_yaw)
	var rreach := ik.reach_world(sk, ik.b_ur, ik.b_fr, ik.b_hr) * 0.98
	var lreach := ik.reach_world(sk, ik.b_ul, ik.b_fl, ik.b_hl) * 0.98
	var off: Vector3 = hold["pos"]
	var sway := sin(time * 1.7) * 0.004
	var bob := 0.0
	if speed > 0.5:
		bob = sin(ik_phase * 2.0) * 0.012 * clampf(speed / MAX_SPEED, 0.0, 1.0)
	# reload: cant the weapon and bring it in
	gb = Basis(fw, -0.45 * rload) * Basis(rt, rig.rise + 0.16 * rload) * Basis(up, rig.yaw * 0.4) * gb
	gb = Basis(gb.z, rig.roll * 0.5) * gb
	var origin := rsh + rt * off.x + up * (off.y + bob + sway) + fw * (off.z - rig.back - 0.09 * rload)

	var rf: Vector3 = (GRIP_R["f"] as Vector3).normalized()
	var rn: Vector3 = GRIP_R["n"]
	var wr: Vector3 = rig.mark("grip_r") + (GRIP_R["at"] as Vector3)
	var lgrip: Dictionary = GRIP_L_PISTOL if cur_weapon == 1 else GRIP_L_LONG
	var lf: Vector3 = (lgrip["f"] as Vector3).normalized()
	var ln: Vector3 = lgrip["n"]
	var lat: Vector3 = lgrip["at"]
	var wl: Vector3 = rig.mark("grip_l") + lat
	var lcurl: Array = CURL_L_PISTOL if cur_weapon == 1 else CURL_L_LONG
	if cur_weapon == 3:
		wl.z += rig.pump_pos()
	if reloading:
		var w := float(rhand[1])
		var hp: Vector3 = rhand[0]
		var f2 := Vector3(0.6, 0.3, -0.75).normalized()
		wl = wl.lerp(hp - f2 * 0.055 + Vector3(-0.012, -0.03, 0.0), w)
		lf = lf.slerp(f2, w)
		ln = ln.normalized().slerp(Vector3.UP, w)
		if w > 0.5:
			lcurl = CURL_L_HOLD
	for it in 6:
		var over := maxf((origin + gb * wr).distance_to(rsh) - rreach, (origin + gb * wl).distance_to(lsh) - lreach)
		if over <= 0.0:
			break
		origin -= fw * minf(over, 0.05)
	gun_node.global_transform = Transform3D(gb, origin)
	ik.tgt_r = origin + gb * wr
	ik.tgt_l = origin + gb * wl
	ik.hand_f_r = gb * rf
	ik.hand_n_r = gb * rn
	ik.hand_f_l = gb * lf
	ik.hand_n_l = gb * ln
	var pull := clampf(1.0 - rig.shot_t / 0.14, 0.0, 1.0)
	var cr: Array = []
	for i in 5:
		var row: Array = []
		for j in 3:
			row.append(float(CURL_R[i][j]) + float(CURL_FIRE[i][j]) * pull)
		cr.append(row)
	ik.curl_r = cr
	ik.curl_l = lcurl
	ik.grip_r = 1.0
	ik.grip_l = 1.0
	var pe := float(hold["pe"])
	ik.pole_r = -up + rt * pe
	ik.pole_l = -up - rt * pe * 0.6
	ik.rmode = 5
	ik.lmode = 5
	return true


func _fight_pose(_delta: float) -> bool:
	if player_ik == null or not player_ik.ok or char_skeleton == null:
		return false
	var sk := char_skeleton
	var ik := player_ik
	var yaw := model.rotation.y
	var fw := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var rt := Vector3(cos(yaw), 0.0, -sin(yaw))
	var up := Vector3.UP
	var rsh := ik.joint_world(sk, ik.b_ur)
	var lsh := ik.joint_world(sk, ik.b_ul)
	var rr := ik.reach_world(sk, ik.b_ur, ik.b_fr, ik.b_hr) * 0.97
	var lr := ik.reach_world(sk, ik.b_ul, ik.b_fl, ik.b_hl) * 0.97
	var ch := (rsh + lsh) * 0.5
	var bob := sin(time * 3.2) * 0.012
	if speed > 0.5:
		bob = sin(ik_phase * 2.0) * 0.02
	var g_l := ch + rt * -0.15 + up * (0.02 + bob) + fw * 0.34
	var g_r := ch + rt * 0.11 + up * (0.0 - bob) + fw * 0.28
	var t_l := g_l
	var t_r := g_r
	var pl := -up - rt * 0.5
	var pr := -up + rt * 0.5
	if punch_t > 0.0:
		var pp := clampf(1.0 - punch_t / punch_dur, 0.0, 1.0)
		var bell := sin(pp * PI)
		if punch_kind == 0:
			t_l = g_l.lerp(lsh + fw * lr + rt * 0.02, bell)
			pl = -up - rt * 0.3
		elif punch_kind == 1:
			t_r = g_r.lerp(rsh + fw * rr + rt * -0.10, bell)
			pr = -up + rt * 0.3
		elif punch_kind == 2:
			var hx := lerpf(-0.45, 0.06, smoothstep(0.15, 0.75, pp))
			var hook := ch + rt * hx + fw * (0.22 + 0.22 * bell) + up * 0.03
			t_l = g_l.lerp(hook, bell)
			pl = -rt + up * 0.35
		else:
			var uy := lerpf(-0.30, 0.14, smoothstep(0.1, 0.7, pp))
			var upc := ch + rt * 0.10 + fw * (0.28 + 0.14 * bell) + up * uy
			t_r = g_r.lerp(upc, bell)
			pr = -up + rt * 0.3
	ik.tgt_l = t_l
	ik.tgt_r = t_r
	ik.pole_l = pl
	ik.pole_r = pr
	ik.rmode = 5
	ik.lmode = 5
	return true


func _start_punch(dir: Vector3) -> void:
	if punch_idle > 1.4:
		punch_i = 0
	punch_kind = punch_i % 4
	punch_i += 1
	punch_idle = 0.0
	punch_dur = 0.36 if punch_kind == 3 else 0.30
	punch_t = punch_dur
	punch_hit_t = punch_dur * 0.42
	punch_pending = true
	a_cur = ""
	model.rotation.y = atan2(-dir.x, -dir.z)
	aim_t = 3.0


func _update_punch(delta: float) -> void:
	punch_idle += delta
	if punch_pending:
		punch_hit_t -= delta
		if punch_hit_t <= 0.0:
			punch_pending = false
			_punch_hit()


func _punch_hit() -> void:
	var w: Dictionary = WEAPONS[0]
	var rng := float(w["range"])
	var flat := Vector3(-sin(model.rotation.y), 0.0, -cos(model.rotation.y))
	var dmg := float(w["dmg"]) * (1.6 if punch_kind == 3 else 1.0)
	var hit_any := false
	for p in peds:
		if p.dead:
			continue
		var to := p.position - player.position
		to.y = 0.0
		if to.length() < rng and flat.angle_to(to.normalized()) < 1.0:
			_damage_ped(p, dmg)
			_impact(p.position + Vector3(0, 1.3, 0), -flat, true)
			hit_any = true
			if punch_kind == 3 and p.dead:
				_fling(p, to)
	for ob in officers.duplicate():
		var o := ob as Officer
		if o == null or o.dead:
			continue
		var to2 := o.position - player.position
		to2.y = 0.0
		if to2.length() < rng and flat.angle_to(to2.normalized()) < 1.0:
			_damage_ped(o, dmg)
			_impact(o.position + Vector3(0, 1.3, 0), -flat, true)
			hit_any = true
			if punch_kind == 3 and o.dead:
				_fling(o, to2)
	for rid in remotes.keys():
		var rp: RemotePed = remotes[rid]
		if not is_instance_valid(rp) or rp.dead:
			continue
		var to3 := rp.position - player.position
		to3.y = 0.0
		if to3.length() < rng and flat.angle_to(to3.normalized()) < 1.0:
			_hit_remote(rp, dmg)
			hit_any = true
	if hit_any:
		hit_marker_t = 0.2
		_sfx3d("step", player.position + flat + Vector3(0, 1.2, 0), 4.0, 0.5, 40.0)
		cam_shake = maxf(cam_shake, 0.25)


# ================================================================
# Real animation hooks (Mixamo / any retargeted clip)
# ================================================================

func _fist_anims_exist() -> bool:
	for k in ["guard", "jab", "cross", "hook", "upper"]:
		if _wa(0, String(k)) != "":
			return true
	return false


func _fist_want(walk: bool, run: bool) -> String:
	if punch_t > 0.0:
		var keys := ["jab", "cross", "hook", "upper"]
		var pk := String(keys[punch_kind])
		return _first([_wa(0, pk), _wa(0, "jab"), _wa(0, "cross"), _wa(0, "hook"), _wa(0, "upper")])
	var g := _wa(0, "guard")
	if g != "" and not walk and not run:
		return g
	return ""


func _is_punch_anim(n: String) -> bool:
	if n == "":
		return false
	return n == _wa(0, "jab") or n == _wa(0, "cross") or n == _wa(0, "hook") or n == _wa(0, "upper")


func _fist_anim_on() -> bool:
	if anim_player == null or a_cur == "":
		return false
	var names := [_wa(0, "guard"), _wa(0, "jab"), _wa(0, "cross"), _wa(0, "hook"), _wa(0, "upper")]
	if not (a_cur in names):
		return false
	return bool(_flags(player_ckey, a_cur)[0])


func _gun_anim_on() -> bool:
	if anim_player == null or cur_weapon < 1:
		return false
	var an := _first([_wa(cur_weapon, "aim"), _wa(cur_weapon, "idle"), _wa(cur_weapon, "walk")])
	if an == "":
		return false
	return bool(_flags(player_ckey, an)[0])


func _set_gun_free(free: bool) -> void:
	if free == gun_free or gun_node == null or hold_parent == null:
		return
	if player_ik == null or not player_ik.ok:
		return
	gun_free = free
	var old := gun_node.get_parent()
	if old != null:
		old.remove_child(gun_node)
	if free:
		model.add_child(gun_node)
		gun_node.scale = Vector3.ONE
	else:
		hold_parent.add_child(gun_node)
		gun_node.position = GUN_HAND_POS
		gun_node.rotation_degrees = GUN_HAND_ROT


func _vignette_tex() -> GradientTexture2D:
	if vig_tex == null:
		var gr := Gradient.new()
		gr.colors = PackedColorArray([Color(0.6, 0.0, 0.0, 0.0), Color(0.6, 0.0, 0.0, 0.0), Color(0.78, 0.02, 0.02, 0.9)])
		gr.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
		vig_tex = GradientTexture2D.new()
		vig_tex.gradient = gr
		vig_tex.fill = GradientTexture2D.FILL_RADIAL
		vig_tex.fill_from = Vector2(0.5, 0.5)
		vig_tex.fill_to = Vector2(1.0, 0.5)
		vig_tex.width = 256
		vig_tex.height = 128
	return vig_tex


# ================================================================
# ASHFALL: driving arrows, first person, doors, trunk, radio
# ================================================================

const TRUNK_DECK_FRAC := 0.58


func _view_center() -> Vector2:
	return Vector2(100.0, 285.0)


func _radio_center() -> Vector2:
	return Vector2(100.0, 380.0)


func _trunk_center() -> Vector2:
	return _vp() - Vector2(520.0, 130.0)


func _arrow_rect(k: String) -> Rect2:
	var sv := _vp()
	var c := Vector2.ZERO
	var sz := Vector2.ZERO
	if k == "L":
		c = Vector2(180.0, sv.y - 140.0)
		sz = Vector2(210.0, 170.0)
	elif k == "R":
		c = Vector2(410.0, sv.y - 140.0)
		sz = Vector2(210.0, 170.0)
	elif k == "U":
		c = Vector2(sv.x - 150.0, sv.y - 215.0)
		sz = Vector2(190.0, 330.0)
	else:
		c = Vector2(sv.x - 380.0, sv.y - 170.0)
		sz = Vector2(180.0, 240.0)
	return Rect2(c - sz * 0.5, sz)


func _arrow_center(k: String) -> Vector2:
	return _arrow_rect(k).get_center()


func _arrow_hit(p: Vector2) -> String:
	for k in ["L", "R", "U", "D"]:
		if _arrow_rect(String(k)).grow(10.0).has_point(p):
			return String(k)
	return ""


func _steer_btn(c: Control, k: String, pressed: bool) -> void:
	var r := _arrow_rect(k)
	if pressed:
		r = r.grow(-5.0)
	c.draw_style_box(sb_key_dn if pressed else sb_key, r)
	var ctr := r.get_center()
	var sgn := -1.0 if k == "L" else 1.0
	var col := Color(1, 1, 1, 1.0 if pressed else 0.88)
	for i in 2:
		var ox := ctr.x + sgn * (float(i) * 30.0 - 15.0)
		var pts := PackedVector2Array([Vector2(ox - sgn * 17.0, ctr.y - 38.0), Vector2(ox + sgn * 17.0, ctr.y), Vector2(ox - sgn * 17.0, ctr.y + 38.0)])
		c.draw_polyline(pts, Color(col.r, col.g, col.b, col.a * (1.0 if i == 0 else 0.4)), 11.0, true)


func _pedal(c: Control, k: String, pressed: bool) -> void:
	var r := _arrow_rect(k)
	var gas := k == "U"
	if pressed:
		r = r.grow(-5.0)
	var sbx := sb_key
	if pressed:
		sbx = sb_gas_dn if gas else sb_brk_dn
	c.draw_style_box(sbx, r)
	var cx := r.get_center().x
	var gy := r.position.y + r.size.y * 0.46
	var gcol := Color(1, 1, 1, 0.34 if pressed else 0.2)
	while gy < r.end.y - 52.0:
		c.draw_line(Vector2(r.position.x + 30.0, gy), Vector2(r.end.x - 30.0, gy), gcol, 3.0, true)
		gy += 22.0
	var ic := Color(1, 1, 1, 1.0 if pressed else 0.88)
	var dir := -1.0 if gas else 1.0
	var y0 := r.position.y + (r.size.y * 0.2 if gas else r.size.y * 0.22)
	for i in 2:
		var yy := y0 + float(i) * 30.0
		var pts := PackedVector2Array([Vector2(cx - 32.0, yy - dir * 13.0), Vector2(cx, yy + dir * 13.0), Vector2(cx + 32.0, yy - dir * 13.0)])
		c.draw_polyline(pts, Color(ic.r, ic.g, ic.b, ic.a * (1.0 if i == 0 else 0.4)), 10.0, true)
	_txt(c, "GAS" if gas else "BRAKE", Vector2(cx, r.end.y - 28.0), 26 if gas else 22, ic)


func _clear_drive_ids() -> void:
	left_id = -1
	right_id = -1
	gas_id = -1
	rev_id = -1


# ---------------------------------------------------------------- car geometry helpers

func _door_len() -> float:
	return car_bb.size.z * 0.25


func _door_hinge_z() -> float:
	return car_bb.position.z + car_bb.size.z * 0.4


func _door_x(left: bool) -> float:
	if left:
		return car_bb.position.x
	return car_bb.position.x + car_bb.size.x


func _door_h() -> float:
	return minf(car_bb.size.y * 0.45, 0.7)


func _door_y() -> float:
	return car_bb.position.y + car_bb.size.y * 0.30 + _door_h() * 0.5


func _seat_di(di: int) -> Vector3:
	var fx := 0.27 if di == 0 else 0.73
	return Vector3(car_bb.position.x + car_bb.size.x * fx, car_bb.position.y + 0.2, _door_hinge_z() + _door_len() * 0.45)


func _seat_local() -> Vector3:
	return _seat_di(0)


func _fp_eye_local() -> Vector3:
	var sl := _seat_local()
	return Vector3(sl.x, car_bb.position.y + car_bb.size.y * 0.80, sl.z - 0.1)


func _trunk_len() -> float:
	return car_bb.size.z * 0.17


func _deck_y() -> float:
	return car_bb.position.y + car_bb.size.y * TRUNK_DECK_FRAC


func _trunk_z() -> float:
	return car_bb.position.z + car_bb.size.z - _trunk_len()


func _bag_home() -> Vector3:
	return Vector3(0.0, _deck_y() + 0.14, car_bb.position.z + car_bb.size.z - 0.34)


func _car_body_color() -> Color:
	var best_v := 0.0
	var best := Color(0.22, 0.30, 0.48)
	var stack: Array = [car_visual]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is MeshInstance3D:
			var mi := n as MeshInstance3D
			if mi.mesh != null and mi.mesh.get_surface_count() > 0:
				var vol := mi.mesh.get_aabb().get_volume()
				var m := mi.get_active_material(0)
				if vol > best_v and m is BaseMaterial3D:
					best_v = vol
					best = (m as BaseMaterial3D).albedo_color
		for ch in n.get_children():
			stack.append(ch)
	var lum := best.r * 0.3 + best.g * 0.59 + best.b * 0.11
	if lum < 0.07 or lum > 0.92:
		best = Color(0.22, 0.30, 0.48)
	best.a = 1.0
	return best


func _make_door(left: bool, col: Color) -> Node3D:
	var sgn := -1.0 if left else 1.0
	var dl := _door_len()
	var y0 := car_bb.position.y + car_bb.size.y * 0.20
	var y1 := car_bb.position.y + car_bb.size.y * 0.55
	var y2 := car_bb.position.y + car_bb.size.y * 0.90
	var pivot := Node3D.new()
	pivot.position = Vector3(_door_x(left) - sgn * 0.06, 0.0, _door_hinge_z())
	var body := _mat(col)
	body.metallic = 0.55
	body.roughness = 0.3
	var dark := _mat(Color(0.04, 0.04, 0.05))
	var chrome := _mat(Color(0.82, 0.84, 0.88))
	chrome.metallic = 0.95
	chrome.roughness = 0.18
	var glass := _mat(Color(0.12, 0.18, 0.28, 0.5))
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.7
	glass.roughness = 0.08
	# اللوح السفلي
	var lower := MeshInstance3D.new()
	lower.mesh = _boxm(Vector3(0.08, y1 - y0, dl))
	lower.position = Vector3(0.0, (y0 + y1) * 0.5, dl * 0.5)
	lower.material_override = body
	pivot.add_child(lower)
	# الجزء الداخلي المظلم (يظهر عند الفتح)
	var inner := MeshInstance3D.new()
	inner.mesh = _boxm(Vector3(0.03, y1 - y0 - 0.1, dl * 0.9))
	inner.position = Vector3(-sgn * 0.055, (y0 + y1) * 0.5, dl * 0.5)
	inner.material_override = _mat(Color(0.08, 0.08, 0.1))
	pivot.add_child(inner)
	# الزجاج
	var win := MeshInstance3D.new()
	win.mesh = _boxm(Vector3(0.025, y2 - y1 - 0.04, dl * 0.84))
	win.position = Vector3(0.0, (y1 + y2) * 0.5, dl * 0.5)
	win.material_override = glass
	pivot.add_child(win)
	# إطار النافذة
	var top := MeshInstance3D.new()
	top.mesh = _boxm(Vector3(0.05, 0.035, dl * 0.92))
	top.position = Vector3(0.0, y2, dl * 0.5)
	top.material_override = dark
	pivot.add_child(top)
	var fr := MeshInstance3D.new()
	fr.mesh = _boxm(Vector3(0.05, y2 - y1, 0.04))
	fr.position = Vector3(0.0, (y1 + y2) * 0.5, dl * 0.04)
	fr.material_override = dark
	pivot.add_child(fr)
	var rr := MeshInstance3D.new()
	rr.mesh = _boxm(Vector3(0.05, y2 - y1, 0.04))
	rr.position = Vector3(0.0, (y1 + y2) * 0.5, dl * 0.96)
	rr.material_override = dark
	pivot.add_child(rr)
	# شريط كروم على خط الخصر
	var belt := MeshInstance3D.new()
	belt.mesh = _boxm(Vector3(0.09, 0.02, dl * 0.97))
	belt.position = Vector3(0.0, y1, dl * 0.5)
	belt.material_override = chrome
	pivot.add_child(belt)
	# المرآة
	var mir := MeshInstance3D.new()
	mir.mesh = _boxm(Vector3(0.1, 0.1, 0.16))
	mir.position = Vector3(sgn * 0.13, y1 + 0.1, dl * 0.02)
	mir.material_override = body
	pivot.add_child(mir)
	var mg := MeshInstance3D.new()
	mg.mesh = _boxm(Vector3(0.012, 0.08, 0.13))
	mg.position = Vector3(sgn * 0.185, y1 + 0.1, dl * 0.02)
	mg.material_override = glass
	pivot.add_child(mg)
	# المقبض
	var handle := MeshInstance3D.new()
	handle.name = "h"
	handle.mesh = _boxm(Vector3(0.05, 0.035, 0.18))
	handle.position = Vector3(sgn * 0.07, y1 - 0.07, dl * 0.8)
	handle.material_override = chrome
	pivot.add_child(handle)
	var edge := Node3D.new()
	edge.name = "e"
	edge.position = Vector3(0.0, y1 + 0.1, dl)
	pivot.add_child(edge)
	pivot.visible = false
	return pivot


func _build_car_extras() -> void:
	var acc: Array = []
	_collect_aabb(car_visual, Transform3D.IDENTITY, acc)
	if acc.is_empty():
		car_bb = AABB(Vector3(-1.0, 0.0, -2.7), Vector3(2.0, 1.4, 5.4))
	else:
		car_bb = acc[0]
	var col := _car_body_color()
	for di in 2:
		doors[di] = _make_door(di == 0, col)
		car.add_child(doors[di])

	var tl := _trunk_len()
	var body := _mat(col)
	body.metallic = 0.5
	body.roughness = 0.35
	trunk_pivot = Node3D.new()
	trunk_pivot.position = Vector3(0.0, _deck_y(), _trunk_z())
	var lid := MeshInstance3D.new()
	lid.mesh = _boxm(Vector3(car_bb.size.x * 0.8, 0.06, tl))
	lid.position = Vector3(0.0, 0.03, tl * 0.5)
	lid.material_override = body
	trunk_pivot.add_child(lid)
	var under := MeshInstance3D.new()
	under.mesh = _boxm(Vector3(car_bb.size.x * 0.72, 0.03, tl * 0.9))
	under.position = Vector3(0.0, -0.02, tl * 0.5)
	under.material_override = _mat(Color(0.05, 0.05, 0.07))
	trunk_pivot.add_child(under)
	var te := Node3D.new()
	te.name = "e"
	te.position = Vector3(0.0, 0.05, tl)
	trunk_pivot.add_child(te)
	trunk_pivot.visible = false
	car.add_child(trunk_pivot)
	trunk_bay = MeshInstance3D.new()
	trunk_bay.mesh = _boxm(Vector3(car_bb.size.x * 0.76, 0.03, tl * 0.96))
	trunk_bay.position = Vector3(0.0, _deck_y() + 0.02, _trunk_z() + tl * 0.5)
	trunk_bay.material_override = _mat(Color(0.03, 0.03, 0.04))
	trunk_bay.visible = false
	car.add_child(trunk_bay)

	bag_node = Node3D.new()
	var bm := MeshInstance3D.new()
	bm.mesh = _boxm(Vector3(0.46, 0.24, 0.26))
	bm.material_override = _mat(Color(0.07, 0.11, 0.08))
	bag_node.add_child(bm)
	var strap := MeshInstance3D.new()
	strap.mesh = _boxm(Vector3(0.06, 0.26, 0.28))
	strap.material_override = _mat(Color(0.55, 0.45, 0.28))
	bag_node.add_child(strap)
	var hnd := MeshInstance3D.new()
	hnd.mesh = _boxm(Vector3(0.2, 0.03, 0.03))
	hnd.position = Vector3(0.0, 0.14, 0.0)
	hnd.material_override = _mat(Color(0.55, 0.45, 0.28))
	bag_node.add_child(hnd)
	bag_node.position = _bag_home()
	bag_node.visible = false
	car.add_child(bag_node)

	fp_dash = Node3D.new()
	var eye := _fp_eye_local()
	var wp := Node3D.new()
	wp.position = eye + Vector3(0.0, -0.30, -0.55)
	wp.rotation_degrees = Vector3(62.0, 0.0, 0.0)
	fp_dash.add_child(wp)
	fp_wheel = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.15
	tm.outer_radius = 0.19
	fp_wheel.mesh = tm
	fp_wheel.material_override = _mat(Color(0.05, 0.05, 0.06))
	wp.add_child(fp_wheel)
	var spoke := MeshInstance3D.new()
	spoke.mesh = _boxm(Vector3(0.34, 0.02, 0.035))
	spoke.material_override = _mat(Color(0.08, 0.08, 0.1))
	fp_wheel.add_child(spoke)
	var dash := MeshInstance3D.new()
	dash.mesh = _boxm(Vector3(car_bb.size.x * 0.9, 0.14, 0.4))
	dash.position = Vector3(0.0, eye.y - 0.36, eye.z - 0.95)
	dash.material_override = _mat(Color(0.04, 0.04, 0.05))
	fp_dash.add_child(dash)
	fp_dash.visible = false
	car.add_child(fp_dash)


func _update_car_extras(delta: float) -> void:
	supply_cd = maxf(supply_cd - delta, 0.0)
	if doors[0] == null:
		return
	for di in 2:
		var was_d: float = door_open[di]
		var spd_d := 2.0 if door_tgt[di] > was_d else 3.4
		door_open[di] = move_toward(was_d, door_tgt[di], delta * spd_d)
		if was_d < 0.01 and door_open[di] >= 0.01:
			_sfx3d("door_open", car.position, 0.0, randf_range(0.95, 1.05), 60.0)
		if was_d > 0.01 and door_open[di] <= 0.01 and door_tgt[di] <= 0.0:
			_sfx3d("door_close", car.position, 4.0, randf_range(0.95, 1.05), 70.0)
			car_accel_s += 10.0
	var was_t := trunk_open
	trunk_open = move_toward(trunk_open, trunk_target, delta * 1.6)
	if was_t < 0.01 and trunk_open >= 0.01:
		_sfx3d("reload", car.position, -2.0, 0.6, 40.0)
	if was_t > 0.01 and trunk_open <= 0.01 and trunk_target <= 0.0:
		_sfx3d("step", car.position, 6.0, 0.35, 40.0)
	for di in 2:
		var dv: float = door_open[di]
		var ed := dv * dv * (3.0 - 2.0 * dv) + 0.05 * sin(dv * PI)
		doors[di].visible = dv > 0.01
		doors[di].rotation.y = deg_to_rad(70.0) * ed * (-1.0 if di == 0 else 1.0)
	var et := trunk_open * trunk_open * (3.0 - 2.0 * trunk_open)
	trunk_pivot.visible = trunk_open > 0.01
	trunk_pivot.rotation.x = -deg_to_rad(62.0) * et
	trunk_bay.visible = trunk_open > 0.05
	if not bag_carried and bag_node.get_parent() == car:
		bag_node.visible = trunk_open > 0.5 and supply_cd <= 0.0
	var fpcar := fp_view and in_car and not dead
	fp_dash.visible = fpcar
	if fpcar:
		fp_wheel.rotation.y = -car_steer * 4.0


# ---------------------------------------------------------------- scenes (enter / exit / trunk)

func _walk_to(target: Vector3, delta: float, spd: float) -> bool:
	var to := target - player.position
	to.y = 0.0
	var dist := to.length()
	if dist <= 0.15:
		speed = 0.0
		return true
	player.position += to.normalized() * minf(dist, spd * delta)
	speed = spd * 0.9
	model.rotation.y = lerp_angle(model.rotation.y, atan2(-to.x, -to.z), 1.0 - exp(-12.0 * delta))
	return false


func _face(point: Vector3, delta: float) -> void:
	var f := point - player.position
	model.rotation.y = lerp_angle(model.rotation.y, atan2(-f.x, -f.z), 1.0 - exp(-10.0 * delta))


func _ik_target(right: bool, pos: Vector3, pole: Vector3) -> void:
	if player_ik == null or not player_ik.ok:
		return
	if right:
		scene_ik_r = true
		player_ik.tgt_r = pos
		player_ik.pole_r = pole
	else:
		scene_ik_l = true
		player_ik.tgt_l = pos
		player_ik.pole_l = pole


func _scene_start(kind: int) -> void:
	if scene_kind != 0 or dead or map_open:
		return
	if doors[0] == null:
		if kind == 1 and not in_car and car_wreck_t <= 0.0:
			_enter_car(0)
		elif kind == 2 and in_car:
			_exit_car()
		return
	var cf := car.global_transform
	if kind == 1:
		if car_wreck_t > 0.0 or in_car or in_heli:
			return
		var loc := cf.affine_inverse() * player.position
		scene_di = 0 if loc.x <= 0.0 else 1
	elif kind == 2:
		scene_di = 0
		if not in_car:
			return
		in_car = false
		is_passenger = false
		car_seat = -1
		player.position = cf * _seat_local()
		player.velocity = Vector3.ZERO
		player.visible = true
		model.rotation.y = car.rotation.y
		cam_pitch = 0.2
		_clear_drive_ids()
		_set_weapon(cur_weapon, false)
	elif kind == 3:
		if in_car or not near_trunk:
			return
		if supply_cd > 0.0:
			_toast("TRUNK IS EMPTY - RESTOCKING %d s" % int(supply_cd), 2.5)
			return
	_set_phone(false)
	aim_t = 0.0
	scene_kind = kind
	scene_ph = 0
	scene_t = 0.0


func _scene_reset() -> void:
	scene_kind = 0
	scene_ph = 0
	scene_ik_r = false
	scene_ik_l = false
	scene_lunge = 0.0
	door_tgt = [0.0, 0.0]
	trunk_target = 0.0
	if model != null:
		model.scale = Vector3.ONE
		model.rotation.x = 0.0
	if bag_carried and bag_node != null:
		bag_carried = false
		bag_node.reparent(car, false)
		bag_node.position = _bag_home()
		bag_node.rotation = Vector3.ZERO
		bag_node.visible = false


func _scene_step(delta: float) -> void:
	scene_t += delta
	scene_ik_r = false
	scene_ik_l = false
	scene_lunge = 0.0
	var cf := car.global_transform
	if scene_kind == 1:
		_scene_enter(delta, cf)
	elif scene_kind == 2:
		_scene_exit(delta, cf)
	elif scene_kind == 3:
		_scene_trunk(delta, cf)
	_animate(delta, true)


func _sgn(di: int) -> float:
	return -1.0 if di == 0 else 1.0


func _door_outside(cf: Transform3D, di: int) -> Vector3:
	var d := cf * Vector3(_door_x(di == 0) + _sgn(di) * 0.8, 0.0, _door_hinge_z() + _door_len() * 0.37 + 0.55)
	d.y = player.position.y
	return d


func _scene_enter(delta: float, cf: Transform3D) -> void:
	var di := scene_di
	var dpos := _door_outside(cf, di)
	var seat := cf * _seat_di(di)
	var drv := cf * _seat_di(0)
	var hand_r := di == 0
	var dh := doors[di].get_node("h") as Node3D
	if scene_ph == 0:
		if _walk_to(dpos, delta, 4.2) or scene_t > 3.0:
			speed = 0.0
			scene_ph = 1
			scene_t = 0.0
	elif scene_ph == 1:
		speed = 0.0
		_face(dh.global_position, delta)
		scene_lunge = 0.1 * sin(clampf(scene_t / 0.85, 0.0, 1.0) * PI)
		if scene_t < 0.85:
			_ik_target(hand_r, dh.global_position, Vector3.DOWN)
		if scene_t > 0.25:
			door_tgt[di] = 1.0
		if scene_t >= 0.95:
			scene_ph = 2
			scene_t = 0.0
	elif scene_ph == 2:
		var e := clampf(scene_t / 0.6, 0.0, 1.0)
		var es := e * e * (3.0 - 2.0 * e)
		speed = 0.0
		player.position = dpos.lerp(seat, es)
		model.rotation.y = lerp_angle(model.rotation.y, car.rotation.y, 1.0 - exp(-10.0 * delta))
		model.scale = Vector3(1.0, 1.0 - 0.18 * sin(es * PI), 1.0)
		model.rotation.x = -0.32 * sin(es * PI)
		if e >= 1.0:
			if di == 0:
				_finish_enter()
			else:
				scene_ph = 3
				scene_t = 0.0
	else:
		var e3 := clampf(scene_t / 0.5, 0.0, 1.0)
		var es3 := e3 * e3 * (3.0 - 2.0 * e3)
		speed = 0.0
		door_tgt[di] = 0.0
		player.position = seat.lerp(drv, es3)
		model.rotation.y = lerp_angle(model.rotation.y, car.rotation.y, 1.0 - exp(-10.0 * delta))
		model.scale = Vector3(1.0, 1.0 - 0.1 * sin(es3 * PI), 1.0)
		if e3 >= 1.0:
			_finish_enter()


func _finish_enter() -> void:
	scene_kind = 0
	scene_ik_r = false
	scene_ik_l = false
	model.scale = Vector3.ONE
	model.rotation.x = 0.0
	_enter_car(0)
	door_tgt = [0.0, 0.0]


func _scene_exit(delta: float, cf: Transform3D) -> void:
	var dpos := _door_outside(cf, 0)
	var seat := cf * _seat_di(0)
	var dh := doors[0].get_node("h") as Node3D
	if scene_ph == 0:
		speed = 0.0
		player.position = seat
		door_tgt[0] = 1.0
		if scene_t < 0.35:
			_ik_target(true, dh.global_position, Vector3.DOWN)
		if scene_t >= 0.55:
			scene_ph = 1
			scene_t = 0.0
	elif scene_ph == 1:
		var e := clampf(scene_t / 0.6, 0.0, 1.0)
		var es := e * e * (3.0 - 2.0 * e)
		speed = 0.0
		player.position = seat.lerp(dpos, es)
		var outward := cf.basis * Vector3(-1, 0, 0)
		model.rotation.y = lerp_angle(model.rotation.y, atan2(-outward.x, -outward.z), 1.0 - exp(-8.0 * delta))
		model.scale = Vector3(1.0, 1.0 - 0.18 * sin(es * PI), 1.0)
		model.rotation.x = -0.28 * sin(es * PI)
		if e >= 1.0:
			model.scale = Vector3.ONE
			model.rotation.x = 0.0
			scene_ph = 2
			scene_t = 0.0
	else:
		speed = 0.0
		_face(dh.global_position, delta)
		if scene_t >= 0.25:
			door_tgt[0] = 0.0
		_ik_target(true, (doors[0].get_node("e") as Node3D).global_position, Vector3.DOWN)
		if door_open[0] <= 0.02 and scene_t > 0.4:
			scene_kind = 0
			scene_ik_r = false
			model.scale = Vector3.ONE
			model.rotation.x = 0.0
			player_col.set_deferred("disabled", false)


func _give_supplies() -> void:
	for i in range(1, ammo_res.size()):
		ammo_res[i] = maxi(ammo_res[i], int(DEFAULT_RES[i]) * 2)
	hp = minf(hp + 25.0, 100.0)
	_toast("SUPPLIES TAKEN: AMMO + MEDKIT", 3.0)


func _scene_trunk(delta: float, cf: Transform3D) -> void:
	var rpos := cf * Vector3(0.0, 0.0, car_bb.position.z + car_bb.size.z + 0.45)
	rpos.y = player.position.y
	var lid_edge := (trunk_pivot.get_node("e") as Node3D).global_position
	var bag_home := cf * _bag_home()
	var fw := Vector3(-sin(model.rotation.y), 0.0, -cos(model.rotation.y))
	var rt := Vector3(cos(model.rotation.y), 0.0, -sin(model.rotation.y))
	var carry := player.position + fw * 0.34 - rt * 0.30 + Vector3(0, 0.82, 0)
	if scene_ph == 0:
		if _walk_to(rpos, delta, 4.2) or scene_t > 3.0:
			speed = 0.0
			scene_ph = 1
			scene_t = 0.0
	elif scene_ph == 1:
		speed = 0.0
		_face(cf.origin, delta)
		scene_lunge = 0.12 * sin(clampf(scene_t / 0.9, 0.0, 1.0) * PI)
		if scene_t < 0.6:
			_ik_target(true, lid_edge, Vector3.DOWN)
		if scene_t > 0.3:
			trunk_target = 1.0
		if scene_t >= 1.0:
			scene_ph = 2
			scene_t = 0.0
	elif scene_ph == 2:
		speed = 0.0
		_face(cf.origin, delta)
		scene_lunge = 0.26 * sin(clampf(scene_t / 0.95, 0.0, 1.0) * PI)
		var lt := bag_home + Vector3(0, 0.1, 0)
		if scene_t >= 0.55:
			lt = lt.lerp(carry, clampf((scene_t - 0.55) / 0.35, 0.0, 1.0))
		_ik_target(false, lt, Vector3.DOWN)
		if scene_t > 0.45 and not bag_carried:
			bag_carried = true
			bag_node.visible = true
			bag_node.reparent(self, true)
			_give_supplies()
		if bag_carried:
			bag_node.global_position = lt + Vector3(0, -0.16, 0)
		if scene_t >= 0.95:
			scene_ph = 3
			scene_t = 0.0
	else:
		speed = 0.0
		_face(cf.origin, delta)
		_ik_target(false, carry, Vector3.DOWN)
		_ik_target(true, lid_edge, Vector3.DOWN)
		if bag_carried:
			bag_node.global_position = carry + Vector3(0, -0.16, 0)
		if scene_t > 0.15:
			trunk_target = 0.0
		if trunk_open <= 0.02 and scene_t > 0.4:
			scene_kind = 0
			scene_ik_l = false
			scene_ik_r = false
			bag_carried = false
			bag_node.visible = false
			bag_node.reparent(car, false)
			bag_node.position = _bag_home()
			bag_node.rotation = Vector3.ZERO
			supply_cd = 90.0


# ---------------------------------------------------------------- first person

func _toggle_view() -> void:
	fp_view = not fp_view
	cam_pitch = 0.18
	_toast("FIRST PERSON" if fp_view else "THIRD PERSON", 1.5)


func _fp_camera(delta: float) -> void:
	var aiming := aim_t > 0.0 and cur_weapon > 0 and ((not in_car) or is_passenger) and not dead and not phone_open
	aim_blend = move_toward(aim_blend, 1.0 if aiming else 0.0, 4.0 * delta)
	var pos := Vector3.ZERO
	var fov_t := 78.0 - 12.0 * aim_blend
	if in_car:
		pos = car.global_transform * _fp_eye_local()
		if look_id == -1:
			cam_yaw = lerp_angle(cam_yaw, car.rotation.y, 1.0 - exp(-3.0 * delta))
		fov_t = 74.0 + clampf(absf(car_speed) / CAR_MAX, 0.0, 1.0) * 22.0
	else:
		pos = player.position + Vector3(0, 1.62, 0) + Vector3(-sin(cam_yaw), 0.0, -cos(cam_yaw)) * 0.14
	cam.position = pos
	cam.rotation = Vector3(-(cam_pitch - 0.18), cam_yaw, 0.0)
	cam.fov = lerpf(cam.fov, fov_t, 1.0 - exp(-6.0 * delta))
	cam_look = pos


# ---------------------------------------------------------------- radio (synth stations + optional files)

func _radio_stream(i: int) -> AudioStream:
	if radio_cache.has(i):
		return radio_cache[i]
	var f := _load_sound_file("radio%d" % i)
	if f != null:
		_make_loop(f)
		radio_cache[i] = f
		return f
	var st := _synth_station(i)
	radio_cache[i] = st
	return st


func _radio_next() -> void:
	radio_i = (radio_i + 1) % radio_names.size()
	if radio_snd == null:
		return
	if radio_i == 0:
		radio_snd.stop()
		_toast("RADIO OFF", 1.5)
	else:
		radio_snd.stream = _radio_stream(radio_i)
		radio_snd.play()
		_toast(String(radio_names[radio_i]), 2.5)


func _update_radio() -> void:
	if radio_snd == null:
		return
	var want := radio_i > 0 and in_car and not dead
	if want and not radio_snd.playing and radio_snd.stream != null:
		radio_snd.play()
	elif not want and radio_snd.playing:
		radio_snd.stop()


func _synth_station(idx: int) -> AudioStreamWAV:
	var rate := 11025
	var bpms := [0.0, 100.0, 82.0, 122.0, 140.0]
	var roots := [0.0, 55.0, 49.0, 65.41, 41.2]
	var prog := [0, -2, -4, -2]
	var arp := [0, 4, 7, 12]
	var bpm: float = bpms[idx]
	var root: float = roots[idx]
	var beat := 60.0 / bpm
	var bars := 4
	var n := int(beat * 4.0 * float(bars) * float(rate))
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / float(rate)
		var bt := t / beat
		var bar := int(bt / 4.0) % bars
		var beat_i := int(bt) % 4
		var ph := (bt - floorf(bt)) * beat
		var b8 := bt * 2.0
		var ph8 := (b8 - floorf(b8)) * beat * 0.5
		var b16 := bt * 4.0
		var ph16 := (b16 - floorf(b16)) * beat * 0.25
		var step16 := int(b16)
		var off: int = prog[bar]
		var v := 0.0
		var kick_on := idx == 1 or beat_i == 0 or beat_i == 2
		if kick_on:
			v += sin(TAU * 55.0 * ph * (1.0 + 2.0 * exp(-ph * 20.0))) * exp(-ph * 14.0) * 0.85
		if idx != 1 and (beat_i == 1 or beat_i == 3):
			v += (randf() * 2.0 - 1.0) * exp(-ph * 22.0) * 0.32
		if idx == 4:
			v += (randf() * 2.0 - 1.0) * exp(-ph16 * 120.0) * 0.09
		elif idx == 1:
			if int(b8) % 2 == 1:
				v += (randf() * 2.0 - 1.0) * exp(-ph8 * 70.0) * 0.12
		else:
			v += (randf() * 2.0 - 1.0) * exp(-ph8 * 70.0) * 0.08
		var bf := root * pow(2.0, float(off) / 12.0)
		if idx == 4:
			v += sin(TAU * bf * t) * exp(-ph * 2.2) * 0.38
		else:
			v += (sin(TAU * bf * t) + 0.4 * sin(TAU * bf * 2.0 * t)) * exp(-ph8 * 5.0) * 0.26
		if idx == 2 or idx == 3:
			var af := root * 4.0 * pow(2.0, float(off + int(arp[step16 % 4])) / 12.0)
			var wv := sin(TAU * af * t)
			if idx == 3:
				wv = 1.0 if wv > 0.0 else -1.0
			v += wv * exp(-ph16 * 9.0) * 0.1
		if idx == 1:
			var pf := root * 4.0 * pow(2.0, float(off) / 12.0)
			v += (sin(TAU * pf * t) + sin(TAU * pf * 1.26 * t) + sin(TAU * pf * 1.5 * t)) * 0.035
		s[i] = clampf(v * 0.8, -1.0, 1.0)
	return _wav(s, rate, true)


# ================================================================
# Generic retargeting: any humanoid rig can use the same animation files
# ================================================================

func _chain_xf(n: Node, top: Node) -> Transform3D:
	var x := Transform3D.IDENTITY
	var cur := n
	while cur != null:
		if cur is Node3D:
			x = (cur as Node3D).transform * x
		if cur == top:
			break
		cur = cur.get_parent()
	return x


func _rest_data(sk: Skeleton3D, top: Node) -> Dictionary:
	var xf := _chain_xf(sk, top)
	var xq := xf.basis.orthonormalized().get_rotation_quaternion()
	var gq := {}
	var lq := {}
	var pos := {}
	for i in sk.get_bone_count():
		var cn := canon(sk.get_bone_name(i))
		if gq.has(cn):
			continue
		var gr := sk.get_bone_global_rest(i)
		gq[cn] = (xq * gr.basis.orthonormalized().get_rotation_quaternion()).normalized()
		lq[cn] = sk.get_bone_rest(i).basis.orthonormalized().get_rotation_quaternion().normalized()
		pos[cn] = xf * gr.origin
	if not (pos.has("larm") and pos.has("rarm") and pos.has("hips") and pos.has("head")):
		return {}
	var up: Vector3 = (pos["head"] as Vector3) - (pos["hips"] as Vector3)
	var side: Vector3 = (pos["larm"] as Vector3) - (pos["rarm"] as Vector3)
	if up.length() < 0.0001 or side.length() < 0.0001:
		return {}
	up = up.normalized()
	side = side - up * side.dot(up)
	if side.length() < 0.0001:
		return {}
	side = side.normalized()
	var fwd := side.cross(up)
	var fq := Basis(side, up, fwd).get_rotation_quaternion().normalized()
	var fqi := fq.inverse()
	var g2 := {}
	for k in gq.keys():
		g2[k] = (fqi * (gq[k] as Quaternion)).normalized()
	return {"g": g2, "l": lq}


func _needs_generic(sd: Dictionary, td: Dictionary) -> bool:
	if sd.is_empty() or td.is_empty():
		return false
	var sl: Dictionary = sd["l"]
	var tl: Dictionary = td["l"]
	var total := 0.0
	var cnt := 0
	for k in ["larm", "rarm", "lforearm", "rforearm", "lupleg", "rupleg", "lleg", "rleg", "spine", "neck", "head"]:
		if sl.has(k) and tl.has(k):
			total += (sl[k] as Quaternion).angle_to(tl[k] as Quaternion)
			cnt += 1
	if cnt < 6:
		return false
	return total / float(cnt) > 0.12


func _retarget_track(anim: Animation, t: int, nb: String, sd: Dictionary, td: Dictionary) -> void:
	var sg: Dictionary = sd.get("g", {})
	var sl: Dictionary = sd.get("l", {})
	var tg: Dictionary = td.get("g", {})
	var tl: Dictionary = td.get("l", {})
	if not (sg.has(nb) and sl.has(nb) and tg.has(nb) and tl.has(nb)):
		return
	var gs: Quaternion = sg[nb]
	var rs: Quaternion = sl[nb]
	var gt: Quaternion = tg[nb]
	var rtl: Quaternion = tl[nb]
	var rsi := rs.inverse()
	var gsi := gs.inverse()
	var gti := gt.inverse()
	for ki in anim.track_get_key_count(t):
		var qv: Quaternion = anim.track_get_key_value(t, ki)
		var ds := rsi * qv
		var qg := gs * ds * gsi
		var dt := gti * qg * gt
		anim.track_set_key_value(t, ki, (rtl * dt).normalized())
