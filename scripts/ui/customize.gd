class_name Customize
extends Control
## PERSONALIZAR (pCust de la web): por elemento eliges la baraja activa,
## las tres habilidades (E, F y definitiva) entre cuatro opciones cada una
## y las cartas de los cinco pilares con un maximo de 15 puntos.

signal closed

const W := 1180.0
const GAP := 10.0
const KEYS := ["E", "F", "R"]
const SLOT_N := ["HABILIDAD 1", "HABILIDAD 2", "DEFINITIVA"]

var el := "luz"
var _body: VBoxContainer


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


func open(e: String) -> void:
	el = e
	visible = true
	_build()


func _tw(n: int) -> float:
	return floorf((W - GAP * (n - 1)) / n)


func _grid(n: int) -> GridContainer:
	var g := GridContainer.new()
	g.columns = n
	g.add_theme_constant_override("h_separation", int(GAP))
	g.add_theme_constant_override("v_separation", int(GAP))
	return g


func _head(t: String, right := "") -> HBoxContainer:
	var h := HBoxContainer.new()
	var l := UIStyle.label(t, 13, UIStyle.GOLD, UIStyle.head_font())
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	if right != "":
		h.add_child(UIStyle.label(right, 13, UIStyle.TEXT, UIStyle.head_font()))
	return h


func _build() -> void:
	for c in _body.get_children():
		c.queue_free()
	var C := Game.cust_of(el)
	var D: Dictionary = Game.deck_of(el)
	var col := Game.el_color(el)
	# Titulo y volver
	var top := HBoxContainer.new()
	var t := UIStyle.label("PERSONALIZAR", 34, UIStyle.TEXT, UIStyle.title_font())
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	var back := UIStyle.ghost_button("VOLVER", Vector2(_tw(6), 46))
	back.pressed.connect(func():
		visible = false
		Game.save_cfg()
		closed.emit())
	top.add_child(back)
	_body.add_child(top)
	# Elementos
	var ge := _grid(6)
	for k in Game.EL_ORDER:
		var b := UIStyle.tile(str(Game.EL[k]["n"]).to_upper(), Game.el_color(k), Vector2(_tw(6), 48), 13)
		b.set_pressed_no_signal(k == el)
		b.pressed.connect(func():
			el = k
			_build())
		ge.add_child(b)
	_body.add_child(ge)
	# Barajas
	_body.add_child(_head("BARAJAS"))
	var gd := _grid(6)
	var decks: Array = C["decks"]
	for i in decks.size():
		var dk: Dictionary = decks[i]
		var empty: bool = dk.get("e", false)
		var b := UIStyle.tile("NUEVA" if empty else str(dk["n"]), col, Vector2(_tw(6), 48), 13)
		b.set_pressed_no_signal(i == int(C["dk"]) and not empty)
		b.pressed.connect(func():
			if empty:
				decks[i] = {"n": "BARAJA %d" % (i + 1), "ab": [0, 0, 0], "cards": {}, "e": false}
			C["dk"] = i
			Game.save_cfg()
			Sfx.play("magic")
			_build())
		gd.add_child(b)
	_body.add_child(gd)
	# Habilidades
	var ab: Array = D["ab"]
	for i in 3:
		_body.add_child(_head("%s  (%s)" % [SLOT_N[i], KEYS[i]]))
		var g := _grid(4)
		for j in 4:
			var info: Array = AbKit.DESC[el][i][j]
			var b := UIStyle.tile(str(AbKit.OPT[el][i][j]).to_upper(), col, Vector2(_tw(4), 48), 13)
			b.tooltip_text = "%s\n%s" % [info[0], info[1]]
			b.set_pressed_no_signal(int(ab[i]) == j)
			b.pressed.connect(func():
				ab[i] = j
				Game.save_cfg()
				Sfx.play("magic")
				_build())
			g.add_child(b)
		_body.add_child(g)
	# Cartas
	var cards: Dictionary = D["cards"]
	_body.add_child(_head("CARTAS", "%d / 15" % Game.deck_pts(D)))
	var gc := _grid(5)
	for pi in Game.PIL:
		var colv := VBoxContainer.new()
		colv.add_theme_constant_override("separation", int(GAP))
		var ci := Game.PIL.find(pi)
		colv.add_child(UIStyle.label(Game.PIL_N[ci], 12, UIStyle.DIM, UIStyle.head_font()))
		var sel: Array = cards.get(pi, [])
		for c in Game.cards_of(pi, el):
			var on := sel.size() >= 2 and str(sel[0]) == str(c[0])
			var lv := int(sel[1]) if on else 1
			var b := UIStyle.tile(str(c[1]).to_upper(), col, Vector2(_tw(5), 40), 12)
			b.tooltip_text = Game.card_text(c, lv)
			b.set_pressed_no_signal(on)
			b.pressed.connect(func():
				if on:
					cards.erase(pi)
				else:
					var used := Game.deck_pts(D) - (int(sel[1]) if sel.size() >= 2 else 0)
					var nl := (int(sel[1]) if sel.size() >= 2 else 1)
					nl = mini(nl, 15 - used)
					if nl <= 0:
						Sfx.play("pick", -6.0)
						_build()
						return
					cards[pi] = [c[0], nl]
				Game.save_cfg()
				Sfx.play("zap", -6.0)
				_build())
			colv.add_child(b)
		# Nivel de la carta del pilar
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", int(GAP))
		var lw := floorf((_tw(5) - GAP * 2) / 3.0)
		var minus := UIStyle.ghost_button("−", Vector2(lw, 36))
		var lvl := UIStyle.label("NV %d" % (int(sel[1]) if sel.size() >= 2 else 0), 14, UIStyle.TEXT, UIStyle.head_font())
		lvl.custom_minimum_size = Vector2(lw, 36)
		lvl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lvl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var plus := UIStyle.ghost_button("+", Vector2(lw, 36))
		minus.disabled = sel.size() < 2
		plus.disabled = sel.size() < 2 or int(sel[1]) >= 5 or Game.deck_pts(D) >= 15
		minus.pressed.connect(func():
			sel[1] = int(sel[1]) - 1
			if int(sel[1]) <= 0:
				cards.erase(pi)
			Game.save_cfg()
			_build())
		plus.pressed.connect(func():
			sel[1] = int(sel[1]) + 1
			Game.save_cfg()
			_build())
		row.add_child(minus)
		row.add_child(lvl)
		row.add_child(plus)
		colv.add_child(row)
		gc.add_child(colv)
	_body.add_child(gc)
