class_name HUD
extends Control
## Interfaz en partida: vida, mana, estamina, dash, habilidades y mira.

const BAR_W := 320.0

var player: Player
var _hp: ColorRect
var _mana: ColorRect
var _stam: ColorRect
var _dash: ColorRect
var _hp_txt: Label
var _ab: Array[Label] = []
var _cross: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	add_child(box)

	_hp_txt = UIStyle.label("", 14, UIStyle.TEXT, UIStyle.head_font())
	box.add_child(_hp_txt)
	_hp = _bar(box, Color("d94a3d"), 14)
	_mana = _bar(box, Color("4aa3ff"), 8)
	_stam = _bar(box, Color("e8c77a"), 6)
	box.grow_vertical = Control.GROW_DIRECTION_BEGIN
	box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 28)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	for key in ["E", "F", "R", "SHIFT"]:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(86, 56)
		p.add_theme_stylebox_override("panel", UIStyle.box(UIStyle.PANEL))
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var k := UIStyle.label(key, 12, UIStyle.GOLD, UIStyle.head_font())
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(k)
		var n := UIStyle.label("", 12, UIStyle.TEXT)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(n)
		p.add_child(v)
		row.add_child(p)
		_ab.append(n)
		if key == "SHIFT":
			_dash = ColorRect.new()
			_dash.color = Color(0, 0, 0, 0.55)
			_dash.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_dash.set_anchors_preset(Control.PRESET_FULL_RECT)
			p.add_child(_dash)

	row.grow_vertical = Control.GROW_DIRECTION_BEGIN
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 28)

	_cross = Control.new()
	_cross.set_anchors_preset(Control.PRESET_CENTER)
	_cross.draw.connect(_draw_cross)
	_cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cross)


func _bar(parent: Control, col: Color, h: float) -> ColorRect:
	var bg := Panel.new()
	bg.custom_minimum_size = Vector2(BAR_W, h)
	bg.add_theme_stylebox_override("panel", UIStyle.box(Color(0, 0, 0, 0.55), Color(1, 1, 1, 0.1), 1, 3))
	parent.add_child(bg)
	var fg := ColorRect.new()
	fg.color = col
	fg.position = Vector2(1, 1)
	fg.size = Vector2(BAR_W - 2, h - 2)
	bg.add_child(fg)
	return fg


func _draw_cross() -> void:
	var c := Color(1, 1, 1, 0.8)
	_cross.draw_circle(Vector2.ZERO, 2.2, c)


func set_player(p: Player) -> void:
	player = p
	var el: Dictionary = Game.EL.get(p.el, Game.EL["luz"])
	var names: Array = el["ab"]
	for i in 3:
		_ab[i].text = str(names[i])
	_ab[3].text = "Dash"


func _process(_dt: float) -> void:
	if player == null:
		return
	_hp.size.x = (BAR_W - 2) * clampf(player.hp / player.max_hp, 0, 1)
	_mana.size.x = (BAR_W - 2) * clampf(player.mana / player.max_mana, 0, 1)
	_stam.size.x = (BAR_W - 2) * clampf(player.stam / 100.0, 0, 1)
	_hp_txt.text = "%s   %d / %d" % [str(Game.EL[player.el]["n"]).to_upper(), int(player.hp), int(player.max_hp)]
	if _dash:
		var k := clampf(player.dash_cd / maxf(0.01, player.dash_max), 0, 1)
		_dash.anchor_top = 1.0 - k
		_dash.offset_top = 0
