class_name Settings
extends Control
## CONFIGURACIÓN (pCfg de la web): pestañas GRÁFICOS, CONTROLES y SONIDO.

signal closed

const W := 900.0
const GAP := 10.0
const KB_N := {"up": "AVANZAR", "down": "RETROCEDER", "left": "IZQUIERDA", "right": "DERECHA", "jump": "SALTAR", "dash": "DASH",
	"e": "HABILIDAD 1", "f": "HABILIDAD 2", "r": "DEFINITIVA", "c": "CARGA DEL ARMA", "q": "CAMBIAR ARMA"}
const GFX := [
	["CALIDAD", "gq", ["BAJA", "MEDIA", "ALTA", "ULTRA"], 2],
	["SOMBRAS", "sh", ["NO", "SÍ"], 1],
	["PARTÍCULAS", "pt", ["POCAS", "MEDIAS", "TODAS"], 2],
	["TROPAS EN ASEDIO", "tr", ["BAJA", "MEDIA", "ALTA", "ÉPICA"], 1],
	["AJUSTE AUTOMÁTICO", "ta", ["NO", "SÍ"], 0],
	["CONTADOR DE FPS", "fp", ["NO", "SÍ"], 0],
]

var tab := "g"
var _body: VBoxContainer
var _wait := ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.03, 0.94)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_body = VBoxContainer.new()
	_body.custom_minimum_size = Vector2(W, 0)
	_body.add_theme_constant_override("separation", 14)
	center.add_child(_body)
	var credit := UIStyle.label("Powered by Insighters", 13, Color(1, 1, 1, 0.35))
	add_child(credit)
	credit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)


func open() -> void:
	visible = true
	_wait = ""
	_build()


func _tw(n: int) -> float:
	return floorf((W - GAP * (n - 1)) / n)


func _build() -> void:
	for c in _body.get_children():
		c.queue_free()
	var top := HBoxContainer.new()
	var t := UIStyle.label("CONFIGURACIÓN", 34, UIStyle.TEXT, UIStyle.title_font())
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	var back := UIStyle.ghost_button("VOLVER", Vector2(_tw(4), 46))
	back.pressed.connect(func():
		visible = false
		Game.save_cfg()
		closed.emit())
	top.add_child(back)
	_body.add_child(top)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", int(GAP))
	for p in [["g", "GRÁFICOS"], ["c", "CONTROLES"], ["s", "SONIDO"]]:
		var b := UIStyle.tile(p[1], UIStyle.GOLD, Vector2(_tw(3), 48), 14)
		b.set_pressed_no_signal(tab == p[0])
		b.pressed.connect(func():
			tab = p[0]
			_wait = ""
			_build())
		tabs.add_child(b)
	_body.add_child(tabs)
	if tab == "g":
		for r in GFX:
			_seg(r[0], r[1], r[2], r[3])
	elif tab == "c":
		_slider("SENSIBILIDAD", "sens", 0.2, 3.0)
		_seg("INVERTIR EJE", "inv", ["NO", "SÍ"], 0)
		var g := GridContainer.new()
		g.columns = 2
		g.add_theme_constant_override("h_separation", int(GAP))
		g.add_theme_constant_override("v_separation", 8)
		_kb_row(g, "ATACAR", "CLIC IZQ", "")
		_kb_row(g, "BLOQUEAR", "CLIC DER", "")
		for a in KB_N:
			_kb_row(g, KB_N[a], "PULSA UNA TECLA" if _wait == a else OS.get_keycode_string(Game.key_for(a)).to_upper(), a)
		_body.add_child(g)
		var rs := UIStyle.ghost_button("RESTABLECER TECLAS", Vector2(W, 44))
		rs.pressed.connect(func():
			Game.cfg["k"] = {}
			Game.apply_inputs()
			Game.save_cfg()
			_build())
		_body.add_child(rs)
	else:
		_slider("VOLUMEN", "vol", 0.0, 1.5)


func _row(lbl: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(GAP))
	var l := UIStyle.label(lbl, 14, UIStyle.TEXT, UIStyle.head_font())
	l.custom_minimum_size = Vector2(_tw(3), 44)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	_body.add_child(h)
	return h


func _seg(lbl: String, key: String, opts: Array, dflt: int) -> void:
	var h := _row(lbl)
	var w := floorf((W - _tw(3) - GAP - GAP * (opts.size() - 1)) / opts.size())
	var cur := int(Game.cfg.get(key, dflt))
	for i in opts.size():
		var b := UIStyle.tile(opts[i], UIStyle.GOLD, Vector2(w, 44), 13)
		b.set_pressed_no_signal(i == cur)
		b.pressed.connect(func():
			Game.cfg[key] = i
			Game.save_cfg()
			Game.apply_graphics()
			Sfx.play("zap", -8.0)
			_build())
		h.add_child(b)


func _slider(lbl: String, key: String, mn: float, mx: float) -> void:
	var h := _row(lbl)
	var s := HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = 0.05
	s.value = float(Game.cfg.get(key, 1.0))
	s.custom_minimum_size = Vector2(W - _tw(3) - GAP * 2 - 80, 44)
	var v := UIStyle.label("%d%%" % int(round(s.value * 100)), 14, UIStyle.GOLD, UIStyle.head_font())
	v.custom_minimum_size = Vector2(80, 44)
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	s.value_changed.connect(func(x):
		Game.cfg[key] = x
		v.text = "%d%%" % int(round(x * 100))
		if key == "vol":
			AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, x)))
		Game.save_cfg())
	h.add_child(s)
	h.add_child(v)


func _kb_row(g: GridContainer, lbl: String, val: String, a: String) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", int(GAP))
	var l := UIStyle.label(lbl, 13, UIStyle.DIM, UIStyle.head_font())
	l.custom_minimum_size = Vector2(_tw(2) * 0.5, 40)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	var b := UIStyle.ghost_button(val, Vector2(_tw(2) * 0.5 - GAP, 40))
	b.add_theme_font_size_override("font_size", 13)
	b.disabled = a == ""
	b.pressed.connect(func():
		_wait = a
		_build())
	h.add_child(b)
	g.add_child(h)


func _input(e: InputEvent) -> void:
	if not visible or _wait == "":
		return
	if e is InputEventKey and e.pressed and not e.echo:
		var k := (e as InputEventKey).physical_keycode
		if k != KEY_ESCAPE:
			var m: Dictionary = Game.cfg.get("k", {})
			m[_wait] = int(k)
			Game.cfg["k"] = m
			Game.apply_inputs()
			Game.save_cfg()
		_wait = ""
		get_viewport().set_input_as_handled()
		_build()
