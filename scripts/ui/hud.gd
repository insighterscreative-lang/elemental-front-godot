class_name HUD
extends Control
## Interfaz en partida: vida, mana, estamina, dash, habilidades y mira.

const BAR_W := 320.0

var player: Player
var _hp: ColorRect
var _mana: ColorRect
var _stam: ColorRect
var _guard: ColorRect
var _dash_p: PanelContainer
var _hp_txt: Label
var _ab: Array[Label] = []
var _cross: Control
var _box: VBoxContainer
var _wave: Label
var _score: Label
var _ban: VBoxContainer
var _ban_t: Label
var _ban_s: Label
var _ban_time := 0.0
var _boss: VBoxContainer
var _boss_n: Label
var _boss_fg: ColorRect
const BOSS_W := 620.0
var _row: HBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	var box := VBoxContainer.new()
	_box = box
	box.add_theme_constant_override("separation", 6)
	add_child(box)

	_hp_txt = UIStyle.label("", 14, UIStyle.TEXT, UIStyle.head_font())
	box.add_child(_hp_txt)
	_hp = _bar(box, Color("d94a3d"), 14)
	_mana = _bar(box, Color("4aa3ff"), 8)
	_stam = _bar(box, Color("e8c77a"), 6)
	_guard = _bar(box, Color("bfe6ff"), 6)

	var row := HBoxContainer.new()
	_row = row
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	for key in ["E", "F", "R", "C", "SHIFT"]:
		var p := PanelContainer.new()
		p.custom_minimum_size = Vector2(132, 56)
		p.add_theme_stylebox_override("panel", UIStyle.box(UIStyle.PANEL))
		var v := VBoxContainer.new()
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		var k := UIStyle.label(key, 12, UIStyle.GOLD, UIStyle.head_font())
		k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(k)
		var n := UIStyle.label("", 12, UIStyle.TEXT)
		n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n.clip_text = true
		n.custom_minimum_size = Vector2(116, 0)
		v.add_child(n)
		p.add_child(v)
		row.add_child(p)
		_ab.append(n)
		if key == "SHIFT":
			_dash_p = p


	_wave = UIStyle.label("", 22, UIStyle.TEXT, UIStyle.title_font())
	_wave.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_wave)
	_score = UIStyle.label("", 15, UIStyle.GOLD, UIStyle.head_font())
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_score)
	_ban = VBoxContainer.new()
	_ban.alignment = BoxContainer.ALIGNMENT_CENTER
	_ban_t = UIStyle.label("", 54, UIStyle.TEXT, UIStyle.title_font())
	_ban_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ban_t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_ban_t.add_theme_constant_override("outline_size", 10)
	_ban_s = UIStyle.label("", 18, UIStyle.GOLD, UIStyle.head_font())
	_ban_s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ban.add_child(_ban_t)
	_ban.add_child(_ban_s)
	_ban.modulate.a = 0.0
	add_child(_ban)

	_boss = VBoxContainer.new()
	_boss.add_theme_constant_override("separation", 4)
	_boss_n = UIStyle.label("", 16, UIStyle.TEXT, UIStyle.title_font())
	_boss_n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss.add_child(_boss_n)
	var bbg := Panel.new()
	bbg.custom_minimum_size = Vector2(BOSS_W, 12)
	bbg.add_theme_stylebox_override("panel", UIStyle.box(Color(0, 0, 0, 0.6), Color(1, 1, 1, 0.12), 1, 3))
	_boss.add_child(bbg)
	_boss_fg = ColorRect.new()
	_boss_fg.color = Color("d94a3d")
	_boss_fg.position = Vector2(1, 1)
	_boss_fg.size = Vector2(BOSS_W - 2, 10)
	bbg.add_child(_boss_fg)
	_boss.visible = false
	add_child(_boss)

	_cross = Control.new()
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
	var names: Array = [AbKit.name_of(p.el, 0), AbKit.name_of(p.el, 1), AbKit.name_of(p.el, 2)]
	for i in 3:
		_ab[i].text = str(names[i])
	_ab[3].text = "Carga"
	_ab[4].text = "Dash"


func _layout() -> void:
	var vs := get_viewport_rect().size
	_box.reset_size()
	_row.reset_size()
	_box.position = Vector2(28, vs.y - _box.size.y - 28)
	_row.position = Vector2((vs.x - _row.size.x) * 0.5, vs.y - _row.size.y - 28)
	_cross.position = vs * 0.5
	_wave.size = Vector2(400, 30)
	_wave.position = Vector2((vs.x - 400) * 0.5, 22)
	_score.size = Vector2(400, 22)
	_score.position = Vector2((vs.x - 400) * 0.5, 56)
	_boss.reset_size()
	_boss.position = Vector2((vs.x - BOSS_W) * 0.5, 84)
	_ban.size = Vector2(vs.x, 120)
	_ban.position = Vector2(0, vs.y * 0.26)
	_cross.queue_redraw()


func set_boss(n: String, frac: float) -> void:
	_boss.visible = n != ""
	_boss_n.text = n
	_boss_fg.size.x = (BOSS_W - 2) * clampf(frac, 0.0, 1.0)


func set_wave(w: String, sc: String) -> void:
	_wave.text = w
	_score.text = sc


func banner(t: String, sub: String) -> void:
	_ban_t.text = t
	_ban_s.text = sub
	_ban_time = 2.6


var _fps: Label


func _process(_dt: float) -> void:
	_layout()
	if int(Game.cfg.get("fp", 0)) == 1:
		if _fps == null:
			_fps = UIStyle.label("", 13, UIStyle.GOLD, UIStyle.head_font())
			_fps.position = Vector2(16, 12)
			add_child(_fps)
		_fps.visible = true
		_fps.text = "%d FPS" % Engine.get_frames_per_second()
	elif _fps:
		_fps.visible = false
	_ban_time -= _dt
	_ban.modulate.a = clampf(minf(_ban_time / 0.5, (2.6 - _ban_time) / 0.25), 0.0, 1.0)
	if player == null:
		return
	_hp.size.x = (BAR_W - 2) * clampf(player.hp / player.max_hp, 0, 1)
	_mana.size.x = (BAR_W - 2) * clampf(player.mana / player.max_mana, 0, 1)
	_stam.size.x = (BAR_W - 2) * clampf(player.stam / 100.0, 0, 1)
	_guard.size.x = (BAR_W - 2) * clampf(player.guard / 100.0, 0, 1)
	_guard.color = Color("ff9a5a") if player.guard_broken_t > 0.0 else Color("bfe6ff")
	_hp_txt.text = "%s   %d / %d" % [str(Game.EL[player.el]["n"]).to_upper(), int(player.hp), int(player.max_hp)]
	var keys := ["q", "e"]
	for i in 2:
		var cdv: float = player.cds[keys[i]]
		var nm: String = AbKit.name_of(player.el, i)
		_ab[i].text = nm if cdv <= 0.0 else "%.1f" % cdv
		(_ab[i].get_parent().get_parent() as Control).modulate.a = 1.0 if cdv <= 0.0 else 0.55
	var ur := player.ult >= 100.0
	_ab[2].text = AbKit.name_of(player.el, 2) if ur else "%d%%" % int(player.ult)
	(_ab[2].get_parent().get_parent() as Control).modulate.a = 1.0 if ur else 0.55
	if player.imbue_t > 0.0:
		_ab[3].text = "%.1f s" % player.imbue_t
		(_ab[3].get_parent().get_parent() as Control).modulate.a = 1.0
	elif player.imb_cd > 0.0:
		_ab[3].text = "%.1f" % player.imb_cd
		(_ab[3].get_parent().get_parent() as Control).modulate.a = 0.55
	else:
		_ab[3].text = "Carga"
		(_ab[3].get_parent().get_parent() as Control).modulate.a = 1.0
	if _dash_p:
		var k := clampf(player.dash_cd / maxf(0.01, player.dash_max), 0, 1)
		_dash_p.modulate.a = 1.0 - k * 0.65
