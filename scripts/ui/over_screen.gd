class_name OverScreen
extends Control
## Fin de partida igual a la web (#overOv): titulo VICTORIA o DERROTA,
## tres cifras (oleada o rondas, bajas y puntos) y REINTENTAR / MENÚ.

signal retry
signal to_menu

const BW := 440.0
var _box: Control


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.024, 0.024, 0.047, 0.6)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	visible = false


func show_result(title: String, win: bool, lab: String, val: String, kills: int, score: int, stats := []) -> void:
	if _box:
		_box.queue_free()
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_box = center
	var box := PauseMenu.ov_box(BW, 30 + 44 + 20 + 74 + 20 + 48 + 30)
	center.add_child(box)
	var v := VBoxContainer.new()
	v.position = Vector2(30, 30)
	v.size = Vector2(BW - 60, 0)
	v.add_theme_constant_override("separation", 20)
	box.add_child(v)
	var t := WUI.lbl(title, 44, Color("ffd34d") if win else Color("ff6b7d"), WUI.cinzel(true), 6)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var st := HBoxContainer.new()
	st.add_theme_constant_override("separation", 8)
	var sw := floorf((BW - 60 - 16) / 3.0)
	for p in (stats if stats.size() == 3 else [[val, lab], [str(kills), "BAJAS"], [str(score), "PUNTOS"]]):
		var c := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(1, 1, 1, 0.05)
		sb.set_corner_radius_all(12)
		c.add_theme_stylebox_override("panel", sb)
		c.custom_minimum_size = Vector2(sw, 74)
		var b := WUI.lbl(str(p[0]), 24, Color.WHITE, WUI.inter(true))
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.position = Vector2(0, 12)
		b.size = Vector2(sw, 30)
		c.add_child(b)
		var l := WUI.lbl(str(p[1]), 10, Color("9a9cb8"), WUI.inter(true), 2)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 46)
		l.size = Vector2(sw, 14)
		c.add_child(l)
		st.add_child(c)
	v.add_child(st)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	var bw := floorf((BW - 60 - 12) / 2.0)
	var b1 := PauseMenu.main_btn("REINTENTAR", bw, Game.el_color(Game.sel_el))
	b1.pressed.connect(func():
		visible = false
		retry.emit())
	row.add_child(b1)
	var b2 := PauseMenu.ghost_btn("MENÚ", bw)
	b2.pressed.connect(func():
		visible = false
		to_menu.emit())
	row.add_child(b2)
	v.add_child(row)
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
