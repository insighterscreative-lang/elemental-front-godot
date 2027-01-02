class_name AbKit
extends Node
## Las 72 habilidades elementales (NAB de la web): 6 elementos, 3 ranuras
## (E, F y definitiva R) y 4 opciones por ranura. Sirven igual para el
## jugador y para los rivales. Aqui tambien vive el sistema de estados
## (sxSet, sxOn) que usan: esquiva, espejismo, ceguera, miedo, cadena...

const T_ME := "MEJORA"
const T_CO := "CONTROL"
const T_DA := "DAÑO DE ÁREA"
const T_DD := "DAÑO DIRECTO"
const T_MO := "MOVILIDAD"
const T_DE := "DEFENSA"
const T_CU := "CURACIÓN"

const OPT := {
	"rayo": [["Instinto voltaico", "Toque paralizante", "Espasmo", "Nervio dormido"], ["Destello", "Suelo cargado", "Carga estática", "Reacción"], ["Bobina", "Percepción", "Corriente sostenida", "Ráfaga límite"]],
	"fuego": [["Estallido", "Bola ígnea", "Salto ígneo", "Lanzallamas"], ["Onda de calor", "Ascuas", "Mano ardiente", "Chispas vivas"], ["Ignición", "Fénix", "Horno", "Remolino de fuego"]],
	"tierra": [["Picos", "Muro de roca", "Pisotón", "Roca"], ["Coraza", "Hundir", "Firmeza", "Arma de piedra"], ["Terremoto", "Lluvia de escombros", "Prisión de roca", "Hundimiento"]],
	"aire": [["Golpe de viento", "Salto de viento", "Presión", "Estruendo"], ["Corriente", "Escudo de viento", "Asfixia", "Ráfaga ascendente"], ["Tempestad", "Prensa", "Ojo de la tormenta", "Aliento del cielo"]],
	"luz": [["Lanza solar", "Cegar", "Cadenas de luz", "Dagas de luz"], ["Sanar", "Escudo de luz", "Clon de luz", "Jabalina"], ["Prisión de cristal", "Espejos", "Legión de luz", "Lanza del alba"]],
	"oscuridad": [["Orbe", "Zarpa de sombra", "Lazo", "Sombra anclada"], ["Velo de sombra", "Peso de la sombra", "Miedo", "Sombra viva"], ["Abrazo de sombra", "Eclipse", "Legión", "Devorar"]],
}

## Tipo y descripcion de cada habilidad (ABDESC de la web).
const DESC := {
	"rayo": [
		[[T_ME, "Durante 4 s esquivas automáticamente todos los golpes y proyectiles mientras sigues atacando."], [T_CO, "Tocas al rival con la palma (3 m): 20 de daño y lo paralizas 1,3 s."], [T_CO, "Durante 6 s, el próximo golpe que bloquees envía corriente al atacante y lo deja sin guardia 2 s."], [T_CO, "Golpeas un nervio del rival (3,5 m): 15 de daño y no puede atacar durante 1,5 s."]],
		[[T_MO, "Atraviesas al rival a gran velocidad (hasta 10 m): 42 de daño, aturdes 0,5 s y quedas mirándolo."], [T_DA, "Electrificas el suelo a tu alrededor en 3 m durante 5 s y te sigue: quien lo pisa va más lento y no puede correr ni hacer dash."], [T_ME, "Durante 8 s tu cuerpo se carga al moverte. Cargado al máximo, tu siguiente golpe descarga 14 de daño y aturde 1 s."], [T_DE, "Durante 4 s el bloqueo perfecto es mucho más fácil de lograr."]],
		[[T_DA, "Durante 4 s eres una bobina: descargas rayos a todos los rivales en 9 m a la vez, 17 de daño cada 0,3 s."], [T_CO, "Durante 6 s los rivales a menos de 12 m de ti se mueven a la mitad de velocidad."], [T_DD, "Agarras al rival (3,4 m) y lo electrocutas 3 s: 13 de daño cada 0,25 s. Él queda quieto, tú puedes seguir moviéndote y eres intocable."], [T_DD, "6 golpes desde distintas direcciones en 1,5 s, de 17 cada uno."]],
	],
	"fuego": [
		[[T_DA, "Clavas el arma en el suelo y liberas una onda de fuego de 6,5 m: 38 de daño, quemadura y empuje."], [T_DD, "Lanzas una bola de fuego que explota en 3,6 m: 44 de daño y quemadura."], [T_MO, "Saltas hasta 10 m y al caer explotas en 3,8 m: 32 de daño, quemadura y empuje."], [T_DD, "Durante 1,6 s lanzas fuego en un cono de 6 m. Mientras dura vas más lento y no atacas."]],
		[[T_CO, "Pulso de calor de 8 m: 10 de daño, el rival pierde 40 de estamina y su vista se distorsiona 3 s."], [T_DE, "Durante 5 s tu armadura arde: quien te golpee cuerpo a cuerpo se quema."], [T_CO, "Agarras al rival (3 m) durante 1,2 s y lo quemas: 32 de daño más quemadura de 4 s."], [T_CO, "Rocías chispas en un cono de 7,5 m que se pegan al rival 8 s y lo dañan cada vez que hace dash, esprinta o vuela."]],
		[[T_DA, "Tu cuerpo arde 5 s, quemando a quien esté cerca y dejando fuego en el suelo. Al terminar explotas en 6 m: 60 de daño."], [T_DA, "Te elevas envuelto en fuego y caes en picada sobre el rival: explosión de 7,5 m con 150 de daño. Eres intocable durante el vuelo."], [T_CO, "Creas una zona de 6,5 m por 5 s que quema, agota la estamina y ralentiza."], [T_DA, "Un remolino de fuego avanza 4,5 s, arrastra a los rivales hacia él y los quema."]],
	],
	"tierra": [
		[[T_DD, "Una línea de picos brota hacia el rival (9 m): 36 de daño, lo levanta y aturde."], [T_DE, "Levantas un muro frente a ti por 7 s que bloquea el paso y los proyectiles. Puede destruirse."], [T_CO, "Rompes el suelo a tu alrededor (4,4 m): 22 de daño, aturde y deja al rival sin equilibrio para bloquear."], [T_DE, "Arrancas un bloque que te cubre de frente hasta 3 s. Al atacar lo lanzas: 34 de daño y aturde."]],
		[[T_DE, "Piedra en brazos y piernas por 6 s: recibes menos daño y gastas menos guardia, pero vas un poco más lento."], [T_CO, "Ablandas el suelo bajo el rival (11 m): se hunde y queda inmóvil 1,8 s, luego va lento."], [T_DE, "Durante 5 s tu guardia no puede romperse."], [T_ME, "Durante 6 s tu arma se cubre de piedra: pega 30% más fuerte y rompe cualquier guardia."]],
		[[T_DA, "Tres sacudidas que agrietan el suelo en 11 m: 45 de daño cada una, aturden y ralentizan."], [T_DA, "Revientas el suelo y lanzas fragmentos en cono hasta 10 m: 28 de daño por impacto."], [T_CO, "Encierras al rival en roca 2,5 s (13 m). Al romperse recibe 120 de daño."], [T_DD, "Hundes al rival hasta la cintura y le arrojas una roca enorme: 140 de daño. Eres intocable durante la secuencia."]],
	],
	"aire": [
		[[T_DD, "Ráfaga en un cono de 7,5 m: 30 de daño y empuja con fuerza."], [T_MO, "El viento te impulsa hasta 9 m. Al caer, una ráfaga de 3,4 m hace 22 de daño y empuja."], [T_CO, "Comprimes aire frente a ti y explota en 3,3 m: 30 de daño y derriba 1 s."], [T_CO, "Onda sónica en un cono de 8 m: aturde 1,2 s y el rival recibe 30% más daño mientras dura."]],
		[[T_CO, "Atraes al rival si está lejos o lo empujas si está cerca (13 m)."], [T_DE, "Durante 3 s el viento desvía los proyectiles y reduce 80% el daño que recibes."], [T_CO, "Una esfera de aire en la cabeza del rival por 3 s: daño continuo, falla la mitad de sus ataques y no recupera estamina."], [T_CO, "Levantas al rival por el aire (10 m): 18 de daño y no puede bloquear mientras cae."]],
		[[T_DA, "Levantas a todos en 13 m y los estrellas contra el suelo: 45 más 70 de daño. Si no te alejas del centro, también te golpea."], [T_CO, "Te elevas y bajas un muro de aire denso sobre la zona: aplasta 1,8 s y aturde al final."], [T_DA, "Un tornado de 4 s atrae hacia su centro y dentro las dagas de aire cortan sin parar."], [T_DD, "Una línea de viento de 22 m arrastra a los rivales, los estrella con 90 de daño y los aturde."]],
	],
	"luz": [
		[[T_DD, "Un haz sale de la punta de tu arma (24 m): 40 de daño."], [T_CO, "Un reflejo de sol sale de tu espada hacia los ojos de los rivales del frente: ciega 2,5 s."], [T_CO, "Una cadena de luz atrapa al rival (11 m), lo aturde y lo jala hacia ti."], [T_DD, "Tu espada se carga y lanza tres dagas de luz en abanico: 12 de daño cada una."]],
		[[T_CU, "Placas de luz se arman sobre tu cuerpo como una armadura y te curan mientras duran."], [T_DE, "Un escudo de luz sólida en tu brazo: nada te daña durante 1,6 s."], [T_DE, "Dejas un clon de luz que distrae y te apartas: los ataques contra ti fallan 2,5 s."], [T_DD, "Formas una jabalina de luz y la arrojas (22 m): 38 de daño y deja al rival clavado."]],
		[[T_CO, "Cristales de luz encierran al rival, se cierran sobre él y estallan."], [T_CO, "Espejos de luz rodean al rival y le disparan dagas desde todos lados."], [T_DD, "Cuatro clones de luz atacan al rival en cadena y tú rematas."], [T_DD, "Cargas 2 s y disparas un haz enorme de 32 m: 180 de daño."]],
	],
	"oscuridad": [
		[[T_DD, "Lanzas un orbe de sombra que daña y envenena."], [T_CO, "Una garra de sombra atrapa al rival (13 m) y lo jala hacia ti: 15 de daño y veneno."], [T_CO, "Encadenas al rival 4 s: no puede alejarse más de 6 m de ti."], [T_CO, "Clavas la sombra del rival al suelo: no puede moverse 1,5 s."]],
		[[T_MO, "Te envuelves en sombra 3 s: cuesta verte y te mueves 35% más rápido."], [T_CO, "El rival se vuelve pesado 3 s: va lento y no puede saltar ni hacer dash."], [T_CO, "El rival huye aterrado 1,5 s sin poder atacar."], [T_DD, "Tu sombra se estira y golpea hasta 4,8 m: 32 de daño y veneno."]],
		[[T_DA, "Zona de 7 m por 3,5 s que arrastra al centro y daña. Al final inmoviliza a quien quede cerca."], [T_CO, "Durante 4 s los rivales casi no ven, fallan ataques y no pueden bloquear ni hacer dash."], [T_ME, "Durante 6 s tu sombra repite cada golpe tuyo con la mitad de daño."], [T_CO, "Durante 6 s la sombra del rival lo ataca: recibe el 40% del daño que haga."]],
	],
}

## Alcance para la IA (rng de cada habilidad).
const RNG := {
	"rayo": [[4.5, 3.0, 4.5, 3.5], [11.0, 3.5, 12.0, 4.5], [8.0, 12.0, 3.2, 6.0]],
	"fuego": [[5.5, 22.0, 10.0, 5.0], [7.0, 4.0, 3.0, 7.0], [5.0, 18.0, 10.0, 10.0]],
	"tierra": [[9.0, 14.0, 4.0, 12.0], [4.0, 10.0, 4.0, 5.0], [11.0, 10.0, 12.0, 9.0]],
	"aire": [[7.0, 9.0, 8.0, 7.0], [12.0, 9.0, 10.0, 9.0], [12.0, 9.0, 9.0, 16.0]],
	"luz": [[22.0, 7.0, 8.0, 14.0], [5.0, 4.0, 5.0, 16.0], [9.0, 12.0, 14.0, 18.0]],
	"oscuridad": [[20.0, 12.0, 9.0, 12.0], [9.0, 10.0, 8.0, 4.5], [10.0, 16.0, 5.0, 10.0]],
}

## Barajas predefinidas (dkPresets): cada ranura elige por tipo.
const PRESETS := [
	["OFENSIVA", [[T_DD, T_DA, T_ME], [T_DD, T_DA, T_ME, T_MO], [T_DA, T_DD]], {"atk": ["filo", 5], "mov": ["zan", 3], "def": ["tem", 2]}],
	["DEFENSIVA", [[T_DE, T_CO, T_DD], [T_DE, T_CU, T_MO], [T_CU, T_DE, T_CO]], {"def": ["refl", 5], "ctl": ["ten", 3], "mov": ["alie", 2]}],
	["CONTROL", [[T_CO, T_DD], [T_CO, T_MO], [T_CO, T_DA]], {"ctl": ["rec", 5], "mov": ["prop", 3], "atk": ["romp", 2]}],
]

const RAYO := Color8(0x9f, 0xe0, 0xff)
const FUEGO := Color8(0xff, 0x7a, 0x2a)
const TIERRA := Color8(0xb0, 0x8a, 0x5a)
const AIRC := Color8(0xd8, 0xf6, 0xff)
const LUZC := Color8(0xff, 0xf3, 0xc4)
const OSC := Color8(0x7a, 0x1f, 0xb3)

var game


static func pick_ab(el: String, i: int, tags: Array) -> int:
	var D: Array = DESC[el][i]
	for t in tags:
		for j in D.size():
			if D[j][0] == t:
				return j
	return 0


## Indices [E, F, R] de la baraja activa del elemento.
static func deck_ab(el: String) -> Array:
	return Game.deck_of(el)["ab"]


static func name_of(el: String, i: int) -> String:
	var ab := deck_ab(el)
	return OPT[el][i][int(ab[i])]


# ------------------------------------------------------------------
# Entidades: jugador, rivales de duelo y enemigos
# ------------------------------------------------------------------

func is_pl(x) -> bool:
	return x is Player


func pos(x) -> Vector3:
	return (x as Node3D).global_position


func ctr(x) -> Vector3:
	return pos(x) + Vector3(0, 1.1, 0)


func alive(x) -> bool:
	if x == null or not is_instance_valid(x):
		return false
	if x is Player:
		return not x.dead
	return x.alive


## Lado A: el jugador y sus aliados de duelo. Lado B: los rivales.
func side_a(C) -> bool:
	return is_pl(C) or (C is Fighter and C.team == "A")


func _duel_allies() -> Array:
	var out := []
	for a in game.get("duel_allies") if game.get("duel_allies") != null else []:
		if is_instance_valid(a) and a.alive:
			out.append(a)
	return out


func foes(C) -> Array:
	var out := []
	if side_a(C):
		for e in game.enemies:
			if is_instance_valid(e) and e.alive:
				out.append(e)
		return out
	if alive(game.player) and not game.get("duel_spect"):
		out.append(game.player)
	out.append_array(_duel_allies())
	if game.get("coop_on") and not game.coop_guest:
		for m in game.mates.values():
			if alive(m):
				out.append(m)
	return out


func allies(C) -> Array:
	if is_pl(C):
		return [C] + _duel_allies()
	if C is Fighter and C.team == "A":
		var o := _duel_allies()
		if alive(game.player) and not game.get("duel_spect"):
			o.append(game.player)
		return o
	var out := []
	for e in game.enemies:
		if is_instance_valid(e) and e.alive:
			out.append(e)
	return out


func hd(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func yaw_of(C) -> float:
	return C.yaw


func fwd(C) -> Vector3:
	if is_pl(C):
		return game.abil.cam_flat()
	return Vector3(sin(C.yaw), 0, cos(C.yaw))


func face(C, p: Vector3) -> void:
	var a := pos(C)
	var y := atan2(p.x - a.x, p.z - a.z)
	C.yaw = y
	if is_pl(C):
		game.cam.yaw = y


func tgt(C, t, rng: float):
	if t != null and alive(t) and hd(pos(t), pos(C)) < rng:
		return t
	if not is_pl(C):
		return null
	var f: Vector3 = game.abil.cam_flat()
	var best = null
	var bs := -9.0
	for x in foes(C):
		var v := Vector3(pos(x).x - pos(C).x, 0, pos(x).z - pos(C).z)
		var d := v.length()
		if d >= rng:
			continue
		var sc := v.normalized().dot(f) * 2.0 - d / rng
		if sc > bs:
			bs = sc
			best = x
	return best


func ahead(C, t, rng: float, dflt: float) -> Vector3:
	var x = tgt(C, t, rng)
	if x:
		var p := pos(x)
		return Vector3(p.x, 0, p.z)
	var p2 := pos(C) + fwd(C) * dflt
	return Vector3(p2.x, 0, p2.z)


func sxd(x) -> Dictionary:
	return x.sx


func sx_on(x, k: String) -> bool:
	return x != null and is_instance_valid(x) and float(x.sx.get(k, 0.0)) > 0.0


func sx_set(x, k: String, t: float) -> void:
	if x == null or not is_instance_valid(x):
		return
	x.sx[k] = maxf(float(x.sx.get(k, 0.0)), t)


func tag(x, txt: String, col: Color) -> void:
	Fx.number(game, pos(x) + Vector3(0, 2.6, 0), txt, col)


func emit(p: Vector3, c: Color, n := 12, speed := 4.0, life := 0.4, size := 0.2) -> void:
	Fx.burst(game, p, c, n, speed, life, size)


func cast_fx(C, k: String) -> void:
	if is_pl(C):
		var p: Player = C
		p.cast_t = 0.5 if k == "r" else 0.38
		p.atk = {}
		if p.model:
			p.model.play("slash3" if k != "r" else "slam", 0.08, 2.2 if k != "r" else 1.6)
	elif C.model:
		C.model.play("slash3", 0.08, 2.0)


func whiff(C) -> bool:
	emit(pos(C) + Vector3(0, 1.2, 0), Game.el_color(C.el), 6, 2.0, 0.3)
	return false


func stun(x, t: float) -> void:
	if is_pl(x):
		x.stun_t = maxf(x.stun_t, t)
	else:
		x.stun = maxf(x.stun, t * (0.3 if x.get("is_boss") else 1.0))


func root(x, t: float) -> void:
	if x.get("net_ghost"):
		game.net.ev({"k": "rt", "t": t})
		return
	x.root_t = maxf(x.root_t, t)


func inv(C, t: float) -> void:
	if is_pl(C):
		C.inv = maxf(C.inv, t)
	else:
		sx_set(C, "inv", t)


func slow(x, t: float, k: float) -> void:
	sx_set(x, "slow", t)
	x.sx["slowK"] = k


func burn(x, t: float, dps: float) -> void:
	if not alive(x):
		return
	x.burn = maxf(x.burn, t)
	x.burn_dps = maxf(x.burn_dps, dps)


func poison(x, t: float) -> void:
	if not alive(x):
		return
	x.poison = maxf(x.poison, t)


func blind(x, t: float) -> void:
	sx_set(x, "blind", t)


func stam(x, v: float) -> void:
	x.stam = clampf(float(x.stam) + v, 0.0, 100.0)


func heal(x, v: float) -> void:
	if not alive(x):
		return
	x.hp = minf(x.max_hp, x.hp + v)
	Fx.number(game, pos(x) + Vector3(0, 2.2, 0), "+%d" % int(round(v)), Color8(0x7d, 0xff, 0x9e))


func knock(x, v: Vector3, up := 0.0) -> void:
	if sx_on(x, "steady"):
		return
	if is_pl(x):
		x.launch_v = Vector3(v.x, 0, v.z)
		x.launch_t = maxf(x.launch_t, 0.35)
		if up > 0.0:
			x.vy = maxf(x.vy, up)
			x.on_ground = false
	else:
		x.kb += Vector3(v.x, 0, v.z)
		if up > 0.0:
			x.vy = maxf(x.vy, up)
			x.air = true
			x.position.y = maxf(x.position.y, 0.01)


func launch(C, v: Vector3, vy: float, T: float) -> void:
	if is_pl(C):
		C.launch_v = v
		C.launch_t = T
		C.vy = vy
		C.on_ground = false
		C.atk = {}
	else:
		C.kb = Vector3.ZERO
		C.launch_v = v
		C.launch_t = T
		C.vy = vy
		C.air = true
		C.position.y = maxf(C.position.y, 0.01)


func set_pos(x, p: Vector3) -> void:
	(x as Node3D).global_position = p


## Dano de habilidad del lanzador C al objetivo x.
func hurt(C, x, d: float, o := {}) -> void:
	if not alive(x):
		return
	# Poder de un companero en linea: aqui solo se ve, el dano lo manda su juego
	if C is Player and C.remote_pid != "":
		return
	var oo := o.duplicate()
	if not oo.has("cat"):
		oo["cat"] = "ability"
	oo["src_node"] = C
	if is_pl(x):
		if is_pl(C) or C.get("net_ghost") or side_a(C):
			return
		x.hurt_ab(d * float(C.get("dmg_k") if C.get("dmg_k") != null else 1.0), C, oo)
	elif side_a(C) != side_a(x):
		# Jugador o bot contra un bot del otro equipo
		oo["color"] = Game.el_color(C.el)
		x.hit(d * (float(C.get("dmg_k")) if not is_pl(C) and C.get("dmg_k") != null else 1.0), oo)


func self_hurt(C, d: float) -> void:
	if C.get("net_ghost") or (C is Player and C.remote_pid != ""):
		return
	if is_pl(C):
		C.hurt_ab(d, null, {"cat": "ability", "dot": true})
	else:
		C.hp = maxf(1.0, C.hp - d)
		Fx.number(game, pos(C) + Vector3(0, 2, 0), str(int(round(d))), Color8(0xff, 0x90, 0x90))


# ------------------------------------------------------------------
# Reglas de estados al recibir un golpe (hitEnt / playerHit de la web)
# ------------------------------------------------------------------

## Ajusta el dano segun los estados del atacante y del objetivo.
## Devuelve -1 si el golpe no conecta (esquiva, espejismo, ceguera).
func pre_hit(src, x, d: float, o: Dictionary) -> float:
	var dot: bool = o.get("dot", false)
	var melee: bool = str(o.get("cat", "melee")) == "melee" or str(o.get("src", "")) == "melee"
	if sx_on(x, "inv"):
		return -1.0
	if src != null and is_instance_valid(src) and not dot and sx_on(src, "blind") and randf() < 0.5:
		tag(x, "FALLO", Color8(0xdd, 0xdd, 0xdd))
		return -1.0
	if not dot and (sx_on(x, "dodge") or sx_on(x, "mirage")):
		_dodge_fx(x)
		return -1.0
	if src != null and is_instance_valid(src) and not dot and melee:
		if sx_on(src, "static") and float(src.sx.get("chg", 0.0)) >= 1.0:
			_static_pop(src, x)
		if sx_on(x, "embers"):
			burn(src, 3.0, 8.0)
		if sx_on(src, "stoneW"):
			d *= 1.3
		if sx_on(src, "legion") and not o.get("legion", false):
			_legion(src, x, d)
	if src != null and is_instance_valid(src) and not dot and sx_on(src, "devour"):
		_devour(src, d)
	if sx_on(x, "steady"):
		o.erase("knock")
		o.erase("lift")
	d *= dmg_in_k(x, src)
	return d


func dmg_in_k(x, from) -> float:
	var k := 1.0
	k *= 1.0 - 0.02 * Game.card_lv(x, "tem")
	if sx_on(x, "vuln"):
		k *= 1.3
	if sx_on(x, "crust"):
		k *= 1.0 - 0.03 * Game.card_lv(x, "cost")
	if x is Player and x.imbue_t > 0.0:
		k *= 1.0 - 0.03 * Game.card_lv(x, "aura")
	if sx_on(x, "windSh"):
		k *= 0.2
	if sx_on(x, "coraza"):
		k *= 0.75
	if sx_on(x, "rock") and from != null and is_instance_valid(from):
		var v := Vector3(pos(from).x - pos(x).x, 0, pos(from).z - pos(x).z)
		if v.length_squared() > 0.01 and v.normalized().dot(Vector3(sin(x.yaw), 0, cos(x.yaw))) > 0.3:
			k *= 0.3
	return k


func _dodge_fx(x) -> void:
	if sx_on(x, "mirage") and not sx_on(x, "dodge"):
		emit(ctr(x), LUZC, 6, 2.0, 0.25)
		tag(x, "ESPEJISMO", LUZC)
		return
	var p := pos(x)
	var y: float = x.yaw
	var sd := Vector3(cos(y), 0, -sin(y)) * (0.7 if randf() < 0.5 else -0.7)
	emit(p + Vector3(0, 1, 0), RAYO, 8, 2.0, 0.25)
	if not game.abil.blocked_at(p + sd, 0.45):
		set_pos(x, p + sd)
	tag(x, "ESQUIVA", RAYO)
	Sfx.play("zap", -6.0)


func _static_pop(C, x) -> void:
	C.sx["chg"] = 0.0
	C.sx["static"] = 0.0
	stun(x, 1.0)
	Fx.bolt(game, ctr(C), ctr(x), RAYO, 0.2, 0.3)
	Fx.flash(game, ctr(x), RAYO, 4.0, 10.0, 0.15)
	tag(x, "DESCARGA", RAYO)
	Sfx.play("zap")
	hurt(C, x, 14.0, {"dot": true, "noUlt": true})


func spasm_pop(D, A) -> void:
	D.sx["spasm"] = 0.0
	sx_set(A, "noBlk", 2.0)
	Fx.bolt(game, ctr(D), ctr(A), RAYO, 0.18, 0.25)
	tag(A, "SIN GUARDIA", Color8(0xff, 0xd3, 0x4d))
	Sfx.play("zap")


func _legion(C, x, d: float) -> void:
	game.abil.later(0.4, func():
		if not alive(x) or not alive(C):
			return
		emit(ctr(x), OSC, 10, 3.0, 0.3)
		hurt(C, x, d * 0.5, {"legion": true, "noUlt": true, "cat": "melee"}))


func _devour(C, d: float) -> void:
	if C.sx.get("_dv", false):
		return
	C.sx["_dv"] = true
	emit(ctr(C), OSC, 8, 2.0, 0.3)
	self_hurt(C, d * 0.4)
	C.sx["_dv"] = false


const GUARD_DRAIN := {"espada": 0.7, "martillo": 0.85, "lanza": 1.0, "dagas": 1.15, "arco": 1.5}


## Golpe contra la guardia (guardHit): la desgasta y puede romperla.
## Devuelve el dano que pasa a traves del bloqueo (solo el martillo).
func guard_hit(x, d: float, att_w: String, heavy: bool, A) -> float:
	var g: float = x.guard
	var dr := d * 1.1 * (2.0 if heavy else 1.0) * float(GUARD_DRAIN.get(x.weapon, 1.0)) * (2.0 if att_w == "martillo" else 1.0)
	if A != null and is_instance_valid(A):
		dr *= 1.0 + 0.07 * Game.card_lv(A, "romp")
		if sx_on(A, "stoneW"):
			dr = 999.0
	if sx_on(x, "coraza"):
		dr *= 0.6
	if sx_on(x, "firm"):
		dr = minf(dr, maxf(0.0, g - 1.0))
	g -= dr
	x.guard_delay = 1.2
	var pass_d := d * 0.3 if att_w == "martillo" else 0.0
	if g <= 0.0:
		g = 0.0
		x.guard_broken_t = 3.0 * (1.0 - 0.1 * Game.card_lv(x, "aplo"))
		stun(x, 1.0)
		if is_pl(x):
			x.blocking = false
		else:
			x.guard_t = 0.0
		Fx.number(game, pos(x) + Vector3(0, 2.3, 0), "GUARDIA ROTA", Color8(0xff, 0x9a, 0x5a))
	x.guard = g
	return pass_d


func guard_regen(x, dt: float, guarding: bool) -> void:
	x.guard_delay -= dt
	x.guard_broken_t -= dt
	if not guarding and x.guard_delay <= 0.0:
		x.guard = minf(100.0, x.guard + 25.0 * (1.0 + 0.08 * Game.card_lv(x, "tza")) * dt)


## Velocidad segun lentitud y prisa (sxSlow).
func slow_k(x) -> float:
	var k := 1.0
	if sx_on(x, "slow"):
		k = float(x.sx.get("slowK", 0.5))
	if sx_on(x, "haste"):
		k *= 1.35
	if sx_on(x, "coraza"):
		k *= 0.88
	k *= 1.0 + 0.02 * Game.card_lv(x, "zan")
	return k


## Descuenta los estados y anima los efectos persistentes (sxTickAll).
func tick_status(x, dt: float) -> void:
	var S: Dictionary = x.sx
	for k in S.keys():
		if str(k).begins_with("_") or k == "chg" or k == "slowK":
			continue
		if S[k] is float and float(S[k]) > 0.0:
			S[k] = float(S[k]) - dt
	if not alive(x):
		return
	var p := pos(x)
	if sx_on(x, "dodge") and randf() < 0.35:
		emit(p + Vector3(randf_range(-0.5, 0.5), randf_range(0.4, 1.8), randf_range(-0.5, 0.5)), RAYO, 1, 1.5, 0.2, 0.15)
	if sx_on(x, "static"):
		var lp: Vector3 = S.get("_lp", p)
		var dd := hd(p, lp)
		if dd < 3.0:
			S["chg"] = minf(1.0, float(S.get("chg", 0.0)) + dd / 7.0)
		S["_lp"] = p
		if randf() < 0.15 + float(S.get("chg", 0.0)) * 0.8:
			emit(p + Vector3(randf_range(-0.45, 0.45), randf_range(0.3, 1.9), randf_range(-0.45, 0.45)), Color.WHITE if float(S.get("chg", 0.0)) >= 1.0 else RAYO, 1, 1.5, 0.22, 0.12 + float(S.get("chg", 0.0)) * 0.22)
	else:
		S["chg"] = 0.0
		S.erase("_lp")
	if sx_on(x, "embers") and randf() < 0.5:
		emit(p + Vector3(randf_range(-0.4, 0.4), randf_range(0.3, 1.8), randf_range(-0.4, 0.4)), FUEGO, 1, 1.0, 0.35, 0.2)
	if sx_on(x, "glow") and randf() < 0.5:
		emit(p + Vector3(randf_range(-0.4, 0.4), randf_range(0.3, 1.9), randf_range(-0.4, 0.4)), Color.WHITE, 1, 1.0, 0.3, 0.2)
	if sx_on(x, "velo") and randf() < 0.5:
		emit(p + Vector3(randf_range(-0.4, 0.4), randf_range(0.3, 1.8), randf_range(-0.4, 0.4)), Color8(0x20, 0x10, 0x30), 1, 0.8, 0.4, 0.3)
	if sx_on(x, "noBlk") and randf() < 0.12:
		emit(ctr(x) + Vector3(0, 0.2, 0), Color8(0xff, 0xd3, 0x4d), 1, 1.2, 0.25, 0.12)
	if sx_on(x, "coraza") and randf() < 0.2:
		emit(p + Vector3(randf_range(-0.4, 0.4), randf_range(0.3, 1.6), randf_range(-0.4, 0.4)), TIERRA, 1, 0.6, 0.4, 0.18)
	if sx_on(x, "stoneW") and randf() < 0.3:
		emit(ctr(x) + fwd(x) * 0.5, TIERRA, 1, 0.8, 0.3, 0.15)
	if sx_on(x, "rock"):
		var m: Node3D = S.get("_rk")
		if m and is_instance_valid(m):
			m.global_position = ctr(x) + Vector3(sin(x.yaw), 0, cos(x.yaw)) * 0.75
	elif S.has("_rk"):
		var m2 = S["_rk"]
		S.erase("_rk")
		if m2 and is_instance_valid(m2):
			m2.queue_free()
	if sx_on(x, "fear") and randf() < 0.3:
		emit(ctr(x) + Vector3(0, 0.6, 0), OSC, 1, 1.0, 0.3, 0.15)
	if sx_on(x, "tether") and S.has("_tt") and alive(S["_tt"]) and randf() < 0.5:
		Fx.bolt(game, ctr(x), ctr(S["_tt"]), OSC, 0.05, 0.05)
	if sx_on(x, "sparks") and randf() < 0.3:
		emit(ctr(x), Color8(0xff, 0xb3, 0x47), 1, 1.5, 0.2, 0.1)


## Chispas vivas: dano al hacer dash, esprintar o volar.
func sparks_hit(x) -> void:
	if not sx_on(x, "sparks"):
		return
	var src = x.sx.get("_src")
	emit(ctr(x), Color8(0xff, 0xb3, 0x47), 10, 3.0, 0.3)
	if src != null and alive(src):
		hurt(src, x, 6.0, {"dot": true, "noUlt": true})


## Roca (tierra): al atacar se lanza el bloque.
func rock_throw(C) -> void:
	var S: Dictionary = C.sx
	var m: Node3D = S.get("_rk")
	S.erase("_rk")
	S["rock"] = 0.0
	if m == null or not is_instance_valid(m):
		return
	if not alive(C):
		m.queue_free()
		return
	var from := m.global_position
	var dir: Vector3
	if is_pl(C):
		dir = game.abil.aim_dir(from)
	else:
		var ft = C.get("target_node") if C.get("target_node") != null and alive(C.get("target_node")) else (game.player if alive(game.player) else null)
		dir = (ctr(ft) - from).normalized() if ft != null else fwd(C)
	var vel := dir.normalized() * 24.0
	Sfx.play("rock")
	var hit := [false]
	game.abil.add_area({"dur": 1.1, "on_update": func(_a, dt):
		if not is_instance_valid(m) or hit[0]:
			return
		m.global_position += vel * dt
		m.rotation.x += 0.2
		for x in foes(C):
			if ctr(x).distance_to(m.global_position) < 1.3:
				hit[0] = true
				hurt(C, x, 34.0, {"stun": 0.6, "knock": Vector3(vel.x, 0, vel.z).normalized() * 7.0})
				emit(m.global_position, TIERRA, 16, 4.0, 0.4)
				m.visible = false
				break, "on_end": func(_a):
		if is_instance_valid(m):
			m.queue_free()})


# ------------------------------------------------------------------
# Lanzar
# ------------------------------------------------------------------

## C lanza la habilidad j de la ranura i de su elemento. t: objetivo sugerido.
func cast(C, el: String, i: int, j: int, t = null) -> bool:
	var m := "_%s_%d_%d" % [el, i, j]
	if not has_method(m):
		return false
	var snd: Array = Abilities.SND.get(el, ["magic", "magic", "magic"])
	var r = call(m, C, t)
	if r is bool and r == false:
		return false
	if not ["rayo_0_0", "rayo_1_2"].has("%s_%d_%d" % [el, i, j]):
		Sfx.play(snd[i], -2.0)
	return true


func _mesh(mesh: Mesh, c: Color, alpha: float) -> MeshInstance3D:
	return game.abil._area_mesh(mesh, c, alpha)


func _disc(r: float, c: Color, alpha: float) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 0.02
	var mi := _mesh(cm, c, alpha)
	mi.scale = Vector3(r, 1, r)
	return mi


func _rock_mesh(sz: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = sz
	sm.height = sz * 1.7
	sm.radial_segments = 6
	sm.rings = 3
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color8(0x7d, 0x6a, 0x52)
	m.roughness = 1.0
	mi.material_override = m
	game.add_child(mi)
	return mi


func _fx_obj(node: Node3D, dur: float, upd: Callable, end := Callable()) -> void:
	if not node.is_inside_tree():
		game.add_child(node)
	var a := {"dur": dur, "on_update": func(ar, dt):
		if is_instance_valid(node):
			upd.call(node, minf(1.0, float(ar["t"]) / dur), dt), "on_end": func(_ar):
		if end.is_valid():
			end.call()
		if is_instance_valid(node):
			node.queue_free()}
	game.abil.add_area(a)


func _beam(C, from: Vector3, dir: Vector3, L: float, w: float, d: float, col: Color) -> void:
	var end := from + dir.normalized() * L
	Fx.bolt(game, from, end, col, w * 0.35, 0.35)
	for x in foes(C):
		if game.abil.seg_dist(ctr(x), from, end) < w * 0.5 + 0.5:
			hurt(C, x, d)
	Fx.flash(game, from, col, 3.0, 10.0, 0.15)


func _cone(C, rng: float, cos_a: float, fn: Callable) -> void:
	var a := pos(C)
	var fw := fwd(C)
	for x in foes(C):
		var v := Vector3(pos(x).x - a.x, 0, pos(x).z - a.z)
		var d := v.length()
		if d < rng and (d < 0.8 or v.normalized().dot(fw) > cos_a):
			fn.call(x, v, d)


func _hand(C) -> Vector3:
	if is_pl(C):
		return game.abil.hand_pos()
	return ctr(C) + fwd(C) * 0.6


func _aim(C, from: Vector3, x) -> Vector3:
	if is_pl(C):
		return game.abil.aim_dir(from)
	return (ctr(x) - from).normalized() if x != null and alive(x) else fwd(C)


func _shake(v: float) -> void:
	game.shake(v)


# ==================================================================
# RAYO
# ==================================================================

func _rayo_0_0(C, _t) -> void:
	sx_set(C, "dodge", 4.0)
	cast_fx(C, "q")
	emit(ctr(C), RAYO, 24, 4.0, 0.4, 0.22)
	Sfx.play("zap")


func _rayo_0_1(C, t):
	var x = tgt(C, t, 3.2)
	if x == null:
		return whiff(C)
	face(C, pos(x))
	cast_fx(C, "q")
	Fx.bolt(game, ctr(C), ctr(x), RAYO, 0.2, 0.25)
	Fx.flash(game, ctr(x), RAYO, 4.0, 8.0, 0.15)
	emit(ctr(x), RAYO, 20, 4.0, 0.35)
	hurt(C, x, 20.0, {"stun": 1.3})
	stun(x, 1.3)
	tag(x, "PARALIZADO", RAYO)


func _rayo_0_2(C, _t) -> void:
	sx_set(C, "spasm", 6.0)
	cast_fx(C, "q")
	emit(ctr(C), RAYO, 16, 3.0, 0.35)


func _rayo_0_3(C, t):
	var x = tgt(C, t, 3.6)
	if x == null:
		return whiff(C)
	face(C, pos(x))
	cast_fx(C, "q")
	Fx.bolt(game, ctr(C), ctr(x), RAYO, 0.12, 0.2)
	emit(ctr(x), Color8(0xbf, 0xc6, 0xd8), 12, 2.0, 0.4)
	hurt(C, x, 15.0)
	sx_set(x, "noAtk", 1.5)
	tag(x, "BRAZO DORMIDO", Color8(0xbf, 0xc6, 0xd8))


func _rayo_1_0(C, t) -> void:
	if is_pl(C):
		game.abil._rayo_e()
		return
	var x = t if t != null else game.player
	var a := pos(C)
	var bp := pos(x)
	var dir := Vector3(bp.x - a.x, 0, bp.z - a.z)
	var L := minf(11.0, dir.length() + 2.5)
	dir = dir.normalized()
	var dist := 0.0
	while dist < L and not game.abil.blocked_at(a + dir * (dist + 0.5), 0.45):
		dist += 0.5
	var en := a + dir * dist
	for y in foes(C):
		if game.abil.seg_dist(Vector3(pos(y).x, 0, pos(y).z), Vector3(a.x, 0, a.z), Vector3(en.x, 0, en.z)) < 1.8:
			hurt(C, y, 42.0, {"stun": 0.5})
	_volt_trail(a + Vector3(0, 1, 0), en + Vector3(0, 1, 0))
	set_pos(C, en)
	face(C, bp)
	Sfx.play("zap")


func _rayo_1_1(C, _t) -> void:
	var SR := 3.0
	cast_fx(C, "e")
	var disc := _disc(SR, RAYO, 0.18)
	Fx.ring(game, pos(C), RAYO, 0.4, SR, 0.4)
	game.abil.add_area({"dur": 5.0, "tick": 0.25, "obj": disc,
		"on_update": func(a, _dt):
			if not alive(C):
				return
			var q := pos(C)
			disc.global_position = Vector3(q.x, 0.05, q.z)
			if randf() < 0.7:
				var an := randf() * TAU
				var rr := randf() * SR
				emit(Vector3(q.x + sin(an) * rr, 0.15, q.z + cos(an) * rr), RAYO, 1, 1.5, 0.2, 0.15),
		"on_tick": func(_a):
			if not alive(C):
				return
			var q := pos(C)
			for x in foes(C):
				if hd(pos(x), q) < SR and pos(x).y < 0.6:
					slow(x, 0.35, 0.55)
					sx_set(x, "noDash", 0.35)
					hurt(C, x, 3.0, {"dot": true, "noUlt": true})})


func _rayo_1_2(C, _t) -> void:
	sx_set(C, "static", 8.0)
	C.sx["chg"] = 0.0
	cast_fx(C, "e")
	emit(ctr(C), RAYO, 20, 3.0, 0.4)
	Sfx.play("zap")


func _rayo_1_3(C, _t) -> void:
	sx_set(C, "react", 4.0)
	cast_fx(C, "e")
	Fx.flash(game, ctr(C), Color8(0xbf, 0xee, 0xff), 3.0, 6.0, 0.2)


## Estela electrica entre dos puntos (teletransporte del rayo)
func _volt_trail(a: Vector3, b: Vector3) -> void:
	var vr := VfxRayo.get_for(game)
	if vr:
		vr.trail(a, b, 0.7)
	else:
		Fx.bolt(game, a, b, RAYO, 0.2, 0.25)


func _rayo_2_0(C, _t) -> void:
	cast_fx(C, "r")
	Sfx.play("thunder")
	var vb := VfxRayo.get_for(game)
	if vb:
		vb.body(C, 4.0)
	game.abil.add_area({"dur": 4.0, "tick": 0.3,
		"on_update": func(_a, _dt):
			if alive(C) and randf() < 0.8:
				emit(ctr(C), RAYO, 2, 3.0, 0.2, 0.18),
		"on_tick": func(_a):
			if not alive(C):
				return
			var o := ctr(C)
			var P := pos(C)
			var n := 0
			for x in foes(C):
				if hd(pos(x), P) >= 9.0:
					continue
				n += 1
				Fx.bolt(game, o, ctr(x), RAYO, 0.2, 0.22)
				emit(ctr(x), RAYO, 8, 4.0, 0.25)
				hurt(C, x, 17.0, {"stun": 0.15})
			if is_pl(C) and game.siege:
				game.siege.area(P, 9.0, 17.0)
			if n > 0 and randf() < 0.5:
				Sfx.play("zap", -6.0)})


func _rayo_2_1(C, _t) -> void:
	cast_fx(C, "r")
	Sfx.play("thunder")
	var ring := _disc(12.0, Color8(0x9f, 0xb4, 0xff), 0.1)
	game.abil.add_area({"dur": 6.0, "tick": 0.25, "obj": ring,
		"on_update": func(_a, _dt):
			var p := pos(C)
			ring.global_position = Vector3(p.x, 0.06, p.z),
		"on_tick": func(_a):
			if not alive(C):
				return
			for x in foes(C):
				if hd(pos(x), pos(C)) < 12.0:
					slow(x, 0.4, 0.5)})
	for x in foes(C):
		if hd(pos(x), pos(C)) < 12.0:
			tag(x, "LENTO", Color8(0x9f, 0xb4, 0xff))


func _rayo_2_2(C, t):
	var x = tgt(C, t, 3.4)
	if x == null:
		return whiff(C)
	face(C, pos(x))
	cast_fx(C, "r")
	inv(C, 3.0)
	stun(x, 3.0)
	root(x, 3.0)
	tag(x, "ELECTROCUTADO", RAYO)
	var vb := VfxRayo.get_for(game)
	if vb:
		vb.body(x, 3.0)
	game.abil.add_area({"dur": 3.0, "tick": 0.25,
		"on_update": func(_a, _dt):
			if alive(x) and alive(C) and randf() < 0.15:
				Fx.bolt(game, ctr(C), ctr(x), RAYO, 0.12, 0.08),
		"on_tick": func(_a):
			if not alive(x) or not alive(C):
				return
			emit(ctr(x), RAYO, 8, 4.0, 0.2)
			hurt(C, x, 13.0, {"stun": 0.3, "noUlt": true})
			if randf() < 0.5:
				Sfx.play("zap", -6.0)})


func _rayo_2_3(C, t):
	var x = tgt(C, t, 7.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "r")
	inv(C, 1.7)
	stun(x, 1.7)
	for i in 6:
		game.abil.later(i * 0.25, func():
			if not alive(x) or not alive(C):
				return
			var tp := pos(x)
			var a := randf() * TAU
			var np := Vector3(tp.x + sin(a) * 1.6, tp.y, tp.z + cos(a) * 1.6)
			if game.abil.blocked_at(np, 0.45):
				np = tp + Vector3(sin(a) * 0.8, 0, cos(a) * 0.8)
			var op := pos(C)
			emit(op + Vector3(0, 1, 0), RAYO, 14, 1.0, 0.5, 0.35)
			_volt_trail(op + Vector3(0, 1, 0), np + Vector3(0, 1, 0))
			set_pos(C, np)
			face(C, tp)
			Fx.flash(game, ctr(x), RAYO, 3.0, 8.0, 0.1)
			emit(ctr(x), Color.WHITE, 12, 5.0, 0.2, 0.18)
			hurt(C, x, 17.0, {"stun": 0.4, "noUlt": true})
			Sfx.play("zap", -4.0))


# ==================================================================
# FUEGO
# ==================================================================

func _fuego_0_0(C, _t) -> void:
	var p := pos(C)
	p.y = 0
	cast_fx(C, "r")
	var vf := VfxFuego.get_for(game)
	if vf:
		vf.ring(p, 7.0)
	else:
		Fx.ring(game, p, FUEGO, 0.5, 7.0, 0.45)
		Fx.ring(game, p, Color8(0xff, 0xd2, 0x7a), 0.3, 5.0, 0.35)
		emit(p + Vector3(0, 0.4, 0), FUEGO, 50, 14.0, 0.45, 0.6)
	for x in foes(C):
		if hd(pos(x), p) < 6.6:
			hurt(C, x, 38.0, {"burn": 3.0, "burnDps": 8.0, "knock": game.abil.out_dir(p, pos(x)) * 9.0})
			burn(x, 3.0, 8.0)
	Fx.flash(game, p + Vector3(0, 1, 0), FUEGO, 4.0, 14.0, 0.3)
	_shake(0.15)


func _fuego_0_1(C, t) -> void:
	if is_pl(C):
		game.abil._fuego_q()
		return
	var from := ctr(C) + Vector3(0, 0.3, 0) + fwd(C) * 0.5
	var x = t if t != null else game.player
	_bot_orb(C, from, x, FUEGO, 26.0, 0.45, 0.0, func(p: Vector3):
		var vf := VfxFuego.get_for(game)
		if vf:
			vf.explode(p, 0.9)
		else:
			Fx.sphere(game, p, FUEGO, 0.5, 3.6, 0.35, 0.7)
			Fx.ring(game, p, FUEGO, 0.4, 3.8, 0.45)
			emit(p, FUEGO, 30, 7.0, 0.6, 0.5)
		for y in foes(C):
			if hd(pos(y), p) < 3.6:
				hurt(C, y, 44.0)
				burn(y, 3.0, 9.0)
		Sfx.play("boom"))


## Proyectil de los rivales (botProj): avanza y, si homing>0, persigue.
func _bot_orb(C, from: Vector3, x, c: Color, speed: float, r: float, homing: float, on_end: Callable, on_hit := Callable()) -> void:
	var n := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	n.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 3.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	n.material_override = m
	game.add_child(n)
	n.global_position = from
	var fb := r >= 0.3 and VfxFuego.is_fire(c) and VfxFuego.get_for(game) != null
	if fb:
		n.mesh = null
		VfxFuego.get_for(game).fireball(n, r / 0.45)
	var vel := ((ctr(x) if x != null and alive(x) else from + fwd(C) * 10.0) - from).normalized() * speed
	var st := {"v": vel, "done": false}
	game.abil.add_area({"dur": 2.5, "obj": n, "on_update": func(a, dt):
		if st["done"]:
			return
		if homing > 0.0 and x != null and alive(x):
			var want: Vector3 = (ctr(x) - n.global_position).normalized() * speed
			st["v"] = (st["v"] as Vector3).lerp(want, minf(1.0, dt * homing))
		n.global_position += (st["v"] as Vector3) * dt
		if not fb and randf() < 0.6:
			emit(n.global_position, c, 1, 0.8, 0.3, 0.18)
		var hitn := false
		for y in foes(C):
			if ctr(y).distance_to(n.global_position) < r + 0.6:
				hitn = true
				if on_hit.is_valid():
					on_hit.call(y)
				break
		if hitn or n.global_position.y < 0.05 or game.abil.blocked_at(n.global_position, 0.2):
			st["done"] = true
			a["t"] = a["dur"]
			on_end.call(n.global_position), "on_end": func(_a):
		if not st["done"]:
			st["done"] = true
			on_end.call(n.global_position)})


func _fuego_0_2(C, t) -> void:
	var a := pos(C)
	var tp := ahead(C, t, 11.0, 8.0)
	var v := Vector3(tp.x - a.x, 0, tp.z - a.z)
	var L := clampf(v.length(), 2.0, 10.0)
	v = v.normalized()
	launch(C, v * (L / 0.7), 8.5, 0.7)
	face(C, tp)
	Fx.ring(game, Vector3(a.x, 0, a.z), FUEGO, 0.3, 3.0, 0.35)
	emit(Vector3(a.x, 0.3, a.z), FUEGO, 24, 6.0, 0.5, 0.4)
	game.abil.later(0.72, func():
		if not alive(C):
			return
		var p := pos(C)
		p.y = 0
		var vf := VfxFuego.get_for(game)
		if vf:
			vf.explode(p, 0.9)
		else:
			Fx.sphere(game, p + Vector3(0, 0.5, 0), FUEGO, 0.5, 3.6, 0.35, 0.6)
			Fx.ring(game, p, FUEGO, 0.4, 4.0, 0.45)
			emit(p + Vector3(0, 0.5, 0), FUEGO, 40, 8.0, 0.5, 0.45)
		for x in foes(C):
			if hd(pos(x), p) < 3.8:
				hurt(C, x, 32.0, {"knock": game.abil.out_dir(p, pos(x)) * 7.0})
				burn(x, 3.0, 8.0)
		Sfx.play("boom")
		_shake(0.15))


func _fuego_0_3(C, _t) -> void:
	sx_set(C, "noAtk", 1.6)
	slow(C, 1.6, 0.45)
	cast_fx(C, "q")
	var vf := VfxFuego.get_for(game)
	if vf:
		vf.thrower(C, 1.6)
	game.abil.add_area({"dur": 1.6, "tick": 0.15,
		"on_update": func(_a, _dt):
			if not alive(C):
				return
			if is_pl(C):
				C.yaw = game.cam.yaw
			if vf:
				return
			var fw := fwd(C)
			var h := ctr(C) + fw * 0.7
			for k in 3:
				Fx.burst(game, h + fw * randf_range(0.5, 5.5) + Vector3(randf_range(-0.5, 0.5), randf_range(-0.3, 0.3), randf_range(-0.5, 0.5)), FUEGO if randf() < 0.5 else Color8(0xff, 0xd2, 0x7a), 1, 1.5, 0.35, 0.5),
		"on_tick": func(_a):
			if not alive(C):
				return
			var fw := fwd(C)
			var a := pos(C)
			for x in foes(C):
				var v := Vector3(pos(x).x - a.x, 0, pos(x).z - a.z)
				if v.length() < 6.2 and v.normalized().dot(fw) > 0.72:
					hurt(C, x, 7.0, {"noUlt": true})
					burn(x, 2.0, 6.0)
			if randf() < 0.4:
				Sfx.play("fire", -6.0)})


func _fuego_1_0(C, _t) -> void:
	var p := pos(C)
	p.y = 0
	cast_fx(C, "e")
	Fx.ring(game, p, Color8(0xff, 0x9c, 0x3c), 0.6, 8.0, 0.5)
	Fx.ring(game, p, Color8(0xff, 0xd2, 0x7a), 0.4, 6.0, 0.4)
	emit(p + Vector3(0, 0.6, 0), Color8(0xff, 0xb5, 0x6b), 30, 9.0, 0.5, 0.8)
	for x in foes(C):
		if hd(pos(x), p) < 8.0:
			hurt(C, x, 10.0)
			stam(x, -40.0)
			sx_set(x, "heat", 3.0)
			tag(x, "AGOTADO", Color8(0xff, 0xb3, 0x6b))


func _fuego_1_1(C, _t) -> void:
	sx_set(C, "embers", 5.0)
	cast_fx(C, "e")
	emit(ctr(C), Color8(0xff, 0x5a, 0x1f), 24, 3.0, 0.4, 0.25)


func _fuego_1_2(C, t):
	var x = tgt(C, t, 3.2)
	if x == null:
		return whiff(C)
	face(C, pos(x))
	cast_fx(C, "e")
	stun(x, 1.2)
	root(x, 1.2)
	root(C, 0.9)
	tag(x, "AGARRADO", Color8(0xff, 0xb3, 0x6b))
	game.abil.add_area({"dur": 1.2, "tick": 0.3,
		"on_update": func(_a, _dt):
			if alive(x):
				emit(ctr(x) + Vector3(randf_range(-0.3, 0.3), randf_range(-0.4, 0.5), randf_range(-0.3, 0.3)), FUEGO, 2, 1.5, 0.4, 0.35),
		"on_tick": func(_a):
			if alive(x) and alive(C):
				hurt(C, x, 8.0, {"noUlt": true})})
	burn(x, 4.0, 9.0)


func _fuego_1_3(C, _t) -> void:
	var a := pos(C)
	var fw := fwd(C)
	cast_fx(C, "e")
	emit(ctr(C) + fw * 0.6, Color8(0xff, 0xb3, 0x47), 40, 12.0, 0.45, 0.25)
	for x in foes(C):
		var v := Vector3(pos(x).x - a.x, 0, pos(x).z - a.z)
		if v.length() < 7.5 and v.normalized().dot(fw) > 0.55:
			sx_set(x, "sparks", 8.0)
			x.sx["_src"] = C
			hurt(C, x, 6.0)
			tag(x, "CHISPAS", Color8(0xff, 0xb3, 0x47))


func _fuego_2_0(C, _t) -> void:
	cast_fx(C, "r")
	sx_set(C, "embers", 5.0)
	var st := {"lp": null}
	game.abil.add_area({"dur": 5.0, "tick": 0.3,
		"on_update": func(_a, _dt):
			if not alive(C):
				return
			for k in 3:
				emit(pos(C) + Vector3(randf_range(-0.5, 0.5), randf_range(0.2, 1.9), randf_range(-0.5, 0.5)), FUEGO, 1, 1.5, 0.4, 0.4),
		"on_tick": func(_a):
			if not alive(C):
				return
			var p := pos(C)
			p.y = 0
			for x in foes(C):
				if hd(pos(x), p) < 3.6:
					hurt(C, x, 9.0, {"noUlt": true})
					burn(x, 2.0, 7.0)
			if st["lp"] == null or hd(st["lp"], p) > 1.4:
				st["lp"] = p
				var fp := p
				game.abil.add_area({"dur": 3.0, "tick": 0.5,
					"on_update": func(_b, _dt2):
						if randf() < 0.5:
							emit(Vector3(fp.x + randf_range(-0.8, 0.8), 0.15, fp.z + randf_range(-0.8, 0.8)), FUEGO, 1, 1.0, 0.5, 0.35),
					"on_tick": func(_b):
						for x in foes(C):
							if hd(pos(x), fp) < 1.4:
								hurt(C, x, 5.0, {"dot": true, "noUlt": true})
								burn(x, 2.0, 5.0)})})
	game.abil.later(5.0, func():
		if not alive(C):
			return
		var p := pos(C)
		p.y = 0
		Fx.sphere(game, p + Vector3(0, 1, 0), FUEGO, 0.5, 6.0, 0.45, 0.6)
		Fx.ring(game, p, FUEGO, 0.5, 6.5, 0.5)
		emit(p + Vector3(0, 1, 0), FUEGO, 60, 10.0, 0.6, 0.5)
		for x in foes(C):
			if hd(pos(x), p) < 6.2:
				hurt(C, x, 60.0, {"knock": game.abil.out_dir(p, pos(x)) * 10.0})
				burn(x, 3.0, 8.0)
		Sfx.play("boom")
		_shake(0.35))


func _fuego_2_1(C, t) -> void:
	var x0 = tgt(C, t, 20.0)
	var a := pos(C)
	var tp: Vector3 = pos(x0) if x0 != null else a + fwd(C) * 10.0
	tp.y = 0
	cast_fx(C, "r")
	inv(C, 1.8)
	sx_set(C, "noAtk", 1.8)
	sx_set(C, "hold", 1.8)
	var hov := Vector3(a.x + (tp.x - a.x) * 0.35, 7.0, a.z + (tp.z - a.z) * 0.35)
	var st := {"tp": tp}
	game.abil.add_area({"dur": 1.75, "on_update": func(A, _dt):
		if not alive(C):
			return
		var k: float = A["t"]
		var P: Vector3
		if k < 0.8:
			var u := k / 0.8
			P = Vector3(a.x + (hov.x - a.x) * u, 7.0 * sin(u * PI / 2.0), a.z + (hov.z - a.z) * u)
		elif k < 1.25:
			P = Vector3(hov.x, 7.0 + sin(k * 8.0) * 0.2, hov.z)
			if x0 != null and alive(x0):
				var q := pos(x0)
				st["tp"] = Vector3(q.x, 0, q.z)
			face(C, st["tp"])
		else:
			var u := minf(1.0, (k - 1.25) / 0.42)
			var tq: Vector3 = st["tp"]
			P = Vector3(hov.x + (tq.x - hov.x) * u, 7.0 * (1.0 - u * u), hov.z + (tq.z - hov.z) * u)
		set_pos(C, P)
		C.vy = 0.0
		if is_pl(C):
			C.velocity = Vector3.ZERO
		for i in 3:
			emit(P + Vector3(randf_range(-0.6, 0.6), randf_range(0.3, 2.0), randf_range(-0.6, 0.6)), FUEGO, 1, 1.5, 0.4, 0.5)})
	game.abil.later(1.76, func():
		if not alive(C):
			return
		var tq: Vector3 = st["tp"]
		set_pos(C, Vector3(tq.x, 0.05, tq.z))
		C.vy = 0.0
		Fx.sphere(game, tq + Vector3(0, 0.6, 0), FUEGO, 0.5, 7.5, 0.4, 0.6)
		Fx.ring(game, tq, FUEGO, 0.5, 8.0, 0.5)
		Fx.ring(game, tq, Color8(0xff, 0xd2, 0x7a), 0.4, 6.0, 0.4)
		emit(tq + Vector3(0, 0.5, 0), FUEGO, 70, 12.0, 0.7, 0.6)
		for x in foes(C):
			if hd(pos(x), tq) < 7.5:
				hurt(C, x, 150.0, {"lift": 5.0})
				burn(x, 4.0, 10.0)
		if is_pl(C) and game.siege:
			game.siege.area(tq, 7.5, 150.0)
		_shake(0.5)
		Sfx.play("boom"))


func _fuego_2_2(C, t) -> void:
	var tp := ahead(C, t, 14.0, 8.0)
	cast_fx(C, "r")
	var disc := _disc(6.5, Color8(0xff, 0x6a, 0x1f), 0.22)
	disc.global_position = tp + Vector3(0, 0.05, 0)
	Fx.ring(game, tp, FUEGO, 0.5, 6.5, 0.5)
	game.abil.add_area({"dur": 5.0, "tick": 0.3, "obj": disc,
		"on_update": func(_a, _dt):
			for i in 2:
				var an := randf() * TAU
				var rr := randf() * 6.5
				emit(Vector3(tp.x + sin(an) * rr, 0.2, tp.z + cos(an) * rr), FUEGO, 1, 1.5, 0.5, 0.4),
		"on_tick": func(_a):
			for x in foes(C):
				if hd(pos(x), tp) < 6.5:
					hurt(C, x, 8.0, {"noUlt": true})
					burn(x, 2.0, 6.0)
					stam(x, -7.0)
					slow(x, 0.35, 0.7)
					sx_set(x, "heat", 0.4)})


func _fuego_2_3(C, t) -> void:
	var a := pos(C)
	var tp := ahead(C, t, 16.0, 10.0)
	var mv := Vector3(tp.x - a.x, 0, tp.z - a.z).normalized()
	var st := {"p": Vector3(a.x, 0, a.z) + mv * 2.5}
	cast_fx(C, "r")
	var g := Node3D.new()
	for i in 5:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.5 + i * 0.45
		cm.bottom_radius = 0.25 + i * 0.42
		cm.height = 1.2
		var m := _mesh(cm, FUEGO if i % 2 == 0 else Color8(0xff, 0xd2, 0x7a), 0.28)
		game.remove_child(m)
		m.position.y = 0.6 + i * 1.05
		g.add_child(m)
	game.abil.add_area({"dur": 4.5, "tick": 0.25, "obj": g,
		"on_update": func(_a, dt):
			var nx: Vector3 = st["p"] + mv * 4.0 * dt
			if not game.abil.blocked_at(nx, 0.5):
				st["p"] = nx
			g.global_position = st["p"]
			var ci := 0
			for m in g.get_children():
				(m as Node3D).rotation.y += dt * (7.0 + ci * 2.0)
				ci += 1
			emit(st["p"] + Vector3(randf_range(-1, 1), randf_range(0.5, 5), randf_range(-1, 1)), FUEGO, 1, 1.5, 0.5, 0.45)
			for x in foes(C):
				var P := pos(x)
				var v := Vector3(st["p"].x - P.x, 0, st["p"].z - P.z)
				var L := v.length()
				if L < 6.0 and L > 0.6:
					set_pos(x, P + v.normalized() * dt * (3.0 if is_pl(x) else 4.5)),
		"on_tick": func(_a):
			for x in foes(C):
				if hd(pos(x), st["p"]) < 2.4:
					hurt(C, x, 11.0, {"noUlt": true})
					burn(x, 2.0, 7.0)})


# ==================================================================
# TIERRA
# ==================================================================

func _tierra_0_0(C, t) -> void:
	var a := pos(C)
	var x0 = tgt(C, t, 10.0)
	var fw := fwd(C)
	if x0 != null:
		fw = Vector3(pos(x0).x - a.x, 0, pos(x0).z - a.z).normalized()
		face(C, pos(x0))
	cast_fx(C, "q")
	var hit := []
	for i in 5:
		game.abil.later(i * 0.05, func():
			var q := a + fw * (1.8 + i * 1.6)
			q.y = 0
			Fx.spike(game, q, 1.0 + i * 0.06, TIERRA)
			for x in foes(C):
				if not hit.has(x) and hd(pos(x), q) < 1.5:
					hit.append(x)
					hurt(C, x, 36.0, {"lift": 5.5, "stun": 0.6}))


func _tierra_0_1(C, _t) -> void:
	var fw := fwd(C)
	var p := pos(C) + fw * 2.6
	p.y = 0
	var y := atan2(fw.x, fw.z)
	cast_fx(C, "q")
	_shake(0.12)
	emit(p + Vector3(0, 0.3, 0), TIERRA, 20, 4.0, 0.5, 0.35)
	var n := Vector3(cos(y), 0, -sin(y))
	var g := Node3D.new()
	game.add_child(g)
	var cols := []
	for i in range(-2, 3):
		var q := p + n * (i * 0.95)
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.05, 2.6, 0.8)
		cs.shape = bs
		body.add_child(cs)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(1.05, 2.6, 0.8)
		mi.mesh = bm
		var m := StandardMaterial3D.new()
		m.albedo_color = Color8(0x7d, 0x6a, 0x52)
		m.roughness = 1.0
		mi.material_override = m
		body.add_child(mi)
		body.position = Vector3(q.x, 1.3, q.z)
		body.rotation.y = y
		g.add_child(body)
		var c := {"x": q.x, "z": q.z, "r": 0.62, "h": 2.6}
		cols.append(c)
		if game.cam and game.cam.colliders is Array:
			(game.cam.colliders as Array).append(c)
	var st := {"hp": 170.0}
	game.abil.add_area({"dur": 7.0, "on_update": func(A, dt):
		if not is_instance_valid(g):
			A["t"] = A["dur"]
			return
		var k := minf(1.0, float(A["t"]) / 0.25)
		g.position.y = -2.6 * (1.0 - k)
		for x in foes(C):
			var at = x.get("atk")
			if at is Dictionary and not (at as Dictionary).is_empty():
				for c in cols:
					if Vector2(pos(x).x - float(c["x"]), pos(x).z - float(c["z"])).length() < 2.0:
						st["hp"] = float(st["hp"]) - 60.0 * dt
						break
		if float(st["hp"]) <= 0.0:
			A["t"] = A["dur"], "on_end": func(_A):
		if game.cam and game.cam.colliders is Array:
			for c in cols:
				(game.cam.colliders as Array).erase(c)
		emit(p + Vector3(0, 1.2, 0), TIERRA, 30, 5.0, 0.6, 0.4)
		Sfx.play("rock")
		if is_instance_valid(g):
			g.queue_free()})


func _tierra_0_2(C, _t) -> void:
	var p := pos(C)
	p.y = 0
	cast_fx(C, "q")
	_shake(0.2)
	Fx.ring(game, p, TIERRA, 0.5, 4.6, 0.4)
	for k in 6:
		var a := k / 6.0 * TAU
		Fx.spike(game, Vector3(p.x + sin(a) * 2.4, 0, p.z + cos(a) * 2.4), 0.55, TIERRA)
	emit(p + Vector3(0, 0.3, 0), TIERRA, 24, 5.0, 0.5, 0.35)
	for x in foes(C):
		if hd(pos(x), p) < 4.4:
			hurt(C, x, 22.0, {"stun": 0.8})
			sx_set(x, "noBlk", 1.2)
			tag(x, "SIN EQUILIBRIO", Color8(0xd8, 0xc0, 0x8a))


func _tierra_0_3(C, _t):
	if C.sx.has("_rk"):
		return false
	cast_fx(C, "q")
	emit(pos(C) + Vector3(0, 0.3, 0), TIERRA, 16, 3.0, 0.5, 0.3)
	var m := _rock_mesh(0.55)
	m.global_position = ctr(C) + fwd(C) * 0.75
	C.sx["_rk"] = m
	sx_set(C, "rock", 3.0)


func _tierra_1_0(C, _t) -> void:
	sx_set(C, "coraza", 6.0)
	cast_fx(C, "e")
	emit(ctr(C), TIERRA, 24, 3.0, 0.5, 0.3)


func _tierra_1_1(C, t):
	var x = tgt(C, t, 11.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "e")
	face(C, pos(x))
	var p := pos(x)
	p.y = 0
	Fx.ring(game, p, Color8(0x6b, 0x5a, 0x46), 0.4, 2.0, 0.6)
	emit(p + Vector3(0, 0.2, 0), TIERRA, 16, 3.0, 0.5, 0.3)
	root(x, 1.8)
	hurt(C, x, 15.0)
	_sink(x, 1.8)
	tag(x, "HUNDIDO", Color8(0xd8, 0xc0, 0x8a))
	game.abil.later(1.8, func():
		if alive(x):
			slow(x, 1.5, 0.6))


func _sink(x, t: float) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = 0.9
	cm.bottom_radius = 1.2
	cm.height = 0.5
	var mi := MeshInstance3D.new()
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color8(0x6b, 0x5a, 0x46)
	m.roughness = 1.0
	mi.material_override = m
	game.add_child(mi)
	var p := pos(x)
	mi.global_position = Vector3(p.x, 0.25, p.z)
	game.abil.later(t, func():
		if is_instance_valid(mi):
			mi.queue_free())


func _tierra_1_2(C, _t) -> void:
	sx_set(C, "firm", 5.0)
	cast_fx(C, "e")
	Fx.ring(game, pos(C), Color8(0xd8, 0xc0, 0x8a), 0.3, 2.2, 0.35)


func _tierra_1_3(C, _t) -> void:
	sx_set(C, "stoneW", 6.0)
	cast_fx(C, "e")
	emit(_hand(C), TIERRA, 20, 3.0, 0.4, 0.25)


func _tierra_2_0(C, _t) -> void:
	cast_fx(C, "r")
	for i in 3:
		game.abil.later(i * 0.7, func():
			if not alive(C):
				return
			var p := pos(C)
			p.y = 0
			Fx.ring(game, p, TIERRA, 1.0, 12.0, 0.6)
			Sfx.play("quake")
			_shake(0.25)
			for k in 8:
				var a := randf() * TAU
				var rr := randf_range(2.5, 11.0)
				var q := Vector3(p.x + sin(a) * rr, 0, p.z + cos(a) * rr)
				if not game.abil.blocked_at(q, 0.1):
					Fx.spike(game, q, randf_range(0.8, 1.3), TIERRA)
			for x in foes(C):
				if hd(pos(x), p) < 11.5 and pos(x).y < 1.0:
					hurt(C, x, 45.0, {"stun": 0.6, "lift": 3.0})
					slow(x, 2.0, 0.55)
			if is_pl(C) and game.siege:
				game.siege.area(p, 11.5, 45.0))


func _tierra_2_1(C, t) -> void:
	var a := pos(C)
	var x0 = tgt(C, t, 12.0)
	var fw := fwd(C)
	if x0 != null:
		fw = Vector3(pos(x0).x - a.x, 0, pos(x0).z - a.z).normalized()
		face(C, pos(x0))
	cast_fx(C, "r")
	Sfx.play("quake")
	_shake(0.2)
	emit(Vector3(a.x, 0.3, a.z), TIERRA, 30, 6.0, 0.6, 0.4)
	for i in 10:
		game.abil.later(0.15 + i * 0.08, func():
			var an := randf_range(-0.6, 0.6)
			var rr := randf_range(3.0, 10.5)
			var cs := cos(an)
			var sn := sin(an)
			var d := Vector3(fw.x * cs - fw.z * sn, 0, fw.x * sn + fw.z * cs)
			var q := a + d * rr
			q.y = 0
			var m := _rock_mesh(randf_range(0.35, 0.6))
			var st := Vector3(a.x, 1.5, a.z)
			_fx_obj(m, 0.35, func(o: Node3D, k: float, _dt):
				o.global_position = st.lerp(q, k) + Vector3(0, sin(k * PI) * 2.5, 0)
				o.rotation.x += 0.3, func():
				emit(q + Vector3(0, 0.3, 0), TIERRA, 12, 4.0, 0.4, 0.3)
				for x in foes(C):
					if hd(pos(x), q) < 1.8:
						hurt(C, x, 28.0, {"stun": 0.3, "noUlt": true})
				if randf() < 0.4:
					Sfx.play("rock", -6.0)))


func _tierra_2_2(C, t):
	var x = tgt(C, t, 13.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "r")
	face(C, pos(x))
	stun(x, 2.5)
	root(x, 2.5)
	var p := pos(x)
	var g := Node3D.new()
	game.add_child(g)
	g.global_position = Vector3(p.x, 0, p.z)
	for i in 7:
		var m := _rock_mesh(randf_range(0.6, 0.9))
		game.remove_child(m)
		var a := i / 7.0 * TAU
		m.position = Vector3(sin(a) * 0.75, randf_range(0.4, 1.9), cos(a) * 0.75)
		g.add_child(m)
	tag(x, "PRISIÓN", Color8(0xd8, 0xc0, 0x8a))
	_shake(0.2)
	_fx_obj(g, 2.5, func(o: Node3D, k: float, _dt):
		o.scale = Vector3.ONE * minf(1.0, k * 8.0), func():
		if alive(x):
			emit(pos(x) + Vector3(0, 1, 0), TIERRA, 30, 6.0, 0.6, 0.4)
			hurt(C, x, 120.0, {"knock": game.abil.out_dir(pos(C), pos(x)) * 8.0})
		Sfx.play("rock"))


func _tierra_2_3(C, t):
	var x = tgt(C, t, 10.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "r")
	face(C, pos(x))
	inv(C, 2.4)
	root(x, 2.6)
	stun(x, 2.6)
	_sink(x, 2.6)
	tag(x, "HUNDIDO", Color8(0xd8, 0xc0, 0x8a))
	Sfx.play("quake")
	_shake(0.25)
	var a := pos(C)
	var m := _rock_mesh(1.4)
	m.global_position = Vector3(a.x, -1, a.z)
	var top := Vector3(a.x, 4.5, a.z)
	_fx_obj(m, 1.2, func(o: Node3D, k: float, _dt):
		o.global_position = Vector3(a.x, -1, a.z).lerp(top, minf(1.0, k * 1.6))
		o.rotation.y += 0.05, func():
		var q := pos(x)
		var m2 := _rock_mesh(1.4)
		m2.global_position = top
		_fx_obj(m2, 0.45, func(o: Node3D, k: float, _dt):
			o.global_position = top.lerp(Vector3(q.x, 1, q.z), k) + Vector3(0, sin(k * PI) * 2.0, 0)
			o.rotation.x += 0.2, func():
			emit(Vector3(q.x, 1, q.z), TIERRA, 50, 8.0, 0.7, 0.5)
			_shake(0.45)
			Sfx.play("boom")
			if alive(x):
				hurt(C, x, 140.0, {"stun": 0.6})))


# ==================================================================
# AIRE
# ==================================================================

func _aire_0_0(C, _t) -> void:
	cast_fx(C, "q")
	emit(ctr(C) + fwd(C) * 1.5, AIRC, 40, 12.0, 0.45, 0.3)
	_cone(C, 7.5, 0.6, func(x, v: Vector3, _d):
		hurt(C, x, 30.0)
		knock(x, v.normalized() * 13.0, 2.0))


func _aire_0_1(C, t) -> void:
	var a := pos(C)
	var tp := ahead(C, t, 10.0, 7.0)
	var v := Vector3(tp.x - a.x, 0, tp.z - a.z)
	var L := clampf(v.length(), 3.0, 9.0)
	launch(C, v.normalized() * (L / 0.8), 12.0, 0.8)
	Fx.ring(game, Vector3(a.x, 0, a.z), AIRC, 0.3, 3.0, 0.35)
	emit(Vector3(a.x, 0.3, a.z), AIRC, 20, 5.0, 0.5, 0.35)
	game.abil.later(0.85, func():
		if not alive(C):
			return
		var p := pos(C)
		p.y = 0
		Fx.ring(game, p, AIRC, 0.4, 3.5, 0.4)
		for x in foes(C):
			if hd(pos(x), p) < 3.4:
				hurt(C, x, 22.0)
				knock(x, game.abil.out_dir(p, pos(x)) * 9.0, 2.0)
		Sfx.play("wind"))


func _aire_0_2(C, t) -> void:
	var tp := ahead(C, t, 9.0, 6.0)
	cast_fx(C, "q")
	var b := _mesh(SphereMesh.new(), AIRC, 0.35)
	b.global_position = tp + Vector3(0, 1, 0)
	b.scale = Vector3.ONE * 0.3
	_fx_obj(b, 0.35, func(o: Node3D, k: float, _dt):
		o.scale = Vector3.ONE * (0.3 + k * 0.5), func():
		Fx.sphere(game, tp + Vector3(0, 1, 0), AIRC, 0.4, 3.4, 0.3, 0.5)
		Fx.ring(game, tp, AIRC, 0.4, 3.6, 0.35)
		emit(tp + Vector3(0, 1, 0), AIRC, 30, 7.0, 0.5, 0.35)
		Sfx.play("boom")
		for x in foes(C):
			if hd(pos(x), tp) < 3.3:
				hurt(C, x, 30.0, {"stun": 1.0})
				knock(x, game.abil.out_dir(tp, pos(x)) * 8.0, 4.0)
				tag(x, "DERRIBADO", AIRC))


func _aire_0_3(C, _t) -> void:
	cast_fx(C, "q")
	Sfx.play("boom")
	var h := ctr(C)
	var fw := fwd(C)
	for i in 3:
		game.abil.later(i * 0.06, func(): Fx.ring(game, h + fw * (1.5 + i * 2.0), AIRC, 0.3, 1.6 + i * 0.8, 0.3))
	_cone(C, 8.0, 0.55, func(x, _v, _d):
		hurt(C, x, 14.0, {"stun": 1.2})
		stun(x, 1.2)
		sx_set(x, "vuln", 1.2)
		tag(x, "ATURDIDO", AIRC))


func _aire_1_0(C, t):
	var x = tgt(C, t, 13.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "e")
	face(C, pos(x))
	var a := pos(C)
	var q := pos(x)
	var d := hd(a, q)
	var dir := Vector3(q.x - a.x, 0, q.z - a.z).normalized()
	var pull := d > 5.5
	Fx.bolt(game, ctr(C), ctr(x), AIRC, 0.12, 0.25)
	knock(x, dir * (-minf(16.0, d * 1.6) if pull else 14.0), 1.5)
	hurt(C, x, 12.0)
	tag(x, "ATRAÍDO" if pull else "EMPUJADO", AIRC)


func _aire_1_1(C, _t) -> void:
	sx_set(C, "windSh", 3.0)
	cast_fx(C, "e")
	Fx.sphere(game, ctr(C), AIRC, 0.5, 1.6, 0.3, 0.4)


func _aire_1_2(C, t):
	var x = tgt(C, t, 11.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "e")
	face(C, pos(x))
	sx_set(x, "asfix", 3.0)
	blind(x, 3.0)
	sx_set(x, "noRegen", 3.0)
	tag(x, "ASFIXIA", AIRC)
	var b := _mesh(SphereMesh.new(), AIRC, 0.28)
	b.scale = Vector3.ONE * 0.55
	_fx_obj(b, 3.0, func(o: Node3D, _k, _dt):
		if not alive(x):
			o.visible = false
			return
		o.global_position = ctr(x) + Vector3(0, 0.55, 0)
		o.rotation.y += 0.1)
	game.abil.add_area({"dur": 3.0, "tick": 0.5, "on_tick": func(_a):
		if alive(x):
			hurt(C, x, 8.0, {"dot": true, "noUlt": true})})


func _aire_1_3(C, t):
	var x = tgt(C, t, 10.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "e")
	face(C, pos(x))
	var q := pos(x)
	Fx.ring(game, Vector3(q.x, 0, q.z), AIRC, 0.3, 1.8, 0.35)
	emit(Vector3(q.x, 0.3, q.z), AIRC, 20, 4.0, 0.4, 0.3)
	knock(x, Vector3.ZERO, 7.0)
	sx_set(x, "noBlk", 1.4)
	hurt(C, x, 18.0)
	tag(x, "EN EL AIRE", AIRC)


func _aire_2_0(C, _t) -> void:
	var c0 := pos(C)
	c0.y = 0
	cast_fx(C, "r")
	Fx.ring(game, c0, AIRC, 1.0, 13.0, 0.6)
	var tg := []
	for x in foes(C):
		if hd(pos(x), c0) < 13.0:
			tg.append(x)
			hurt(C, x, 45.0)
			knock(x, Vector3.ZERO, 9.0)
	var g := Node3D.new()
	for i in 4:
		var cm := CylinderMesh.new()
		cm.top_radius = 3.0 + i * 2.0
		cm.bottom_radius = 2.5 + i * 2.0
		cm.height = 1.0
		var m := _mesh(cm, AIRC, 0.12)
		game.remove_child(m)
		m.position.y = 1.0 + i * 2.0
		g.add_child(m)
	game.add_child(g)
	g.global_position = c0
	_fx_obj(g, 1.3, func(o: Node3D, _k, dt):
		var ci := 0
		for m in o.get_children():
			(m as Node3D).rotation.y += dt * (4.0 + ci)
			ci += 1)
	game.abil.later(1.25, func():
		for x in tg:
			if alive(x):
				hurt(C, x, 70.0, {"stun": 0.7})
		if alive(C) and hd(pos(C), c0) < 4.5:
			self_hurt(C, 40.0)
			tag(C, "ATRAPADO EN LA TEMPESTAD", Color8(0xff, 0x90, 0x90))
		_shake(0.3)
		Sfx.play("boom")
		Fx.ring(game, c0, AIRC, 1.0, 13.0, 0.5))


func _aire_2_1(C, t) -> void:
	var tp := ahead(C, t, 10.0, 6.0)
	cast_fx(C, "r")
	root(C, 1.8)
	sx_set(C, "noAtk", 1.8)
	sx_set(C, "hold", 1.8)
	var cm := CylinderMesh.new()
	cm.top_radius = 4.5
	cm.bottom_radius = 4.5
	cm.height = 0.6
	var wall := _mesh(cm, AIRC, 0.25)
	game.remove_child(wall)
	wall.position = tp + Vector3(0, 6, 0)
	game.abil.add_area({"dur": 1.8, "tick": 0.25, "obj": wall,
		"on_update": func(A, _dt):
			if alive(C):
				var P := pos(C)
				P.y = minf(3.0, float(A["t"]) * 6.0)
				set_pos(C, P)
				C.vy = 0.0
			wall.global_position.y = maxf(0.3, 6.0 - float(A["t"]) * 5.0)
			if randf() < 0.8:
				emit(Vector3(tp.x + randf_range(-4, 4), wall.global_position.y, tp.z + randf_range(-4, 4)), AIRC, 1, 2.0, 0.3, 0.3),
		"on_tick": func(_a):
			for x in foes(C):
				if hd(pos(x), tp) < 4.5:
					root(x, 0.3)
					hurt(C, x, 15.0, {"noUlt": true}),
		"on_end": func(_a):
			_shake(0.3)
			Sfx.play("boom")
			Fx.ring(game, tp, AIRC, 0.5, 5.0, 0.4)
			for x in foes(C):
				if hd(pos(x), tp) < 4.6:
					stun(x, 1.0)
					tag(x, "APLASTADO", AIRC)})


func _aire_2_2(C, t) -> void:
	var tp := ahead(C, t, 10.0, 6.0)
	cast_fx(C, "r")
	var g := Node3D.new()
	for i in 4:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.5 + i * 0.5
		cm.bottom_radius = 0.3 + i * 0.45
		cm.height = 1.2
		var m := _mesh(cm, AIRC, 0.25)
		game.remove_child(m)
		m.position.y = 0.6 + i * 1.1
		g.add_child(m)
	g.position = tp
	game.abil.add_area({"dur": 4.0, "tick": 0.25, "obj": g,
		"on_update": func(_a, dt):
			var ci := 0
			for m in g.get_children():
				(m as Node3D).rotation.y += dt * (8.0 + ci * 2.0)
				ci += 1
			for x in foes(C):
				var P := pos(x)
				var v := Vector3(tp.x - P.x, 0, tp.z - P.z)
				var L := v.length()
				if L < 7.0 and L > 0.5:
					set_pos(x, P + v.normalized() * dt * (3.2 if is_pl(x) else 4.5))
			if randf() < 0.7:
				var a := randf() * TAU
				emit(Vector3(tp.x + sin(a) * 2.0, randf_range(0.5, 3.5), tp.z + cos(a) * 2.0), AIRC, 1, 2.0, 0.3, 0.2),
		"on_tick": func(_a):
			for x in foes(C):
				if hd(pos(x), tp) < 2.6:
					hurt(C, x, 10.0, {"noUlt": true})})


func _aire_2_3(C, t) -> void:
	var a := pos(C)
	var x0 = tgt(C, t, 20.0)
	var fw := fwd(C)
	if x0 != null:
		fw = Vector3(pos(x0).x - a.x, 0, pos(x0).z - a.z).normalized()
		face(C, pos(x0))
	cast_fx(C, "r")
	var end := a + fw * 22.0
	end.y = 0
	var i := 0.0
	while i <= 22.0:
		var q := a + fw * i
		game.abil.later(i * 0.012, func(): emit(Vector3(q.x, randf_range(0.5, 2.5), q.z), AIRC, 4, 6.0, 0.4, 0.3))
		i += 1.5
	for x in foes(C):
		var P := pos(x)
		if game.abil.seg_dist(Vector3(P.x, 0, P.z), Vector3(a.x, 0, a.z), Vector3(end.x, 0, end.z)) < 2.4:
			hurt(C, x, 90.0)
			knock(x, fw * 22.0, 3.0)
			game.abil.later(0.6, func():
				if alive(x):
					stun(x, 0.8)
					tag(x, "ESTRELLADO", AIRC))
	if is_pl(C) and game.siege:
		for k in 8:
			game.siege.area(a + fw * (k * 2.75), 2.4, 90.0)
	_shake(0.25)


# ==================================================================
# LUZ
# ==================================================================

func _luz_0_0(C, t) -> void:
	var from := _hand(C)
	var x0 = tgt(C, t, 24.0)
	cast_fx(C, "q")
	_beam(C, from, _aim(C, from, x0), 24.0, 1.1, 40.0, LUZC)


func _luz_0_1(C, _t) -> void:
	cast_fx(C, "q")
	var h := ctr(C)
	Fx.sphere(game, h, Color.WHITE, 0.4, 4.0, 0.25, 0.8)
	Fx.flash(game, h, Color.WHITE, 8.0, 16.0, 0.25)
	_cone(C, 8.0, 0.3, func(x, _v, _d):
		blind(x, 2.5)
		hurt(C, x, 8.0)
		tag(x, "CEGADO", LUZC))


func _luz_0_2(C, _t) -> void:
	cast_fx(C, "q")
	for i in 2:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.35
		cm.bottom_radius = 0.35
		cm.height = 1.8
		var m := _mesh(cm, LUZC, 0.45)
		var side := 1.0 if i == 1 else -1.0
		_fx_obj(m, 2.2 + i * 0.35, func(o: Node3D, _k, _dt):
			if not alive(C):
				return
			var P := pos(C)
			var y: float = C.yaw
			o.global_position = Vector3(P.x + cos(y) * 1.4 * side, P.y + 1.0, P.z - sin(y) * 1.4 * side)
			if randf() < 0.3:
				emit(o.global_position, LUZC, 1, 1.0, 0.3, 0.2), func():
			var q := m.global_position if is_instance_valid(m) else ctr(C)
			Fx.sphere(game, q, Color.WHITE, 0.3, 3.4, 0.25, 0.7)
			Fx.flash(game, q, Color.WHITE, 6.0, 12.0, 0.2)
			Sfx.play("light", -4.0)
			for x in foes(C):
				if ctr(x).distance_to(q) < 3.6:
					blind(x, 2.0)
					hurt(C, x, 15.0)
					tag(x, "CEGADO", LUZC))


func _luz_0_3(C, t):
	var x = tgt(C, t, 16.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "q")
	face(C, pos(x))
	var p := pos(x)
	p.y = 0
	var disc := _disc(0.6, LUZC, 0.3)
	disc.global_position = p + Vector3(0, 0.06, 0)
	game.abil.add_area({"dur": 3.0, "tick": 0.3, "obj": disc,
		"on_update": func(A, _dt):
			var rr := 0.6 + float(A["t"]) * 0.9
			disc.scale = Vector3(rr, 1, rr)
			if randf() < 0.6:
				var a := randf() * TAU
				emit(Vector3(p.x + sin(a) * rr * randf(), 0.1, p.z + cos(a) * rr * randf()), LUZC, 1, 1.5, 0.4, 0.2),
		"on_tick": func(A):
			var rr := 0.6 + float(A["t"]) * 0.9
			for y in foes(C):
				if hd(pos(y), p) < rr + 0.4:
					hurt(C, y, 8.0, {"dot": true, "noUlt": true})
					burn(y, 1.0, 4.0)})


func _luz_1_0(C, _t) -> void:
	cast_fx(C, "e")
	heal(C, float(C.max_hp) * 0.14)
	Fx.ring(game, pos(C), Color8(0x7d, 0xff, 0x9e), 0.3, 2.5, 0.4)
	emit(ctr(C), Color8(0x7d, 0xff, 0x9e), 24, 3.0, 0.5, 0.25)


func _luz_1_1(C, _t) -> void:
	cast_fx(C, "e")
	inv(C, 1.6)
	sx_set(C, "glow", 1.6)
	Fx.flash(game, ctr(C), Color.WHITE, 6.0, 10.0, 0.3)


func _luz_1_2(C, _t) -> void:
	cast_fx(C, "e")
	sx_set(C, "mirage", 3.0)
	emit(ctr(C), LUZC, 24, 3.0, 0.5, 0.25)


func _luz_1_3(C, t) -> void:
	cast_fx(C, "e")
	sx_set(C, "noAtk", 3.0)
	slow(C, 3.0, 0.6)
	var st := {"foc": null}
	game.abil.add_area({"dur": 3.0, "tick": 0.2,
		"on_update": func(_a, _dt):
			if not alive(C):
				return
			var x = tgt(C, null, 18.0) if is_pl(C) else (t if t != null and alive(t) and hd(pos(t), pos(C)) < 18.0 else null)
			st["foc"] = x
			if x != null:
				if not is_pl(C):
					face(C, pos(x))
				if randf() < 0.8:
					Fx.bolt(game, ctr(C) + Vector3(0, 0.5, 0), ctr(x), LUZC, 0.05, 0.06),
		"on_tick": func(_a):
			var foc = st["foc"]
			if foc != null and alive(foc):
				hurt(C, foc, 7.0, {"dot": true, "noUlt": true})
				burn(foc, 1.0, 3.0)
				emit(ctr(foc), LUZC, 4, 2.0, 0.3, 0.2)})


func _luz_2_0(C, _t) -> void:
	cast_fx(C, "r")
	var c0 := pos(C)
	c0.y = 0
	var disc := _disc(9.0, LUZC, 0.2)
	disc.global_position = c0 + Vector3(0, 0.06, 0)
	Fx.ring(game, c0, LUZC, 1.0, 9.0, 0.5)
	game.abil.add_area({"dur": 5.0, "tick": 0.5, "obj": disc,
		"on_update": func(_a, _dt):
			if randf() < 0.8:
				var a := randf() * TAU
				var rr := randf() * 9.0
				emit(Vector3(c0.x + sin(a) * rr, 0.2, c0.z + cos(a) * rr), LUZC, 1, 1.0, 0.6, 0.25),
		"on_tick": func(_a):
			for a in allies(C):
				if hd(pos(a), c0) < 9.0:
					heal(a, float(a.max_hp) * 0.025)
			for x in foes(C):
				if hd(pos(x), c0) < 9.0:
					hurt(C, x, 6.0, {"dot": true, "noUlt": true})
					blind(x, 0.6)})


func _luz_2_1(C, t):
	var x = tgt(C, t, 13.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "r")
	face(C, pos(x))
	var p := pos(x)
	p.y = 0
	root(x, 3.0)
	tag(x, "PRISMA", LUZC)
	var g := Node3D.new()
	for i in 4:
		var a := i / 4.0 * TAU + 0.4
		var qm := QuadMesh.new()
		qm.size = Vector2(1.6, 2.6)
		var m := _mesh(qm, Color(1, 1, 1), 0.35)
		game.remove_child(m)
		(m.material_override as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
		m.position = Vector3(sin(a) * 1.4, 1.3, cos(a) * 1.4)
		m.rotation.y = a
		g.add_child(m)
	g.position = p
	game.abil.add_area({"dur": 3.0, "tick": 0.3, "obj": g,
		"on_update": func(_a, _dt):
			g.rotation.y += 0.02
			if randf() < 0.7:
				var a1 := randf() * TAU
				var a2 := a1 + randf_range(1.5, 3.0)
				Fx.bolt(game, Vector3(p.x + sin(a1) * 1.4, randf_range(0.5, 2.2), p.z + cos(a1) * 1.4), Vector3(p.x + sin(a2) * 1.4, randf_range(0.5, 2.2), p.z + cos(a2) * 1.4), LUZC, 0.05, 0.08),
		"on_tick": func(_a):
			if alive(x):
				hurt(C, x, 15.0, {"dot": true, "noUlt": true})
				blind(x, 0.5)})


func _luz_2_2(C, _t) -> void:
	cast_fx(C, "r")
	sx_set(C, "glow", 6.0)
	Fx.flash(game, ctr(C), Color.WHITE, 8.0, 20.0, 0.4)
	game.abil.add_area({"dur": 6.0, "tick": 0.25, "on_tick": func(_a):
		if not alive(C):
			return
		var P := pos(C)
		for x in foes(C):
			var q := pos(x)
			if hd(q, P) > 22.0:
				continue
			var fw: Vector3 = game.abil.cam_flat() if is_pl(x) else Vector3(sin(x.yaw), 0, cos(x.yaw))
			var v := Vector3(P.x - q.x, 0, P.z - q.z).normalized()
			if fw.dot(v) > 0.55:
				blind(x, 0.6)
				if randf() < 0.2:
					tag(x, "CEGADO", LUZC)})


func _luz_2_3(C, t) -> void:
	var x0 = tgt(C, t, 30.0)
	if x0 != null:
		face(C, pos(x0))
	cast_fx(C, "r")
	root(C, 2.3)
	sx_set(C, "noAtk", 2.3)
	sx_set(C, "glow", 2.0)
	var orb := _mesh(SphereMesh.new(), Color.WHITE, 0.8)
	_fx_obj(orb, 2.0, func(o: Node3D, k: float, _dt):
		o.global_position = _hand(C)
		o.scale = Vector3.ONE * (0.15 + k * 0.6)
		if randf() < 0.8:
			emit(o.global_position, Color.WHITE, 2, 2.0, 0.3, 0.2), func():
		if not alive(C):
			return
		var from := _hand(C)
		var x = null if is_pl(C) else (x0 if x0 != null and alive(x0) else null)
		_beam(C, from, _aim(C, from, x), 32.0, 3.2, 180.0, Color.WHITE)
		if is_pl(C) and game.siege:
			var d := _aim(C, from, x)
			for k in 10:
				game.siege.area(from + d * (k * 3.2), 1.8, 180.0)
		_shake(0.4)
		Sfx.play("boom"))


# ==================================================================
# OSCURIDAD
# ==================================================================

func _oscuridad_0_0(C, t) -> void:
	if is_pl(C):
		game.abil._oscuridad_q()
		return
	var from := ctr(C) + Vector3(0, 0.3, 0) + fwd(C) * 0.5
	var x = t if t != null else game.player
	_bot_orb(C, from, x, OSC, 18.0, 0.5, 4.0, func(_p): pass, func(y):
		hurt(C, y, 44.0)
		poison(y, 3.0)
		C.hp = minf(C.max_hp, C.hp + 22.0))
	Sfx.play("dark")


func _oscuridad_0_1(C, t):
	var x = tgt(C, t, 13.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "q")
	face(C, pos(x))
	var a := pos(C)
	var q := pos(x)
	var dir := Vector3(a.x - q.x, 0, a.z - q.z).normalized()
	Fx.bolt(game, ctr(C), ctr(x), OSC, 0.2, 0.35)
	var dest := Vector3(a.x - dir.x * 1.6, q.y, a.z - dir.z * 1.6)
	if not game.abil.blocked_at(dest, 0.45):
		set_pos(x, dest)
	stun(x, 0.5)
	hurt(C, x, 15.0)
	poison(x, 2.0)
	tag(x, "ATRAPADO", Color8(0xc5, 0x8c, 0xff))


func _oscuridad_0_2(C, t):
	var x = tgt(C, t, 10.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "q")
	face(C, pos(x))
	sx_set(x, "tether", 4.0)
	x.sx["_tt"] = C
	hurt(C, x, 10.0)
	tag(x, "ENCADENADO", Color8(0xc5, 0x8c, 0xff))


func _oscuridad_0_3(C, t):
	var x = tgt(C, t, 13.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "q")
	face(C, pos(x))
	var q := pos(x)
	Fx.spike(game, Vector3(q.x, 0, q.z), 0.5, OSC)
	root(x, 1.5)
	hurt(C, x, 12.0)
	tag(x, "SOMBRA ANCLADA", Color8(0xc5, 0x8c, 0xff))
	emit(Vector3(q.x, 0.1, q.z), OSC, 16, 2.0, 0.5, 0.3)


func _oscuridad_1_0(C, _t) -> void:
	cast_fx(C, "e")
	sx_set(C, "velo", 3.0)
	sx_set(C, "haste", 3.0)
	emit(ctr(C), Color8(0x20, 0x10, 0x30), 24, 3.0, 0.5, 0.35)


func _oscuridad_1_1(C, t):
	var x = tgt(C, t, 11.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "e")
	face(C, pos(x))
	slow(x, 3.0, 0.5)
	sx_set(x, "noJump", 3.0)
	sx_set(x, "noDash", 3.0)
	hurt(C, x, 10.0)
	tag(x, "PESADO", Color8(0xc5, 0x8c, 0xff))
	emit(pos(x) + Vector3(0, 0.2, 0), OSC, 16, 2.0, 0.5, 0.3)


func _oscuridad_1_2(C, t):
	var x = tgt(C, t, 9.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "e")
	face(C, pos(x))
	sx_set(x, "fear", 1.5)
	sx_set(x, "noAtk", 1.5)
	x.sx["_ff"] = pos(C)
	tag(x, "MIEDO", Color8(0xc5, 0x8c, 0xff))
	if is_pl(x) and game.hud and game.hud.has_method("scare"):
		game.hud.scare()


func _oscuridad_1_3(C, _t) -> void:
	cast_fx(C, "e")
	var a := pos(C)
	var fw := fwd(C)
	for i in range(1, 5):
		game.abil.later(i * 0.03, func(): emit(Vector3(a.x + fw.x * i, 0.15, a.z + fw.z * i), OSC, 4, 2.0, 0.4, 0.35))
	_cone(C, 4.8, 0.5, func(x, _v, _d):
		hurt(C, x, 32.0)
		poison(x, 3.0))


func _oscuridad_2_0(C, t) -> void:
	var tp := ahead(C, t, 12.0, 7.0)
	cast_fx(C, "r")
	var disc := _disc(7.0, Color8(0x10, 0x04, 0x18), 0.6)
	(disc.material_override as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	disc.global_position = tp + Vector3(0, 0.05, 0)
	game.abil.add_area({"dur": 3.5, "tick": 0.3, "obj": disc,
		"on_update": func(_a, dt):
			for x in foes(C):
				var P := pos(x)
				var v := Vector3(tp.x - P.x, 0, tp.z - P.z)
				var L := v.length()
				if L < 7.0 and L > 0.4:
					set_pos(x, P + v.normalized() * dt * (3.5 if is_pl(x) else 5.0))
			if randf() < 0.8:
				var a := randf() * TAU
				var rr := randf() * 7.0
				emit(Vector3(tp.x + sin(a) * rr, 0.1, tp.z + cos(a) * rr), OSC, 1, 1.0, 0.5, 0.3),
		"on_tick": func(_a):
			for x in foes(C):
				if hd(pos(x), tp) < 7.0:
					hurt(C, x, 9.0, {"noUlt": true})
					poison(x, 1.0),
		"on_end": func(_a):
			for x in foes(C):
				if hd(pos(x), tp) < 2.5:
					root(x, 1.0)})


func _oscuridad_2_1(C, _t) -> void:
	cast_fx(C, "r")
	var P := pos(C)
	Fx.sphere(game, ctr(C), Color8(0x05, 0x00, 0x0a), 0.5, 10.0, 0.6, 0.5)
	for x in foes(C):
		if hd(pos(x), P) < 22.0:
			sx_set(x, "dark", 4.0)
			blind(x, 4.0)
			sx_set(x, "noBlk", 4.0)
			sx_set(x, "noDash", 4.0)
			tag(x, "ECLIPSE", Color8(0xc5, 0x8c, 0xff))


func _oscuridad_2_2(C, _t) -> void:
	cast_fx(C, "r")
	sx_set(C, "legion", 6.0)
	emit(ctr(C), OSC, 30, 3.0, 0.6, 0.35)


func _oscuridad_2_3(C, t):
	var x = tgt(C, t, 12.0)
	if x == null:
		return whiff(C)
	cast_fx(C, "r")
	face(C, pos(x))
	sx_set(x, "devour", 6.0)
	tag(x, "DEVORADO", Color8(0xc5, 0x8c, 0xff))
	emit(pos(x) + Vector3(0, 0.2, 0), OSC, 24, 2.0, 0.6, 0.35)
