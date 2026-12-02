class_name NetPanel
extends Control
## EN LÍNEA igual a la web (#lobOv): caja oscura sobre el menu, CREAR SALA,
## unirse con codigo y, dentro de la sala, el codigo y los jugadores.

signal closed

const W := 760.0
const PAD := 30.0
const GOLD := Color("e0b868")

var game
var _center: CenterContainer
var _code: LineEdit


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.024, 0.024, 0.047, 0.6)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_close())
	add_child(bg)
	_center = CenterContainer.new()
	_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center)


func open() -> void:
	visible = true
	if not game.net.changed.is_connected(_build):
		game.net.changed.connect(_build)
	_build()


func _close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()


static func _lbl(t: String) -> Label:
	return WUI.lbl(t, 10, Color(1, 1, 1, 0.55), WUI.inter(true), 4)


## Boton rectangular de la sala (CREAR SALA, UNIRSE, SALIR...)
static func _btn(t: String, w: float, h: float, gold := false) -> WUI.Btn:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(w, h)
	b.shape.cut = 0.0
	b.shape.bw = 1.0
	var l := WUI.lbl(t, 12, Color.WHITE, WUI.inter(true), 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(l)
	b.on_change = func(x: WUI.Btn):
		var k := 1.25 if x.hover else 1.0
		if x.locked:
			x.shape.top = Color(1, 1, 1, 0.03)
			x.shape.bottom = x.shape.top
			x.shape.btop = Color(1, 1, 1, 0.06)
			x.shape.bbot = x.shape.btop
			l.add_theme_color_override("font_color", Color(1, 1, 1, 0.3))
		elif gold:
			x.shape.top = Color(0.79, 0.63, 0.4, 0.18 * k)
			x.shape.bottom = x.shape.top
			x.shape.btop = GOLD
			x.shape.bbot = GOLD
		else:
			x.shape.top = Color(1, 1, 1, 0.05 * k)
			x.shape.bottom = x.shape.top
			x.shape.btop = Color(1, 1, 1, 0.1 * k)
			x.shape.bbot = x.shape.btop
	b.set_on(false)
	return b


func _build() -> void:
	if not visible:
		return
	for c in _center.get_children():
		c.queue_free()
	var N: Net = game.net
	var inner := W - PAD * 2.0
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	v.custom_minimum_size = Vector2(inner, 0)
	# Cabecera: titulo y cerrar
	var head := HBoxContainer.new()
	var t := WUI.lbl("EN LÍNEA", 30, Color.WHITE, WUI.cinzel(true), 6)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	var x := _btn("✕", 40, 40)
	x.pressed.connect(_close)
	head.add_child(x)
	v.add_child(head)
	if N.state == "in" or N.state == "joining":
		if N.state == "joining":
			var st := WUI.lbl("ENTRANDO", 12, GOLD, WUI.inter(true), 4)
			st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			st.custom_minimum_size = Vector2(inner, 48)
			st.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			v.add_child(st)
		else:
			# Dentro de la sala (lobMine de la web): codigo, jugadores y botones
			var sr := HBoxContainer.new()
			sr.alignment = BoxContainer.ALIGNMENT_CENTER
			sr.add_theme_constant_override("separation", 10)
			sr.add_child(WUI.lbl("SALA", 12, Color(1, 1, 1, 0.6), WUI.inter(true), 4))
			sr.add_child(WUI.lbl(N.code.to_upper(), 22, GOLD, WUI.cinzel(true), 6))
			v.add_child(sr)
			var ps := VBoxContainer.new()
			ps.add_theme_constant_override("separation", 6)
			ps.add_child(_player_row(str(Game.cfg.get("nick", "")), N.host, false, true, inner))
			for pid in N.peers():
				var P: Dictionary = N.others[pid]
				var old := str(P.get("bv", "")) != Net.BUILD and str(P.get("bv", "")) != ""
				ps.add_child(_player_row(str(P.get("nk", "")), int(P.get("h", 0)) == 1, old, false, inner))
			v.add_child(ps)
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			var half := floorf((inner - 8) / 2.0)
			var nb := _btn("CAMBIAR NOMBRE", half, 44)
			nb.pressed.connect(func(): game.open_nick())
			row.add_child(nb)
			var lv := _btn("SALIR DE LA SALA", half, 44)
			lv.pressed.connect(func(): N.leave())
			row.add_child(lv)
			v.add_child(row)
	else:
		var mk := _btn("CREAR SALA", inner, 48, true)
		mk.pressed.connect(func():
			Sfx.play("zap")
			N.join(_rand_code(), true))
		v.add_child(mk)
		v.add_child(_lbl("UNIRSE CON CÓDIGO"))
		var cr := HBoxContainer.new()
		cr.add_theme_constant_override("separation", 8)
		_code = LineEdit.new()
		_code.placeholder_text = "CÓDIGO"
		_code.max_length = 10
		_code.custom_minimum_size = Vector2(inner - 160 - 8, 44)
		_code.add_theme_font_override("font", WUI.inter(true))
		_code.add_theme_font_size_override("font_size", 13)
		_code.add_theme_color_override("font_color", Color.WHITE)
		_code.add_theme_color_override("font_placeholder_color", Color(1, 1, 1, 0.45))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0.35)
		sb.border_color = Color(1, 1, 1, 0.08)
		sb.set_border_width_all(1)
		sb.content_margin_left = 14
		_code.add_theme_stylebox_override("normal", sb)
		var sf := sb.duplicate() as StyleBoxFlat
		sf.border_color = GOLD
		_code.add_theme_stylebox_override("focus", sf)
		_code.text_submitted.connect(func(_t: String): _join())
		cr.add_child(_code)
		var jn := _btn("UNIRSE", 160, 44)
		jn.pressed.connect(_join)
		cr.add_child(jn)
		v.add_child(cr)
		if N.state == "error":
			var e := WUI.lbl(N.err.to_upper(), 11, Color("ff7b6b"), WUI.inter(true), 2)
			e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			e.custom_minimum_size = Vector2(inner, 20)
			v.add_child(e)
	var box := PauseMenu.ov_box(W, 0)
	var mc := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		mc.add_theme_constant_override("margin_" + side, int(PAD))
	mc.add_child(v)
	box.add_child(mc)
	mc.resized.connect(func(): box.custom_minimum_size = Vector2(W, mc.size.y))
	_center.add_child(box)


static func _rand_code() -> String:
	var a := "abcdefghijklmnopqrstuvwxyz0123456789"
	var s := ""
	for i in 5:
		s += a[randi() % a.length()]
	return s


func _join() -> void:
	var c := _code.text.strip_edges().to_lower()
	if c == "":
		return
	Sfx.play("zap")
	game.net.join(c, false)


## Fila de jugador (.lobP de la web): nombre y debajo ANFITRION u OTRA VERSION
func _player_row(nk: String, host: bool, old: bool, me: bool, w: float) -> Control:
	var p := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.05)
	sb.set_corner_radius_all(8)
	p.add_theme_stylebox_override("panel", sb)
	var tag := "OTRA VERSIÓN" if old else ("ANFITRIÓN" if host else "")
	p.custom_minimum_size = Vector2(w, 58 if tag != "" else 44)
	var n := WUI.lbl((nk if nk != "" else "JUGADOR").to_upper(), 14, Color("e9c46a") if me else Color.WHITE, WUI.inter(true), 2)
	n.position = Vector2(14, 10)
	p.add_child(n)
	if tag != "":
		var h := WUI.lbl(tag, 10, Color("ff7b6b") if old else Color("e9c46a"), WUI.inter(true), 2)
		h.position = Vector2(14, 33)
		p.add_child(h)
	return p
