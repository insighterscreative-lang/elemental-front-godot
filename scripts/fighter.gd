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
var air_bags := {}
var passive := false  # entrenamiento: rival no ataca, se queda quieto
var train_blk := false  # entrenamiento: practica de bloqueo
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
## Postura (estilo Sekiro): sube con tus paradas perfectas y tus golpes; llena = rota
var postura := 0.0
var post_t := 0.0
var tambaleo := 0.0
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
var voz := ""  # "orco" o "duende": gruñidos al atacar y al morir
## Cooperativo: golpes y gritos que el anfitrion cuenta para que el invitado los vea y oiga
var net_hits := 0
var net_hd := 0.0
var net_hc := Color.WHITE
var net_gr := 0
var _nh_vis := -1
var _ng_vis := -1
var no_el := false  # enanos, bandidos y orcos no usan elementos
var _troop_r := ""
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
## Barra de la definitiva (0 a 100): se llena con el dano que hace, como en la web
var ult := 0.0


func add_ult(d: float) -> void:
	if no_ab or d <= 0.0:
		return
	ult = minf(100.0, ult + d * (0.05 if _is_duel() else 0.055))
var death_t := 0.0
var flash := 0.0
var model: CharacterModel
var _bar: MeshInstance3D
var _bar_bg: MeshInstance3D


func setup(g, element: String, wp: String, at: Vector3) -> void:
	game = g
	el = element
	weapon = wp
	def["glow"] = _col()
	position = at
	model = CharacterModel.new()
	add_child(model)
	model.setup(CharacterModel.kind_for(el, weapon))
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
	fac = uk.split(".")[0] if "." in uk else Game.sel_fac
	# Elementos por bando: Camelot varios, elfos solares luz, elfos oscuros y
	# demonios oscuridad; enanos, bandidos y orcos no usan elementos.
	match fac:
		"elfos_sol":
			el = "luz"
		"elfos_osc", "demonios":
			el = "oscuridad"
		"enanos", "bandidos", "horda":
			no_el = true
	var r: String = u["r"]
	_troop_r = r
	is_boss = r == "jefe"
	unit_name = str(u["n"])
	hp = float(u["hp"]) * (1.0 + (wave - 1) * 0.08)
	max_hp = hp
	dmg_k = {"tropa": 0.45, "arquero": 0.5, "apoyo": 0.5, "elite": 0.7, "jefe": 0.9}.get(r, 0.5)
	def["speed"] = 5.2 if r != "elite" else 4.6
	def["score"] = {"tropa": 10, "arquero": 12, "apoyo": 15, "elite": 35, "jefe": 300}.get(r, 10)
	def["glow"] = _col()
	position = at
	model = CharacterModel.new()
	add_child(model)
	model.setup("race_" + str(u["mk"]))
	model.scale = Vector3.ONE * float(u["sc"])
	# Armas del paquete segun el bando (wpkUpgrade, wpkLuc, wpkName, bowRace de la web)
	var fk := uk.split(".")[0] if "." in uk else uk
	var mk := str(u["mk"])
	voz = "duende" if "duende" in mk else ("orco" if ("orco" in mk or "ogro" in mk) else "")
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
		"punos":
			model.set_weapon("punos", el)
		"arco":
			var race := "elfo" if ("elf" in fk or "elf" in mk) else ("horda" if luc else "humano")
			model.set_bow(race, not (mk in ["orco_arquero", "duende_arquero"]))
	# orcos, duendes y ogros: bloqueo hecho a la medida de su cuerpo y su arma
	if voz != "" or "chaman" in mk:
		model.bloqueo_propio({"lanza": "lanza", "arco": "arco", "punos": "punos"}.get(w, "hacha"))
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
	def["glow"] = _col()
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
	if fac == "horda":
		no_el = true
	elif fac == "demonios":
		el = "oscuridad"
	def["glow"] = _col()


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
	model.bloqueo_propio("diagonal")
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
	_bar = _quad(_col(), Vector2(0.068, 0.005))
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
	var hs = o.get("src", o.get("src_node"))
	if hs is Fighter and hs != self and is_instance_valid(hs):
		var h0 := hp
		var r := _hit(amount, o)
		hs.add_ult(maxf(0.0, h0 - hp))
		return r
	return _hit(amount, o)


func _hit(amount: float, o: Dictionary) -> float:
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
	var atk_src = src if (src != null and is_instance_valid(src)) else game.player
	if guard_t > 0.0 and not o.get("dot", false) and game and atk_src:
		var v: Vector3 = atk_src.global_position - global_position
		v.y = 0
		if v.normalized().dot(fwd()) > 0.3:
			d = game.abk.guard_hit(self, d, atk_src.weapon, o.get("heavy", false), atk_src) if game.abk else d * 0.25
			Sfx.play("block")
			blocked = true
			_blk_hit = Time.get_ticks_msec() / 1000.0
			_blk_k += 1
			Fx.burst(game, center() + fwd() * 0.5, Color(1, 0.9, 0.6), 10, 4.0, 0.25)
			col = Color(0.8, 0.85, 0.9)
			if float(sx.get("spasm", 0.0)) > 0.0 and game.abk:
				game.abk.spasm_pop(self, game.player)
	if rem:
		return _rem_hit(d, o, col)
	# Escudo de magia (botMitigate)
	if msh_on and not msh_broken and not o.get("dot", false):
		msh -= d
		if msh <= 0.0:
			d = -msh
			msh = 0.0
			msh_broken = true
			msh_on = false
			Fx.burst(game, center(), Game.el_color("magia"), 30, 5.0, 0.5)
		else:
			d = 0.0
	if not o.get("dot", false) and d > 0.0:
		pressured()
	if _is_duel() and d > 0.0 and (src == null or src == game.player):
		BotStyle.brain_dealt(d, o)
	hp -= d
	_phase_check()
	if o.has("knock"):
		kb += (o["knock"] as Vector3) * (0.15 if is_boss else 0.6)
	if o.has("stun"):
		stun = maxf(stun, float(o["stun"]))
		if VfxRayo.is_volt(col):
			var vr := VfxRayo.get_for(game)
			if vr:
				vr.body(self, maxf(stun, 0.5))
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
	net_hits += 1
	net_hd = d
	net_hc = col
	var hsrc = o.get("src_node", null)
	if not o.get("dot", false) and game and game.player and (hsrc == null or hsrc == game.player):
		game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + 0.06 * Game.card_lv(game.player, "vol")) * (1.0 + float(game.shop.m["ult"])))
	if hp <= 0.0:
		_die_now()
	return d


var is_ally := false
## Equipo en los duelos: "A" tu lado (aliados), "B" los rivales
var team := "B"
var shock := 0.0
var shock_tick := 0.5
var target_node = null
var _tgt_t := 0.0

# Misma forma que el jugador, para que los bots puedan pelear entre ellos
var velocity: Vector3:
	get:
		return vel
	set(v):
		vel = v
var dead: bool:
	get:
		return not alive
var stun_t: float:
	get:
		return stun
	set(v):
		stun = v
var on_ground: bool:
	get:
		return position.y <= 0.05 and not air
var fly: bool:
	get:
		return fly_t > 0.0
var blocking: bool:
	get:
		return guard_t > 0.0


func fwd_of(y: float) -> Vector3:
	return Vector3(sin(y), 0, cos(y))


func hurt(amount: float, _from: Vector3, src = null, o := {}) -> void:
	var q: Dictionary = o.duplicate()
	if src != null:
		q["src_node"] = src
	hit(amount, q)


func hurt_ab(d: float, src, o: Dictionary) -> void:
	hurt(d, global_position, src, o)


## Rivales de este luchador (foesOf de la web)
func foes() -> Array:
	var out := []
	if team == "A":
		for e in game.enemies:
			if is_instance_valid(e) and e.alive:
				out.append(e)
	else:
		if game.player and not game.player.dead and not game.get("duel_spect"):
			out.append(game.player)
		for a in game.get("duel_allies") if game.get("duel_allies") != null else []:
			if is_instance_valid(a) and a.alive:
				out.append(a)
	return out


## Compañeros de equipo
func mates() -> Array:
	return game.duel_allies if team == "A" and game.get("duel_allies") != null else game.enemies


## Elige al rival mas cercano cada segundo; al jugador lo prioriza segun su
## tactica de foco (humanAI de la web)
func pick_target(dt: float):
	_tgt_t -= dt
	var ok: bool = target_node != null and is_instance_valid(target_node) and not target_node.dead
	if ok and _tgt_t > 0.0:
		return target_node
	_tgt_t = 1.0
	var bd := 1e9
	var bt = null
	var fk := float(TT.get("focus", 0.5)) if not TT.is_empty() else 0.5
	for x in foes():
		var dd := Vector2(x.global_position.x - position.x, x.global_position.z - position.z).length()
		if x == game.player:
			dd *= 1.0 - fk * 0.6
		if dd < bd:
			bd = dd
			bt = x
	target_node = bt
	return bt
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
	var near: bool = pl != null and not pl.dead and global_position.distance_to(pl.global_position) < (30.0 if weapon == "arco" else 7.0) and (target_node == null or target_node == pl)
	# Aro de ataque como la web: tension del arco, aviso del golpe, carga del
	# martillo (rojo) y el golpe en curso
	if near:
		if draw_t > 0.0:
			tti = draw_t
			tot = maxf(0.8, draw_t)
		elif not atk.is_empty() and float(atk.get("w", 0.0)) > 0.0:
			var h0 := float(atk["step"].get("hit", 0.15))
			tti = float(atk["w"]) + h0
			tot = float(atk.get("w0", atk["w"])) + h0
			unb = bool(atk["step"].get("unb", false)) or bool(atk["step"].get("charged", false))
		elif charging:
			tti = charge_t + float(HAMMER_HEAVY["hit"])
			tot = maxf(tti, 0.8)
			unb = true
		elif not atk.is_empty() and not atk.get("done", false):
			var h := float(atk["step"].get("hit", 0.15))
			tti = h - float(atk["t"])
			tot = maxf(h, 0.3)
			unb = bool(atk["step"].get("unb", false)) or bool(atk["step"].get("charged", false))
			if tti < 0.0:
				exe = true
				tti = -99.0
	var win := -1.0 if weapon == "arco" else PVE_PW * (0.5 if unb else 1.0)
	_ring_m.set_shader_parameter("uChg", 1.0 if unb else 0.0)
	if exe and not atk.is_empty() and float(atk["t"]) - float(atk["step"].get("hit", 0.15)) < 0.28:
		_ring_m.set_shader_parameter("uSt", 3.0)
	elif tti > -0.03:
		if tti <= win:
			_ring_m.set_shader_parameter("uSt", 2.0)
			if not atk.is_empty() and not atk.get("brillo", false):
				atk["brillo"] = true
				_destello()
		else:
			_ring_m.set_shader_parameter("uSt", 1.0)
			_ring_m.set_shader_parameter("uProg", clampf(1.0 - (tti - win) / maxf(0.05, tot - win), 0.0, 1.0))
	else:
		_ring_m.set_shader_parameter("uSt", 0.0)


## Sube la postura; si se llena, se rompe: queda tambaleando y expuesto a un golpe mortal
func sumar_postura(v: float) -> bool:
	postura += v * (0.5 if is_boss else 1.0)
	post_t = 0.0
	if postura >= 100.0:
		postura = 0.0
		stun = maxf(stun, 2.2)
		tambaleo = 2.2
		atk = {}
		set_meta("roto", true)
		_destello(Color(1.0, 0.12, 0.08))
		return true
	return false


## Destello naranja en el arma justo antes de golpear: el momento de hacer la parada
func _destello(col := Color(1.0, 0.62, 0.18)) -> void:
	var host: Node3D = self
	var off := Vector3(0, 1.45, 0.45)
	if model and is_instance_valid(model.weapon_r) and model.weapon_r.is_inside_tree():
		host = model.weapon_r
		off = Vector3.ZERO
	var g := Node3D.new()
	host.add_child(g)
	g.position = off
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mt.no_depth_test = true
	mt.albedo_color = col
	for r in [0.0, 90.0, 45.0, 135.0]:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.06, 0.7) if r < 40.0 or (r > 80.0 and r < 100.0) else Vector2(0.04, 0.36)
		mi.mesh = q
		mi.material_override = mt
		mi.rotation_degrees = Vector3(0, 0, r)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		g.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = col
	l.light_energy = 2.5
	l.omni_range = 2.2
	g.add_child(l)
	g.scale = Vector3.ONE * 0.2
	var tw := g.create_tween()
	tw.tween_property(g, "scale", Vector3.ONE * 1.15, 0.09)
	tw.tween_property(g, "scale", Vector3.ONE * 0.6, 0.18)
	tw.parallel().tween_property(mt, "albedo_color:a", 0.0, 0.18)
	tw.parallel().tween_property(l, "light_energy", 0.0, 0.18)
	tw.tween_callback(g.queue_free)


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
	Sfx.play(voz + "_muere" if voz != "" else "die", -2.0 if voz != "" else 0.0)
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
	# golpes que le dio el anfitrion (los tuyos ya los ves) y sus gritos
	if tx.size() >= 9:
		var nh := int(tx[5])
		if _nh_vis >= 0 and nh > _nh_vis:
			flash = 0.15
			Fx.number(game, global_position + Vector3(0, 2.4, 0), str(int(round(float(tx[6])))), Color(str(tx[7])))
		_nh_vis = nh
		var ng := int(tx[8])
		if _ng_vis >= 0 and ng > _ng_vis and voz != "":
			Sfx.play(voz + "_grito", -5.0)
		_ng_vis = ng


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


## Grunido al atacar (orcos y duendes)
func _gritar() -> void:
	if voz != "" and randf() < 0.35:
		Sfx.play(voz + "_grito", -5.0)
		net_gr += 1


func ghost_attack(s) -> void:
	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var steps: Array = W.get("combo", [])
	var i := int(s) if (s is float or s is int) else 0
	if steps.is_empty():
		return
	if i >= 100 and Player.air_set(el, weapon, model):
		var ai := clampi(int((i - 100) / 10), 0, Player.AIRE.size() - 1)
		var vv: Array = Player.AIRE[ai]
		atk = {"step": vv[clampi((i - 100) % 10, 0, vv.size() - 1)], "t": 0.0, "done": true}
		Sfx.swing(false, weapon)
		_drive()
		return
	atk = {"step": steps[clampi(i, 0, steps.size() - 1)], "t": 0.0, "done": true}
	Sfx.swing(atk["step"].get("heavy", false), weapon)
	if voz != "" and randf() < 0.35:
		Sfx.play(voz + "_grito", -5.0)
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


func tick(dt: float, target, _others: Array) -> void:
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
	post_t += dt
	if post_t > 1.5:
		postura = maxf(0.0, postura - 18.0 * dt)
	if tambaleo > 0.0:
		tambaleo -= dt
		if tambaleo <= 0.0:
			if has_meta("roto"):
				remove_meta("roto")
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
	if shock > 0.0:
		shock -= dt
		shock_tick -= dt
		if shock_tick <= 0.0:
			shock_tick = 0.5
			hit(3.0, {"dot": true, "color": Game.el_color("rayo")})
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
		var vf := VfxFuego.get_for(game)
		if vf:
			vf.burning(self, burn)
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
	if fly_t <= 0.0 and (air or position.y > g0):
		vy -= 22.0 * dt
		position.y += vy * dt
		if position.y <= g0:
			position.y = g0
			vy = 0.0
			air = false
	if target == null or not is_instance_valid(target):
		vel *= 0.8
		_keep_in_arena()
		_sync(dt)
		return
	var tp: Vector3 = target.global_position
	var to_t := Vector3(tp.x - position.x, 0, tp.z - position.z)
	var d := to_t.length()
	var dir := to_t / d if d > 0.0 else Vector3(0, 0, 1)
	# Mapas con muros (bastion): camino por las puertas
	if game and is_instance_valid(game.map) and game.map.has_method("nav"):
		var nt: Vector3 = game.map.nav(position, tp)
		var to_n := Vector3(nt.x - position.x, 0, nt.z - position.z)
		if to_n.length() > 0.01:
			dir = to_n.normalized()
	if stun > 0.0 or (air and fly_t <= 0.0) or target.dead or launch_t > 0.0:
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
	if passive:
		vel = Vector3.ZERO
		atk = {}
		guard_t = 0.0
		dash = {}
		charging = false
		_sync(dt)
		return

	_ai(dt, target, d, dir, tp)


# ------------------------------------------------------------------
# Inteligencia completa de los bots (humanAI de la web y sus ayudantes:
# botShift, botLunge, botEvade, botPressured, botImbue, unstick, sgTokOK,
# surSlots, pvePattern, botCue, chgOK)
# ------------------------------------------------------------------

var S := {}  # estilo (botStyle)
var TT := {}  # tacticas (TT)
var mode := "neutral"
var mode_t := 0.0
var combo_left := 0
var counter := false
var react_q: Array = []
var evade_t := 0.0
var feint_t := 0.0
var close_t := 0.0
var chase_hit := 0.0
var kite := 0
var away_t := 0.0
var dash_was_close := false
var lunge_atk := false
var sprint_t := 0.0
var fly_t := 0.0
var chase_fly := false
var chase_mob := false
var wind_t := 0.0
var charging := false
var charge_t := 0.0
var retreat_cd := 0.0
var blocked := false
var guard_at := -9.0
var press_n := 0
var press_at := -9.0
var press_busy := false
var seen_proj := {}
var circ_t := 0.0
var circ_dir := 1.0
var circ_r := 4.0
var orb_s := {}
var far_t := 0.0
var has_spear := true
var spear_at = null
var spear_node: Node3D
var spear_cd := 0.0
var knives := 6
var knife_t := 0.0
var chg_next := 0.0
var earth_buff := 0.0
var ult_ready_t := -1.0
var el_move := true
var cast_t := 0.0
var imbue_t := 0.0
var imb_cd := 0.0
var draw_t := 0.0
var entry_t := 0.0
var charged_hit := false
var _spr := false
var shot_cd := 0.0
var msh := 150.0
var msh_on := false
var msh_t := 0.0
var msh_broken := false
var _stk := {}
var _un_t := 0.0
var _un_d := Vector3.ZERO
var _us := {}
var _rayo_hit := false
var _pv_lw := -9.0
static var PV := {"chgG": -9.0, "slT": -9.0}
static var STAT := {}  # contadores para las pruebas
var _pg := false
var _pmode := ""


static func st(k: String) -> void:
	STAT[k] = int(STAT.get(k, 0)) + 1
const FISTS := {"t": 0.42, "hit": 0.18, "dmg": 9.0, "range": 1.6, "arc": 1.2, "pose": "fhA"}
const HAMMER_HEAVY := {"t": 0.6, "hit": 0.16, "dmg": 85.0, "range": 3.2, "arc": 0.9, "pose": "m3", "heavy": true, "charged": true}


## Color del luchador: gris acero si su bando no usa elementos
func _col() -> Color:
	return Color8(0xc8, 0xcc, 0xd2) if no_el else Game.el_color(el)


## Estados que deja al golpear al jugador (plStatus de la web)
func pl_status(t, dmg: float, cat: String) -> void:
	if no_el or not is_instance_valid(t):
		return
	var chg := imbue_t > 0.0
	var ab := cat == "ability"
	var zap := charged_hit and not ab
	if zap:
		charged_hit = false
	var racial := no_ab and not no_el
	if el == "fuego" and (chg or ab):
		t.burn = maxf(t.burn, 5.0 if chg and not ab else 2.5)
		t.burn_dps = maxf(t.burn_dps, 9.0 if chg and not ab else 6.0)
	elif el == "oscuridad" and (chg or ab or racial):
		t.poison = maxf(t.poison, 5.0 if chg and not ab else 3.0)
	elif el == "rayo" and (chg or zap):
		t.shock = maxf(t.shock, 3.0)
		if chg and cat == "ranged":
			t.hurt_ab(dmg * 0.2, null, {"dot": true, "cat": "dot"})


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func _is_duel() -> bool:
	return Game.sel_mode == "duelo"


func _is_pve() -> bool:
	return train_blk or Game.sel_mode in ["oleadas", "jefes", "asedio"]


func _ol() -> bool:
	return Game.sel_mode == "oleadas" or Game.sel_mode == "jefes"


## Estilo y tacticas iniciales segun el tipo de luchador
func ai_init() -> void:
	S = BotStyle.make()
	TT = BotStyle.TDEF.duplicate()
	if sg_type != "":
		# sgSimple de la web
		S = BotStyle.DEF.duplicate()
		S.merge({"dashRate": 0.0, "dodgeThreat": 0.0, "jumpRate": 0.0, "qRate": 0.0, "eRate": 0.0, "imbueRate": 0.0, "retreatHp": 0.0, "prefDist": 1.6, "comboLen": 2.0, "aggr": 0.75, "ultPatience": 99.0}, true)
		S["react"] = maxf(float(BotStyle.DEF["react"]), 0.45)
		S["aimErr"] = maxf(float(BotStyle.DEF["aimErr"]), 0.3)
		TT.merge({"aggression": 0.75, "dodge": 0.0, "guard": 0.06, "ability": 0.0, "focus": 1.0, "retreat": 0.0, "flank": 0.0}, true)
		no_ab = true
		el_move = false
		return
	if uk != "":
		var K := BotStyle.wave_k(game.wave if game and "wave" in game else 1)
		var r := str(_troop_r)
		var unit := uk.split(".")[1].split("~")[0] if "." in uk else uk
		var ab := fac in ["camelot", "elfos_sol", "elfos_osc"]
		if no_el:
			ab = false
		no_ab = not ab
		el_move = (ab or fac == "demonios") and not no_el
		TT.merge({"aggression": float(K["agg"]) * (0.8 if r == "arquero" else 1.0), "dodge": K["dodge"], "guard": K["guard"], "ability": 0.6 if ab else 0.0, "focus": 0.45, "retreat": 0.0, "flank": 0.5}, true)
		if Game.sel_mode == "oleadas" and BotStyle.FAC_TT.has(fac):
			TT.merge(BotStyle.FAC_TT[fac], true)
		S["react"] = maxf(float(S["react"]), float(K["react"]))
		S["aimErr"] = maxf(float(S["aimErr"]), float(K["aim"]))
		S["aggr"] = minf(float(S["aggr"]), 0.3 + float(K["agg"]) * 0.6)
		S["imbueRate"] = 0.35 if ab else 0.0
		S["dashRate"] = minf(float(S["dashRate"]), 0.25 + float(K["agg"]) * 0.3)
	if _is_duel():
		TT = BotStyle.brain_t()
	cd_q = randf_range(1.0, 3.0)
	cd_e = randf_range(2.0, 5.0)


func _react_push(t: float, fn: Callable) -> void:
	react_q.append([t, fn])


## Lo golpearon: si recibe dos golpes seguidos reacciona (botPressured)
func pressured() -> void:
	if hp <= 0.0 or (weapon == "martillo" and (not atk.is_empty() or charging)):
		return
	var now := _now()
	press_n = (press_n if now - press_at < 1.3 else 0) + 1
	press_at = now
	if press_n < 2 or press_busy:
		return
	press_busy = true
	press_n = 0
	_react_push(float(S.get("react", 0.26)) * randf_range(0.8, 1.2), func():
		press_busy = false
		if not alive or game == null or game.player == null:
			return
		var t = game.player
		var v := Vector3(t.global_position.x - position.x, 0, t.global_position.z - position.z)
		var dd := v.length()
		var dr := v / dd if dd > 0.0 else Vector3(0, 0, 1)
		var r := randf()
		if _is_duel() and weapon == "dagas":
			atk = {}
			_evade(t, dd, dr)
			return
		if r < 0.4:
			atk = {}
			counter = true
			combo_t = -1.0
			mode = "engage"
			combo_left = 3
			mode_t = 2.5
		elif r < 0.75 and dash_cd <= 0.0:
			atk = {}
			_shift(t, dd, dr, "dodge")
			counter = true
			mode = "engage"
			combo_left = 2
			mode_t = 2.5
		elif guard_broken_t <= 0.0:
			atk = {}
			guard_t = 0.45
			guard_at = _now() if randf() < 0.3 else _now() - 0.3)


func _no_back() -> bool:
	return Game.sel_mode == "oleadas" and Player.WP.get(weapon, {}).get("mode", "melee") != "ranged"


## Movimiento propio de cada elemento para esquivar, alejarse o acercarse (botShift)
func _shift(t, d: float, dr: Vector3, purpose: String) -> bool:
	if purpose == "away" and _no_back():
		purpose = "dodge"
	var ok := _shift_(t, d, dr, purpose)
	if ok:
		Fighter.st("mov_" + purpose)
	if ok and not dash.is_empty() and _is_duel():
		dash_cd = 0.95
	if ok and purpose == "close" and not dash.is_empty():
		dash_was_close = true
	if ok:
		if not dash.is_empty() and not dash.has("_s"):
			dash["_s"] = true
			dash["t"] = float(dash["t"]) * 0.8 * (0.75 if weapon == "arco" else 1.0)
		if launch_t >= 0.79:
			launch_v *= 0.78 if weapon == "arco" else 0.88
		if weapon == "arco":
			dash_cd *= 1.6
	return ok


func _mk_dash(bd: Vector3, dist: float, dur: float, plain := false) -> void:
	dash = {"dir": bd.normalized(), "v": dist / dur, "t": dur, "plain": plain}


func _shift_(t, d: float, dr: Vector3, purpose: String) -> bool:
	if float(sx.get("noDash", 0.0)) > 0.0 or Game.sel_mode == "asedio":
		return false
	if dash_cd > 0.0 or root_t > 0.0:
		return false
	if weapon == "dagas" and el != "magia":
		entry_t = 1.2
	var side := Vector3(-dr.z, 0, dr.x) * (1.0 if randf() < 0.5 else -1.0)
	var bd := (side - dr * 0.3).normalized() if purpose == "dodge" else (-dr if purpose == "away" else dr)
	if uk != "" and not el_move:
		if purpose == "close":
			return false
		_mk_dash(bd, 3.2 if purpose == "dodge" else 4.5, 0.26, true)
		dash_cd = 1.5
		return true
	var c := _col()
	match el:
		"rayo":
			if purpose == "close" and stam > 40.0:
				sprint_t = 1.2
				dash_cd = 1.6
				return true
			_mk_dash(bd, 6.5, 0.14)
			dash_cd = 1.8
			_rayo_hit = false
		"fuego":
			if purpose == "close" and stam > 35.0 and d > 10.0:
				fly_t = 1.4
				dash_cd = 1.0
				return true
			_mk_dash(bd, 5.6, 0.2)
			dash_cd = 1.2
		"tierra":
			launch_v = bd * (9.0 if purpose == "dodge" else 12.5)
			vy = 8.4
			position.y += 0.01
			air = true
			launch_t = 0.8
			earth_buff = 2.2
			dash_cd = 1.6
			Fx.burst(game, position - bd * 0.4, c, 10, 3.0, 0.4)
			return true
		"aire":
			if wind_t > 0.0:
				launch_v = bd * 15.0
				vy = 7.8
				position.y += 0.01
				air = true
				launch_t = 0.8
				wind_t = 0.0
				dash_cd = 2.2
				Fx.burst(game, position, c, 12, 4.0, 0.4)
				return true
			wind_t = 4.0
			dash_cd = 0.5
			return true
		"luz":
			_mk_dash(bd, 3.8, 0.15)
			dash_cd = 0.55
		"oscuridad":
			_mk_dash(bd, minf(12.0, d - 2.0) if purpose == "close" else 6.0, 0.22)
			dash_cd = 1.2
		"magia":
			return false
		_:
			_mk_dash(bd, 5.0, 0.2)
			dash_cd = 1.2
	return true


## Embestida hacia donde va el rival (botLunge)
func _lunge(t, range_: float) -> bool:
	var tv: Vector3 = t.velocity if "velocity" in t else Vector3.ZERO
	var P := Vector3(t.global_position.x + tv.x * 0.3, 0, t.global_position.z + tv.z * 0.3)
	var v := Vector3(P.x - position.x, 0, P.z - position.z)
	var L := v.length() - range_ * 0.55
	if L < 0.8 or dash_cd > 0.0 or root_t > 0.0:
		return false
	v = v.normalized()
	var dist := minf(7.5, L)
	_mk_dash(v, dist, 0.16 + dist * 0.02, uk != "" and not el_move)
	dash_cd = 1.5
	lunge_atk = true
	dash_was_close = true
	yaw = atan2(v.x, v.z)
	return true


func _evade(t, d: float, dr: Vector3) -> void:
	guard_t = 0.0
	mode = "neutral"
	mode_t = randf_range(0.7, 1.3)
	combo_left = 0
	if not atk.is_empty() and float(atk.get("w", 0.0)) > 0.0:
		atk = {}
	if dash_cd <= 0.0 and randf() < 0.6 and _shift(t, d, dr, "dodge" if randf() < 0.5 else "away"):
		return
	evade_t = randf_range(0.4, 0.6)


func _chg_ok() -> bool:
	return _now() >= chg_next and _now() >= float(PV["chgG"])


func _chg_use() -> void:
	chg_next = _now() + randf_range(8.0, 12.0)
	PV["chgG"] = _now() + (randf_range(3.5, 5.0) if Game.sel_mode == "asedio" else randf_range(2.5, 4.0))


func _imbue() -> void:
	if no_el or weapon == "arco" or imb_cd > 0.0 or imbue_t > 0.0:
		return
	imb_cd = 14.0
	imbue_t = 8.0
	if el == "rayo":
		var vr := VfxRayo.get_for(game)
		if vr:
			vr.charge(self)
			vr.blade_on(self)
	elif el == "fuego" and VfxFuego.get_for(game):
		VfxFuego.get_for(game).blade_on(self)
	else:
		Fx.burst(game, center(), _col(), 20, 4.0, 0.5)


## Sale de un atasco contra una pared o un grupo (unstick)
func _unstick(dt: float, t) -> void:
	if not alive or not dash.is_empty() or not atk.is_empty() or position.y > 0.05:
		return
	if _us.is_empty():
		_us = {"x": position.x, "z": position.z, "t": 0.0, "dt": 0.0, "side": 1.0 if randf() < 0.5 else -1.0, "tries": 0}
	var want := Vector2(vel.x, vel.z).length()
	_us["t"] = float(_us["t"]) + dt
	if float(_us["t"]) >= 1.2:
		var mv := Vector2(position.x - float(_us["x"]), position.z - float(_us["z"])).length()
		var far := Vector2(t.global_position.x - position.x, t.global_position.z - position.z).length() > 3.0
		if mv < 0.35 and far and (want > 0.4 or mode == "engage"):
			_us["dt"] = 1.6
			_us["tries"] = int(_us["tries"]) + 1
			if int(_us["tries"]) > 2:
				_us["side"] = -float(_us["side"])
				_us["tries"] = 0
		else:
			_us["tries"] = 0
		_us["t"] = 0.0
		_us["x"] = position.x
		_us["z"] = position.z
	if float(_us["dt"]) > 0.0:
		_us["dt"] = float(_us["dt"]) - dt
		var dd := Vector3(t.global_position.x - position.x, 0, t.global_position.z - position.z)
		if dd.length_squared() < 0.01:
			dd = Vector3(0, 0, 1)
		dd = dd.normalized()
		var sd := float(_us["side"])
		var side := Vector3(-dd.z * sd, 0, dd.x * sd)
		var sp := maxf(2.4, want)
		position += side * sp * dt + dd * sp * 0.25 * dt
		vel = side * sp
		yaw = atan2(side.x, side.z)


func _colliders() -> Array:
	if game and is_instance_valid(game.map) and "colliders" in game.map:
		return game.map.colliders
	return []


func _ai(dt: float, target, d: float, dir: Vector3, tp: Vector3) -> void:
	if S.is_empty():
		ai_init()
	if (guard_t > 0.0) != _pg:
		_pg = guard_t > 0.0
		if _pg:
			Fighter.st("bloqueos")
	if mode != _pmode:
		_pmode = mode
		Fighter.st("modo_" + mode)
	var now := _now()
	for k in ["entry_t", "mode_t", "evade_t", "feint_t", "retreat_cd", "sprint_t", "fly_t", "wind_t", "earth_buff", "cast_t", "imbue_t", "imb_cd", "shot_cd", "msh_t"]:
		set(k, float(get(k)) - dt)
	if charging:
		charge_t -= dt
	if float(sx.get("noDash", 0.0)) > 0.0:
		sprint_t = 0.0
		fly_t = 0.0
	if float(sx.get("noAtk", 0.0)) > 0.0:
		charging = false
		shot_cd = maxf(shot_cd, 0.2)
	if blocked and guard_t <= 0.0:
		blocked = false
		if randf() < 0.6:
			counter = true
			combo_t = -1.0
	if fly_t > 0.0:
		stam = maxf(0.0, stam - 30.0 * dt)
		if stam <= 0.0:
			fly_t = 0.0
	if sprint_t > 0.0:
		stam = maxf(0.0, stam - 48.0 * dt)
		if stam <= 0.0:
			sprint_t = 0.0
		if not _spr and el == "rayo":
			charged_hit = true
	_spr = sprint_t > 0.0
	if el == "magia":
		if msh_t <= 0.0:
			msh_on = false
		if not msh_on:
			msh = minf(150.0, msh + 9.0 * dt)
		if msh_broken and msh >= 75.0:
			msh_broken = false
	# Reacciones pendientes (en oleadas no se cortan sus propios golpes)
	var cm := _ol() and (not atk.is_empty() or charging)
	for i in range(react_q.size() - 1, -1, -1):
		react_q[i][0] = float(react_q[i][0]) - dt
		if float(react_q[i][0]) <= 0.0:
			var fn: Callable = react_q[i][1]
			react_q.remove_at(i)
			if alive and stun <= 0.0 and not cm:
				fn.call()
	if not alive:
		return
	var t = target
	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var melee: bool = (W["mode"] != "ranged" and has_spear) or (weapon == "lanza" and not has_spear)
	var range_: float = 1.6 if (weapon == "lanza" and not has_spear) else (float(W["combo"][0]["range"]) if W["mode"] != "ranged" else 14.0)
	var t_fwd: Vector3 = t.fwd_of(t.yaw)
	var facing_me: bool = t_fwd.dot(-dir) > 0.6
	var t_atk = t.atk if not t.atk.is_empty() else null
	var pve: bool = _is_pve() and t == game.player

	# Rondar sin turno en oleadas y jefes (circulo segun la raza)
	if _ol() and pve and melee and atk.is_empty() and not charging and stun <= 0.0 and dash.is_empty() and d < 10.0 and not game.tok_ok(self):
		circ_t -= dt
		if circ_t <= 0.0:
			circ_t = randf_range(1.0, 2.0) if fac in ["bandidos", "elfos_osc"] else randf_range(1.8, 3.6)
			circ_dir = -1.0 if randf() < 0.5 else 1.0
			circ_r = randf_range(3.0, 3.8) if fac in ["horda", "demonios"] else randf_range(3.6, 4.8)
		var pp: Vector3 = t.global_position
		var an := atan2(position.x - pp.x, position.z - pp.z) + circ_dir * 0.35
		for o in game.enemies:
			if o == self or not is_instance_valid(o) or not o.alive:
				continue
			var dd := Vector2(position.x - o.position.x, position.z - o.position.z).length()
			if dd < 2.4 and dd > 0.01:
				var ao := atan2(o.position.x - pp.x, o.position.z - pp.z)
				var df := wrapf(an - ao, -PI, PI)
				an += (1.0 if df >= 0.0 else -1.0) * 0.25
		var cols := _colliders()
		var blk := func(x: float, z: float) -> bool:
			for c in cols:
				if Vector2(x - float(c["x"]), z - float(c["z"])).length() < float(c["r"]) + 0.7:
					return true
			return false
		var gx := pp.x + sin(an) * circ_r
		var gz := pp.z + cos(an) * circ_r
		if blk.call(gx, gz):
			circ_dir *= -1.0
			an += circ_dir * 0.9
			gx = pp.x + sin(an) * circ_r
			gz = pp.z + cos(an) * circ_r
			if blk.call(gx, gz):
				_tok_by = now + 2.5
		if orb_s.is_empty() or now - float(orb_s["t"]) > 0.9:
			if not orb_s.is_empty() and Vector2(position.x - float(orb_s["x"]), position.z - float(orb_s["z"])).length() < 0.35 and d < 3.2:
				_tok_by = now + 2.5
				circ_dir *= -1.0
			orb_s = {"x": position.x, "z": position.z, "t": now}
		if not (now < _tok_by):
			var v := Vector3(gx - position.x, 0, gz - position.z)
			var vd := maxf(0.001, v.length())
			var sp: float = float(def["speed"]) * (0.75 if vd > 2.0 else 0.45)
			vel = vel.lerp(v / vd * sp, minf(1.0, dt * 6.0))
			position += vel * dt
			yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 8.0))
			mode = "neutral"
			_keep_in_arena()
			_sync(dt)
			return

	# Reaccion al golpe del rival
	if t_atk != null and not is_same(t_atk, _seen_atk) and d < 5.0 and facing_me and not passive:
		_seen_atk = t_atk
		if t == game.player:
			BotStyle.rec("threat")
		var rt := float(S["react"]) * randf_range(0.75, 1.35)
		if randf() < (0.9 if _is_duel() and weapon == "dagas" else 0.55):
			_react_push(rt, func():
				var r := randf()
				if el == "magia" and not msh_broken and r < 0.6:
					msh_on = true
					msh_t = 0.7
					return
				var v2 := Vector3(t.global_position.x - position.x, 0, t.global_position.z - position.z)
				var d2 := v2.length()
				var dr2 := v2 / d2 if d2 > 0.0 else Vector3(0, 0, 1)
				if _is_duel() and weapon == "dagas" and atk.is_empty():
					_evade(t, d2, dr2)
					return
				if weapon == "espada" and t.weapon == "lanza" and guard_broken_t <= 0.0 and guard > 25.0:
					guard_t = 0.5
					guard_at = _now() if randf() < 0.5 else _now() - 0.3
					mode = "engage"
					combo_left = maxi(combo_left, 3)
					return
				if r < float(S["dodgeThreat"]) * 0.8 + float(TT["dodge"]) * 0.3 and dash_cd <= 0.0:
					_shift(t, d2, dr2, "dodge")
					return
				if weapon == "espada" and t.weapon == "martillo":
					if dash_cd <= 0.0 and randf() < 0.5:
						_shift(t, d2, dr2, "dodge")
					else:
						evade_t = 0.45
					return
				if r < 0.8 and randf() < 0.3 + float(TT["guard"]) + (0.1 if weapon == "espada" else 0.0) and (uk != "" or sg_type != "" or _is_duel()) and guard_broken_t <= 0.0:
					guard_t = 0.5
					guard_at = _now() if randf() < 0.3 else _now() - 0.3
					return
				if randf() < 0.3 and not air:
					vy = 5.4
					position.y += 0.01
					air = true)
	if t_atk == null:
		_seen_atk = null
	# Esquivar proyectiles del jugador
	for p in game.projs:
		if not is_instance_valid(p) or p.hostile:
			continue
		var pid: int = p.get_instance_id()
		if seen_proj.has(pid):
			continue
		var rel := Vector3(position.x - p.position.x, 0, position.z - p.position.z)
		var dd := rel.length()
		if dd > 12.0:
			continue
		var vh := Vector3(p.vel.x, 0, p.vel.z)
		if vh.length() < 1.0 or rel.normalized().dot(vh.normalized()) < 0.93:
			continue
		seen_proj[pid] = true
		if randf() > float(S["dodgeThreat"]) + 0.15:
			continue
		var rt2 := float(S["react"]) * randf_range(0.8, 1.4)
		if dd / vh.length() < rt2:
			continue
		_react_push(rt2, func():
			if el == "magia" and not msh_broken:
				msh_on = true
				msh_t = 0.8
			elif dash_cd <= 0.0 and randf() < 0.6:
				_shift(t, d, dir, "dodge")
			elif not air:
				vy = 5.4
				position.y += 0.01
				air = true)
	if seen_proj.size() > 64:
		seen_proj.clear()

	# Dash en curso
	if not dash.is_empty():
		position += (dash["dir"] as Vector3) * float(dash["v"]) * dt
		dash["t"] = float(dash["t"]) - dt
		if not dash.get("plain", false):
			if el == "rayo":
				var vr := VfxRayo.get_for(game)
				if vr:
					vr.run(self)
			elif el == "fuego" and VfxFuego.get_for(game):
				VfxFuego.get_for(game).run(self)
			elif randf() < 0.5:
				Fx.burst(game, position + Vector3(0, 1, 0), _col(), 2, 1.0, 0.3)
			if el == "rayo" and not _rayo_hit and Vector2(t.global_position.x - position.x, t.global_position.z - position.z).length() < 1.3:
				_rayo_hit = true
				t.hurt(12.0 * dmg_k, global_position, self, {"cat": "ability"})
		if float(dash["t"]) <= 0.0:
			dash = {}
			if lunge_atk:
				lunge_atk = false
				mode = "engage"
				combo_left = maxi(combo_left, 3)
				mode_t = maxf(mode_t, 1.2)
				chase_hit = 0.6
				think = 0.0
		_keep_in_arena()
		_sync(dt)
		return
	if chase_hit > 0.0:
		chase_hit -= dt

	# Aviso del golpe (windup)
	if not atk.is_empty() and float(atk.get("w", 0.0)) > 0.0:
		atk["w"] = float(atk["w"]) - dt
		vel *= 0.8
		if chase_hit > 0.0 and d > range_ * 0.6:
			position += dir * dt * 7.0
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 10.0))
		_drive()
		if float(atk["w"]) <= 0.0:
			Sfx.swing(atk["step"].get("heavy", false), weapon)
			_gritar()
		_keep_in_arena()
		_sync(dt)
		return
	# Guardia: el martillo y las dagas no aguantan mucho bloqueando en duelo
	if guard_t > 0.0 and _is_duel() and weapon == "martillo" and guard < 40.0:
		guard_t = 0.0
		mode = "engage"
		combo_left = 2
	if guard_t > 0.0 and _is_duel() and (guard < 40.0 or weapon == "dagas"):
		if weapon == "dagas" and guard >= 40.0 and d < 2.6 and randf() < 0.6:
			guard_t = 0.0
			mode = "engage"
			counter = true
			combo_left = 3
			mode_t = 2.0
		else:
			_evade(t, d, dir)
	if guard_t > 0.0:
		vel *= 0.8
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 12.0))
		_keep_in_arena()
		_sync(dt)
		return
	if msh_on:
		vel *= 0.85
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 10.0))
		_sync(dt)
		return
	# Martillo cargando el golpe pesado
	if charging:
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 8.0))
		vel *= 0.85
		position += dir * dt * 1.5
		if model and model.has_anim("block"):
			model.drive("block", 0.06)
		if charge_t <= 0.0:
			charging = false
			if d < range_ + 1.2:
				atk = {"step": HAMMER_HEAVY, "t": 0.0, "done": false, "w": 0.0}
				Sfx.swing(true, "martillo")
		elif d > range_ + 4.0:
			charging = false
		_keep_in_arena()
		_sync(dt)
		return
	# Golpe en curso
	if not atk.is_empty():
		var st: Dictionary = atk["step"]
		var k := (1.35 if wind_t > 0.0 else 1.0) * (1.6 if imbue_t > 0.0 and el == "aire" and weapon == "martillo" else 1.0)
		var t0 := float(atk["t"])
		_tick_attack(dt * k, target)
		if not atk.is_empty() and float(atk["t"]) < float(st["hit"]) and root_t <= 0.0:
			position += fwd() * dt * 2.2
		if t0 < float(st["hit"]) and not atk.is_empty() and atk["done"] and imbue_t > 0.0 and el == "aire" and weapon in ["espada", "dagas"]:
			var from := global_position + Vector3(0, 1.3, 0)
			game.enemy_shoot(from, (t.global_position + Vector3(0, 1.1, 0)) - from, 30.0, float(st["dmg"]) * 0.6 * dmg_k, Game.el_color("aire"), 0.25)
		if atk.is_empty():
			combo_t = 0.5
		vel *= 0.8
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 10.0))
		_keep_in_arena()
		_sync(dt)
		return
	if cast_t > 0.0:
		vel *= 0.85
		_sync(dt)
		return
	# Lanza clavada en el suelo: ir a buscarla
	if weapon == "lanza" and not has_spear and spear_at != null:
		var sa: Vector3 = spear_at
		if Vector2(position.x - sa.x, position.z - sa.z).length() < 1.4:
			has_spear = true
			Fighter.st("lanza_recogida")
			spear_cd = now + 12.0
			if is_instance_valid(spear_node):
				spear_node.queue_free()
			spear_node = null
			if model and model.weapon_r:
				model.weapon_r.visible = true
			spear_at = null
		elif d > 1.6 or t_atk == null:
			var sd := Vector2(position.x - sa.x, position.z - sa.z).length()
			var v3 := Vector3(sa.x - position.x, 0, sa.z - position.z).normalized()
			if sd > 5.0 and dash_cd <= 0.0 and root_t <= 0.0:
				if _shift(t, sd, v3, "close") and not dash.is_empty():
					dash["t"] = minf(float(dash["t"]), (sd - 0.8) / float(dash["v"]))
			vel = vel.lerp(v3 * float(def["speed"]), minf(1.0, dt * 6.0))
			position += vel * dt
			yaw = lerp_angle(yaw, atan2(v3.x, v3.z), minf(1.0, dt * 8.0))
			_keep_in_arena()
			_sync(dt)
			return
	far_t = far_t + dt if d > 8.0 else 0.0
	# Contra un martillo en duelo: esquivar el golpe y castigar la recuperacion
	if _is_duel() and melee and weapon != "martillo":
		if t.weapon == "martillo":
			var swinging: bool = not t.atk.is_empty() and not t.atk.get("done", false)
			var recov: bool = not t.atk.is_empty() and t.atk.get("done", false)
			if swinging and d < 4.4 and evade_t <= 0.0 and randf() < dt * 6.0:
				evade_t = 0.45
				mode = "neutral"
				mode_t = 0.35
			elif recov and d < 4.6:
				evade_t = 0.0
				mode = "engage"
				combo_left = maxi(combo_left, 3 if weapon == "espada" else 2)
				counter = true
	# Espada contra lanza: meterse dentro de su alcance
	if melee and weapon == "espada" and mode != "retreat" and t.weapon == "lanza" and d < 9.0:
		evade_t = 0.0
		if d > range_ - 0.2:
			mode = "engage"
			combo_left = maxi(combo_left, 3)
			mode_t = maxf(mode_t, 1.5)
		if d > 4.0 and dash_cd <= 0.0 and randf() < dt * 1.5 and _shift(t, d, dir, "close"):
			_sync(dt)
			return
	# Contra arco o baculo: acercarse siempre
	if melee and mode != "retreat" and t.weapon in ["arco", "baculo"] and d > 5.0:
		mode = "engage"
		combo_left = maxi(combo_left, 3)
		mode_t = maxf(mode_t, 1.5)
		evade_t = 0.0
	# Perseguir al que huye (kite): embestida, vuelo de fuego, sprint de rayo
	if not (uk != "" and not el_move) and root_t <= 0.0:
		var tv: Vector3 = t.velocity
		var away := tv.dot(dir) > 1.5
		var mk := "pl" if t == game.player else str(t.weapon) + "|" + str(t.el)
		var L := int(BotStyle.KITEM.get(mk, 0))
		if melee and mode != "retreat" and d > range_ + 1.0:
			if away:
				away_t += dt
				if away_t > 0.8:
					away_t = 0.0
					kite += 1
		else:
			away_t = 0.0
			if d <= range_ + 0.3:
				kite = 0
		if dash_was_close and dash.is_empty() and launch_t <= 0.0:
			dash_was_close = false
			if d > range_ + 1.0:
				kite += 1
		var thr := 1 if L >= 2 else (2 if L >= 1 else 3)
		if melee and mode != "retreat" and away and d > range_ + 0.6 and d < 7.0 and fly_t <= 0.0 and sprint_t <= 0.0 and dash_cd <= 0.0 and randf() < dt * 4.0 and Game.sel_mode != "asedio" and _lunge(t, range_):
			_sync(dt)
			return
		if melee and mode != "retreat" and kite >= thr and d > maxf(4.0, range_ + 1.5) and fly_t <= 0.0 and sprint_t <= 0.0:
			if el == "fuego" and stam > 30.0:
				fly_t = 8.0
				chase_fly = true
				chase_mob = true
				kite = 0
				BotStyle.KITEM[mk] = L + 1
			elif el == "rayo" and stam > 30.0:
				sprint_t = 8.0
				chase_mob = true
				kite = 0
				BotStyle.KITEM[mk] = L + 1
		if d < 4.0 and (mode == "retreat" or not melee) and fly_t <= 0.0 and sprint_t <= 0.0 and randf() < dt * 2.0:
			if el == "fuego" and stam > 40.0:
				fly_t = 1.6
				chase_fly = false
			elif el == "rayo" and stam > 40.0:
				sprint_t = 1.2
	if chase_mob and (fly_t > 0.0 or sprint_t > 0.0):
		if not melee or mode == "retreat":
			fly_t = 0.0
			sprint_t = 0.0
			chase_mob = false
		elif d <= range_ + 0.25 or (d < 6.5 and dash_cd <= 0.0):
			fly_t = 0.0
			sprint_t = 0.0
			chase_mob = false
			mode = "engage"
			combo_left = maxi(combo_left, 3)
			close_t = 1.0
			think = 0.0
			chase_hit = 0.6
			if d > range_ + 0.3 and _lunge(t, range_):
				_sync(dt)
				return
	else:
		chase_mob = false
	if fly_t <= 0.0:
		chase_fly = false
	# Lanza contra espada o dagas pegadas: tomar distancia
	if melee and weapon == "lanza" and has_spear and t.weapon in ["espada", "dagas"] and d < range_ * 0.6 and evade_t <= 0.0:
		if dash_cd <= 0.0 and randf() < dt * 3.0 and _shift(t, d, dir, "away"):
			_sync(dt)
			return
		evade_t = 0.4
		mode = "neutral"
		mode_t = 0.3
	# Cerca del rival: entrar a pelear
	if d < range_ + 0.4 and mode != "retreat" and evade_t <= 0.0 and not (_is_duel() and weapon == "dagas" and t_atk != null):
		close_t += dt
		if close_t > 0.6 and mode != "engage":
			mode = "engage"
			combo_left = maxi(2, int(round(float(S["comboLen"]))))
			mode_t = randf_range(1.5, 3.0)
	else:
		close_t = 0.0

	# Pensar: definitiva, poderes, cargar el arma, retirarse y modo de pelea
	if think <= 0.0:
		think = randf_range(0.12, 0.26)
		var pm := mode
		var hp_f := hp / max_hp
		var t_hp: float = t.hp / t.max_hp
		var t_vuln: bool = t.stun_t > 0.0 or t.root_t > 0.0 or (not t.on_ground and not t.fly)
		if _think_abilities(t, d, dir, range_, melee, hp_f, t_hp, t_vuln, t_atk != null):
			_sync(dt)
			return
		if melee and d < 6.0 and randf() < float(S["imbueRate"]) * 0.25:
			_imbue()
		if retreat_cd <= 0.0 and not _no_back() and hp_f < maxf(float(S["retreatHp"]), float(TT["retreat"])) and t_hp > hp_f and not (_is_duel() and weapon == "martillo") and not (t.weapon in ["arco", "baculo"]):
			mode = "retreat"
			mode_t = randf_range(0.9, 1.5) if weapon == "dagas" else randf_range(2.0, 3.5)
			retreat_cd = 14.0 if weapon == "dagas" else 10.0
		elif mode != "retreat" or mode_t <= 0.0:
			if t_vuln or t_hp < (0.4 if _is_duel() else 0.25):
				mode = "engage"
				combo_left = int(round(float(S["comboLen"]))) + 1
				mode_t = 3.0
			elif mode == "neutral" and randf() < maxf(0.55 if _is_duel() else 0.35, float(S["aggr"]) * 0.4 + float(TT["aggression"]) * 0.3):
				mode = "engage"
				combo_left = maxi(2, int(round(float(S["comboLen"]) + randf_range(-1.0, 1.0))))
				mode_t = randf_range(2.5, 4.5)
			elif mode_t <= 0.0:
				mode = "neutral"
				mode_t = randf_range(0.25, 0.7) if _is_duel() else randf_range(0.5, 1.3)
		if _is_duel() and melee and mode == "neutral" and not facing_me and d < 9.0 and randf() < 0.5:
			mode = "engage"
			combo_left = 3
			mode_t = 2.5
		if _is_duel() and mode == "engage" and pm != "engage" and weapon == "dagas":
			combo_left += 3
		if _is_duel() and weapon == "martillo" and mode == "neutral" and randf() < 0.5:
			mode = "engage"
			combo_left = 2
			mode_t = randf_range(2.0, 3.5)
		if _is_duel() and weapon == "lanza" and has_spear and mode == "neutral" and d < range_ + 1.2 and d > range_ * 0.5 and randf() < 0.5:
			mode = "engage"
			combo_left = 3
			mode_t = randf_range(2.0, 3.0)
		if _is_duel() and not melee and d < 6.0 and dash_cd <= 0.0 and randf() < 0.5:
			if _shift(t, d, dir, "away"):
				_sync(dt)
				return
		if melee and d > 9.0 and mode == "engage" and randf() < 0.4 + float(S["dashRate"]) * 0.5:
			if _shift(t, d, dir, "close"):
				_sync(dt)
				return
		if el == "aire" and wind_t > 0.0 and melee and d > 5.0 and d < 14.0 and randf() < 0.5:
			if _shift(t, d, dir, "close"):
				_sync(dt)
				return
		# Dagas: lanzar cuchillos de lejos
		if weapon == "dagas":
			if knives < 6:
				knife_t += dt
				if knife_t >= 3.0:
					knife_t = 0.0
					knives += 1
			if knives > 0 and d > 4.0 and d < 12.0 and randf() < 0.02:
				knives -= 1
				cast_t = 0.2
				Sfx.swing(false, "dagas")
				var from := global_position + Vector3(0, 1.5, 0)
				game.enemy_shoot(from, _aim(t, 38.0) - from, 38.0, 15.1 * dmg_k, _col(), 0.3)
				var kp = game.projs[game.projs.size() - 1]
				kp.grav = 2.0
				kp.life = 1.4
				kp.orient = true
				if model and is_instance_valid(model.weapon_r):
					var kv: Node3D = model.weapon_r.duplicate()
					kv.visible = true
					kp.use_model(kv)
					kv.transform = Transform3D(Basis.IDENTITY.scaled(model.weapon_r.global_transform.basis.get_scale()), Vector3.ZERO)
		# Lanza: arrojarla desde lejos y luego ir a buscarla
		if weapon == "lanza" and has_spear and d > 8.0 and d < 20.0:
			var go := false
			if pve:
				go = d > 9.0 and now > spear_cd and not _spear_flying() and randf() < 0.006
			elif _is_duel():
				go = (far_t > 1.2 or t.velocity.dot(dir) > 2.0) and randf() < 0.35
			else:
				go = d > 9.0 and randf() < 0.05
			if go:
				_throw_spear(t)
				_sync(dt)
				return
		if not air and root_t <= 0.0 and randf() < float(S["jumpRate"]) * 0.08:
			vy = 5.4
			position.y += 0.01
			air = true

	# Distancia que busca y movimiento
	var ranged := not melee
	var want_d: float = clampf(float(S["prefDist"]) * 1.4, 8.0, 14.0) if ranged else (range_ * 0.75 if mode == "engage" else maxf(range_ + 1.2, minf(float(S["prefDist"]) + 1.0, 6.0)))
	if weapon == "lanza" and has_spear:
		want_d = range_ * 0.85 if mode == "engage" else range_ + 1.6
	if _is_duel():
		if weapon == "martillo":
			want_d = range_ * 0.7 if mode == "engage" else range_ * 0.9
		elif weapon == "dagas":
			want_d = range_ * 0.6 if mode == "engage" else 3.6
		elif ranged:
			want_d = 12.0
	var nb := _no_back()
	if nb:
		want_d = minf(want_d, range_ * 0.8)
		if mode == "retreat":
			mode = "engage"
	var mv := Vector3.ZERO
	var perp := Vector3(-dir.z, 0, dir.x)
	if evade_t > 0.0:
		mv = -dir + perp * strafe * 0.7
	elif mode == "retreat":
		mv = -dir + perp * strafe * 0.5
		if el == "luz" and cd_e <= 0.0 and not no_ab:
			_cast_slot(1, t)
	elif d > want_d + 0.5:
		mv = dir
	elif d < want_d - 1.2:
		mv = -dir
	else:
		if strafe_t <= 0.0:
			strafe_t = randf_range(0.7, 2.0)
			strafe *= -1.0
			if randf() < 0.25:
				feint_t = 0.35
		mv = perp * strafe * (0.45 + float(TT["flank"]) * 0.4 + (0.35 if weapon == "dagas" else 0.0))
		if feint_t > 0.0:
			mv += dir * 0.9
	if nb:
		var fw := mv.dot(dir)
		if fw < 0.0:
			mv -= dir * fw
		if d > range_ * 0.85:
			mv += dir * 0.85
	# Dagas en duelo: ir a la espalda
	if _is_duel() and weapon == "dagas" and mode == "engage" and d > 1.3 and evade_t <= 0.0:
		var bp := Vector3(tp.x - t_fwd.x * 1.3 - position.x, 0, tp.z - t_fwd.z * 1.3 - position.z)
		if bp.length_squared() > 0.04:
			mv = bp.normalized()
	# A distancia: no quedar contra el borde
	if not melee:
		var rr := Vector2(position.x, position.z).length()
		var lim := Game.arena_r - 8.0
		if rr > lim and rr > 0.0 and not (game and game.siege):
			var ix := -position.x / rr
			var iz := -position.z / rr
			var kk := minf(2.0, (rr - lim) / 3.0)
			var o := mv.x * ix + mv.z * iz
			if o < 0.0:
				mv.x -= ix * o
				mv.z -= iz * o
			var tx := -iz
			var tz := ix
			var sg := -1.0 if tx * dir.x + tz * dir.z > 0.0 else 1.0
			mv.x += ix * kk + tx * sg * 0.6
			mv.z += iz * kk + tz * sg * 0.6
	# Atascado contra algo: rodearlo
	if _stk.is_empty():
		_stk = {"x": position.x, "z": position.z, "t": now, "n": 0}
	var cols2 := _colliders()
	if now < _un_t:
		mv = _un_d
	elif now - float(_stk["t"]) > 1.1:
		var moved := Vector2(position.x - float(_stk["x"]), position.z - float(_stk["z"])).length()
		if mv.length_squared() > 0.15 and moved < 0.35 and atk.is_empty() and not charging:
			_stk["n"] = int(_stk["n"]) + 1
			var m := mv.normalized()
			var best := Vector3(-m.z, 0, m.x)
			var bs := -1.0
			for sgn in [1.0, -1.0]:
				var c := (Vector3(-m.z * sgn, 0, m.x * sgn) + m * 0.35).normalized()
				var fr := 99.0
				for kc in cols2:
					fr = minf(fr, Vector2(float(kc["x"]) - (position.x + c.x * 2.0), float(kc["z"]) - (position.z + c.z * 2.0)).length() - float(kc["r"]))
				if fr > bs:
					bs = fr
					best = c
			_un_d = best
			_un_t = now + 0.7 + 0.25 * int(_stk["n"])
			mv = best
			if int(_stk["n"]) >= 3:
				var nd := 1e9
				var nc = null
				for kc in cols2:
					var dd := Vector2(float(kc["x"]) - position.x, float(kc["z"]) - position.z).length() - float(kc["r"])
					if dd < nd:
						nd = dd
						nc = kc
				if nc != null and nd < 0.8:
					var ox := position.x - float(nc["x"])
					var oz := position.z - float(nc["z"])
					var ol := maxf(0.001, Vector2(ox, oz).length())
					position.x = float(nc["x"]) + ox / ol * (float(nc["r"]) + 0.9)
					position.z = float(nc["z"]) + oz / ol * (float(nc["r"]) + 0.9)
				_stk["n"] = 0
		else:
			_stk["n"] = 0
		_stk["x"] = position.x
		_stk["z"] = position.z
		_stk["t"] = now
	# Puestos alrededor del jugador (surSlots) y espera sin turno
	var sa_e := 0.0
	if not is_nan(slot_a):
		sa_e = wrapf(slot_a - atan2(position.x - t.global_position.x, position.z - t.global_position.z), -PI, PI)
	if pve and melee and d < 7.0 and atk.is_empty() and not charging and not is_boss and pat.is_empty() and not game.tok_ok(self):
		if now > _orb_t:
			_orb = -1.0 if randf() < 0.5 else 1.0
			_orb_t = now + randf_range(1.5, 3.0)
		var k2 := -0.9 if d < 4.2 else (0.5 if d > 5.4 else 0.0)
		var ob := _orb * 0.7
		if not is_nan(slot_a):
			ob = clampf(sa_e * 1.6, -0.9, 0.9)
		mv = Vector3(dir.x * k2 - dir.z * ob, 0, dir.z * k2 + dir.x * ob)
	if pve and melee and d >= 7.0 and d < 18.0 and not is_nan(slot_a) and atk.is_empty() and not charging and mode != "retreat" and not is_boss:
		var pq := Vector3(t.global_position.x + sin(slot_a) * 5.0 - position.x, 0, t.global_position.z + cos(slot_a) * 5.0 - position.z)
		var ql := maxf(0.001, pq.length())
		var w := minf(1.0, absf(sa_e) * 1.3)
		mv = Vector3(dir.x * (1.0 - w) + pq.x / ql * w, 0, dir.z * (1.0 - w) + pq.z / ql * w)
	# Rodear columnas y muros
	if mv.length_squared() > 0.01 and position.y < 1.5:
		for c in cols2:
			var ox := float(c["x"]) - position.x
			var oz := float(c["z"]) - position.z
			var od := Vector2(ox, oz).length()
			var cr := float(c["r"])
			if od > cr + 3.0 or od < 0.01:
				continue
			var ml := mv.length()
			if (ox * mv.x + oz * mv.z) / ml <= 0.0:
				continue
			if absf(ox * mv.z - oz * mv.x) / ml > cr + 0.9:
				continue
			var tx := -oz / od
			var tz := ox / od
			if tx * mv.x + tz * mv.z < 0.0 or (absf(tx * mv.x + tz * mv.z) < 0.05 and strafe < 0.0):
				tx = -tx
				tz = -tz
			var kk := 1.6 * (1.0 - od / (cr + 3.0)) + 0.4
			mv.x += tx * kk * ml
			mv.z += tz * kk * ml
	# Separarse de los companeros
	for o in mates():
		if o == self or not is_instance_valid(o) or not o.alive:
			continue
		var dx: float = position.x - o.position.x
		var dz: float = position.z - o.position.z
		var dd := Vector2(dx, dz).length()
		if dd < 1.4 and dd > 0.0:
			mv.x += dx / dd * (1.4 - dd)
			mv.z += dz / dd * (1.4 - dd)
	if mv.length_squared() > 1.0:
		mv = mv.normalized()
	var spd: float = float(def["speed"]) * (0.5 if slow > 0.0 else 1.0) * (game.abk.slow_k(self) if game.abk else 1.0) * (0.85 if ranged else 1.0) * (1.5 if wind_t > 0.0 else 1.0)
	if evade_t > 0.0:
		spd *= 1.2
	if sprint_t > 0.0:
		spd = 15.0
	if fly_t > 0.0:
		spd = 10.0
	if root_t > 0.0:
		spd = 0.0
		vel = Vector3.ZERO
	if passive:
		spd = 0.0
	vel = vel.lerp(mv * spd, minf(1.0, dt * 7.0))
	position += vel * dt
	if fly_t > 0.0:
		var ty := 1.4 if chase_fly else 5.0
		position.y = lerpf(position.y, ty, minf(1.0, dt * 2.0))
		var vf := VfxFuego.get_for(game)
		if vf:
			vf.run(self)
		elif randf() < 0.5:
			Fx.burst(game, position + Vector3(0, 0.05, 0), Game.el_color("fuego"), 3, 6.0, 0.35)
	elif position.y > 0.05 and not air:
		air = true
	if sprint_t > 0.0:
		var vr := VfxRayo.get_for(game)
		if vr:
			vr.run(self)
	if wind_t > 0.0 and randf() < 0.4:
		Fx.burst(game, position + Vector3(0, randf_range(0.2, 1.5), 0), Game.el_color("aire"), 1, 2.0, 0.3)
	yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * (10.0 if d < 10.0 else 5.0)))
	_unstick(dt, t)
	# Dagas en duelo: buscar la apertura y salir del peligro
	if _is_duel() and weapon == "dagas" and mode != "engage" and d < (4.5 if facing_me else 9.0) and atk.is_empty():
		var opening: bool = (t_atk != null and t_atk.get("done", false)) or not facing_me or t.stun_t > 0.0 or t.guard_broken_t > 0.0
		if opening:
			evade_t = 0.0
			mode = "engage"
			combo_left = 4
			mode_t = 2.0
			if d > 2.6 and dash_cd <= 0.0:
				_shift(t, d, dir, "close")
	if _is_duel() and weapon == "dagas" and mode == "engage" and atk.is_empty():
		var danger: bool = (t_atk != null and not t_atk.get("done", false) and d < 4.0 and facing_me) or now - press_at < 0.4
		if danger:
			_evade(t, d, dir)
	# Atacar
	if melee and not passive:
		var can: bool = d < range_ + 0.25 + (1.3 if chase_hit > 0.0 else 0.0) and mode != "retreat"
		if can and pve:
			can = now >= next_atk and game.tok_ok(self) and (now - float(game.last_wind) > 0.33 or not pat.is_empty())
		if can and (mode == "engage" or counter or randf() < dt * (3.0 if _is_duel() else 1.5)) and float(sx.get("noAtk", 0.0)) <= 0.0:
			if weapon == "martillo" and has_spear and (randf() < 0.3 or t.stun_t > 0.0 or t.blocking) and not charging and (not _is_pve() or _chg_ok()):
				if _is_pve():
					_chg_use()
				charging = true
				Fighter.st("martillo_carga")
				charge_t = 1.1 if _is_pve() else 0.6
				if _is_pve():
					next_atk = now + randf_range(1.4, 2.2)
			else:
				_attack()
				counter = false
				combo_left -= 1
				if combo_left <= 0 and mode == "engage":
					mode = "neutral"
					mode_t = randf_range(0.4, 1.0)
				if t == game.player and d < 4.0:
					BotStyle.rec("threat")
	elif not passive:
		# Arco y baculo: tensar (con aviso en oleadas) y disparar
		if draw_t > 0.0:
			draw_t -= dt
			vel *= 0.9
			if draw_t <= 0.0:
				cast_t = 0.35
				_shoot(t)
		elif d < 24.0 and shot_cd <= 0.0 and float(sx.get("noAtk", 0.0)) <= 0.0:
			var hz := _ol() and uk != ""
			shot_cd = float(W.get("cd", 1.0)) * randf_range(1.05, 1.4) * (2.0 if hz else 1.0)
			if weapon == "arco" and (hz or (_is_duel() and d > 7.0 and randf() < 0.6)):
				draw_t = randf_range(0.85, 1.05) if hz else randf_range(0.55, 0.85)
				shot_cd += draw_t
				_cue(false, false)
			else:
				cast_t = 0.35
				_shoot(t)
	_keep_in_arena()
	_sync(dt)


func _aim(t, sp: float) -> Vector3:
	var p: Vector3 = t.global_position + Vector3(0, 1.1, 0)
	var dd := position.distance_to(p)
	var err := float(S.get("aimErr", 0.35))
	return p + t.velocity * (dd / sp) * (1.0 - err * 0.5) + Vector3(randf_range(-err, err), 0, randf_range(-err, err))


func _spear_flying() -> bool:
	for e in game.enemies:
		if is_instance_valid(e) and e != self and e.get("spear_at") == null and e.get("has_spear") == false:
			return true
	return false


## Arroja la lanza (55 de dano, inmoviliza 1.5 s) y queda clavada donde cae
func _throw_spear(t) -> void:
	Fighter.st("lanza_arrojada")
	far_t = 0.0
	var from := global_position + Vector3(0, 1.6, 0)
	var dr := (_aim(t, 32.0) - from).normalized()
	dr.y += 0.05
	has_spear = false
	if model and model.weapon_r:
		model.weapon_r.visible = false
	cast_t = 0.3
	Sfx.swing(true, "lanza")
	var pr := Projectile.new()
	game.add_child(pr)
	pr.setup(game, from, dr, 32.0, 55.0 * dmg_k, _col(), 0.35, true)
	pr.grav = 5.0
	pr.life = 2.2
	pr.root = 1.5
	pr.orient = true
	if model and is_instance_valid(model.weapon_r):
		var sv: Node3D = model.weapon_r.duplicate()
		sv.visible = true
		pr.use_model(sv)
		sv.transform = Transform3D(Basis.IDENTITY.scaled(model.weapon_r.global_transform.basis.get_scale()), Vector3.ZERO)
	var me := self
	pr.on_end = func(p: Vector3):
		if not is_instance_valid(me):
			return
		var q := Vector3(p.x, 0.0, p.z)
		me.spear_at = q
		# La lanza real queda clavada, inclinada en la direccion del tiro
		var mk: Node3D = null
		if me.model and is_instance_valid(me.model.weapon_r):
			mk = me.model.weapon_r.duplicate()
			mk.visible = true
		else:
			mk = MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 0.03
			cm.bottom_radius = 0.03
			cm.height = 2.0
			(mk as MeshInstance3D).mesh = cm
		me.game.add_child(mk)
		var down := Vector3(dr.x, -0.8, dr.z).normalized()
		mk.global_position = q + Vector3(0, 0.4, 0)
		var zb := down
		var xb := Vector3.UP.cross(zb).normalized()
		if xb.length() < 0.1:
			xb = Vector3.RIGHT
		var yb := zb.cross(xb).normalized()
		mk.global_transform.basis = Basis(xb, yb, zb).scaled(me.model.weapon_r.global_transform.basis.get_scale() if me.model and is_instance_valid(me.model.weapon_r) else Vector3.ONE)
		me.spear_node = mk
	game.projs.append(pr)


## Definitiva, poderes Q y E segun el elemento (botR, botE, botQ)
func _think_abilities(t, d: float, dir: Vector3, range_: float, melee: bool, hp_f: float, t_hp: float, t_vuln: bool, t_atk: bool) -> bool:
	if no_ab or not game.abk or float(sx.get("noAtk", 0.0)) > 0.0:
		return false
	var R: Array = AbKit.RNG.get(el, AbKit.RNG["luz"])
	if ult >= 100.0 and not _is_duel_noult():
		if ult_ready_t < 0.0:
			ult_ready_t = _now()
		var rr: float = float(R[2][ab[2]])
		var near := 1 if Vector2(t.global_position.x - position.x, t.global_position.z - position.z).length() < rr else 0
		var wait := _now() - ult_ready_t
		var good := (near >= 1 and t_hp < 0.4) if el in ["rayo", "tierra", "aire", "magia"] else (d < rr + 8.0 and (t_hp < 0.45 or t_vuln))
		if (good and wait > 0.4) or (wait > float(S["ultPatience"]) + 5.0 and d < rr + 6.0):
			if _cast_slot(2, t):
				ult_ready_t = -1.0
				return true
	if cd_e <= 0.0 and randf() < 0.35 + float(S["eRate"]) * 0.6:
		var use := false
		match el:
			"luz":
				use = hp_f < 0.45
			"tierra":
				use = d < 4.0 and (t_atk or hp_f < 0.6)
			"magia":
				use = hp_f < 0.65 or d < 5.0
			"fuego":
				use = d < 5.5
			"rayo":
				use = (d > 4.0 and d < 9.0) or (hp_f < 0.3 and d < 4.0)
			"aire":
				use = d < 12.0 and d > 3.0
			"oscuridad":
				use = d > 4.0 and d < 15.0
		if use and el in ["oscuridad", "rayo", "fuego", "aire"] and not _abil_wise(d, range_, melee, t_vuln):
			use = false
		if use and _cast_slot(1, t):
			return true
	if cd_q <= 0.0 and d < float(R[0][ab[0]]) and randf() < float(S["qRate"]) * 0.55 * (float(TT["ability"]) + 0.5) and _abil_wise(d, range_, melee, t_vuln):
		if _cast_slot(0, t):
			return true
	return false


func _is_duel_noult() -> bool:
	return false


func _abil_wise(d: float, range_: float, melee: bool, t_vuln: bool) -> bool:
	if not _is_duel() or t_vuln or not melee:
		return true
	if weapon == "dagas":
		return (mode != "engage" and d < 8.0) or (d > 10.0 and randf() < 0.4)
	if d <= range_ + 1.2:
		return randf() < 0.15
	return randf() < 0.5


func _cast_slot(i: int, t) -> bool:
	var j: int = ab[i]
	if not game.abk.cast(self, el, i, j, t):
		if i == 0:
			cd_q = 2.0
		elif i == 1:
			cd_e = 2.0
		return false
	var k: String = ["q", "e", "r"][i]
	Fighter.st("poder_" + k)
	var cd: float = game.abil.cd_of(el, k) if game.get("abil") and game.abil.has_method("cd_of") else [8.0, 14.0, 30.0][i]
	if i == 0:
		cd_q = cd
	elif i == 1:
		cd_e = cd
	else:
		ult = 0.0
	return true


func _try_abilities(target, d: float) -> void:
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
	"punos": [["L", "L", "H"], ["L", "H"], ["H"]],
}


func _attack() -> void:
	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var air: bool = not (weapon == "lanza" and not has_spear) and Player.air_set(el, weapon, model)
	var steps: Array = [FISTS] if (weapon == "lanza" and not has_spear) else (Player.AIRE if air else W["combo"])
	if combo_t <= 0.0:
		combo = 0
	var st: Dictionary = Player.air_pick(combo % steps.size(), air_bags) if air else steps[combo % steps.size()]
	combo = (combo + 1) % steps.size()
	combo_t = float(st["t"]) + 0.6
	var wind := 0.0
	if game and game.has_method("clock") and _is_pve():
		# Patron de golpes por arma (pvePattern): L ligero, H pesado, C cargado
		# imbloqueable. Cada golpe se anuncia antes (windup y botCue).
		var wk: String = wp_model if PAT.has(wp_model) else weapon
		if pat.is_empty():
			var L: Array = PAT.get(wk, PAT["espada"])
			pat = (L[randi() % L.size()] as Array).duplicate()
			var K := BotStyle.wave_k(game.wave if "wave" in game else 1)
			if wk != "dagas" and randf() < 0.16 * (1.2 + float(K["agg"])):
				pat[pat.size() - 1] = "C"
		var tk: String = pat.pop_front()
		var last := pat.is_empty()
		var hv := steps.filter(func(x): return x.get("heavy", false))
		var lt := steps.filter(func(x): return not x.get("heavy", false))
		if (tk == "H" or tk == "C") and not hv.is_empty():
			st = hv[randi() % hv.size()]
		elif tk == "L" and not lt.is_empty():
			st = lt[(combo + lt.size() - 1) % lt.size()]
		var pl = game.player
		var punish: bool = pl != null and (pl.stun_t > 0.0 or pl.guard_broken_t > 0.0)
		var can_u := not (wk in ["arco", "baculo", "martillo", "dagas"])
		var unb := can_u and (tk == "C" or (punish and randf() < 0.5)) and _chg_ok()
		if unb:
			_chg_use()
			st = st.duplicate()
			st["heavy"] = true
			st["unb"] = true
			st["dmg"] = float(st["dmg"]) * 1.5
		wind = 1.0 if unb else (0.72 if st.get("heavy", false) else 0.52)
		var now: float = game.clock()
		var K2 := BotStyle.wave_k(game.wave if "wave" in game else 1)
		next_atk = now + (randf_range(1.5, 2.4) * (1.15 - float(K2["agg"]) * 0.45) if last else randf_range(0.38, 0.6))
		if last and not _no_back() and randf() < 0.5:
			mode = "retreat"
			mode_t = randf_range(0.5, 0.9) + wind + float(st["t"])
		game.last_wind = now
		if not unb:
			_cue(st.get("heavy", false), false)
		else:
			_cue(true, true)
	else:
		wind = 0.24 if st.get("heavy", false) else 0.12
		_cue(st.get("heavy", false), false)
	atk = {"step": st, "t": 0.0, "done": false, "w": wind, "w0": wind}
	Fighter.st("golpes_cargados" if st.get("unb", false) else ("golpes_pesados" if st.get("heavy", false) else "golpes_ligeros"))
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
	"pu1": ["pJab", 0.43, 1.0], "pu2": ["pCross", 0.43, 1.0], "pu3": ["pSlam", 0.6, 1.0],
}


const RMX_ALT := {
	"fhA": [["gsSlash", 0.7, 1.5], ["mHoriz", 0.6, 1.5]],
	"fhB": [["mHoriz", 0.6, 1.5], ["gsSlash1", 1.0, 1.5], ["m360", 0.7, 1.4]],
	"fhC": [["mDown", 0.83, 1.4], ["gsSlash2", 1.0, 1.5]],
	"mA": [["gsSlash", 0.7, 1.5], ["mHoriz", 0.6, 1.5]],
	"mB": [["gsSpin", 0.6, 1.4], ["m360", 0.7, 1.4], ["gsSlash1", 1.0, 1.5]],
	"m3": [["mDown", 0.83, 1.4], ["gsSlash3", 0.7, 1.5]],
	"t1": [["mStab", 0.47, 1.7]], "t2": [["spStab", 0.9, 1.6]], "t3": [["mStab", 0.47, 1.7]],
	"d1": [["ssSlash", 0.5, 1.7]], "d2": [["swOut", 0.93, 2.0]], "d3": [["swIn", 1.3, 2.0]], "d4": [["mDown", 0.83, 1.6]],
}


func _drive() -> void:
	if model == null or atk.is_empty():
		return
	var st: Dictionary = atk["step"]
	var pk: String = st.get("pose", "fhA")
	# Horda con clips Mixamo propios (RMX de la web)
	if RMX.has(pk):
		var one: bool = wp_model in ["martillo", "hacha"]
		# cada raza usa sus propios clips de Mixamo: si no tiene el del golpe, el de su arma pesada que si tiene
		var cand: Array = []
		if one and RMX.has(pk + "1"):
			cand.append(RMX[pk + "1"])
		cand.append(RMX[pk])
		for a in RMX_ALT.get(pk, []):
			cand.append(a)
		if model.una_mano:
			# a una mano: fuera los golpes a dos manos, y si no queda ninguno, los de hacha a una mano
			cand = cand.filter(func(r): return not (("mx_" + str(r[0])) in CharacterModel.DOS_MANOS))
			cand.append_array([["mHoriz", 0.6, 1.5], ["m360", 0.7, 1.4], ["mDown", 0.83, 1.4], ["mBack", 1.03, 1.6]])
		for r in cand:
			if model.has_anim("mx_" + str(r[0])):
				var tm := maxf(0.0, float(r[1]) - float(st["hit"]) * float(r[2])) + float(atk["t"]) * float(r[2])
				model.drive("mx_" + str(r[0]), tm)
				return
	var pm: Dictionary = Player.POSE_RAYO if model.rayo_set() and Player.POSE_RAYO.has(pk) else Player.POSE
	var e: Array = pm.get(pk, Player.POSE["fhA"])
	var clip: String = e[0]
	var ts: float = e[1]
	var tt := maxf(0.0, model.hit_time(clip) - float(st["hit"]) * ts) + float(atk["t"]) * ts
	if Vector2(vel.x, vel.z).length() > 0.6 and model.has_anim(clip + "U"):
		clip += "U"
	model.drive(clip, tt)


func _tick_attack(dt: float, target) -> void:
	var st: Dictionary = atk["step"]
	if float(atk.get("w", 0.0)) > 0.0:
		atk["w"] = float(atk["w"]) - dt
		_drive()
		vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
		if float(atk["w"]) <= 0.0:
			Sfx.swing(st.get("heavy", false), weapon)
			_gritar()
		return
	atk["t"] = float(atk["t"]) + dt
	_drive()
	if model and root_t <= 0.0:
		position += model.take_rm()
	vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
	if not atk["done"] and float(atk["t"]) >= Player.next_hit(atk):
		atk["done"] = Player.adv_hit(atk)
		var c := _col()
		var rng: float = st["range"]
		Fx.arc(game, global_position + Vector3(0, 1.15, 0) + fwd() * 0.2, yaw, rng, st["arc"], c, 0.22)
		# Golpea a todos los rivales dentro del arco (botMelee)
		var fl: Array = foes() if (team == "A" or game.get("duel_allies") != null and not (game.duel_allies as Array).is_empty()) else [target]
		var cands := []
		for x in fl:
			var vx := Vector3(x.global_position.x - position.x, 0, x.global_position.z - position.z)
			var ddx := vx.length() - 0.45
			if ddx > rng or absf(x.global_position.y - position.y) >= 2.6:
				continue
			if ddx > 0.5 and acos(clampf(vx.normalized().dot(fwd()), -1.0, 1.0)) > float(st["arc"]) / 2.0:
				continue
			cands.append([ddx, x, vx])
		cands.sort_custom(func(a, b): return a[0] < b[0])
		var mode_h: String = str(st.get("mode", Player.WP.get(weapon, {}).get("mode", "aoe")))
		var tg: Array = cands.slice(0, 1) if mode_h == "single" else cands
		var eb_used := false
		for cnd in tg:
			var dd: float = cnd[0]
			var v: Vector3 = cnd[2]
			var target_h = cnd[1]
			var heavy: bool = st.get("heavy", false)
			# Multiplicadores de botMelee: arma cargada, coraza de tierra y
			# en duelo punta de lanza, espalda y entrada de dagas, martillo
			var m := (1.6 if el == "rayo" and weapon == "lanza" else 1.35) if imbue_t > 0.0 else 1.0
			if mode_h == "falloff" and absf(dd - float(cands[0][0])) >= 0.08:
				m *= 0.55
			if earth_buff > 0.0 and weapon in ["espada", "lanza", "martillo"]:
				m *= 1.3
				eb_used = true
			if _is_duel():
				if weapon == "martillo":
					m *= 0.94
				if weapon == "dagas":
					m *= 1.35
					if (position - target_h.global_position).normalized().dot(target_h.fwd_of(target_h.yaw)) < -0.2:
						m *= 1.5
					if entry_t > 0.0:
						m *= 1.4
						entry_t = 0.0
				if weapon == "lanza" and has_spear:
					if dd > rng * 0.62:
						m *= 1.25
					elif dd < 1.2:
						m *= 0.7
			var h0: float = target_h.hp
			target_h.hurt(float(st["dmg"]) * dmg_k * m, global_position, self, {"heavy": heavy, "unb": st.get("unb", false), "charged": st.get("unb", false) or st.get("charged", false)})
			target_h.velocity += v.normalized() * (7.0 if heavy else 3.0)
			if weapon == "martillo":
				target_h.sx["slow"] = maxf(float(target_h.sx.get("slow", 0.0)), 0.8)
			if target_h.hp < h0:
				pl_status(target_h, h0 - target_h.hp, "melee")
			Fx.burst(game, target_h.global_position + Vector3(0, 1.1, 0), c, 8, 4.0, 0.3)
		if eb_used:
			earth_buff = 0.0
		if not tg.is_empty():
			Sfx.hit(st.get("heavy", false), weapon)
	if atk.is_empty():
		return
	if float(atk["t"]) >= float(st["t"]) + 0.08:
		atk = {}
		if model:
			model.cur = ""


func _shoot(target) -> void:
	var W: Dictionary = Player.WP["arco"]
	combo_t = float(W["cd"]) * randf_range(1.0, 1.6)
	# chaman: la magia sale de la punta del baculo cuando lo apunta
	if model and model.has_anim("mx_cast") and model.weapon_r and is_instance_valid(model.weapon_r):
		model.play("mx_cast", 0.06, 1.5)
		var me := self
		get_tree().create_timer(0.36).timeout.connect(func():
			if is_instance_valid(me) and me.alive and is_instance_valid(target):
				me._disparo(target, me._punta_baculo(target.global_position)))
		return
	_disparo(target, global_position + Vector3(0, 1.45, 0) + fwd() * 0.6)
	if model:
		model.play("slash", 0.06, 2.0)


func _punta_baculo(hacia: Vector3) -> Vector3:
	var best := global_position + Vector3(0, 1.45, 0) + fwd() * 0.6
	for mi in model.weapon_r.find_children("*", "MeshInstance3D", true, false):
		var ab: AABB = (mi as MeshInstance3D).get_aabb()
		var ax := ab.get_longest_axis_index()
		var c := ab.get_center()
		var a := c
		var b := c
		a[ax] = ab.position[ax]
		b[ax] = ab.end[ax]
		var ga: Vector3 = (mi as Node3D).global_transform * a
		var gb: Vector3 = (mi as Node3D).global_transform * b
		best = ga if ga.distance_to(hacia) < gb.distance_to(hacia) else gb
		break
	return best


func _disparo(target, from: Vector3) -> void:
	var W: Dictionary = Player.WP["arco"]
	var tg: Vector3 = target.global_position + Vector3(0, 1.1, 0) + target.velocity * 0.2
	game.enemy_shoot(from, tg - from, float(W["speed"]), float(W["dmg"]) * dmg_k, _col(), 0.22)
	var pr = game.projs[game.projs.size() - 1] if not game.projs.is_empty() else null
	if pr:
		pr.src_node = self
		if team == "A":
			pr.hostile = false
	if pr:
		var me := self
		pr.on_hit = func(t, dmg_done: float):
			if is_instance_valid(me):
				me.pl_status(t, dmg_done, "ranged")


## Habilidad simple de cada elemento contra el jugador.
func _ability(target, d: float, dir: Vector3) -> void:
	var c := _col()
	var tp: Vector3 = target.global_position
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
			var back: Vector3 = tp - target.fwd_of(target.yaw) * 1.6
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
	if guard_t <= 0.0 or not atk.is_empty():
		model.guard_off()
	if not atk.is_empty():
		return
	if guard_t > 0.0 and (model.rayo_set() or vel.length() > 0.4):
		model.guard_pose(target_node, _blk_hit, vel, 3.0)
		return
	if guard_t > 0.0 and model.has_anim("block"):
		# Pose de guardia quieta (blkPose de la web): el clip se sostiene en un
		# cuadro y solo se mueve un instante al recibir un golpe.
		var BV := [[0.06, 0.4, 0.45], [0.48, 0.3, 0.4]]
		var v: Array = BV[_blk_k % BV.size()]
		var u: float = Time.get_ticks_msec() / 1000.0 - _blk_hit
		var bt: float = float(v[0]) + (float(v[1]) - float(v[0])) * sin(PI * u / float(v[2])) if u < float(v[2]) else float(v[0])
		model.drive("block", bt)
	elif tambaleo > 0.0 and model.has_anim("hit"):
		model.play("hit", 0.08)
	elif vel.length() > 0.5:
		model.play("run", 0.18, clampf(vel.length() / 6.4, 0.6, 1.4))
	else:
		model.play("idle", 0.25)
