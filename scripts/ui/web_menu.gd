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
var _step := ""
var _preview: SubViewportContainer
var _pv_model: CharacterModel
var _pv_key := ""
var _online: Control
var opts := {"rounds": 3, "ult": true, "size": 1, "who": 0, "view": 0,
	"tr_blk": false, "tr_atk": true, "tr_ab": true, "tr_cd": true, "tr_gd": false}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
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
	_nav.add_child(_nav_item("nav_cust.svg", "Personalizar", func(): customize_pressed.emit()))
	_nav.add_child(_nav_item("nav_cfg.svg", "Configuración", func(): settings_pressed.emit()))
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


func _back() -> void:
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
	Game.sel_mode = {"duelos": "duelo"}.get(m, m)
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
	if _step == "pick":
		_panel.add_child(_ttl("OLEADAS" if _mode == "oleadas" else "JEFES", el))
		if _mode == "oleadas":
			_panel.add_child(_fac_grid())
		else:
			_panel.add_child(_boss_grid())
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
		_panel.add_child(WUI.seg(["JUGAR", "OBSERVAR"], int(opts["view"]), PW, el, func(i): _opt("view", i)))
		_panel.add_child(WUI.seg(["3 RONDAS", "5 RONDAS", "10 RONDAS", "INFINITAS"], [3, 5, 10, 0].find(int(opts["rounds"])), PW, el, func(i): _opt("rounds", [3, 5, 10, 0][i])))
		_panel.add_child(WUI.seg(["CON DEFINITIVA", "SIN DEFINITIVA"], 0 if opts["ult"] else 1, PW, el, func(i): _opt("ult", i == 0)))
		_panel.add_child(WUI.seg(["1 VS 1", "2 VS 2", "3 VS 3", "4 VS 4"], int(opts["size"]) - 1, PW, el, func(i): _opt("size", i + 1)))
		_panel.add_child(WUI.seg(["TÚ", "RIVAL"], int(opts["who"]), PW, el, func(i): _opt("who", i)))
	if _mode == "entreno":
		_panel.add_child(WUI.seg(["CON DEFINITIVA", "SIN DEFINITIVA"], 0 if opts["ult"] else 1, PW, el, func(i): _opt("ult", i == 0)))
		_panel.add_child(WUI.seg(["COMBATE LIBRE", "PRÁCTICA DE BLOQUEO"], 1 if opts["tr_blk"] else 0, PW, el, func(i): _opt("tr_blk", i == 1)))
		_panel.add_child(WUI.seg(["RIVAL ATACA", "RIVAL NO ATACA"], 0 if opts["tr_atk"] else 1, PW, el, func(i): _opt("tr_atk", i == 0)))
		_panel.add_child(WUI.seg(["CON HABILIDADES", "SIN HABILIDADES"], 0 if opts["tr_ab"] else 1, PW, el, func(i): _opt("tr_ab", i == 0)))
		_panel.add_child(WUI.seg(["CON RECARGA", "SIN RECARGA"], 0 if opts["tr_cd"] else 1, PW, el, func(i): _opt("tr_cd", i == 0)))
		_panel.add_child(WUI.seg(["GUARDIA NORMAL", "GUARDIA IRROMPIBLE"], 1 if opts["tr_gd"] else 0, PW, el, func(i): _opt("tr_gd", i == 1)))
		_panel.add_child(WUI.seg(["TÚ", "RIVAL"], int(opts["who"]), PW, el, func(i): _opt("who", i)))
	if _mode in ["duelos", "justa", "entreno"]:
		_panel.add_child(_lbl("MAPA"))
		_panel.add_child(_map_row(el))
	_panel.add_child(_lbl("ELEMENTO"))
	_panel.add_child(_el_row())
	_panel.add_child(_lbl("ARMA"))
	_panel.add_child(_wp_row(el))
	_panel.add_child(_lbl("PODERES"))
	_panel.add_child(_deck_row(el))
	_panel.add_child(_abil_list(el))
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(PW, 20)
	_panel.add_child(sp)
	_start.add_child(_start_btn(el))


func _opt(k: String, v) -> void:
	opts[k] = v
	_build_panel()


func _ttl(t: String, el: Color) -> Control:
	var l := WUI.lbl(t, 58, Color.WHITE.lerp(el, 0.45), WUI.cinzel(true), 10)
	l.add_theme_color_override("font_shadow_color", Color(el.r, el.g, el.b, 0.4))
	l.add_theme_constant_override("shadow_offset_y", 0)
	l.add_theme_constant_override("shadow_outline_size", 22)
	var c := MarginContainer.new()
	c.add_theme_constant_override("margin_top", 128)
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
			Game.save_cfg()
			element_changed.emit(k)
			_build_panel())
		g.add_child(b)
	return g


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
			Game.save_cfg()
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


func _abil_list(el: Color) -> Control:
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
	if ce.size() >= 2:
		for c in Game.CARDS_EL.get(Game.sel_el, []):
			if str(c[0]) == str(ce[0]):
				v.add_child(_prow("C", load(M + "rn_%s.webp" % Game.sel_el), str(c[1]).to_upper(), "NIVEL %d" % int(ce[1]), Game.card_text(c, int(ce[1])), el))
	return v


func _prow(key: String, icon: Texture2D, name: String, typ: String, desc: String, el: Color) -> Control:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(PW, 80)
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
	tl.position = Vector2(PW - 214, 12)
	tl.size = Vector2(200, 16)
	b.add_child(tl)
	var dl := WUI.lbl(desc, 13, Color("d3d9e6"), WUI.inter(false))
	dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dl.position = Vector2(120, 32)
	dl.size = Vector2(PW - 134, 40)
	b.add_child(dl)
	b.pressed.connect(func(): customize_pressed.emit())
	return b


func _start_btn(el: Color) -> Control:
	var b := WUI.Btn.new()
	b.size = Vector2(PW, 62)
	b.shape.skew = 18.0
	b.shape.bw = 0.0
	b.shape.horiz = true
	var l := WUI.lbl("COMENZAR", 20, Color("06070c"), WUI.cinzel(true), 8)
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
	b.pressed.connect(func(): play_pressed.emit())
	return b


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
	var key := "%s|%s" % [Game.sel_el, Game.sel_wp]
	var root: Node3D = _preview.get_child(0).get_node("PV")
	if key != _pv_key:
		_pv_key = key
		if _pv_model:
			_pv_model.queue_free()
		_pv_model = CharacterModel.new()
		root.add_child(_pv_model)
		_pv_model.setup("rayog" if Game.sel_el == "rayo" else Game.sel_el)
		if Game.sel_wp != "arco":
			_pv_model.set_weapon(Game.sel_wp, Game.sel_el)
		_pv_model.play("idle", 0.0)
		_pv_model.rotation.y = -0.35
	if _pv_model:
		_pv_model.rotation.y = lerp_angle(_pv_model.rotation.y, -0.35 + sin(Time.get_ticks_msec() * 0.0004) * 0.08, minf(1.0, dt * 2.0))
