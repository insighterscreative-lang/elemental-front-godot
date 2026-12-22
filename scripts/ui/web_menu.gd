class_name WebMenu
extends Control
## Menu principal igual al de la web: video de fondo, logo, lista a la
## izquierda (Historia, Modos de juego, Personalizar, Configuracion, Salir),
## boton EN LINEA abajo a la derecha y paneles de cada modo con el
## personaje a la derecha.

signal play_pressed
signal customize_pressed
signal settings_pressed
signal online_pressed
signal element_changed(el: String)
signal map_changed(m: String)
signal overlay_closed

const VIDS := ["b1", "b2", "b3", "b4", "b5"]
const SEC := 16.0
const XF := 1.6
const PW := 600.0
const FAC_COL := {"bandidos": "c89a64", "enanos": "ffa040", "horda": "d9653b", "camelot": "6fa8ff", "elfos_sol": "ffe27a", "elfos_osc": "a070ff", "demonios": "ff4154"}
const FAC_ORD := ["bandidos", "enanos", "horda", "camelot", "elfos_sol", "elfos_osc", "demonios"]
const FAC_SHORT := {"bandidos": "BANDIDOS", "enanos": "LOS ENANOS", "horda": "LA HORDA", "camelot": "CAMELOT", "elfos_sol": "ELFOS SOLARES", "elfos_osc": "ELFOS OSCUROS", "demonios": "LA LEGIÓN"}
const FAC_RACE := {"bandidos": "HUMANOS", "enanos": "ENANOS", "horda": "ORCOS", "camelot": "HUMANOS", "elfos_sol": "ELFOS", "elfos_osc": "ELFOS", "demonios": "DEMONIOS"}
const FAC_DIF := {"bandidos": 1, "enanos": 2, "horda": 3, "camelot": 4, "elfos_sol": 5, "elfos_osc": 6, "demonios": 7}
const FAC_KEY := {"bandidos": "bandidos", "enanos": "enanos", "horda": "horda", "camelot": "camelot", "elfos_sol": "elfos_sol", "elfos_osc": "elfos_osc", "demonios": "demonios"}
const MODE_NAV := [["asedio", "Asedio"], ["jefes", "Jefes"], ["duelos", "Duelos"], ["oleadas", "Oleadas"], ["entreno", "Entrenamiento"], ["justa", "Justa de Caballeros"]]
const MAP_N := [["santuario", "SANTUARIO"], ["elfo", "BOSQUE ÉLFICO"], ["camelot", "CAMELOT"]]
const EL_N := {"rayo": "RAYO", "fuego": "FUEGO", "tierra": "TIERRA", "aire": "AIRE", "luz": "LUZ", "oscuridad": "OSCURIDAD"}
const WP_N := {"espada": "ESPADA", "lanza": "LANZA", "martillo": "MARTILLO", "dagas": "DAGAS", "arco": "ARCO"}
const M := "res://assets/ui/menu/"

var home: Control
var sel: Control
var _vids: Array[VideoStreamPlayer] = []
var _vi := -1
var _vt := 0.0
var _nav: VBoxContainer
var _modos := false
var _panel: VBoxContainer
var _scroll: ScrollContainer
var _start: Control
var _mode := ""
## En una sala como invitado: COMENZAR espera al anfitrion
var guest_wait := false
var _online_lbl: Label
var _step := ""
var _preview: SubViewportContainer
var _pv_model: CharacterModel
var _pv_key := ""
var _online: Control
var opts := {"rounds": 3, "ult": true, "size": 1, "who": -1, "view": 0, "riv_sel": [[null, null], [null, null], [null, null], [null, null]], "blue_sel": [[null, null], [null, null], [null, null], [null, null]],
	"tr_blk": false, "tr_atk": true, "tr_ab": true, "tr_cd": true, "tr_gd": false}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_home()
	_build_sel()
	_build_online()
	show_home()


func _process(dt: float) -> void:
	if not visible:
		return
	if home.visible:
		_vt += dt
		var k := int(floor(_vt / SEC)) % VIDS.size()
		if k != _vi:
			_show_vid(k)
		for v in _vids:
			var want := 1.0 if v.has_meta("on") and v.get_meta("on") else 0.0
			v.modulate.a = move_toward(v.modulate.a, want, dt / XF)
			if v.modulate.a <= 0.0 and v.is_playing():
				v.stop()
	if sel.visible:
		_pv_tick(dt)


# ------------------------------------------------------------------
# Portada: video, logo y lista
# ------------------------------------------------------------------

func _build_home() -> void:
	home = Control.new()
	home.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	home.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(home)
	var black := ColorRect.new()
	black.color = WUI.BG
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(black)
	for i in 2:
		var v := VideoStreamPlayer.new()
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.expand = true
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.modulate.a = 0.0
		v.volume_db = -80.0
		home.add_child(v)
		_vids.append(v)
	# Degradado izquierdo y viñeta (#mvid i)
	home.add_child(_hgrad([[0.0, Color(0.02, 0.024, 0.047, 0.88)], [0.3, Color(0.02, 0.024, 0.047, 0.55)], [0.6, Color(0.02, 0.024, 0.047, 0.0)]]))
	home.add_child(_vignette(0.55))
	var logo := TextureRect.new()
	logo.texture = load(M + "logo_side.webp")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	logo.position = Vector2(92, 38)
	logo.size = Vector2(370, 138)
	logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	home.add_child(logo)
	_nav = VBoxContainer.new()
	_nav.position = Vector2(64, 277)
	_nav.add_theme_constant_override("separation", 2)
	home.add_child(_nav)
	_fill_nav()


func _hgrad(stops: Array) -> TextureRect:
	var g := Gradient.new()
	var offs := PackedFloat32Array()
	var cols := PackedColorArray()
	for st in stops:
		offs.append(float(st[0]))
		cols.append(st[1])
	g.offsets = offs
	g.colors = cols
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_to = Vector2(1, 0)
	gt.width = 512
	gt.height = 4
	var tr := TextureRect.new()
	tr.texture = gt
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _vignette(a: float) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, Color(0, 0, 0, 0))
	g.set_color(1, Color(0, 0, 0, a))
	g.add_point(0.55, Color(0, 0, 0, 0))
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.05, 1.05)
	gt.width = 256
	gt.height = 256
	var tr := TextureRect.new()
	tr.texture = gt
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return tr


func _show_vid(k: int) -> void:
	_vi = k
	var a: VideoStreamPlayer = null
	var b: VideoStreamPlayer = _vids[0]
	for v in _vids:
		if v.has_meta("on") and v.get_meta("on"):
			a = v
	if a == _vids[0]:
		b = _vids[1]
	var st: VideoStream = load("res://assets/video/%s.ogv" % VIDS[k])
	b.stream = st
	b.play()
	b.set_meta("on", true)
	if a:
		a.set_meta("on", false)


func _nav_item(icon: String, text: String, cb: Callable, locked := false) -> Control:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(420, 62)
	b.shape.horiz = true
	b.shape.bw = 0.0
	b.shape.left_col = Color(1, 0.84, 0.55, 0.0)
	b.shape.right_col = Color(1, 0.84, 0.55, 0.0)
	var ic := TextureRect.new()
	ic.texture = load(M + icon)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.position = Vector2(20, 18)
	ic.size = Vector2(26, 26)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.modulate = WUI.ICO if not locked else Color(0.92, 0.89, 0.83, 0.32)
	b.add_child(ic)
	var l := WUI.lbl(text.to_upper(), 21, WUI.TXT if not locked else Color(0.92, 0.89, 0.83, 0.32), WUI.cinzel(false), 6)
	l.position = Vector2(68, 16)
	b.add_child(l)
	if locked:
		var lk := TextureRect.new()
		lk.texture = load(M + "lock.svg")
		lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		lk.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		lk.size = Vector2(16, 16)
		lk.modulate = Color(0.92, 0.89, 0.83, 0.32)
		lk.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(lk)
		l.resized.connect(func(): lk.position = Vector2(l.position.x + l.size.x + 6, 23))
		b.locked = true
		b.mouse_default_cursor_shape = Control.CURSOR_ARROW
		return b
	var lines := Control.new()
	lines.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lines.draw.connect(func():
		if not b.hover:
			return
		var w := lines.size.x
		for y in [0.0, lines.size.y - 1.0]:
			var pts := PackedVector2Array([Vector2(0, y), Vector2(w * 0.14, y), Vector2(w * 0.6, y), Vector2(w, y)])
			var cs := PackedColorArray([Color(0.88, 0.72, 0.41, 0.25), Color("f2cf86"), Color(0.88, 0.72, 0.41, 0.7), Color(0.88, 0.72, 0.41, 0.0)])
			lines.draw_polyline_colors(pts, cs, 1.0))
	b.add_child(lines)
	b.on_change = func(x: WUI.Btn):
		x.shape.left_col = Color(1, 0.84, 0.55, 0.12 if x.hover else 0.0)
		x.shape.right_col = Color(1, 0.84, 0.55, 0.0)
		ic.modulate = Color("f2d394") if x.hover else WUI.ICO
		l.add_theme_color_override("font_color", Color.WHITE if x.hover else WUI.TXT)
		lines.queue_redraw()
	b.pressed.connect(cb)
	return b


func _fill_nav() -> void:
	for c in _nav.get_children():
		c.queue_free()
	if _modos:
		for m in MODE_NAV:
			_nav.add_child(_nav_item("nav_%s.svg" % m[0], m[1], open_mode.bind(m[0])))
		_nav.add_child(_nav_item("nav_navVolver.svg", "Volver", func():
			_modos = false
			_fill_nav()))
		return
	_nav.add_child(_nav_item("nav_navHist.svg", "Historia", func(): pass, true))
	_nav.add_child(_nav_item("nav_navModos.svg", "Modos de juego", func():
		_modos = true
		_fill_nav()))
	_nav.add_child(_nav_item("nav_cust.svg", "Personalizar", open_mode.bind("cust")))
	_nav.add_child(_nav_item("nav_cfg.svg", "Configuración", open_mode.bind("cfg")))
	_nav.add_child(_nav_item("nav_exitBtn.svg", "Salir", func(): get_tree().quit()))


func _build_online() -> void:
	var b := WUI.Btn.new()
	b.size = Vector2(190, 54)
	b.anchor_left = 1.0
	b.anchor_right = 1.0
	b.anchor_top = 1.0
	b.anchor_bottom = 1.0
	b.offset_left = -218
	b.offset_right = -28
	b.offset_top = -82
	b.offset_bottom = -28
	b.shape.cut = 0.0
	b.shape.bw = 1.0
	var ic := TextureRect.new()
	ic.texture = load(M + "online.svg")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.position = Vector2(22, 15)
	ic.size = Vector2(24, 24)
	ic.modulate = WUI.ICO
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	var l := WUI.lbl("EN LÍNEA", 15, WUI.TXT, WUI.cinzel(false), 4)
	l.position = Vector2(60, 15)
	b.add_child(l)
	_online_lbl = l
	b.on_change = func(x: WUI.Btn):
		x.shape.top = Color(0.04, 0.043, 0.08, 0.78)
		x.shape.bottom = x.shape.top
		var bc := Color("f2cf86") if x.hover else Color(0.88, 0.72, 0.41, 0.45)
		x.shape.btop = bc
		x.shape.bbot = bc
		l.add_theme_color_override("font_color", Color.WHITE if x.hover else WUI.TXT)
	b.set_on(false)
	b.pressed.connect(func(): online_pressed.emit())
	_online = b
	add_child(b)


func show_home() -> void:
	visible = true
	home.visible = true
	sel.visible = false
	_online.visible = true
	_fill_nav()
	_vt = maxf(_vt, 0.0)


# ------------------------------------------------------------------
# Panel de seleccion de cada modo
# ------------------------------------------------------------------

func _build_sel() -> void:
	sel = Control.new()
	sel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sel)
	var black := ColorRect.new()
	black.color = Color(0, 0, 0)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sel.add_child(black)
	# Personaje a la derecha sobre fondo negro
	_preview = SubViewportContainer.new()
	_preview.stretch = true
	_preview.anchor_left = 0.42
	_preview.anchor_right = 1.0
	_preview.anchor_bottom = 1.0
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sel.add_child(_preview)
	_build_bgv()
	var vp := SubViewport.new()
	vp.own_world_3d = true
	vp.transparent_bg = false
	vp.msaa_3d = Viewport.MSAA_4X
	_preview.add_child(vp)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0, 0, 0)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.6, 0.75)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.glow_enabled = true
	env.glow_intensity = 0.8
	we.environment = env
	vp.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 35, 0)
	key.light_energy = 2.2
	vp.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20, 200, 0)
	rim.light_energy = 1.4
	rim.light_color = Color(0.7, 0.8, 1.0)
	vp.add_child(rim)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 1.0, 3.9)
	cam.fov = 34.0
	cam.current = true
	vp.add_child(cam)
	var root := Node3D.new()
	root.name = "PV"
	vp.add_child(root)
	sel.add_child(_hgrad([[0.0, Color(0.02, 0.024, 0.043, 0.96)], [0.3, Color(0.02, 0.024, 0.043, 0.9)], [0.43, Color(0.02, 0.024, 0.043, 0.55)], [0.6, Color(0.02, 0.024, 0.043, 0.0)]]))
	sel.add_child(_vignette(0.55))
	# Volver
	var back := WUI.Btn.new()
	back.position = Vector2(56, 26)
	back.size = Vector2(124, 40)
	back.shape.skew = 8.0
	back.shape.bw = 0.0
	var bi := TextureRect.new()
	bi.texture = load(M + "back.svg")
	bi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bi.position = Vector2(14, 11)
	bi.size = Vector2(18, 18)
	bi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(bi)
	var bl := WUI.lbl("VOLVER", 12, Color(1, 1, 1, 0.75), WUI.inter(true), 3)
	bl.position = Vector2(40, 11)
	back.add_child(bl)
	back.on_change = func(x: WUI.Btn):
		var c := Color(1, 1, 1, 0.12 if x.hover else 0.06)
		x.shape.top = c
		x.shape.bottom = c
		bl.add_theme_color_override("font_color", Color.WHITE if x.hover else Color(1, 1, 1, 0.75))
	back.set_on(false)
	back.pressed.connect(_back)
	sel.add_child(back)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(56, 88)
	_scroll.size = Vector2(PW + 12, 900 - 88 - 100)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sel.add_child(_scroll)
	_panel = VBoxContainer.new()
	_panel.custom_minimum_size = Vector2(PW, 0)
	_panel.add_theme_constant_override("separation", 14)
	_scroll.add_child(_panel)
	_start = Control.new()
	_start.position = Vector2(56, 900 - 96)
	_start.size = Vector2(PW, 70)
	sel.add_child(_start)
	sel.resized.connect(func():
		var h := sel.size.y
		_scroll.size.y = h - 88 - 100
		_start.position.y = h - 92)


var overlay := false


## Configuracion abierta desde la pausa
func open_cfg_overlay() -> void:
	overlay = true
	visible = true
	open_mode("cfg")
	_online.visible = false


func _back() -> void:
	if overlay:
		overlay = false
		visible = false
		Game.save_cfg()
		overlay_closed.emit()
		return
	if _picker:
		_close_picker()
		return
	if _mode == "cust" and _dk_ed >= 0:
		_dk_ed = -1
		_pick_pil = ""
		_build_panel()
		return
	if (_mode == "oleadas" or _mode == "jefes") and _step == "play":
		_step = "pick"
		_build_panel()
		return
	show_home()


func open_mode(m: String) -> void:
	_mode = m
	_step = "pick" if m in ["oleadas", "jefes"] else "play"
	home.visible = false
	sel.visible = true
	_online.visible = true
	if not m in ["cust", "cfg"]:
		Game.sel_mode = {"duelos": "duelo"}.get(m, m)
	if m in Game.SEL_MODES:
		var ch := Game.sel_load(m)
		if m == "cust":
			Game.sel_wp = "espada"
		if ch:
			element_changed.emit(Game.sel_el)
	Game.save_cfg()
	_build_panel()


func _el() -> Color:
	return Game.el_color(Game.sel_el)


func _build_panel() -> void:
	for c in _panel.get_children():
		c.queue_free()
	for c in _start.get_children():
		c.queue_free()
	_scroll.scroll_vertical = 0
	var el := _el()
	if _mode == "cust":
		_build_cust(el)
		_center_later()
		return
	if _mode == "cfg":
		_build_cfg(el)
		_center_later()
		return
	if _step == "pick":
		_panel.add_child(_ttl("OLEADAS" if _mode == "oleadas" else "JEFES", el))
		if _mode == "oleadas":
			_panel.add_child(_fac_grid())
		else:
			_panel.add_child(_boss_grid())
		_center_later()
		return
	var t := ""
	match _mode:
		"oleadas":
			t = FAC_SHORT.get(Game.sel_fac, "LA HORDA")
		"jefes":
			t = "GENERAL DEL NORTE"
		"duelos":
			t = "DUELOS POR EQUIPOS"
		"asedio":
			t = "PRIMERA GRAN GUERRA"
		"justa":
			t = "JUSTA DE CABALLEROS"
		"entreno":
			t = "ENTRENAMIENTO"
	_panel.add_child(_mode_title(t, el))
	if _mode == "duelos":
		_panel.add_child(WUI.seg(["JUGAR", "OBSERVAR"], int(opts["view"]), PW, el, func(i):
			opts["who"] = 10 if i == 1 else -1
			_opt("view", i)))
		_panel.add_child(WUI.seg(["3 RONDAS", "5 RONDAS", "10 RONDAS", "INFINITAS"], [3, 5, 10, 0].find(int(opts["rounds"])), PW, el, func(i): _opt("rounds", [3, 5, 10, 0][i])))
		_panel.add_child(WUI.seg(["CON DEFINITIVA", "SIN DEFINITIVA"], 0 if opts["ult"] else 1, PW, el, func(i): _opt("ult", i == 0)))
		_panel.add_child(WUI.seg(["1 VS 1", "2 VS 2", "3 VS 3", "4 VS 4"], int(opts["size"]) - 1, PW, el, func(i): _opt("size", i + 1)))
		# A quien le eliges el equipo: a ti, a cada rival, o a cada bot al observar
		var n := int(opts["size"])
		var spect := int(opts["view"]) == 1
		var who := int(opts["who"])
		if spect and not ((who >= 10 and who < 10 + n) or (who >= 0 and who < n)):
			who = 10
		elif not spect and who >= n:
			who = -1
		opts["who"] = who
		var labs := []
		var vals := []
		var nm := func(t: String, i: int) -> String: return t + (" %d" % (i + 1) if n > 1 else "")
		if spect:
			for i in n:
				labs.append(nm.call("AZUL", i))
				vals.append(10 + i)
			for i in n:
				labs.append(nm.call("ROJO", i))
				vals.append(i)
		else:
			labs.append("TÚ")
			vals.append(-1)
			for i in n:
				labs.append(nm.call("RIVAL", i))
				vals.append(i)
		_panel.add_child(WUI.seg(labs, vals.find(who), PW, el, func(i): _opt("who", vals[i])))
		if who >= 0:
			var R: Array = opts["blue_sel"][who - 10] if who >= 10 else opts["riv_sel"][who]
			_panel.add_child(_lbl("MAPA"))
			_panel.add_child(_map_row(el))
			_panel.add_child(_lbl("ELEMENTO"))
			_panel.add_child(_riv_el_row(R))
			_panel.add_child(_lbl("PODERES"))
			_panel.add_child(_riv_abil(R))
			var sp0 := Control.new()
			sp0.custom_minimum_size = Vector2(PW, 20)
			_panel.add_child(sp0)
			# El boton para empezar tambien al elegir a un rival o al observar
			_start.add_child(_start_btn(el))
			_center_later()
			return
	if _mode == "entreno":
		_panel.add_child(WUI.seg(["CON DEFINITIVA", "SIN DEFINITIVA"], 0 if opts["ult"] else 1, PW, el, func(i): _opt("ult", i == 0)))
		_panel.add_child(WUI.seg(["COMBATE LIBRE", "RIVAL NO ATACA"], 0 if opts["tr_atk"] else 1, PW, el, func(i): _opt("tr_atk", i == 0)))
		if opts["tr_atk"]:
			_panel.add_child(WUI.seg(["RIVAL ATACA", "PRÁCTICA DE BLOQUEO"], 1 if opts["tr_blk"] else 0, PW, el, func(i): _opt("tr_blk", i == 1)))
		_panel.add_child(WUI.seg(["CON HABILIDADES", "SIN HABILIDADES"], 0 if opts["tr_ab"] else 1, PW, el, func(i): _opt("tr_ab", i == 0)))
		_panel.add_child(WUI.seg(["CON RECARGA", "SIN RECARGA"], 0 if opts["tr_cd"] else 1, PW, el, func(i): _opt("tr_cd", i == 0)))
		_panel.add_child(WUI.seg(["GUARDIA NORMAL", "GUARDIA IRROMPIBLE"], 1 if opts["tr_gd"] else 0, PW, el, func(i): _opt("tr_gd", i == 1)))
		_panel.add_child(WUI.seg(["TÚ", "RIVAL"], int(opts["who"]), PW, el, func(i): _opt("who", i)))
	if _mode == "asedio":
		_panel.add_child(WUI.seg(["TROPAS BAJAS", "TROPAS MEDIAS", "TROPAS ALTAS", "TROPAS ÉPICAS"], int(Game.cfg.get("tr", 1)), PW, el, func(i): _cfg_opt("tr", i)))
		_panel.add_child(WUI.seg(["FÁCIL", "MEDIO", "DIFÍCIL"], int(Game.cfg.get("dif", 1)), PW, el, func(i): _cfg_opt("dif", i)))
	if _mode in ["duelos", "justa", "entreno"]:
		_panel.add_child(_lbl("MAPA"))
		_panel.add_child(_map_row(el))
	_panel.add_child(_lbl("ELEMENTO"))
	_panel.add_child(_el_row())
	if _mode in ["duelos", "entreno", "oleadas", "jefes"]:
		# por ahora solo espada (aun no hay animaciones del combate nuevo para otras armas)
		Game.sel_wp = "espada"
		_c2_kit(el)
	else:
		_panel.add_child(_lbl("ARMA"))
		_panel.add_child(_wp_row(el))
		_panel.add_child(_lbl("PODERES"))
		_panel.add_child(_deck_row(el))
		_panel.add_child(_abil_list(el))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(PW, 20)
	_panel.add_child(sp)
	_start.add_child(_start_btn(el))
	_center_later()


## habilidades del combate nuevo: una opción por tecla
func _c2_kit(el: Color) -> void:
	var e: String = Game.sel_el if Game.sel_el != "magia" else "aire"
	var H := C2Habs.new(null)
	var kit: Dictionary = H.kit_de(e)
	var prop := {"Q": "Q · ESPACIO", "E": "E · APERTURA", "F": "F · DEFENSA", "R": "R · DEFINITIVA"}
	for k in ["Q", "E", "F", "R"]:
		var ops: Array = C2Habs.TECLAS[e][k] if k != "R" else ["g:2:0", "g:2:1", "g:2:2", "g:2:3"]
		if ops.size() < 2:
			continue
		var nombres: Array = []
		for id in ops:
			nombres.append(H.nombre(e, id) if k != "R" else C2Habs.OPT[e][2][int(id.split(":")[2])].to_upper())
		_panel.add_child(_lbl(prop[k]))
		_panel.add_child(WUI.seg(nombres, maxi(0, ops.find(kit.get(k, ops[0]))), PW, el, func(i):
			var all: Dictionary = Game.cfg.get("c2_kits", {})
			var mine: Dictionary = all.get(e, {})
			mine[k] = ops[i]
			all[e] = mine
			Game.cfg["c2_kits"] = all
			Game.save_cfg()
			_build_panel()))


func _cfg_opt(k: String, v) -> void:
	if guest_wait:
		return
	Game.cfg[k] = v
	Game.save_cfg()
	_build_panel()


func _opt(k: String, v) -> void:
	opts[k] = v
	_build_panel()


func _ttl(t: String, el: Color) -> Control:
	var l := WUI.lbl(t, 58, Color.WHITE.lerp(el, 0.45), WUI.cinzel(true), 10)
	l.add_theme_color_override("font_shadow_color", Color(el.r, el.g, el.b, 0.18))
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_constant_override("shadow_outline_size", 18)
	var c := MarginContainer.new()
	c.add_theme_constant_override("margin_top", 0)
	c.add_child(l)
	return c


func _mode_title(t: String, el: Color) -> Control:
	var h := HBoxContainer.new()
	h.custom_minimum_size = Vector2(PW, 52)
	h.add_theme_constant_override("separation", 14)
	var l := WUI.lbl(t, 34, Color.WHITE, WUI.cinzel(true), 8)
	l.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(l)
	var line := Control.new()
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.draw.connect(func():
		var y := line.size.y * 0.5
		line.draw_polyline_colors(PackedVector2Array([Vector2(0, y), Vector2(line.size.x, y)]), PackedColorArray([Color(el.r, el.g, el.b, 0.5), Color(el.r, el.g, el.b, 0.0)]), 1.0))
	h.add_child(line)
	return h


func _lbl(t: String) -> Label:
	var l := WUI.lbl(t, 10, WUI.MUT, WUI.inter(true), 4)
	return l


func _grid(n: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = n
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 10)
	return g


func _card(w: float, h: float, accent: Color) -> WUI.Btn:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(w, h)
	b.shape.cut = 10.0
	b.on_change = func(x: WUI.Btn):
		if x.on:
			x.shape.top = Color(accent.r, accent.g, accent.b, 0.3)
			x.shape.bottom = Color(accent.r, accent.g, accent.b, 0.08)
			x.shape.btop = accent
			x.shape.bbot = Color(accent.r, accent.g, accent.b, 0.25)
		else:
			var k := 0.1 if x.hover else 0.06
			x.shape.top = Color(1, 1, 1, k)
			x.shape.bottom = Color(1, 1, 1, 0.025)
			x.shape.btop = Color(1, 1, 1, 0.14)
			x.shape.bbot = Color(1, 1, 1, 0.03)
	return b


func _el_row() -> Control:
	var g := _grid(6)
	var w := floorf((PW - 50) / 6.0)
	for k in Game.EL_ORDER:
		var c := Game.el_color(k)
		var b := _card(w, 92, c)
		var rn := TextureRect.new()
		rn.texture = load(M + "rn_%s.webp" % k)
		rn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rn.position = Vector2(w * 0.5 - 22, 8)
		rn.size = Vector2(44, 56)
		rn.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(rn)
		var l := WUI.lbl(EL_N[k], 10, WUI.MUT, WUI.inter(true), 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 68)
		l.size = Vector2(w, 16)
		b.add_child(l)
		var base: Callable = b.on_change
		b.on_change = func(x: WUI.Btn):
			base.call(x)
			l.add_theme_color_override("font_color", Color.WHITE if x.on else (WUI.TXT if x.hover else WUI.MUT))
		b.set_on(k == Game.sel_el)
		b.pressed.connect(func():
			Game.sel_el = k
			if Game.sel_wp == "baculo" and k != "magia":
				Game.sel_wp = "espada"
			Game.sel_save(_mode)
			element_changed.emit(k)
			_build_panel())
		g.add_child(b)
	return g


## Dado de "Azar" (DICE de la web)
func _dice(sz: float, c: Color) -> Control:
	var d := Control.new()
	d.size = Vector2(sz, sz)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.draw.connect(func():
		var k := sz / 24.0
		var r := Rect2(Vector2(4, 4) * k, Vector2(16, 16) * k)
		d.draw_rect(r, Color(c, 0.0), true)
		var sb := StyleBoxFlat.new()
		sb.draw_center = false
		sb.border_color = c
		sb.set_border_width_all(maxi(1, int(round(1.8 * k))))
		sb.set_corner_radius_all(int(4 * k))
		d.draw_style_box(sb, r)
		for q in [Vector2(9, 9), Vector2(15, 15), Vector2(15, 9), Vector2(9, 15)]:
			d.draw_circle(q * k, 1.2 * k, c))
	return d


## Elemento de un rival: azar o uno fijo
func _riv_el_row(R: Array) -> Control:
	var ks: Array = [null] + Game.EL_ORDER
	var g := _grid(ks.size())
	var w := floorf((PW - 10.0 * (ks.size() - 1)) / ks.size())
	for k in ks:
		var c: Color = Color("9aa3b8") if k == null else Game.el_color(k)
		var b := _card(w, 92, c)
		if k == null:
			var dc := _dice(44, Color(1, 1, 1, 0.8))
			dc.position = Vector2(w * 0.5 - 22, 10)
			b.add_child(dc)
		else:
			var rn := TextureRect.new()
			rn.texture = load(M + "rn_%s.webp" % k)
			rn.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			rn.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			rn.position = Vector2(w * 0.5 - 22, 8)
			rn.size = Vector2(44, 56)
			rn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(rn)
		var l := WUI.lbl("Azar" if k == null else EL_N[k], 10, WUI.MUT, WUI.inter(true), 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 68)
		l.size = Vector2(w, 16)
		b.add_child(l)
		var base: Callable = b.on_change
		b.on_change = func(x: WUI.Btn):
			base.call(x)
			l.add_theme_color_override("font_color", Color.WHITE if x.on else (WUI.TXT if x.hover else WUI.MUT))
		b.set_on(k == R[0])
		b.pressed.connect(func():
			R[0] = k
			if R[1] == "baculo" and R[0] != "magia":
				R[1] = null
			Sfx.play("magic")
			_build_panel())
		g.add_child(b)
	return g


## Arma de un rival: azar o una fija
func _riv_wp_row(R: Array) -> Control:
	var ks: Array = [null] + Game.WP_ORDER
	var rc: Color = Color("9aa3b8") if R[0] == null else Game.el_color(R[0])
	var g := _grid(ks.size())
	var w := floorf((PW - 10.0 * (ks.size() - 1)) / ks.size())
	for k in ks:
		var b := _card(w, 92, rc)
		if k == null:
			var dc := _dice(36, Color(1, 1, 1, 0.8))
			dc.position = Vector2(w * 0.5 - 18, 16)
			b.add_child(dc)
		else:
			var ic := TextureRect.new()
			ic.texture = load(M + "wm_%s.webp" % k)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.position = Vector2(w * 0.5 - 14, 20)
			ic.size = Vector2(28, 28)
			ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(ic)
		var l := WUI.lbl("Azar" if k == null else WP_N[k], 10, WUI.MUT, WUI.inter(true), 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 64)
		l.size = Vector2(w, 16)
		b.add_child(l)
		var base: Callable = b.on_change
		b.on_change = func(x: WUI.Btn):
			base.call(x)
			l.add_theme_color_override("font_color", Color.WHITE if x.on else (WUI.TXT if x.hover else WUI.MUT))
		b.set_on(k == R[1])
		b.pressed.connect(func():
			R[1] = k
			Sfx.swing(false, "espada")
			_build_panel())
		g.add_child(b)
	return g


## Poderes de un rival: se eligen al azar al comenzar
func _riv_abil(R: Array) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var c: Color = Color("9aa3b8") if R[0] == null else Game.el_color(R[0])
	var aic: Texture2D = load(M + "aic.webp")
	for i in 3:
		var icon: Texture2D = null
		if R[0] != null:
			var at := AtlasTexture.new()
			at.atlas = aic
			at.region = Rect2(i * 96, ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad", "magia"].find(R[0]) * 96, 96, 96)
			icon = at
		var row := _prow_base(["E", "F", "R"][i], icon, "AL AZAR", "", "Se elige al comenzar.", c, PW)
		row.disabled = true
		if icon == null:
			var dc := _dice(40, Color(1, 1, 1, 0.8))
			dc.position = Vector2(58, 20)
			row.add_child(dc)
		v.add_child(row)
	return v


func _wp_row(el: Color) -> Control:
	var g := _grid(5)
	var w := floorf((PW - 40) / 5.0)
	for k in Game.WP_ORDER:
		var b := _card(w, 92, el)
		var circ := Control.new()
		circ.position = Vector2(w * 0.5 - 20, 14)
		circ.size = Vector2(40, 40)
		circ.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(circ)
		var ic := TextureRect.new()
		ic.texture = load(M + "wm_%s.webp" % k)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.position = Vector2(w * 0.5 - 14, 20)
		ic.size = Vector2(28, 28)
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(ic)
		var l := WUI.lbl(WP_N[k], 10, WUI.MUT, WUI.inter(true), 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 64)
		l.size = Vector2(w, 16)
		b.add_child(l)
		var base: Callable = b.on_change
		b.on_change = func(x: WUI.Btn):
			base.call(x)
			circ.queue_redraw()
			ic.modulate = Color("0a0a12") if x.on else (WUI.TXT if x.hover else Color(1, 1, 1, 0.6))
			l.add_theme_color_override("font_color", Color.WHITE if x.on else (WUI.TXT if x.hover else WUI.MUT))
		circ.draw.connect(func():
			if b.on:
				circ.draw_circle(Vector2(20, 20), 26.0, Color(el.r, el.g, el.b, 0.25))
				circ.draw_circle(Vector2(20, 20), 20.0, el.lightened(0.2))
			else:
				circ.draw_circle(Vector2(20, 20), 20.0, Color(1, 1, 1, 0.05))
				circ.draw_arc(Vector2(20, 20), 20.0, 0, TAU, 40, Color(1, 1, 1, 0.08), 1.0, true))
		b.set_on(k == Game.sel_wp)
		b.pressed.connect(func():
			Game.sel_wp = k
			Game.sel_save(_mode)
			_build_panel())
		g.add_child(b)
	return g


func _map_row(el: Color) -> Control:
	var g := _grid(3)
	var w := floorf((PW - 20) / 3.0)
	for m in MAP_N:
		var b := WUI.Btn.new()
		b.custom_minimum_size = Vector2(w, 58)
		b.shape.cut = 8.0
		b.shape.bw = 0.0
		b.clip_contents = true
		var img := TextureRect.new()
		img.texture = load(M + "map_%s.jpg" % m[0])
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(img)
		var sh := WUI.Shape.new()
		sh.cut = 0.0
		sh.top = Color(0, 0, 0, 0)
		sh.bottom = Color(0, 0, 0, 0.7)
		sh.bw = 0.0
		sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b.add_child(sh)
		var l := WUI.lbl(m[1], 11, Color.WHITE, WUI.cinzel(false), 2)
		l.position = Vector2(10, 36)
		b.add_child(l)
		var border := WUI.Shape.new()
		border.cut = 8.0
		border.top = Color(0, 0, 0, 0)
		border.bottom = Color(0, 0, 0, 0)
		border.bw = 2.0
		border.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b.add_child(border)
		b.on_change = func(x: WUI.Btn):
			b.modulate.a = 1.0 if x.on else (0.85 if x.hover else 0.55)
			border.btop = el if x.on else Color(0, 0, 0, 0)
			border.bbot = border.btop
			border.queue_redraw()
		b.set_on(m[0] == Game.sel_map)
		b.pressed.connect(func():
			Game.sel_map = m[0]
			Game.save_cfg()
			map_changed.emit(m[0])
			_build_panel())
		g.add_child(b)
	return g


func _deck_row(el: Color) -> Control:
	var C := Game.cust_of(Game.sel_el)
	var names := []
	var idx := []
	var decks: Array = C["decks"]
	for i in decks.size():
		if not decks[i].get("e", false):
			names.append(str(decks[i]["n"]))
			idx.append(i)
	return WUI.seg(names, idx.find(int(C["dk"])), PW, el, func(i):
		C["dk"] = idx[i]
		Game.save_cfg()
		_build_panel())


func _abil_list(el: Color, with_card := true) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	var ab := AbKit.deck_ab(Game.sel_el)
	var aic: Texture2D = load(M + "aic.webp")
	var eli := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad", "magia"].find(Game.sel_el)
	for i in 3:
		var j := int(ab[i])
		var d: Array = AbKit.DESC[Game.sel_el][i][j]
		var at := AtlasTexture.new()
		at.atlas = aic
		at.region = Rect2(i * 96, eli * 96, 96, 96)
		v.add_child(_prow(["E", "F", "R"][i], at, str(AbKit.OPT[Game.sel_el][i][j]).to_upper(), str(d[0]), str(d[1]), el))
	var cards: Dictionary = Game.deck_of(Game.sel_el).get("cards", {})
	var ce: Array = cards.get("el", [])
	if with_card and ce.size() >= 2:
		for c in Game.CARDS_EL.get(Game.sel_el, []):
			if str(c[0]) == str(ce[0]):
				v.add_child(_prow("C", load(M + "rn_%s.webp" % Game.sel_el), str(c[1]).to_upper(), "NIVEL %d" % int(ce[1]), Game.card_text(c, int(ce[1])), el))
	return v


func _prow(key: String, icon: Texture2D, name: String, typ: String, desc: String, el: Color) -> Control:
	var b := _prow_base(key, icon, name, typ, desc, el, PW)
	if key in ["E", "F", "R"]:
		var slot := ["E", "F", "R"].find(key)
		b.pressed.connect(func(): _open_picker(slot))
	return b


func _prow_base(key: String, icon: Texture2D, name: String, typ: String, desc: String, el: Color, RW: float) -> WUI.Btn:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(RW, 80)
	b.shape.cut = 10.0
	b.shape.bw = 0.0
	b.on_change = func(x: WUI.Btn):
		var c := Color(1, 1, 1, 0.08 if x.hover else 0.04)
		x.shape.top = c
		x.shape.bottom = c
	b.set_on(false)
	var kb := ColorRect.new()
	kb.color = Color("2a3142")
	kb.position = Vector2(10, 27)
	kb.size = Vector2(26, 26)
	kb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(kb)
	var kl := WUI.lbl(key, 12, Color.WHITE, WUI.inter(true))
	kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	kl.position = kb.position
	kl.size = kb.size
	b.add_child(kl)
	var hexc := Control.new()
	hexc.position = Vector2(48, 10)
	hexc.size = Vector2(60, 60)
	hexc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hexc.draw.connect(func():
		var p := PackedVector2Array([Vector2(30, 0), Vector2(60, 15), Vector2(60, 45), Vector2(30, 60), Vector2(0, 45), Vector2(0, 15)])
		hexc.draw_polygon(p, PackedColorArray([Color(1, 1, 1, 0.1), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0.03), Color(1, 1, 1, 0.02), Color(1, 1, 1, 0.03), Color(1, 1, 1, 0.05)])))
	b.add_child(hexc)
	var ic := TextureRect.new()
	ic.texture = icon
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ic.position = Vector2(58, 20)
	ic.size = Vector2(40, 40)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	var nl := WUI.lbl(name, 15, el, WUI.cinzel(true), 1)
	nl.position = Vector2(120, 10)
	b.add_child(nl)
	var tl := WUI.lbl(typ, 11, el, WUI.inter(true), 1)
	tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	tl.position = Vector2(RW - 214, 12)
	tl.size = Vector2(200, 16)
	b.add_child(tl)
	var dl := WUI.lbl(desc, 13, Color("d3d9e6"), WUI.inter(false))
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.position = Vector2(120, 32)
	dl.size = Vector2(RW - 134, 40)
	b.add_child(dl)
	return b


func _start_btn(el: Color) -> Control:
	var b := WUI.Btn.new()
	b.size = Vector2(PW, 62)
	b.shape.skew = 18.0
	b.shape.bw = 0.0
	b.shape.horiz = true
	var gw := guest_wait and _mode in ["duelos", "oleadas", "jefes", "asedio"]
	var l := WUI.lbl("ESPERANDO AL ANFITRIÓN" if gw else "COMENZAR", 16 if gw else 20, Color("06070c"), WUI.cinzel(true), 4 if gw else 8)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(l)
	b.on_change = func(x: WUI.Btn):
		var k := 1.1 if x.hover else 1.0
		x.shape.left_col = (el.darkened(0.2) * k)
		x.shape.right_col = (el.lerp(Color.WHITE, 0.45) * k)
		x.shape.left_col.a = 1.0
		x.shape.right_col.a = 1.0
	b.set_on(false)
	if gw:
		b.locked = true
		b.modulate.a = 0.55
	b.pressed.connect(func():
		if not b.locked:
			play_pressed.emit())
	return b


## Texto del boton EN LINEA ("SALA ABCDE · 2/3" dentro de una sala)
func set_online_text(t: String) -> void:
	if _online_lbl and _online_lbl.text != t:
		_online_lbl.text = t
		var w := maxf(190.0, 60.0 + _online_lbl.get_minimum_size().x + 26.0)
		_online.offset_left = _online.offset_right - w
		_online.queue_redraw()


func refresh_panel() -> void:
	if sel and sel.visible and _mode != "":
		_build_panel()


## Video de fondo de La Horda al pasar el mouse por su carta (#bgv de la web):
## cubre toda la pantalla, el personaje deja de verse.
var _bgv: Control
var _bgv_v: VideoStreamPlayer
var _bgv_want := false
var _bgv_tw: Tween


func _build_bgv() -> void:
	_bgv = Control.new()
	_bgv.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bgv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bgv.modulate.a = 0.0
	_bgv.visible = false
	sel.add_child(_bgv)
	var bg := ColorRect.new()
	bg.color = Color("06070c")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bgv.add_child(bg)
	_bgv_v = VideoStreamPlayer.new()
	_bgv_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bgv_v.expand = true
	_bgv_v.volume_db = -80.0
	_bgv_v.loop = true
	_bgv_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bgv.add_child(_bgv_v)
	_bgv.add_child(_hgrad([[0.0, Color(0.02, 0.024, 0.047, 0.85)], [0.32, Color(0.02, 0.024, 0.047, 0.5)], [0.6, Color(0.02, 0.024, 0.047, 0.0)]]))
	_bgv.add_child(_vignette(0.5))


func _bgv_set(on: bool) -> void:
	if _bgv == null:
		return
	_bgv_want = on
	if _bgv_tw:
		_bgv_tw.kill()
	if on:
		if _bgv_v.stream == null:
			_bgv_v.stream = load("res://assets/video/horda_bg.ogv")
		if not _bgv_v.is_playing():
			_bgv_v.play()
		_bgv_v.paused = false
		_bgv.visible = true
		_bgv_tw = create_tween()
		_bgv_tw.tween_property(_bgv, "modulate:a", 1.0, 0.45)
	else:
		_bgv_tw = create_tween()
		_bgv_tw.tween_property(_bgv, "modulate:a", 0.0, 0.45)
		_bgv_tw.tween_callback(func():
			if not _bgv_want:
				_bgv.visible = false
				_bgv_v.paused = true)


func _fac_grid() -> Control:
	var g := _grid(4)
	var w := floorf((PW - 30) / 4.0)
	for k in FAC_ORD:
		var col := Color(FAC_COL[k])
		var b := WUI.Btn.new()
		b.custom_minimum_size = Vector2(w, 210)
		b.shape.cut = 12.0
		b.shape.bw = 0.0
		b.shape.top = Color("0d0f16")
		b.shape.bottom = Color("0d0f16")
		b.clip_contents = true
		var img := TextureRect.new()
		img.texture = load(M + "fac_%s.jpg" % k)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(img)
		if k != "horda":
			var sh := WUI.Shape.new()
			sh.cut = 0.0
			sh.bw = 0.0
			sh.top = Color(0.02, 0.024, 0.04, 0.0)
			sh.bottom = Color(0.02, 0.024, 0.04, 0.92)
			sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			b.add_child(sh)
			var n := WUI.lbl(FAC_SHORT[k], 12, Color.WHITE, WUI.cinzel(true), 1)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			n.position = Vector2(0, 210 - 50)
			n.size = Vector2(w, 18)
			b.add_child(n)
			var s := WUI.lbl(FAC_RACE[k], 10, col, WUI.inter(true), 3)
			s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			s.position = Vector2(0, 210 - 28)
			s.size = Vector2(w, 14)
			b.add_child(s)
		var dots := Control.new()
		dots.position = Vector2(8, 6)
		dots.size = Vector2(w, 10)
		dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var nd: int = FAC_DIF[k]
		dots.draw.connect(func():
			for i in 7:
				dots.draw_circle(Vector2(4 + i * 8, 4), 2.6, Color("ff8a3a") if i < nd else Color(1, 1, 1, 0.25)))
		b.add_child(dots)
		b.on_change = func(x: WUI.Btn):
			img.modulate = Color(1, 1, 1) if x.hover else Color(0.82, 0.82, 0.82)
		b.set_on(false)
		if k == "horda":
			b.mouse_entered.connect(func(): _bgv_set(true))
			b.mouse_exited.connect(func(): _bgv_set(false))
			b.tree_exiting.connect(func(): _bgv_set(false))
		b.pressed.connect(func():
			Game.sel_fac = k
			Game.save_cfg()
			_step = "play"
			_build_panel())
		g.add_child(b)
	g.add_child(_lock_card(w, 210))
	return g


func _lock_card(w: float, h: float) -> Control:
	var b := Control.new()
	b.custom_minimum_size = Vector2(w, h)
	var sh := WUI.Shape.new()
	sh.cut = 12.0
	sh.bw = 0.0
	sh.top = Color(1, 1, 1, 0.05)
	sh.bottom = Color(1, 1, 1, 0.015)
	sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(sh)
	var circ := Control.new()
	circ.position = Vector2(w * 0.5 - 22, h * 0.42 - 22)
	circ.size = Vector2(44, 44)
	circ.draw.connect(func(): circ.draw_circle(Vector2(22, 22), 22.0, Color(1, 1, 1, 0.06)))
	b.add_child(circ)
	var lk := TextureRect.new()
	lk.texture = load(M + "lock.svg")
	lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lk.position = Vector2(w * 0.5 - 10, h * 0.42 - 10)
	lk.size = Vector2(20, 20)
	lk.modulate = Color(1, 1, 1, 0.35)
	b.add_child(lk)
	var l := WUI.lbl("???", 14, Color(1, 1, 1, 0.3), WUI.cinzel(true), 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, h - 48)
	l.size = Vector2(w, 18)
	b.add_child(l)
	return b


func _boss_grid() -> Control:
	var g := _grid(3)
	var w := floorf((PW - 20) / 3.0)
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(w, 236)
	b.shape.cut = 12.0
	b.shape.bw = 0.0
	b.clip_contents = true
	var img := TextureRect.new()
	img.texture = load(M + "boss_general.jpg")
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	img.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	img.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(img)
	var sh := WUI.Shape.new()
	sh.cut = 0.0
	sh.bw = 0.0
	sh.top = Color(0.02, 0.024, 0.04, 0.0)
	sh.bottom = Color(0.02, 0.024, 0.04, 0.92)
	sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(sh)
	var n := WUI.lbl("GENERAL DEL NORTE", 14, Color.WHITE, WUI.cinzel(true), 2)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.position = Vector2(0, 236 - 52)
	n.size = Vector2(w, 20)
	b.add_child(n)
	var s := WUI.lbl("SEÑOR DEL NORTE", 10, Game.el_color("rayo"), WUI.inter(true), 3)
	s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	s.position = Vector2(0, 236 - 28)
	s.size = Vector2(w, 14)
	b.add_child(s)
	b.on_change = func(x: WUI.Btn): img.modulate = Color(1, 1, 1) if x.hover else Color(0.82, 0.82, 0.82)
	b.set_on(false)
	b.pressed.connect(func():
		_step = "play"
		_build_panel())
	g.add_child(b)
	for i in 5:
		g.add_child(_lock_card(w, 236))
	return g


# ------------------------------------------------------------------
# Personaje de vista previa
# ------------------------------------------------------------------

func _pv_tick(dt: float) -> void:
	var key := "%s|%s|%s" % [Game.sel_el, Game.sel_wp, str(Game.cust_of(Game.sel_el).get("sw", "el"))]
	var root: Node3D = _preview.get_child(0).get_node("PV")
	if key != _pv_key:
		_pv_key = key
		if _pv_model:
			_pv_model.queue_free()
		_pv_model = CharacterModel.new()
		root.add_child(_pv_model)
		_pv_model.setup(CharacterModel.kind_for(Game.sel_el, Game.sel_wp))
		if Game.sel_wp != "arco":
			_pv_model.set_weapon(Game.sel_wp, Game.sel_el, str(Game.cust_of(Game.sel_el).get("sw", "el")))
		_pv_model.play("idle", 0.0)
		_pv_model.rotation.y = -0.35
	if _pv_model:
		_pv_model.rotation.y = lerp_angle(_pv_model.rotation.y, -0.35 + sin(Time.get_ticks_msec() * 0.0004) * 0.08, minf(1.0, dt * 2.0))



# ------------------------------------------------------------------
# Centrado vertical del panel (#content con align-items:center en la web)
# ------------------------------------------------------------------

var _pad: Control


func _center_later() -> void:
	if _pad == null or not is_instance_valid(_pad):
		_pad = Control.new()
	if _pad.get_parent():
		_pad.get_parent().remove_child(_pad)
	_panel.add_child(_pad)
	_panel.move_child(_pad, 0)
	_pad.custom_minimum_size = Vector2(PW, 0)
	(func():
		await get_tree().process_frame
		if not is_instance_valid(_pad):
			return
		var h := 0.0
		var n := 0
		for c in _panel.get_children():
			if c == _pad or c.is_queued_for_deletion():
				continue
			h += (c as Control).get_combined_minimum_size().y
			n += 1
		h += 14.0 * maxi(0, n - 1)
		var avail := _scroll.size.y
		_pad.custom_minimum_size.y = maxf(0.0, (avail - h) * 0.5 - 14.0)).call()


# ------------------------------------------------------------------
# PERSONALIZAR (pCust)
# ------------------------------------------------------------------

var _cu_tab := "a"
var _dk_ed := -1
var _pick_pil := ""
const PIL_IC := {"mov": "M4 12h11M11 7l5 5-5 5M18 6v12", "atk": "M5 19L17 7M14 4h6v6M4 15l5 5M7 21l-3-3", "def": "M12 3l7 3v6c0 4.5-3 7.5-7 9-4-1.5-7-4.5-7-9V6z", "ctl": "M7 3h10M7 21h10M8 3c0 5 8 5 8 9s-8 4-8 9M16 3c0 5-8 5-8 9"}
static var _pil_tex := {}


static func pil_tex(pi: String, el: String) -> Texture2D:
	if pi == "el":
		return load("res://assets/ui/hud/ic_%s.svg" % el)
	if _pil_tex.has(pi):
		return _pil_tex[pi]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="96" height="96" viewBox="0 0 24 24" fill="none" stroke="#ffffff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="%s"/></svg>' % PIL_IC[pi]
	var img := Image.new()
	img.load_svg_from_string(svg, 1.0)
	var t := ImageTexture.create_from_image(img)
	_pil_tex[pi] = t
	return t


func _ttl_plain(t: String, el: Color) -> Control:
	return _ttl(t, el)


func _build_cust(el: Color) -> void:
	_panel.add_child(_ttl_plain("PERSONALIZAR", el))
	_panel.add_child(_el_row())
	_panel.add_child(WUI.seg(["ASPECTO", "ARMAS", "BARAJAS"], ["a", "w", "d"].find(_cu_tab), PW, el, func(i):
		_cu_tab = ["a", "w", "d"][i]
		_dk_ed = -1
		_pick_pil = ""
		_build_panel()))
	match _cu_tab:
		"a":
			var g := _grid(4)
			var w := floorf((PW - 30) / 4.0)
			g.add_child(_cu_card(w, 96, el, load(M + "rn_%s.webp" % Game.sel_el), "ORIGINAL", true))
			for i in 3:
				g.add_child(_cu_lock(w, 96))
			_panel.add_child(g)
		"w":
			var C := Game.cust_of(Game.sel_el)
			for wk in ["espada", "lanza", "martillo", "dagas", "arco"]:
				var h := HBoxContainer.new()
				h.add_theme_constant_override("separation", 10)
				var l := WUI.lbl(WP_N[wk], 10, Color(1, 1, 1, 0.75), WUI.inter(true), 3)
				l.custom_minimum_size = Vector2(100, 70)
				l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				h.add_child(l)
				var w := floorf((PW - 110 - 30) / 4.0)
				var tex: Texture2D = load(M + "wm_%s.webp" % wk)
				if wk == "espada":
					var cur := str(C.get("sw", "el"))
					for o in [["el", "ELEMENTAL"], ["cl", "CLÁSICA"], ["sl", "SABLE DE LUZ"]]:
						var b := _cu_card(w, 70, el, tex, o[1], cur == o[0] or (o[0] == "el" and not cur in ["cl", "sl"]))
						b.pressed.connect(func():
							C["sw"] = o[0]
							Game.save_cfg()
							Sfx.swing(false, "espada")
							_build_panel())
						h.add_child(b)
					h.add_child(_cu_lock(w, 70))
				else:
					h.add_child(_cu_card(w, 70, el, tex, "CLÁSICA", true))
					for i in 3:
						h.add_child(_cu_lock(w, 70))
				_panel.add_child(h)
		"d":
			if _dk_ed >= 0:
				_build_deck_editor(el)
			else:
				_build_deck_grid(el)


func _cu_card(w: float, h: float, el: Color, tex: Texture2D, name: String, on: bool) -> WUI.Btn:
	var b := _card(w, h, el)
	var ic := TextureRect.new()
	ic.texture = tex
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var isz := minf(h * 0.42, 34.0)
	ic.size = Vector2(isz, isz)
	ic.position = Vector2(w * 0.5 - isz * 0.5, h * 0.5 - isz * 0.5 - 9)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ic.modulate = el
	b.add_child(ic)
	var l := WUI.lbl(name, 10, WUI.MUT, WUI.inter(true), 1)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, h * 0.5 + 12)
	l.size = Vector2(w, 14)
	b.add_child(l)
	var base: Callable = b.on_change
	b.on_change = func(x: WUI.Btn):
		base.call(x)
		l.add_theme_color_override("font_color", Color.WHITE if x.on else (WUI.TXT if x.hover else WUI.MUT))
	b.set_on(on)
	return b


func _cu_lock(w: float, h: float) -> Control:
	var b := Control.new()
	b.custom_minimum_size = Vector2(w, h)
	var sh := WUI.Shape.new()
	sh.cut = 10.0
	sh.bw = 0.0
	sh.top = Color(1, 1, 1, 0.04)
	sh.bottom = Color(1, 1, 1, 0.015)
	sh.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(sh)
	var lk := TextureRect.new()
	lk.texture = load(M + "lock.svg")
	lk.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lk.size = Vector2(16, 16)
	lk.position = Vector2(w * 0.5 - 8, h * 0.5 - 16)
	lk.modulate = Color(1, 1, 1, 0.3)
	b.add_child(lk)
	var l := WUI.lbl("???", 10, Color(1, 1, 1, 0.3), WUI.inter(true), 1)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = Vector2(0, h * 0.5 + 6)
	l.size = Vector2(w, 14)
	b.add_child(l)
	return b


func _deck_tile(w: float, D: Dictionary, pi: String, el: Color) -> Control:
	var t := Control.new()
	t.custom_minimum_size = Vector2(w, 86)
	var s: Array = (D.get("cards", {}) as Dictionary).get(pi, [])
	var nm := ""
	if s.size() >= 2:
		for c in Game.cards_of(pi, Game.sel_el):
			if str(c[0]) == str(s[0]):
				nm = str(c[1]).to_upper()
	var bg := WUI.Shape.new()
	bg.cut = 4.0
	bg.bw = 1.0
	bg.top = Color(el.r, el.g, el.b, 0.16) if nm != "" else Color(1, 1, 1, 0.03)
	bg.bottom = Color(el.r, el.g, el.b, 0.05) if nm != "" else Color(1, 1, 1, 0.01)
	bg.btop = Color(el.r, el.g, el.b, 0.3) if nm != "" else Color(1, 1, 1, 0.05)
	bg.bbot = Color(1, 1, 1, 0.03)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_child(bg)
	var ic := TextureRect.new()
	ic.texture = pil_tex(pi, Game.sel_el)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.size = Vector2(18, 18)
	ic.position = Vector2(w * 0.5 - 9, 10)
	ic.modulate = el if nm != "" else Color(1, 1, 1, 0.25)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.add_child(ic)
	if nm != "":
		var l := WUI.lbl(nm, 8, Color.WHITE, WUI.inter(true), 0)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 34)
		l.size = Vector2(w, 12)
		l.clip_text = true
		t.add_child(l)
		var lv := Control.new()
		lv.position = Vector2(w * 0.5 - 8, 62)
		lv.size = Vector2(16, 16)
		lv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lv.draw.connect(func():
			lv.draw_circle(Vector2(8, 8), 8, Color(0, 0, 0, 0.55))
			lv.draw_arc(Vector2(8, 8), 7.5, 0, TAU, 24, Color(1, 1, 1, 0.25), 1.0, true))
		t.add_child(lv)
		var ll := WUI.lbl(str(int(s[1])), 9, Color.WHITE, WUI.inter(true))
		ll.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ll.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ll.position = lv.position
		ll.size = lv.size
		t.add_child(ll)
	return t


func _build_deck_grid(el: Color) -> void:
	var C := Game.cust_of(Game.sel_el)
	var decks: Array = C["decks"]
	var g := _grid(2)
	var DW := 470.0
	for i in decks.size():
		var D: Dictionary = decks[i]
		var b := WUI.Btn.new()
		b.custom_minimum_size = Vector2(DW, 152)
		b.shape.cut = 0.0
		if D.get("e", false):
			var l := WUI.lbl("CREAR BARAJA NUEVA", 11, el, WUI.inter(true), 2)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			b.add_child(l)
			b.on_change = func(x: WUI.Btn):
				x.shape.top = Color(1, 1, 1, 0.07 if x.hover else 0.04)
				x.shape.bottom = Color(0, 0, 0, 0.2)
				x.shape.btop = Color(1, 1, 1, 0.1)
				x.shape.bbot = Color(1, 1, 1, 0.03)
			b.set_on(false)
			b.pressed.connect(func():
				decks[i] = {"n": "BARAJA %d" % (i + 1), "ab": [0, 0, 0], "cards": {}, "e": false}
				C["dk"] = i
				_dk_ed = i
				Game.save_cfg()
				Sfx.play("magic")
				_build_panel())
		else:
			var on := i == int(C["dk"])
			var hl := WUI.lbl(str(D["n"]).to_upper(), 11, Color.WHITE, WUI.inter(true), 2)
			hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hl.position = Vector2(0, 12)
			hl.size = Vector2(DW, 16)
			b.add_child(hl)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 4)
			row.position = Vector2(8, 38)
			var tw := floorf((DW - 16 - 16) / 5.0)
			for pi in Game.PIL:
				row.add_child(_deck_tile(tw, D, pi, el))
			row.mouse_filter = Control.MOUSE_FILTER_IGNORE
			for c in row.get_children():
				(c as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(row)
			if not D.get("pre", false):
				var x := WUI.lbl("✕", 12, Color(1, 1, 1, 0.5), WUI.inter(true))
				x.position = Vector2(DW - 24, 10)
				x.mouse_filter = Control.MOUSE_FILTER_STOP
				x.gui_input.connect(func(e: InputEvent):
					if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
						decks[i] = {"n": "BARAJA %d" % (i + 1), "ab": [0, 0, 0], "cards": {}, "e": true}
						if int(C["dk"]) == i:
							C["dk"] = 0
						Game.save_cfg()
						Sfx.play("zap")
						_build_panel())
				b.add_child(x)
			b.on_change = func(x2: WUI.Btn):
				x2.shape.top = Color(1, 1, 1, 0.07 if x2.hover else 0.04)
				x2.shape.bottom = Color(0, 0, 0, 0.2)
				x2.shape.btop = el if on else Color(1, 1, 1, 0.1)
				x2.shape.bbot = el if on else Color(1, 1, 1, 0.03)
				x2.shape.bw = 1.5 if on else 1.0
			b.set_on(false)
			b.pressed.connect(func():
				C["dk"] = i
				_dk_ed = i
				_pick_pil = ""
				Game.save_cfg()
				Sfx.play("magic")
				_build_panel())
		g.add_child(b)
	_panel.add_child(g)


func _build_deck_editor(el: Color) -> void:
	var C := Game.cust_of(Game.sel_el)
	var D: Dictionary = C["decks"][_dk_ed]
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	var bk := WUI.Btn.new()
	bk.custom_minimum_size = Vector2(124, 40)
	bk.shape.skew = 8.0
	bk.shape.bw = 0.0
	var bi := TextureRect.new()
	bi.texture = load(M + "back.svg")
	bi.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bi.position = Vector2(14, 11)
	bi.size = Vector2(18, 18)
	bi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bk.add_child(bi)
	var bl := WUI.lbl("BARAJAS", 11, Color(1, 1, 1, 0.8), WUI.inter(true), 2)
	bl.position = Vector2(38, 12)
	bk.add_child(bl)
	bk.on_change = func(x: WUI.Btn):
		var c := Color(1, 1, 1, 0.12 if x.hover else 0.06)
		x.shape.top = c
		x.shape.bottom = c
	bk.set_on(false)
	bk.pressed.connect(func():
		_dk_ed = -1
		_pick_pil = ""
		_build_panel())
	head.add_child(bk)
	var le := LineEdit.new()
	le.text = str(D["n"])
	le.max_length = 16
	le.custom_minimum_size = Vector2(PW - 124 - 10 - 80 - 10, 40)
	le.add_theme_font_override("font", WUI.inter(true))
	le.add_theme_font_size_override("font_size", 12)
	le.add_theme_color_override("font_color", Color.WHITE)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.35)
	sb.border_color = Color(1, 1, 1, 0.1)
	sb.set_border_width_all(1)
	sb.content_margin_left = 14
	le.add_theme_stylebox_override("normal", sb)
	le.add_theme_stylebox_override("focus", sb)
	le.text_changed.connect(func(v: String):
		var t := v.strip_edges().to_upper()
		D["n"] = t if t != "" else "BARAJA %d" % (_dk_ed + 1)
		Game.save_cfg())
	head.add_child(le)
	var pts := WUI.lbl("%d / 15" % Game.deck_pts(D), 12, el, WUI.inter(true), 2)
	pts.custom_minimum_size = Vector2(80, 40)
	pts.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pts.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	head.add_child(pts)
	_panel.add_child(head)
	_panel.add_child(_lbl("PODERES"))
	_panel.add_child(_abil_list(el, false))
	var ch := HBoxContainer.new()
	var cl := _lbl("CARTAS")
	cl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch.add_child(cl)
	ch.add_child(WUI.lbl("%d / 15" % Game.deck_pts(D), 10, el, WUI.inter(true), 4))
	_panel.add_child(ch)
	var cards: Dictionary = D["cards"]
	var g := _grid(5)
	var w := floorf((PW - 40) / 5.0)
	for i in Game.PIL.size():
		var pi: String = Game.PIL[i]
		var sel: Array = cards.get(pi, [])
		var nm := "+"
		for c in Game.cards_of(pi, Game.sel_el):
			if sel.size() >= 2 and str(c[0]) == str(sel[0]):
				nm = str(c[1]).to_upper()
		var b := _card(w, 140, el)
		var pl := WUI.lbl(Game.PIL_N[i], 9, Color(1, 1, 1, 0.55), WUI.inter(true), 2)
		pl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pl.position = Vector2(0, 14)
		pl.size = Vector2(w, 12)
		b.add_child(pl)
		var nl := WUI.lbl(nm, 12 if nm != "+" else 14, Color.WHITE, WUI.inter(true), 1)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nl.position = Vector2(0, 30)
		nl.size = Vector2(w, 16)
		nl.clip_text = true
		b.add_child(nl)
		if sel.size() >= 2:
			var lv := int(sel[1])
			var dots := Control.new()
			dots.position = Vector2(w * 0.5 - 40, 52)
			dots.size = Vector2(80, 12)
			dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
			dots.draw.connect(func():
				for n in 5:
					var c := Vector2(8 + n * 16, 6)
					var dd := PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0)])
					dots.draw_colored_polygon(dd, el if n < lv else Color(1, 1, 1, 0.12)))
			b.add_child(dots)
			for k in 2:
				var pm := WUI.Btn.new()
				pm.size = Vector2(26, 24)
				pm.position = Vector2(w * 0.5 - 30 + k * 34, 74)
				pm.shape.cut = 0.0
				pm.shape.bw = 1.0
				var tl := WUI.lbl(["−", "+"][k], 13, Color.WHITE, WUI.inter(true))
				tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				tl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				pm.add_child(tl)
				pm.on_change = func(x: WUI.Btn):
					x.shape.top = Color(0, 0, 0, 0.5) if not x.hover else Color(1, 1, 1, 0.12)
					x.shape.bottom = x.shape.top
					x.shape.btop = Color(1, 1, 1, 0.12)
					x.shape.bbot = Color(1, 1, 1, 0.12)
				pm.set_on(false)
				var d := -1 if k == 0 else 1
				pm.pressed.connect(func():
					if d > 0 and (int(sel[1]) >= 5 or Game.deck_pts(D) >= 15):
						return
					sel[1] = int(sel[1]) + d
					if int(sel[1]) <= 0:
						cards.erase(pi)
					Game.save_cfg()
					Sfx.play("zap", -8.0)
					_build_panel())
				b.add_child(pm)
		b.set_on(_pick_pil == pi)
		b.pressed.connect(func():
			_pick_pil = "" if _pick_pil == pi else pi
			_build_panel())
		g.add_child(b)
	_panel.add_child(g)
	if _pick_pil != "":
		var sel2: Array = cards.get(_pick_pil, [])
		var opts: Array = Game.cards_of(_pick_pil, Game.sel_el)
		var g2 := _grid(4)
		var w2 := floorf((PW - 30) / 4.0)
		for c in opts:
			var on := sel2.size() >= 2 and str(sel2[0]) == str(c[0])
			var lv := int(sel2[1]) if on else 1
			var b := _card(w2, 96, el)
			var nl := WUI.lbl(str(c[1]).to_upper(), 12, Color.WHITE, WUI.inter(true), 1)
			nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			nl.position = Vector2(6, 22)
			nl.size = Vector2(w2 - 12, 16)
			b.add_child(nl)
			var dl := WUI.lbl(Game.card_text(c, lv), 10, Color(1, 1, 1, 0.6), WUI.inter(false))
			dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			dl.position = Vector2(8, 44)
			dl.size = Vector2(w2 - 16, 40)
			b.add_child(dl)
			b.set_on(on)
			var pk := _pick_pil
			b.pressed.connect(func():
				if on:
					cards.erase(pk)
				else:
					var used := Game.deck_pts(D) - (int(sel2[1]) if sel2.size() >= 2 else 0)
					var nl2 := mini(int(sel2[1]) if sel2.size() >= 2 else 1, 15 - used)
					if nl2 <= 0:
						return
					cards[pk] = [c[0], nl2]
				Game.save_cfg()
				Sfx.play("zap", -6.0)
				_build_panel())
			g2.add_child(b)
		_panel.add_child(g2)


# ------------------------------------------------------------------
# Selector de habilidad (openAbPick)
# ------------------------------------------------------------------

var _picker: Control


func _close_picker() -> void:
	if _picker:
		_picker.queue_free()
		_picker = null


func _open_picker(slot: int) -> void:
	_close_picker()
	var el := _el()
	var C := Game.cust_of(Game.sel_el)
	var D: Dictionary = C["decks"][int(C["dk"])]
	var ab: Array = D["ab"]
	_picker = Control.new()
	_picker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_picker.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_picker)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.02, 0.04, 0.72)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed:
			_close_picker())
	_picker.add_child(dim)
	var W := 640.0
	var box := Panel.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("0b0e16")
	st.border_color = Color(1, 1, 1, 0.06)
	st.set_border_width_all(1)
	box.add_theme_stylebox_override("panel", st)
	box.size = Vector2(W, 414)
	box.position = (get_viewport_rect().size - box.size) * 0.5 - Vector2(0, 20)
	_picker.add_child(box)
	var key: String = ["E", "F", "R"][slot]
	var title := WUI.lbl("%s (%s)" % [["HABILIDAD 1", "HABILIDAD 2", "DEFINITIVA"][slot], key], 15, Color.WHITE, WUI.cinzel(true), 5)
	title.position = Vector2(16, 20)
	box.add_child(title)
	var x := WUI.Btn.new()
	x.size = Vector2(32, 32)
	x.position = Vector2(W - 48, 16)
	x.shape.cut = 0.0
	x.shape.bw = 0.0
	var xl := WUI.lbl("✕", 13, Color.WHITE, WUI.inter(true))
	xl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	xl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	xl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	x.add_child(xl)
	x.on_change = func(b: WUI.Btn):
		b.shape.top = Color(1, 1, 1, 0.14 if b.hover else 0.08)
		b.shape.bottom = b.shape.top
	x.set_on(false)
	x.pressed.connect(_close_picker)
	box.add_child(x)
	var v := VBoxContainer.new()
	v.position = Vector2(16, 60)
	v.add_theme_constant_override("separation", 8)
	box.add_child(v)
	var aic: Texture2D = load(M + "aic.webp")
	var eli := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad", "magia"].find(Game.sel_el)
	for j in 4:
		var d: Array = AbKit.DESC[Game.sel_el][slot][j]
		var at := AtlasTexture.new()
		at.atlas = aic
		at.region = Rect2(slot * 96, eli * 96, 96, 96)
		var r := _prow_base(key, at, str(AbKit.OPT[Game.sel_el][slot][j]).to_upper(), str(d[0]), str(d[1]), el, W - 32)
		var on := int(ab[slot]) == j
		r.on_change = func(b: WUI.Btn):
			var c := Color(1, 1, 1, 0.08 if b.hover else 0.04)
			b.shape.top = c
			b.shape.bottom = c
			b.shape.bw = 1.5 if on else 0.0
			b.shape.btop = el
			b.shape.bbot = el
		r.set_on(false)
		r.pressed.connect(func():
			ab[slot] = j
			Game.save_cfg()
			Sfx.play("magic")
			_close_picker()
			_build_panel())
		v.add_child(r)


# ------------------------------------------------------------------
# CONFIGURACION (pCfg)
# ------------------------------------------------------------------

var _cfg_tab := "g"
var _kb_wait := ""
const GFX := [
	["CALIDAD", "gq", ["BAJA", "MEDIA", "ALTA", "ULTRA"], 2],
	["SOMBRAS", "sh", ["NO", "SÍ"], 1],
	["PARTÍCULAS", "pt", ["POCAS", "MEDIAS", "TODAS"], 2],
	["TROPAS EN ASEDIO", "tr", ["BAJA", "MEDIA", "ALTA", "ÉPICA"], 1],
	["AJUSTE AUTOMÁTICO", "ta", ["NO", "SÍ"], 0],
	["CONTADOR DE FPS", "fp", ["NO", "SÍ"], 0],
]
const KB_N := [["up", "AVANZAR"], ["down", "RETROCEDER"], ["left", "IZQUIERDA"], ["right", "DERECHA"], ["jump", "SALTAR"], ["dash", "DASH"], ["e", "HABILIDAD 1"], ["f", "HABILIDAD 2"], ["r", "DEFINITIVA"], ["c", "CARGA DEL ARMA"], ["q", "CAMBIAR ARMA"]]


func _cfg_row(label: String, ctl: Control) -> Control:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var l := WUI.lbl(label, 11, Color(1, 1, 1, 0.75), WUI.inter(true), 3)
	l.custom_minimum_size = Vector2(PW - 400 - 10, 46)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	h.add_child(ctl)
	return h


func _slider(key: String, mn: float, mx: float, dflt: float) -> Control:
	var el := _el()
	var c := Control.new()
	c.custom_minimum_size = Vector2(400, 46)
	var st := {"v": float(Game.cfg.get(key, dflt))}
	var tw := 400.0 - 60.0
	var vl := WUI.lbl("%d%%" % int(round(float(st["v"]) * 100)), 11, Color.WHITE, WUI.inter(true), 1)
	vl.position = Vector2(tw + 10, 15)
	vl.size = Vector2(50, 16)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	c.add_child(vl)
	var tr := Control.new()
	tr.size = Vector2(tw, 46)
	tr.mouse_filter = Control.MOUSE_FILTER_STOP
	tr.draw.connect(func():
		var y := 23.0
		tr.draw_line(Vector2(0, y), Vector2(tw, y), Color(1, 1, 1, 0.12), 3.0)
		var k := clampf((float(st["v"]) - mn) / (mx - mn), 0.0, 1.0)
		var p := Vector2(tw * k, y)
		tr.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -7), p + Vector2(7, 0), p + Vector2(0, 7), p + Vector2(-7, 0)]), el))
	var setv := func(px: float):
		var val := snappedf(clampf(mn + (mx - mn) * px / tw, mn, mx), 0.05)
		st["v"] = val
		Game.cfg[key] = val
		vl.text = "%d%%" % int(round(val * 100))
		if key == "vol":
			AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, val)))
		tr.queue_redraw()
	tr.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT and e.pressed:
			setv.call(e.position.x)
		elif e is InputEventMouseMotion and (e.button_mask & MOUSE_BUTTON_MASK_LEFT):
			setv.call(e.position.x)
		elif e is InputEventMouseButton and not e.pressed:
			Game.save_cfg())
	c.add_child(tr)
	return c


func _build_cfg(el: Color) -> void:
	_panel.add_child(_ttl("CONFIGURACIÓN", el))
	_panel.add_child(WUI.seg(["GRÁFICOS", "CONTROLES", "SONIDO", ""], ["g", "c", "s"].find(_cfg_tab), PW, el, func(i):
		if i < 3:
			_cfg_tab = ["g", "c", "s"][i]
			_kb_wait = ""
			_build_panel()))
	if _cfg_tab == "g":
		for r in GFX:
			var key: String = r[1]
			_panel.add_child(_cfg_row(r[0], WUI.seg(r[2], int(Game.cfg.get(key, r[3])), 400, el, func(i):
				Game.cfg[key] = i
				Game.save_cfg()
				Game.apply_graphics()
				Sfx.play("zap", -8.0)
				_build_panel())))
	elif _cfg_tab == "c":
		_panel.add_child(_cfg_row("SENSIBILIDAD PC", _slider("sens", 0.2, 3.0, 1.0)))
		_panel.add_child(_cfg_row("SENSIBILIDAD MÓVIL", _slider("sm", 0.2, 3.0, 1.0)))
		_panel.add_child(_cfg_row("INVERTIR EJE", WUI.seg(["NO", "SÍ"], int(Game.cfg.get("inv", 0)), 400, el, func(i):
			Game.cfg["inv"] = i
			Game.save_cfg()
			_build_panel())))
		var g := _grid(2)
		g.add_theme_constant_override("v_separation", 6)
		var all := [["ATACAR", "CLIC IZQ", ""], ["BLOQUEAR", "CLIC DER", ""]]
		for k in KB_N:
			all.append([k[1], "PULSA UNA TECLA" if _kb_wait == k[0] else OS.get_keycode_string(Game.key_for(k[0])).to_upper().replace("SPACE", "ESPACIO"), k[0]])
		for a in all:
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 6)
			var l := WUI.lbl(a[0], 10, Color(1, 1, 1, 0.7), WUI.inter(true), 2)
			l.custom_minimum_size = Vector2(130, 26)
			l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			h.add_child(l)
			var b := WUI.Btn.new()
			b.custom_minimum_size = Vector2(PW * 0.5 - 5 - 136, 26)
			b.shape.skew = 4.0
			b.shape.bw = 0.0
			var bl := WUI.lbl(a[1], 10, Color.WHITE, WUI.inter(true), 1)
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			bl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			b.add_child(bl)
			var act: String = a[2]
			b.on_change = func(x: WUI.Btn):
				var c := Color(el.r, el.g, el.b, 0.35) if _kb_wait == act and act != "" else Color(1, 1, 1, 0.1 if x.hover and act != "" else 0.06)
				x.shape.top = c
				x.shape.bottom = c
			b.set_on(false)
			if act != "":
				b.pressed.connect(func():
					_kb_wait = act
					_build_panel())
			h.add_child(b)
			g.add_child(h)
		_panel.add_child(g)
		var rs := WUI.Btn.new()
		rs.custom_minimum_size = Vector2(170, 30)
		rs.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		rs.shape.skew = 6.0
		rs.shape.bw = 0.0
		var rl := WUI.lbl("RESTABLECER TECLAS", 10, Color.WHITE, WUI.inter(true), 2)
		rl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		rl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		rl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rs.add_child(rl)
		rs.on_change = func(x: WUI.Btn):
			var c := Color(1, 1, 1, 0.12 if x.hover else 0.06)
			x.shape.top = c
			x.shape.bottom = c
		rs.set_on(false)
		rs.pressed.connect(func():
			Game.cfg["k"] = {}
			Game.apply_inputs()
			Game.save_cfg()
			_build_panel())
		_panel.add_child(rs)
	else:
		_panel.add_child(_cfg_row("VOLUMEN", _slider("vol", 0.0, 1.5, 1.0)))


func _input(e: InputEvent) -> void:
	if not visible:
		return
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_ESCAPE:
		if sel.visible:
			_back()
			get_viewport().set_input_as_handled()
			return
	if _kb_wait == "" or _mode != "cfg" or not sel.visible:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		var k := (e as InputEventKey).physical_keycode
		if k != KEY_ESCAPE:
			var m: Dictionary = Game.cfg.get("k", {})
			m[_kb_wait] = int(k)
			Game.cfg["k"] = m
			Game.apply_inputs()
			Game.save_cfg()
		_kb_wait = ""
		get_viewport().set_input_as_handled()
		_build_panel()
