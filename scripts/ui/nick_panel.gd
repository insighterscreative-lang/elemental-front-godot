class_name NickPanel
extends Control
## TU NOMBRE (#nickOv de la web): se pide al abrir el juego por primera vez
## y desde la sala con CAMBIAR NOMBRE. Es el nombre que ven los demas.

signal done

var _in: LineEdit
var _shake := 0.0
var _box: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.035, 0.82)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	cc.add_child(v)
	_box = v
	var logo := TextureRect.new()
	logo.texture = load("res://assets/ui/menu/logo_side.webp")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(380, 160)
	v.add_child(logo)
	var t := WUI.lbl("TU NOMBRE", 22, Color("ebe4d4"), WUI.cinzel(false), 8)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	_in = LineEdit.new()
	_in.max_length = 16
	_in.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_in.custom_minimum_size = Vector2(380, 54)
	_in.add_theme_font_override("font", WUI.inter(true))
	_in.add_theme_font_size_override("font_size", 20)
	_in.add_theme_color_override("font_color", Color.WHITE)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.45)
	sb.border_color = Color(0.92, 0.89, 0.83, 0.35)
	sb.set_border_width_all(1)
	sb.skew = Vector2(-0.1, 0)
	_in.add_theme_stylebox_override("normal", sb)
	var sf := sb.duplicate() as StyleBoxFlat
	sf.border_color = Color("e9c46a")
	_in.add_theme_stylebox_override("focus", sf)
	_in.text_changed.connect(func(x: String):
		var c := x.to_upper().replace("<", "").replace(">", "").replace("\"", "").replace("'", "")
		if c != x:
			var cp := _in.caret_column
			_in.text = c
			_in.caret_column = cp)
	_in.text_submitted.connect(func(_x: String): _save())
	v.add_child(_in)
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(380, 52)
	b.shape.skew = 10.0
	b.shape.bw = 0.0
	b.shape.horiz = true
	var l := WUI.lbl("CONTINUAR", 14, Color("14100a"), WUI.inter(true), 5)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(l)
	b.on_change = func(x: WUI.Btn):
		var k := 1.08 if x.hover else 1.0
		x.shape.left_col = Color("c9a24a") * k
		x.shape.right_col = Color("e9c46a") * k
		x.shape.left_col.a = 1.0
		x.shape.right_col.a = 1.0
	b.set_on(false)
	b.pressed.connect(_save)
	v.add_child(b)


func open() -> void:
	visible = true
	_in.text = str(Game.cfg.get("nick", "")).to_upper()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_in.grab_focus.call_deferred()


func _process(dt: float) -> void:
	if _shake > 0.0:
		_shake -= dt
		_in.position.x = sin(_shake * 60.0) * 6.0 * (_shake / 0.35)


func _save() -> void:
	var v := " ".join(_in.text.strip_edges().split(" ", false)).substr(0, 16)
	if v.length() < 2:
		_shake = 0.35
		Sfx.play("block")
		return
	Game.cfg["nick"] = v
	Game.save_cfg()
	Sfx.play("zap")
	visible = false
	done.emit()


func _unhandled_input(e: InputEvent) -> void:
	if visible and e is InputEventKey and e.pressed and e.physical_keycode == KEY_ESCAPE and str(Game.cfg.get("nick", "")) != "":
		get_viewport().set_input_as_handled()
		visible = false
		done.emit()
