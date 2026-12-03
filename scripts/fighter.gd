class_name Fighter
extends Node3D
## Luchador controlado por la IA (duelos y entrenamiento).
## Basado en spawnFighter y humanAI de la web: se acerca, rodea, ataca en
## combo, bloquea cuando el rival ataca, esquiva con dash y usa habilidades.

const DUEL_HP := 1600.0

var game
var el := "fuego"
var weapon := "espada"
var def := {"hp": DUEL_HP, "speed": 6.4, "radius": 0.45, "height": 1.8, "kind": "fighter", "score": 40, "glow": Color.WHITE}
var hp := DUEL_HP
var max_hp := DUEL_HP
var alive := true
var done := false
var passive := false  # entrenamiento: no ataca
var dmg_k := 1.0
var wp_model := ""
var unit_name := ""
var is_boss := false
var yaw := 0.0
var vel := Vector3.ZERO
var kb := Vector3.ZERO
## Torre del Bastion donde esta parado (arqueros de la horda)
var perch := {}
var vy := 0.0
var air := false
var stun := 0.0
var slow := 0.0
var mark := 0.0
var burn := 0.0
var burn_dps := 0.0
var burn_tick := 0.5
var guard_t := 0.0
var atk := {}
var combo := 0
var combo_t := 0.0
var think := 0.0
var strafe := 1.0
var fac := ""
var react_s := 0.3  # tiempo de reaccion (style.react de la web)
var guard_tt := 0.2  # tendencia a bloquear (TT.guard de la web)
var dodge_tt := 0.35
var pat: Array = []
var retreat_t := 0.0
var _seen_atk = null
var _react_t := -1.0
var _blk_hit := -9.0
var _blk_k := 0
var _tok_t := -99.0
var _tok_by := 0.0
var next_atk := 0.0
var _orb := 1.0
var _orb_t := 0.0
var slot_a := NAN  # angulo de su puesto alrededor del jugador (surSlots)
var strafe_t := 1.5
var dash := {}
var dash_cd := 2.0
var abil_cd := 4.0
var sx := {}
var root_t := 0.0
var launch_v := Vector3.ZERO
var launch_t := 0.0
var poison := 0.0
var poison_tick := 0.5
var stam := 100.0
var ab := [0, 0, 0]
var net_ghost := false
## Cooperativo: enemigo que mueve el anfitrion (rem) e id compartido (uid)
var rem := false
var uid := 0
var uk := ""
var gen := false
var net_tp := Vector3.ZERO
var net_tyaw := 0.0
var net_pose := ""
var guard := 100.0
var guard_delay := 0.0
var guard_broken_t := 0.0
var cd_q := 3.0
var cd_e := 6.0
var ult_t := 22.0
var death_t := 0.0
var flash := 0.0
var model: CharacterModel
var _bar: MeshInstance3D
var _bar_bg: MeshInstance3D


func setup(g, element: String, wp: String, at: Vector3) -> void:
	game = g
	el = element
	weapon = wp
	def["glow"] = Game.el_color(el)
	position = at
	model = CharacterModel.new()
	add_child(model)
	model.setup("rayog" if el == "rayo" else el)
	model.set_weapon(weapon, el)
	_finish_setup()


## Tropa de una faccion (spawnTroop de la web).
func setup_troop(g, key: String, wave: int, at: Vector3, force := {}) -> void:
	game = g
	var u := Factions.troop(key, wave)
	uk = str(u.get("uk", key))
	var els: Array = u["els"]
	el = str(els[randi() % els.size()]) if els.size() > 0 else str(u["el"])
	if el == "magia":
		el = "luz"
	if force.has("el") and Game.EL.has(str(force["el"])):
		el = str(force["el"])
	var wps: Array = u["wp"]
	var w := str(wps[randi() % wps.size()])
	if force.has("wp") and str(force["wp"]) != "":
		w = str(force["wp"])
	wp_model = w
	weapon = {"hacha": "espada", "baculo": "arco"}.get(w, w)
	fac = Game.sel_fac
	var r: String = u["r"]
	is_boss = r == "jefe"
	unit_name = str(u["n"])
	hp = float(u["hp"]) * (1.0 + (wave - 1) * 0.08)
	max_hp = hp
	dmg_k = {"tropa": 0.45, "arquero": 0.5, "apoyo": 0.5, "elite": 0.7, "jefe": 0.9}.get(r, 0.5)
	def["speed"] = 5.2 if r != "elite" else 4.6
	def["score"] = {"tropa": 10, "arquero": 12, "apoyo": 15, "elite": 35, "jefe": 300}.get(r, 10)
	def["glow"] = Game.el_color(el)
	position = at
	model = CharacterModel.new()
	add_child(model)
	model.setup("race_" + str(u["mk"]))
	model.scale = Vector3.ONE * float(u["sc"])
	# Armas del paquete segun el bando (wpkUpgrade, wpkLuc, wpkName, bowRace de la web)
	var fk := uk.split(".")[0] if "." in uk else uk
	var mk := str(u["mk"])
	var luc := not fk.begins_with("s_") and (fk.begins_with("l_") or fk in ["horda", "demonios"] or mk.begins_with("l_") or mk.begins_with("horda") or mk.begins_with("demon") or mk.begins_with("orco") or mk.begins_with("duende") or mk.begins_with("ogro"))
	var dw := "s_ena" in mk or "enano" in mk
	match w:
		"hacha", "espada":
			model.set_weapon("hacha_luc" if luc else ("hacha_ena" if dw else "hacha"), el)
		"martillo":
			model.set_weapon("martillo_luc" if luc else ("martillo_ena" if dw else "martillo"), el)
		"lanza":
			model.set_weapon("lanza_orco" if luc else "lanza", el)
		"dagas":
			model.set_weapon("dagas_luc" if luc else "dagas", el)
		"baculo":
			model.set_weapon("baculo", el)
		"arco":
			var race := "elfo" if ("elf" in fk or "elf" in mk) else ("horda" if luc else "humano")
			model.set_bow(race, not (mk in ["orco_arquero", "duende_arquero"]))
	_finish_setup()


## Soldado del asedio que se vuelve luchador completo al acercarse (sgPromote, spawnTroop, sgSimple)
var sg_type := ""
var ext_ai := false  # el asedio maneja su pelea (parejas en su circulo)
var no_ab := false
const SG_WP := {"sw": "espada", "sp": "lanza", "ax": "hacha", "cl": "martillo", "bow": "arco", "st": "arco"}


func setup_siege(g, type: String, at: Vector3, yaw0: float, hp0: float, dk: float) -> void:
	game = g
	sg_type = type
	no_ab = true
	var U: Dictionary = Siege.SU.get(type, {})
	var vk: Array = Siege.VIS.get(type, ["race_soldado", "espada", "luz"])
	el = str(vk[2]) if str(vk[2]) != "" else ("fuego" if int(U.get("t", 1)) == 1 else "luz")
	var w: String = SG_WP.get(str(U.get("w", "sw")), "espada")
	wp_model = w
	weapon = {"hacha": "espada"}.get(w, w)
	is_boss = false
	unit_name = ""
	hp = hp0
	max_hp = hp0
	dmg_k = dk
	def["speed"] = 5.2
	def["score"] = 10
	def["glow"] = Game.el_color(el)
	position = at
	yaw = yaw0
	model = CharacterModel.new()
	add_child(model)
	model.setup(str(vk[0]))
	model.scale = Vector3.ONE * float(U.get("sc", 1.0)) * float(Siege.VIS_SC.get(str(vk[0]), 1.0))
	var wq := str(vk[1]).split("+")
	if wq[0].begins_with("arco_") or (wq[0] == "" and w == "arco"):
		model.set_bow(Siege.bow_race(type), not (str(vk[0]) in ["race_orco_arquero", "race_duende_arquero"]))
	elif wq[0] != "":
		model.set_weapon(wq[0], el)
	if wq.size() > 1:
		model.set_shield(wq[1] == "esc_orco")
	_finish_setup()
	dash_cd = 1e9
	# sgSimple de la web: reaccion lenta, casi no bloquea, no esquiva
	react_s = 0.45
	guard_tt = 0.06
	dodge_tt = 0.0
	var mk := str(vk[0])
	fac = "horda" if (mk.contains("orco") or mk.contains("ogro") or mk.contains("duende")) else ("demonios" if (mk.contains("demonio") or mk.contains("vanguardia")) else "camelot")


## Jefe: El General del Norte (startJefes de la web), 4 fases.
const GEN_HP := 5200.0
const GEN_DK := [0.85, 0.95, 1.05, 1.15]
const GEN_SP := [1.0, 1.04, 1.12, 1.2]
var phase := -1


func setup_general(g, at: Vector3) -> void:
	game = g
	el = "rayo"
	weapon = "espada"
	is_boss = true
	unit_name = "EL GENERAL DEL NORTE"
	gen = true
	hp = GEN_HP
	max_hp = GEN_HP
	def["score"] = 1500
	def["glow"] = Color8(0x6f, 0xc7, 0xff)
	position = at
	yaw = 0.0
	model = CharacterModel.new()
	add_child(model)
	model.setup("general")
	model.set_weapon("espada", "rayo")
	_finish_setup()
	abil_cd = 3.0
	_phase_check()


func _phase_check() -> void:
	if not is_boss or unit_name != "EL GENERAL DEL NORTE":
		return
	var ph := clampi(int((1.0 - hp / max_hp) * 4.0), 0, 3)
	if ph != phase:
		phase = ph
		dmg_k = GEN_DK[ph]
		def["speed"] = 6.4 * float(GEN_SP[ph])
		if ph > 0 and game and game.hud:
			game.hud.banner("FASE %d" % (ph + 1), unit_name)
			Fx.ring(game, global_position, Color8(0x6f, 0xc7, 0xff), 1.0, 9.0, 0.6)


func _finish_setup() -> void:
	ab = [randi() % 4, randi() % 4, randi() % 4]
	cd_q = randf_range(2.0, 5.0)
	cd_e = randf_range(4.0, 8.0)
	ult_t = randf_range(18.0, 28.0)
	strafe = 1.0 if randf() < 0.5 else -1.0
	abil_cd = randf_range(2.5, 5.0) * (1.0 if game.player.max_hp > 1000.0 or is_boss else 2.5)
	dash_cd = randf_range(1.0, 3.0)
	var h := 2.3
	_bar_bg = _quad(Color(0, 0, 0, 0.6), Vector2(0.07, 0.007))
	_bar_bg.position.y = h
	add_child(_bar_bg)
	_bar = _quad(Game.el_color(el), Vector2(0.068, 0.005))
	_bar.position.y = h
	add_child(_bar)
	# Aro de vida y de ataque bajo los pies (fRing de la web)
	_ring = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2, 2)
	_ring.mesh = pm
	_ring_m = ShaderMaterial.new()
	_ring_m.shader = load("res://shaders/fring.gdshader")
	_ring_m.render_priority = 20
	_ring.material_override = _ring_m
	_ring.position.y = 0.04
	var sc: float = model.scale.x if model else 1.0
	_ring.scale = Vector3.ONE * 0.7 * maxf(0.85, sc)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	_ring.visible = false


func _quad(c: Color, s: Vector2) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = s
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.fixed_size = true
	m.render_priority = 2
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func fwd() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))


func center() -> Vector3:
	return global_position + Vector3(0, 1.0, 0)


func damage(amount: float, knock := Vector3.ZERO, col := Color.WHITE) -> float:
	return hit(amount, {"knock": knock, "color": col})


func hit(amount: float, o: Dictionary) -> float:
	if not alive:
		return 0.0
	if net_ghost:
		return _ghost_hit(amount, o)
	var src = o.get("src_node", game.player if game else null)
	if game and game.abk:
		var pd: float = game.abk.pre_hit(src, self, amount, o)
		if pd < 0.0:
			return 0.0
		amount = pd
	var d := amount * (1.3 if mark > 0.0 else 1.0)
	if game and game.has_method("dmg_k"):
		d *= game.dmg_k(o) * game.power_k(self, o)
	var col: Color = o.get("color", Color.WHITE)
	if float(sx.get("noBlk", 0.0)) > 0.0:
		guard_t = 0.0
	# Bloqueo de frente: reduce el dano como en la web
	if guard_t > 0.0 and not o.get("dot", false) and game and game.player:
		var v: Vector3 = game.player.global_position - global_position
		v.y = 0
		if v.normalized().dot(fwd()) > 0.3:
			d = game.abk.guard_hit(self, d, game.player.weapon, o.get("heavy", false), game.player) if game.abk else d * 0.25
			Sfx.play("block")
			_blk_hit = Time.get_ticks_msec() / 1000.0
			_blk_k += 1
			Fx.burst(game, center() + fwd() * 0.5, Color(1, 0.9, 0.6), 10, 4.0, 0.25)
			col = Color(0.8, 0.85, 0.9)
			if float(sx.get("spasm", 0.0)) > 0.0 and game.abk:
				game.abk.spasm_pop(self, game.player)
	if rem:
		return _rem_hit(d, o, col)
	hp -= d
	_phase_check()
	if o.has("knock"):
		kb += (o["knock"] as Vector3) * (0.15 if is_boss else 0.6)
	if o.has("stun"):
		stun = maxf(stun, float(o["stun"]))
		atk = {}
	if o.has("burn"):
		burn = maxf(burn, float(o["burn"]))
		burn_dps = maxf(burn_dps, float(o.get("burnDps", 8.0)))
	if o.has("slow"):
		slow = maxf(slow, float(o["slow"]))
	if o.has("mark"):
		mark = maxf(mark, float(o["mark"]))
	if o.has("lift"):
		vy = maxf(vy, float(o["lift"]) * 0.7)
		air = true
	if o.has("drain") and game and game.player:
		game.player.heal(d * float(o["drain"]))
	flash = 0.15
	Fx.number(game, global_position + Vector3(0, 2.4, 0), str(int(round(d))), col)
	if not o.get("dot", false) and game and game.player:
		game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + 0.06 * Game.card_lv(game.player, "vol")) * (1.0 + float(game.shop.m["ult"])))
	if hp <= 0.0:
		_die_now()
	return d


var is_ally := false
var _ring: MeshInstance3D
var _ring_m: ShaderMaterial
const PVE_PW := 0.25


## Estado del aro (fRing): vida afuera; adentro se llena antes del golpe y parpadea cuando es momento de bloquear
func ring_tick() -> void:
	if _ring == null:
		return
	var md := Game.sel_mode
	var on: bool = alive and md in ["oleadas", "jefes", "duelo", "entreno"]
	if game and game.siege:
		on = alive and game.siege.get("duel_real") == self
	if is_ally:
		on = false
	_ring.visible = on
	if not on:
		return
	var pl = game.player
	_ring_m.set_shader_parameter("uT", Time.get_ticks_msec() / 1000.0)
	_ring_m.set_shader_parameter("uHp", clampf(hp / maxf(1.0, max_hp), 0.0, 1.0))
	var tti := -99.0
	var tot := 1.0
	var exe := false
	var unb := false
	var near: bool = pl != null and not pl.dead and global_position.distance_to(pl.global_position) < (30.0 if weapon == "arco" else 7.0)
	if near and not atk.is_empty():
		var h := float(atk["step"].get("hit", 0.15))
		tti = h - float(atk["t"])
		tot = maxf(h, 0.3)
		unb = bool(atk["step"].get("charged", false))
		if tti < 0.0:
			exe = true
			tti = -99.0
	var win := -1.0 if weapon == "arco" else PVE_PW * (0.5 if unb else 1.0)
	_ring_m.set_shader_parameter("uChg", 1.0 if unb else 0.0)
	if exe and float(atk["t"]) - float(atk["step"].get("hit", 0.15)) < 0.28:
		_ring_m.set_shader_parameter("uSt", 3.0)
	elif tti > -0.03:
		if tti <= win:
			_ring_m.set_shader_parameter("uSt", 2.0)
		else:
			_ring_m.set_shader_parameter("uSt", 1.0)
			_ring_m.set_shader_parameter("uProg", clampf(1.0 - (tti - win) / maxf(0.05, tot - win), 0.0, 1.0))
	else:
		_ring_m.set_shader_parameter("uSt", 0.0)


var mx_d := 0.0
var corpse_done := false


## Muerte con los clips Mixamo de la raza (fDeath de la web)
func _mx_death() -> void:
	if model == null or not model.has_anim("mx_dBack"):
		return
	var L: Array
	if weapon == "martillo" and randf() < 0.5:
		L = ["dFlyBack"]
	else:
		var r := randf()
		L = ["dFwd"] if r < 0.25 else (["dSS", "dSS1"] if r < 0.45 else (["d2H", "d2H1"] if r < 0.6 else ["dBack", "dBack1"]))
	L = L.filter(func(n): return model.has_anim("mx_" + n))
	if L.is_empty():
		return
	var nm: String = "mx_" + str(L[randi() % L.size()])
	model.play(nm, 0.08)
	mx_d = model.player.get_animation(nm).length if model.player else 1.0


func _die_now() -> void:
	hp = 0.0
	alive = false
	Sfx.play("die")
	death_t = 0.0
	_bar.visible = false
	_bar_bg.visible = false
	_mx_death()
	if mx_d <= 0.0 and model and model.has_anim("death"):
		model.play("death", 0.1)
	if not rem and not is_ally and game.has_method("on_enemy_killed"):
		game.on_enemy_killed(self)


## Golpe del invitado a un enemigo del anfitrion: se avisa con "ed"
func _rem_hit(d: float, o: Dictionary, col: Color) -> float:
	flash = 0.15
	Fx.number(game, global_position + Vector3(0, 2.4, 0), str(int(round(d))), col)
	if not o.get("dot", false) and game and game.player:
		game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + float(game.shop.m["ult"])))
	game.net.ev({"k": "ed", "i": uid, "d": int(round(d)), "s": float(o.get("stun", 0.0)), "sl": float(o.get("slow", 0.0)), "l": float(o.get("lift", 0.0))})
	return d


## Dano que manda un companero (evento "ed" en el anfitrion)
func net_damage(d: float, st: float, sl: float, lf: float) -> void:
	if not alive:
		return
	hp -= d
	_phase_check()
	flash = 0.15
	Fx.number(game, global_position + Vector3(0, 2.4, 0), str(int(round(d))), Color("bfe6ff"))
	if st > 0.0:
		stun = maxf(stun, st * (0.25 if is_boss else 1.0))
		atk = {}
	if sl > 0.0:
		slow = maxf(slow, sl)
	if lf > 0.0 and not is_boss:
		vy = maxf(vy, lf * 0.7)
		air = true
	if hp <= 0.0:
		_die_now()


## Enemigo del anfitrion visto por el invitado (coopRemTick)
func _rem_tick(dt: float) -> void:
	var k := minf(1.0, dt * 12.0)
	var old := position
	if position.distance_to(net_tp) > 10.0:
		position = net_tp
	else:
		position += (net_tp - position) * k
	yaw = lerp_angle(yaw, net_tyaw, k)
	vel = (position - old) / maxf(dt, 0.001)
	vel.y = 0.0
	flash -= dt
	_bar.scale.x = maxf(0.001, clampf(hp / max_hp, 0.0, 1.0))
	if not atk.is_empty():
		atk["t"] = float(atk["t"]) + dt
		_drive()
		if float(atk["t"]) >= float((atk["step"] as Dictionary)["t"]):
			atk = {}
			if model:
				model.cur = ""
	_sync(dt)


## Postura de ataque que manda el anfitrion (troopApplyNet)
func net_apply(tx) -> void:
	if not (tx is Array) or tx.size() < 3:
		return
	var pose := str(tx[0])
	if pose != "" and pose != net_pose:
		var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
		for st in W.get("combo", []):
			if str(st.get("pose", "")) == pose:
				atk = {"step": st, "t": 0.0, "done": true}
				Sfx.swing(st.get("heavy", false), weapon)
				break
	net_pose = pose
	guard_t = 0.15 if int(tx[1]) == 1 else 0.0
	visible = int(tx[2]) == 0


## Golpe al rival en linea: el dano lo aplica el otro jugador.
func _ghost_hit(amount: float, o: Dictionary) -> float:
	var d := amount
	if game.abk:
		d = game.abk.pre_hit(game.player, self, amount, o)
		if d < 0.0:
			return 0.0
	if game.has_method("dmg_k"):
		d *= game.dmg_k(o)
	if not o.get("dot", false):
		d *= game.player.imbue_mul() if o.get("src", "") == "melee" else 1.0
	game.net.ev({"k": "d", "d": snappedf(d, 0.1), "dot": 1 if o.get("dot", false) else 0, "s": float(o.get("stun", 0.0)), "l": float(o.get("lift", 0.0)), "b": 0, "h": 0, "c": 0})
	flash = 0.15
	Fx.number(game, global_position + Vector3(0, 2.4, 0), str(int(round(d))), o.get("color", Color.WHITE))
	if not o.get("dot", false):
		game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + 0.06 * Game.card_lv(game.player, "vol")))
	return d


func ghost_attack(s) -> void:
	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var steps: Array = W.get("combo", [])
	var i := int(s) if (s is float or s is int) else 0
	if steps.is_empty():
		return
	atk = {"step": steps[clampi(i, 0, steps.size() - 1)], "t": 0.0, "done": true}
	Sfx.swing(atk["step"].get("heavy", false), weapon)
	_drive()


func _ghost_tick(dt: float) -> void:
	var P: Dictionary = game.net.opp()
	if game.abk:
		game.abk.tick_status(self, dt)
	if P.has("x"):
		var k := minf(1.0, dt * 14.0)
		var old := position
		position += (Vector3(float(P["x"]), float(P.get("y", 0.0)), float(P["z"])) - position) * k
		yaw = lerp_angle(yaw, float(P.get("yaw", 0.0)), k)
		vel = (position - old) / maxf(dt, 0.001)
		vel.y = 0
	hp = float(P.get("hp", hp))
	_bar.scale.x = maxf(0.001, hp / max_hp)
	guard_t = 0.12 if int(P.get("blk", 0)) == 1 else 0.0
	if not atk.is_empty():
		atk["t"] = float(atk["t"]) + dt
		_drive()
		if float(atk["t"]) >= float(atk["step"]["t"]):
			atk = {}
			if model:
				model.cur = ""
	if int(P.get("dead", 0)) == 1 and alive:
		hp = 0.0
		alive = false
		death_t = 0.0
		_bar.visible = false
		_bar_bg.visible = false
		Sfx.play("die")
		if model and model.has_anim("death"):
			model.play("death", 0.1)
		return
	_sync(dt)


func tick(dt: float, target: Player, _others: Array) -> void:
	ring_tick()
	if ext_ai:
		return
	if net_ghost and alive:
		_ghost_tick(dt)
		return
	if rem and alive:
		_rem_tick(dt)
		return
	if not alive:
		death_t += dt
		if mx_d > 0.0:
			if death_t > mx_d + 0.1 and not corpse_done:
				corpse_done = true
				if game.has_method("corpse_keep"):
					game.corpse_keep(self)
			if death_t > mx_d + 1.8:
				done = true
			return
		if not (model and model.has_anim("death")):
			rotation.x = -minf(1.5, death_t * 3.0)
		if death_t > 3.0:
			done = true
		return
	_bar.scale.x = maxf(0.001, hp / max_hp)
	for k in ["guard_t", "combo_t", "think", "strafe_t", "dash_cd", "abil_cd", "stun", "slow", "mark", "root_t", "launch_t", "cd_q", "cd_e", "ult_t"]:
		set(k, float(get(k)) - dt)
	if game.abk:
		game.abk.tick_status(self, dt)
	stam = minf(100.0, stam + (0.0 if float(sx.get("noRegen", 0.0)) > 0.0 else 14.0) * dt)
	if poison > 0.0:
		poison -= dt
		poison_tick -= dt
		if poison_tick <= 0.0:
			poison_tick = 0.5
			hit(2.55, {"dot": true, "color": Color8(0x7a, 0x2f, 0xd9)})
			if not alive:
				return
	if launch_t > 0.0:
		position += launch_v * dt
	if float(sx.get("hold", 0.0)) > 0.0:
		vel = Vector3.ZERO
		atk = {}
		_sync(dt)
		return
	if game.abk:
		game.abk.guard_regen(self, dt, guard_t > 0.0)
	if float(sx.get("noBlk", 0.0)) > 0.0 or guard_broken_t > 0.0:
		guard_t = 0.0
	if float(sx.get("noAtk", 0.0)) > 0.0:
		atk = {}
	if burn > 0.0:
		burn -= dt
		burn_tick -= dt
		if burn_tick <= 0.0:
			burn_tick = 0.5
			hit(burn_dps * 0.5, {"dot": true, "color": Color8(0xff, 0x9a, 0x4a)})
			if not alive:
				return
	if not perch.is_empty() and is_instance_valid(game.map) and game.map.has_method("perch_tick"):
		game.map.perch_tick(self, target)
	position += kb * dt
	kb *= exp(-5.0 * dt)
	var g0: float = float(perch["top"]) if not perch.is_empty() else 0.0
	if air or position.y > g0:
		vy -= 22.0 * dt
		position.y += vy * dt
		if position.y <= g0:
			position.y = g0
			vy = 0.0
			air = false
	var tp := target.global_position
	var to_t := Vector3(tp.x - position.x, 0, tp.z - position.z)
	var d := to_t.length()
	var dir := to_t / d if d > 0.0 else Vector3(0, 0, 1)
	# Mapas con muros (bastion): camino por las puertas
	if game and is_instance_valid(game.map) and game.map.has_method("nav"):
		var nt: Vector3 = game.map.nav(position, tp)
		var to_n := Vector3(nt.x - position.x, 0, nt.z - position.z)
		if to_n.length() > 0.01:
			dir = to_n.normalized()
	if stun > 0.0 or air or target.dead or launch_t > 0.0:
		vel *= 0.85
		atk = {}
		_sync(dt)
		return
	# Miedo: huye sin atacar; cadena: no se aleja mas de 6 m
	if float(sx.get("fear", 0.0)) > 0.0 and sx.has("_ff"):
		var q: Vector3 = sx["_ff"]
		var fv := Vector3(position.x - q.x, 0, position.z - q.z).normalized() * float(def["speed"])
		position += fv * dt
		yaw = atan2(fv.x, fv.z)
		vel = fv
		atk = {}
		guard_t = 0.0
		_keep_in_arena()
		_sync(dt)
		return
	if float(sx.get("tether", 0.0)) > 0.0 and sx.has("_tt") and is_instance_valid(sx["_tt"]):
		var q2: Vector3 = (sx["_tt"] as Node3D).global_position
		var tv := Vector3(position.x - q2.x, 0, position.z - q2.z)
		if tv.length() > 6.0:
			position -= tv.normalized() * (tv.length() - 6.0)
	if root_t > 0.0:
		vel = Vector3.ZERO

	# Dash en curso
	if not dash.is_empty():
		position += (dash["dir"] as Vector3) * float(dash["v"]) * dt
		dash["t"] = float(dash["t"]) - dt
		if float(dash["t"]) <= 0.0:
			dash = {}
		_keep_in_arena()
		_sync(dt)
		return

	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var ranged: bool = W["mode"] == "ranged"
	var rng: float = 14.0 if ranged else float(W["combo"][0]["range"])

	# Reaccion al ataque del rival (humanAI de la web): solo una vez por cada
	# golpe nuevo, con su tiempo de reaccion, y pocas veces bloquea.
	var t_atk := not target.atk.is_empty()
	var facing_me: bool = target.fwd_of(target.yaw).dot(-dir) > 0.6
	if t_atk and not is_same(target.atk, _seen_atk) and d < 5.0 and facing_me and not passive:
		_seen_atk = target.atk
		if randf() < 0.55:
			_react_t = react_s * randf_range(0.75, 1.35)
	if not t_atk:
		_seen_atk = null
	if _react_t >= 0.0:
		_react_t -= dt
		if _react_t < 0.0 and atk.is_empty() and float(sx.get("noBlk", 0.0)) <= 0.0:
			var r := randf()
			if r < dodge_tt * 0.8 and dash_cd <= 0.0 and float(sx.get("noDash", 0.0)) <= 0.0 and root_t <= 0.0:
				var side := Vector3(-dir.z, 0, dir.x) * strafe
				_start_dash(side * 0.7 - dir * 0.3)
			elif r < 0.8 and randf() < 0.3 + guard_tt + (0.1 if weapon == "espada" else 0.0) and guard_broken_t <= 0.0:
				guard_t = 0.5

	# Ataque en curso
	if not atk.is_empty():
		_tick_attack(dt, target)
	elif passive:
		vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 6.0))
	elif guard_t > 0.0:
		vel = vel.lerp(-dir * 1.2, minf(1.0, dt * 6.0))
	else:
		var want := Vector3.ZERO
		var spd: float = float(def["speed"]) * (0.5 if slow > 0.0 else 1.0) * (game.abk.slow_k(self) if game.abk else 1.0)
		if strafe_t <= 0.0:
			strafe_t = randf_range(1.0, 3.0)
			strafe *= -1.0
		if ranged:
			if d > 16.0:
				want = dir
			elif d < 8.0:
				want = -dir * 0.8 + Vector3(-dir.z, 0, dir.x) * strafe * 0.5
			else:
				want = Vector3(-dir.z, 0, dir.x) * strafe * 0.7
			if combo_t <= 0.0 and d < 22.0:
				_shoot(target)
			if not perch.is_empty():
				want = Vector3.ZERO
		elif retreat_t > 0.0:
			retreat_t -= dt
			want = -dir * 0.9 + Vector3(-dir.z, 0, dir.x) * strafe * 0.3
			spd *= 0.6
		else:
			var tgp := target.global_position
			var sa_e := 0.0
			if not is_nan(slot_a):
				sa_e = wrapf(slot_a - atan2(position.x - tgp.x, position.z - tgp.z), -PI, PI)
			if d > rng + 0.4:
				want = dir
				if d > 9.0:
					spd *= 1.35
				# Rodean al jugador repartiendose en puestos (humanAI de la web)
				if not is_nan(slot_a) and d >= 7.0 and d < 18.0 and not is_boss:
					var pq := tgp + Vector3(sin(slot_a), 0, cos(slot_a)) * 5.0 - position
					pq.y = 0.0
					var w := minf(1.0, absf(sa_e) * 1.3)
					want = dir * (1.0 - w) + pq.normalized() * w
			else:
				var ob := strafe * 0.45
				if not is_nan(slot_a):
					ob = clampf(sa_e * 1.6, -0.9, 0.9) * 0.7
				want = Vector3(-dir.z, 0, dir.x) * ob
				if (combo_t <= 0.0 or combo > 0) and float(sx.get("noAtk", 0.0)) <= 0.0 and _may_strike(target):
					_attack()
			# Sin turno: rondar alrededor a media distancia (humanAI de la web)
			if _pve(target) and d < 7.0 and atk.is_empty() and not is_boss and not game.tok_ok(self):
				var now: float = game.clock()
				if now > _orb_t:
					_orb = -1.0 if randf() < 0.5 else 1.0
					_orb_t = now + randf_range(1.5, 3.0)
				var near_f := fac == "horda" or fac == "demonios"
				var r_in := 3.0 if near_f else 3.6
				var r_out := 3.8 if near_f else 4.8
				if fac == "bandidos" or fac == "elfos_osc":
					_orb_t = minf(_orb_t, now + 2.0)
				var k := -0.9 if d < r_in else (0.5 if d > r_out else 0.0)
				var ob2 := _orb * 0.7
				if not is_nan(slot_a):
					ob2 = clampf(sa_e * 1.6, -0.9, 0.9)
				want = Vector3(dir.x * k - dir.z * ob2, 0, dir.z * k + dir.x * ob2)
		# Habilidades del elemento (E, F y definitiva)
		if not no_ab and abil_cd <= 0.0 and game.abk and float(sx.get("noAtk", 0.0)) <= 0.0:
			_try_abilities(target, d)
		# Acercarse rapido con dash
		if not no_ab and d > 8.0 and dash_cd <= 0.0 and randf() < 0.02 and float(sx.get("noDash", 0.0)) <= 0.0:
			_start_dash(dir)
			game.abk.sparks_hit(self)
		vel = vel.lerp(want * spd, minf(1.0, dt * 6.0))
	if root_t > 0.0:
		vel = Vector3.ZERO
	position += vel * dt
	if atk.is_empty() or float(atk["t"]) < float(atk["step"]["hit"]):
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 10.0))
	_keep_in_arena()
	_sync(dt)


func _try_abilities(target: Player, d: float) -> void:
	var slots := []
	if ult_t <= 0.0:
		slots.append(2)
	if cd_q <= 0.0:
		slots.append(0)
	if cd_e <= 0.0:
		slots.append(1)
	for i in slots:
		var j: int = ab[i]
		var rng: float = AbKit.RNG[el][i][j]
		if d > rng:
			continue
		abil_cd = randf_range(1.2, 2.5)
		if game.abk.cast(self, el, i, j, target):
			if i == 0:
				cd_q = randf_range(7.0, 10.0) * (1.0 if is_boss or game.player.max_hp > 1000.0 else 1.8)
			elif i == 1:
				cd_e = randf_range(12.0, 16.0) * (1.0 if is_boss or game.player.max_hp > 1000.0 else 1.8)
			else:
				ult_t = randf_range(26.0, 36.0)
		else:
			if i == 0:
				cd_q = 2.0
			elif i == 1:
				cd_e = 2.0
		return


func _start_dash(d: Vector3) -> void:
	var p: Array = Player.DASH.get(el, Player.DASH["luz"])
	dash = {"dir": d.normalized(), "v": float(p[0]) / float(p[1]), "t": float(p[1])}
	dash_cd = float(p[2]) + randf_range(0.5, 2.0)


func _pve(target) -> bool:
	return game != null and game.has_method("tok_ok") and target == game.player and Game.sel_mode in ["oleadas", "jefes", "asedio"]


## Puede golpear ahora: espera su turno, su pausa y que no haya otro
## enemigo empezando un golpe al mismo tiempo.
func _may_strike(target) -> bool:
	if not _pve(target):
		return true
	var now: float = game.clock()
	if now < next_atk:
		return false
	if not game.tok_ok(self):
		return false
	if combo == 0 and now - float(game.last_wind) <= 0.33:
		return false
	return true


const PAT := {
	"espada": [["L", "L", "H"], ["L", "H"], ["L", "L", "L"], ["H", "L"], ["L", "L"]],
	"hacha": [["H"], ["L", "H"], ["L", "L", "H"]],
	"martillo": [["H"], ["L", "H"]],
	"lanza": [["L", "L"], ["L", "H"], ["L", "L", "L"]],
	"dagas": [["L", "L", "L", "L"], ["L", "L", "H"], ["L", "L"]],
}


func _attack() -> void:
	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var steps: Array = W["combo"]
	if combo_t <= 0.0:
		combo = 0
	var st: Dictionary = steps[combo % steps.size()]
	combo = (combo + 1) % steps.size()
	combo_t = float(st["t"]) + (randf_range(0.6, 1.4) if combo == 0 else 0.15)
	var pve: bool = game != null and game.has_method("clock") and _pve(game.player)
	var wind := 0.0
	var unb := false
	if pve:
		# Patron de golpes por arma (pvePattern de la web): L ligero, H pesado,
		# C cargado imbloqueable. Cada golpe se anuncia antes (windup).
		var wk: String = wp_model if PAT.has(wp_model) else weapon
		if pat.is_empty():
			var L: Array = PAT.get(wk, PAT["espada"])
			pat = (L[randi() % L.size()] as Array).duplicate()
			if wk != "dagas" and randf() < 0.16 * 1.2:
				pat[pat.size() - 1] = "C"
		var tk: String = pat.pop_front()
		var last := pat.is_empty()
		var hv := steps.filter(func(x): return x.get("heavy", false))
		var lt := steps.filter(func(x): return not x.get("heavy", false))
		if (tk == "H" or tk == "C") and not hv.is_empty():
			st = hv[randi() % hv.size()]
		elif tk == "L" and not lt.is_empty():
			st = lt[(combo + lt.size() - 1) % lt.size()]
		unb = tk == "C" and not (wk in ["arco", "baculo", "martillo", "dagas"])
		if unb:
			st = st.duplicate()
			st["heavy"] = true
			st["unb"] = true
			st["dmg"] = float(st["dmg"]) * 1.5
		wind = 1.0 if unb else (0.72 if st.get("heavy", false) else 0.52)
		var now: float = game.clock()
		game.last_wind = now
		next_atk = now + wind + (randf_range(1.5, 2.4) if last else randf_range(0.38, 0.6))
		if last:
			combo = 0
			if randf() < 0.5:
				retreat_t = randf_range(0.5, 0.9) + wind + float(st["t"])
		_cue(st.get("heavy", false), unb)
	atk = {"step": st, "t": 0.0, "done": false, "w": wind}
	if wind <= 0.0:
		Sfx.swing(st.get("heavy", false), weapon)
	_drive()


## Aviso del golpe (botCue de la web): destello en el arma, rojo si es pesado
func _cue(heavy: bool, unb: bool) -> void:
	var c := Color8(0xff, 0x4d, 0x2a) if unb else (Color8(0xff, 0x4d, 0x6a) if heavy else Color8(0xff, 0xf0, 0xb8))
	var w := center() + Vector3(0, 0.4, 0)
	if model and model.weapon_r and is_instance_valid(model.weapon_r):
		w = model.weapon_r.global_position
	Fx.burst(game, w, c, 16 if heavy else 10, 2.5, 0.28)
	if heavy:
		Fx.flash(game, w, c, 4.0, 5.0, 0.22)


const RMX := {
	"mA1": ["mHoriz", 0.6, 1.5], "mB1": ["m360", 0.7, 1.4], "m31": ["mDown", 0.83, 1.4],
	"fhA": ["ssSlash", 0.5, 1.7], "fhB": ["swOut", 0.93, 1.7], "fhC": ["mDown", 0.83, 1.5],
	"t1": ["spStab", 0.9, 1.6], "t2": ["mStab", 0.47, 1.7], "t3": ["spStab", 0.9, 1.4],
	"mA": ["gsSlash", 0.7, 1.5], "mB": ["gsSpin", 0.6, 1.4], "m3": ["mDown", 0.83, 1.4],
	"d1": ["mStab", 0.47, 2.0], "d2": ["swIn", 1.3, 2.0], "d3": ["swOut", 0.93, 2.0], "d4": ["mBack", 1.03, 1.8],
}


func _drive() -> void:
	if model == null or atk.is_empty():
		return
	var st: Dictionary = atk["step"]
	var pk: String = st.get("pose", "fhA")
	# Horda con clips Mixamo propios (RMX de la web)
	if model.has_anim("mx_mHoriz") and RMX.has(pk):
		var one: bool = wp_model in ["martillo", "hacha"]
		var r: Array = RMX[pk + "1"] if one and RMX.has(pk + "1") else RMX[pk]
		if model.has_anim("mx_" + str(r[0])):
			var tm := maxf(0.0, float(r[1]) - float(st["hit"]) * float(r[2])) + float(atk["t"]) * float(r[2])
			model.drive("mx_" + str(r[0]), tm)
			return
	var pm: Dictionary = Player.POSE_RAYO if model.kind == "rayog" and Player.POSE_RAYO.has(pk) else Player.POSE
	var e: Array = pm.get(pk, Player.POSE["fhA"])
	var clip: String = e[0]
	var ts: float = e[1]
	var tt := maxf(0.0, model.hit_time(clip) - float(st["hit"]) * ts) + float(atk["t"]) * ts
	if Vector2(vel.x, vel.z).length() > 0.6 and model.has_anim(clip + "U"):
		clip += "U"
	model.drive(clip, tt)


func _tick_attack(dt: float, target: Player) -> void:
	var st: Dictionary = atk["step"]
	if float(atk.get("w", 0.0)) > 0.0:
		atk["w"] = float(atk["w"]) - dt
		_drive()
		vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
		if float(atk["w"]) <= 0.0:
			Sfx.swing(st.get("heavy", false), weapon)
		return
	atk["t"] = float(atk["t"]) + dt
	_drive()
	vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
	if not atk["done"] and float(atk["t"]) >= float(st["hit"]):
		atk["done"] = true
		var c := Game.el_color(el)
		var rng: float = st["range"]
		Fx.arc(game, global_position + Vector3(0, 1.15, 0) + fwd() * 0.2, yaw, rng, st["arc"], c, 0.22)
		var v := Vector3(target.global_position.x - position.x, 0, target.global_position.z - position.z)
		var dd := v.length() - 0.45
		if dd <= rng and absf(target.global_position.y - position.y) < 2.6:
			if dd <= 0.5 or acos(clampf(v.normalized().dot(fwd()), -1.0, 1.0)) <= float(st["arc"]) / 2.0:
				var heavy: bool = st.get("heavy", false)
				target.hurt(float(st["dmg"]) * dmg_k, global_position, self, {"heavy": heavy, "unb": st.get("unb", false)})
				target.velocity += v.normalized() * (7.0 if heavy else 3.0)
	if atk.is_empty():
		return
	if float(atk["t"]) >= float(st["t"]) + 0.08:
		atk = {}
		if model:
			model.cur = ""


func _shoot(target: Player) -> void:
	var W: Dictionary = Player.WP["arco"]
	combo_t = float(W["cd"]) * randf_range(1.0, 1.6)
	var from := global_position + Vector3(0, 1.45, 0) + fwd() * 0.6
	var tg := target.global_position + Vector3(0, 1.1, 0) + target.velocity * 0.2
	game.enemy_shoot(from, tg - from, float(W["speed"]), float(W["dmg"]) * dmg_k, Game.el_color(el), 0.22)
	if model:
		model.play("slash", 0.06, 2.0)


## Habilidad simple de cada elemento contra el jugador.
func _ability(target: Player, d: float, dir: Vector3) -> void:
	var c := Game.el_color(el)
	var tp := target.global_position
	var from := global_position + Vector3(0, 1.35, 0) + fwd() * 0.6
	match el:
		"rayo":
			if d < 18.0:
				Fx.bolt(game, from, tp + Vector3(0, 1.1, 0), c, 0.15, 0.3)
				target.hurt(34.0, global_position)
		"fuego":
			game.enemy_shoot(from, tp + Vector3(0, 1.0, 0) - from, 26.0, 44.0, c, 0.45)
		"tierra":
			for i in 6:
				var p := global_position + dir * (2.0 + i * 1.7)
				Fx.spike(game, p, 1.0, c)
				if Vector2(tp.x - p.x, tp.z - p.z).length() < 1.5:
					target.hurt(36.0, p)
					break
		"aire":
			game.enemy_shoot(from, tp + Vector3(0, 1.0, 0) - from, 34.0, 32.0, c, 0.9)
		"luz":
			Fx.bolt(game, from, from + (tp + Vector3(0, 1.1, 0) - from).normalized() * 26.0, c, 0.2, 0.35)
			if d < 26.0:
				target.hurt(50.0, global_position)
		"oscuridad":
			Fx.sphere(game, global_position + Vector3(0, 1, 0), c, 0.4, 2.0, 0.3, 0.6)
			var back := tp - target.fwd_of(target.yaw) * 1.6
			position = Vector3(back.x, 0, back.z)
			Fx.sphere(game, global_position + Vector3(0, 1, 0), c, 0.4, 2.0, 0.3, 0.6)
			if not passive:
				_attack()


func _keep_in_arena() -> void:
	var r := Vector2(position.x, position.z).length()
	var lim := Game.arena_r - 0.5
	if r > lim and not (game and game.siege):
		position.x *= lim / r
		position.z *= lim / r


func _sync(_dt: float) -> void:
	if model == null:
		return
	model.rotation.y = yaw
	if not atk.is_empty():
		return
	if guard_t > 0.0 and model.has_anim("block"):
		# Pose de guardia quieta (blkPose de la web): el clip se sostiene en un
		# cuadro y solo se mueve un instante al recibir un golpe.
		var BV := [[0.06, 0.4, 0.45], [0.48, 0.3, 0.4]]
		var v: Array = BV[_blk_k % BV.size()]
		var u: float = Time.get_ticks_msec() / 1000.0 - _blk_hit
		var bt: float = float(v[0]) + (float(v[1]) - float(v[0])) * sin(PI * u / float(v[2])) if u < float(v[2]) else float(v[0])
		model.drive("block", bt)
	elif vel.length() > 0.5:
		model.play("run", 0.18, clampf(vel.length() / 6.4, 0.6, 1.4))
	else:
		model.play("idle", 0.25)
