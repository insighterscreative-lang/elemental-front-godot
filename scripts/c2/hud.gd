class_name C2Hud
extends CanvasLayer

var C
var _ev: Label
var _ev_t := 0.0
var _hp: Label
var _gd: ColorRect
var _enb: ColorRect
var _est: ColorRect
var _forc: Control
var _forc_yo: ColorRect
var _bars := {}
var _font: Font
var _ov: ColorRect
var _ov_t := 0.0
var _slots := {}
var _root: Control


func _box(parent: Node, pos: Vector2, size: Vector2, c: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = pos
	r.size = size
	r.color = c
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r


func _lab(parent: Node, txt: String, sz: int, c: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", c)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_constant_override("outline_size", 6)
	if _font:
		l.add_theme_font_override("font", _font)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l


func setup(c) -> void:
	C = c
	if ResourceLoader.exists("res://assets/fonts/Inter-ExtraBold.ttf"):
		_font = load("res://assets/fonts/Inter-ExtraBold.ttf")
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_ov = _box(root, Vector2.ZERO, Vector2(4000, 3000), Color(1, 1, 1, 0))
	if C.game != null and C.game.get("hud") != null:
		C.game.hud.visible = true
		C.game.hud.set_c2(C.P, C)
	else:
		var bot := Control.new()
		root.add_child(bot)
		_anclar(bot, 0.5, 1.0, Vector2(-260, -140), Vector2(520, 70))
		_box(bot, Vector2(0, 0), Vector2(520, 70), Color(0.05, 0.06, 0.08, 0.72))
		var col: Color = C2Modelo.COL[C.P.el]
		_box(bot, Vector2(14, 13), Vector2(44, 44), col.darkened(0.35))
		_est = _box(bot, Vector2(14, 59), Vector2(44, 4), col)
		_hp = _lab(bot, "450", 30, Color.WHITE)
		_hp.position = Vector2(70, 6)
		var nm := _lab(bot, "CABALLERO DE " + Combate2.NOM[C.P.el], 13, Color(0.8, 0.85, 0.9))
		nm.position = Vector2(176, 10)
		_box(bot, Vector2(176, 34), Vector2(330, 7), Color(0, 0, 0, 0.6))
		_gd = _box(bot, Vector2(176, 34), Vector2(330, 7), Color(0.85, 0.9, 0.95))
		_box(bot, Vector2(176, 48), Vector2(330, 7), Color(0, 0, 0, 0.6))
		_enb = _box(bot, Vector2(176, 48), Vector2(330, 7), Color("9ff3df"))
		for i in 5:
			var k: String = ["Q", "E", "F", "C", "R"][i]
			var sl := Control.new()
			bot.add_child(sl)
			sl.position = Vector2(14 + i * 52, 78)
			_box(sl, Vector2(0, 0), Vector2(46, 46), Color(0.05, 0.06, 0.08, 0.8))
			var cd := _box(sl, Vector2(0, 0), Vector2(46, 46), Color(0, 0, 0, 0.6))
			var kl := _lab(sl, k, 14, Color.WHITE)
			kl.position = Vector2(4, 2)
			var nm2 := _lab(sl, "", 9, Color(0.8, 0.85, 0.9))
			nm2.position = Vector2(2, 28)
			nm2.size = Vector2(44, 14)
			nm2.clip_text = true
			var id: String = C.P.kit.get(k, "")
			if k == "R" and id != "":
				nm2.text = C.ultis.nombre(C.P.el, id)
			elif k == "C":
				nm2.text = "MODO C"
			elif id != "":
				nm2.text = C.habs.nombre(C.P.el, id)
			_slots[k] = {"cd": cd, "n": sl}

	_ev = _lab(root, "", 44, Color.WHITE)
	_anclar(_ev, 0.5, 0.0, Vector2(-450, 110), Vector2(900, 60))
	_ev.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_forc = Control.new()
	root.add_child(_forc)
	_anclar(_forc, 0.5, 1.0, Vector2(-210, -150), Vector2(420, 40))
	_box(_forc, Vector2(0, 0), Vector2(420, 14), Color("5a1a1a"))
	_forc_yo = _box(_forc, Vector2(0, 0), Vector2(210, 14), Color("cffff4"))
	var pl := _lab(_forc, "PULSA ATAQUE", 13, Color("e8dcc0"))
	pl.position = Vector2(0, 18)
	pl.size = Vector2(420, 20)
	pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_forc.visible = false
	_root = root
	for e in C.EN:
		_barra(e)


func _barra(e) -> void:
	if true:
		var root: Control = _root
		var g := Control.new()
		root.add_child(g)
		_box(g, Vector2(-55, -22), Vector2(110, 8), Color(0, 0, 0, 0.6))
		var h := _box(g, Vector2(-55, -22), Vector2(110, 8), Color("4aa8ff") if e.eq == 0 else Color("e0423a"))
		_box(g, Vector2(-44, -10), Vector2(88, 5), Color(0, 0, 0, 0.6))
		var p := _box(g, Vector2(0, -10), Vector2(0, 5), Color("ffd24a"))
		var w := Polygon2D.new()
		w.polygon = PackedVector2Array([Vector2(-16, -60), Vector2(16, -60), Vector2(0, -36)])
		w.color = Color("ffb020")
		g.add_child(w)
		var s := _lab(g, "ATURDIDO", 15, Color("ffd24a"))
		s.position = Vector2(-50, -52)
		_bars[e] = {"g": g, "h": h, "p": p, "w": w, "s": s}


func _anclar(c: Control, ax: float, ay: float, off: Vector2, sz: Vector2) -> void:
	c.anchor_left = ax
	c.anchor_right = ax
	c.anchor_top = ay
	c.anchor_bottom = ay
	c.offset_left = off.x
	c.offset_top = off.y
	c.offset_right = off.x + sz.x
	c.offset_bottom = off.y + sz.y


func evento(txt: String, c: Color, dur := 0.9) -> void:
	if _ev == null:
		return
	_ev.text = txt
	_ev.add_theme_color_override("font_color", c)
	_ev.modulate.a = 1.0
	_ev_t = dur


func forc(on: bool, v: float) -> void:
	if _forc == null:
		return
	_forc.visible = on
	_forc_yo.size.x = 420.0 * (0.5 + v * 0.5)


func destello() -> void:
	_ov.color = Color(1, 1, 1, 0.9)
	_ov_t = 0.06


func blancura(t: float) -> void:
	_ov.color = Color(1, 0.98, 0.9, 0.85)
	_ov_t = t


func oscuro(t: float) -> void:
	_ov.color = Color(0, 0, 0, 0.8)
	_ov_t = t


func tick(dt: float) -> void:
	if C == null:
		return
	var P = C.P
	if _ov_t > 0.0:
		_ov_t -= dt
		if _ov_t <= 0.0:
			_ov.color.a = 0.0
	for k in _slots:
		if _hp == null:
			break
		var S: Dictionary = _slots[k]
		var tot: float = C2Habs.CD_CORTO
		if k == "C":
			tot = C.CCD
		elif k == "R":
			tot = C2Ultis.CD_R
		var cdr: ColorRect = S["cd"]
		var fr: float = clampf(P.cds[k] / tot, 0.0, 1.0)
		if k == "R":
			fr = 1.0 - P.ult_c / C.ULT_MAX
		elif k == "C":
			fr = 0.0 if P.cds["C"] <= 0.0 else 1.0 - float(P.c_hits) / C.C_GOLPES
		cdr.size.y = 46.0 * fr
		var sin_en: bool = k in ["Q", "E", "F"] and P.en < C.habs.costo(P, k)
		(S["n"] as Control).modulate = Color(0.6, 0.55, 0.8) if sin_en else Color.WHITE
	if _hp != null:
		_hp.text = str(maxi(0, ceili(P.hp)))
		_gd.size.x = 330.0 * P.g_hp / 100.0
		_enb.size.x = 330.0 * P.en / Combate2.EN_MAX
		_est.size.x = 44.0 * P.est
	if _ev_t > 0.0:
		_ev_t -= dt
		if _ev_t <= 0.0:
			_ev.modulate.a = 0.0
	var cam: Camera3D = C.cam
	for e in C.EN + C.AL:
		if not _bars.has(e) and not e.pasivo:
			_barra(e)
	for e in _bars.keys():
		if not is_instance_valid(e) or not (e in C.EN or e in C.AL):
			(_bars[e]["g"] as Control).queue_free()
			_bars.erase(e)
	_flechas_borde(cam)
	for e in _bars:
		var B: Dictionary = _bars[e]
		var g: Control = B["g"]
		var p3: Vector3 = e.position + Vector3(0, 2.25, 0)
		g.visible = not e.dead and not cam.is_position_behind(p3)
		if not g.visible:
			continue
		g.position = cam.unproject_position(p3)
		(B["h"] as ColorRect).size.x = 110.0 * e.hp / e.hp_max
		var pw: float = 44.0 * e.post / 100.0
		(B["p"] as ColorRect).position.x = -pw
		(B["p"] as ColorRect).size.x = pw * 2.0
		var av := _aviso(e)
		var wn: Polygon2D = B["w"]
		wn.visible = av != 0
		wn.color = Color("f2453a") if av == 2 else Color("ffb020")
		wn.position.y = sin(C.t_now * 10.0) * 4.0
		(B["s"] as Label).visible = e.st == "stun"


## 0 sin aviso, 1 va a atacarte, 2 golpe que no se puede bloquear
func _aviso(e) -> int:
	if e.dead or e.eq == C.P.eq:
		return 0
	if e.warn != null:
		return 2 if e.warn.get("red", false) else 1
	if e.atk == null:
		return 0
	var hs: Array = e.atk.get("hits", [])
	if hs.is_empty() or float(e.atk["t"]) >= float(hs[0]):
		return 0
	var tg = e.atk.get("tgt", null)
	if tg != null and tg != C.P:
		return 0
	if tg == null and C.hd(e.position, C.P.position) > 6.0:
		return 0
	return 2 if e.atk.get("red", false) else 1


var _borde := []


func _flechas_borde(cam: Camera3D) -> void:
	var vs := _root.get_viewport_rect().size
	var i := 0
	for e in C.EN:
		var av := _aviso(e)
		if av == 0:
			continue
		var p3: Vector3 = e.position + Vector3(0, 1.2, 0)
		var sp := cam.unproject_position(p3)
		var detras := cam.is_position_behind(p3)
		if not detras and sp.x > 30 and sp.x < vs.x - 30 and sp.y > 30 and sp.y < vs.y - 30:
			continue
		if i >= _borde.size():
			var f := Polygon2D.new()
			f.polygon = PackedVector2Array([Vector2(22, 0), Vector2(-12, -14), Vector2(-12, 14)])
			_root.add_child(f)
			_borde.append(f)
		var fl: Polygon2D = _borde[i]
		i += 1
		var c := vs * 0.5
		var d := sp - c
		if detras:
			d = -d
		if d.length() < 1.0:
			d = Vector2(0, 1)
		d = d.normalized()
		var k := minf((vs.x * 0.5 - 50.0) / maxf(absf(d.x), 0.001), (vs.y * 0.5 - 50.0) / maxf(absf(d.y), 0.001))
		fl.position = c + d * k
		fl.rotation = d.angle()
		fl.color = Color("f2453a") if av == 2 else Color("ffb020")
		fl.scale = Vector2.ONE * (1.0 + 0.15 * sin(C.t_now * 10.0))
		fl.visible = true
	for j in range(i, _borde.size()):
		(_borde[j] as Polygon2D).visible = false
