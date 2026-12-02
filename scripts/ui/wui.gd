class_name WUI
extends RefCounted
## Piezas del menu con el mismo estilo que la web: esquinas cortadas
## (clip-path), degradados, botones en paralelogramo y tarjetas.

const TXT := Color("ebe4d4")
const MUT := Color(1, 1, 1, 0.45)
const ICO := Color("d9ceb4")
const GOLD := Color("f2cf86")
const BG := Color("06070c")


static func cinzel(bold := true) -> FontFile:
	return UIStyle.font("cinzel-latin-800-normal.woff2" if bold else "cinzel-latin-700-normal.woff2")


static func inter(bold := true) -> FontFile:
	return UIStyle.font("inter-latin-800-normal.woff2" if bold else "inter-latin-600-normal.woff2")


static func lbl(text: String, size: int, col: Color, f: Font, spacing := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if spacing != 0:
		var fv := FontVariation.new()
		fv.base_font = f
		fv.spacing_glyph = spacing
		l.add_theme_font_override("font", fv)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


static func svg_tex(path: String) -> Texture2D:
	return load(path) as Texture2D


## Superficie con esquinas cortadas o forma de paralelogramo.
class Shape:
	extends Control
	var cut := 10.0
	var skew := 0.0  # desplazamiento del paralelogramo (seg4, botones)
	var top := Color(1, 1, 1, 0.06)
	var bottom := Color(1, 1, 1, 0.02)
	var btop := Color(1, 1, 1, 0.14)
	var bbot := Color(1, 1, 1, 0.03)
	var bw := 1.0
	var left_col := Color(0, 0, 0, 0)  # degradado horizontal opcional
	var right_col := Color(0, 0, 0, 0)
	var horiz := false

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func pts() -> PackedVector2Array:
		var w := size.x
		var h := size.y
		if skew > 0.0:
			return PackedVector2Array([Vector2(skew, 0), Vector2(w, 0), Vector2(w - skew, h), Vector2(0, h)])
		var c := minf(cut, minf(w, h) * 0.5)
		if c <= 0.0:
			return PackedVector2Array([Vector2(0, 0), Vector2(w, 0), Vector2(w, h), Vector2(0, h)])
		return PackedVector2Array([Vector2(c, 0), Vector2(w - c, 0), Vector2(w, c), Vector2(w, h - c), Vector2(w - c, h), Vector2(c, h), Vector2(0, h - c), Vector2(0, c)])

	func _draw() -> void:
		var p := pts()
		var cols := PackedColorArray()
		for v in p:
			if horiz:
				cols.append(left_col.lerp(right_col, v.x / maxf(1.0, size.x)))
			else:
				cols.append(top.lerp(bottom, v.y / maxf(1.0, size.y)))
		draw_polygon(p, cols)
		if bw > 0.0 and (btop.a > 0.0 or bbot.a > 0.0):
			var q := p.duplicate()
			q.append(p[0])
			var bc := PackedColorArray()
			for v in q:
				bc.append(btop.lerp(bbot, v.y / maxf(1.0, size.y)))
			draw_polyline_colors(q, bc, bw, true)


## Boton clicable hecho con una forma (tarjetas, filas, segmentos).
class Btn:
	extends Control
	signal pressed
	var shape: Shape
	var hover := false
	var on := false
	var locked := false
	var on_change: Callable

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		shape = Shape.new()
		shape.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(shape)
		mouse_entered.connect(func():
			hover = true
			_refresh())
		mouse_exited.connect(func():
			hover = false
			_refresh())

	func set_on(v: bool) -> void:
		on = v
		_refresh()

	func _refresh() -> void:
		if on_change.is_valid():
			on_change.call(self)
		shape.queue_redraw()

	func _gui_input(e: InputEvent) -> void:
		if locked:
			return
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			Sfx.play("pick", -10.0)
			pressed.emit()
			accept_event()


## Fila segmentada (seg4 de la web): opciones en paralelogramos.
static func seg(opts: Array, cur: int, w: float, accent: Color, cb: Callable) -> Control:
	var box := Control.new()
	box.custom_minimum_size = Vector2(w, 46)
	var bg := Shape.new()
	bg.skew = 8.0
	bg.top = Color(1, 1, 1, 0.05)
	bg.bottom = Color(1, 1, 1, 0.05)
	bg.bw = 0.0
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.add_child(bg)
	var n := opts.size()
	var gap := 6.0
	var bwid := (w - 8.0 - gap * (n - 1)) / n
	for i in n:
		var b := Btn.new()
		b.position = Vector2(4 + i * (bwid + gap), 4)
		b.size = Vector2(bwid, 38)
		b.shape.skew = 6.0
		b.shape.bw = 0.0
		var l := lbl(str(opts[i]), 13, MUT, inter(true), 1)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		b.add_child(l)
		b.on_change = func(x: Btn):
			var c := accent if x.on else (Color(1, 1, 1, 0.06) if x.hover else Color(0, 0, 0, 0))
			x.shape.top = c
			x.shape.bottom = c
			l.add_theme_color_override("font_color", Color("0a0a12") if x.on else (Color.WHITE if x.hover else Color(1, 1, 1, 0.6)))
		b.set_on(i == cur)
		b.pressed.connect(cb.bind(i))
		box.add_child(b)
	return box
