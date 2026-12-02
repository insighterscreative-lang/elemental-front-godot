class_name UIStyle
extends RefCounted
## Estilos compartidos de la interfaz (fuentes Cinzel e Inter, como en la web).

const GOLD := Color("e8c77a")
const TEXT := Color("f2ece0")
const DIM := Color("9a958c")
const PANEL := Color(0.04, 0.045, 0.06, 0.78)

static var _f := {}


static func font(name: String) -> FontFile:
	name = name.trim_suffix(".woff2")
	if not _f.has(name):
		_f[name] = load("res://assets/fonts/%s.woff2" % name)
	return _f[name]


static func title_font() -> FontFile:
	return font("cinzel-latin-800-normal")


static func head_font() -> FontFile:
	return font("cinzel-latin-700-normal")


static func body_font() -> FontFile:
	return font("inter-latin-600-normal")


static func label(text: String, size := 16, col := TEXT, f: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", f if f else body_font())
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


static func box(bg: Color, border := Color(1, 1, 1, 0.08), bw := 1, radius := 6) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	s.anti_aliasing = true
	return s


## Boton tipo "ficha" de menu de juego.
static func tile(text: String, accent: Color, size := Vector2(120, 54), fsize := 15) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.toggle_mode = true
	b.add_theme_font_override("font", head_font())
	b.add_theme_font_size_override("font_size", fsize)
	b.add_theme_color_override("font_color", DIM)
	b.add_theme_color_override("font_hover_color", TEXT)
	b.add_theme_color_override("font_pressed_color", accent.lightened(0.25))
	b.add_theme_color_override("font_hover_pressed_color", accent.lightened(0.35))
	b.add_theme_stylebox_override("normal", box(Color(0.06, 0.065, 0.08, 0.82)))
	b.add_theme_stylebox_override("hover", box(Color(0.1, 0.105, 0.12, 0.9), Color(1, 1, 1, 0.22)))
	var p := box(Color(accent.r * 0.18, accent.g * 0.18, accent.b * 0.18, 0.92), accent, 2)
	b.add_theme_stylebox_override("pressed", p)
	b.add_theme_stylebox_override("hover_pressed", p)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


## Boton principal (JUGAR).
static func main_button(text: String, size := Vector2(300, 64)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", title_font())
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", Color("1a1206"))
	b.add_theme_color_override("font_hover_color", Color("1a1206"))
	b.add_theme_color_override("font_pressed_color", Color("1a1206"))
	b.add_theme_stylebox_override("normal", box(GOLD, GOLD.lightened(0.3), 1, 6))
	b.add_theme_stylebox_override("hover", box(GOLD.lightened(0.15), Color.WHITE, 1, 6))
	b.add_theme_stylebox_override("pressed", box(GOLD.darkened(0.15), GOLD, 1, 6))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b


## Boton secundario (SALIR, VOLVER...).
static func ghost_button(text: String, size := Vector2(300, 46)) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", head_font())
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", DIM)
	b.add_theme_color_override("font_hover_color", TEXT)
	b.add_theme_stylebox_override("normal", box(Color(0.05, 0.055, 0.07, 0.7)))
	b.add_theme_stylebox_override("hover", box(Color(0.1, 0.105, 0.12, 0.85), Color(1, 1, 1, 0.25)))
	b.add_theme_stylebox_override("pressed", box(Color(0.12, 0.12, 0.14, 0.9)))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	return b
