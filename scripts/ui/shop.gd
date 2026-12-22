class_name Shop
extends Control
## Tienda entre oleadas (SHOP de la web): orbes, 4 ofertas, pocion,
## cambiar ofertas y tiempo limite de 45 segundos.

signal closed

const RAR := [
	{"n": "COMUN", "c": Color("b9c2d6"), "p": 8},
	{"n": "RARA", "c": Color("6fb8ff"), "p": 16},
	{"n": "LEGENDARIA", "c": Color("ffc04a"), "p": 30},
	{"n": "BENDICION", "c": Color("9affc0"), "p": 6},
]
const POOL := [
	{"id": "filo", "r": 0, "n": "Filo", "d": "+6% dano del arma", "m": {"dmg": 0.06}},
	{"id": "poder", "r": 0, "n": "Poder", "d": "+8% dano de habilidades", "m": {"ab": 0.08}},
	{"id": "vigor", "r": 0, "n": "Vigor", "d": "+10% vida maxima", "hp": 0.1},
	{"id": "temple", "r": 0, "n": "Temple", "d": "-5% dano recibido", "m": {"def": 0.05}},
	{"id": "ritmo", "r": 0, "n": "Ritmo", "d": "+5% velocidad de ataque", "m": {"as": 0.05}},
	{"id": "foco", "r": 0, "n": "Foco", "d": "-6% recarga de habilidades", "m": {"cd": 0.06}},
	{"id": "vol", "r": 0, "n": "Voluntad", "d": "+10% carga de definitiva", "m": {"ult": 0.1}},
	{"id": "filo2", "r": 1, "n": "Acero templado", "d": "+12% dano del arma", "m": {"dmg": 0.12}},
	{"id": "vigor2", "r": 1, "n": "Corazon fuerte", "d": "+20% vida maxima", "hp": 0.2},
	{"id": "temple2", "r": 1, "n": "Coraza", "d": "-10% dano recibido", "m": {"def": 0.1}},
	{"id": "foco2", "r": 1, "n": "Mente clara", "d": "-12% recarga de habilidades", "m": {"cd": 0.12}},
	{"id": "sed", "r": 1, "n": "Sed de batalla", "d": "+25% dano bajo 40% de vida", "m": {"low": 0.25}},
	{"id": "rev", "r": 2, "n": "Segunda oportunidad", "d": "Revives una vez con 35% de vida", "rev": 1},
	{"id": "maes", "r": 2, "n": "Maestria", "d": "+20% dano de arma y habilidades", "m": {"dmg": 0.2, "ab": 0.2}},
	{"id": "coloso", "r": 2, "n": "Coloso", "d": "+35% vida maxima y -8% dano recibido", "hp": 0.35, "m": {"def": 0.08}},
	{"id": "b_fur", "r": 3, "n": "Furia", "d": "+25% dano en la proxima oleada", "bl": "fur"},
	{"id": "b_muro", "r": 3, "n": "Muro", "d": "-20% dano recibido en la proxima oleada", "bl": "muro"},
	{"id": "b_deb", "r": 3, "n": "Debilitar", "d": "Enemigos de la proxima oleada con 15% menos vida", "bl": "deb"},
]

var game
var orbs := 0
var m := {"dmg": 0.0, "ab": 0.0, "def": 0.0, "as": 0.0, "cd": 0.0, "ult": 0.0, "low": 0.0}
var rev := 0
var bl := {}   # bendiciones activas en esta oleada
var nbl := {}  # compradas para la proxima
var rr := 0
var t := 0.0
var offers: Array = []
var _box: VBoxContainer
var _orbs_l: Label
var _time_l: Label
var _cards: HBoxContainer
var _pot: Button
var _rr: Button


func reset() -> void:
	orbs = 0
	for k in m:
		m[k] = 0.0
	rev = 0
	bl = {}
	nbl = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.02, 0.03, 0.78)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 18)
	center.add_child(_box)
	var top := HBoxContainer.new()
	top.custom_minimum_size = Vector2(1000, 50)
	var title := UIStyle.label("TIENDA", 36, UIStyle.TEXT, UIStyle.title_font())
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title)
	_orbs_l = UIStyle.label("", 22, UIStyle.GOLD, UIStyle.title_font())
	_orbs_l.custom_minimum_size = Vector2(220, 0)
	_orbs_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_orbs_l)
	_time_l = UIStyle.label("", 22, UIStyle.TEXT, UIStyle.title_font())
	_time_l.custom_minimum_size = Vector2(120, 0)
	_time_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.add_child(_time_l)
	_box.add_child(top)
	_cards = HBoxContainer.new()
	_cards.add_theme_constant_override("separation", 16)
	_box.add_child(_cards)
	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 16)
	_pot = UIStyle.ghost_button("", Vector2(322, 52))
	_pot.pressed.connect(_buy_potion)
	bottom.add_child(_pot)
	_rr = UIStyle.ghost_button("", Vector2(322, 52))
	_rr.pressed.connect(_reroll)
	bottom.add_child(_rr)
	var go := UIStyle.main_button("SIGUIENTE OLEADA", Vector2(324, 52))
	go.add_theme_font_size_override("font_size", 18)
	go.pressed.connect(close)
	bottom.add_child(go)
	_box.add_child(bottom)


func k() -> float:
	return 1.0 + 0.3 * maxf(0.0, game.wave - 1)


func price(r: int) -> int:
	return int(round(float(RAR[r]["p"]) * k()))


func open() -> void:
	if game.has_method("corpses_clear"):
		game.corpses_clear()
	var it := mini(int(orbs * 0.05), 2 + game.wave / 3)
	orbs += maxi(0, it)
	rr = 0
	t = 45.0
	_offers()
	_render()
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close() -> void:
	if not visible:
		return
	visible = false
	bl = nbl
	nbl = {}
	closed.emit()


func _offers() -> void:
	offers.clear()
	var used := {}
	var leg := 0.1 if game.wave >= 6 else 0.0
	var rar := 0.3 if game.wave >= 3 else 0.0
	for i in (0 if game.get("c2") != null else 2):
		var x0 := randf()
		var r0 := 2 if x0 < leg else (1 if x0 < leg + rar else 0)
		var o0 = null
		for tries in 8:
			o0 = game.powers.offer(game.player.el, 0 if tries > 4 else r0)
			if o0 != null and not used.has(o0["id"]):
				break
		if o0 != null and not used.has(o0["id"]):
			used[o0["id"]] = true
			offers.append({"o": o0, "sold": false})
	for i in 4 - offers.size():
		var x := randf()
		var r := 2 if x < leg else (1 if x < leg + rar else (3 if x < leg + rar + 0.18 else 0))
		var pool := POOL.filter(func(o): return int(o["r"]) == r and not used.has(o["id"]))
		if pool.is_empty():
			pool = POOL.filter(func(o): return not used.has(o["id"]))
		var o: Dictionary = pool[randi() % pool.size()]
		used[o["id"]] = true
		offers.append({"o": o, "sold": false})


func _render() -> void:
	for c in _cards.get_children():
		c.queue_free()
	_orbs_l.text = "%d ORBES" % orbs
	for i in offers.size():
		var of: Dictionary = offers[i]
		var o: Dictionary = of["o"]
		var r: Dictionary = RAR[int(o["r"])]
		var b := Button.new()
		b.custom_minimum_size = Vector2(238, 220)
		b.focus_mode = Control.FOCUS_NONE
		b.disabled = of["sold"]
		var col: Color = r["c"]
		b.add_theme_stylebox_override("normal", UIStyle.box(Color(0.06, 0.065, 0.08, 0.92), col.darkened(0.3), 1, 8))
		b.add_theme_stylebox_override("hover", UIStyle.box(Color(0.1, 0.105, 0.12, 0.95), col, 2, 8))
		b.add_theme_stylebox_override("pressed", UIStyle.box(Color(0.12, 0.12, 0.14, 0.95), col, 2, 8))
		b.add_theme_stylebox_override("disabled", UIStyle.box(Color(0.04, 0.04, 0.05, 0.6), Color(1, 1, 1, 0.05), 1, 8))
		b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
		var v := VBoxContainer.new()
		v.set_anchors_preset(Control.PRESET_FULL_RECT)
		v.offset_left = 14
		v.offset_right = -14
		v.offset_top = 14
		v.offset_bottom = -14
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation", 8)
		var rl := UIStyle.label(r["n"], 11, col, UIStyle.head_font())
		v.add_child(rl)
		var nl := UIStyle.label(str(o["n"]).to_upper(), 18, UIStyle.TEXT, UIStyle.title_font())
		nl.autowrap_mode = TextServer.AUTOWRAP_WORD
		v.add_child(nl)
		var dl := UIStyle.label(o["d"], 14, UIStyle.DIM)
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD
		dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		v.add_child(dl)
		var pl := UIStyle.label("VENDIDO" if of["sold"] else "%d ORBES" % price(int(o["r"])), 15, UIStyle.GOLD, UIStyle.head_font())
		v.add_child(pl)
		b.add_child(v)
		b.pressed.connect(_buy.bind(i))
		_cards.add_child(b)
	_pot.text = "POCION  %d" % int(round(5 * k()))
	_rr.text = "CAMBIAR OFERTAS  %d" % int(round((2 + rr * 2) * maxf(1.0, k() * 0.6)))


func _buy(i: int) -> void:
	var of: Dictionary = offers[i]
	if of["sold"]:
		return
	var o: Dictionary = of["o"]
	var pr := price(int(o["r"]))
	if orbs < pr:
		Sfx.play("block")
		return
	orbs -= pr
	of["sold"] = true
	if o.has("m"):
		for key in o["m"]:
			m[key] = float(m[key]) + float(o["m"][key])
	if o.has("hp"):
		var add: float = round(Fighter.DUEL_HP * float(o["hp"]))
		if game.get("c2") != null:
			add = round(Combate2.VIDA * float(o["hp"]))
			game.c2.P.hp_max += add
			game.c2.P.hp = minf(game.c2.P.hp_max, game.c2.P.hp + add)
		game.player.max_hp += add
		game.player.hp = minf(game.player.max_hp, game.player.hp + add)
	if o.has("rev"):
		rev += 1
	if o.has("bl"):
		nbl[o["bl"]] = true
	if o.has("pid"):
		game.powers.learn(o["pid"], int(o["lv"]))
	Sfx.play("chime")
	_render()


func _buy_potion() -> void:
	var c := int(round(5 * k()))
	if game.get("c2") != null:
		var F = game.c2.P
		if orbs < c or F.hp >= F.hp_max:
			return
		orbs -= c
		F.hp = minf(F.hp_max, F.hp + F.hp_max * 0.25)
		Sfx.play("chime")
		_render()
		return
	var p: Player = game.player
	if orbs < c or p.hp >= p.max_hp:
		return
	orbs -= c
	p.heal(p.max_hp * 0.25)
	Sfx.play("chime")
	_render()


func _reroll() -> void:
	var c := int(round((2 + rr * 2) * maxf(1.0, k() * 0.6)))
	if orbs < c:
		return
	orbs -= c
	rr += 1
	_offers()
	Sfx.play("pick")
	_render()


func _process(dt: float) -> void:
	if not visible:
		return
	t -= dt
	_time_l.text = str(maxi(0, int(ceil(t))))
	if t <= 0.0:
		close()
