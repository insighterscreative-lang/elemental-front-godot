class_name C2Puente
extends RefCounted
## Tu luchador del combate nuevo (sin skin) dentro de los modos de siempre.
## Los enemigos siguen como estan (sus modelos, su IA, las oleadas, la tienda).
## El jugador viejo queda oculto como sombra: los enemigos lo persiguen, sus golpes
## y flechas le llegan y ese dano pasa a tu luchador. Cada enemigo tiene un gemelo
## invisible del combate nuevo para que tus golpes, habilidades, modo C y ultis lo
## encuentren; lo que le haces al gemelo se lo haces al enemigo de verdad.

const K_HP := 3.3        # vida del enemigo / vida de su gemelo

var C
var G
var gem := {}            # enemigo -> gemelo
var _hp_pl := 0.0
var _ult_prev := false


func _init(c) -> void:
	C = c
	G = c.game
	var pl = G.player
	pl.visible = false
	pl.input_enabled = false
	pl.set_physics_process(false)
	_sync_vida()


func activo() -> bool:
	return true


func bloqueado() -> bool:
	return false


func soltar() -> void:
	var pl = G.player
	if is_instance_valid(pl):
		pl.visible = true
		pl.set_physics_process(true)
	for f in gem.keys():
		if is_instance_valid(f) and f.get("model") != null and is_instance_valid(f.model):
			f.model.visible = true
			if f.model.has_method("set_espejo"):
				f.model.set_espejo(null)
	if G.get("cam") != null:
		G.cam.active = true


func _sync_vida() -> void:
	var pl = G.player
	var hm: float = C.VIDA * float(pl.max_hp) / Fighter.DUEL_HP
	if absf(hm - C.P.hp_max) > 0.01:
		var r: float = C.P.hp / maxf(1.0, C.P.hp_max)
		C.P.hp_max = hm
		C.P.hp = r * hm
	# curas desde fuera (pocion de la tienda, poderes)
	if pl.hp > _hp_pl + 0.5 and not C.P.dead:
		C.P.hp = minf(C.P.hp_max, pl.hp / maxf(1.0, pl.max_hp) * C.P.hp_max)


func paso(dt: float) -> void:
	var pl = G.player
	pl.visible = false
	pl.input_enabled = false
	pl.set_physics_process(false)
	pl.velocity = Vector3.ZERO
	G.cam.active = false
	_sync_vida()
	_gemelos()
	C.tick(dt)
	_tras_tick()
	_espejo()


## La sombra va donde va tu luchador
func _espejo() -> void:
	var pl = G.player
	var P = C.P
	pl.global_position = Vector3(P.position.x, 0.1 + maxf(0.0, P.position.y), P.position.z)
	pl.yaw = P.yaw
	pl.blocking = P.guard
	pl.atk = {"c2": true} if P.atk != null else {}
	pl.hp = maxf(0.0, P.hp / P.hp_max * pl.max_hp)
	_hp_pl = pl.hp
	pl.dead = P.dead
	# lo que los enemigos le ponen a la sombra pasa a tu luchador
	if float(pl.stun_t) > 0.0 and not P.dead:
		C.habs.aturdir(P, minf(1.5, float(pl.stun_t)))
	pl.stun_t = 0.0
	pl.root_t = 0.0
	pl.sx = {}


## Despues del resto del juego: revivir (segunda oportunidad) y movimientos de fuera
func tras() -> void:
	var pl = G.player
	if C.P.dead and not pl.dead:
		C.P.dead = false
		C.P.hp = maxf(1.0, pl.hp / maxf(1.0, pl.max_hp) * C.P.hp_max)
		C.P.st = "idle"
		C.P.inv = maxf(C.P.inv, float(pl.inv))
		C.P.play("Aire_M_Guardia", 0.2)
	elif pl.hp > _hp_pl + 0.5 and not C.P.dead:
		C.P.hp = minf(C.P.hp_max, pl.hp / maxf(1.0, pl.max_hp) * C.P.hp_max)
	_hp_pl = pl.hp


# ------------------------------------------------------------------ gemelos
func _vale(f) -> bool:
	return is_instance_valid(f) and f.get("alive") == true and f.has_method("hit") and not bool(f.get("is_ally")) and not bool(f.get("done"))


func _gemelos() -> void:
	var vivos := {}
	for f in G.enemies:
		if not _vale(f):
			continue
		vivos[f] = true
		if not gem.has(f):
			_nuevo_gem(f)
	for f in gem.keys():
		var x = gem[f]
		if not is_instance_valid(x):
			# el gemelo se borro (por ejemplo murio en tu ulti): el enemigo deja de copiarlo
			# y vuelve a animarse solo; si no, se quedaba congelado
			if is_instance_valid(f) and f.get("model") != null and is_instance_valid(f.model) and f.model.has_method("set_espejo"):
				f.model.set_espejo(null)
				f.model.visible = true
			gem.erase(f)
			continue
		if not vivos.has(f):
			if not x.dead:
				x.hp = 0.0
				x.dead = true
				x.st = "down"
			if not C.ultis.activo():
				C.EN.erase(x)
				if C.lock == x:
					C.lock = null
				if C.turno == x:
					C.turno = null
				x.queue_free()
				gem.erase(f)
			continue
		# sin postura ni retroceso propios: eso lo maneja el enemigo de siempre
		x.post = 0.0
		if x.st in ["hit", "down", "parried", "broken"] and x.position.y <= 0.3:
			x.st = "idle"
			x.st_t = 0.0
		if x.st == "stun" and not x.get_meta("aturde", false):
			x.set_meta("aturde", true)
			f.stun = maxf(float(f.stun), x.st_t)
		elif x.st != "stun":
			x.set_meta("aturde", false)
		if not _manda(x):
			x.position = Vector3(f.global_position.x, 0, f.global_position.z)
			x.yaw = float(f.yaw)
		x.hp = clampf((f.hp - float(x.get_meta("pend", 0.0))) / maxf(1.0, f.max_hp) * x.hp_max, 0.0, x.hp_max)
		x.set_meta("hp0", x.hp)


func _nuevo_gem(f) -> void:
	var fe = f.get("el")
	var el: String = str(fe) if fe != null and str(fe) in C.ELEMS else "fuego"
	var x: C2Luchador = C._nuevo(el, false, false)
	x.pasivo = true
	x.hp_max = maxf(20.0, float(f.max_hp) / K_HP)
	x.hp = clampf(f.hp / maxf(1.0, f.max_hp) * x.hp_max, 1.0, x.hp_max)
	x.set_meta("hp0", x.hp)
	x.position = Vector3(f.global_position.x, 0, f.global_position.z)
	x.yaw = float(f.yaw)
	x.m.visible = false
	if x.luz_glow:
		x.luz_glow.visible = false
	C.EN.append(x)
	gem[f] = x


func _en_ult(x) -> bool:
	for U in [C.habs.get("U"), C.ultis.get("U")]:
		if U != null and U is Dictionary and U.get("x") == x:
			return true
	return false


## El gemelo manda sobre el enemigo solo cuando lo levantas, lo aturde una habilidad o
## esta en tu ulti. Los golpes normales no lo frenan: el enemigo sigue atacando.
func _manda(x) -> bool:
	return x.st == "aire" or x.position.y > 0.3 or bool(x.get_meta("aturde", false)) or _en_ult(x)


func _tras_tick() -> void:
	for f in gem.keys():
		var x = gem[f]
		if not is_instance_valid(x) or not is_instance_valid(f):
			continue
		var u := _en_ult(x)
		# durante tu ulti el enemigo (su raza) copia los movimientos del gemelo, que queda invisible
		var tiene: bool = f.get("model") != null and is_instance_valid(f.model) and f.model.has_method("set_espejo")
		if u != bool(x.get_meta("en_ult", false)):
			x.set_meta("en_ult", u)
			if x.m.model:
				x.m.model.visible = not u or not tiene
			x.m.visible = u
			if tiene:
				f.model.set_espejo(x.m if u else null)
		if tiene and not u and f.model.espejo != null:
			f.model.set_espejo(null)
		if tiene:
			if u:
				# en la ulti solo se ve la raza; el cuerpo del gemelo nunca
				if x.m.model:
					x.m.model.visible = false
				f.model.visible = x.m.visible
			else:
				x.m.visible = false
				if x.m.model:
					x.m.model.visible = true
				f.model.visible = true
		else:
			x.m.visible = u
			if f.get("model") != null and is_instance_valid(f.model):
				f.model.visible = not u
		# dano al gemelo -> al enemigo de verdad
		var h0: float = x.get_meta("hp0", x.hp)
		var pend: float = x.get_meta("pend", 0.0)
		if x.hp < h0 - 0.0001:
			pend += (h0 - x.hp) * f.max_hp / x.hp_max
		# equipo y artefactos contra tu elemento: tus habilidades hacen menos; el arma no
		var res: float = float(f.get_meta("res_el", 0.0)) if f.has_meta("res_el") else 0.0
		if res > 0.0 and C.P.atk == null and x.hp < h0 - 0.0001:
			var quita: float = (h0 - x.hp) * f.max_hp / x.hp_max * res
			pend -= quita
			if x.dead and f.hp - pend > 1.0:
				x.dead = false
				x.st = "idle"
				x.st_t = 0.0
				x.hp = clampf((f.hp - pend) / maxf(1.0, f.max_hp) * x.hp_max, 1.0, x.hp_max)
			if randf() < 0.25:
				var dc: Dictionary = Adapta.DATA.get(C.P.el, {"col": Color.WHITE})
				Fx.burst(G, f.global_position + Vector3(0, 1.4, 0), dc["col"], 6, 3.0, 0.3)
		# se manda junto (las quemaduras van poco a poco: no llenar de ceros)
		if f.alive and (pend >= 3.0 or (x.dead and pend > 0.0)):
			var cuerpo: bool = C.P.atk != null
			if cuerpo and f.has_meta("roto"):
				# golpe mortal: postura rota y le das con el arma
				pend *= 3.0
				f.remove_meta("roto")
				f.tambaleo = 0.0
				C.chispa(f.global_position + Vector3(0, 1.3, 0), Color("ff2a10"), 2.6)
				C.parar(0.16)
				C.shake(0.3)
			elif cuerpo and f.has_method("sumar_postura"):
				f.sumar_postura(pend * 0.35)
			f.hit(pend, {"src_node": G.player, "color": C2Modelo.COL[C.P.el], "src": "melee" if C.P.atk != null else "hab"})
			pend = 0.0
		if x.dead and is_instance_valid(f) and f.alive:
			f.hit(f.hp + 99999.0, {"src_node": G.player})
		x.set_meta("pend", pend)
		x.set_meta("hp0", x.hp)
		if is_instance_valid(f) and f.alive and not _manda(x):
			# los empujones del combate nuevo se pasan al enemigo sin detenerlo
			var dd := Vector3(x.position.x - f.global_position.x, 0, x.position.z - f.global_position.z)
			if dd.length() > 0.001 and dd.length() < 1.5:
				f.global_position += dd
		if is_instance_valid(f) and f.alive and _manda(x):
			f.global_position = Vector3(x.position.x, maxf(0.0, x.position.y), x.position.z)
			if x.st == "aire" or u:
				f.stun = maxf(float(f.stun), 0.1)
			if u:
				f.yaw = float(x.yaw)


# ------------------------------------------------------------------ tus golpes
func golpe_jug(_f, _a: Dictionary) -> void:
	pass


# ------------------------------------------------------------------ dano que recibes
func recibir(amount: float, from: Vector3, src, o: Dictionary) -> void:
	var P = C.P
	if P.dead or P.inv > 0.0 or P.dash != null or C.habs.esquivo(P, bool(o.get("dot", false))):
		return
	var d: float = amount * P.hp_max / maxf(1.0, float(G.player.max_hp)) * P.k_def
	if G.get("shop") != null:
		d *= maxf(0.2, 1.0 - float(G.shop.m["def"]))
		if G.shop.bl.has("muro"):
			d *= 0.8
	var v: Vector3 = C.flat(from - P.position)
	var de_frente: bool = C.cubre(P, from)
	var dot: bool = o.get("dot", false)
	if P.guard and de_frente and not dot:
		if C.t_now - P.g_set_t <= 0.25 and src != null and is_instance_valid(src) and src.get("stun") != null:
			# parada perfecta (estilo Sekiro): tambaleo corto, queda a tu alcance y sube su postura
			var rota := false
			if src.has_method("sumar_postura"):
				rota = src.sumar_postura(34.0)
			if not rota:
				src.stun = maxf(float(src.stun), 0.6)
				if src.get("tambaleo") != null:
					src.tambaleo = maxf(float(src.tambaleo), 0.6)
			if src.get("atk") != null:
				src.atk = {}
			if src.get("vel") != null and v.length() > 0.01:
				src.vel += v.normalized() * 1.2
			C.ganar_en(P, 15)
			C.evento("PARADA PERFECTA", Color("9ff3df"))
			var pc: Vector3 = P.position + Vector3(0, 1.3, 0) + v.normalized() * 0.55
			C.chispa(pc, Color("ffb347"), 2.4)
			C.chispa(pc, Color("bff5ff"), 1.4)
			C.parar(0.18 if rota else 0.08)
			C.shake(0.3 if rota else 0.18)
			P.counter = 1.0
			Sfx.play("block")
			Sfx.play("block", 3.0)
			return
		P.g_hp -= d * 2.2
		C.romper_si_hace(P)
		C.chispa(P.position + Vector3(0, 1.3, 0) + v.normalized() * 0.55, Color("ffd9a0"), 1.4)
		# el golpe rebota: el atacante retrocede un poco y tu cedes un paso
		if src != null and is_instance_valid(src) and src.get("vel") != null and v.length() > 0.01:
			src.vel += v.normalized() * 0.8
		if v.length() > 0.01:
			P.vel -= v.normalized() * 0.8
		C.parar(0.04)
		C.shake(0.08)
		Sfx.play("block")
		if P.g_hp > 0.0:
			P.hp -= d * 0.15
			C.revisar_muerte(P)
			return
	P.hp -= d
	P.t_combate = C.t_now
	if not dot:
		Sfx.play("hurt", -3.0)
		P.post = minf(100.0, P.post + d * 1.2)
		if o.has("stun"):
			C.habs.aturdir(P, float(o["stun"]))
		elif d > 3.0 and not P.st in ["stun", "aire", "cast"] and P.armadura <= C.t_now:
			P.st = "hit"
			P.st_t = 0.28
			P.atk = null
			P.play("Aire_M_Golpe" if randf() < 0.5 else "Aire_M_Golpe2", 0.04, 1.1, true)
		if o.has("knock"):
			C.empujar(P, o["knock"])
		elif v.length() > 0.01:
			C.empujar(P, -v.normalized() * minf(5.0, d * 0.25))
		P.flinch = {"t": 0.0, "k": 0.9, "lado": 1.0}
		C.shake(0.12)
		C.carga_impacto(null, P, d)
		C.revisar_postura(P)
	C.revisar_muerte(P)


## Al caer no se corta aqui: el juego decide (segunda oportunidad, fin de partida)
func jug_muere() -> void:
	var pl = G.player
	pl.hp = 0.0
	pl.dead = true
	pl.atk = {}
	_hp_pl = 0.0
	if G.has_method("on_player_dead"):
		G.on_player_dead()


## Cuerpos que la camara atraviesa (la sombra y los enemigos)
func excluir() -> Array[RID]:
	var L: Array[RID] = []
	if G.player is CollisionObject3D:
		L.append((G.player as CollisionObject3D).get_rid())
	for f in G.enemies:
		if is_instance_valid(f) and f is CollisionObject3D:
			L.append((f as CollisionObject3D).get_rid())
	for a in G.get("duel_allies") if G.get("duel_allies") != null else []:
		if is_instance_valid(a) and a is CollisionObject3D:
			L.append((a as CollisionObject3D).get_rid())
	return L
