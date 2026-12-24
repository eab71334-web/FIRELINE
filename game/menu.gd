extends Node
# menu.gd - ASHFALL main menu: cinematic key art, character, settings, LAN lobby

# ---- theme (matches the app icon) ----
const ACC := Color(1.0, 0.48, 0.16)
const ACC_BG := Color(0.96, 0.42, 0.12, 0.96)
const ACC_EDGE := Color(1.0, 0.86, 0.62, 0.55)
const ACC_SOFT := Color(1.0, 0.76, 0.48)
const AMBER := Color(1.0, 0.82, 0.55)
const PANEL_BG := Color(0.055, 0.035, 0.09)
const BTN_BG := Color(0.10, 0.07, 0.15, 0.84)
const UI := "res://game/ui/"

const MT := {
	"en": {"play": "PLAY", "resume": "RESUME", "multi": "MULTIPLAYER", "char": "CHARACTER", "set": "SETTINGS", "back": "BACK", "tag": "OPEN WORLD   |   LOS CITY", "name": "PLAYER NAME", "skin": "CHARACTER", "num": "YOUR PHONE NUMBER", "newnum": "NEW NUMBER", "pop": "POPULATION", "qual": "GRAPHICS / RESOLUTION", "fps": "FRAME RATE", "shadow": "SHADOWS", "police": "POLICE", "pvp": "PLAYER VS PLAYER", "lan": "OPEN TO FRIENDS (LAN)", "showfps": "SHOW FPS", "sens": "CAMERA SENSITIVITY", "vol": "VOLUME", "low": "LOW", "norm": "NORMAL", "high": "HIGH", "med": "MEDIUM", "off": "OFF", "on": "ON", "plow": "LOW", "pnorm": "NORMAL", "phigh": "HIGH", "games": "GAMES ON YOUR WI-FI", "none": "No games found.\nAsk your friend to start the game on the same Wi-Fi.", "join": "JOIN", "ip": "OR ENTER HIS IP ADDRESS", "yourip": "YOUR IP", "host": "Your game is open to friends on the same Wi-Fi", "hostoff": "Your game is private (turn on LAN in settings)", "conn": "Connecting...", "leave": "LEAVE GAME", "tip": "Cross-play: iPhone and Android on the same Wi-Fi.", "phone": "PHONE", "hint": "Name"},
	"ar": {"play": "ابدأ اللعب", "resume": "متابعة", "multi": "لعب جماعي", "char": "الشخصية", "set": "الإعدادات", "back": "رجوع", "tag": "عالم مفتوح   |   لوس سيتي", "name": "اسم اللاعب", "skin": "الشخصية", "num": "رقم هاتفك", "newnum": "رقم جديد", "pop": "عدد السكان", "qual": "الدقة والرسومات", "fps": "معدل الإطارات", "shadow": "الظلال", "police": "الشرطة", "pvp": "قتال اللاعبين", "lan": "مفتوح للأصدقاء (LAN)", "showfps": "عرض الإطارات", "sens": "حساسية الكاميرا", "vol": "الصوت", "low": "منخفضة", "norm": "عادية", "high": "عالية", "med": "متوسطة", "off": "إيقاف", "on": "تشغيل", "plow": "قليل", "pnorm": "عادي", "phigh": "كثير", "games": "ألعاب على شبكتك", "none": "لا توجد ألعاب.\nاطلب من صديقك فتح اللعبة على نفس الواي فاي.", "join": "انضمام", "ip": "أو اكتب عنوان IP الخاص به", "yourip": "عنوان IP الخاص بك", "host": "لعبتك مفتوحة للأصدقاء على نفس الشبكة", "hostoff": "لعبتك خاصة (فعّل LAN من الإعدادات)", "conn": "جاري الاتصال...", "leave": "مغادرة اللعبة", "tip": "اللعب المشترك: آيفون وأندرويد على نفس الواي فاي.", "phone": "الهاتف", "hint": "الاسم"},
}

var g
var lk := "en"
var layer: CanvasLayer
var root: Control
var fade: ColorRect
var bar_t: ColorRect
var bar_b: ColorRect
var title: TextureRect
var art: TextureRect
var head_font: Font
var tagline: Label
var card: Panel
var card_av: Label
var card_name: Label
var card_num: Label
var scr: Dictionary = {}
var cur := ""
var resumed := false
var intro_done := false
var b_play: Button
var b_leave: Button
var name_edit: LineEdit
var skin_lbl: Label
var num_lbl: Label
var ip_edit: LineEdit
var status_lbl: Label
var host_lbl: Label
var ip_lbl: Label
var list_box: VBoxContainer
var last_sig := "x"
var segs: Dictionary = {}
var sliders: Dictionary = {}
var click_snd: AudioStreamPlayer
var dbg: Label
var build_ok := false
var build_step := ""
var safe_btn: Button
var title_line: ColorRect
var ver_lbl: Label


func _t(k: String) -> String:
	var d: Dictionary = MT[lk]
	if d.has(k):
		return String(d[k])
	return String(MT["en"].get(k, k))


# ---------------------------------------------------------------- build helpers

func _sb(bg: Color, border: Color, rad: int, bw: int = 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.set_corner_radius_all(rad)
	s.border_color = border
	s.set_border_width_all(bw)
	s.content_margin_left = 26
	s.content_margin_right = 26
	return s


func _track(col: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(6)
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s


func _lbl(text: String, size: int, col: Color = Color.WHITE, al: int = 0) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = al as HorizontalAlignment
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _btn(text: String, size: Vector2, accent: bool = false, fs: int = 30) -> Button:
	var b := Button.new()
	b.text = text
	b.size = size
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.alignment = HORIZONTAL_ALIGNMENT_CENTER if lk == "ar" else HORIZONTAL_ALIGNMENT_LEFT
	var bg := ACC_BG if accent else BTN_BG
	var bd := ACC_EDGE if accent else Color(1, 1, 1, 0.16)
	b.add_theme_stylebox_override("normal", _sb(bg, bd, 8, 1))
	b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.14), ACC_SOFT if not accent else bd, 8, 1))
	b.add_theme_stylebox_override("pressed", _sb(bg.darkened(0.2), bd, 8, 1))
	b.pivot_offset = size * 0.5
	if not accent:
		var strip := ColorRect.new()
		strip.color = ACC
		strip.size = Vector2(5, size.y)
		strip.modulate.a = 0.35
		strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(strip)
		b.mouse_entered.connect(_btn_hover.bind(strip, true))
		b.mouse_exited.connect(_btn_hover.bind(strip, false))
	b.button_down.connect(_btn_press.bind(b, true))
	b.button_up.connect(_btn_press.bind(b, false))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_size_override("font_size", fs)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.pressed.connect(_click)
	return b


func _btn_hover(strip: ColorRect, on: bool) -> void:
	var tw := create_tween().set_parallel(true)
	tw.tween_property(strip, "modulate:a", 1.0 if on else 0.35, 0.12)
	tw.tween_property(strip, "size:x", 10.0 if on else 5.0, 0.12)


func _btn_press(b: Button, down: bool) -> void:
	var tw := create_tween()
	tw.tween_property(b, "scale", Vector2(0.97, 0.97) if down else Vector2.ONE, 0.08)


func _add_embers(vp: Vector2) -> void:
	var gg := Gradient.new()
	gg.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	gg.offsets = PackedFloat32Array([0.0, 1.0])
	var gtx := GradientTexture2D.new()
	gtx.gradient = gg
	gtx.fill = GradientTexture2D.FILL_RADIAL
	gtx.fill_from = Vector2(0.5, 0.5)
	gtx.fill_to = Vector2(1.0, 0.5)
	gtx.width = 32
	gtx.height = 32
	var em := CPUParticles2D.new()
	em.texture = gtx
	em.amount = 45
	em.lifetime = 8.0
	em.preprocess = 8.0
	em.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	em.emission_rect_extents = Vector2(vp.x * 0.5, 8.0)
	em.position = Vector2(vp.x * 0.5, vp.y + 10.0)
	em.direction = Vector2(0.3, -1.0)
	em.spread = 22.0
	em.gravity = Vector2.ZERO
	em.initial_velocity_min = 40.0
	em.initial_velocity_max = 150.0
	em.scale_amount_min = 0.12
	em.scale_amount_max = 0.45
	var ramp := Gradient.new()
	ramp.colors = PackedColorArray([Color(1.0, 0.75, 0.4, 0.0), Color(1.0, 0.68, 0.3, 0.8), Color(1.0, 0.3, 0.2, 0.0)])
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	em.color_ramp = ramp
	root.add_child(em)


func _panel(r: Rect2, alpha: float = 0.72) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	var bgc := PANEL_BG
	bgc.a = alpha
	p.add_theme_stylebox_override("panel", _sb(bgc, Color(1.0, 0.7, 0.45, 0.28), 14, 2))
	return p


func _screen(n: String) -> Control:
	var c := Control.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(c)
	scr[n] = c
	c.visible = false
	return c


func report() -> String:
	var fa := fade.color.a if fade != null else -1.0
	var pa := b_play.modulate.a if b_play != null else -1.0
	var rv := "null"
	if root != null:
		rv = str(root.visible)
	return "build_ok=%s\nstep=%s\nintro_done=%s\nroot_visible=%s\nfade_alpha=%.2f\nplay_alpha=%.2f\nscreen=%s" % [str(build_ok), build_step, str(intro_done), rv, fa, pa, cur]


func is_ok() -> bool:
	if not build_ok or not intro_done:
		return false
	if cur != "main" and cur != "":
		return true
	if not scr.has("main") or fade == null or b_play == null:
		return false
	return fade.color.a < 0.1 and b_play.modulate.a > 0.9 and (scr["main"] as Control).visible


func _dbg(t: String) -> void:
	build_step = t
	if dbg != null:
		dbg.text = "menu build: " + t


func _safe_play() -> void:
	root.visible = false
	get_viewport().disable_3d = false
	g.menu_active = false
	g.cam_ease = 1.6
	g.net_autostart = true
	g.apply_gset()


func _click() -> void:
	if click_snd != null:
		click_snd.play()


# ---------------------------------------------------------------- build

func _ready() -> void:
	build_step = "ready-called"


func setup() -> void:
	build_step = "setup-start"
	var ap = g.get("apps")
	if ap != null and String(ap.get("lang")) == "ar":
		lk = "ar"
	build_step = "lang"
	layer = CanvasLayer.new()
	layer.layer = 20
	add_child(layer)
	build_step = "layer"
	root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)
	build_step = "root"
	var th := Theme.new()
	var sf := SystemFont.new()
	sf.font_names = PackedStringArray(["Geeza Pro", "Noto Sans Arabic", "Arial", "Helvetica"])
	var fb: Array[Font] = [ThemeDB.fallback_font]
	sf.fallbacks = fb
	th.default_font = sf
	th.default_font_size = 26
	root.theme = th
	build_step = "theme"
	click_snd = AudioStreamPlayer.new()
	click_snd.stream = g._synth_click(1)
	click_snd.volume_db = -6.0
	add_child(click_snd)
	build_step = "sound"

	var vp: Vector2 = g._vp()

	# cinematic key art behind everything, with a slow camera drift
	art = TextureRect.new()
	art.texture = load(UI + "keyart.jpg")
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.size = vp
	art.pivot_offset = Vector2(vp.x * 0.68, vp.y * 0.55)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(art)
	var drift := create_tween().set_loops()
	drift.tween_property(art, "scale", Vector2(1.07, 1.07), 14.0).set_trans(Tween.TRANS_SINE)
	drift.tween_property(art, "scale", Vector2.ONE, 14.0).set_trans(Tween.TRANS_SINE)
	head_font = load(UI + "Anton-Regular.ttf")
	var hfb: Array[Font] = [sf]
	head_font.fallbacks = hfb

	# dark gradient on the left so the menu reads cleanly
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(0.03, 0.01, 0.06, 0.86), Color(0.05, 0.02, 0.09, 0.45), Color(0.03, 0.01, 0.06, 0.0)])
	gr.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 0)
	gt.width = 256
	gt.height = 8
	var shade := TextureRect.new()
	shade.texture = gt
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.position = Vector2.ZERO
	shade.size = Vector2(vp.x * 0.62, vp.y)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(shade)
	_add_embers(vp)

	dbg = _lbl("menu: start", 20, ACC_SOFT)
	dbg.position = Vector2(30, vp.y - 50)
	dbg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dbg)
	safe_btn = _btn("PLAY", Vector2(260, 80), true, 32)
	safe_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	safe_btn.position = Vector2(vp.x * 0.5 - 130.0, vp.y - 130.0)
	safe_btn.pressed.connect(_safe_play)
	root.add_child(safe_btn)
	bar_t = ColorRect.new()
	bar_t.color = Color.BLACK
	bar_t.size = Vector2(vp.x, 0)
	bar_t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_t)
	bar_b = ColorRect.new()
	bar_b.color = Color.BLACK
	bar_b.size = Vector2(vp.x, 0)
	bar_b.position = Vector2(0, vp.y)
	bar_b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(bar_b)

	title = TextureRect.new()
	title.texture = load(UI + "logo.png")
	title.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	title.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tsz := title.texture.get_size()
	title.size = Vector2(600, 600.0 * tsz.y / tsz.x)
	title.position = Vector2(84, 96)
	title.modulate.a = 0.0
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(title)
	var breathe := create_tween().set_loops()
	breathe.tween_property(title, "self_modulate", Color(1.12, 1.04, 0.95, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	breathe.tween_property(title, "self_modulate", Color(1, 1, 1, 1), 2.2).set_trans(Tween.TRANS_SINE)
	title_line = ColorRect.new()
	title_line.color = ACC
	title_line.position = Vector2(98, title.position.y + title.size.y + 14.0)
	title_line.size = Vector2(0, 4)
	title_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(title_line)
	ver_lbl = _lbl("ASHFALL   |   BUILD 1.0", 18, Color(1, 1, 1, 0.38))
	ver_lbl.position = Vector2(98, vp.y - 108)
	ver_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(ver_lbl)
	tagline = _lbl(_t("tag"), 26, ACC_SOFT)
	tagline.position = Vector2(98, title.position.y + title.size.y + 14.0 + 14.0)
	tagline.modulate.a = 0.0
	tagline.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(tagline)

	_dbg("card")
	_build_card(vp)
	_dbg("main")
	_build_main(vp)
	_dbg("char")
	_build_char(vp)
	_dbg("settings")
	_build_settings(vp)
	_dbg("multi")
	_build_multi(vp)
	_dbg("fade")

	fade = ColorRect.new()
	fade.color = Color.BLACK
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(fade)
	refresh_profile()
	_dbg("done")
	build_ok = true
	dbg.visible = false
	safe_btn.visible = false
	_intro()


func _build_card(vp: Vector2) -> void:
	card = _panel(Rect2(vp.x - 520, 90, 450, 150), 0.8)
	card.modulate.a = 0.0
	root.add_child(card)
	var av := Panel.new()
	av.position = Vector2(22, 25)
	av.size = Vector2(100, 100)
	av.add_theme_stylebox_override("panel", _sb(ACC, Color(1, 0.85, 0.65, 0.85), 50, 3))
	card.add_child(av)
	card_av = _lbl("P", 56, Color.WHITE, 1)
	card_av.size = Vector2(100, 100)
	card_av.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	av.add_child(card_av)
	card_name = _lbl("", 36, Color.WHITE)
	card_name.position = Vector2(145, 22)
	card_name.size = Vector2(290, 50)
	card_name.clip_text = true
	card.add_child(card_name)
	var pl := _lbl(_t("phone"), 18, Color(1, 1, 1, 0.55))
	pl.position = Vector2(145, 78)
	card.add_child(pl)
	card_num = _lbl("", 34, AMBER)
	card_num.position = Vector2(145, 98)
	card.add_child(card_num)


# flat list entry: big type, a warm bar slides under the touched item
func _item(text: String, y: float, fs: int, h: float, primary: bool = false) -> Button:
	var b := _btn(text, Vector2(540, h), false, fs)
	b.get_child(0).free()
	b.position = Vector2(90, y)
	b.add_theme_font_override("font", head_font)
	var gg := Gradient.new()
	gg.colors = PackedColorArray([Color(1.0, 0.45, 0.12, 0.95), Color(0.93, 0.22, 0.30, 0.55), Color(0.9, 0.2, 0.35, 0.0)])
	gg.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var tex := GradientTexture2D.new()
	tex.gradient = gg
	tex.fill_to = Vector2(1, 0)
	tex.width = 256
	tex.height = 8
	var hi := StyleBoxTexture.new()
	hi.texture = tex
	hi.content_margin_left = 30
	hi.content_margin_right = 30
	var clear := StyleBoxEmpty.new()
	clear.content_margin_left = 30
	clear.content_margin_right = 30
	b.add_theme_stylebox_override("normal", hi if primary else clear)
	b.add_theme_stylebox_override("hover", hi)
	b.add_theme_stylebox_override("pressed", hi)
	b.add_theme_color_override("font_color", Color.WHITE if primary else Color(1, 0.93, 0.87, 0.88))
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.6))
	b.add_theme_constant_override("shadow_offset_y", 3)
	return b


func _build_main(vp: Vector2) -> void:
	var s := _screen("main")
	var y := vp.y * 0.47
	b_play = _item(_t("play"), y, 64, 104, true)
	b_play.pressed.connect(_on_play)
	s.add_child(b_play)
	var rows := [["multi", "multi"], ["char", "char"], ["set", "set"]]
	for i in rows.size():
		var b := _item(_t(rows[i][0]), y + 118 + 84 * i, 46, 80)
		b.pressed.connect(show_screen.bind(rows[i][1]))
		s.add_child(b)
	b_leave = _item(_t("leave"), y + 372, 34, 62)
	b_leave.pressed.connect(_on_leave)
	s.add_child(b_leave)


func _field_style(l: LineEdit) -> void:
	l.add_theme_stylebox_override("normal", _sb(Color(1, 1, 1, 0.08), Color(1, 1, 1, 0.26), 14, 2))
	l.add_theme_stylebox_override("focus", _sb(Color(1, 1, 1, 0.14), ACC, 14, 2))
	l.add_theme_color_override("caret_color", ACC_SOFT)


func _build_char(vp: Vector2) -> void:
	var s := _screen("char")
	var px := vp.x - 620.0
	var p := _panel(Rect2(px, 100, 560, 560))
	s.add_child(p)
	var l1 := _lbl(_t("name"), 20, Color(1, 1, 1, 0.55))
	l1.position = Vector2(px + 30, 124)
	s.add_child(l1)
	name_edit = LineEdit.new()
	name_edit.position = Vector2(px + 30, 156)
	name_edit.size = Vector2(500, 70)
	name_edit.max_length = 16
	name_edit.placeholder_text = _t("hint")
	name_edit.add_theme_font_size_override("font_size", 34)
	_field_style(name_edit)
	name_edit.text_changed.connect(_on_name)
	name_edit.text_submitted.connect(_on_name_done)
	s.add_child(name_edit)
	var l2 := _lbl(_t("skin"), 20, Color(1, 1, 1, 0.55))
	l2.position = Vector2(px + 30, 256)
	s.add_child(l2)
	var bl := _btn("<", Vector2(90, 80), false, 40)
	bl.alignment = HORIZONTAL_ALIGNMENT_CENTER
	bl.position = Vector2(px + 30, 290)
	bl.pressed.connect(_on_skin.bind(-1))
	s.add_child(bl)
	skin_lbl = _lbl("1 / 1", 34, Color.WHITE, 1)
	skin_lbl.position = Vector2(px + 130, 310)
	skin_lbl.size = Vector2(300, 50)
	s.add_child(skin_lbl)
	var br := _btn(">", Vector2(90, 80), false, 40)
	br.alignment = HORIZONTAL_ALIGNMENT_CENTER
	br.position = Vector2(px + 440, 290)
	br.pressed.connect(_on_skin.bind(1))
	s.add_child(br)
	var l3 := _lbl(_t("num"), 20, Color(1, 1, 1, 0.55))
	l3.position = Vector2(px + 30, 400)
	s.add_child(l3)
	num_lbl = _lbl("", 48, AMBER)
	num_lbl.position = Vector2(px + 30, 428)
	s.add_child(num_lbl)
	var bn := _btn(_t("newnum"), Vector2(300, 64), false, 24)
	bn.position = Vector2(px + 30, 500)
	bn.pressed.connect(_on_newnum)
	s.add_child(bn)
	var bb := _btn(_t("back"), Vector2(240, 70), true, 28)
	bb.alignment = HORIZONTAL_ALIGNMENT_CENTER
	bb.position = Vector2(px + 290, 575)
	bb.pressed.connect(show_screen.bind("main"))
	s.add_child(bb)


func _seg_row(parent: VBoxContainer, id: String, label: String, opts: Array) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 72)
	row.add_theme_constant_override("separation", 14)
	var l := _lbl(label, 26, Color.WHITE)
	l.custom_minimum_size = Vector2(430, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var arr: Array = []
	for i in opts.size():
		var b := _btn(String(opts[i]), Vector2(170, 60), false, 22)
		b.alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(_on_seg.bind(id, i))
		row.add_child(b)
		arr.append(b)
	segs[id] = arr
	parent.add_child(row)


func _slider_row(parent: VBoxContainer, id: String, label: String, mn: float, mx: float) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size = Vector2(0, 72)
	row.add_theme_constant_override("separation", 14)
	var l := _lbl(label, 26, Color.WHITE)
	l.custom_minimum_size = Vector2(430, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(l)
	var sl := HSlider.new()
	sl.min_value = mn
	sl.max_value = mx
	sl.step = 0.05
	sl.custom_minimum_size = Vector2(520, 60)
	sl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	sl.add_theme_stylebox_override("slider", _track(Color(1, 1, 1, 0.14)))
	sl.add_theme_stylebox_override("grabber_area", _track(ACC))
	sl.add_theme_stylebox_override("grabber_area_highlight", _track(ACC_SOFT))
	sl.value_changed.connect(_on_slider.bind(id))
	row.add_child(sl)
	sliders[id] = sl
	parent.add_child(row)


func _build_settings(vp: Vector2) -> void:
	var s := _screen("set")
	var p := _panel(Rect2(60, 100, vp.x - 120, vp.y - 250), 0.82)
	s.add_child(p)
	var sc := ScrollContainer.new()
	sc.position = Vector2(100, 120)
	sc.size = Vector2(vp.x - 200, vp.y - 290)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.add_child(sc)
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(vp.x - 230, 0)
	vb.add_theme_constant_override("separation", 6)
	sc.add_child(vb)
	_seg_row(vb, "pop", _t("pop"), [_t("plow"), _t("pnorm"), _t("phigh")])
	_seg_row(vb, "quality", _t("qual"), [_t("low"), _t("med"), _t("high")])
	_seg_row(vb, "fpscap", _t("fps"), ["30", "60", "120"])
	_seg_row(vb, "shadows", _t("shadow"), [_t("off"), _t("on")])
	_seg_row(vb, "police", _t("police"), [_t("off"), _t("on")])
	_seg_row(vb, "pvp", _t("pvp"), [_t("off"), _t("on")])
	_seg_row(vb, "lan", _t("lan"), [_t("off"), _t("on")])
	_seg_row(vb, "showfps", _t("showfps"), [_t("off"), _t("on")])
	_slider_row(vb, "sens", _t("sens"), 0.4, 2.0)
	_slider_row(vb, "volume", _t("vol"), 0.0, 1.0)
	var bb := _btn(_t("back"), Vector2(260, 76), true, 28)
	bb.alignment = HORIZONTAL_ALIGNMENT_CENTER
	bb.position = Vector2(vp.x - 340, vp.y - 140)
	bb.pressed.connect(show_screen.bind("main"))
	s.add_child(bb)


func _build_multi(vp: Vector2) -> void:
	var s := _screen("multi")
	var lw := vp.x * 0.44
	s.add_child(_panel(Rect2(60, 100, lw, vp.y - 250)))
	var h1 := _lbl(_t("games"), 24, Color(1, 1, 1, 0.6))
	h1.position = Vector2(90, 118)
	s.add_child(h1)
	var sc := ScrollContainer.new()
	sc.position = Vector2(90, 160)
	sc.size = Vector2(lw - 60, vp.y - 340)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.add_child(sc)
	list_box = VBoxContainer.new()
	list_box.custom_minimum_size = Vector2(lw - 80, 0)
	list_box.add_theme_constant_override("separation", 12)
	sc.add_child(list_box)

	var rx := 60.0 + lw + 40.0
	var rw := vp.x - rx - 60.0
	s.add_child(_panel(Rect2(rx, 100, rw, vp.y - 250)))
	var h2 := _lbl(_t("ip"), 24, Color(1, 1, 1, 0.6))
	h2.position = Vector2(rx + 30, 118)
	s.add_child(h2)
	ip_edit = LineEdit.new()
	ip_edit.position = Vector2(rx + 30, 160)
	ip_edit.size = Vector2(rw - 60, 70)
	ip_edit.placeholder_text = "192.168.1.20"
	ip_edit.add_theme_font_size_override("font_size", 32)
	_field_style(ip_edit)
	ip_edit.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
	ip_edit.text_submitted.connect(_on_ip_submit)
	s.add_child(ip_edit)
	var bj := _btn(_t("join"), Vector2(rw - 60, 76), true, 30)
	bj.alignment = HORIZONTAL_ALIGNMENT_CENTER
	bj.position = Vector2(rx + 30, 246)
	bj.pressed.connect(_on_ip_join)
	s.add_child(bj)
	status_lbl = _lbl("", 26, ACC_SOFT)
	status_lbl.position = Vector2(rx + 30, 340)
	status_lbl.size = Vector2(rw - 60, 80)
	status_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.add_child(status_lbl)
	ip_lbl = _lbl("", 24, Color(1, 1, 1, 0.7))
	ip_lbl.position = Vector2(rx + 30, 440)
	s.add_child(ip_lbl)
	host_lbl = _lbl("", 22, AMBER)
	host_lbl.position = Vector2(rx + 30, 480)
	host_lbl.size = Vector2(rw - 60, 70)
	host_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.add_child(host_lbl)
	var tip := _lbl(_t("tip"), 20, Color(1, 1, 1, 0.45))
	tip.position = Vector2(rx + 30, 560)
	tip.size = Vector2(rw - 60, 60)
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s.add_child(tip)
	var bb := _btn(_t("back"), Vector2(260, 76), true, 28)
	bb.alignment = HORIZONTAL_ALIGNMENT_CENTER
	bb.position = Vector2(vp.x - 340, vp.y - 140)
	bb.pressed.connect(show_screen.bind("main"))
	s.add_child(bb)


# ---------------------------------------------------------------- flow

func _intro() -> void:
	var vp: Vector2 = g._vp()
	g.menu_cam = 1
	var tw := create_tween().set_parallel(true)
	tw.tween_property(bar_t, "size:y", 70.0, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(bar_b, "size:y", 70.0, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(bar_b, "position:y", vp.y - 70.0, 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(fade, "color:a", 0.0, 2.6).set_delay(0.3)
	await get_tree().create_timer(1.8).timeout
	title.pivot_offset = title.size * 0.5
	title.scale = Vector2(1.18, 1.18)
	var t2 := create_tween().set_parallel(true)
	t2.tween_property(title, "modulate:a", 1.0, 1.2)
	t2.tween_property(title, "scale", Vector2.ONE, 1.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t2.tween_property(tagline, "modulate:a", 1.0, 1.2).set_delay(0.6)
	t2.tween_property(title_line, "size:x", 340.0, 1.0).set_delay(0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	t2.tween_property(card, "modulate:a", 1.0, 0.9).set_delay(1.4)
	await get_tree().create_timer(1.8).timeout
	intro_done = true
	show_screen("main")
	g.net_autostart = true
	g.apply_gset()


func show_screen(n: String) -> void:
	cur = n
	for k in scr.keys():
		(scr[k] as Control).visible = (k == n)
	g.menu_cam = 2 if n == "char" else 1
	_show_art(n != "char")
	title.visible = n == "main"
	tagline.visible = n == "main"
	title_line.visible = n == "main"
	ver_lbl.visible = n == "main"
	card.visible = n == "main"
	if g.net != null:
		g.net.set_scanning(n == "multi")
	if n == "main":
		b_play.text = _t("resume") if resumed else _t("play")
		b_leave.visible = g.net_client
	elif n == "char":
		name_edit.text = String(g.prof["name"])
		_refresh_char()
	elif n == "set":
		_refresh_settings()
	elif n == "multi":
		last_sig = "x"
		g.net_autostart = true
		g.apply_gset()
		_refresh_multi()
	var s: Control = scr[n]
	var i := 0
	for ch in s.get_children():
		if ch is Control:
			var c := ch as Control
			var tx := c.position.x
			c.position.x = tx - 70.0
			c.modulate.a = 0.0
			var tw := create_tween().set_parallel(true)
			tw.tween_property(c, "position:x", tx, 0.35).set_delay(0.04 * float(i)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tw.tween_property(c, "modulate:a", 1.0, 0.3).set_delay(0.04 * float(i))
			i += 1


# the 3D world is not drawn while the key art covers it (saves battery on phones)
func _show_art(on: bool) -> void:
	art.visible = on
	get_viewport().disable_3d = on


func refresh_profile() -> void:
	var nm := String(g.prof["name"])
	card_name.text = nm
	card_av.text = nm.substr(0, 1).to_upper()
	card_num.text = g.fmt_num(String(g.prof["number"]))


func open_again() -> void:
	resumed = true
	root.visible = true
	g.menu_active = true
	fade.color.a = 0.0
	bar_t.size.y = 70.0
	bar_b.size.y = 70.0
	bar_b.position.y = g._vp().y - 70.0
	title.modulate.a = 1.0
	tagline.modulate.a = 1.0
	title_line.size.x = 340.0
	card.modulate.a = 1.0
	refresh_profile()
	show_screen("main")


func _on_play() -> void:
	if resumed:
		start_game()
		return
	start_game()


func start_game() -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.35)
	tw.tween_callback(_begin)
	tw.tween_property(fade, "color:a", 0.0, 0.9)


func _begin() -> void:
	if g.net != null:
		g.net.set_scanning(false)
	resumed = true
	root.visible = false
	_show_art(false)
	g.menu_active = false
	g.cam_ease = 1.6
	g.apply_gset()
	if int(g.gset["lan"]) == 1 and g.net != null and not g.net_client:
		g.net.pvp = int(g.gset["pvp"]) == 1
		g.net.start_host()


func _on_leave() -> void:
	if g.net != null:
		g.net.leave()
	b_leave.visible = false


func on_joined() -> void:
	status_lbl.text = _t("conn")
	await get_tree().create_timer(0.4).timeout
	start_game()


func on_lost(why: String) -> void:
	if status_lbl != null:
		status_lbl.text = why


# ---------------------------------------------------------------- character

func _refresh_char() -> void:
	var n: int = g.skin_paths().size()
	skin_lbl.text = "%d / %d" % [int(g.prof["skin"]) + 1, n]
	num_lbl.text = g.fmt_num(String(g.prof["number"]))


func _on_name(t: String) -> void:
	g.prof["name"] = t.strip_edges() if t.strip_edges() != "" else "Player"
	g.save_profile()
	refresh_profile()


func _on_name_done(_t_: String) -> void:
	name_edit.release_focus()


func _on_skin(d: int) -> void:
	g.cycle_skin(d)
	_refresh_char()


func _on_newnum() -> void:
	g.prof["number"] = g._gen_number()
	g.save_profile()
	_refresh_char()
	refresh_profile()


# ---------------------------------------------------------------- settings

func _val(id: String) -> int:
	match id:
		"shadows":
			return 1 if g.apps.shadows else 0
		"showfps":
			return 1 if g.apps.show_fps else 0
	return int(g.gset.get(id, 0))


func _refresh_settings() -> void:
	for id in segs.keys():
		var v := _val(String(id))
		var arr: Array = segs[id]
		for i in arr.size():
			var b := arr[i] as Button
			var on := i == v
			var bg := ACC_BG if on else BTN_BG
			var bd := ACC_EDGE if on else Color(1, 1, 1, 0.14)
			b.add_theme_stylebox_override("normal", _sb(bg, bd, 8, 1))
			b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.1), bd, 8, 1))
	(sliders["sens"] as HSlider).set_value_no_signal(float(g.gset["sens"]))
	(sliders["volume"] as HSlider).set_value_no_signal(float(g.apps.volume))


func _on_seg(id: String, i: int) -> void:
	match id:
		"shadows":
			g.apps.shadows = i == 1
			g.apps._apply_options()
			g.apps.dirty = true
		"showfps":
			g.apps.show_fps = i == 1
			g.apps.dirty = true
		_:
			g.gset[id] = i
	g.apply_gset()
	g.save_profile()
	_refresh_settings()


func _on_slider(v: float, id: String) -> void:
	if id == "volume":
		g.apps.volume = v
		g.apps._apply_options()
		g.apps.dirty = true
	else:
		g.gset[id] = v
		g.save_profile()


# ---------------------------------------------------------------- multiplayer

func _on_ip_submit(_t_: String) -> void:
	_on_ip_join()


func _on_ip_join() -> void:
	var ip := ip_edit.text.strip_edges()
	if ip == "":
		return
	ip_edit.release_focus()
	_join(ip)


func _join(ip: String) -> void:
	if g.net == null:
		return
	g.net.join(ip)
	status_lbl.text = _t("conn")


func _refresh_multi() -> void:
	if g.net == null:
		return
	ip_lbl.text = "%s: %s" % [_t("yourip"), g.net.ips_text()]
	host_lbl.text = _t("host") if g.net.is_host and g.net.active else _t("hostoff")
	var sig := ""
	for ip in g.net.found.keys():
		sig += "%s:%s:%s;" % [ip, g.net.found[ip]["name"], g.net.found[ip]["n"]]
	if sig == last_sig:
		return
	last_sig = sig
	for ch in list_box.get_children():
		ch.queue_free()
	if g.net.found.is_empty():
		var l := _lbl(_t("none"), 24, Color(1, 1, 1, 0.55))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(500, 90)
		list_box.add_child(l)
		return
	for ip in g.net.found.keys():
		var f: Dictionary = g.net.found[ip]
		var b := _btn("%s   (%d/%d)     %s" % [String(f["name"]), int(f["n"]), int(f["max"]), _t("join")], Vector2(480, 84), false, 28)
		b.pressed.connect(_join.bind(String(ip)))
		list_box.add_child(b)


func _process(_d: float) -> void:
	if not root.visible or g.net == null:
		return
	if cur == "multi":
		_refresh_multi()
		if g.net.connecting or g.net.status != "":
			status_lbl.text = g.net.status
	if cur == "main":
		b_leave.visible = g.net_client
