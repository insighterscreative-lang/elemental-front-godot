class_name C2Habs
extends C2Fx
## Habilidades Q, E y F del prototipo: datos, lanzamiento, estados y efectos

const TIPOS := {"MEJ": "MEJORA", "CON": "CONTROL", "ARE": "DAÑO DE ÁREA", "DIR": "DAÑO DIRECTO", "MOV": "MOVILIDAD", "DEF": "DEFENSA", "CUR": "CURACIÓN"}
const OPT := {
	"rayo": [["Instinto voltaico", "Toque paralizante", "Guardia conductora", "Pulso nervioso"], ["Destello", "Suelo cargado", "Campo repulsor", "Pies de rayo"], ["Bobina", "Percepción", "Trueno de un solo paso", "Ráfaga límite"]],
	"fuego": [["Estallido", "Bola ígnea", "Salto ígneo", "Lanzallamas"], ["Onda de calor", "Ascuas", "Mano ardiente", "Chispas vivas"], ["Ignición", "Fénix", "Horno", "Remolino de fuego"]],
	"tierra": [["Picos", "Muro de roca", "Pisotón", "Roca"], ["Coraza", "Hundir", "Firmeza", "Arma de piedra"], ["Terremoto", "Lluvia de escombros", "Prisión de roca", "Hundimiento"]],
	"aire": [["Golpe de viento", "Salto de viento", "Presión", "Estruendo"], ["Corriente", "Escudo de viento", "Asfixia", "Ráfaga ascendente"], ["Tempestad", "Prensa", "Ojo de la tormenta", "Aliento del cielo"]],
	"luz": [["Lanza solar", "Destello cegador", "Reflejos", "Quemadura solar"], ["Bendición", "Escudo de luz", "Espejismo", "Calor solar"], ["Santuario", "Prisma", "Amanecer", "Lanza del alba"]],
	"oscuridad": [["Orbe", "Zarpa de sombra", "Lazo", "Sombra anclada"], ["Velo de sombra", "Peso de la sombra", "Miedo", "Sombra viva"], ["Abrazo de sombra", "Eclipse", "Legión", "Devorar"]],
}
const TIPO := {
	"rayo": [["MEJ", "CON", "DEF", "CON"], ["MOV", "ARE", "DEF", "MOV"]],
	"fuego": [["ARE", "DIR", "MOV", "DIR"], ["CON", "DEF", "CON", "CON"]],
	"tierra": [["DIR", "DEF", "CON", "DEF"], ["DEF", "CON", "DEF", "MEJ"]],
	"aire": [["DIR", "MOV", "CON", "CON"], ["CON", "DEF", "CON", "CON"]],
	"luz": [["DIR", "CON", "CON", "ARE"], ["CUR", "DEF", "DEF", "DIR"]],
	"oscuridad": [["DIR", "CON", "CON", "CON"], ["MOV", "CON", "CON", "DIR"]],
}
# habilidades del video: [nombre, recarga, tipo]
const HAB := {
	"rayo": {"Q": ["RAYO ENCADENADO", 6.0, "DIR"], "E": ["EMBESTIDA VOLTAICA", 9.0, "DIR"], "F": ["ONDA DE CHOQUE", 8.0, "ARE"]},
	"fuego": {"Q": ["BOLA DE FUEGO", 6.0, "DIR"], "E": ["ANILLO DE FUEGO", 9.0, "ARE"], "F": ["LANZALLAMAS", 9.0, "DIR"]},
	"tierra": {"Q": ["PICOS", 6.0, "DIR"], "E": ["ROCA LANZADA", 8.0, "DIR"], "F": ["MURO DE PIEDRA", 10.0, "DEF"]},
	"aire": {"Q": ["CUCHILLA DE VIENTO", 5.0, "DIR"], "E": ["HURACÁN", 9.0, "CON"], "F": ["RÁFAGA", 8.0, "CON"]},
	"luz": {"Q": ["LANZA SOLAR", 6.0, "DIR"], "E": ["DESTELLO CEGADOR", 10.0, "CON"], "F": ["CÍRCULO SAGRADO", 12.0, "CUR"]},
	"oscuridad": {"Q": ["ORBE", 6.0, "DIR"], "E": ["PASO SOMBRÍO", 8.0, "MOV"], "F": ["TENTÁCULOS", 10.0, "CON"]},
}
const DEF_KIT := {"aire": {"Q": "g:0:0", "E": "g:1:3", "F": "g:1:1"}, "rayo": {"Q": "v:E", "E": "g:0:1", "F": "g:0:0"}, "fuego": {"Q": "g:0:0", "E": "g:1:0", "F": "g:1:1"},
	"tierra": {"Q": "g:0:1", "E": "g:0:0", "F": "g:1:0"}, "luz": {"Q": "g:0:3", "E": "g:0:1", "F": "g:1:0"}, "oscuridad": {"Q": "g:0:1", "E": "g:0:3", "F": "g:1:0"}}
const TECLAS := {
	"aire": {"Q": ["g:0:0", "g:1:0"], "E": ["g:1:3", "g:0:2", "g:0:3", "g:1:2"], "F": ["g:1:1", "v:E"]},
	"rayo": {"Q": ["v:E", "v:F", "g:1:1"], "E": ["g:0:1", "g:0:3", "g:1:0"], "F": ["g:0:0", "g:0:2", "g:1:2", "g:1:3"]},
	"fuego": {"Q": ["g:0:0", "g:0:3"], "E": ["g:1:0", "g:1:2"], "F": ["g:1:1"]},
	"tierra": {"Q": ["g:0:1", "v:E"], "E": ["g:0:0", "g:0:2", "g:1:1", "g:1:3"], "F": ["g:1:0", "g:1:2"]},
	"luz": {"Q": ["g:0:3", "g:1:3"], "E": ["g:0:1", "g:0:2"], "F": ["g:1:0", "g:1:1", "g:1:2", "v:F"]},
	"oscuridad": {"Q": ["g:0:1", "g:0:2"], "E": ["g:0:3", "g:1:1", "g:1:2", "v:F"], "F": ["g:1:0"]},
}
const RNG := {
	"rayo": [[4.5, 3.0, 4.5, 3.5], [11.0, 3.5, 4.5, 4.5]], "fuego": [[5.5, 22.0, 10.0, 5.0], [7.0, 4.0, 3.0, 7.0]],
	"tierra": [[9.0, 14.0, 4.0, 12.0], [4.0, 10.0, 4.0, 5.0]], "aire": [[7.0, 9.0, 8.0, 7.0], [12.0, 9.0, 10.0, 9.0]],
	"luz": [[22.0, 7.0, 8.0, 14.0], [5.0, 4.0, 5.0, 16.0]], "oscuridad": [[20.0, 12.0, 9.0, 12.0], [9.0, 10.0, 8.0, 4.5]],
}
const BAL_HAB := {"fuego": 1.75, "rayo": 1.9, "tierra": 1.25, "aire": 1.15, "luz": 0.3, "oscuridad": 0.85}
const BAL_ID := {"luz:v:F": [0.8, 1.0], "oscuridad:g:0:1": [0.9, 1.0], "tierra:g:0:0": [0.8, 1.0], "tierra:v:E": [0.85, 1.0]}
const MARCA_NOM := {"fuego": "BRASA", "rayo": "CARGADO", "tierra": "SIN EQUILIBRIO", "aire": "A MERCED DEL VIENTO", "luz": "EXPUESTO A LA LUZ", "oscuridad": "MARCA DE SOMBRA"}
const RANGO_OK := {"DIR": [4.5, 14.0], "ARE": [0.0, 4.5], "CON": [1.5, 8.0]}
const GNOM := {
	"corte": ["golpe de viento", "cuchilla de viento", "lanza solar", "rayo encadenado", "estruendo", "zarpa de sombra"],
	"suelo": ["estallido", "picos", "pisotón", "suelo cargado", "hundir", "muro de roca", "muro de piedra", "roca", "roca lanzada", "sombra anclada", "peso de la sombra"],
	"area": ["onda de choque", "onda de calor", "anillo de fuego", "huracán", "círculo sagrado"],
	"salto": ["destello", "salto ígneo", "salto de viento", "paso sombrío", "velo de sombra"],
}
const GESTO := {"lanzar": ["Aire_M_CastF", 0.22], "agarre": ["Aire_M_Cast", 0.25], "potenciar": ["Aire_M_Poder", 0.3], "curar": ["Aire_M_Cast2", 0.22],
	"corte": ["Aire_K_slash_2", 0.33], "suelo": ["Aire_K_attack", 0.5], "area": ["Aire_K_GS_high_spin_attack", 0.35], "salto": ["Aire_M_Arrancada", 0.08]}
const GTIPO := {"MEJ": "potenciar", "DEF": "potenciar", "CUR": "curar", "MOV": "salto", "CON": "agarre", "DIR": "lanzar", "ARE": "suelo"}
const CD_CORTO := 1.5
const KG := 300.0 / 1600.0

const AIRE_C := Color("d8f6ff")
const RAYO_C := Color("9fe0ff")
const FUEGO_C := Color("ff7a2a")
const TIERRA_C := Color("b08a5a")
const LUZ_C := Color("fff3c4")
const OSC_C := Color("7a1fb3")

var proy: Array = []
var muros: Array = []


func _init(c) -> void:
	fx_init(c)


# ---------------- datos ----------------
func nombre(el: String, id: String) -> String:
	if id.begins_with("v:"):
		return HAB[el][id.substr(2)][0]
	var p := id.split(":")
	return OPT[el][int(p[1])][int(p[2])].to_upper()


func tipo(el: String, id: String) -> String:
	if id.begins_with("v:"):
		return HAB[el][id.substr(2)][2]
	var p := id.split(":")
	return TIPO[el][int(p[1])][int(p[2])]


func cd_hab(el: String, id: String) -> float:
	if id.begins_with("v:"):
		return HAB[el][id.substr(2)][1]
	return 8.0 if id.split(":")[1] == "0" else 12.0


func costo_id(el: String, id: String) -> float:
	return roundf(clampf(cd_hab(el, id) * 3.3, 15.0, 40.0))


func costo(f, k: String) -> float:
	if not k in ["Q", "E", "F"] or not f.kit.has(k):
		return 0.0
	return costo_id(f.el, f.kit[k])


func alcance(el: String, id: String) -> float:
	if id.begins_with("v:"):
		return {"Q": 14.0, "E": 8.0, "F": 4.8}[id.substr(2)]
	var p := id.split(":")
	return RNG[el][int(p[1])][int(p[2])] + 0.5


func kit_de(el: String) -> Dictionary:
	var k: Dictionary = DEF_KIT[el].duplicate()
	k["R"] = "g:2:0"
	var sv = Game.cfg.get("c2_kits", {})
	if sv is Dictionary and sv.has(el):
		for x in sv[el]:
			if x == "R" or (x in TECLAS[el] and sv[el][x] in TECLAS[el][x]):
				k[x] = sv[el][x]
	return k


func kit_azar(el: String) -> Dictionary:
	var T: Dictionary = TECLAS[el]
	return {"Q": T["Q"].pick_random(), "E": T["E"].pick_random(), "F": T["F"].pick_random(), "R": ["g:2:0", "g:2:1", "g:2:2", "g:2:3"].pick_random()}


func gesto(el: String, id: String) -> Array:
	var n := nombre(el, id).to_lower()
	for g in GNOM:
		if n in GNOM[g]:
			return GESTO[g]
	return GESTO[GTIPO.get(tipo(el, id), "lanzar")]


# ---------------- estados ----------------
func sx_on(x, k: String) -> bool:
	return x != null and is_instance_valid(x) and float(x.sx.get(k, 0.0)) > C.t_now


func sx_set(x, k: String, t: float) -> void:
	if x == null or not is_instance_valid(x) or x.dead:
		return
	x.sx[k] = maxf(float(x.sx.get(k, 0.0)), C.t_now + t)


func lento(x, t: float, k: float) -> void:
	if C.ajeno(x) or (C.red_ext != null and x != C.P):
		return
	if sx_on(x, "ctierra"):
		return
	sx_set(x, "slow", t)
	x.sx["slowK"] = k


func quemar(x, t: float, dps: float) -> void:
	if C.ajeno(x) or (C.red_ext != null and x != C.P):
		return
	if C.alive(x):
		x.dot = {"dps": dps * KG * 1.6, "hasta": C.t_now + t, "c": FUEGO_C}
		v_burn(x, t)


func envenenar(x, t: float) -> void:
	if C.ajeno(x) or (C.red_ext != null and x != C.P):
		return
	if C.alive(x):
		x.dot = {"dps": 10.0 * KG * 1.6, "hasta": C.t_now + t, "c": OSC_C}


func cegar(x, t: float) -> void:
	if C.ajeno(x) or (C.red_ext != null and x != C.P):
		return
	sx_set(x, "blind", t)


func raiz(x, t: float) -> void:
	if C.ajeno(x) or (C.red_ext != null and x != C.P):
		return
	if not sx_on(x, "ctierra"):
		sx_set(x, "root", t)


func aturdir(x, t: float) -> void:
	if C.ajeno(x) or (C.red_ext != null and x != C.P):
		return
	if not C.alive(x):
		return
	if sx_on(x, "ctierra"):
		if t > 0.3:
			C.tag(x, "INMUNE", Color("d8c0a0"))
		return
	if t >= 0.45:
		t = maxf(0.45, minf(1.3, t * 0.5))
	if t < 0.45:
		if x.st != "stun" and x.st != "aire":
			x.st = "hit"
			x.st_t = maxf(x.st_t, t)
			x.atk = null
		return
	x.atk = null
	x.guard = false
	if x.st != "stun":
		x.play("Aire_M_Aturdido", 0.1)
	x.st_t = maxf(x.st_t if x.st == "stun" else 0.0, t)
	x.st = "stun"


func curar(x, v: float) -> void:
	if not C.alive(x):
		return
	v *= 0.5 if x.el == "luz" else 1.0
	var u = x.ult_uso
	if u != null and C.t_now - u["t"] < 3.0:
		v *= BAL_ID.get(x.el + ":" + u["id"], [1.0, 1.0])[1]
	x.hp = minf(x.hp_max, x.hp + v)
	C.tag(x, "+%d" % roundi(v), Color("7dff9e"))


func vel_k(f) -> float:
	if sx_on(f, "root") or sx_on(f, "hold"):
		return 0.0
	var k: float = float(f.sx.get("slowK", 0.5)) if sx_on(f, "slow") else 1.0
	if sx_on(f, "haste"):
		k *= 1.35
	if sx_on(f, "coraza"):
		k *= 0.88
	if sx_on(f, "armaduraR"):
		k *= 1.45
	return k


func k_in(x, src) -> float:
	var k := 1.0
	if sx_on(x, "vuln"):
		k *= 1.3
	if sx_on(x, "windSh"):
		k *= 0.2
	if sx_on(x, "coraza"):
		k *= 0.75
	if sx_on(x, "armaduraR"):
		k *= 0.7
	if sx_on(x, "ctierra") and src != null and src.el == "fuego":
		k *= 0.5
	if sx_on(x, "rock") and src != null:
		var v: Vector3 = C.flat(src.position - x.position)
		if v.length_squared() > 0.01 and v.normalized().dot(x.fwd()) > 0.3:
			k *= 0.3
	return k


## esquiva automática de Instinto voltaico y Espejismo
func esquivo(x, dot: bool) -> bool:
	if x.inv > 0.0:
		return true
	if not dot and (sx_on(x, "dodge") or sx_on(x, "mirage")):
		if sx_on(x, "mirage") and not sx_on(x, "dodge"):
			C.tag(x, "ESPEJISMO", LUZ_C)
			return true
		var sd := Vector3(cos(x.yaw), 0, -sin(x.yaw)) * (0.7 if randf() < 0.5 else -0.7)
		v_electro(x)
		x.position += sd
		C.tag(x, "ESQUIVA", RAYO_C)
		return true
	return false


func uso_reciente(f) -> bool:
	return f.ult_uso != null and C.t_now - f.ult_uso["t"] < 3.0


func bal_hab(f) -> float:
	var k: float = BAL_HAB.get(f.el, 1.0)
	if uso_reciente(f):
		k *= BAL_ID.get(f.el + ":" + f.ult_uso["id"], [1.0, 1.0])[0]
	return k


## marca y remate, distancia ideal, castigo al dash y golpe a la guardia
func tactica(f, x) -> float:
	if not uso_reciente(f):
		return 1.0
	var tp := tipo(f.el, f.ult_uso["id"])
	var k := 1.0
	var r = RANGO_OK.get(tp, null)
	var dd: float = C.hd(f.position, x.position)
	if r != null and dd >= r[0] and dd <= r[1]:
		k *= 1.2
	if tp == "CON":
		if not sx_on(x, "marca") and x.marca_t < C.t_now:
			sx_set(x, "marca", 4.0)
			x.marca_de = f
			x.marca_t = C.t_now + 0.5
			C.tag(x, MARCA_NOM.get(f.el, "MARCADO"), C2Modelo.COL[f.el])
		if C.t_now - x.dash_fin < 0.45 and x.dash == null:
			aturdir(x, 0.6)
			C.tag(x, "ATRAPADO TRAS EL DASH", Color("ffd24a"))
	elif (tp == "DIR" or tp == "ARE") and sx_on(x, "marca") and x.marca_de == f:
		x.sx["marca"] = 0.0
		k *= 1.5
		C.tag(x, "REMATE", Color("ffd24a"))
		if f.jug:
			C.evento("¡REMATE!", Color("ffd24a"), 0.6)
	if tp == "ARE" and x.guard:
		k *= 1.4
		x.g_hp -= 35.0
		C.romper_si_hace(x)
		C.tag(x, "GUARDIA AGRIETADA", Color("ff7a5a"))
	return k


func bloquea_muro(a: Vector3, b: Vector3):
	for M in muros:
		if not M["vivo"]:
			continue
		if _cruza(Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(M["a"].x, M["a"].z), Vector2(M["b"].x, M["b"].z)):
			return M
	return null


func _cruza(p1: Vector2, p2: Vector2, p3: Vector2, p4: Vector2) -> bool:
	var d := (p2 - p1).cross(p4 - p3)
	if absf(d) < 1e-6:
		return false
	var u := (p3 - p1).cross(p4 - p3) / d
	var v := (p3 - p1).cross(p2 - p1) / d
	return u > 0.0 and u < 1.0 and v > 0.0 and v < 1.0


## daño de habilidad (valores de Godot, escalados a la vida de aquí)
func herir(f, x, d: float, o := {}) -> void:
	if not C.alive(x):
		return
	var dot: bool = o.get("dot", false)
	if f != null and f != x and not dot:
		var M = bloquea_muro(f.position, x.position)
		if M != null:
			_muro_golpe(M)
			return
	if esquivo(x, dot):
		return
	if not dot and f != null and sx_on(f, "blind") and randf() < 0.5:
		C.tag(x, "FALLO", Color("dddddd"))
		return
	d *= KG * 1.6 * k_in(x, f) * (bal_hab(f) if f != null else 1.0)
	if C.ajeno_par(f, x):
		# en otro juego: se ve, pero lo decide el dueno del luchador
		if not dot and f != null:
			if not C.ajeno(f) and C.t_now - f.c_hit_t > 0.3:
				f.c_hit_t = C.t_now
				C.sumar_c(f)
			C.chispa(x.position + Vector3(0, 1.25, 0), C2Modelo.COL[f.el], 0.9)
		return
	if f != null and f != x and not dot:
		d *= tactica(f, x)
		if C.t_now - f.c_hit_t > 0.3:
			f.c_hit_t = C.t_now
			C.sumar_c(f)
	C.carga_impacto(f, x, d * (0.45 if dot else 1.0))
	if f != null and sx_on(f, "devour") and not dot:
		f.hp -= d * 0.4
		C.revisar_muerte(f)
	d *= (f.k_ab if f != null else 1.0) * x.k_def
	x.hp -= d
	x.t_combate = C.t_now
	if not dot:
		x.post = minf(100.0, x.post + d * 0.6)
	if x.armadura > C.t_now and not dot:
		x.hit_fl = 0.1
	elif o.has("lift"):
		x.st = "aire"
		x.st_t = 3.0
		x.vy = o["lift"]
		x.on_ground = false
		x.atk = null
		x.guard = false
		x.play("Aire_M_Elevado", 0.04, 1.0, true)
	elif o.has("stun"):
		aturdir(x, o["stun"])
	elif not dot and d > 4.0 and x.st != "stun" and x.st != "aire":
		x.st = "hit"
		x.st_t = 0.3
		x.atk = null
		x.play("Aire_M_Golpe" if randf() < 0.5 else "Aire_M_Golpe2", 0.04, 1.1, true)
	if o.has("knock"):
		C.empujar(x, o["knock"], o.get("up", 0.0))
	if not dot:
		C.chispa(x.position + Vector3(0, 1.25, 0), C2Modelo.COL[f.el if f else "luz"], 0.9)
		x.flinch = {"t": 0.0, "k": 0.9, "lado": 1.0}
	C.revisar_postura(x)
	C.revisar_muerte(x)


## golpe de habilidad del video (con guardia: la gasta)
func danio(f, o, dmg: float, x := {}) -> void:
	if o == null or o.dead or o.inv > 0.0:
		return
	if C.ajeno_par(f, o):
		if f != null:
			C.chispa(o.position + Vector3(0, 1.25, 0), C2Modelo.COL[f.el], 1.2 if o.guard else 0.9)
		return
	if f != null:
		var M = bloquea_muro(f.position, o.position)
		if M != null:
			_muro_golpe(M)
			return
	var dir: Vector3 = C.flat(o.position - f.position)
	if dir.length_squared() < 0.001:
		dir = f.fwd()
	dir = dir.normalized()
	if o.guard and not x.get("ignora", false) and C.cubre(o, f.position if f != null else o.position):
		o.g_hp -= dmg * 3.2
		C.romper_si_hace(o)
		o.post = minf(100.0, o.post + dmg * 1.4)
		if o.g_hp > 0.0:
			o.hp -= dmg * 0.3 * (f.k_ab if f != null else 1.0) * o.k_def
		C.chispa(o.position + Vector3(0, 1.25, 0), C2Modelo.COL[f.el], 1.2)
	else:
		o.hp -= dmg * (f.k_ab if f != null else 1.0) * o.k_def
		o.post = minf(100.0, o.post + dmg * 2.0)
		o.t_combate = C.t_now
		if o.armadura > C.t_now:
			o.hit_fl = 0.1
		elif x.has("aturde"):
			o.atk = null
			o.guard = false
			o.st = "stun"
			o.st_t = minf(1.3, x["aturde"] * 0.5)
			o.play("Aire_M_Aturdido", 0.1)
		else:
			C.golpeado(o, f, x.get("fuerte", false), {})
	if x.has("emp"):
		o.vel += dir * x["emp"]
	C.carga_impacto(f, o, dmg)
	C.revisar_postura(o)
	C.revisar_muerte(o)


# ---------------- utilidades de habilidades ----------------
func foes(f) -> Array:
	return C.rivales(f)


## los que estan alrededor de un golpe a uno solo (menos ese uno)
func alrededor(f, x, p: Vector3, r: float) -> Array:
	var L := []
	for o in foes(f):
		if o != x and C.alive(o) and o.inv <= 0.0 and C.hd(o.position, p) < r and absf(o.position.y - p.y) < 2.5:
			L.append(o)
	return L


## daño de ulti a los de alrededor del objetivo
func ult_area(c, x, dd: float) -> void:
	if c == null or x == null:
		return
	for o in alrededor(c, x, x.position, 4.0):
		o.hp -= dd * 0.6 * o.k_def
		o.t_combate = C.t_now
		C.chispa(o.position + Vector3(0, 1.25, 0), C2Modelo.COL[c.el], 0.9)
		C.revisar_muerte(o)


func objetivo(f, r: float, cono := 0.2):
	var fw: Vector3 = f.fwd()
	var best = null
	var bd := 1e9
	for o in foes(f):
		var d: Vector3 = C.flat(o.position - f.position)
		var L := d.length()
		if L > r:
			continue
		if L > 1.0 and d.normalized().dot(fw) < cono:
			continue
		if L < bd:
			bd = L
			best = o
	return best


func tgt(f, rng: float):
	var L = C.LK() if f.jug else null
	if L != null and C.hd(L.position, f.position) <= rng:
		return L
	if not f.jug:
		var o = C.objetivo_de(f)
		if o != null and C.hd(o.position, f.position) <= rng:
			return o
	return objetivo(f, rng, -0.2)


func ahead(f, rng: float, dflt: float) -> Vector3:
	var x = tgt(f, rng)
	return C.flat(x.position) if x != null else C.flat(f.position + f.fwd() * dflt)


func whiff(f) -> bool:
	if f.jug:
		C.evento("SIN OBJETIVO", Color("aab4c0"), 0.5)
	return false


func face(f, p: Vector3) -> void:
	f.yaw = atan2(p.x - f.position.x, p.z - f.position.z)


func out_dir(p: Vector3, q: Vector3) -> Vector3:
	var v: Vector3 = C.flat(q - p)
	return Vector3(1, 0, 0) if v.length_squared() < 0.001 else v.normalized()


func seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(1e-6, ab.length_squared()), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func cono(f, rng: float, cos_a: float, fn: Callable) -> void:
	var fw: Vector3 = f.fwd()
	for x in foes(f):
		var v: Vector3 = C.flat(x.position - f.position)
		var d := v.length()
		if d < rng and (d < 0.8 or v.normalized().dot(fw) > cos_a):
			fn.call(x, v, d)


func lanzar_self(f, v: Vector3, vy: float) -> void:
	f.atk = null
	f.vel = C.flat(v)
	f.vy = vy
	f.on_ground = false


func mano(f) -> Vector3:
	var bi: int = f.m.skel.find_bone("mixamorig_LeftHand")
	if bi < 0:
		return f.ctr()
	return f.m.skel.global_transform * f.m.skel.get_bone_global_pose(bi).origin


func hueso(f, n: String) -> Vector3:
	var bi: int = f.m.skel.find_bone("mixamorig_" + n)
	if bi < 0:
		return f.ctr()
	return f.m.skel.global_transform * f.m.skel.get_bone_global_pose(bi).origin


func punta(f) -> Vector3:
	return f.m.hold.global_transform * Vector3(0, 0, 0.9)


func punto_cuerpo(x) -> Vector3:
	return x.position + Vector3(randf_range(-0.25, 0.25), 0.4 + randf() * 1.2, randf_range(-0.25, 0.25))








func tick(dt: float) -> void:
	fx_tick(dt)
	for i in range(areas.size() - 1, -1, -1):
		if i >= areas.size():
			continue
		var a: Dictionary = areas[i]
		a["t"] += dt
		var t: float = minf(a["t"], a["dur"])
		if a.has("u") and a["u"].is_valid():
			a["u"].call(t / maxf(0.0001, a["dur"]), dt)
		if a.has("upd") and a["upd"].is_valid():
			a["upd"].call(t, dt)
		if a.has("tick"):
			a["acc"] += dt
			while a["acc"] >= a["tick"]:
				a["acc"] -= a["tick"]
				if a.has("on_tick"):
					a["on_tick"].call()
		if a["t"] >= a["dur"]:
			areas.erase(a)
			if a.has("obj") and is_instance_valid(a["obj"]):
				a["obj"].queue_free()
			if a.has("end") and a["end"].is_valid():
				a["end"].call()
	for i in range(proy.size() - 1, -1, -1):
		var p: Dictionary = proy[i]
		p["vida"] -= dt
		p["pos"] += p["v"] * dt
		if p.has("upd"):
			p["upd"].call(p)
		var fin: bool = p["vida"] <= 0.0 or p["pos"].y < 0.05
		for k in C.obst:
			if C.hd(p["pos"], k["p"]) < k["r"] - 0.2 and p["pos"].y < 2.5:
				fin = true
		if bloquea_muro(p["pos"] - p["v"] * dt, p["pos"]) != null:
			fin = true
		if not fin:
			for o in foes(p["f"]):
				if p["toc"].has(o):
					continue
				if (o.position + Vector3(0, 1.0, 0)).distance_to(p["pos"]) < p["r"] + 0.5:
					p["toc"][o] = true
					if p.has("golpe"):
						p["golpe"].call(o)
					if not p.get("atraviesa", false):
						fin = true
						break
		if fin:
			proy.remove_at(i)
			if p.has("fin"):
				p["fin"].call(p)


func proyectil(f, o: Dictionary) -> Dictionary:
	var p := {"f": f, "pos": o["pos"], "v": o["dir"] * o["vel"], "r": o.get("r", 0.6), "vida": o["alc"] / o["vel"], "toc": {}}
	for k in ["upd", "golpe", "fin", "atraviesa"]:
		if o.has(k):
			p[k] = o[k]
	proy.append(p)
	return p


func bola(f, from: Vector3, x, c: Color, speed: float, r: float, homing: float, on_end: Callable, on_hit := Callable()) -> void:
	var core := _malla_esfera(r, c)
	C.add_child(core)
	core.global_position = from
	if c == FUEGO_C:
		var vf := VfxFuego.get_for(C)
		if vf:
			vf.fireball(core, r * 2.2)
	var v: Vector3 = ((x.ctr() if C.alive(x) else from + f.fwd() * 10.0) - from).normalized() * speed
	var st := {"done": false, "v": v}
	area({"dur": 2.5, "upd": func(_t, dt):
		if st["done"] or not is_instance_valid(core):
			return
		if homing > 0.0 and C.alive(x):
			st["v"] = st["v"].lerp((x.ctr() - core.global_position).normalized() * speed, minf(1.0, dt * homing))
		core.global_position += st["v"] * dt
		if c == OSC_C and randf() < 0.5:
			v_humo(core.global_position, Color(0.07, 0.02, 0.12), 1, 0.4)
		var hit = null
		for y in foes(f):
			if y.ctr().distance_to(core.global_position) < r + 0.6:
				hit = y
				break
		var fin: bool = hit != null or core.global_position.y < 0.05
		for k in C.obst:
			if C.hd(core.global_position, k["p"]) < k["r"] - 0.2 and core.global_position.y < 2.5:
				fin = true
		if fin:
			st["done"] = true
			if hit != null and on_hit.is_valid():
				on_hit.call(hit)
			on_end.call(core.global_position)
			core.visible = false, "end": func():
		if is_instance_valid(core):
			if not st["done"]:
				on_end.call(core.global_position)
			core.queue_free()})


func haz(f, from: Vector3, dir: Vector3, L: float, w: float, d: float, c: Color) -> void:
	var end := from + dir.normalized() * L
	for k in [[w * 0.22, 0.95], [w * 0.5, 0.35]]:
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = k[0]
		cm.bottom_radius = k[0]
		cm.height = L
		mi.mesh = cm
		var mt := _mat_add(c, k[1])
		mi.material_override = mt
		C.add_child(mi)
		mi.global_position = from.lerp(end, 0.5)
		mi.global_basis = Basis(Quaternion(Vector3.UP, dir.normalized()))
		fx_t(0.35, func(u, _dt):
			if is_instance_valid(mi):
				mt.albedo_color.a = k[1] * (1.0 - u)
				mi.scale = Vector3(1.0 + u, 1.0, 1.0 + u), func():
			if is_instance_valid(mi):
				mi.queue_free())
	for x in foes(f):
		if seg_dist(x.ctr(), from, end) < w * 0.5 + 0.5:
			herir(f, x, d)
	v_luz(from, c, 3.0, 0.3)


func apuntar(f, from: Vector3, x) -> Vector3:
	return (x.ctr() - from).normalized() if C.alive(x) else f.fwd()


# ---------------- efectos (sin partículas redondas) ----------------
func _mat_add(c: Color, a := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_color = Color(c.r, c.g, c.b, a)
	return m


func _malla_esfera(r: float, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 3.0
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func v_luz(p: Vector3, c: Color, e: float, T: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = e
	l.omni_range = 9.0
	C.add_child(l)
	l.global_position = p
	fx_t(T, func(u, _dt):
		if is_instance_valid(l):
			l.light_energy = e * (1.0 - u), func():
		if is_instance_valid(l):
			l.queue_free())


func v_bolt(a: Vector3, b: Vector3, c := RAYO_C, w := 0.05) -> void:
	Fx.bolt(C, a, b, c, w, 0.22)


func v_electro(x, dur := 0.45) -> void:
	var v := VfxRayo.get_for(C)
	if v:
		v.body(x, dur)


func v_arco_suelo(p: Vector3, dir: Vector3, L: float) -> void:
	var a := Vector3(p.x, 0.06, p.z)
	var b = a + C.flat(dir).normalized() * L
	v_bolt(a, b + Vector3(0, 0.05, 0), RAYO_C, 0.04)


func v_fuego(p: Vector3, s: float) -> void:
	var vf := VfxFuego.get_for(C)
	if vf:
		vf.explode(p, s)


func v_anillo_fuego(p: Vector3, r: float) -> void:
	var vf := VfxFuego.get_for(C)
	if vf:
		vf.ring(p, r)


func v_burn(x, t: float) -> void:
	var vf := VfxFuego.get_for(C)
	if vf:
		vf.burning(x, t)


func v_humo(p: Vector3, c: Color, n := 6, s := 1.0) -> void:
	var vf := VfxFuego.get_for(C)
	if vf == null:
		return
	var sm: CPUParticles3D = vf._smoke(n, 1.4, 0.9 * s)
	sm.one_shot = true
	sm.explosiveness = 0.7
	sm.color = c
	vf._add_tmp(sm, p, 2.2)


func v_polvo(p: Vector3, n := 6, s := 1.0) -> void:
	v_humo(Vector3(p.x, 0.15, p.z), Color(0.62, 0.55, 0.45, 0.7), n, s)


## hebras de viento: trazos finos que avanzan y se deshacen
func v_viento(p: Vector3, dir: Vector3, L: float, n := 10, c := AIRE_C, abre := 0.35) -> void:
	for i in n:
		var d := (dir.normalized() + Vector3(randf_range(-abre, abre), randf_range(-abre, abre) * 0.5, randf_range(-abre, abre))).normalized()
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var ln := randf_range(0.5, 1.1)
		bm.size = Vector3(0.012, 0.012, ln)
		mi.mesh = bm
		var mt := _mat_add(c, 0.6)
		mi.material_override = mt
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		C.add_child(mi)
		var p0 := p + Vector3(randf_range(-0.4, 0.4), randf_range(-0.5, 0.5), randf_range(-0.4, 0.4))
		mi.global_position = p0
		mi.look_at_from_position(p0, p0 + d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT)
		var dl := randf() * 0.12
		var T := randf_range(0.3, 0.5)
		fx_t(T + dl, func(u, _dt):
			if not is_instance_valid(mi):
				return
			var k := clampf((u * (T + dl) - dl) / T, 0.0, 1.0)
			mi.global_position = p0 + d * (L * k)
			mt.albedo_color.a = 0.6 * sin(k * PI), func():
			if is_instance_valid(mi):
				mi.queue_free())


func v_remolino(p: Vector3, r: float, n := 12, alto := 1.6) -> void:
	for i in n:
		var a := randf() * TAU
		var q := p + Vector3(cos(a) * r, randf() * alto, sin(a) * r)
		v_viento(q, Vector3(-sin(a), 0.25, cos(a)), r * 1.5, 1)


func v_pico(p: Vector3, s: float) -> void:
	# pico de roca partida que rompe el suelo, con astillas
	var g := Node3D.new()
	C.add_child(g)
	var mat := mat_piedra()
	var mi := piedra_m(g_pico_roca(0.55 * s, 2.0 * s), false, false, mat)
	g.add_child(mi)
	mi.rotation = Vector3(randf_range(-0.2, 0.2), randf() * TAU, randf_range(-0.2, 0.2))
	for i in 2:
		var a := randf() * TAU
		var ms := piedra_m(g_pico_roca(0.22 * s, (0.6 + randf() * 0.4) * s), false, false, mat)
		g.add_child(ms)
		ms.position = Vector3(cos(a), 0, sin(a)) * 0.45 * s
		ms.rotation = Vector3(cos(a) * 0.5, randf() * TAU, -sin(a) * 0.5)
	g.global_position = Vector3(p.x, -2.1 * s, p.z)
	var tw := g.create_tween()
	tw.tween_property(g, "global_position:y", -0.1 * s, 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(g, "global_position:y", -2.3 * s, 0.5)
	tw.tween_callback(g.queue_free)
	brote(Vector3(p.x, 0, p.z), 0.5 + 0.4 * s, 3)


func v_roca(r: float) -> MeshInstance3D:
	return piedra_m(g_roca_det(r, Vector3(1.0, 0.85, 1.0)) if r >= 0.3 else g_roca_irreg(r))


func v_cadena(a: Vector3, b: Vector3, T: float) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.05, 0.05, maxf(0.1, a.distance_to(b)))
	mi.mesh = bm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.08, 0.03, 0.12)
	m.emission_enabled = true
	m.emission = OSC_C
	m.emission_energy_multiplier = 0.8
	mi.material_override = m
	C.add_child(mi)
	mi.look_at_from_position(a.lerp(b, 0.5), b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT)
	fx_t(T, func(_u, _dt): pass, func():
		if is_instance_valid(mi):
			mi.queue_free())


func v_tentaculo(base: Vector3, obj: Vector3, T: float) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.03
	cm.bottom_radius = 0.16
	cm.height = 1.0
	cm.radial_segments = 8
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.05, 0.01, 0.08)
	m.roughness = 0.6
	mi.material_override = m
	C.add_child(mi)
	fx_t(T, func(u, _dt):
		if not is_instance_valid(mi):
			return
		var sube = minf(1.0, u * 5.0) * ((1.0 - u) / 0.15 if u > 0.85 else 1.0)
		var top := base.lerp(obj, sube) + Vector3(sin(u * 20.0) * 0.08, 0, cos(u * 17.0) * 0.08)
		var L := maxf(0.05, base.distance_to(top))
		mi.global_position = base.lerp(top, 0.5)
		mi.global_basis = Basis(Quaternion(Vector3.UP, (top - base).normalized())).scaled(Vector3(1, L, 1)), func():
		if is_instance_valid(mi):
			mi.queue_free())


func _muro_golpe(M: Dictionary) -> void:
	M["hp"] -= 25.0
	C.chispa(M["c"] + Vector3(0, 1.4, 0), Color("d8c0a0"), 1.0)


# ---------------- lanzar ----------------
func habilidad(f, k: String) -> bool:
	if C.cuenta > 0.0:
		return false
	var id: String = f.kit.get(k, "")
	if id == "":
		return false
	var peso := "ligera" if id.begins_with("g:0:") or id == "v:Q" else "media"
	if f.cds[k] > 0.0 or f.dash != null:
		return false
	var cst := costo(f, k)
	if cst > 0.0 and f.en < cst:
		if f.jug and f.en_aviso < C.t_now:
			f.en_aviso = C.t_now + 0.8
			C.tag(f, "SIN ENERGÍA", Color("b48cff"))
		return false
	if f.atk != null:
		if peso == "ligera" and f.atk["t"] > f.atk["h0"]:
			f.atk = null
		else:
			return false
	if C.ocupado(f):
		return false
	var g := gesto(f.el, id)
	var clip: String = g[0]
	var rel: float = g[1]
	var sp := 1.45 if peso == "ligera" else 1.15
	var st_max := 0.5 if peso == "ligera" else 0.8
	f.en -= cst
	f.cds[k] = CD_CORTO
	f.ult_uso = {"id": id, "k": k, "t": C.t_now}
	f.guard = false
	f.st = "cast"
	f.st_t = minf(C.DUR.get(clip, 0.6) / sp, st_max)
	var L = (C.LK() if C.LK() != null else C.cercano_r(f, 25.0)) if f.jug else C.objetivo_de(f)
	if C.alive(L):
		face(f, L.position)
	f.play(clip, 0.06, sp, true)
	if f.el != "aire":
		nube(manoP(f), COLS[f.el], 10, {"sp": 2, "T": 0.4, "s": 0.2})
	if f.jug:
		C.evento(nombre(f.el, id), C2Modelo.COL[f.el], 0.7)
	if peso == "media":
		f.post = maxf(0.0, f.post - 5.0)
	later(rel / sp, func():
		if f.dead or f.st in ["hit", "stun", "aire"]:
			return
		var r = lanzar(f, id)
		if r is bool and r == false:
			f.cds[k] = 0.6)
	return true


func lanzar(f, id: String):
	var m = "_" + f.el + "_" + id.replace(":", "_")
	if has_method(m):
		return call(m, f)
	return false


# ---------------- estados por cuadro ----------------
func tick_sx(x, dt: float) -> void:
	if x.dead:
		return
	if x.dot != null and x.dot["hasta"] > C.t_now and not C.ajeno(x):
		x.hp -= x.dot["dps"] * dt
		C.revisar_muerte(x)
	if x.paral > C.t_now and x.st != "stun":
		x.st = "stun"
		x.st_t = maxf(x.st_t, x.paral - C.t_now)
		x.play("Aire_M_Golpe2", 0.06)
	if sx_on(x, "noBlk") and x.guard:
		x.guard = false
	if sx_on(x, "rock") and is_instance_valid(x.rk):
		x.rk.global_position = x.ctr() + x.fwd() * 0.75
	elif x.rk != null and is_instance_valid(x.rk):
		x.rk.queue_free()
		x.rk = null
	if sx_on(x, "tether") and C.alive(x.tether_src):
		var d: Vector3 = C.flat(x.position - x.tether_src.position)
		if d.length() > 6.0:
			x.position = Vector3(x.tether_src.position.x, x.position.y, x.tether_src.position.z) + d.normalized() * 6.0
		if randf() < dt * 6.0:
			v_cadena(mano(x.tether_src), hueso(x, "Spine1"), 0.12)
	if sx_on(x, "repulsor"):
		for y in foes(x):
			if C.alive(y) and C.hd(y.position, x.position) < 2.6:
				C.empujar(y, out_dir(x.position, y.position) * (dt * 60.0))
		for q in proy:
			if q["f"] != x and q["pos"].distance_to(x.ctr()) < 2.8:
				q["vida"] = 0.0
		if randf() < dt * 14.0:
			var a := randf() * TAU
			v_arco_suelo(x.position, Vector3(cos(a), 0, sin(a)), 2.0)
	if sx_on(x, "dodge") or sx_on(x, "piesR") or sx_on(x, "guardiaC"):
		if randf() < dt * 3.0:
			v_electro(x, 0.4)
	if sx_on(x, "fear") and x.fear_from != null:
		pass
	if x.glow_n != null and is_instance_valid(x.glow_n):
		x.glow_n.visible = sx_on(x, "glow")


## guardia conductora: el que golpea la guardia queda paralizado
func guardia_conductora(o, f, perfecto: bool) -> void:
	var t := punta(o)
	for i in 4:
		v_bolt(t, punto_cuerpo(f))
	v_electro(f, 0.6)
	if perfecto:
		f.paral = C.t_now + 1.5
		aturdir(f, 1.5)
		C.tag(f, "PARALIZADO", RAYO_C)
	else:
		aturdir(f, 0.6)


func roca_lanzar(f) -> void:
	var m: MeshInstance3D = f.rk
	f.rk = null
	f.sx["rock"] = 0.0
	if m == null or not is_instance_valid(m):
		return
	var x = tgt(f, 20.0)
	var from := m.global_position
	var v := apuntar(f, from, x) * 24.0
	f.play("Aire_M_Cast2", 0.06, 1.6, true)
	var st := {"hit": false}
	fx_t(1.1, func(_u, dt):
		if st["hit"] or not is_instance_valid(m):
			return
		m.global_position += v * dt
		m.rotation.x += 0.2
		for y in foes(f):
			if y.ctr().distance_to(m.global_position) < 1.3:
				st["hit"] = true
				herir(f, y, 34.0, {"stun": 0.6, "knock": C.flat(v).normalized() * 7.0})
				v_polvo(m.global_position, 6)
				m.visible = false
				break, func():
		if is_instance_valid(m):
			m.queue_free())


# =====================================================================
# RAYO
# =====================================================================
func _rayo_g_0_0(f):
	sx_set(f, "dodge", 4.0)
	v_electro(f, 4.0)


func _toque(f, x, alcance: float, on_hit: Callable, col: Color, fuego := false) -> void:
	face(f, x.position)
	var p0: Vector3 = f.position
	f.inv = 0.3
	f.play("Aire_M_Arrancada", 0.04, 1.8, true)
	fx_t(0.28, func(u, _dt):
		if not C.alive(f) or not C.alive(x):
			return
		var d: Vector3 = C.flat(x.position - p0)
		var L := maxf(0.0, d.length() - 1.0)
		f.position = p0 + d.normalized() * (L * minf(1.0, u * 1.15))
		face(f, x.position), func():
		if not C.alive(f) or not C.alive(x):
			return
		f.play("L_Toque", 0.05, 1.0, true)
		f.st = "cast"
		f.st_t = 0.55
		if C.hd(x.position, f.position) < alcance:
			on_hit.call()
		else:
			whiff(f))


func _rayo_g_0_1(f):
	var x = tgt(f, 7.0)
	if x == null:
		return whiff(f)
	_toque(f, x, 1.9, func():
		var h := mano(f)
		for i in 6:
			v_bolt(h, punto_cuerpo(x))
		v_electro(x, 1.3)
		herir(f, x, 20.0, {"stun": 1.3})
		x.paral = C.t_now + maxf(1.3, x.st_t)
		C.tag(x, "PARALIZADO", RAYO_C)
		C.shake(0.15), RAYO_C)


func _rayo_g_0_2(f):
	sx_set(f, "guardiaC", 5.0)
	C.poner_guardia(f, true)
	var t := punta(f)
	for i in 4:
		v_bolt(mano(f), t, RAYO_C, 0.03)
	v_electro(f, 0.6)


func _rayo_g_0_3(f):
	var x = tgt(f, 3.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	f.play("Aire_K_attack_2", 0.04, 1.8, true)
	f.st = "cast"
	f.st_t = 0.45
	later(0.16, func():
		if not C.alive(f) or not C.alive(x) or C.hd(x.position, f.position) > 3.2:
			whiff(f)
			return
		var h := hueso(f, "RightHand")
		for i in 4:
			v_bolt(h, punto_cuerpo(x))
		herir(f, x, 10.0, {"stun": 0.3})
		sx_set(x, "invertido", 2.0)
		v_electro(x, 2.0)
		C.tag(x, "CONTROLES INVERTIDOS", RAYO_C)
		C.shake(0.15))


func _rayo_g_1_0(f):
	var x = tgt(f, 11.0)
	var a: Vector3 = f.position
	var dir: Vector3 = C.flat(x.position - a) if x != null else f.fwd()
	var L := minf(10.0, (dir.length() if x != null else 7.0) + 2.5)
	dir = dir.normalized()
	var en = C.flat(a + dir * L)
	for y in foes(f):
		if seg_dist(C.flat(y.position), C.flat(a), en) < 1.8:
			herir(f, y, 42.0, {"stun": 0.5})
	v_bolt(a + Vector3(0, 1, 0), en + Vector3(0, 1, 0), RAYO_C, 0.06)
	var vr := VfxRayo.get_for(C)
	if vr:
		vr.trail(a + Vector3(0, 1, 0), en + Vector3(0, 1, 0))
	f.position = en
	f.inv = 0.3
	if x != null:
		face(f, x.position)
	else:
		f.yaw = atan2(dir.x, dir.z)
	C.shake(0.2)


func _rayo_g_1_1(f):
	var SR := 3.0
	for i in 12:
		var a := i / 12.0 * TAU
		v_arco_suelo(f.position, Vector3(cos(a), 0, sin(a)), SR)
	area({"dur": 5.0, "tick": 0.25, "upd": func(_t, _dt):
		if randf() < 0.6:
			var an := randf() * TAU
			var rr := randf() * SR * 0.85
			var p: Vector3 = f.position + Vector3(sin(an) * rr, 0, cos(an) * rr)
			v_arco_suelo(p, Vector3(sin(an + 1.6), 0, cos(an + 1.6)), 0.8 + randf() * 1.2), "on_tick": func():
		if not C.alive(f):
			return
		for x in foes(f):
			if C.hd(x.position, f.position) < SR and x.position.y < 0.6:
				lento(x, 0.35, 0.55)
				sx_set(x, "noDash", 0.35)
				herir(f, x, 3.0, {"dot": true})})


func _rayo_g_1_2(f):
	sx_set(f, "repulsor", 3.5)
	v_electro(f, 3.5)
	for i in 10:
		var a := i / 10.0 * TAU
		v_arco_suelo(f.position, Vector3(cos(a), 0, sin(a)), 2.6)
	C.shake(0.15)


func _rayo_g_1_3(f):
	sx_set(f, "piesR", 5.0)
	v_electro(f, 1.0)


func _rayo_v_E(f):
	var o = objetivo(f, 8.0, 0.5)
	var p0: Vector3 = f.position
	var dir: Vector3 = C.flat(o.position - p0).normalized() if o != null else f.fwd()
	var L: float = clampf(o.position.distance_to(p0) - 1.1, 0.0, 7.0) if o != null else 5.0
	f.inv = 0.45
	if o != null:
		face(f, o.position)
	v_electro(f, 0.6)
	f.play("Aire_N_A3_V2_Embestida", 0.04, 2.4, true)
	fx_t(0.3, func(u, _dt):
		if f.dead:
			return
		f.position = p0 + dir * (L * u * u)
		if randf() < 0.6:
			v_arco_suelo(f.position, -dir, 1.2), func():
		if f.dead:
			return
		f.play("Aire_A1_V3_Estocada", 0.03, 1.7, true)
		f.st = "cast"
		f.st_t = 0.35
		later(0.12, func():
			if f.dead:
				return
			var tip := punta(f)
			for i in 4:
				v_bolt(tip, tip + dir * (1.0 + randf()) + Vector3(randf_range(-0.25, 0.25), randf_range(-0.25, 0.25), randf_range(-0.25, 0.25)))
			var ok := false
			for x in foes(f):
				if x.position.distance_to(f.position + dir * 1.2) < 1.7:
					ok = true
					danio(f, x, 16.0, {"emp": 15.0, "fuerte": true})
					v_electro(x, 0.6)
			if ok:
				C.shake(0.35)
				v_luz(tip, RAYO_C, 6.0, 0.3)))


func _rayo_v_F(f):
	var p: Vector3 = f.position
	for i in 18:
		var a := i / 18.0 * TAU + randf() * 0.3
		v_arco_suelo(p, Vector3(cos(a), 0, sin(a)), 4.5 + randf() * 1.5)
	var vr := VfxRayo.get_for(C)
	if vr:
		vr.shock(p, 4.8)
	v_electro(f, 0.6)
	v_luz(p + Vector3(0, 1, 0), RAYO_C, 8.0, 0.45)
	v_polvo(p, 8, 1.1)
	for o in foes(f):
		if o.position.distance_to(p) <= 4.8:
			danio(f, o, 10.0, {"emp": 13.0, "fuerte": true})
			v_electro(o, 0.6)
	C.shake(0.4)
	C.cam_punch = 3.0


# =====================================================================
# FUEGO
# =====================================================================
func _fuego_g_0_0(f):
	var p: Vector3 = C.flat(f.position)
	v_anillo_fuego(p, 7.0)
	for x in foes(f):
		if C.hd(x.position, p) < 6.6:
			herir(f, x, 38.0, {"knock": out_dir(p, x.position) * 9.0})
			quemar(x, 3.0, 8.0)
	v_luz(p + Vector3(0, 1, 0), FUEGO_C, 6.0, 0.4)
	C.shake(0.15)


func _fuego_g_0_3(f):
	sx_set(f, "noAtk", 1.6)
	lento(f, 1.6, 0.45)
	var vf := VfxFuego.get_for(C)
	if vf:
		vf.thrower(f.m.hold, 1.6)
	area({"dur": 1.6, "tick": 0.15, "on_tick": func():
		if not C.alive(f):
			return
		var fw: Vector3 = f.fwd()
		for x in foes(f):
			var v: Vector3 = C.flat(x.position - f.position)
			if v.length() < 6.2 and v.normalized().dot(fw) > 0.72:
				herir(f, x, 7.0, {"dot": true})
				quemar(x, 2.0, 6.0)})


func _fuego_g_1_0(f):
	var p: Vector3 = C.flat(f.position)
	v_anillo_fuego(p, 8.0)
	for x in foes(f):
		if C.hd(x.position, p) < 8.0:
			herir(f, x, 10.0)
			x.est = maxf(0.0, x.est - 0.4)
			sx_set(x, "heat", 3.0)
			C.tag(x, "AGOTADO", Color("ffb36b"))
	sx_set(f, "melena", 6.0)
	v_burn(f, 1.2)


func _fuego_g_1_1(f):
	sx_set(f, "embers", 5.0)
	v_burn(f, 5.0)


func _fuego_g_1_2(f):
	var x = tgt(f, 7.0)
	if x == null:
		return whiff(f)
	_toque(f, x, 1.9, func():
		var h := mano(f)
		v_fuego(h + f.fwd() * 0.4, 0.4)
		herir(f, x, 16.0, {"stun": 0.5})
		quemar(x, 4.0, 7.0)
		sx_set(x, "ardiendo", 4.0)
		C.tag(x, "EN LLAMAS", FUEGO_C)
		C.shake(0.15)
		v_luz(h, FUEGO_C, 8.0, 0.3), FUEGO_C, true)


# =====================================================================
# TIERRA
# =====================================================================
func _tierra_g_0_0(f):
	var a: Vector3 = f.position
	var x0 = tgt(f, 10.0)
	var fw: Vector3 = f.fwd()
	if x0 != null:
		fw = C.flat(x0.position - a).normalized()
		face(f, x0.position)
	var hit := {}
	for i in 5:
		later(i * 0.05 + 0.001, func():
			var q = C.flat(a + fw * (1.8 + i * 1.6))
			v_pico(q, 1.0 + i * 0.06)
			C.shake(0.06)
			for x in foes(f):
				if not hit.has(x) and C.hd(x.position, q) < 1.5:
					hit[x] = true
					herir(f, x, 36.0, {"lift": 5.5}))


func _tierra_g_0_1(f):
	var fw: Vector3 = f.fwd()
	var p = C.flat(f.position + fw * 2.6)
	var n := Vector3(-fw.z, 0, fw.x)
	C.shake(0.12)
	v_polvo(p, 8, 1.4)
	var g := Node3D.new()
	C.add_child(g)
	var obs: Array = []
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color("7d6a52")
	mt.roughness = 1.0
	for i in range(-2, 3):
		var q = p + n * (i * 0.95)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.05, 2.6, 0.8)
		mi.mesh = bm
		mi.material_override = mt
		g.add_child(mi)
		mi.global_position = Vector3(q.x, 1.3, q.z)
		mi.rotation.y = atan2(fw.x, fw.z)
		var ob := {"p": q, "r": 0.62}
		C.obst.append(ob)
		obs.append(ob)
	for x in foes(f):
		for o in obs:
			if C.hd(x.position, o["p"]) < 1.7:
				herir(f, x, 24.0, {"stun": 0.5})
				C.empujar(x, fw * 10.0)
				C.tag(x, "EMPUJADO", Color("d8c0a8"))
				break
	var MU := {"a": p - n * 2.5, "b": p + n * 2.5, "c": p, "vivo": true, "hp": 170.0}
	muros.append(MU)
	var quitar := func():
		MU["vivo"] = false
		muros.erase(MU)
		if is_instance_valid(g):
			g.queue_free()
		for o in obs:
			C.obst.erase(o)
		v_polvo(p, 10, 1.4)
	area({"dur": 7.0, "upd": func(t, dt):
		if not MU["vivo"]:
			return
		if is_instance_valid(g):
			g.position.y = -2.6 * (1.0 - minf(1.0, t / 0.25))
		for x in foes(f):
			if x.atk != null:
				for o in obs:
					if C.hd(x.position, o["p"]) < 2.0:
						MU["hp"] -= 60.0 * dt
						break
		if MU["hp"] <= 0.0:
			quitar.call(), "end": func():
		if MU["vivo"]:
			quitar.call()})


func _tierra_g_0_2(f):
	var p: Vector3 = C.flat(f.position)
	C.shake(0.2)
	for k in 6:
		var a := k / 6.0 * TAU
		v_pico(Vector3(p.x + sin(a) * 2.4, 0, p.z + cos(a) * 2.4), 0.55)
	v_polvo(p, 10, 2.0)
	for x in foes(f):
		if C.hd(x.position, p) < 4.4:
			herir(f, x, 22.0, {"stun": 0.8})
			sx_set(x, "noBlk", 1.2)
			C.tag(x, "SIN EQUILIBRIO", Color("d8c0a8"))


func _tierra_g_1_0(f):
	sx_set(f, "coraza", 6.0)
	v_polvo(f.position, 6)


func _tierra_g_1_1(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var p: Vector3 = C.flat(x.position)
	v_polvo(p, 8, 1.2)
	raiz(x, 2.2)
	herir(f, x, 24.0)
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.9
	cm.bottom_radius = 1.2
	cm.height = 0.5
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("6b5a46")
	m.roughness = 1.0
	mi.material_override = m
	C.add_child(mi)
	mi.global_position = p + Vector3(0, 0.25, 0)
	later(2.2, func():
		if is_instance_valid(mi):
			mi.queue_free())
	C.tag(x, "HUNDIDO", Color("d8c0a8"))
	later(1.8, func():
		if C.alive(x):
			lento(x, 1.5, 0.6))


func _tierra_g_1_2(f):
	sx_set(f, "firm", 5.0)
	v_polvo(f.position, 5)


func _tierra_g_1_3(f):
	sx_set(f, "stoneW", 6.0)
	v_polvo(mano(f), 4, 0.6)


func _tierra_v_E(f):
	var r := v_roca(0.6)
	var o = objetivo(f, 16.0, 0.4)
	var ini: Vector3 = C.flat(f.position + f.fwd() * 1.2) + Vector3(0, 1.6, 0)
	var dir: Vector3 = ((o.position + Vector3(0, 1, 0)) - ini).normalized() if o != null else f.fwd()
	r.global_position = ini
	v_polvo(f.position + f.fwd() * 1.2, 5)
	proyectil(f, {"pos": ini, "dir": dir, "vel": 17.0, "alc": 18.0, "r": 0.7,
		"upd": func(p):
			if is_instance_valid(r):
				r.global_position = p["pos"]
				r.rotation.x += 0.25
				r.rotation.z += 0.15, "fin": func(p):
			if is_instance_valid(r):
				r.queue_free()
			v_polvo(p["pos"], 8, 1.2)
			C.shake(0.3), "golpe": func(x): danio(f, x, 16.0, {"emp": 12.0, "fuerte": true})})


# =====================================================================
# AIRE
# =====================================================================
func _aire_g_0_0(f):
	var fw: Vector3 = f.fwd()
	var o: Vector3 = f.position + fw * 0.6 + Vector3(0, 1.0, 0)
	v_viento(o, fw, 8.0, 30, AIRE_C, 0.45)
	for i in range(1, 7):
		later(i * 0.045 + 0.001, func(): v_polvo(f.position + fw * (i * 1.15), 2, 0.6 + i * 0.1))
	C.shake(0.12)
	cono(f, 7.5, 0.6, func(x, v, _d):
		herir(f, x, 30.0, {"knock": v.normalized() * 22.0, "up": 4.5})
		v_polvo(x.position, 3))


func _aire_g_0_2(f):
	var tp := ahead(f, 9.0, 6.0)
	var c := tp + Vector3(0, 1, 0)
	v_remolino(c, 2.4, 16, 1.6)
	later(0.35, func():
		for i in 24:
			var d := Vector3(randf() - 0.5, (randf() - 0.25) * 0.7, randf() - 0.5).normalized()
			v_viento(c + d * 0.3, d, 2.4 + randf() * 1.6, 1)
		v_polvo(tp, 10, 1.4)
		C.shake(0.2)
		for x in foes(f):
			if C.hd(x.position, tp) < 3.3:
				herir(f, x, 30.0, {"stun": 1.0, "knock": out_dir(tp, x.position) * 8.0, "up": 4.0})
				C.tag(x, "DERRIBADO", AIRE_C))


func _aire_g_0_3(f):
	var h: Vector3 = f.ctr()
	var fw: Vector3 = f.fwd()
	for i in 4:
		later(i * 0.07 + 0.001, func(): v_remolino(h + fw * (1.2 + i * 1.9), 0.6 + i * 0.4, 8, 0.4))
	v_viento(h + fw * 0.5, fw, 8.0, 22, Color.WHITE, 0.4)
	C.shake(0.15)
	cono(f, 8.0, 0.55, func(x, _v, _d):
		herir(f, x, 14.0, {"stun": 1.2})
		sx_set(x, "vuln", 1.2)
		C.tag(x, "ATURDIDO", AIRE_C))


func _aire_g_1_0(f):
	var x = tgt(f, 13.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var d: float = C.hd(f.position, x.position)
	var dir: Vector3 = C.flat(x.position - f.position).normalized()
	var pull := d > 5.5
	var fa: Vector3 = x.ctr() if pull else f.ctr()
	var fb: Vector3 = f.ctr() if pull else x.ctr()
	v_viento(fa, (fb - fa).normalized(), fa.distance_to(fb), 26, AIRE_C, 0.3)
	v_polvo(x.position, 6)
	if pull:
		var v0: Vector3 = x.position
		fx_t(0.42, func(u, _dt):
			if not C.alive(x):
				return
			var tg: Vector3 = f.position + dir * 1.6
			var e := 1.0 - pow(1.0 - u, 2.5)
			x.position.x = v0.x + (tg.x - v0.x) * e
			x.position.z = v0.z + (tg.z - v0.z) * e
			x.vel = Vector3.ZERO)
		aturdir(x, 0.4)
	else:
		C.empujar(x, dir * 16.0, 2.0)
	herir(f, x, 12.0)
	C.tag(x, "ATRAÍDO" if pull else "EMPUJADO", AIRE_C)


func _aire_g_1_1(f):
	sx_set(f, "windSh", 3.0)
	area({"dur": 3.0, "upd": func(_t, dt):
		if randf() < dt * 9.0:
			v_remolino(f.ctr(), 1.1, 2, 1.8)})


func _aire_g_1_2(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	sx_set(x, "asfix", 3.0)
	cegar(x, 3.0)
	sx_set(x, "noRegen", 3.0)
	C.tag(x, "ASFIXIA", AIRE_C)
	area({"dur": 3.0, "tick": 0.5, "upd": func(_t, dt):
		if C.alive(x) and randf() < dt * 8.0:
			v_remolino(x.position + Vector3(0, 1.65, 0), 0.32, 1, 0.3), "on_tick": func():
		if C.alive(x):
			herir(f, x, 8.0, {"dot": true})})


func _aire_g_1_3(f):
	var x = tgt(f, 10.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var q: Vector3 = C.flat(x.position)
	herir(f, x, 18.0, {"lift": 10.5})
	sx_set(x, "noBlk", 2.4)
	C.tag(x, "EN EL AIRE", AIRE_C)
	v_remolino(q + Vector3(0, 0.2, 0), 0.9, 22, 3.0)
	v_polvo(q, 8, 1.2)
	var d: Vector3 = C.flat(x.position - f.position)
	var L := d.length()
	lanzar_self(f, d.normalized() * (maxf(0.0, L - 1.3) / 0.55), 10.5)
	f.aire_n = 0
	f.salto_v = false
	f.lanz_o = null
	f.rec = 0.2
	f.play("Aire_M_SaltoInicio", 0.05, 1.6, true)
	if f.jug:
		C.evento("¡ATÁCALO MIENTRAS CAEN!", Color("9ff3df"), 0.7)


func _aire_v_E(f):
	f.play("Aire_K_GS_high_spin_attack", 0.05, 1.1, true)
	v_remolino(f.position + Vector3(0, 0.3, 0), 2.0, 16, 1.6)
	area({"dur": 2.2, "upd": func(_t, dt):
		if randf() < dt * 22.0:
			v_remolino(f.position + Vector3(0, 0.2, 0), 1.6 + randf() * 2.6, 2, 2.2)
		for o in foes(f):
			if o.position.distance_to(f.position) <= 4.8:
				var d: Vector3 = C.flat(f.position - o.position)
				var tg := Vector3(-d.z, 0, d.x).normalized()
				o.vel += tg * (dt * 18.0) + d.normalized() * (dt * 6.0), "end": func():
		var c: Vector3 = f.position
		for i in 20:
			var d := Vector3(randf() - 0.5, 0.05, randf() - 0.5).normalized()
			v_viento(c + Vector3(0, 0.3 + randf() * 1.4, 0) + d * 0.6, d, 4.0 + randf() * 2.0, 1)
		v_polvo(c, 12, 1.6)
		for o in foes(f):
			if o.position.distance_to(f.position) <= 5.0:
				danio(f, o, 6.0, {"emp": 14.0, "fuerte": true})})


# =====================================================================
# LUZ
# =====================================================================
func _luz_g_0_1(f):
	var tip := punta(f)
	var fw: Vector3 = f.fwd()
	v_luz(tip, Color.WHITE, 14.0, 0.5)
	v_viento(tip, fw, 5.0, 14, Color("fff0b0"), 0.6)
	if f != C.P and C.P.position.distance_to(f.position) < 9.0 and C.hud:
		C.hud.blancura(0.6)
	cono(f, 8.0, 0.3, func(x, _v, _d):
		cegar(x, 2.5)
		herir(f, x, 8.0)
		C.tag(x, "CEGADO", LUZ_C))


func _luz_g_0_2(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	C.tag(x, "REFLEJOS", LUZ_C)
	var cls: Array = []
	for i in 2:
		var c := C2Modelo.new()
		C.add_child(c)
		c.setup(f.el)
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color(1, 0.95, 0.75, 0.55)
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.emission_enabled = true
		mt.emission = Color("fff0b0")
		mt.emission_energy_multiplier = 1.6
		for mi in c.model.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).material_override = mt
		var a: float = f.yaw + (1.7 if i else -1.7)
		c.global_position = f.position + Vector3(sin(a) * 1.4, 0, cos(a) * 1.4)
		cls.append(c)
	var gs := [0.3, 0.65, 1.0, 1.35, 1.7, 2.05]
	var st := {"gi": 0}
	var golpes := ["Aire_K_slash", "Aire_K_slash_5", "Aire_K_attack_4", "Aire_K_slash_3"]
	fx_t(2.5, func(u, dt):
		var t = u * 2.5
		for c in cls:
			if is_instance_valid(c):
				c.avanzar(dt)
		var gi: int = st["gi"]
		if gi < gs.size() and t >= gs[gi]:
			var c: C2Modelo = cls[gi % 2]
			if C.alive(x) and is_instance_valid(c):
				var a := atan2(c.global_position.x - x.position.x, c.global_position.z - x.position.z) + (1.0 if gi % 2 else -1.0) * (1.1 + randf() * 0.8)
				var np: Vector3 = C.flat(x.position + Vector3(sin(a) * 1.3, 0, cos(a) * 1.3))
				c.global_position = np
				c.rotation.y = atan2(x.position.x - np.x, x.position.z - np.z)
				c.play(golpes[gi % 4], 0.03, 1.7, true)
				herir(f, x, 7.0)
				cegar(x, 0.4)
			st["gi"] = gi + 1, func():
		for c in cls:
			if is_instance_valid(c):
				v_luz(c.global_position + Vector3(0, 1, 0), Color.WHITE, 4.0, 0.3)
				c.queue_free())


func _luz_g_0_3(f):
	var x = tgt(f, 16.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var st := {"p": C.flat(x.position)}
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 3.0
	disc.mesh = cm
	var mt := _mat_add(Color("ffe9a0"), 0.12)
	disc.material_override = mt
	C.add_child(disc)
	var l := OmniLight3D.new()
	l.light_color = Color("ffe9a0")
	l.light_energy = 6.0
	l.omni_range = 6.0
	disc.add_child(l)
	l.position.y = 1.5
	area({"dur": 3.0, "tick": 0.3, "obj": disc, "upd": func(t, _dt):
		if C.alive(x):
			st["p"] = st["p"].lerp(C.flat(x.position), 0.2)
		var rr := 0.8 + minf(1.0, t) * 1.4
		if is_instance_valid(disc):
			disc.global_position = st["p"] + Vector3(0, 1.5, 0)
			disc.scale = Vector3(rr, 1, rr), "on_tick": func():
		for y in foes(f):
			if C.hd(y.position, st["p"]) < 2.4:
				herir(f, y, 8.0, {"dot": true})
				quemar(y, 1.0, 4.0)})


func _luz_g_1_0(f):
	curar(f, 300.0 * 0.14)
	v_luz(f.ctr(), Color("7dff9e"), 6.0, 0.6)


func _luz_g_1_1(f):
	f.inv = maxf(f.inv, 1.6)
	sx_set(f, "glow", 1.6)
	v_luz(f.ctr(), Color.WHITE, 10.0, 1.6)


func _luz_g_1_2(f):
	sx_set(f, "mirage", 3.0)
	v_luz(f.ctr(), LUZ_C, 5.0, 0.4)


func _luz_g_1_3(f):
	sx_set(f, "noAtk", 3.0)
	lento(f, 3.0, 0.6)
	var cn := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.05
	cm.bottom_radius = 1.1
	cm.height = 3.6
	cn.mesh = cm
	var mt := _mat_add(Color("ffd88a"), 0.0)
	cn.material_override = mt
	C.add_child(cn)
	var l := OmniLight3D.new()
	l.light_color = Color("ffd070")
	l.omni_range = 7.0
	cn.add_child(l)
	var st := {"foc": null}
	area({"dur": 3.0, "tick": 0.2, "obj": cn, "upd": func(_t, _dt):
		if not C.alive(f):
			return
		st["foc"] = tgt(f, 18.0)
		var foc = st["foc"]
		if foc != null:
			if not f.jug:
				face(f, foc.position)
			cn.global_position = foc.position + Vector3(0, 1.8, 0)
			mt.albedo_color.a = 0.16
			l.light_energy = 5.0
		else:
			mt.albedo_color.a = 0.0
			l.light_energy = 0.0, "on_tick": func():
		var foc = st["foc"]
		if foc != null and C.alive(foc):
			herir(f, foc, 7.0, {"dot": true})
			quemar(foc, 1.0, 3.0)})


func _luz_v_F(f):
	var p: Vector3 = C.flat(f.position)
	var toc := {}
	for i in 6:
		var a := i / 6.0 * TAU
		var q := p + Vector3(cos(a) * 4.3, 0, sin(a) * 4.3)
		var mi := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.12
		cm.bottom_radius = 0.12
		cm.height = 9.0
		mi.mesh = cm
		var mt := _mat_add(Color("ffe04a"), 0.5)
		mi.material_override = mt
		C.add_child(mi)
		mi.global_position = q + Vector3(0, 4.5, 0)
		fx_t(3.5, func(u, _dt):
			if is_instance_valid(mi):
				mt.albedo_color.a = 0.5 * minf(1.0, minf(u * 8.0, (1.0 - u) * 6.0)), func():
			if is_instance_valid(mi):
				mi.queue_free())
	var l := OmniLight3D.new()
	l.light_color = Color("ffe04a")
	l.light_energy = 4.0
	l.omni_range = 7.0
	C.add_child(l)
	l.global_position = p + Vector3(0, 1.5, 0)
	fx_t(3.5, func(_u, dt):
		if f.position.distance_to(p) < 4.4:
			f.hp = minf(f.hp_max, f.hp + dt * 12.0 * 0.45)
		for o in foes(f):
			if o.position.distance_to(p) <= 4.3:
				var t: float = toc.get(o, 0.0) + dt
				toc[o] = t
				if t > 0.5:
					toc[o] = 0.0
					danio(f, o, 3.0, {"ignora": true})
					o.vel *= 0.5, func():
		if is_instance_valid(l):
			l.queue_free())


# =====================================================================
# OSCURIDAD
# =====================================================================
func _oscuridad_g_0_1(f):
	var x = tgt(f, 13.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	x.atk = null
	aturdir(x, 0.7)
	var st := {"p0": null}
	fx_t(1.0, func(u, _dt):
		if not C.alive(f) or not C.alive(x):
			return
		var h := mano(f)
		var gp: Vector3
		if u < 0.3:
			gp = h.lerp(x.ctr(), u / 0.3)
		elif u < 0.42:
			gp = x.ctr()
		else:
			if st["p0"] == null:
				st["p0"] = x.position
			var dir: Vector3 = C.flat(x.position - f.position).normalized()
			var tg: Vector3 = f.position + dir * 1.5
			var k = (u - 0.42) / 0.58
			var np: Vector3 = st["p0"].lerp(tg, 1.0 - (1.0 - k) * (1.0 - k))
			x.position = Vector3(np.x, st["p0"].y, np.z)
			gp = x.ctr()
		v_cadena(h, gp, 0.05)
		if randf() < 0.4:
			v_humo(gp, Color(0.07, 0.02, 0.12), 1, 0.4), func():
		if C.alive(x):
			herir(f, x, 15.0)
			envenenar(x, 2.0)
			C.tag(x, "ATRAPADO", Color("c58cff")))


func _oscuridad_g_0_2(f):
	var x = tgt(f, 10.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	sx_set(x, "tether", 4.0)
	x.tether_src = f
	sx_set(x, "slow", 4.0)
	x.sx["slowK"] = 0.7
	herir(f, x, 18.0)
	C.tag(x, "ENCADENADO", Color("c58cff"))


func _oscuridad_g_0_3(f):
	var x = tgt(f, 13.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	raiz(x, 1.8)
	herir(f, x, 12.0)
	C.tag(x, "SOMBRA ANCLADA", Color("c58cff"))
	var xp: Vector3 = x.position
	v_humo(xp + Vector3(0, 0.1, 0), Color(0.05, 0.01, 0.08), 6, 1.2)
	for i in 4:
		var a := i / 4.0 * TAU + 0.4
		var b = ["LeftHand", "RightHand", "LeftFoot", "RightFoot"][i]
		var base := xp + Vector3(cos(a) * 1.7, 0.02, sin(a) * 1.7)
		fx_t(1.8, func(u, _dt):
			if C.alive(x) and randf() < 0.5:
				v_cadena(base, base.lerp(hueso(x, b), minf(1.0, u * 5.0)), 0.04))


func _oscuridad_g_1_0(f):
	sx_set(f, "velo", 3.0)
	sx_set(f, "haste", 3.0)
	v_humo(f.ctr(), Color(0.12, 0.06, 0.19), 10, 1.0)


func _oscuridad_g_1_1(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	lento(x, 3.0, 0.5)
	sx_set(x, "noJump", 3.0)
	sx_set(x, "noDash", 3.0)
	herir(f, x, 10.0)
	C.tag(x, "PESADO", Color("c58cff"))
	for i in 4:
		var b := "LeftFoot" if i % 2 == 0 else "RightFoot"
		var a := i * 1.7
		var off := 0.25 if i > 1 else 0.0
		fx_t(3.0, func(u, _dt):
			if C.alive(x) and randf() < 0.35:
				var ft := hueso(x, b)
				v_cadena(Vector3(ft.x + cos(a) * (0.12 + off), 0.0, ft.z + sin(a) * (0.12 + off)), ft, 0.05))
	v_humo(x.position, Color(0.05, 0.01, 0.08), 6, 1.0)


func _oscuridad_g_1_2(f):
	var x = tgt(f, 9.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	sx_set(x, "fear", 1.5)
	sx_set(x, "noAtk", 1.5)
	x.fear_from = f.position
	C.tag(x, "MIEDO", Color("c58cff"))
	v_humo(x.ctr(), Color(0.07, 0.02, 0.12), 8, 1.0)
	if x.jug and C.hud:
		C.hud.oscuro(1.5)


func _oscuridad_v_F(f):
	var o = objetivo(f, 10.0, -1.0)
	var q: Vector3 = C.flat(o.position if o != null else f.position + f.fwd() * 4.0)
	v_humo(q + Vector3(0, 0.1, 0), Color(0.05, 0.01, 0.08), 10, 1.6)
	for i in 6:
		var a := i / 6.0 * TAU + randf() * 0.4
		var b := q + Vector3(cos(a) * 1.4, -0.05, sin(a) * 1.4)
		var hh := 0.7 + randf() * 0.9
		v_tentaculo(b, (o.position + Vector3(0, hh, 0)) if o != null else q + Vector3(0, 2.2 * hh, 0), 2.1)
	if o != null:
		danio(f, o, 10.0, {"aturde": 1.8, "ignora": true})


# =====================================================================
# MODO ELEMENTAL (C)
# =====================================================================
const CDUR := 10.0


func activar_c(f) -> bool:
	if C.cuenta > 0.0 or f.dead or f.cds["C"] > 0.0 or f.atk != null or C.ocupado(f):
		return false
	var el: String = f.el
	f.cds["C"] = C.CCD
	f.c_hits = 0
	if el == "aire":
		f.charge = CDUR
		if f.jug:
			C.evento("ARMA CARGADA: " + C.NOM[el], C2Modelo.COL[el])
		v_remolino(f.position, 1.4, 14, 1.6)
		return true
	f.st = "cast"
	f.st_t = 1.3
	f.guard = false
	f.vel = Vector3.ZERO
	f.atk = null
	if el in ["fuego", "rayo", "luz"]:
		f.play("TR_c_filo0", 0.15, 1.0, true)
		later(0.35, func():
			if C.alive(f) and f.st == "cast":
				f.play("TR_c_filo1", 0.7, 1.0, true))
		v_luz(mano(f), C2Modelo.COL[el], 6.0, 1.3)
	elif el == "tierra":
		f.play("TR_e_esfuerzo", 0.15, 1.0, true)
		later(0.75, func():
			if C.alive(f) and f.st == "cast":
				f.play("TR_planta", 0.1, 1.0, true)
			v_polvo(f.position, 12, 2.0)
			C.shake(0.35))
	elif el == "oscuridad":
		f.play("TR_p_cruce", 0.15, 1.0, true)
		later(0.65, func():
			if C.alive(f) and f.st == "cast":
				f.play("TR_p_abre2", 0.08, 1.0, true)
				v_luz(f.ctr(), Color("7a2aff"), 10.0, 0.5)
				C.shake(0.2))
		v_humo(f.position + Vector3(0, 0.6, 0), Color(0.07, 0.02, 0.12), 10, 1.0)
	later(1.3, func():
		if not C.alive(f):
			return
		if f.st == "cast":
			f.st = "idle"
			f.st_t = 0.0
		iniciar_c(f))
	if f.jug:
		C.evento("MODO ELEMENTAL: " + C.NOM[el], C2Modelo.COL[el], 1.2)
	return true


func iniciar_c(f) -> void:
	var el: String = f.el
	f.modo_c = el
	f.charge = CDUR
	sx_set(f, "c" + el, CDUR)
	if el == "rayo":
		sx_set(f, "armaduraR", CDUR)
	elif el == "fuego":
		var vf := VfxFuego.get_for(C)
		if vf:
			var fl: CPUParticles3D = vf._flames(60, 0.5, 0.14, 0.4)
			fl.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
			fl.emission_box_extents = Vector3(0.03, 0.03, 0.42)
			fl.local_coords = false
			f.m.hold.add_child(fl)
			fl.position = Vector3(0, 0, 0.5)
			fl.emitting = true
			f.set_meta("fuego_fx", fl)
	elif el == "tierra":
		f.armadura = C.t_now + CDUR
		sx_set(f, "steady", CDUR)
		f.m.scale = Vector3.ONE * 1.1
		_tinte(f, Color(0.45, 0.38, 0.3))
	elif el == "luz":
		f.luz_n = 3
		f.luz_t = 0.0
		_tinte(f, Color(1.0, 0.95, 0.78), Color("ffd77a"))
	elif el == "oscuridad":
		_tinte(f, Color(0.08, 0.04, 0.12), Color("3a0a6a"))


func _tinte(f, c: Color, em := Color.BLACK) -> void:
	for mi in f.m.model.find_children("*", "MeshInstance3D", true, false):
		var g := mi as MeshInstance3D
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.6
		if em != Color.BLACK:
			m.emission_enabled = true
			m.emission = em
			m.emission_energy_multiplier = 0.5
		g.material_override = m


func fin_c(f) -> void:
	var el: String = f.modo_c
	f.modo_c = ""
	f.charge = 0.0
	if el == "tierra":
		f.armadura = 0.0
		f.m.scale = Vector3.ONE
		v_polvo(f.position, 6)
	if el == "fuego" and f.has_meta("fuego_fx"):
		var fl = f.get_meta("fuego_fx")
		f.remove_meta("fuego_fx")
		if is_instance_valid(fl):
			fl.emitting = false
			fl.get_tree().create_timer(1.2).timeout.connect(fl.queue_free)
	if el in ["tierra", "luz", "oscuridad"]:
		var col: Color = Color(0.706, 0.706, 0.729).lerp(C2Modelo.COL[f.el], 0.4)
		_tinte(f, col)
	if el == "oscuridad":
		v_humo(f.ctr(), Color(0.07, 0.02, 0.12), 8, 1.0)


func tick_c(f, dt: float) -> void:
	var el: String = f.modo_c
	if el == "":
		return
	if f.dead or not sx_on(f, "c" + el):
		fin_c(f)
		return
	if el == "rayo":
		if randf() < dt * 3.0:
			v_electro(f, 0.4)
		if randf() < dt * 10.0:
			var a: Vector3 = f.m.hold.global_transform * Vector3(0, 0, 0.15 + randf() * 0.8)
			v_bolt(a, a + Vector3(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2), randf_range(-0.2, 0.2)), RAYO_C, 0.02)
	elif el == "tierra":
		f.paral = 0.0
	elif el == "luz":
		f.hp = minf(f.hp_max, f.hp + 1.8 * dt)
		f.luz_t += dt
		if f.luz_n < 3 and f.luz_t > 1.2:
			f.luz_t = 0.0
			f.luz_n += 1
	elif el == "oscuridad" and randf() < dt * 5.0:
		v_humo(f.ctr(), Color(0.07, 0.02, 0.12), 1, 0.5)


## ataques a distancia del modo elemental
func ataque_dist_c(f) -> bool:
	var el: String = f.modo_c
	if el == "":
		return false
	var x = tgt(f, 22.0) if f.jug else C.objetivo_de(f)
	if not C.alive(x):
		return false
	var d: float = C.hd(x.position, f.position)
	if d < 4.5 or d > 22.0:
		return false
	if el == "tierra":
		if C.t_now < f.roca_t:
			return false
		f.roca_t = C.t_now + 0.8
		face(f, x.position)
		f.rk = v_roca(0.5)
		f.rk.global_position = f.ctr() + f.fwd() * 0.7
		sx_set(f, "rock", 1.0)
		roca_lanzar(f)
		return true
	if el == "luz":
		if f.luz_n <= 0 or C.t_now < f.luz_lt:
			return false
		f.luz_n -= 1
		f.luz_lt = C.t_now + 0.35
		face(f, x.position)
		f.play("Aire_M_Cast2", 0.06, 1.8, true)
		var g: Node3D = load("res://assets/models/c2/sw_luz.glb").instantiate()
		C.add_child(g)
		g.scale = Vector3.ONE * 0.62
		for mi in g.find_children("*", "MeshInstance3D", true, false):
			var mt := StandardMaterial3D.new()
			mt.albedo_color = Color("fff6d8")
			mt.emission_enabled = true
			mt.emission = Color("ffd77a")
			mt.emission_energy_multiplier = 1.6
			(mi as MeshInstance3D).material_override = mt
		g.global_position = mano(f)
		var st := {"hit": false}
		fx_t(1.0, func(_u, dt):
			if st["hit"] or not is_instance_valid(g):
				return
			var to: Vector3 = x.ctr()
			var v: Vector3 = to - g.global_position
			if v.length() < 0.7:
				st["hit"] = true
				g.visible = false
				herir(f, x, 14.0)
				v_luz(to, Color("fff2c0"), 5.0, 0.15)
				return
			v = v.normalized()
			g.global_position += v * 24.0 * dt
			g.look_at(g.global_position + v, Vector3.UP if absf(v.y) < 0.95 else Vector3.RIGHT), func():
			if is_instance_valid(g):
				g.queue_free())
		return true
	if el == "oscuridad":
		if C.t_now < f.sombra_t:
			return false
		f.sombra_t = C.t_now + 3.0
		face(f, x.position)
		f.play("Aire_M_Cast2", 0.06, 1.5, true)
		_sombra_caza(f, x)
		return true
	return false


func _sombra_caza(f, x) -> void:
	var m := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.75
	cm.bottom_radius = 0.75
	cm.height = 0.02
	m.mesh = cm
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.02, 0.0, 0.04, 0.95)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.material_override = mt
	C.add_child(m)
	var st := {"p": C.flat(f.position + f.fwd()) + Vector3(0, 0.03, 0), "fin": false}
	fx_t(3.6, func(_u, dt):
		if st["fin"] or not C.alive(x):
			st["fin"] = true
			return
		var v: Vector3 = C.flat(x.position) + Vector3(0, 0.03, 0) - st["p"]
		var d := v.length()
		st["p"] += v.normalized() * minf(d, 6.2 * dt)
		m.global_position = st["p"]
		if randf() < 0.3:
			v_humo(st["p"] + Vector3(0, 0.15, 0), Color(0.07, 0.02, 0.12), 1, 0.4)
		if d < 0.8:
			st["fin"] = true
			sx_set(x, "hold", 1.8)
			aturdir(x, 0.8)
			herir(f, x, 14.0)
			envenenar(x, 3.0)
			C.shake(0.45)
			v_luz(st["p"] + Vector3(0, 1, 0), Color("7a2aff"), 10.0, 0.6)
			for i in 5:
				var a := i / 5.0 * TAU
				v_tentaculo(st["p"] + Vector3(cos(a) * 0.9, -0.1, sin(a) * 0.9), x.position + Vector3(0, 0.3 + i * 0.3, 0), 1.9)
			if x.jug:
				C.evento("¡TE ATRAPARON LAS SOMBRAS!", Color("b07aff"), 1.2), func():
		if is_instance_valid(m):
			m.queue_free())


# =====================================================================
# DASH MANTENIDO (Shift sostenido)
# =====================================================================
const MANT := {"fuego": [12.5, 0.17], "rayo": [13.0, 0.17], "oscuridad": [9.0, 0.16], "aire": [10.5, 0.15], "tierra": [7.5, 0.16], "luz": [9.5, 0.2]}


func iniciar_manten(f) -> void:
	if f.manten != null or f.est < 0.12 or f.atk != null or C.ocupado(f):
		return
	if not f.on_ground and not f.el in ["oscuridad", "aire", "fuego"]:
		return
	f.manten = {"t": 0.0, "paso": 0.0, "toc": {}, "luces": []}
	f.guard = false
	if f.el == "fuego":
		f.on_ground = false
		f.vy = 8.0
		v_polvo(f.position, 8)
		v_burn(f, 0.6)
		C.shake(0.15)
	elif f.el == "oscuridad":
		f.m.visible = false
		v_humo(f.ctr(), Color(0.07, 0.02, 0.12), 10, 1.0)
	elif f.el == "luz":
		# patines de luz: dos cuchillas bajo las botas que imprimen un riel de cristal
		var pat := []
		for i in 2:
			var b := luzSolida(gRombo(0.55, 0.075, 0.02, 0.55), 1.0)
			brilloLuz(b, 0.9, 1.8)
			pat.append(b)
			formarLuz(b, 0.08)
		f.manten["pat"] = pat
		f.manten["riel"] = 0.0
		f.manten["pasos"] = 0
		f.manten["peldano"] = 0.0
		if f.m.has("Patin_Luz"):
			f.play("Patin_Luz", 0.1, 1.0, true)
		Sfx.play("chime", -6.0)
	elif f.el == "tierra":
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.1, 0.3, 1.7)
		mi.mesh = bm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color("6e5d4a")
		m.roughness = 1.0
		mi.material_override = m
		C.add_child(mi)
		f.manten["losa"] = mi
		v_polvo(f.position, 8)
		C.shake(0.15)


func tick_manten(f, dt: float) -> void:
	var m = f.manten
	if m == null:
		return
	m["t"] += dt
	if f.dead or f.st in ["hit", "stun", "aire"] or f.atk != null:
		soltar_manten(f, false)
		return
	f.est -= MANT[f.el][1] * dt
	if f.est <= 0.0:
		f.est = 0.0
		soltar_manten(f, true)
		return
	var dir: Vector3 = C.flat(f.mov).normalized() if f.mov != null and C.flat(f.mov).length_squared() > 0.01 else f.fwd()
	if f.el == "fuego":
		var alto := 2.1 + sin(m["t"] * 3.0) * 0.08
		f.on_ground = false
		f.vy = (alto - f.position.y) * 5.0 + 18.0 * dt
		f.aire = 0.0
		if randf() < dt * 6.0:
			v_burn(f, 0.4)
	elif f.el == "rayo":
		if randf() < dt * 4.0:
			v_electro(f, 0.4)
	elif f.el == "oscuridad":
		f.m.visible = false
		f.inv = maxf(f.inv, 0.08)
		if randf() < dt * 10.0:
			v_humo(f.position + Vector3(0, 0.3 + randf() * 1.2, 0), Color(0.07, 0.02, 0.12), 1, 0.6)
	elif f.el == "aire":
		if randf() < dt * 20.0:
			v_viento(f.position + dir * 0.9 + Vector3(0, 0.2 + randf() * 1.6, 0), -dir, 2.6, 1)
	elif f.el == "tierra":
		var L: MeshInstance3D = m["losa"]
		if is_instance_valid(L):
			L.global_position = Vector3(f.position.x, 0.02 + sin(m["t"] * 18.0) * 0.015, f.position.z)
			L.rotation = Vector3(-0.06, f.yaw, sin(m["t"] * 7.0) * 0.04)
		if randf() < dt * 10.0:
			v_polvo(f.position - dir * 0.8, 1, 0.7)
		for x in foes(f):
			if m["toc"].has(x) or not C.alive(x):
				continue
			if x.position.distance_to(f.position + dir * 0.7) < 1.1:
				m["toc"][x] = true
				herir(f, x, 18.0, {"knock": dir * 11.0, "up": 2.5})
				C.shake(0.2)
	elif f.el == "luz":
		_patines_tick(f, m, dir, dt)


## patines de luz: las cuchillas siguen las botas, el riel se imprime delante de los pies,
## y en el aire se moldean en peldanos para dar zancadas en el vacio (dos como maximo)
func _patines_tick(f, m: Dictionary, dir: Vector3, dt: float) -> void:
	if m["t"] > 1.6:
		soltar_manten(f, true)
		return
	f.yaw = lerp_angle(f.yaw, atan2(dir.x, dir.z), minf(1.0, dt * 9.0))
	if f.on_ground and f.m.cur != "Patin_Luz" and f.m.has("Patin_Luz"):
		f.play("Patin_Luz", 0.1, 1.0, true)
	m["riel"] += dt
	m["peldano"] -= dt
	var pat: Array = m["pat"]
	for i in pat.size():
		var b: MeshInstance3D = pat[i]
		if not is_instance_valid(b):
			continue
		var fp := hueso(f, "LeftFoot" if i == 0 else "RightFoot")
		var q := Vector3(fp.x, maxf(fp.y - 0.085, f.position.y + 0.015), fp.z) + dir * 0.05
		b.global_position = q
		b.look_at(q + dir, Vector3.UP, true)
		if m["riel"] > 0.03 and f.on_ground and q.y - f.position.y < 0.2:
			var r := luzSolida(gCaja(Vector3(0.045, 0.008, 0.16)), 0.95)
			var rp := q + dir * 0.32
			r.global_position = Vector3(rp.x, f.position.y + 0.006, rp.z)
			r.look_at(r.global_position + dir, Vector3.UP)
			fx_t(0.55, func(u, _dt):
				op(r, 0.8 * (1.0 - u)), func(): quitar(r))
	if m["riel"] > 0.03:
		m["riel"] = 0.0
	# zancada en el vacio: el patin se moldea en un peldano inclinado y lo impulsa hacia arriba
	if not f.on_ground and m["pasos"] < 2 and m["peldano"] <= 0.0 and f.vy < 2.0:
		m["pasos"] += 1
		m["peldano"] = 0.3
		f.vy = 6.5
		f.vel = dir * 7.0
		f.play("Aire_M_Aereo1" if m["pasos"] == 1 else "Aire_M_Aereo2", 0.05, 1.3, true)
		var fp := hueso(f, "LeftFoot" if m["pasos"] == 1 else "RightFoot")
		var st := luzSolida(gHex(0.2, 0.03), 0.9)
		st.global_position = fp + Vector3(0, -0.1, 0)
		st.look_at(st.global_position + dir, Vector3.UP)
		st.rotate_object_local(Vector3(1, 0, 0), -0.35)
		brilloLuz(st, 0.8, 2.0)
		formarLuz(st, 0.05)
		spr(fp, 0xfff4d0, 0.5, {"T": 0.2, "s1": 0.9})
		Sfx.play("chime", -8.0)
		later(0.3, func(): astillarLuz(st, 8, 0.05))


func soltar_manten(f, suelta: bool) -> void:
	var m = f.manten
	if m == null:
		return
	f.manten = null
	var dir: Vector3 = C.flat(f.mov).normalized() if f.mov != null and C.flat(f.mov).length_squared() > 0.01 else f.fwd()
	if f.el == "fuego":
		f.vy = minf(f.vy, 1.0)
		f.vel = dir * (6.0 if suelta else 2.0)
	elif f.el == "oscuridad":
		f.m.visible = true
		v_humo(f.ctr(), Color(0.07, 0.02, 0.12), 12, 1.0)
	elif f.el == "rayo" and suelta:
		v_electro(f, 0.5)
	elif f.el == "aire" and suelta and f.on_ground:
		f.vy = 13.0
		f.on_ground = false
		f.vel = dir * 4.0
		f.salto_v = false
		f.aire_n = 0
		f.rec = 0.2
		f.play("Aire_M_SaltoInicio", 0.05, 1.6, true)
		v_remolino(f.position + Vector3(0, 0.2, 0), 0.9, 16, 1.2)
	elif f.el == "tierra":
		if suelta:
			f.vy = 11.0
			f.on_ground = false
			f.vel = dir * 5.0
			f.losa_caida = true
			f.rec = 0.2
			f.play("Aire_M_SaltoInicio", 0.05, 1.4, true)
			v_polvo(f.position, 8)
		var L = m.get("losa")
		if L != null and is_instance_valid(L):
			L.queue_free()
	elif f.el == "luz":
		# las hojas se clavan en el piso como anclas y se astillan con un chasquido
		for bl in m.get("pat", []):
			if not is_instance_valid(bl):
				continue
			var p: Vector3 = bl.global_position
			fx_t(0.08, func(u, _dt):
				if is_instance_valid(bl):
					bl.global_position = p + Vector3(0, -0.06 * u, 0)
					bl.rotation.x = lerpf(bl.rotation.x, 0.7, u), func():
				spr(Vector3(p.x, p.y + 0.03, p.z), 0xfff4d0, 0.4, {"T": 0.18, "s1": 0.8})
				astillarLuz(bl, 9, 0.04))
		if suelta:
			f.vel = f.vel * 0.3
			Sfx.play("chime", -4.0)