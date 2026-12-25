class_name HUD
extends Control
## Interfaz en partida igual a la web: emblema del elemento con anillo de
## estamina y vida abajo a la izquierda, habilidades con marco dorado abajo a
## la derecha, ronda arriba al centro, puntos arriba a la derecha y la mira.

const M := "res://assets/ui/menu/"
const H := "res://assets/ui/hud/"
const VH := 9.0  # 1vh con la base de 1600x900
const AIC_EL := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad", "magia"]
const AIC_K := {"q": 0, "f": 1, "r": 2, "e": 3, "s": 4}
const IMB_COST := {"rayo": ["espada", "lanza", "martillo", "dagas", "arco"], "fuego": ["espada", "lanza", "martillo", "dagas", "arco"], "aire": ["espada", "lanza", "martillo", "dagas", "arco"], "luz": ["espada", "lanza", "martillo", "arco"], "oscuridad": ["espada", "lanza", "martillo", "dagas", "arco"]}
const CD := {"q": 8.0, "e": 14.0}
const CDX := {"tierra": {"q": 10.5}, "luz": {"e": 20.0}}

var player: Player
var c2 = null
var c2f = null
var duel := false
var ult_on := true
var _el := Color("6fd3ff")

# Emblema y vida
var _status: Control
var _emb: Control
var _hp_n: Label
var _hp_m: Label
var _hp_box: Control
var _badge_ic: TextureRect
# Habilidades
var _abil: Control
var _slots := {}  # id -> {root, face, icon, cd, uf, cdt, ut, lbl, ready, oncd...}
# Arriba
var _wave: Label
var _sub: Label
var _sub_bg: Control
var _score_box: HBoxContainer
var _score: Label
var _orbs: Label
# Jefe
var _boss: Control
var _boss_n: Label
var _boss_k := 1.0
# Mensaje grande
var _ban: VBoxContainer
var _ban_t: Label
var _ban_s: Label
var _ban_time := 9.0
# Mira y destello rojo
var _cross: Control
var _vig: Control
var _vig_a := 0.0
var _fps: Label
var _aic: Texture2D


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_aic = load(M + "aic.webp")
	_build_top()
	_build_boss()
	_build_status()
	_build_abil()
	_build_banner()
	_cross = Control.new()
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cross.draw.connect(_draw_cross)
	add_child(_cross)
	_vig = Control.new()
	_vig.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vig.draw.connect(_draw_vig)
	add_child(_vig)


static func _font(bold := true) -> FontFile:
	return UIStyle.font("cinzel-latin-800-normal.woff2" if bold else "cinzel-latin-700-normal.woff2")


static func _inter() -> FontFile:
	return UIStyle.font("inter-latin-800-normal.woff2")


func _tex_rect(t: Texture2D, sz: Vector2) -> TextureRect:
	var r := TextureRect.new()
	r.texture = t
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.size = sz
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r


func _aic_tex(el: String, k: String) -> AtlasTexture:
	var a := AtlasTexture.new()
	a.atlas = _aic
	var i := maxi(0, AIC_EL.find(el))
	a.region = Rect2(int(AIC_K[k]) * 96, i * 96, 96, 96)
	return a


static func _hex(c: Vector2, r: float) -> PackedVector2Array:
	# polygon(50% 0,100% 25%,100% 75%,50% 100%,0 75%,0 25%)
	return PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, -r * 0.5), c + Vector2(r, r * 0.5), c + Vector2(0, r), c + Vector2(-r, r * 0.5), c + Vector2(-r, -r * 0.5)])


static func _oct(p: Vector2, s: Vector2, k: float) -> PackedVector2Array:
	return PackedVector2Array([p + Vector2(k, 0), p + Vector2(s.x - k, 0), p + Vector2(s.x, k), p + Vector2(s.x, s.y - k), p + Vector2(s.x - k, s.y), p + Vector2(k, s.y), p + Vector2(0, s.y - k), p + Vector2(0, k)])


## Pinta un poligono con un degradado lineal en angulo (como linear-gradient de CSS)
static func _grad_poly(ci: CanvasItem, pts: PackedVector2Array, stops: Array, deg: float) -> void:
	var a := deg_to_rad(deg)
	var d := Vector2(sin(a), -cos(a))
	var lo := INF
	var hi := -INF
	for p in pts:
		lo = minf(lo, p.dot(d))
		hi = maxf(hi, p.dot(d))
	var cols := PackedColorArray()
	for p in pts:
		var t := (p.dot(d) - lo) / maxf(0.001, hi - lo)
		cols.append(_grad_at(stops, t))
	# Se subdivide para que los cortes del degradado se noten
	var c := Vector2.ZERO
	for p in pts:
		c += p
	c /= pts.size()
	var ct := (c.dot(d) - lo) / maxf(0.001, hi - lo)
	for i in pts.size():
		var j := (i + 1) % pts.size()
		ci.draw_polygon(PackedVector2Array([c, pts[i], pts[j]]), PackedColorArray([_grad_at(stops, ct), cols[i], cols[j]]))


static func _grad_at(stops: Array, t: float) -> Color:
	if t <= float(stops[0][0]):
		return stops[0][1]
	for i in stops.size() - 1:
		var a: float = stops[i][0]
		var b: float = stops[i + 1][0]
		if t <= b:
			return (stops[i][1] as Color).lerp(stops[i + 1][1], (t - a) / maxf(0.001, b - a))
	return stops[-1][1]


# ------------------------------------------------------------------
# Arriba: ronda, marcador y puntos
# ------------------------------------------------------------------

func _build_top() -> void:
	_wave = UIStyle.label("", 24, Color.WHITE, _font())
	_wave.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var fv := FontVariation.new()
	fv.base_font = _font()
	fv.spacing_glyph = 8
	_wave.add_theme_font_override("font", fv)
	_wave.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_wave.add_theme_constant_override("shadow_offset_y", 2)
	_wave.add_theme_constant_override("shadow_outline_size", 10)
	add_child(_wave)
	_sub_bg = Control.new()
	_sub_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sub_bg.draw.connect(func():
		var w := _sub_bg.size.x
		var h := _sub_bg.size.y
		var pts := PackedVector2Array([Vector2(0, 0), Vector2(w * 0.25, 0), Vector2(w * 0.75, 0), Vector2(w, 0), Vector2(w, h), Vector2(w * 0.75, h), Vector2(w * 0.25, h), Vector2(0, h)])
		var c0 := Color(0, 0, 0, 0)
		var c1 := Color(0, 0, 0, 0.55)
		_sub_bg.draw_polygon(PackedVector2Array([pts[0], pts[1], pts[6], pts[7]]), PackedColorArray([c0, c1, c1, c0]))
		_sub_bg.draw_rect(Rect2(w * 0.25, 0, w * 0.5, h), c1)
		_sub_bg.draw_polygon(PackedVector2Array([pts[2], pts[3], pts[4], pts[5]]), PackedColorArray([c1, c0, c0, c1])))
	add_child(_sub_bg)
	_sub = UIStyle.label("", 12, Color(1, 1, 1, 0.85), _inter())
	var fs := FontVariation.new()
	fs.base_font = _inter()
	fs.spacing_glyph = 4
	_sub.add_theme_font_override("font", fs)
	_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sub.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_sub)
	_score_box = HBoxContainer.new()
	_score_box.add_theme_constant_override("separation", 8)
	_score_box.alignment = BoxContainer.ALIGNMENT_END
	add_child(_score_box)
	_orbs = UIStyle.label("", 18, Color("b48cff"), _inter())
	_orbs.visible = false
	_score_box.add_child(_orbs)
	var st := _tex_rect(load(H + "estrella.svg"), Vector2(20, 20))
	st.custom_minimum_size = Vector2(20, 20)
	st.modulate = Color("ffd36a")
	st.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_score_box.add_child(st)
	_score = UIStyle.label("0", 18, Color("ffd36a"), _inter())
	var fsc := FontVariation.new()
	fsc.base_font = _inter()
	fsc.spacing_glyph = 2
	_score.add_theme_font_override("font", fsc)
	_score.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_score.add_theme_constant_override("shadow_outline_size", 8)
	_score_box.add_child(_score)


func _build_boss() -> void:
	_boss = Control.new()
	_boss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss.visible = false
	add_child(_boss)
	_boss_n = UIStyle.label("", 14, Color("e9d9a8"), _font())
	var fv := FontVariation.new()
	fv.base_font = _font()
	fv.spacing_glyph = 4
	_boss_n.add_theme_font_override("font", fv)
	_boss_n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_n.size = Vector2(560, 20)
	_boss.add_child(_boss_n)
	var bar := Control.new()
	bar.position = Vector2(0, 26)
	bar.size = Vector2(560, 12)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.draw.connect(func():
		bar.draw_style_box(UIStyle.box(Color(0.04, 0.04, 0.07, 0.8), Color(1, 1, 1, 0.08), 1, 6), Rect2(Vector2.ZERO, bar.size))
		var w := (bar.size.x - 2) * clampf(_boss_k, 0, 1)
		if w > 1:
			var sb := StyleBoxFlat.new()
			sb.bg_color = Color("d04a4a")
			sb.set_corner_radius_all(5)
			bar.draw_style_box(sb, Rect2(1, 1, w, 10))
			bar.draw_polygon(PackedVector2Array([Vector2(1, 1), Vector2(1 + w, 1), Vector2(1 + w, 11), Vector2(1, 11)]), PackedColorArray([Color("8a1f2e"), Color("d04a4a"), Color("d04a4a"), Color("8a1f2e")])))
	_boss.add_child(bar)


# ------------------------------------------------------------------
# Abajo a la izquierda: emblema y vida
# ------------------------------------------------------------------

func _build_status() -> void:
	_status = Control.new()
	_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_status)
	var E := 8.6 * VH
	_emb = Control.new()
	_emb.size = Vector2(E, E)
	_emb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_emb.draw.connect(_draw_emb)
	_status.add_child(_emb)
	var bs := 5.6 * VH
	_badge_ic = _tex_rect(null, Vector2(3.1 * VH, 3.1 * VH))
	_badge_ic.position = Vector2(E, E) * 0.5 - _badge_ic.size * 0.5
	_emb.add_child(_badge_ic)
	_hp_box = Control.new()
	_hp_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hp_box.draw.connect(_draw_hp_box)
	_status.add_child(_hp_box)
	var cr := _tex_rect(load(H + "cruz.svg"), Vector2(1.9 * VH, 1.9 * VH))
	cr.modulate = Color("e8505a")
	cr.name = "Cruz"
	_hp_box.add_child(cr)
	_hp_n = UIStyle.label("0", int(3.3 * VH), Color("f4ecdc"), _font())
	var fv := FontVariation.new()
	fv.base_font = _font()
	fv.spacing_glyph = 1
	_hp_n.add_theme_font_override("font", fv)
	_hp_n.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	_hp_n.add_theme_constant_override("shadow_offset_y", 2)
	_hp_n.add_theme_constant_override("shadow_outline_size", 6)
	_hp_box.add_child(_hp_n)
	_hp_m = UIStyle.label("/0", int(1.6 * VH), Color(0.91, 0.86, 0.77, 0.55), _font(false))
	_hp_box.add_child(_hp_m)
	bs = bs


func _draw_emb() -> void:
	var E := _emb.size.x
	var c := Vector2(E, E) * 0.5
	var k := E / 100.0
	var st := 1.0
	var vg := 1.0
	if c2f != null:
		st = clampf(c2f.est, 0, 1)
		vg = clampf(c2f.g_hp / 100.0, 0, 1)
	elif player:
		st = clampf(player.stam / 100.0, 0, 1)
		vg = clampf(player.guard / 100.0, 0, 1)
	# Anillo de estamina (stArc)
	_emb.draw_arc(c, 46 * k, 0, TAU, 64, Color(0.04, 0.03, 0.02, 0.75), 5 * k, true)
	var arc_c := Color("ff8a4a") if st < 0.25 else Color("5fd4ff")
	if st > 0.001:
		_emb.draw_arc(c, 46 * k, -PI * 0.5, -PI * 0.5 + TAU * st, 64, Color(arc_c.r, arc_c.g, arc_c.b, 0.35), 6 * k, true)
		_emb.draw_arc(c, 46 * k, -PI * 0.5, -PI * 0.5 + TAU * st, 64, arc_c, 3.2 * k, true)
	if duel:
		_emb.draw_arc(c, 40.5 * k, 0, TAU, 64, Color(0.04, 0.03, 0.02, 0.7), 3 * k, true)
		if vg > 0.001:
			_emb.draw_arc(c, 40.5 * k, -PI * 0.5, -PI * 0.5 + TAU * vg, 64, Color("f2cf86"), 2.2 * k, true)
	# Marco hexagonal dorado (embF) y placa del elemento (elBadge)
	_grad_poly(_emb, _hex(c, 3.3 * VH), [[0.0, Color("c9a066")], [0.45, Color("6a4e2a")], [0.55, Color("3a2a16")], [1.0, Color("a88050")]], 160)
	var inner := _hex(c, 2.8 * VH)
	var top := _el.lerp(Color("0e1220"), 0.45)
	var cols := PackedColorArray()
	for p in inner:
		var t := clampf((p - (c + Vector2(0, -0.12 * 5.6 * VH))).length() / (2.8 * VH * 0.95), 0, 1)
		cols.append(top.lerp(Color("070910"), t))
	_emb.draw_polygon(inner, cols)


func _draw_hp_box() -> void:
	var s := _hp_box.size
	var k := 0.8 * VH
	var o := _oct(Vector2.ZERO, s, k)
	# Solo esquinas cortadas arriba izquierda y abajo derecha
	var pts := PackedVector2Array([Vector2(k, 0), Vector2(s.x, 0), Vector2(s.x, s.y - k), Vector2(s.x - k, s.y), Vector2(0, s.y), Vector2(0, k)])
	_hp_box.draw_polygon(pts, PackedColorArray([Color(0.1, 0.078, 0.055, 0.92), Color(0.1, 0.078, 0.055, 0.92), Color(0.04, 0.03, 0.024, 0.9), Color(0.04, 0.03, 0.024, 0.9), Color(0.04, 0.03, 0.024, 0.9), Color(0.1, 0.078, 0.055, 0.92)]))
	var ring := pts.duplicate()
	ring.append(pts[0])
	_hp_box.draw_polyline(ring, Color("8a6a3c"), 1.0)
	var inset := PackedVector2Array([Vector2(k + 2.5, 3.5), Vector2(s.x - 3.5, 3.5), Vector2(s.x - 3.5, s.y - k - 1.5), Vector2(s.x - k - 1.5, s.y - 3.5), Vector2(3.5, s.y - 3.5), Vector2(3.5, k + 2.5), Vector2(k + 2.5, 3.5)])
	_hp_box.draw_polyline(inset, Color(0.79, 0.63, 0.4, 0.35), 1.0)
	o = o


# ------------------------------------------------------------------
# Abajo a la derecha: habilidades
# ------------------------------------------------------------------

func _build_abil() -> void:
	_abil = Control.new()
	_abil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_abil)
	for id: String in ["sB", "sW", "sF", "sQ", "sE", "sD", "sS", "sR"]:
		var big := id == "sR"
		var sz := (7.0 if big else 5.4) * VH
		var root := Control.new()
		root.size = Vector2(sz, sz)
		root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_abil.add_child(root)
		var S := {"id": id, "root": root, "ready": false, "oncd": false, "cd": 0.0, "uf": 0.0, "ufc": _el, "blk": false, "par": false, "act": false, "gb": false}
		root.draw.connect(_draw_slot.bind(S))
		var ic := _tex_rect(null, Vector2(4.6 * VH, 4.6 * VH))
		if big:
			ic.size = Vector2(6.2 * VH, 6.2 * VH)
		ic.position = (root.size - ic.size) * 0.5
		root.add_child(ic)
		S["icon"] = ic
		var top := Control.new()
		top.size = root.size
		top.mouse_filter = Control.MOUSE_FILTER_IGNORE
		top.draw.connect(_draw_slot_top.bind(S))
		root.add_child(top)
		S["top"] = top
		var cdt := UIStyle.label("", int(2.0 * VH), Color.WHITE, _font())
		cdt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cdt.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cdt.size = root.size
		cdt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
		cdt.add_theme_constant_override("shadow_outline_size", 8)
		root.add_child(cdt)
		S["cdt"] = cdt
		if big:
			cdt.add_theme_font_size_override("font_size", int(2.5 * VH))
		var key: String = {"sB": "CLIC", "sW": "Q", "sF": "DER", "sQ": "E", "sE": "F", "sD": "C", "sS": "SHIFT", "sR": "R"}[id]
		var lb := Control.new()
		lb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var l := UIStyle.label(key, int(1.25 * VH), Color("f2e2c0"), _font())
		var fv := FontVariation.new()
		fv.base_font = _font()
		fv.spacing_glyph = 1
		l.add_theme_font_override("font", fv)
		lb.add_child(l)
		l.position = Vector2(0.55 * VH, 0.05 * VH)
		lb.draw.connect(func():
			var r := Rect2(Vector2.ZERO, lb.size)
			lb.draw_rect(r, Color("100c08"))
			lb.draw_rect(Rect2(0, 0, r.size.x, r.size.y * 0.5), Color(0.165, 0.125, 0.086, 0.6))
			lb.draw_rect(r, Color("8a6a3c"), false, 1.0))
		root.add_child(lb)
		S["lbl"] = lb
		S["lbl_t"] = l
		_slots[id] = S


func _draw_slot(S: Dictionary) -> void:
	var root: Control = S["root"]
	var s := root.size
	var big: bool = S["id"] == "sR"
	var ins := (0.65 if big else 0.5) * VH
	var fr := _oct(Vector2(-ins, -ins), s + Vector2(ins, ins) * 2.0, 8.0)
	if big:
		if S["ready"]:
			for g in 4:
				root.draw_colored_polygon(_oct(Vector2(-ins - 3 - g * 2, -ins - 3 - g * 2), s + Vector2(ins + 3 + g * 2, ins + 3 + g * 2) * 2.0, 10.0), Color(1, 0.78, 0.35, 0.12))
		_grad_poly(root, fr, [[0.0, Color("f2d394")], [0.35, Color("a8782e")], [0.6, Color("5a3e14")], [1.0, Color("e0b464")]], 160)
	else:
		root.draw_colored_polygon(_oct(Vector2(-ins, -ins + 4), s + Vector2(ins, ins) * 2.0, 8.0), Color(0, 0, 0, 0.35))
		_grad_poly(root, fr, [[0.0, Color("b8905a")], [0.35, Color("5a4024")], [0.6, Color("2a1e10")], [1.0, Color("8a6a3c")]], 160)
	var dot := Color("fff0c0") if big else Color("d8b47a")
	var dk := 5.0 if big else 4.0
	for p in [Vector2(-ins + dk, -ins + dk), Vector2(s.x + ins - dk, -ins + dk), Vector2(-ins + dk, s.y + ins - dk), Vector2(s.x + ins - dk, s.y + ins - dk)]:
		root.draw_circle(p, 2.5 if big else 2.0, dot)
	# Cara
	var face := Rect2(Vector2.ZERO, s)
	var top_c := Color("141a2a")
	var bot_c := Color("06080e")
	root.draw_polygon(PackedVector2Array([face.position, Vector2(s.x, 0), s, Vector2(0, s.y)]), PackedColorArray([top_c, top_c, bot_c, bot_c]))
	var glow := Color(0.47, 0.59, 0.82, 0.16)
	if S["ready"] or S["act"]:
		glow = Color(_el.r, _el.g, _el.b, 0.45 if big else 0.3)
	root.draw_circle(Vector2(s.x * 0.5, s.y * (0.45 if big else 0.3)), s.x * 0.5, Color(glow.r, glow.g, glow.b, glow.a * 0.5))
	root.draw_circle(Vector2(s.x * 0.5, s.y * (0.45 if big else 0.3)), s.x * 0.3, Color(glow.r, glow.g, glow.b, glow.a * 0.5))
	if S["par"]:
		root.draw_rect(face, Color(0.75, 0.9, 1, 0.45))
	# Relleno de abajo hacia arriba (uf)
	var uf: float = S["uf"]
	if uf > 0.001:
		var h := s.y * clampf(uf, 0, 1)
		var c: Color = S["ufc"]
		root.draw_polygon(PackedVector2Array([Vector2(0, s.y - h), Vector2(s.x, s.y - h), s, Vector2(0, s.y)]), PackedColorArray([Color(c.r, c.g, c.b, 0.15), Color(c.r, c.g, c.b, 0.15), Color(c.r, c.g, c.b, 0.55), Color(c.r, c.g, c.b, 0.55)]))


func _draw_slot_top(S: Dictionary) -> void:
	var top: Control = S["top"]
	var s := top.size
	var cdv: float = S["cd"]
	if cdv > 0.001:
		var h := s.y * clampf(cdv, 0, 1)
		top.draw_rect(Rect2(0, s.y - h, s.x, h), Color(0.016, 0.024, 0.047, 0.72))
	var face := Rect2(Vector2.ZERO, s)
	top.draw_rect(face, Color("0a0806"), false, 1.0)
	if S["ready"] or S["blk"] or S["act"]:
		top.draw_rect(face.grow(-1.5), _el, false, 2.0)
		for g in 3:
			top.draw_rect(face.grow(-3.0 - g * 2.0), Color(_el.r, _el.g, _el.b, 0.22 - g * 0.06), false, 2.0)
	else:
		top.draw_rect(face.grow(-1.5), Color(0.85, 0.7, 0.48, 0.35), false, 1.0)
	if S["id"] != "sR" and S["id"] != "sS":
		pass


func _draw_seps() -> void:
	pass


# ------------------------------------------------------------------
# Mensaje grande, mira y destello
# ------------------------------------------------------------------

## Barra para observar (spCtl de la web): velocidad x1 x2 x4 x8 y terminar ronda
var sim_speed := 1
var sim_skip := false
var _sp: HBoxContainer
var _sp_btns := []


func set_spect(on: bool) -> void:
	if _sp == null:
		_sp = HBoxContainer.new()
		_sp.add_theme_constant_override("separation", 6)
		var bg := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.05, 0.08, 0.72)
		sb.border_color = Color(1, 1, 1, 0.1)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(12)
		sb.set_content_margin_all(5)
		bg.add_theme_stylebox_override("panel", sb)
		bg.add_child(_sp)
		bg.name = "SpBar"
		add_child(bg)
		for v in [1, 2, 4, 8]:
			_sp_btns.append(_sp_btn("x%d" % v, 52, func(): _set_speed(v)))
		_sp_btns.append(_sp_btn("FINALIZAR RONDA", 170, func(): sim_skip = true))
		_set_speed(1)
	(get_node("SpBar") as Control).visible = on
	# Observando no hay barras propias del jugador (como la web)
	for n in [_status, _abil, _emb]:
		if n:
			n.visible = not on
	if not on:
		sim_speed = 1
		sim_skip = false


func _sp_btn(t: String, w: float, fn: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(w, 34)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	for st in ["normal", "hover", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.08) if t.begins_with("FIN") else Color(0, 0, 0, 0)
		sb.set_corner_radius_all(8)
		b.add_theme_stylebox_override(st, sb)
	b.pressed.connect(fn)
	_sp.add_child(b)
	return b


func _set_speed(v: int) -> void:
	sim_speed = v
	for i in 4:
		var b: Button = _sp_btns[i]
		var on: bool = [1, 2, 4, 8][i] == v
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("6fd3ff") if on else Color(0, 0, 0, 0)
		sb.set_corner_radius_all(8)
		for st in ["normal", "hover", "pressed"]:
			b.add_theme_stylebox_override(st, sb)
		b.add_theme_color_override("font_color", Color("0a0a12") if on else Color(1, 1, 1, 0.55))
		b.add_theme_color_override("font_hover_color", Color("0a0a12") if on else Color.WHITE)


func _build_banner() -> void:
	_ban = VBoxContainer.new()
	_ban.alignment = BoxContainer.ALIGNMENT_CENTER
	_ban.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ban.add_theme_constant_override("separation", 10)
	_ban_t = UIStyle.label("", 76, Color.WHITE, _font())
	_ban_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ban_t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_ban_t.add_theme_constant_override("shadow_offset_y", 6)
	_ban_t.add_theme_constant_override("shadow_outline_size", 24)
	_ban_s = UIStyle.label("", 23, Color(1, 1, 1, 0.88), _font())
	_ban_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var fv := FontVariation.new()
	fv.base_font = _font()
	fv.spacing_glyph = 7
	_ban_s.add_theme_font_override("font", fv)
	_ban_s.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7))
	_ban_s.add_theme_constant_override("shadow_outline_size", 16)
	_ban.add_child(_ban_t)
	_ban.add_child(_ban_s)
	_ban.modulate.a = 0.0
	add_child(_ban)


func _draw_cross() -> void:
	var w := Color(1, 1, 1, 0.85)
	_cross.draw_rect(Rect2(-1, -8, 2, 16), w)
	_cross.draw_rect(Rect2(-8, -1, 16, 2), w)
	_cross.draw_circle(Vector2.ZERO, 6.0, Color(_el.r, _el.g, _el.b, 0.25))
	_cross.draw_circle(Vector2.ZERO, 3.0, _el)


func _draw_vig() -> void:
	if _vig_a <= 0.01:
		return
	var s := _vig.size
	var c0 := Color(1, 0.08, 0.2, 0.7 * _vig_a)
	var c1 := Color(1, 0.08, 0.2, 0.0)
	var b := 200.0
	_vig.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(s.x, 0), Vector2(s.x, b), Vector2(0, b)]), PackedColorArray([c0, c0, c1, c1]))
	_vig.draw_polygon(PackedVector2Array([Vector2(0, s.y - b), Vector2(s.x, s.y - b), Vector2(s.x, s.y), Vector2(0, s.y)]), PackedColorArray([c1, c1, c0, c0]))
	_vig.draw_polygon(PackedVector2Array([Vector2(0, 0), Vector2(b, 0), Vector2(b, s.y), Vector2(0, s.y)]), PackedColorArray([c0, c1, c1, c0]))
	_vig.draw_polygon(PackedVector2Array([Vector2(s.x - b, 0), Vector2(s.x, 0), Vector2(s.x, s.y), Vector2(s.x - b, s.y)]), PackedColorArray([c1, c0, c0, c1]))


# ------------------------------------------------------------------
# API
# ------------------------------------------------------------------

func set_player(p: Player) -> void:
	player = p
	_el = Game.el_color(p.el)
	_badge_ic.texture = load(H + "ic_%s.svg" % p.el) if ResourceLoader.exists(H + "ic_%s.svg" % p.el) else null
	_badge_ic.modulate = _el
	for k in ["sQ", "sE", "sR", "sD", "sS"]:
		var key: String = {"sQ": "q", "sE": "f", "sR": "r", "sD": "e", "sS": "s"}[k]
		(_slots[k]["icon"] as TextureRect).texture = _aic_tex(p.el, key)
	var sb: TextureRect = _slots["sB"]["icon"]
	sb.texture = load(M + "wm_%s.webp" % p.weapon) if ResourceLoader.exists(M + "wm_%s.webp" % p.weapon) else null
	sb.size = Vector2(5.4 * VH, 5.4 * VH) * 0.58
	sb.position = (Vector2(5.4 * VH, 5.4 * VH) - sb.size) * 0.5
	var sw: TextureRect = _slots["sW"]["icon"]
	sw.texture = load(M + "wm_dagas.webp")
	sw.size = sb.size
	sw.position = sb.position
	var sf: TextureRect = _slots["sF"]["icon"]
	sf.texture = load(H + "ic_escudo.svg")
	sf.size = Vector2(2.7 * VH, 2.7 * VH)
	sf.position = (Vector2(5.4 * VH, 5.4 * VH) - sf.size) * 0.5
	duel = Game.sel_mode in ["duelo", "entreno"]
	ult_on = true
	var mm = get_parent()
	if mm and "duel_ult" in mm:
		ult_on = bool(mm.duel_ult)
	_cross.queue_redraw()


## Barra del cielo (skyBarOn de la web): iconos propios del angel
const SKY_IC := {
	"sB": '<path d="M5 19L19 5M14 5h5v5"/><path d="M4 14l6 6"/>',
	"sF": '<path d="M3 12h18"/><path d="M3 9h18M3 15h18" opacity=".5"/><circle cx="21" cy="12" r="1.5"/>',
	"sQ": '<path d="M4 20L18 6M18 6l-5 1M18 6l-1 5"/><path d="M8 20L20 8M2 16L14 4" opacity=".55"/>',
	"sE": '<path d="M12 2v20"/><path d="M7 4v16M17 4v16" opacity=".5"/><path d="M5 22h14"/>',
	"sD": '<path d="M12 4C7 6 4 9 3 14c3-1 6-1 9 2 3-3 6-3 9-2-1-5-4-8-9-10z"/>',
	"sS": '<path d="M5 6l6 6-6 6M13 6l6 6-6 6"/>',
	"sR": '<circle cx="12" cy="12" r="4"/><path d="M12 2v4M12 18v4M2 12h4M18 12h4M5 5l3 3M16 16l3 3M19 5l-3 3M8 16l-3 3"/>',
}
var sky = null


func set_sky(s) -> void:
	sky = s
	if s == null:
		if player:
			set_player(player)
		return
	for id in SKY_IC:
		var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 24 24" fill="none" stroke="#ffffff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">' + str(SKY_IC[id]) + '</svg>'
		var img := Image.new()
		img.load_svg_from_string(svg, 1.0)
		var ic: TextureRect = _slots[id]["icon"]
		ic.texture = ImageTexture.create_from_image(img)
		var big: bool = id == "sR"
		var sz := (7.0 if big else 5.4) * VH
		ic.size = Vector2(sz, sz) * (0.5 if big else 0.52)
		ic.position = (Vector2(sz, sz) - ic.size) * 0.5
		(_slots[id]["root"] as Control).visible = true
	(_slots["sW"]["root"] as Control).visible = false


func _sky_slots() -> void:
	var S = sky
	var el := Color("ffe080")
	var cd := func(id: String, v: float, m: float) -> void:
		var X: Dictionary = _slots[id]
		X["cd"] = clampf(v / m, 0, 1)
		X["oncd"] = v > 0.0
		(X["cdt"] as Label).text = str(ceili(v)) if v > 0.0 else ""
	cd.call("sQ", S.q_t, 5.0)
	cd.call("sE", S.e_t, 9.0)
	cd.call("sS", S.dg_t, 0.75)
	cd.call("sB", S.fire_t, 0.38)
	(_slots["sB"]["cdt"] as Label).text = ""
	var D: Dictionary = _slots["sD"]
	D["uf"] = clampf(1.0 - S.c_t / 12.0, 0, 1)
	D["ufc"] = el
	D["ready"] = S.c_t <= 0.0
	(D["root"] as Control).modulate.a = 1.0
	var F: Dictionary = _slots["sF"]
	F["uf"] = clampf(S.en / 100.0, 0, 1)
	F["ufc"] = Color(1, 0.94, 0.72)
	F["blk"] = S.beam
	var R: Dictionary = _slots["sR"]
	R["uf"] = clampf(S.ult / 100.0, 0, 1)
	R["ufc"] = el
	R["ready"] = S.ult >= 100.0
	(R["cdt"] as Label).text = "" if S.ult >= 100.0 else str(floori(S.ult))
	for id: String in _slots:
		var X: Dictionary = _slots[id]
		var ic: TextureRect = X["icon"]
		ic.modulate = Color(1, 1, 1, 0.3 if X["oncd"] else 1.0)
		(X["root"] as Control).queue_redraw()
		(X["top"] as Control).queue_redraw()


func set_boss(n: String, frac: float) -> void:
	_boss.visible = n != ""
	_boss_n.text = n
	_boss_k = frac
	(_boss.get_child(1) as Control).queue_redraw()


func set_wave(w: String, sc: String) -> void:
	_wave.text = w
	_sub.text = sc
	_sub.visible = sc != ""
	_sub_bg.visible = sc != ""


func set_score(n: int) -> void:
	_score.text = str(n)


func set_orbs(n: int) -> void:
	_orbs.visible = n >= 0
	_orbs.text = "◆ %d" % n


var _ban_dur := 2.2
func banner(t: String, sub: String, dur := 2.2) -> void:
	_ban_dur = dur
	_ban_t.text = t
	_ban_s.text = sub
	_ban_s.visible = sub != ""
	_ban_time = 0.0


func scare() -> void:
	_vig_a = 1.0


func _layout() -> void:
	var vs := get_viewport_rect().size
	if has_node("SpBar"):
		var spb: Control = get_node("SpBar")
		spb.reset_size()
		spb.position = Vector2((vs.x - spb.size.x) * 0.5, vs.y - spb.size.y - 22)
	# Arriba
	_wave.reset_size()
	_wave.size.x = 600
	_wave.position = Vector2((vs.x - 600) * 0.5, 16)
	_sub.reset_size()
	var sw := _sub.get_minimum_size().x + 68
	_sub.size = Vector2(sw, 26)
	_sub.position = Vector2((vs.x - sw) * 0.5, 16 + 32 + 6)
	_sub_bg.size = _sub.size
	_sub_bg.position = _sub.position
	_score_box.reset_size()
	_score_box.position = Vector2(vs.x - 26 - _score_box.size.x, 20)
	_boss.position = Vector2((vs.x - 560) * 0.5, 66 + (36 if _sub.visible else 0))
	# Emblema y vida
	var E := 8.6 * VH
	var gap := 1.1 * VH
	_hp_n.reset_size()
	_hp_m.reset_size()
	var cr: TextureRect = _hp_box.get_node("Cruz")
	var pl := 1.1 * VH
	var pr := 1.6 * VH
	var pt := 0.7 * VH
	var hh := _hp_n.size.y + pt * 2.0 - 8.0
	cr.position = Vector2(pl, (hh - cr.size.y) * 0.5)
	_hp_n.position = Vector2(pl + cr.size.x + 0.5 * VH, (hh - _hp_n.size.y) * 0.5)
	var base := _hp_n.position.y + _hp_n.get_theme_font("font").get_ascent(_hp_n.get_theme_font_size("font_size"))
	_hp_m.position = Vector2(_hp_n.position.x + _hp_n.size.x + 0.5 * VH, base - _hp_m.get_theme_font("font").get_ascent(_hp_m.get_theme_font_size("font_size")))
	_hp_box.size = Vector2(_hp_m.position.x + _hp_m.size.x + pr, hh)
	_emb.position = Vector2(0, 0)
	_hp_box.position = Vector2(E + gap, (E - hh) * 0.5)
	_status.position = Vector2(2.6 * VH, vs.y - 2.6 * VH - E)
	# Habilidades (de derecha a izquierda)
	var order := ["sB", "sW", "sF", "sQ", "sE", "sD", "sS", "sR"]
	var x := vs.x - 2.6 * VH
	var cy := vs.y - 4.2 * VH - 7.0 * VH * 0.5
	var g := 1.3 * VH
	for i in range(order.size() - 1, -1, -1):
		var S: Dictionary = _slots[order[i]]
		var r: Control = S["root"]
		if not r.visible:
			continue
		var big: bool = order[i] == "sR"
		var m: float = 0.3 * VH if big else 0.0
		x -= r.size.x + m
		r.position = Vector2(x, cy - r.size.y * 0.5)
		x -= m + g
		var lb: Control = S["lbl"]
		var lt: Label = S["lbl_t"]
		lt.reset_size()
		lb.size = Vector2(lt.size.x + 1.1 * VH, lt.size.y - 2.0)
		lb.position = Vector2((r.size.x - lb.size.x) * 0.5, r.size.y + 2.3 * VH - lb.size.y)
	_abil.queue_redraw()
	_cross.position = vs * 0.5
	_ban.size = Vector2(vs.x, 160)
	_ban.position = Vector2(0, vs.y * 0.3 - 40)


func _draw() -> void:
	# Rombos entre casillas
	var order := ["sB", "sW", "sF", "sQ", "sE", "sD", "sS"]
	for id: String in order:
		var r: Control = _slots[id]["root"]
		if not r.visible or id == "sS":
			continue
		var p := r.position + Vector2(r.size.x + 1.1 * VH - 0.275 * VH, r.size.y * 0.5)
		var d := 0.55 * VH * 0.71
		draw_polygon(PackedVector2Array([p + Vector2(0, -d), p + Vector2(d, 0), p + Vector2(0, d), p + Vector2(-d, 0)]), PackedColorArray([Color("e8c88a"), Color("a88050"), Color("6a4e2a"), Color("a88050")]))


func _process(dt: float) -> void:
	if int(Game.cfg.get("fp", 0)) == 1:
		if _fps == null:
			_fps = UIStyle.label("", 13, UIStyle.GOLD, UIStyle.head_font())
			_fps.position = Vector2(16, 12)
			add_child(_fps)
		_fps.visible = true
		_fps.text = "%d FPS" % Engine.get_frames_per_second()
	elif _fps:
		_fps.visible = false
	# Mensaje grande: aparece con zoom y se va (animacion ban de la web, 2.2 s)
	_ban_time += dt
	var bt := _ban_time / _ban_dur
	if bt < 0.14:
		var k := bt / 0.14
		_ban.modulate.a = k
		_ban.scale = Vector2.ONE * lerpf(1.4, 1.0, k)
	elif bt < 0.78:
		_ban.modulate.a = 1.0
		_ban.scale = Vector2.ONE
	else:
		_ban.modulate.a = clampf(1.0 - (bt - 0.78) / 0.22, 0, 1)
	_ban.pivot_offset = _ban.size * 0.5
	if _vig_a > 0.0:
		_vig_a = maxf(0.0, _vig_a - dt * 1.8)
		_vig.queue_redraw()
	_layout()
	queue_redraw()
	if c2f != null and is_instance_valid(c2f):
		_c2_slots()
		_emb.queue_redraw()
		_hp_n.text = str(maxi(0, ceili(c2f.hp)))
		_hp_m.text = "/%d" % int(c2f.hp_max)
		var low2: bool = c2f.hp < c2f.hp_max * 0.3 and not c2f.dead
		var pulse2 := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0105)
		_hp_n.add_theme_color_override("font_color", Color("ff5a5a").lerp(Color("f4ecdc"), pulse2 * 0.4) if low2 else Color("f4ecdc"))
		_hp_box.queue_redraw()
		return
	if player == null:
		return
	_update_slots()
	_emb.queue_redraw()
	var hp := maxi(0, ceili(player.hp))
	_hp_n.text = str(hp)
	_hp_m.text = "/%d" % ceili(player.max_hp)
	var low := player.hp < player.max_hp * 0.3 and not player.dead
	var pulse := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.0105)
	_hp_n.add_theme_color_override("font_color", Color("ff5a5a").lerp(Color("f4ecdc"), pulse * 0.4) if low else Color("f4ecdc"))
	_hp_box.queue_redraw()


## combate nuevo: Q, E, F con energía, C por golpes, R por impactos
func set_c2(f, combate) -> void:
	c2 = combate
	c2f = f
	if f == null:
		if player:
			set_player(player)
		return
	_el = Game.el_color(f.el)
	_badge_ic.texture = load(H + "ic_%s.svg" % f.el) if ResourceLoader.exists(H + "ic_%s.svg" % f.el) else null
	_badge_ic.modulate = _el
	for k in ["sW", "sQ", "sE", "sR", "sS"]:
		var key: String = {"sW": "q", "sQ": "e", "sE": "f", "sR": "r", "sS": "s"}[k]
		(_slots[k]["icon"] as TextureRect).texture = _aic_tex(f.el, key)
	for k in ["sB", "sD"]:
		var ic: TextureRect = _slots[k]["icon"]
		ic.texture = load(M + "wm_espada.webp") if ResourceLoader.exists(M + "wm_espada.webp") else null
		ic.size = Vector2(5.4 * VH, 5.4 * VH) * 0.58
		ic.position = (Vector2(5.4 * VH, 5.4 * VH) - ic.size) * 0.5
	var sf: TextureRect = _slots["sF"]["icon"]
	sf.texture = load(H + "ic_escudo.svg")
	sf.size = Vector2(2.7 * VH, 2.7 * VH)
	sf.position = (Vector2(5.4 * VH, 5.4 * VH) - sf.size) * 0.5
	duel = true
	ult_on = true
	_cross.queue_redraw()


func _c2_slots() -> void:
	var p = c2f
	var B: Dictionary = _slots["sB"]
	B["ready"] = p.charge > 0.0
	B["cd"] = 0.0
	(_slots["sW"]["root"] as Control).visible = true
	(_slots["sW"]["cdt"] as Label).text = ""
	for pair in [["sW", "Q"], ["sQ", "E"], ["sE", "F"]]:
		var S: Dictionary = _slots[pair[0]]
		var k: String = pair[1]
		var cdv: float = float(p.cds.get(k, 0.0))
		var sin_en: bool = p.en < c2.habs.costo(p, k)
		S["cd"] = clampf(cdv / C2Habs.CD_CORTO, 0, 1)
		S["oncd"] = cdv > 0.0 or sin_en
		(S["cdt"] as Label).text = ""
		S["uf"] = 0.0
		S["ufc"] = _el
	var R: Dictionary = _slots["sR"]
	(R["root"] as Control).visible = true
	R["uf"] = clampf(p.ult_c / 100.0, 0, 1)
	R["ufc"] = _el
	R["ready"] = p.ult_c >= 100.0
	(R["cdt"] as Label).text = "" if p.ult_c >= 100.0 else str(floori(p.ult_c))
	var D: Dictionary = _slots["sD"]
	(D["root"] as Control).visible = true
	var act: bool = p.charge > 0.0
	D["uf"] = (p.charge / 10.0) if act else (float(p.c_hits) / Combate2.C_GOLPES if p.cds["C"] > 0.0 else 0.0)
	D["ufc"] = _el
	D["ready"] = act or p.cds["C"] <= 0.0
	(D["root"] as Control).modulate.a = 0.45 if (not act and p.cds["C"] > 0.0) else 1.0
	var F: Dictionary = _slots["sF"]
	var gb: bool = p.st == "broken"
	F["uf"] = 0.0 if gb else clampf(p.g_hp / 100.0, 0, 1)
	F["ufc"] = Color(1, 0.35, 0.24) if gb else Color(0.75, 0.9, 1)
	F["blk"] = p.guard
	F["par"] = false
	var Sh: Dictionary = _slots["sS"]
	var cst: float = Combate2.DASH[p.el]["c"]
	Sh["cd"] = clampf(1.0 - p.est / cst, 0, 1)
	for id: String in _slots:
		var S: Dictionary = _slots[id]
		var ic: TextureRect = S["icon"]
		if id == "sR":
			ic.modulate.a = 1.0 if S["ready"] else 0.3
		elif id in ["sW", "sQ", "sE"]:
			ic.modulate.a = 0.25 if S["oncd"] else 1.0
		elif id == "sF":
			ic.modulate = Color.WHITE
		(S["root"] as Control).queue_redraw()
		(S["top"] as Control).queue_redraw()


func _cd_of(el: String, k: String) -> float:
	if CDX.has(el) and CDX[el].has(k):
		return CDX[el][k]
	return CD[k]


func _update_slots() -> void:
	if sky != null:
		_sky_slots()
		return
	var p := player
	var el := p.el
	# Clic: arma (cuchillos de las dagas aparte)
	var B: Dictionary = _slots["sB"]
	B["ready"] = p.imbue_t > 0.0
	B["cd"] = 0.0
	(_slots["sW"]["root"] as Control).visible = p.weapon == "dagas"
	if p.weapon == "dagas":
		var W: Dictionary = _slots["sW"]
		(W["cdt"] as Label).text = str(p.knives)
	# E y F
	for pair in [["sQ", "q", 0], ["sE", "e", 1]]:
		var S: Dictionary = _slots[pair[0]]
		var cdv: float = float(p.cds.get(pair[1], 0.0))
		var mx := _cd_of(el, pair[1])
		S["cd"] = clampf(cdv / mx, 0, 1)
		S["oncd"] = cdv > 0.0
		(S["cdt"] as Label).text = str(ceili(cdv)) if cdv > 0.0 else ""
		S["uf"] = 0.0
		S["ufc"] = _el
	# R: definitiva
	var R: Dictionary = _slots["sR"]
	(R["root"] as Control).visible = not (Game.sel_mode in ["duelo", "entreno"] and not ult_on)
	R["uf"] = clampf(p.ult / 100.0, 0, 1)
	R["ufc"] = _el
	R["ready"] = p.ult >= 100.0
	(R["cdt"] as Label).text = "" if p.ult >= 100.0 else str(floori(p.ult))
	# C: carga del arma
	var D: Dictionary = _slots["sD"]
	var has_c: bool = IMB_COST.has(el) and p.weapon in IMB_COST[el]
	(D["root"] as Control).visible = has_c
	var act := p.imbue_t > 0.0
	D["uf"] = (p.imbue_t / 6.0) if act else ((1.0 - p.imb_cd / 12.0) if p.imb_cd > 0.0 else 0.0)
	D["ufc"] = _el
	D["ready"] = act or p.imb_cd <= 0.0
	(D["root"] as Control).modulate.a = 0.45 if (not act and p.imb_cd > 0.0) else 1.0
	# Derecho: guardia
	var F: Dictionary = _slots["sF"]
	var gb := p.guard_broken_t > 0.0
	F["uf"] = 0.0 if gb else clampf(p.guard / 100.0, 0, 1)
	F["ufc"] = Color(1, 0.35, 0.24) if gb else Color(0.75, 0.9, 1)
	F["blk"] = p.blocking
	F["par"] = false
	# Shift: dash
	var Sh: Dictionary = _slots["sS"]
	Sh["cd"] = clampf(p.dash_cd / maxf(0.01, p.dash_max), 0, 1)
	for id: String in _slots:
		var S: Dictionary = _slots[id]
		var ic: TextureRect = S["icon"]
		if id == "sR":
			ic.modulate.a = 1.0 if S["ready"] else 0.3
		elif id == "sQ" or id == "sE":
			ic.modulate.a = 0.25 if S["oncd"] else 1.0
		elif id == "sF":
			ic.modulate = Color.WHITE
		(S["root"] as Control).queue_redraw()
		(S["top"] as Control).queue_redraw()
