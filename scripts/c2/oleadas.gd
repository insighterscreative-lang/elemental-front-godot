class_name C2Oleadas
extends RefCounted
## Oleadas y jefes con el combate nuevo: enemigos sin skin que llegan por tandas

const K_ROL := {"tropa": 0.55, "arquero": 0.5, "apoyo": 0.6, "elite": 0.85, "jefe": 1.15}
const D_ROL := {
	"tropa": {"perf": 0.0, "rep": 0.0, "bloq": 0.14, "esq": 0.06, "hab": [7.0, 10.0], "lead": 0.12},
	"arquero": {"perf": 0.0, "rep": 0.0, "bloq": 0.1, "esq": 0.12, "hab": [4.0, 6.0], "lead": 0.12},
	"apoyo": {"perf": 0.0, "rep": 0.0, "bloq": 0.14, "esq": 0.08, "hab": [4.0, 6.0], "lead": 0.1},
	"elite": {"perf": 0.03, "rep": 0.08, "bloq": 0.26, "esq": 0.12, "hab": [4.5, 6.0], "lead": 0.08},
	"jefe": {"perf": 0.1, "rep": 0.2, "bloq": 0.38, "esq": 0.2, "hab": [2.5, 3.5], "lead": 0.0},
}
const HP_ROL := {"tropa": 0.32, "arquero": 0.3, "apoyo": 0.32, "elite": 0.4, "jefe": 0.3}

var C
var G
var wave := 0
var estado := "idle"
var t := 0.0
var spawn_t := 0.0
var cola: Array = []
var cap := 4
var jefe = null
var nombre_jefe := ""


func _init(c) -> void:
	C = c
	G = c.game


func iniciar() -> void:
	wave = 0
	if G:
		G.wave = 0
	siguiente()


func _plan() -> Dictionary:
	if C.modo == "jefes":
		return {"t": "EL GENERAL DEL NORTE", "s": "SEÑOR DEL NORTE", "q": ["general"], "cap": 1}
	var fk: String = Game.sel_fac if Factions.FAC.has(Game.sel_fac) else "horda"
	return Factions.plan(fk, wave)


func siguiente() -> void:
	wave += 1
	if G:
		G.wave = wave
	var P := _plan()
	cola = (P["q"] as Array).duplicate()
	cap = mini(int(P.get("cap", 6)), 3 + mini(2, wave / 4))
	estado = "inter"
	t = 3.4
	aplicar_tienda()
	Sfx.play("wave")
	if G and G.hud:
		G.hud.banner(P["t"], P["s"])


## Mejoras de la tienda sobre el luchador del jugador
func aplicar_tienda() -> void:
	if G == null or G.get("shop") == null:
		return
	var S = G.shop
	var fur: float = 1.25 if S.bl.has("fur") else 1.0
	C.P.set_meta("k_dmg0", (1.0 + float(S.m["dmg"])) * fur)
	C.P.k_ab = (1.0 + float(S.m["ab"])) * fur
	C.P.k_def = maxf(0.3, 1.0 - float(S.m["def"])) * (0.8 if S.bl.has("muro") else 1.0)
	C.P.k_cd = 1.0 / maxf(0.4, 1.0 - float(S.m["cd"]))
	C.P.k_ult = 1.0 + float(S.m["ult"])


func _punto() -> Vector3:
	var sp = G.map.get("spawn_pts") if G and is_instance_valid(G.map) else null
	var pp: Vector3 = C.P.position
	for intento in 24:
		var p: Vector3
		if sp is Array and not sp.is_empty() and intento < 12:
			p = sp[randi() % sp.size()]
			p += Vector3(randf_range(-2.0, 2.0), 0, randf_range(-2.0, 2.0))
		else:
			var a := randf() * TAU
			var r := randf_range(11.0, 15.0)
			p = pp + Vector3(sin(a) * r, 0, cos(a) * r)
		p.y = 0.0
		if Vector2(p.x, p.z).length() > C.arena_r - 1.0:
			continue
		if C.hd(p, pp) < 8.0:
			continue
		var libre := true
		for o in C.obst:
			if C.hd(o["p"], p) < o["r"] + 0.8:
				libre = false
				break
		if libre:
			return p
	var a2 := randf() * TAU
	var v := Vector3(sin(a2), 0, cos(a2)) * minf(10.0, C.arena_r - 2.0)
	return v


func _unidad(key: String) -> Dictionary:
	if key == "general":
		return {"el": "tierra", "els": [], "hp": 5000.0, "r": "jefe", "sc": 1.3, "n": "EL GENERAL DEL NORTE"}
	return Factions.troop(key, wave)


func spawn(key: String) -> void:
	var U := _unidad(key)
	var el := str(U.get("el", "fuego"))
	var els: Array = U.get("els", [])
	if not els.is_empty():
		el = str(els[randi() % els.size()])
	if not el in C.ELEMS:
		el = C.ELEMS[randi() % C.ELEMS.size()]
	var rol := str(U.get("r", "tropa"))
	var x: C2Luchador = C._nuevo(el, false, el == C.P.el)
	var hp := float(U.get("hp", 300.0)) * float(HP_ROL.get(rol, 0.5))
	hp = clampf(hp, 60.0, 1800.0) * (1.0 + 0.04 * (wave - 1))
	if rol == "jefe":
		hp = clampf(float(U.get("hp", 3000.0)) * 0.3, 900.0, 1800.0) * (1.0 + 0.03 * (wave / 10))
	if G and G.get("shop") != null and G.shop.bl.has("deb"):
		hp *= 0.85
	x.hp_max = round(hp)
	x.hp = x.hp_max
	x.k_dmg = float(K_ROL.get(rol, 0.55)) * minf(1.6, 1.0 + 0.03 * (wave - 1))
	x.k_ab = x.k_dmg
	x.k_def = 1.0 if rol in ["elite", "jefe"] else 1.2
	var sc := clampf(float(U.get("sc", 1.0)), 0.8, 1.4)
	x.scale = Vector3.ONE * sc
	x.unidad = {"r": rol, "n": str(U.get("n", "")), "pts": int(round(float(U.get("hp", 300.0)) / 10.0))}
	x.position = _punto()
	x.yaw = C.yaw_a(x, C.P.position)
	x.ai["next_atk"] = 1.0 + randf() * 2.5
	x.ai["D"] = D_ROL.get(rol, D_ROL["tropa"])
	C.EN.append(x)
	C.habs.nube(x.position + Vector3(0, 0.6, 0), C2Modelo.COL[el], 12, {"sp": 2.5, "T": 0.6, "s": 0.35})
	if rol == "jefe":
		jefe = x
		nombre_jefe = str(U.get("n", "JEFE"))
		if G and G.hud:
			G.hud.banner(nombre_jefe, "JEFE")


func vivos() -> int:
	var n := 0
	for e in C.EN:
		if not e.dead:
			n += 1
	return n


func tick(dt: float) -> void:
	# fuerza del jugador con poca vida (Sed de batalla)
	if G and G.get("shop") != null:
		var k0: float = C.P.get_meta("k_dmg0", 1.0)
		C.P.k_dmg = k0 * (1.0 + float(G.shop.m["low"]) if C.P.hp < C.P.hp_max * 0.4 else 1.0)
	_cadaveres(dt)
	match estado:
		"inter":
			t -= dt
			if t <= 0.0:
				estado = "activo"
				spawn_t = 0.0
		"activo":
			spawn_t -= dt
			if not cola.is_empty() and spawn_t <= 0.0 and vivos() < cap:
				spawn(str(cola.pop_front()))
				spawn_t = 0.9
			if cola.is_empty() and vivos() == 0 and C.modo == "oleadas":
				estado = "limpio"
				t = 2.5
				var wb := 5 + int(round(wave * 1.6))
				if G and G.get("shop") != null:
					G.shop.orbs += wb
				C.P.hp = minf(C.P.hp_max, C.P.hp + C.P.hp_max * 0.3)
				if G and G.hud:
					G.hud.banner("OLEADA SUPERADA", "+%d ORBES" % wb)
		"limpio":
			t -= dt
			if t <= 0.0:
				if G and G.get("shop") != null and not Game.autotest and Game.shots_dir == "":
					estado = "tienda"
					G.wave_state = "shop"
					G.shop.open()
				else:
					siguiente()
	_hud()


func _cadaveres(dt: float) -> void:
	if C.ultis.activo():
		return
	for i in range(C.EN.size() - 1, -1, -1):
		var e = C.EN[i]
		if not e.dead:
			continue
		e.muerto_t += dt
		if e.muerto_t > 4.0:
			if C.lock == e:
				C.lock = null
			if C.turno == e:
				C.turno = null
			C.EN.remove_at(i)
			e.queue_free()


func _hud() -> void:
	if G == null or G.hud == null:
		return
	if C.modo == "jefes":
		G.hud.set_wave("JEFE", "")
	else:
		G.hud.set_wave("OLEADA %d" % maxi(1, wave), "%d ENEMIGOS" % (vivos() + cola.size()))
	G.hud.set_score(G.score)
	G.hud.set_orbs(G.shop.orbs if C.modo == "oleadas" and G.get("shop") != null else -1)
	if jefe != null and is_instance_valid(jefe) and not jefe.dead:
		G.hud.set_boss(nombre_jefe, jefe.hp / jefe.hp_max)
	else:
		G.hud.set_boss("", 0.0)


func muere(o) -> void:
	if G:
		G.kills += 1
		var pts := int(o.unidad.get("pts", 30))
		G.score += pts
		if G.get("shop") != null and C.modo == "oleadas":
			G.shop.orbs += maxi(1, int(round(pts / 5.0)))
	if o == jefe and C.modo == "jefes":
		C.evento("VICTORIA", Color("9ff3df"))
		if G and G.hud:
			G.hud.banner("VICTORIA", "EL GENERAL HA CAÍDO")
		C.envainar(C.P)
		C._terminar(true)


## Segunda oportunidad de la tienda
func revivir(o) -> bool:
	if C.modo != "oleadas" or G == null or G.get("shop") == null or G.shop.rev <= 0:
		return false
	G.shop.rev -= 1
	o.hp = o.hp_max * 0.35
	o.inv = 2.0
	o.st = "idle"
	o.atk = null
	C.habs.nube(o.position + Vector3(0, 1, 0), Color("ffe27a"), 20, {"sp": 3, "T": 0.8, "s": 0.4})
	if G.hud:
		G.hud.banner("SEGUNDA OPORTUNIDAD", "")
	return true
