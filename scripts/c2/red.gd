class_name C2Red
extends RefCounted
## Combate nuevo en linea. Cada jugador manda lo que hace su luchador y los demas
## lo repiten en su juego con el mismo codigo, asi todos ven y oyen lo mismo:
## - cada accion (ataque, patada, salto, esquive, guardia, habilidades, modo C,
##   ulti) va con su posicion y su semilla de azar, y se repite igual en el otro lado
## - cada animacion nueva va como evento, y el estado (posicion, vida, animacion,
##   efectos) va en cada envio para corregir cualquier diferencia
## - el dano a un luchador lo decide solo su dueno (el que lo controla); en el otro
##   juego los golpes contra el se ven (chispas, sonidos) pero no le cambian nada

const MALOS := ["hit", "stun", "broken", "aire", "down", "parried"]
const SX_VAL := ["slowK"]

var C
var net
var mun := {}          # jugador -> su luchador en este juego
var _sin_atk := {}


func _init(c, n) -> void:
	C = c
	net = n
	C.P.m.red_cb = _anim


func activo() -> bool:
	return net != null and net.connected() and net.in_game


## Luchador que maneja otro jugador
func registrar(pid: String, f) -> void:
	f.red = pid
	f.m.red_bloq = true
	f.bot = false
	mun[pid] = f


func de(pid: String):
	var f = mun.get(pid)
	return f if f != null and is_instance_valid(f) else null


# ------------------------------------------------------------------ lo tuyo
func accion(f, n: String, a: Array, s: int) -> void:
	if not activo() or f != C.P:
		return
	var p: Vector3 = f.position
	net.ev({"c2": "x", "n": n, "a": a, "s": s, "p": [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)], "y": snappedf(f.yaw, 0.0001)})


func _anim(n: String, fade: float, speed: float, reset: bool) -> void:
	if not activo():
		return
	net.ev({"c2": "a", "n": n, "f": snappedf(fade, 0.01), "v": snappedf(speed, 0.001), "r": 1 if reset else 0})


## Estado de tu luchador (va en cada envio)
func estado() -> Dictionary:
	var f = C.P
	if f == null or not is_instance_valid(f):
		return {}
	var p: Vector3 = f.position
	var mv = null
	if f.mov != null:
		mv = [snappedf(f.mov.x, 0.01), snappedf(f.mov.z, 0.01)]
	var sx := {}
	for k in f.sx:
		var v := float(f.sx[k])
		if k in SX_VAL:
			sx[k] = snappedf(v, 0.001)
		elif v > C.t_now:
			sx[k] = snappedf(v - C.t_now, 0.01)
	var dot = null
	if f.dot != null and float(f.dot.get("hasta", 0.0)) > C.t_now:
		dot = [snappedf(float(f.dot["hasta"]) - C.t_now, 0.01), snappedf(float(f.dot["dps"]), 0.01), (f.dot["c"] as Color).to_html(false)]
	var m: C2Modelo = f.m
	var o := {
		"el": f.el, "k": f.kit,
		"p": [snappedf(p.x, 0.001), snappedf(p.y, 0.001), snappedf(p.z, 0.001)], "y": snappedf(f.yaw, 0.0001),
		"mv": mv, "mo": 1 if f.moving else 0, "hu": 1 if f.huye else 0, "g": 1 if f.guard else 0,
		"hp": snappedf(f.hp, 0.01), "hm": snappedf(f.hp_max, 0.01), "gh": snappedf(f.g_hp, 0.01),
		"en": snappedf(f.en, 0.01), "u": snappedf(f.ult_c, 0.01), "po": snappedf(f.post, 0.01),
		"st": f.st, "at": 1 if f.atk != null else 0, "d": 1 if f.dead else 0, "iv": snappedf(f.inv, 0.01),
		"og": 1 if f.on_ground else 0, "sx": sx, "dot": dot,
		"an": [m.cur, snappedf(m.t(), 0.001), snappedf(m.ap.speed_scale, 0.001)], "up": m.up_name,
		"pm": m.pm_ult if m.posando else null, "vi": 1 if f.m.visible else 0,
	}
	return o


# ------------------------------------------------------------------ lo de los demas
## Acciones y animaciones de otro jugador
func ev(pid: String, e: Dictionary) -> void:
	var f = de(pid)
	if f == null:
		return
	var t := str(e.get("c2", ""))
	if t == "a":
		var n := str(e.get("n", ""))
		f.m.red_forz = true
		f.m.play(n, float(e.get("f", 0.12)), float(e.get("v", 1.0)), int(e.get("r", 0)) == 1)
		f.m.red_forz = false
		f.rm_last = null
	elif t == "x":
		var p = e.get("p")
		if p is Array and p.size() == 3:
			f.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
		f.yaw = float(e.get("y", f.yaw))
		if f.dead:
			return
		var a = e.get("a", [])
		_preparar(f, str(e.get("n", "")), a if a is Array else [])
		seed(int(e.get("s", 0)))
		C.red_ext = f
		C._hacer(f, str(e.get("n", "")), a if a is Array else [])
		C.red_ext = null
		randomize()


## Su dueno ya vio que podia hacerlo: aqui no se le pone traba (retraso de la red)
func _preparar(f, n: String, a: Array) -> void:
	if n in ["g", "datk", "forc", "sman"]:
		return
	if C.cuenta > 0.0:
		C.cuenta = 0.0
	f.atk = null
	f.lunge = null
	if n != "datk":
		f.dash = null
	if f.st in MALOS or f.st == "cast":
		f.st = "idle"
		f.st_t = 0.0
	f.en = C.EN_MAX
	f.est = 1.0
	if n == "hab" and a.size() > 0:
		f.cds[str(a[0])] = 0.0
	elif n == "c":
		f.cds["C"] = 0.0
	elif n == "ult":
		f.cds["R"] = 0.0


## Cada cuadro: los luchadores de los demas siguen su estado
func tick(dt: float) -> void:
	for pid in mun.keys():
		var f = de(pid)
		if f == null:
			mun.erase(pid)
			continue
		var P: Dictionary = net.others.get(pid, {}) if net else {}
		var S = P.get("c2")
		if not (S is Dictionary) or (S as Dictionary).is_empty():
			continue
		if S != f.red_s:
			f.red_s = S
			f.red_t = 0.0
			_paquete(f, S)
		else:
			f.red_t += dt
		_seguir(f, S, dt)


func _paquete(f, S: Dictionary) -> void:
	if S.get("k") is Dictionary:
		f.kit = S["k"]
	f.hp = float(S.get("hp", f.hp))
	f.hp_max = float(S.get("hm", f.hp_max))
	f.g_hp = float(S.get("gh", f.g_hp))
	f.en = float(S.get("en", f.en))
	f.ult_c = float(S.get("u", f.ult_c))
	f.post = float(S.get("po", f.post))
	f.inv = float(S.get("iv", f.inv))
	var g := int(S.get("g", 0)) == 1
	if g != f.guard and f.atk == null:
		f.guard = g
	# efectos que tiene puestos
	var sx := {}
	var sv = S.get("sx", {})
	if sv is Dictionary:
		for k in sv:
			sx[k] = float(sv[k]) if k in SX_VAL else C.t_now + float(sv[k])
	f.sx = sx
	var dv = S.get("dot")
	if dv is Array and dv.size() == 3:
		f.dot = {"hasta": C.t_now + float(dv[0]), "dps": float(dv[1]), "c": Color(str(dv[2]))}
	else:
		f.dot = null
	# lo que le paso en su juego (golpe, aturdido, en el aire...)
	var st := str(S.get("st", "idle"))
	if st in MALOS and f.st != st:
		f.st = st
		f.st_t = 0.6
		f.atk = null
		f.lunge = null
	# su ataque termino o se corto alla: aqui tambien
	if int(S.get("at", 0)) == 0 and f.atk != null:
		_sin_atk[f] = float(_sin_atk.get(f, 0.0))
	else:
		_sin_atk.erase(f)
	# murio o revivio
	var d := int(S.get("d", 0)) == 1
	if d and not f.dead:
		f.hp = 0.0
		f.inmortal = false
		C.red_muerte(f)
	elif not d and f.dead:
		f.dead = false
		f.st = "idle"
	# animacion
	var an = S.get("an")
	if an is Array and an.size() == 3:
		var m: C2Modelo = f.m
		m.red_forz = true
		var n := str(an[0])
		var tt := float(an[1])
		var sc := float(an[2])
		if n != "" and m.cur != n and not m.posando:
			m.play(n, 0.12, 1.0)
		if n != "" and m.cur == n and absf(m.t() - tt) > 0.18 and m.ap.current_animation_length > 0.0:
			m.ap.seek(clampf(tt, 0.0, m.ap.current_animation_length * 0.999), true)
		m.ap.speed_scale = sc
		var up := str(S.get("up", ""))
		if up != m.up_name:
			m.play_up(up)
		var pm = S.get("pm")
		if pm is Array and pm.size() == 2:
			m.pose_mix(pm[0], pm[1])
		m.red_forz = false
	f.m.visible = int(S.get("vi", 1)) == 1


func _seguir(f, S: Dictionary, dt: float) -> void:
	var p = S.get("p")
	if p is Array and p.size() == 3:
		var tp := Vector3(float(p[0]), float(p[1]), float(p[2]))
		var mv = S.get("mv")
		var v := Vector3.ZERO
		if mv is Array and mv.size() == 2:
			v = Vector3(float(mv[0]), 0, float(mv[1]))
		f.mov = v if mv is Array else null
		tp += v * minf(f.red_t, 0.15)
		if f.position.distance_to(tp) > 2.5:
			f.position = tp
		else:
			f.position = f.position.lerp(tp, 1.0 - exp(-dt * 14.0))
		f.yaw = C.lerp_ang(f.yaw, float(S.get("y", f.yaw)), 1.0 - exp(-dt * 16.0))
	f.moving = int(S.get("mo", 0)) == 1
	f.huye = int(S.get("hu", 0)) == 1
	if _sin_atk.has(f):
		_sin_atk[f] = float(_sin_atk[f]) + dt
		if float(_sin_atk[f]) > 0.15 and f.atk != null:
			f.atk = null
			f.lunge = null
			_sin_atk.erase(f)
