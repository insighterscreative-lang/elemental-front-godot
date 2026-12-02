class_name PauseMenu
extends Control
## Pausa y opciones (sensibilidad, volumen, invertir camara, sombras).

signal resume
signal quit_to_menu

var _main: VBoxContainer
var _opts: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.03, 0.72)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var stack := Control.new()
	stack.custom_minimum_size = Vector2(420, 420)
	center.add_child(stack)

	_main = VBoxContainer.new()
	_main.add_theme_constant_override("separation", 12)
	_main.set_anchors_preset(Control.PRESET_FULL_RECT)
	stack.add_child(_main)
	var t := UIStyle.label("PAUSA", 40, UIStyle.TEXT, UIStyle.title_font())
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_main.add_child(t)
	var b1 := UIStyle.main_button("CONTINUAR", Vector2(420, 60))
	b1.pressed.connect(func(): resume.emit())
	_main.add_child(b1)
	var b2 := UIStyle.ghost_button("OPCIONES", Vector2(420, 48))
	b2.pressed.connect(_show_opts)
	_main.add_child(b2)
	var b3 := UIStyle.ghost_button("SALIR AL MENU", Vector2(420, 48))
	b3.pressed.connect(func(): quit_to_menu.emit())
	_main.add_child(b3)

	_opts = VBoxContainer.new()
	_opts.add_theme_constant_override("separation", 14)
	_opts.set_anchors_preset(Control.PRESET_FULL_RECT)
	_opts.visible = false
	stack.add_child(_opts)
	var t2 := UIStyle.label("OPCIONES", 34, UIStyle.TEXT, UIStyle.title_font())
	t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_opts.add_child(t2)
	_opts.add_child(_slider("SENSIBILIDAD", "sens", 0.3, 2.5))
	_opts.add_child(_slider("VOLUMEN", "vol", 0.0, 1.0))
	_opts.add_child(_toggle("INVERTIR CAMARA", "inv"))
	_opts.add_child(_toggle("SOMBRAS", "sh"))
	var back := UIStyle.ghost_button("VOLVER", Vector2(420, 48))
	back.pressed.connect(func():
		_opts.visible = false
		_main.visible = true
		Game.save_cfg())
	_opts.add_child(back)


func _show_opts() -> void:
	_main.visible = false
	_opts.visible = true


func _row(title: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.custom_minimum_size = Vector2(420, 40)
	var l := UIStyle.label(title, 14, UIStyle.GOLD, UIStyle.head_font())
	l.custom_minimum_size = Vector2(170, 0)
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(l)
	return h


func _slider(title: String, key: String, lo: float, hi: float) -> HBoxContainer:
	var h := _row(title)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = 0.01
	s.value = float(Game.cfg.get(key, 1.0))
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	s.value_changed.connect(func(v): Game.cfg[key] = v)
	h.add_child(s)
	return h


func _toggle(title: String, key: String) -> HBoxContainer:
	var h := _row(title)
	var b := UIStyle.tile("SI" if int(Game.cfg.get(key, 0)) == 1 else "NO", UIStyle.GOLD, Vector2(250, 40), 14)
	b.button_pressed = int(Game.cfg.get(key, 0)) == 1
	b.toggled.connect(func(on):
		Game.cfg[key] = 1 if on else 0
		b.text = "SI" if on else "NO"
		if key == "sh":
			Game.apply_graphics())
	h.add_child(b)
	return h


func _unhandled_input(e: InputEvent) -> void:
	if visible and e.is_action_pressed("ui_pause"):
		get_viewport().set_input_as_handled()
		resume.emit()
