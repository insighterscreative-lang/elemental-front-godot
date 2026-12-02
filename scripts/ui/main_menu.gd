class_name MainMenu
extends Control
## Menu principal con estetica de juego: logo, elemento, arma, modo y JUGAR.

signal play_pressed
signal customize_pressed
signal settings_pressed
signal online_pressed
signal element_changed(el: String)
signal map_changed(m: String)

const TILE := Vector2(112, 52)
const GAP := 10

var _el_btns := {}
var _wp_btns := {}
var _md_btns := {}
var _mp_btns := {}
var _fc_btns := {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Degradado oscuro a la izquierda para que se lea el menu sobre la escena
	var shade := TextureRect.new()
	var gt := GradientTexture2D.new()
	var g := Gradient.new()
	g.set_color(0, Color(0.02, 0.02, 0.03, 0.92))
	g.set_color(1, Color(0.02, 0.02, 0.03, 0.0))
	gt.gradient = g
	gt.fill_from = Vector2(0, 0)
	gt.fill_to = Vector2(1, 0)
	gt.width = 256
	gt.height = 4
	shade.texture = gt
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	shade.custom_minimum_size = Vector2(900, 0)
	shade.size = Vector2(900, 0)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var root := VBoxContainer.new()
	root.position = Vector2(80, 40)
	root.add_theme_constant_override("separation", 16)
	add_child(root)

	var logo := TextureRect.new()
	logo.texture = load("res://assets/ui/logo.webp")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(_row_w(6), 120)
	root.add_child(logo)

	root.add_child(_section("ELEMENTO", _row(Game.EL_ORDER, _el_btns, func(k): return Game.EL[k]["n"], func(k): return Game.el_color(k), _on_el)))
	root.add_child(_section("ARMA", _row(Game.WP_ORDER, _wp_btns, func(k): return Game.WP_NAMES[k], func(_k): return UIStyle.GOLD, _on_wp)))
	root.add_child(_section("MAPA", _row(Game.MAPS.keys(), _mp_btns, func(k): return Game.MAPS[k], func(_k): return UIStyle.GOLD, _on_mp)))
	root.add_child(_section("FACCION EN OLEADAS", _row(Factions.ORDER, _fc_btns, func(k): return Factions.SHORT[k], func(_k): return UIStyle.GOLD, _on_fc)))
	root.add_child(_section("MODO", _row(Game.MODES.keys(), _md_btns, func(k): return Game.MODES[k], func(_k): return UIStyle.GOLD, _on_md)))

	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", GAP)
	var play := UIStyle.main_button("JUGAR", Vector2(_row_w(6), 66))
	play.pressed.connect(func(): play_pressed.emit())
	btns.add_child(play)
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", GAP)
	var hw := floorf((_row_w(6) - GAP * 3) / 4.0)
	var onl := UIStyle.ghost_button("EN LÍNEA", Vector2(hw, 46))
	onl.pressed.connect(func(): online_pressed.emit())
	row2.add_child(onl)
	var cust := UIStyle.ghost_button("PERSONALIZAR", Vector2(hw, 46))
	cust.pressed.connect(func(): customize_pressed.emit())
	row2.add_child(cust)
	var cfgb := UIStyle.ghost_button("CONFIGURACIÓN", Vector2(hw, 46))
	cfgb.pressed.connect(func(): settings_pressed.emit())
	row2.add_child(cfgb)
	var quit := UIStyle.ghost_button("SALIR", Vector2(hw, 46))
	quit.pressed.connect(func(): get_tree().quit())
	row2.add_child(quit)
	btns.add_child(row2)
	root.add_child(btns)

	var credit := UIStyle.label("Powered by Insighters", 13, Color(1, 1, 1, 0.35))
	add_child(credit)
	credit.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)

	_refresh()


func _row_w(n: int) -> float:
	return TILE.x * n + GAP * (n - 1)


func _section(title: String, content: Control) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.add_child(UIStyle.label(title, 13, UIStyle.GOLD, UIStyle.head_font()))
	v.add_child(content)
	return v


func _row(keys: Array, store: Dictionary, name_of: Callable, col_of: Callable, cb: Callable) -> GridContainer:
	var grid := GridContainer.new()
	grid.add_theme_constant_override("h_separation", GAP)
	grid.add_theme_constant_override("v_separation", GAP)
	# Todas las filas ocupan el mismo ancho: las fichas se reparten igual
	var n := keys.size()
	grid.columns = n
	var w := floorf((_row_w(6) - GAP * (n - 1)) / n)
	var longest := 0
	for k in keys:
		longest = maxi(longest, str(name_of.call(k)).length())
	var fs := 13 if n <= 6 and longest <= 10 else 11
	for k in keys:
		var b := UIStyle.tile(str(name_of.call(k)).to_upper(), col_of.call(k), Vector2(w, TILE.y), fs)
		b.clip_text = true
		if longest > 10:
			for sn in ["normal", "hover", "pressed", "hover_pressed"]:
				var sb := b.get_theme_stylebox(sn).duplicate() as StyleBoxFlat
				sb.content_margin_left = 2
				sb.content_margin_right = 2
				b.add_theme_stylebox_override(sn, sb)
		b.pressed.connect(cb.bind(k))
		store[k] = b
		grid.add_child(b)
	return grid


func _on_el(k: String) -> void:
	Game.sel_el = k
	Game.save_cfg()
	_refresh()
	element_changed.emit(k)


func _on_wp(k: String) -> void:
	Game.sel_wp = k
	Game.save_cfg()
	_refresh()


func _on_mp(k: String) -> void:
	Game.sel_map = k
	Game.save_cfg()
	_refresh()
	map_changed.emit(k)


func _on_fc(k: String) -> void:
	Game.sel_fac = k
	Game.save_cfg()
	_refresh()


func _on_md(k: String) -> void:
	Game.sel_mode = k
	Game.save_cfg()
	_refresh()


func _refresh() -> void:
	for k in _el_btns:
		(_el_btns[k] as Button).set_pressed_no_signal(k == Game.sel_el)
	for k in _wp_btns:
		(_wp_btns[k] as Button).set_pressed_no_signal(k == Game.sel_wp)
	for k in _mp_btns:
		(_mp_btns[k] as Button).set_pressed_no_signal(k == Game.sel_map)
	for k in _fc_btns:
		(_fc_btns[k] as Button).set_pressed_no_signal(k == Game.sel_fac)
	for k in _md_btns:
		(_md_btns[k] as Button).set_pressed_no_signal(k == Game.sel_mode)
