class_name Powers
extends Node3D
## Poderes elementales de las oleadas (OLE_DEF de la web): 56 poderes con
## 3 niveles; el nivel 3 es la "evolucion".

const MAX := 3
const DEF := [
	{"id": "f_esf", "el": "fuego", "r": 0, "n": "Esferas igneas", "d": ["2 esferas de fuego giran a tu alrededor y queman al tocar", "3 esferas de fuego giran a tu alrededor y queman al tocar", "4 esferas de fuego giran a tu alrededor y queman al tocar"], "ev": "5 esferas mas grandes"},
	{"id": "f_ras", "el": "fuego", "r": 0, "n": "Rastro de llamas", "d": ["Al correr dejas llamas que queman 7 por segundo", "Al correr dejas llamas que queman 10 por segundo", "Al correr dejas llamas que queman 13 por segundo"], "ev": "Las llamas duran el doble"},
	{"id": "f_est", "el": "fuego", "r": 1, "n": "Estallido", "d": ["Al matar, el enemigo explota: 32 de dano en 3,5 m", "Al matar, el enemigo explota: 44 de dano en 3,5 m", "Al matar, el enemigo explota: 56 de dano en 3,5 m"], "ev": "La explosion deja fuego"},
	{"id": "f_bra", "el": "fuego", "r": 0, "n": "Brasas", "d": ["Quien te golpea se quema 3 s", "Quien te golpea se quema 4 s", "Quien te golpea se quema 5 s"], "ev": "Tambien pierde 10% de defensa"},
	{"id": "f_alo", "el": "fuego", "r": 1, "n": "Aliento igneo", "d": ["Cada 9 s lanzas un chorro de fuego al frente", "Cada 7 s lanzas un chorro de fuego al frente", "Cada 5 s lanzas un chorro de fuego al frente"], "ev": "Chorro mas ancho"},
	{"id": "f_cal", "el": "fuego", "r": 0, "n": "Calor", "d": ["Los enemigos a menos de 3 m pierden 4 de vida por segundo", "Los enemigos a menos de 3 m pierden 6 de vida por segundo", "Los enemigos a menos de 3 m pierden 8 de vida por segundo"], "ev": "Radio de 4,5 m"},
	{"id": "f_chi", "el": "fuego", "r": 1, "n": "Chispas", "d": ["Cada 4 golpes sueltas chispas que hacen 20 alrededor", "Cada 4 golpes sueltas chispas que hacen 28 alrededor", "Cada 4 golpes sueltas chispas que hacen 36 alrededor"], "ev": "Cada 3 golpes"},
	{"id": "f_fen", "el": "fuego", "r": 2, "n": "Fenix", "d": ["Bajo 25% de vida estallas en llamas y recuperas 25% de vida (cada 60 s)", "Bajo 25% de vida estallas en llamas y recuperas 35% de vida (cada 60 s)", "Bajo 25% de vida estallas en llamas y recuperas 45% de vida (cada 60 s)"], "ev": "Recarga de 40 s"},
	{"id": "r_des", "el": "rayo", "r": 0, "n": "Descarga", "d": ["Cada 2 s un rayo golpea al enemigo mas cercano a 7 m", "Cada 1.6 s un rayo golpea al enemigo mas cercano a 7 m", "Cada 1.2 s un rayo golpea al enemigo mas cercano a 7 m"], "ev": "Golpea a 2 enemigos"},
	{"id": "r_cad", "el": "rayo", "r": 1, "n": "Cadena", "d": ["Tus golpes saltan a 1 enemigo mas", "Tus golpes saltan a 2 enemigos mas", "Tus golpes saltan a 3 enemigos mas"], "ev": "El salto aturde"},
	{"id": "r_est", "el": "rayo", "r": 1, "n": "Estatica", "d": ["El bloqueo perfecto suelta una onda que aturde 0.7 s en 4 m", "El bloqueo perfecto suelta una onda que aturde 1.0 s en 4 m", "El bloqueo perfecto suelta una onda que aturde 1.3 s en 4 m"], "ev": "Tambien hace 40 de dano"},
	{"id": "r_sob", "el": "rayo", "r": 0, "n": "Sobrecarga", "d": ["Al matar, un rayo salta a 2 enemigos cercanos", "Al matar, un rayo salta a 3 enemigos cercanos", "Al matar, un rayo salta a 4 enemigos cercanos"], "ev": "Dano doble"},
	{"id": "r_pul", "el": "rayo", "r": 0, "n": "Pulso", "d": ["Cada 8 s una onda electrica de 4 m hace 18 y ralentiza", "Cada 6 s una onda electrica de 4 m hace 26 y ralentiza", "Cada 5 s una onda electrica de 4 m hace 34 y ralentiza"], "ev": "Radio de 6 m"},
	{"id": "r_ima", "el": "rayo", "r": 0, "n": "Marca electrica", "d": ["Tus golpes marcan 2 s: el marcado recibe 30% mas dano", "Tus golpes marcan 3 s: el marcado recibe 30% mas dano", "Tus golpes marcan 4 s: el marcado recibe 30% mas dano"], "ev": "Marca 4 s"},
	{"id": "r_tor", "el": "rayo", "r": 2, "n": "Tormenta propia", "d": ["Cada 10 s caen 3 rayos sobre enemigos a 12 m", "Cada 8 s caen 4 rayos sobre enemigos a 12 m", "Cada 6 s caen 5 rayos sobre enemigos a 12 m"], "ev": "Los rayos aturden"},
	{"id": "r_con", "el": "rayo", "r": 0, "n": "Conductor", "d": ["Quien te golpea recibe una descarga de 14", "Quien te golpea recibe una descarga de 20", "Quien te golpea recibe una descarga de 26"], "ev": "La descarga aturde"},
	{"id": "t_roc", "el": "tierra", "r": 0, "n": "Rocas en orbita", "d": ["2 rocas giran a tu alrededor, golpean y empujan", "3 rocas giran a tu alrededor, golpean y empujan", "4 rocas giran a tu alrededor, golpean y empujan"], "ev": "Rocas mas grandes que aturden"},
	{"id": "t_pie", "el": "tierra", "r": 0, "n": "Piel de piedra", "d": ["Recibes 6% menos dano", "Recibes 10% menos dano", "Recibes 14% menos dano"], "ev": "Ademas 20% menos dano de flechas"},
	{"id": "t_tem", "el": "tierra", "r": 1, "n": "Temblor", "d": ["Cada 4 golpes el suelo tiembla: aturde 0.5 s en 3 m", "Cada 4 golpes el suelo tiembla: aturde 0.7 s en 3 m", "Cada 4 golpes el suelo tiembla: aturde 0.9 s en 3 m"], "ev": "Cada 3 golpes"},
	{"id": "t_esp", "el": "tierra", "r": 0, "n": "Espinas", "d": ["Devuelves 18% del dano que recibes", "Devuelves 26% del dano que recibes", "Devuelves 34% del dano que recibes"], "ev": "Devuelves 40%"},
	{"id": "t_fra", "el": "tierra", "r": 0, "n": "Fragmentos", "d": ["Al matar, salen fragmentos que hacen 22 en 3 m", "Al matar, salen fragmentos que hacen 30 en 3 m", "Al matar, salen fragmentos que hacen 38 en 3 m"], "ev": "Los fragmentos empujan"},
	{"id": "t_mur", "el": "tierra", "r": 1, "n": "Coraza de roca", "d": ["Bajo 50% de vida ganas un escudo de 15% de tu vida (cada 20 s)", "Bajo 50% de vida ganas un escudo de 20% de tu vida (cada 20 s)", "Bajo 50% de vida ganas un escudo de 25% de tu vida (cada 20 s)"], "ev": "Cada 12 s"},
	{"id": "t_pes", "el": "tierra", "r": 0, "n": "Peso", "d": ["Tus golpes empujan mas y frenan al enemigo 0.3 s", "Tus golpes empujan mas y frenan al enemigo 0.4 s", "Tus golpes empujan mas y frenan al enemigo 0.5 s"], "ev": "Frenan 0,6 s"},
	{"id": "t_alu", "el": "tierra", "r": 2, "n": "Alud", "d": ["Cada 10 s caen 4 rocas sobre enemigos cercanos", "Cada 8 s caen 5 rocas sobre enemigos cercanos", "Cada 6 s caen 6 rocas sobre enemigos cercanos"], "ev": "Las rocas aturden"},
	{"id": "a_tor", "el": "aire", "r": 0, "n": "Torbellino", "d": ["Un remolino te sigue, corta 7 por segundo y desvia flechas", "Un remolino te sigue, corta 10 por segundo y desvia flechas", "Un remolino te sigue, corta 13 por segundo y desvia flechas"], "ev": "Remolino mas grande"},
	{"id": "a_cor", "el": "aire", "r": 0, "n": "Cortes de viento", "d": ["Cada 3 golpes sale un corte de viento de 8 m (22)", "Cada 3 golpes sale un corte de viento de 8 m (30)", "Cada 3 golpes sale un corte de viento de 8 m (38)"], "ev": "Cada 2 golpes"},
	{"id": "a_raf", "el": "aire", "r": 1, "n": "Rafaga", "d": ["Cada 9 s empujas a todos los enemigos a 4 m", "Cada 7 s empujas a todos los enemigos a 4 m", "Cada 5 s empujas a todos los enemigos a 4 m"], "ev": "Ademas los derriba"},
	{"id": "a_lig", "el": "aire", "r": 0, "n": "Ligereza", "d": ["El dash recarga 10% mas rapido", "El dash recarga 20% mas rapido", "El dash recarga 30% mas rapido"], "ev": "40% mas rapido"},
	{"id": "a_eva", "el": "aire", "r": 1, "n": "Evasion", "d": ["8% de probabilidad de esquivar un golpe", "12% de probabilidad de esquivar un golpe", "16% de probabilidad de esquivar un golpe"], "ev": "22%"},
	{"id": "a_ojo", "el": "aire", "r": 0, "n": "Ojo del huracan", "d": ["Los enemigos a menos de 2,5 m se mueven 25% mas lento", "Los enemigos a menos de 2,5 m se mueven 35% mas lento", "Los enemigos a menos de 2,5 m se mueven 45% mas lento"], "ev": "50% mas lento"},
	{"id": "a_rem", "el": "aire", "r": 1, "n": "Remolino final", "d": ["Al matar, un remolino atrae y corta a los cercanos (16)", "Al matar, un remolino atrae y corta a los cercanos (22)", "Al matar, un remolino atrae y corta a los cercanos (28)"], "ev": "Dura mas"},
	{"id": "a_cuc", "el": "aire", "r": 2, "n": "Cuchillas de viento", "d": ["2 cuchillas giran rapido a tu alrededor", "3 cuchillas giran rapido a tu alrededor", "4 cuchillas giran rapido a tu alrededor"], "ev": "Cuchillas mas largas"},
	{"id": "l_ref", "el": "luz", "r": 0, "n": "Escudo reflectante", "d": ["Devuelves 25% del dano recibido como luz", "Devuelves 35% del dano recibido como luz", "Devuelves 45% del dano recibido como luz"], "ev": "Ademas ciega 1 s"},
	{"id": "l_ben", "el": "luz", "r": 0, "n": "Bendicion", "d": ["Cada enemigo que matas te cura 2% de vida", "Cada enemigo que matas te cura 3% de vida", "Cada enemigo que matas te cura 4% de vida"], "ev": "Cura 6%"},
	{"id": "l_res", "el": "luz", "r": 1, "n": "Resplandor", "d": ["El bloqueo perfecto ciega 1.5 s a los enemigos en 5 m", "El bloqueo perfecto ciega 2 s a los enemigos en 5 m", "El bloqueo perfecto ciega 2.5 s a los enemigos en 5 m"], "ev": "Ciega en 8 m"},
	{"id": "l_lan", "el": "luz", "r": 1, "n": "Lanzas de luz", "d": ["Cada 6 s una lanza de luz golpea a un enemigo a 12 m", "Cada 5 s una lanza de luz golpea a un enemigo a 12 m", "Cada 4 s una lanza de luz golpea a un enemigo a 12 m"], "ev": "Atraviesa a 3"},
	{"id": "l_con", "el": "luz", "r": 0, "n": "Suelo consagrado", "d": ["Si te quedas quieto 1 s, la luz quema 10 por segundo a 3 m", "Si te quedas quieto 1 s, la luz quema 14 por segundo a 3 m", "Si te quedas quieto 1 s, la luz quema 18 por segundo a 3 m"], "ev": "Radio de 5 m"},
	{"id": "l_jui", "el": "luz", "r": 1, "n": "Juicio", "d": ["+50% de dano a enemigos con menos de 25% de vida", "+70% de dano a enemigos con menos de 25% de vida", "+90% de dano a enemigos con menos de 25% de vida"], "ev": "Bajo 35% de vida"},
	{"id": "l_egi", "el": "luz", "r": 2, "n": "Egida", "d": ["Cada 18 s una barrera bloquea el siguiente golpe", "Cada 14 s una barrera bloquea el siguiente golpe", "Cada 10 s una barrera bloquea el siguiente golpe"], "ev": "Bloquea 2 golpes"},
	{"id": "l_sol", "el": "luz", "r": 0, "n": "Soles menores", "d": ["2 soles giran a tu alrededor y ciegan al tocar", "3 soles giran a tu alrededor y ciegan al tocar", "4 soles giran a tu alrededor y ciegan al tocar"], "ev": "Ademas queman"},
	{"id": "o_som", "el": "oscuridad", "r": 0, "n": "Sombras", "d": ["Cada 4 s una sombra apunala por la espalda a un enemigo cercano", "Cada 3 s una sombra apunala por la espalda a un enemigo cercano", "Cada 2.5 s una sombra apunala por la espalda a un enemigo cercano"], "ev": "Dos sombras"},
	{"id": "o_dre", "el": "oscuridad", "r": 0, "n": "Drenaje", "d": ["Recuperas 4% del dano que haces", "Recuperas 7% del dano que haces", "Recuperas 10% del dano que haces"], "ev": "14%"},
	{"id": "o_mie", "el": "oscuridad", "r": 1, "n": "Terror", "d": ["Al matar, los enemigos a 4 m quedan paralizados 0.7 s", "Al matar, los enemigos a 4 m quedan paralizados 1.0 s", "Al matar, los enemigos a 4 m quedan paralizados 1.3 s"], "ev": "Radio de 6 m"},
	{"id": "o_ven", "el": "oscuridad", "r": 0, "n": "Veneno", "d": ["Tus golpes envenenan: 5 por segundo durante 4 s", "Tus golpes envenenan: 7 por segundo durante 4 s", "Tus golpes envenenan: 9 por segundo durante 4 s"], "ev": "El veneno se acumula"},
	{"id": "o_man", "el": "oscuridad", "r": 1, "n": "Manto", "d": ["Tras un bloqueo perfecto eres intocable 1.0 s", "Tras un bloqueo perfecto eres intocable 1.4 s", "Tras un bloqueo perfecto eres intocable 1.8 s"], "ev": "Y tu siguiente golpe hace +50%"},
	{"id": "o_ham", "el": "oscuridad", "r": 0, "n": "Hambre", "d": ["+3% de dano por cada enemigo a menos de 6 m", "+4% de dano por cada enemigo a menos de 6 m", "+5% de dano por cada enemigo a menos de 6 m"], "ev": "+6% por enemigo"},
	{"id": "o_cos", "el": "oscuridad", "r": 1, "n": "Cosecha", "d": ["Cada muerte reduce 1.0 s la recarga de tus habilidades", "Cada muerte reduce 1.5 s la recarga de tus habilidades", "Cada muerte reduce 2.0 s la recarga de tus habilidades"], "ev": "Reduce 3 s"},
	{"id": "o_vac", "el": "oscuridad", "r": 2, "n": "Vacio", "d": ["Cada 9 s atraes a los enemigos a 6 m hacia ti", "Cada 7 s atraes a los enemigos a 6 m hacia ti", "Cada 5 s atraes a los enemigos a 6 m hacia ti"], "ev": "Ademas hace 40 de dano"},
	{"id": "g_rob", "el": "", "r": 0, "n": "Robo de vida", "d": ["El bloqueo perfecto te cura 4% de vida", "El bloqueo perfecto te cura 6% de vida", "El bloqueo perfecto te cura 8% de vida"], "ev": "Cura 10%"},
	{"id": "g_ext", "el": "", "r": 0, "n": "Golpe extra", "d": ["Cada 4 golpes, uno hace +70%", "Cada 4 golpes, uno hace +100%", "Cada 4 golpes, uno hace +130%"], "ev": "Cada 3 golpes"},
	{"id": "g_caz", "el": "", "r": 1, "n": "Cazador de jefes", "d": ["+25% de dano a jefes y elites", "+35% de dano a jefes y elites", "+45% de dano a jefes y elites"], "ev": "+50%"},
	{"id": "g_fir", "el": "", "r": 0, "n": "Firmeza", "d": ["Quieto o bloqueando recibes 14% menos dano", "Quieto o bloqueando recibes 20% menos dano", "Quieto o bloqueando recibes 26% menos dano"], "ev": "30% menos"},
	{"id": "g_rac", "el": "", "r": 1, "n": "Racha", "d": ["Cada muerte seguida da +5% de dano (hasta 5)", "Cada muerte seguida da +7% de dano (hasta 5)", "Cada muerte seguida da +9% de dano (hasta 5)"], "ev": "Hasta 8"},
	{"id": "g_con", "el": "", "r": 0, "n": "Contragolpe", "d": ["Tras un bloqueo perfecto, el siguiente golpe hace +70%", "Tras un bloqueo perfecto, el siguiente golpe hace +100%", "Tras un bloqueo perfecto, el siguiente golpe hace +130%"], "ev": "+150%"},
	{"id": "g_ima", "el": "", "r": 0, "n": "Codicia", "d": ["Los enemigos sueltan 25% mas orbes", "Los enemigos sueltan 35% mas orbes", "Los enemigos sueltan 45% mas orbes"], "ev": "+60%"},
	{"id": "g_seg", "el": "", "r": 2, "n": "Ultima voluntad", "d": ["Bajo 30% de vida haces 25% mas dano", "Bajo 30% de vida haces 35% mas dano", "Bajo 30% de vida haces 45% mas dano"], "ev": "+50%"},
]

var game
var L := {}  # id -> nivel
var t := {}  # temporizadores por poder
var hits := 0
var streak := 0
var streak_t := 0.0
var still_t := 0.0
var shield := 0.0
var aegis := 0
var cd := {}
var next_bonus := 0.0
var orbs := {}  # id -> Array[MeshInstance3D]
var orb_hit := {}  # instancia de orbe -> {enemigo: tiempo}
var _clock := 0.0


func lv(id: String) -> int:
	return int(L.get(id, 0))


func k(id: String, a: float, b: float, c: float) -> float:
	return [0.0, a, b, c][lv(id)]


func reset() -> void:
	L.clear()
	t.clear()
	cd.clear()
	hits = 0
	streak = 0
	shield = 0.0
	aegis = 0
	next_bonus = 0.0
	for id in orbs:
		for o in orbs[id]:
			if is_instance_valid(o):
				o.queue_free()
	orbs.clear()


func every(id: String, sec: float, dt: float) -> bool:
	t[id] = float(t.get(id, 0.0)) + dt
	if float(t[id]) >= sec:
		t[id] = 0.0
		return true
	return false


func offer(el: String, r: int):
	var C := []
	for D in DEF:
		if (D["el"] == el or D["el"] == "") and int(D["r"]) == r and lv(D["id"]) < MAX:
			C.append(D)
	if C.is_empty():
		return null
	var D: Dictionary = C[randi() % C.size()]
	var nl := lv(D["id"]) + 1
	var d: String = D["d"][nl - 1]
	if nl >= MAX:
		d += ". EVOLUCION: " + str(D["ev"])
	return {"id": "D:" + str(D["id"]), "pid": D["id"], "r": D["r"], "n": str(D["n"]) + ("" if nl == 1 else " " + ["", "I", "II", "III"][nl]), "d": d, "lv": nl}


func learn(pid: String, nl: int) -> void:
	L[pid] = nl
	if nl >= MAX and game:
		Fx.number(game, game.player.global_position + Vector3(0, 2.5, 0), "EVOLUCION", Color8(0xff, 0xc0, 0x4a))


# ------------------------------------------------------------------
# Utilidades
# ------------------------------------------------------------------

func P() -> Player:
	return game.player


func near(p: Vector3, r: float, n := 0) -> Array:
	var out := []
	for e in game.enemies:
		if is_instance_valid(e) and e.alive and Vector2(e.global_position.x - p.x, e.global_position.z - p.z).length() < r + float(e.def["radius"]):
			out.append(e)
	out.sort_custom(func(a, b): return a.global_position.distance_to(p) < b.global_position.distance_to(p))
	return out.slice(0, n) if n > 0 else out


func dmg(e, d: float, c: Color, x := {}) -> void:
	if e == null or not is_instance_valid(e) or not e.alive:
		return
	var o := {"color": c, "ole": true, "src": "ole"}
	o.merge(x, true)
	e.hit(d, o)


func _orbs(id: String, n: int, c: Color, size: float, rad: float, spd: float) -> Array:
	var G: Array = orbs.get(id, [])
	while G.size() < n:
		var mi := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = size
		sm.height = size * 2.0
		mi.mesh = sm
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 3.0
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mi.material_override = m
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		G.append(mi)
	while G.size() > n:
		var o: MeshInstance3D = G.pop_back()
		o.queue_free()
	orbs[id] = G
	var pp := P().global_position
	for i in G.size():
		var a := _clock * spd + float(i) / G.size() * TAU
		(G[i] as Node3D).global_position = Vector3(pp.x + sin(a) * rad, pp.y + 1.1 + sin(_clock * 3.0 + i) * 0.15, pp.z + cos(a) * rad)
	return G


func _orb_hit(G: Array, d: float, c: Color, x := {}, cdt := 0.6) -> void:
	for o in G:
		var hm: Dictionary = orb_hit.get(o, {})
		for e in near((o as Node3D).global_position, 0.7):
			if _clock - float(hm.get(e, -9.0)) < cdt:
				continue
			hm[e] = _clock
			dmg(e, d, c, x)
			Fx.burst(game, (o as Node3D).global_position, c, 5, 3.0, 0.25)
		orb_hit[o] = hm


func _bolt_to(e, c: Color, d: float, x := {}) -> void:
	var p: Vector3 = e.center()
	Fx.bolt(game, p + Vector3(randf_range(-1, 1), 9, randf_range(-1, 1)), p, c, 0.2, 0.25)
	dmg(e, d, c, x)


# ------------------------------------------------------------------
# Cada cuadro
# ------------------------------------------------------------------

func tick(dt: float) -> void:
	_clock += dt
	if game == null or P().dead:
		return
	var p := P()
	var pp := p.global_position
	streak_t -= dt
	if streak_t <= 0.0:
		streak = 0
	var moving := Vector2(p.velocity.x, p.velocity.z).length() > 0.5
	still_t = 0.0 if moving else still_t + dt
	for key in cd.keys():
		cd[key] = float(cd[key]) - dt
	# FUEGO
	if lv("f_esf") > 0:
		var G := _orbs("f_esf", 5 if lv("f_esf") >= 3 else lv("f_esf") + 1, Color8(0xff, 0x7a, 0x3a), 0.3 if lv("f_esf") >= 3 else 0.24, 1.7, 3.2)
		_orb_hit(G, 8 + 4 * lv("f_esf"), Color8(0xff, 0x8a, 0x4a), {"burn": 2.0, "burnDps": 4.0 + 2 * lv("f_esf")})
	if lv("f_ras") > 0 and Vector2(p.velocity.x, p.velocity.z).length() > 5.0 and every("f_ras", 0.18, dt):
		var q := Vector3(pp.x, 0.05, pp.z)
		var life := 4.0 if lv("f_ras") >= 3 else 2.0
		Fx.burst(game, q + Vector3(0, 0.2, 0), Color8(0xff, 0x7a, 0x3a), 6, 1.5, 0.5)
		var lvl := lv("f_ras")
		game.abil.add_area({"dur": life, "tick": 0.5, "on_tick": func(_a):
			Fx.burst(game, q + Vector3(randf_range(-0.4, 0.4), 0.2, randf_range(-0.4, 0.4)), Color8(0xff, 0x7a, 0x3a), 3, 1.5, 0.4)
			for e in near(q, 1.0):
				dmg(e, (4 + 3 * lvl) * 0.5, Color8(0xff, 0x8a, 0x4a), {"dot": true})})
	if lv("f_alo") > 0 and every("f_alo", [0, 9, 7, 5][lv("f_alo")], dt):
		var f := p.fwd_of(p.yaw)
		var w := 1.0 if lv("f_alo") >= 3 else 0.6
		Fx.burst(game, pp + Vector3(0, 1.2, 0) + f, Color8(0xff, 0x7a, 0x3a), 40, 10.0, 0.5, 0.3)
		for e in near(pp, 7.0):
			var v: Vector3 = (e.global_position - pp)
			v.y = 0
			if v.normalized().dot(f) > 1.0 - w:
				dmg(e, 20 + 10 * lv("f_alo"), Color8(0xff, 0x8a, 0x4a), {"burn": 3.0, "burnDps": 6.0})
	if lv("f_cal") > 0 and every("f_cal", 0.5, dt):
		for e in near(pp, 4.5 if lv("f_cal") >= 3 else 3.0):
			dmg(e, (2 + 2 * lv("f_cal")) * 0.5, Color8(0xff, 0x8a, 0x4a), {"dot": true})
	if lv("f_fen") > 0 and p.hp < p.max_hp * 0.25 and float(cd.get("f_fen", 0.0)) <= 0.0:
		cd["f_fen"] = 40.0 if lv("f_fen") >= 3 else 60.0
		p.heal(p.max_hp * (0.15 + 0.1 * lv("f_fen")))
		game.abil.explode_at(pp + Vector3(0, 1, 0), 5.0, 60.0, Color8(0xff, 0x7a, 0x3a), {"extra": {"burn": 3.0, "burnDps": 8.0}})
	# RAYO
	if lv("r_des") > 0 and every("r_des", [0, 2.0, 1.6, 1.2][lv("r_des")], dt):
		for e in near(pp, 7.0, 2 if lv("r_des") >= 3 else 1):
			_bolt_to(e, Color8(0x6f, 0xd3, 0xff), 14 + 6 * lv("r_des"))
	if lv("r_pul") > 0 and every("r_pul", [0, 8, 6, 5][lv("r_pul")], dt):
		var rr := 6.0 if lv("r_pul") >= 3 else 4.0
		var vr := VfxRayo.get_for(game)
		if vr:
			vr.shock(pp, rr)
		else:
			Fx.ring(game, pp, Color8(0x6f, 0xd3, 0xff), 0.5, rr, 0.4)
		for e in near(pp, rr):
			dmg(e, 10 + 8 * lv("r_pul"), Color8(0x6f, 0xd3, 0xff), {"slow": 2.0})
	if lv("r_tor") > 0 and every("r_tor", [0, 10, 8, 6][lv("r_tor")], dt):
		var L2 := near(pp, 12.0)
		L2.shuffle()
		for e in L2.slice(0, 2 + lv("r_tor")):
			_bolt_to(e, Color8(0x6f, 0xd3, 0xff), 30.0, {"stun": 0.6} if lv("r_tor") >= 3 else {})
	# TIERRA
	if lv("t_roc") > 0:
		var G := _orbs("t_roc", lv("t_roc") + 1, Color8(0xd8, 0xa4, 0x60), 0.34 if lv("t_roc") >= 3 else 0.26, 2.0, 2.4)
		_orb_hit(G, 10 + 5 * lv("t_roc"), Color8(0xd8, 0xa4, 0x60), {"stun": 0.5} if lv("t_roc") >= 3 else {}, 0.8)
	if lv("t_mur") > 0 and p.hp < p.max_hp * 0.5 and float(cd.get("t_mur", 0.0)) <= 0.0:
		cd["t_mur"] = 12.0 if lv("t_mur") >= 3 else 20.0
		shield = p.max_hp * (0.1 + 0.05 * lv("t_mur"))
		Fx.sphere(game, pp + Vector3(0, 1, 0), Color8(0xd8, 0xa4, 0x60), 0.5, 1.6, 0.5, 0.5)
	if lv("t_alu") > 0 and every("t_alu", [0, 10, 8, 6][lv("t_alu")], dt):
		for e in near(pp, 12.0).slice(0, 3 + lv("t_alu")):
			Fx.spike(game, e.global_position, 1.2, Color8(0xd8, 0xa4, 0x60))
			dmg(e, 30.0, Color8(0xd8, 0xa4, 0x60), {"stun": 0.6} if lv("t_alu") >= 3 else {"lift": 3.0})
	# AIRE
	if lv("a_tor") > 0:
		var G := _orbs("a_tor", 1, Color(0.62, 0.96, 0.86, 0.5), 0.9 if lv("a_tor") >= 3 else 0.6, 0.0, 0.0)
		(G[0] as Node3D).global_position = pp + Vector3(0, 0.6, 0)
		if every("a_tor", 0.5, dt):
			for e in near(pp, 2.2 if lv("a_tor") >= 3 else 1.6):
				dmg(e, (4 + 3 * lv("a_tor")) * 0.5, Color8(0x9f, 0xf5, 0xdc), {"dot": true})
	if lv("a_raf") > 0 and every("a_raf", [0, 9, 7, 5][lv("a_raf")], dt):
		Fx.ring(game, pp, Color8(0x9f, 0xf5, 0xdc), 0.5, 4.0, 0.4)
		for e in near(pp, 4.0):
			var x := {"knock": game.abil.out_dir(pp, e.global_position) * 12.0}
			if lv("a_raf") >= 3:
				x["lift"] = 3.0
			dmg(e, 10.0, Color8(0x9f, 0xf5, 0xdc), x)
	if lv("a_ojo") > 0:
		for e in near(pp, 2.5):
			e.slow = maxf(e.slow, 0.3)
	if lv("a_cuc") > 0:
		var G := _orbs("a_cuc", lv("a_cuc") + 1, Color8(0x9f, 0xf5, 0xdc), 0.2, 2.6 if lv("a_cuc") >= 3 else 2.2, 6.0)
		_orb_hit(G, 12 + 6 * lv("a_cuc"), Color8(0x9f, 0xf5, 0xdc), {}, 0.4)
	# LUZ
	if lv("l_lan") > 0 and every("l_lan", [0, 6, 5, 4][lv("l_lan")], dt):
		var T := near(pp, 12.0)
		if T.size() > 0:
			var from := pp + Vector3(0, 1.4, 0)
			for e in T.slice(0, 3 if lv("l_lan") >= 3 else 1):
				Fx.bolt(game, from, e.center(), Color8(0xff, 0xe2, 0x7a), 0.18, 0.3)
				dmg(e, 30 + 10 * lv("l_lan"), Color8(0xff, 0xe2, 0x7a))
	if lv("l_con") > 0 and still_t > 1.0 and every("l_con", 0.5, dt):
		var rr := 5.0 if lv("l_con") >= 3 else 3.0
		Fx.ring(game, pp, Color8(0xff, 0xe2, 0x7a), rr * 0.9, rr, 0.5)
		for e in near(pp, rr):
			dmg(e, (6 + 4 * lv("l_con")) * 0.5, Color8(0xff, 0xe2, 0x7a), {"dot": true})
	if lv("l_egi") > 0 and aegis <= 0 and every("l_egi", [0, 18, 14, 10][lv("l_egi")], dt):
		aegis = 2 if lv("l_egi") >= 3 else 1
		Fx.sphere(game, pp + Vector3(0, 1, 0), Color8(0xff, 0xe2, 0x7a), 0.5, 1.4, 0.4, 0.4)
	if lv("l_sol") > 0:
		var G := _orbs("l_sol", lv("l_sol") + 1, Color8(0xff, 0xe2, 0x7a), 0.22, 1.9, 2.6)
		_orb_hit(G, 6.0, Color8(0xff, 0xe2, 0x7a), {"stun": 0.4, "burn": 2.0, "burnDps": 4.0} if lv("l_sol") >= 3 else {"stun": 0.4}, 1.0)
	# OSCURIDAD
	if lv("o_som") > 0 and every("o_som", [0, 4.0, 3.0, 2.5][lv("o_som")], dt):
		for e in near(pp, 8.0, 2 if lv("o_som") >= 3 else 1):
			Fx.sphere(game, e.center() - (e.fwd() as Vector3) * 0.8, Color8(0xa9, 0x70, 0xff), 0.3, 1.2, 0.3, 0.6)
			dmg(e, 18 + 8 * lv("o_som"), Color8(0xa9, 0x70, 0xff))
	if lv("o_vac") > 0 and every("o_vac", [0, 9, 7, 5][lv("o_vac")], dt):
		Fx.ring(game, pp, Color8(0xa9, 0x70, 0xff), 6.0, 0.5, 0.5)
		for e in near(pp, 6.0):
			if e is Fighter and e.is_boss:
				continue
			var v: Vector3 = pp - e.global_position
			v.y = 0
			e.position += v * 0.6
			if lv("o_vac") >= 3:
				dmg(e, 40.0, Color8(0xa9, 0x70, 0xff))


# ------------------------------------------------------------------
# Ganchos de combate
# ------------------------------------------------------------------

## Multiplicador del dano que haces a un enemigo.
func out_k(e, o: Dictionary) -> float:
	var kk := 1.0
	if o.get("dot", false):
		return kk
	var melee: bool = o.get("src", "") == "melee"
	if lv("l_jui") > 0 and e.hp < e.max_hp * (0.35 if lv("l_jui") >= 3 else 0.25):
		kk *= 1.0 + 0.3 + 0.2 * lv("l_jui")
	if lv("o_ham") > 0:
		kk *= 1.0 + (0.06 if lv("o_ham") >= 3 else (0.02 + 0.01 * lv("o_ham"))) * near(P().global_position, 6.0).size()
	if lv("g_caz") > 0 and ((e is Fighter and (e.is_boss or e.def.get("score", 0) >= 35)) or str(e.def.get("kind", "")) in ["boss", "brute"]):
		kk *= 1.0 + (0.5 if lv("g_caz") >= 3 else 0.15 + 0.1 * lv("g_caz"))
	if lv("g_rac") > 0:
		kk *= 1.0 + mini(streak, 8 if lv("g_rac") >= 3 else 5) * (0.03 + 0.02 * lv("g_rac"))
	if lv("g_seg") > 0 and P().hp < P().max_hp * 0.3:
		kk *= 1.0 + (0.5 if lv("g_seg") >= 3 else 0.15 + 0.1 * lv("g_seg"))
	if melee and next_bonus > 0.0:
		kk *= 1.0 + next_bonus
		next_bonus = 0.0
	return kk


## Despues de cada golpe cuerpo a cuerpo que conecta.
func on_hit(e, d: float) -> void:
	hits += 1
	var pp := P().global_position
	if lv("r_cad") > 0:
		var ex := [e]
		var src = e
		for i in lv("r_cad"):
			var nx = game.abil.nearest(src.global_position, 6.0, ex)
			if nx == null:
				break
			Fx.bolt(game, src.center(), nx.center(), Color8(0x6f, 0xd3, 0xff), 0.1, 0.2)
			dmg(nx, d * 0.5, Color8(0x6f, 0xd3, 0xff), {"stun": 0.3} if lv("r_cad") >= 3 else {})
			ex.append(nx)
			src = nx
	if lv("r_ima") > 0:
		e.mark = maxf(e.mark, 4.0 if lv("r_ima") >= 3 else 1.0 + lv("r_ima"))
	if lv("t_pes") > 0:
		e.slow = maxf(e.slow, 0.6 if lv("t_pes") >= 3 else 0.2 + 0.1 * lv("t_pes"))
		e.kb += game.abil.out_dir(pp, e.global_position) * 2.0
	if lv("o_ven") > 0:
		e.burn = maxf(e.burn, 4.0)
		e.burn_dps = (e.burn_dps + 3 + 2 * lv("o_ven")) if lv("o_ven") >= 3 else maxf(e.burn_dps, 3 + 2 * lv("o_ven"))
	if lv("o_dre") > 0:
		P().heal(d * [0, 0.04, 0.07, 0.10][lv("o_dre")])
	if lv("f_chi") > 0 and hits % (3 if lv("f_chi") >= 3 else 4) == 0:
		Fx.burst(game, e.center(), Color8(0xff, 0x7a, 0x3a), 16, 5.0, 0.4)
		for x in near(e.global_position, 3.0):
			dmg(x, 12 + 8 * lv("f_chi"), Color8(0xff, 0x8a, 0x4a))
	if lv("t_tem") > 0 and hits % (3 if lv("t_tem") >= 3 else 4) == 0:
		Fx.ring(game, pp, Color8(0xd8, 0xa4, 0x60), 0.5, 3.0, 0.4)
		for x in near(pp, 3.0):
			dmg(x, 10.0, Color8(0xd8, 0xa4, 0x60), {"stun": 0.3 + 0.2 * lv("t_tem")})
	if lv("a_cor") > 0 and hits % (2 if lv("a_cor") >= 3 else 3) == 0:
		var f := P().fwd_of(P().yaw)
		var kd := f
		game.abil.shoot({"pos": pp + Vector3(0, 1.2, 0), "dir": f, "speed": 30.0, "r": 0.8, "life": 0.27, "pierce": true, "color": Color8(0x9f, 0xf5, 0xdc),
			"on_hit": func(x): dmg(x, 14 + 8 * lv("a_cor"), Color8(0x9f, 0xf5, 0xdc), {"knock": kd * 6.0})})
	if lv("g_ext") > 0 and hits % (3 if lv("g_ext") >= 3 else 4) == 0:
		dmg(e, d * (0.4 + 0.3 * lv("g_ext")), Color8(0xff, 0xd3, 0x4d))


func on_kill(e) -> void:
	var p: Vector3 = e.global_position
	streak += 1
	streak_t = 4.0
	if lv("f_est") > 0:
		game.abil.explode_at(p + Vector3(0, 0.8, 0), 3.5, 20 + 12 * lv("f_est"), Color8(0xff, 0x7a, 0x3a), {"extra": {"burn": 3.0, "burnDps": 6.0} if lv("f_est") >= 3 else {}})
	if lv("r_sob") > 0:
		for x in near(p, 7.0, lv("r_sob") + 1):
			_bolt_to(x, Color8(0x6f, 0xd3, 0xff), 24.0 * (2.0 if lv("r_sob") >= 3 else 1.0))
	if lv("t_fra") > 0:
		Fx.burst(game, p + Vector3(0, 0.6, 0), Color8(0xd8, 0xa4, 0x60), 20, 7.0, 0.5)
		for x in near(p, 3.0):
			var o := {}
			if lv("t_fra") >= 3:
				o["knock"] = game.abil.out_dir(p, x.global_position) * 8.0
			dmg(x, 14 + 8 * lv("t_fra"), Color8(0xd8, 0xa4, 0x60), o)
	if lv("a_rem") > 0:
		var lvl := lv("a_rem")
		game.abil.add_area({"dur": 2.5 if lvl >= 3 else 1.5, "tick": 0.3, "on_tick": func(_a):
			Fx.burst(game, p + Vector3(0, 1, 0), Color8(0x9f, 0xf5, 0xdc), 6, 4.0, 0.3)
			for x in near(p, 4.0):
				var v: Vector3 = p - x.global_position
				v.y = 0
				x.position += v * 0.15
				dmg(x, (10 + 6 * lvl) * 0.3, Color8(0x9f, 0xf5, 0xdc), {"dot": true})})
	if lv("l_ben") > 0:
		P().heal(P().max_hp * (0.06 if lv("l_ben") >= 3 else (1 + lv("l_ben")) / 100.0))
	if lv("o_mie") > 0:
		for x in near(p, 6.0 if lv("o_mie") >= 3 else 4.0):
			x.stun = maxf(x.stun, 0.4 + 0.3 * lv("o_mie"))
	if lv("o_cos") > 0:
		var red := 3.0 if lv("o_cos") >= 3 else 0.5 + 0.5 * lv("o_cos")
		P().cds["q"] = float(P().cds["q"]) - red
		P().cds["e"] = float(P().cds["e"]) - red


## Orbes extra por la codicia.
func orb_k() -> float:
	return 1.0 + (0.6 if lv("g_ima") >= 3 else 0.15 + 0.1 * lv("g_ima")) if lv("g_ima") > 0 else 1.0


## Antes de recibir dano. Devuelve el dano final.
func on_hurt(amount: float, from: Vector3) -> float:
	var p := P()
	var d := amount
	if aegis > 0:
		aegis -= 1
		Fx.sphere(game, p.global_position + Vector3(0, 1, 0), Color8(0xff, 0xe2, 0x7a), 1.4, 0.4, 0.3, 0.5)
		return 0.0
	if lv("a_eva") > 0 and randf() < [0, 0.08, 0.12, 0.16][lv("a_eva")] * (22.0 / 16.0 if lv("a_eva") >= 3 else 1.0):
		Fx.number(game, p.global_position + Vector3(0, 2.2, 0), "ESQUIVA", Color8(0x9f, 0xf5, 0xdc))
		return 0.0
	if lv("t_pie") > 0:
		d *= 1.0 - [0, 0.06, 0.10, 0.14][lv("t_pie")]
	if lv("g_fir") > 0 and (still_t > 0.3 or p.blocking):
		d *= 1.0 - (0.3 if lv("g_fir") >= 3 else 0.08 + 0.06 * lv("g_fir"))
	if shield > 0.0:
		var a := minf(shield, d)
		shield -= a
		d -= a
	var att = _attacker(from)
	if att:
		if lv("f_bra") > 0:
			att.burn = maxf(att.burn, 2 + lv("f_bra"))
			att.burn_dps = maxf(att.burn_dps, 6.0)
		if lv("r_con") > 0:
			Fx.bolt(game, p.global_position + Vector3(0, 1.2, 0), att.center(), Color8(0x6f, 0xd3, 0xff), 0.1, 0.2)
			dmg(att, 8 + 6 * lv("r_con"), Color8(0x6f, 0xd3, 0xff), {"stun": 0.5} if lv("r_con") >= 3 else {})
		if lv("t_esp") > 0:
			dmg(att, amount * (0.4 if lv("t_esp") >= 3 else 0.1 + 0.08 * lv("t_esp")), Color8(0xd8, 0xa4, 0x60))
		if lv("l_ref") > 0:
			dmg(att, amount * (0.15 + 0.1 * lv("l_ref")), Color8(0xff, 0xe2, 0x7a), {"stun": 1.0} if lv("l_ref") >= 3 else {})
	return d


func _attacker(from: Vector3):
	var best = null
	var bd := 4.0
	for e in game.enemies:
		if is_instance_valid(e) and e.alive:
			var dd: float = e.global_position.distance_to(from)
			if dd < bd:
				bd = dd
				best = e
	return best


## Bloqueo perfecto.
func on_parry() -> void:
	var p := P()
	var pp := p.global_position
	if lv("r_est") > 0:
		var vr := VfxRayo.get_for(game)
		if vr:
			vr.shock(pp, 4.0)
		else:
			Fx.ring(game, pp, Color8(0x6f, 0xd3, 0xff), 0.5, 4.0, 0.4)
		for e in near(pp, 4.0):
			e.stun = maxf(e.stun, 0.4 + 0.3 * lv("r_est"))
			if lv("r_est") >= 3:
				dmg(e, 40.0, Color8(0x6f, 0xd3, 0xff))
	if lv("l_res") > 0:
		for e in near(pp, 8.0 if lv("l_res") >= 3 else 5.0):
			e.stun = maxf(e.stun, 1.0 + lv("l_res") * 0.5)
		Fx.flash(game, pp + Vector3(0, 1.5, 0), Color8(0xff, 0xe2, 0x7a), 6.0, 12.0, 0.3)
	if lv("o_man") > 0:
		p.inv = maxf(p.inv, 0.6 + 0.4 * lv("o_man"))
		if lv("o_man") >= 3:
			next_bonus = maxf(next_bonus, 0.5)
	if lv("g_rob") > 0:
		p.heal(p.max_hp * (0.10 if lv("g_rob") >= 3 else (2 + 2 * lv("g_rob")) / 100.0))
	if lv("g_con") > 0:
		next_bonus = maxf(next_bonus, 1.5 if lv("g_con") >= 3 else 0.4 + 0.3 * lv("g_con"))


## Recarga del dash con Ligereza.
func dash_k() -> float:
	return 1.0 - (0.4 if lv("a_lig") >= 3 else 0.1 * lv("a_lig"))
