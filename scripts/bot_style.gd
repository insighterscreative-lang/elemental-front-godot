class_name BotStyle
extends RefCounted
## Estilo de los bots y aprendizaje del estilo del jugador en duelos
## (STYLE_DEF, PSTYLE, REC, recTick, commitStyle, botStyle y WAVE_K de la web).

const DEF := {
	"prefDist": 3.2, "react": 0.26, "aimErr": 0.35, "comboLen": 3.0, "dashRate": 0.5,
	"dodgeThreat": 0.45, "qRate": 0.6, "eRate": 0.5, "ultPatience": 1.5, "jumpRate": 0.15,
	"imbueRate": 0.4, "retreatHp": 0.3, "aggr": 0.55,
}
const TDEF := {"aggression": 0.75, "dodge": 0.35, "guard": 0.2, "focus": 0.5, "ability": 0.5, "retreat": 0.0, "flank": 0.4}
const FAC_TT := {
	"bandidos": {"flank": 0.85, "aggression": 0.8, "guard": 0.1, "dodge": 0.3},
	"enanos": {"guard": 0.5, "aggression": 0.6, "dodge": 0.15},
	"horda": {"aggression": 0.95, "guard": 0.1, "dodge": 0.15},
	"camelot": {"guard": 0.45, "focus": 0.7, "dodge": 0.25},
	"elfos_sol": {"dodge": 0.55, "guard": 0.3, "focus": 0.6},
	"elfos_osc": {"dodge": 0.6, "flank": 0.75, "guard": 0.2},
	"demonios": {"aggression": 0.95, "dodge": 0.5, "guard": 0.2},
}
const FAC_DIF := {"bandidos": 1, "enanos": 2, "horda": 3, "camelot": 4, "elfos_sol": 5, "elfos_osc": 6, "demonios": 7}
const PATH := "user://elementa_style.json"

static var P = null  # estilo aprendido del jugador
static var _loaded := false
static var REC := {}
## Cuantas veces cada rival se alejo corriendo de cada perseguidor (KITEM)
static var KITEM := {}


static func wave_k(n: int) -> Dictionary:
	n = maxi(1, n)
	var r := minf(1.0, (n - 1) / 9.0)
	var x := maxf(0.0, n - 8.0)
	return {
		"hp": (0.8 + 0.35 * r) * (1.0 + x * 0.08),
		"dmg": (0.32 + 0.33 * r) * (1.0 + x * 0.05),
		"agg": minf(0.95, 0.3 + 0.45 * r + x * 0.025),
		"react": maxf(0.18, 0.5 - 0.24 * r - x * 0.01),
		"aim": maxf(0.2, 0.8 - 0.45 * r - x * 0.015),
		"dodge": minf(0.5, 0.12 + 0.25 * r + x * 0.012),
		"guard": minf(0.4, 0.08 + 0.15 * r + x * 0.01),
	}


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		if f:
			var j = JSON.parse_string(f.get_as_text())
			if j is Dictionary:
				P = j
	rec_reset()


static func _save() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(P))


static func weight() -> float:
	_load()
	return minf(0.75, float(P.get("minutes", 0.0)) / 6.0) if P is Dictionary else 0.0


## Estilo de un bot nuevo: el de fabrica mezclado con el del jugador
static func make() -> Dictionary:
	_load()
	var w := weight()
	var o := {}
	for k in DEF:
		var pv: float = float(DEF[k])
		if P is Dictionary and P.has(k) and P[k] != null:
			pv = float(P[k])
		o[k] = float(DEF[k]) * (1.0 - w) + pv * w
	o["prefDist"] = clampf(o["prefDist"], 1.5, 14.0)
	o["comboLen"] = clampf(o["comboLen"], 1.0, 5.0)
	o["ultPatience"] = clampf(o["ultPatience"], 0.0, 8.0)
	for k in ["dashRate", "dodgeThreat", "qRate", "eRate", "jumpRate", "imbueRate", "aggr"]:
		o[k] = clampf(o[k], 0.05, 1.0)
	o["retreatHp"] = clampf(o["retreatHp"], 0.0, 0.6)
	return o


static func rec_reset() -> void:
	REC = {
		"t": 0.0, "distSum": 0.0, "distN": 0.0, "dash": 0, "dashThreat": 0, "q": 0, "e": 0,
		"ultN": 0, "ultWaitSum": 0.0, "ultReadyAt": -1.0, "jumps": 0, "imbue": 0, "combos": 0,
		"comboSum": 0, "curCombo": 0, "lastHitT": -9.0, "retreatN": 0, "retreatHpSum": 0.0,
		"inRangeT": 0.0, "lastCloseT": -9.0, "retreatMark": false, "lastThreatT": -9.0,
	}


static func now() -> float:
	return Time.get_ticks_msec() / 1000.0


## Se llama cada cuadro durante un duelo (recTick)
static func rec_tick(dt: float, pl, enemies: Array) -> void:
	_load()
	REC["t"] = float(REC["t"]) + dt
	var md := 1e9
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			md = minf(md, Vector2(e.position.x - pl.global_position.x, e.position.z - pl.global_position.z).length())
	if md < 15.0 and not pl.dead:
		REC["distSum"] = float(REC["distSum"]) + md * dt
		REC["distN"] = float(REC["distN"]) + dt
		var W: Dictionary = Player.WP.get(pl.weapon, Player.WP["espada"])
		var rr: float = float(W["combo"][0]["range"]) + 1.0 if W["mode"] != "ranged" else 14.0
		if md < rr:
			REC["inRangeT"] = float(REC["inRangeT"]) + dt
	if md < 4.0:
		REC["lastCloseT"] = now()
		REC["retreatMark"] = false
	if md > 8.0 and now() - float(REC["lastCloseT"]) < 2.5 and not REC["retreatMark"] and not pl.dead:
		REC["retreatMark"] = true
		REC["retreatHpSum"] = float(REC["retreatHpSum"]) + pl.hp / pl.max_hp
		REC["retreatN"] = int(REC["retreatN"]) + 1
	if pl.ult >= 100.0 and float(REC["ultReadyAt"]) < 0.0:
		REC["ultReadyAt"] = now()


static func rec(k: String) -> void:
	_load()
	match k:
		"dash":
			REC["dash"] = int(REC["dash"]) + 1
			if now() - float(REC["lastThreatT"]) < 0.7:
				REC["dashThreat"] = int(REC["dashThreat"]) + 1
		"ult":
			if float(REC["ultReadyAt"]) >= 0.0:
				REC["ultN"] = int(REC["ultN"]) + 1
				REC["ultWaitSum"] = float(REC["ultWaitSum"]) + now() - float(REC["ultReadyAt"])
				REC["ultReadyAt"] = -1.0
		"hit":
			if now() - float(REC["lastHitT"]) < 0.9:
				REC["curCombo"] = int(REC["curCombo"]) + 1
			else:
				if int(REC["curCombo"]) > 0:
					REC["combos"] = int(REC["combos"]) + 1
					REC["comboSum"] = int(REC["comboSum"]) + int(REC["curCombo"])
				REC["curCombo"] = 1
			REC["lastHitT"] = now()
		"threat":
			REC["lastThreatT"] = now()
		_:
			REC[k] = int(REC.get(k, 0)) + 1


## Guarda lo aprendido al terminar un duelo (commitStyle)
static func commit() -> void:
	_load()
	var t := float(REC["t"])
	if t < 20.0:
		return
	var m := t / 60.0
	if int(REC["curCombo"]) > 0:
		REC["combos"] = int(REC["combos"]) + 1
		REC["comboSum"] = int(REC["comboSum"]) + int(REC["curCombo"])
		REC["curCombo"] = 0
	var obs := {
		"prefDist": float(REC["distSum"]) / float(REC["distN"]) if float(REC["distN"]) > 0.0 else null,
		"dashRate": clampf(int(REC["dash"]) / m / 12.0, 0.0, 1.0),
		"dodgeThreat": float(REC["dashThreat"]) / float(REC["dash"]) if int(REC["dash"]) > 0 else null,
		"qRate": clampf(int(REC["q"]) / m / 10.0, 0.0, 1.0),
		"eRate": clampf(int(REC["e"]) / m / 5.0, 0.0, 1.0),
		"ultPatience": float(REC["ultWaitSum"]) / int(REC["ultN"]) if int(REC["ultN"]) > 0 else null,
		"jumpRate": clampf(int(REC["jumps"]) / m / 20.0, 0.0, 1.0),
		"imbueRate": clampf(int(REC["imbue"]) / m / 4.0, 0.0, 1.0),
		"comboLen": float(REC["comboSum"]) / int(REC["combos"]) if int(REC["combos"]) > 0 else null,
		"retreatHp": float(REC["retreatHpSum"]) / int(REC["retreatN"]) if int(REC["retreatN"]) > 0 else null,
		"aggr": clampf(float(REC["inRangeT"]) / t, 0.0, 1.0),
	}
	if not (P is Dictionary):
		P = {"n": 0, "minutes": 0.0}
	var a := 1.0 if int(P.get("n", 0)) < 1 else 0.35
	for k in obs:
		var v = obs[k]
		if v == null:
			continue
		P[k] = float(v) if not P.has(k) or P[k] == null else float(P[k]) * (1.0 - a) + float(v) * a
	P["n"] = int(P.get("n", 0)) + 1
	P["minutes"] = float(P.get("minutes", 0.0)) + m
	_save()
	rec_reset()


# ------------------------------------------------------------------
# Cerebro de los rivales en duelo (brainInit, heuristicAdapt de la web):
# entre rondas ajustan sus tacticas segun como peleaste.
# ------------------------------------------------------------------
static var BR := {}


static func brain_init() -> void:
	BR = {"t": TDEF.duplicate(), "stats": _new_stats(), "taunt": "", "reason": ""}


static func _new_stats() -> Dictionary:
	return {"dmg": {"melee": 0.0, "ranged": 0.0, "ability": 0.0, "elemental": 0.0}, "distSum": 0.0, "distN": 0.0, "air": 0.0, "time": 0.0}


static func brain_t() -> Dictionary:
	if BR.is_empty():
		brain_init()
	return (BR["t"] as Dictionary).duplicate()


## Dano que hace el jugador a los rivales, por tipo
static func brain_dealt(d: float, o: Dictionary) -> void:
	if BR.is_empty():
		return
	var cat := "elemental" if o.get("dot", false) else str(o.get("cat", "melee"))
	if cat == "projectile" or cat == "proj":
		cat = "ranged"
	if not (BR["stats"]["dmg"] as Dictionary).has(cat):
		cat = "ability" if cat != "melee" else "melee"
	BR["stats"]["dmg"][cat] = float(BR["stats"]["dmg"][cat]) + d


static func brain_tick(dt: float, pl, md: float) -> void:
	if BR.is_empty():
		return
	var st: Dictionary = BR["stats"]
	st["time"] = float(st["time"]) + dt
	if md < 40.0:
		st["distSum"] = float(st["distSum"]) + md * dt
		st["distN"] = float(st["distN"]) + dt
	if not pl.on_ground:
		st["air"] = float(st["air"]) + dt


## Fin de ronda: adaptan su estrategia (heuristicAdapt). won = gano el jugador
static func brain_round(won: bool, pl_el: String) -> void:
	if BR.is_empty():
		brain_init()
	var st: Dictionary = BR["stats"]
	var t: Dictionary = BR["t"]
	var dm: Dictionary = st["dmg"]
	var tot: float = maxf(1.0, float(dm["melee"]) + float(dm["ranged"]) + float(dm["ability"]) + float(dm["elemental"]))
	var mel := float(dm["melee"]) / tot
	var rng := float(dm["ranged"]) / tot
	var abl := float(dm["ability"]) / tot
	var avg_d := float(st["distSum"]) / float(st["distN"]) if float(st["distN"]) > 0.0 else 8.0
	var k := 1.0 if won else 0.4
	var why := []
	if mel > 0.5:
		why.append("usas mucho el cuerpo a cuerpo")
	if rng > 0.4 or avg_d > 9.0:
		why.append("peleas a distancia")
	if abl > 0.4:
		why.append("dependes de tus poderes")
	if float(st["air"]) > 5.0:
		why.append("pasas tiempo en el aire")
	if won and float(st["time"]) < 45.0:
		why.append("ganaste la ronda muy rápido")
	BR["reason"] = ("Ajustan su estrategia porque " + ", ".join(why) + ".") if not why.is_empty() else ("Refuerzan lo básico tras perder la ronda." if won else "Mantienen su estrategia porque ganaron.")
	if mel > 0.5:
		t["guard"] = float(t["guard"]) + 0.2 * k
		t["aggression"] = float(t["aggression"]) - 0.1 * k
	if rng > 0.4 or avg_d > 9.0:
		t["aggression"] = float(t["aggression"]) + 0.15 * k
		t["dodge"] = float(t["dodge"]) + 0.15 * k
	if abl > 0.4:
		t["dodge"] = float(t["dodge"]) + 0.2 * k
		t["ability"] = float(t["ability"]) + 0.1 * k
	if won and float(st["time"]) < 45.0:
		t["focus"] = float(t["focus"]) + 0.2
		t["retreat"] = minf(0.35, float(t["retreat"]) + 0.15)
	if not won:
		t["aggression"] = float(t["aggression"]) - 0.05
	t["flank"] = float(t["flank"]) + 0.1 * k
	for key in t:
		t[key] = clampf(float(t[key]), 0.0, 0.5 if key == "retreat" else 1.0)
	BR["t"] = t
	var taunts := ["Ya entendí tu estilo", "No volverás a sorprendernos", "Ahora vamos en serio", "Te tenemos estudiado"] if won else ["Ni siquiera necesitamos esforzarnos", "Vuelve cuando aprendas", "Así de fácil"]
	BR["taunt"] = taunts[randi() % taunts.size()]
	BR["stats"] = _new_stats()
