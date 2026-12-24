class_name C2HOsc
extends C2HLuz
## Oscuridad: habilidades del prototipo pasadas tal cual (lógica y efectos)

const OSC_T := Color("c58cff")


func miedo() -> void:
	if C.hud:
		C.hud.oscuro(1.2)


# ORBE
func _oscuridad_g_0_0(f):
	var x = tgt(f, 20.0)
	bola(f, manoP(f), x, GC["oscuridad"], 18.0, 0.5, 4.0, func(p: Vector3):
		destello(p, GC["oscuridad"], 3, 0.35)
		humoN(p, 0x12061e, 10, {"sp": 3, "s": 1, "s1": 2.6}),
		func(y):
			herir(f, y, 44.0)
			envenenar(y, 3.0)
			for o in alrededor(f, y, y.position, 2.6):
				herir(f, o, 26.0)
				envenenar(o, 2.0)
			f.hp = minf(f.hp_max, f.hp + 22 * KG * 1.6))


# ZARPA DE SOMBRA
func _oscuridad_g_0_1(f):
	var x = tgt(f, 13.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var H := manoSombra(2)
	var cad := cadena(70)
	var st := {"p0": null}
	x.atk = null
	aturdir(x, 0.7)
	fx_t(1.0, func(u, _dt):
		if not C.alive(f) or not C.alive(x):
			return
		var g = H["g"]
		if not is_instance_valid(g):
			return
		var h := manoP(f)
		if u < 0.3:
			g.global_position = h.lerp(ctr(x), u / 0.3)
			H["cerrar"].call(0.0)
			if g.global_position.distance_to(ctr(x)) > 0.01:
				g.look_at(ctr(x), JY, true)
		elif u < 0.42:
			H["cerrar"].call((u - 0.3) / 0.12)
			g.global_position = ctr(x)
		else:
			if st["p0"] == null:
				st["p0"] = x.position
			var p0: Vector3 = st["p0"]
			var dir: Vector3 = sety(x.position - f.position, 0).normalized()
			var tg: Vector3 = f.position + dir * 1.5
			var k = (u - 0.42) / 0.58
			var np := p0.lerp(tg, 1 - (1 - k) * (1 - k))
			np.y = p0.y
			x.position = np
			g.global_position = ctr(x)
			if g.global_position.distance_to(h) > 0.01:
				g.look_at(h, JY, true)
		cad["upd"].call(h, g.global_position, 0.1)
		if randf() < 0.5:
			humoN(g.global_position, 0x12061e, 1, {"r": 0.15, "s": 0.4, "s1": 1, "T": 0.6, "op": 0.5}),
		func():
			H["fin"].call()
			cad["fin"].call()
			if C.alive(x):
				herir(f, x, 15.0)
				envenenar(x, 2.0)
				C.tag(x, "ATRAPADO", OSC_T))


# LAZO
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
	C.tag(x, "ENCADENADO", OSC_T)


# SOMBRA ANCLADA
func _oscuridad_g_0_3(f):
	var x = tgt(f, 13.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	raiz(x, 1.8)
	herir(f, x, 12.0)
	C.tag(x, "SOMBRA ANCLADA", OSC_T)
	var xp: Vector3 = x.position
	charcoSombra(xp, 1.2, 1.9)
	var cs := []
	var hb := ["LeftHand", "RightHand", "LeftFoot", "RightFoot"]
	for i in 4:
		var a := i / 4.0 * 6.28 + 0.4
		cs.append({"c": cadena(40), "a": xp + Vector3(cos(a) * 1.7, 0.02, sin(a) * 1.7), "b": hb[i]})
	for o in cs:
		charcoSombra(o["a"], 0.35, 1.9)
	fx_t(1.8, func(u, _dt):
		for o in cs:
			var t2 := wp(x, o["b"])
			o["c"]["upd"].call(o["a"], (o["a"] as Vector3).lerp(t2, minf(1.0, u * 5)), 0.05),
		func():
			for o in cs:
				o["c"]["fin"].call())


# VELO DE SOMBRA
func _oscuridad_g_1_0(f):
	sx_set(f, "velo", 3.0)
	sx_set(f, "haste", 3.0)
	humoN(ctr(f), 0x201030, 16, {"sp": 2, "s": 0.9, "s1": 2})


# PESO DE LA SOMBRA
func _oscuridad_g_1_1(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	lento(x, 3.0, 0.5)
	sx_set(x, "noJump", 3.0)
	sx_set(x, "noDash", 3.0)
	herir(f, x, 10.0)
	C.tag(x, "PESADO", OSC_T)
	var hs := []
	var bs := ["LeftFoot", "RightFoot", "LeftFoot", "RightFoot"]
	for i in 4:
		hs.append({"H": manoSombra(1.5 + (0.4 if i > 1 else 0.0)), "b": bs[i], "off": 0.25 if i > 1 else 0.0, "a": i * 1.7})
	var ch := charcoSombra(x.position, 1.1, 3.1)
	fx_t(3.0, func(u, _dt):
		if is_instance_valid(ch):
			ch.global_position = sety(x.position, 0.03)
		for o in hs:
			var g = o["H"]["g"]
			if not is_instance_valid(g):
				continue
			var fp := wp(x, o["b"])
			var sube = minf(1.0, u * 5) * ((1 - u) / 0.15 if u > 0.85 else 1.0)
			g.global_position = Vector3(fp.x + cos(o["a"]) * (0.12 + o["off"]), -0.35 + sube * (0.3 + o["off"]), fp.z + sin(o["a"]) * (0.12 + o["off"]))
			var mira := Vector3(fp.x, fp.y + 1.5, fp.z)
			if g.global_position.distance_to(mira) > 0.01:
				g.look_at(mira, Vector3(0, 0, 1), true)
			o["H"]["cerrar"].call(minf(1.0, u * 4) * 0.9)
		if randf() < 0.3:
			humoN(sety(x.position, 0.15), 0x12061e, 1, {"r": 0.4, "s": 0.4, "s1": 1, "T": 0.7, "op": 0.5}),
		func():
			for o in hs:
				o["H"]["fin"].call())


# MIEDO
func _oscuridad_g_1_2(f):
	var x = tgt(f, 9.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	sx_set(x, "fear", 1.5)
	sx_set(x, "noAtk", 1.5)
	x.fear_from = f.position
	C.tag(x, "MIEDO", OSC_T)
	humoN(ctr(x), 0x12061e, 10)
	if x.jug:
		miedo()


# SOMBRA VIVA
func _oscuridad_g_1_3(f):
	var a: Vector3 = f.position
	var fw: Vector3 = f.fwd()
	for i in range(1, 5):
		later(i * 0.03, func():
			var q := Vector3(a.x + fw.x * i, 0.15, a.z + fw.z * i)
			humoN(q, 0x12061e, 3, {"s": 0.8, "s1": 1.6})
			emit(q, GC["oscuridad"], 4, 2, 0.4, 0.35))
	cono(f, 4.8, 0.5, func(x, _v, _d):
		herir(f, x, 32.0)
		envenenar(x, 3.0))


# TENTÁCULOS (v:F)
func _oscuridad_v_F(f):
	var o = objetivo(f, 10.0, -1.0)
	var q: Vector3 = sety(o.position if o != null else f.position + f.fwd() * 4, 0)
	charcoSombra(q, 2, 2.3)
	var ts := []
	for i in 6:
		var a := i / 6.0 * PI * 2 + randf() * 0.4
		ts.append({"T": tentaculo(null, 2.6, 0.13 + randf() * 0.05), "b": q + Vector3(cos(a) * 1.4, -0.05, sin(a) * 1.4), "f": randf() * 6, "h": 0.7 + randf() * 0.9})
	if o != null:
		danio(f, o, 10.0, {"aturde": 1.8, "ignora": true})
	fx_t(2.1, func(u, dt):
		var sube := minf(1.0, u * 5)
		var baja = (1 - u) / 0.15 if u > 0.85 else 1.0
		for t in ts:
			t["f"] += (dt if dt else 0.016) * 3
			var obj: Vector3 = sety(o.position, o.position.y + t["h"]) if (o != null and C.alive(o)) else sety(q, 2.2 * t["h"])
			t["T"]["upd"].call(curvaTentaculo(t["b"], obj, maxf(0.01, sube * baja), t["f"], 1.0 if o != null else 0.0))
		if randf() < 0.5:
			humoN(sety(q, 0.2), 0x12061e, 1, {"r": 1.5, "s": 0.7, "op": 0.5}),
		func():
			for t in ts:
				t["T"]["fin"].call())


## estados con sus efectos, como tickSx del prototipo
func tick_sx(x, dt: float) -> void:
	if x.dead:
		return
	var p: Vector3 = x.position
	var rnd := func(a := 0.4, y0 := 0.3, y1 := 1.8) -> Vector3:
		return p + Vector3((randf() - 0.5) * 2 * a, y0 + randf() * (y1 - y0), (randf() - 0.5) * 2 * a)
	if x.dot != null and x.dot["hasta"] > C.t_now and not C.ajeno(x):
		x.hp -= x.dot["dps"] * dt
		if randf() < dt * 8:
			nube(sety(x.position, 1), x.dot.get("c", 0xff7a1a), 1, {"r": 0.4, "sp": 0.5, "up": 2, "T": 0.5, "s": 0.2})
		C.revisar_muerte(x)
	if x.paral > C.t_now and x.st != "stun":
		x.st = "stun"
		x.st_t = maxf(x.st_t, x.paral - C.t_now)
		x.play("Aire_M_Golpe2", 0.06)
	tickMelena(x, dt, sx_on(x, "melena"))
	if sx_on(x, "ardiendo") and randf() < dt * 14:
		cuerpoArde(x, 1, 0.9)
	if sx_on(x, "dodge"):
		electroEnvolver(x, maxi(1, roundi(dt * 120)), 1.25)
	if sx_on(x, "guardiaC") and randf() < dt * 20:
		var t: Vector3 = x.m.hold.global_transform * (puntaLocal(x) * (0.3 + randf() * 0.7))
		chispazo(t, t + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.35, COLS["rayo"], 0.7)
	if sx_on(x, "armaduraR"):
		electroEnvolver(x, maxi(2, roundi(dt * 150)), 1.4)
	if sx_on(x, "repulsor"):
		if randf() < dt * 40:
			electroEnvolver(x, 1)
		if randf() < dt * 14:
			var a := randf() * 6.28
			arcoSuelo(x.position, Vector3(cos(a), 0, sin(a)), 2)
		for y in foes(x):
			if C.alive(y) and C.hd(y.position, x.position) < 2.6:
				C.empujar(y, out_dir(x.position, y.position) * (dt * 60.0))
				if randf() < dt * 10:
					chispazo(ctr(x), puntoCuerpo(y), COLS["rayo"], 0.8)
		for q in proy:
			if q["f"] != x and q["pos"].distance_to(ctr(x)) < 2.8:
				q["vida"] = 0.0
				chispazo(ctr(x), q["pos"], COLS["rayo"], 0.8)
	if sx_on(x, "invertido") and randf() < dt * 14:
		var q := wp(x, "Head")
		chispazo(q, q + Vector3(randf() - 0.5, randf() * 0.4, randf() - 0.5) * 0.5, COLS["rayo"], 0.6)
	if sx_on(x, "piesR") and randf() < dt * (60.0 if x.dash != null else 12.0):
		electroEnvolver(x, 1, 0.6)
	if sx_on(x, "embers") and randf() < 0.6:
		nube(rnd.call(), [0xff7a1a, 0xffb030], 1, {"sp": 1, "up": 2, "T": 0.35, "s": 0.4, "s1": 0.1})
	if sx_on(x, "glow") and randf() < 0.6:
		emit(rnd.call(0.4, 0.3, 1.9), 0xffffff, 1, 1, 0.3, 0.2)
	if sx_on(x, "velo") and randf() < 0.6:
		humoN(rnd.call(0.4, 0.3, 1.8), 0x201030, 1, {"s": 0.5, "s1": 1, "T": 0.6, "op": 0.6})
	if sx_on(x, "noBlk") and randf() < 0.12:
		emit(sety(ctr(x), p.y + 1.3), 0xffd34d, 1, 1.2, 0.25, 0.12)
	if sx_on(x, "noBlk") and x.guard:
		x.guard = false
	if sx_on(x, "coraza") and randf() < 0.25:
		emit(rnd.call(0.4, 0.3, 1.6), GC["tierra"], 1, 0.6, 0.4, 0.18)
	if sx_on(x, "stoneW") and randf() < 0.4:
		nube(manoP(x), [0x9d8a70, 0x6b5a48], 1, {"normal": true, "op": 1, "r": 0.1, "sp": 1, "T": 0.4, "s": 0.12, "g": -6})
	if sx_on(x, "rock") and x.rk != null and is_instance_valid(x.rk):
		x.rk.global_position = ctr(x) + x.fwd() * 0.75
	elif x.rk != null and is_instance_valid(x.rk):
		x.rk.queue_free()
		x.rk = null
	if sx_on(x, "fear") and randf() < 0.3:
		emit(sety(ctr(x), p.y + 1.7), GC["oscuridad"], 1, 1, 0.3, 0.15)
	var cad = x.get_meta("cadT") if x.has_meta("cadT") else null
	var atado: bool = sx_on(x, "tether") and x.tether_src != null and C.alive(x.tether_src)
	if cad != null and not atado:
		cad["fin"].call()
		x.remove_meta("cadT")
		cad = null
	if atado:
		if cad == null:
			cad = cadena(70)
			x.set_meta("cadT", cad)
		cad["upd"].call(manoP(x.tether_src), wp(x, "Spine1"), 0.35)
		var d: Vector3 = sety(x.position - x.tether_src.position, 0)
		if d.length() > 6.0:
			x.position = sety(x.tether_src.position + d.normalized() * 6.0, x.position.y)
	if sx_on(x, "sparks") and randf() < 0.3:
		emit(ctr(x), 0xffb347, 1, 1.5, 0.2, 0.1)
	if x.glow_n != null and is_instance_valid(x.glow_n):
		x.glow_n.visible = sx_on(x, "glow")
