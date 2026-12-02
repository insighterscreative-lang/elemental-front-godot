class_name PauseMenu
extends Control
## Pausa igual a la web (#pauseOv): caja oscura con esquinas cortadas,
## PAUSA y tres botones: SEGUIR, CONFIGURACIÓN y MENÚ.

signal resume
signal quit_to_menu
signal settings

const BW := 620.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	process_mode = Node.PROCESS_MODE_ALWAYS
	var bg := ColorRect.new()
	bg.color = Color(0.024, 0.024, 0.047, 0.6)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	center.add_child(_box())


static func ov_box(w: float, h: float) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(w, h)
	box.draw.connect(func():
		var s := box.size
		var k := 18.0
		var pts := PackedVector2Array([Vector2(k, 0), Vector2(s.x, 0), Vector2(s.x, s.y - k), Vector2(s.x - k, s.y), Vector2(0, s.y), Vector2(0, k)])
		var t := Color(0.04, 0.043, 0.078, 0.92)
		var b := Color(0.024, 0.027, 0.047, 0.92)
		box.draw_polygon(pts, PackedColorArray([t, t, b, b, b, t]))
		var ring := pts.duplicate()
		ring.append(pts[0])
		box.draw_polyline(ring, Color(1, 1, 1, 0.08), 1.0))
	return box


static func main_btn(text: String, w: float, el: Color) -> WUI.Btn:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(w, 48)
	b.shape.skew = 10.0
	b.shape.bw = 0.0
	b.shape.horiz = true
	var l := WUI.lbl(text, 13, Color("0a0a12"), WUI.cinzel(true), 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(l)
	b.on_change = func(x: WUI.Btn):
		var k := 1.1 if x.hover else 1.0
		x.shape.left_col = Color(el.r * 0.8 * k, el.g * 0.8 * k, el.b * 0.8 * k, 1)
		x.shape.right_col = el.lerp(Color.WHITE, 0.45 if not x.hover else 0.55)
	b.set_on(false)
	return b


static func ghost_btn(text: String, w: float) -> WUI.Btn:
	var b := WUI.Btn.new()
	b.custom_minimum_size = Vector2(w, 48)
	b.shape.skew = 10.0
	b.shape.bw = 0.0
	var l := WUI.lbl(text, 13, Color(1, 1, 1, 0.85), WUI.cinzel(true), 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.add_child(l)
	b.on_change = func(x: WUI.Btn):
		var c := Color(1, 1, 1, 0.12 if x.hover else 0.07)
		x.shape.top = c
		x.shape.bottom = c
		l.add_theme_color_override("font_color", Color.WHITE if x.hover else Color(1, 1, 1, 0.85))
	b.set_on(false)
	return b


func _box() -> Control:
	var box := ov_box(BW, 60 + 44 + 20 + 48 + 30)
	var v := VBoxContainer.new()
	v.position = Vector2(30, 30)
	v.size = Vector2(BW - 60, 0)
	v.add_theme_constant_override("separation", 20)
	box.add_child(v)
	var t := WUI.lbl("PAUSA", 44, Color.WHITE, WUI.cinzel(true), 6)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	var w := floorf((BW - 60 - 20) / 3.0)
	var el := Game.el_color(Game.sel_el)
	var b1 := main_btn("SEGUIR", w, el)
	b1.pressed.connect(func(): resume.emit())
	row.add_child(b1)
	var b2 := ghost_btn("CONFIGURACIÓN", w)
	b2.pressed.connect(func(): settings.emit())
	row.add_child(b2)
	var b3 := ghost_btn("MENÚ", w)
	b3.pressed.connect(func(): quit_to_menu.emit())
	row.add_child(b3)
	v.add_child(row)
	return box


func refresh() -> void:
	for c in get_children():
		if c is CenterContainer:
			for k in c.get_children():
				k.queue_free()
			c.add_child(_box())


func _unhandled_input(e: InputEvent) -> void:
	if visible and e.is_action_pressed("ui_pause"):
		get_viewport().set_input_as_handled()
		resume.emit()
