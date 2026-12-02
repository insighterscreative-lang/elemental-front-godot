class_name NetPanel
extends Control
## EN LÍNEA: crear una sala o unirse con su código y retar a otro jugador.

signal closed

const W := 720.0
const GAP := 10.0

var game
var _body: VBoxContainer
var _code: LineEdit


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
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
	if not game.net.changed.is_connected(_build):
		game.net.changed.connect(_build)
	_build()


func _half() -> float:
	return floorf((W - GAP) / 2.0)


func _build() -> void:
	if not visible:
		return
	for c in _body.get_children():
		c.queue_free()
	var N: Net = game.net
	var top := HBoxContainer.new()
	var t := UIStyle.label("EN LÍNEA", 34, UIStyle.TEXT, UIStyle.title_font())
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	var back := UIStyle.ghost_button("VOLVER", Vector2(floorf((W - GAP * 2) / 3.0), 46))
	back.pressed.connect(func():
		visible = false
		closed.emit())
	top.add_child(back)
	_body.add_child(top)
	if N.state == "in" or N.state == "joining":
		var info := UIStyle.label("SALA  %s" % N.code.to_upper(), 30, UIStyle.TEXT, UIStyle.title_font())
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		info.custom_minimum_size = Vector2(W, 50)
		_body.add_child(info)
		var st := "CONECTANDO"
		if N.state == "in":
			st = ("RIVAL CONECTADO  2 / 2" if N.has_opp() else "ESPERANDO RIVAL  1 / 2")
			if N.has_opp() and not N.host:
				st = "ESPERANDO AL ANFITRIÓN  2 / 2"
		var sl := UIStyle.label(st, 15, UIStyle.GOLD, UIStyle.head_font())
		sl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sl.custom_minimum_size = Vector2(W, 24)
		_body.add_child(sl)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", int(GAP))
		var go := UIStyle.main_button("COMENZAR DUELO", Vector2(_half(), 60))
		go.disabled = not (N.host and N.has_opp())
		go.pressed.connect(func():
			N.start_duel()
			game.net_start(Game.sel_map))
		row.add_child(go)
		var lv := UIStyle.ghost_button("SALIR DE LA SALA", Vector2(_half(), 60))
		lv.pressed.connect(func(): N.leave())
		row.add_child(lv)
		_body.add_child(row)
		return
	_code = LineEdit.new()
	_code.placeholder_text = "CÓDIGO DE SALA"
	_code.max_length = 10
	_code.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_code.custom_minimum_size = Vector2(W, 56)
	_code.add_theme_font_override("font", UIStyle.title_font())
	_code.add_theme_font_size_override("font_size", 24)
	_code.add_theme_stylebox_override("normal", UIStyle.box(Color(0.06, 0.065, 0.08, 0.9)))
	_code.add_theme_stylebox_override("focus", UIStyle.box(Color(0.06, 0.065, 0.08, 0.9), UIStyle.GOLD, 2))
	_body.add_child(_code)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", int(GAP))
	var mk := UIStyle.main_button("CREAR SALA", Vector2(_half(), 60))
	mk.pressed.connect(func(): N.join(_code.text, true))
	row2.add_child(mk)
	var jn := UIStyle.ghost_button("UNIRSE", Vector2(_half(), 60))
	jn.pressed.connect(func():
		if _code.text.strip_edges() != "":
			N.join(_code.text, false))
	row2.add_child(jn)
	_body.add_child(row2)
	if N.state == "error":
		var e := UIStyle.label(N.err, 14, Color8(0xff, 0x7b, 0x6b), UIStyle.head_font())
		e.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		e.custom_minimum_size = Vector2(W, 24)
		_body.add_child(e)
