class_name C2HFuego
extends C2HRayo
## Fuego: habilidades del prototipo pasadas tal cual (lógica y efectos)

const FUE := [0xff7a1a, 0xffb030, 0xff3a0a]


func _gf() -> Color:
	return cc(GC["fuego"])


## bola del prototipo: núcleo, luz, estela de fuego o sombra
func bola(f, from: Vector3, x, c, speed: float, r: float, homing: float, on_end: Callable, on_hit := Callable()) -> void:
	var core := malla(g_sphere(r, 16, 12), c, {"op": 0.95})
	core.global_position = from
	var pl := luz(from, c, 20, 2.5)
	var es_fuego: bool = cc(c) == cc(GC["fuego"])
	var es_osc: bool = cc(c) == cc(GC["oscuridad"])
	var v: Vector3 = ((ctr(x) if C.alive(x) else from + f.fwd() * 10.0) - from).normalized() * speed
	var st := {"done": false, "v": v}
	area({"dur": 2.5, "upd": func(_t, dt):
		if st["done"] or not is_instance_valid(core):
			return
		if homing > 0.0 and C.alive(x):
			st["v"] = (st["v"] as Vector3).lerp((ctr(x) - core.global_position).normalized() * speed, minf(1.0, dt * homing))
		core.global_position += st["v"] * dt
		if is_instance_valid(pl):
			pl.global_position = core.global_position
		if es_fuego:
			nube(core.global_position, FUE, 3, {"r": r * 0.5, "sp": 1, "T": 0.4, "s": r * 2.2, "s1": 0.1})
		else:
			spr(core.global_position, c, r * 4, {"T": 0.2, "s1": r * 2})
			if es_osc:
				humoN(core.global_position, 0x12061e, 1, {"s": 0.4, "T": 0.6})
		var hit = null
		for y in foes(f):
			if ctr(y).distance_to(core.global_position) < r + 0.6:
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
			core.visible = false,
		"end": func():
			if is_instance_valid(core):
				if not st["done"]:
					on_end.call(core.global_position)
				core.queue_free()})


func haz(f, from: Vector3, dir: Vector3, L: float, w: float, d: float, c) -> void:
	var end := from + dir.normalized() * L
	var m := malla(g_cyl(w * 0.22, w * 0.22, L, 12, 1, true), c, {"op": 0.9})
	var m2 := malla(g_cyl(w * 0.5, w * 0.5, L, 12, 1, true), c, {"op": 0.35})
	for q in [m, m2]:
		q.global_position = from.lerp(end, 0.5)
		q.quaternion = Quaternion(JY, dir.normalized())
	fx_t(0.35, func(u, _dt):
		op(m, 0.9 * (1 - u))
		op(m2, 0.35 * (1 - u))
		if is_instance_valid(m):
			m.scale = Vector3(1 + u, 1, 1 + u),
		func():
			quitar(m)
			quitar(m2))
	for x in foes(f):
		if seg_dist(ctr(x), from, end) < w * 0.5 + 0.5:
			herir(f, x, d)
	flash(from, c, 3)
	spr(end, c, 2, {"T": 0.3, "s1": 0.3})


func whiff(f) -> bool:
	if f.el != "aire":
		emit(ctr(f), COLS[f.el], 6, 2, 0.3)
	if f.jug:
		C.evento("SIN OBJETIVO", Color("aab4c0"), 0.5)
	return false


# ESTALLIDO
func _fuego_g_0_0(f):
	var p: Vector3 = sety(f.position, 0)
	anilloFuego(p, 7, 0.45)
	anilloFuego(p, 5, 0.35)
	fx_t(0.45, func(u, _dt):
		var r = 0.5 + u * 6.5
		for i in 8:
			var a := randf() * 6.28
			nube(p + Vector3(cos(a) * r, 0.4, sin(a) * r), FUE, 1, {"sp": 1, "up": 3, "T": 0.5, "s": 1, "s1": 0.2}))
	for x in foes(f):
		if C.hd(x.position, p) < 6.6:
			herir(f, x, 38.0, {"knock": out_dir(p, x.position) * 9.0})
			quemar(x, 3.0, 8.0)
	flash(sety(p, 1), GC["fuego"], 4)
	C.shake(0.15)


# BOLA ÍGNEA
func _fuego_g_0_1(f):
	var x = tgt(f, 22.0)
	bola(f, manoP(f), x, GC["fuego"], 26.0, 0.45, 0.0, func(p: Vector3):
		destello(p, 0xff6a20, 4, 0.35)
		boomFuego(p, 2.6)
		anilloFuego(sety(p, 0.05), 3.8, 0.45)
		nube(p, FUE, 30, {"sp": 7, "T": 0.6, "s": 0.8, "s1": 0.2})
		humoN(p, 0x2a1d18, 8)
		for y in foes(f):
			if C.hd(y.position, p) < 3.6:
				herir(f, y, 44.0)
				quemar(y, 3.0, 9.0)
		C.shake(0.2))


# SALTO ÍGNEO
func _fuego_g_0_2(f):
	var a: Vector3 = f.position
	var tp: Vector3 = ahead(f, 11.0, 8.0)
	var v: Vector3 = sety(tp - a, 0)
	var L := clampf(v.length(), 2.0, 10.0)
	v = v.normalized()
	lanzar_self(f, v * (L / 0.7), 8.5)
	face(f, tp)
	anilloFuego(sety(a, 0), 3, 0.35)
	nube(sety(a, 0.3), [0xff7a1a, 0xffb030], 24, {"sp": 6, "T": 0.5, "s": 0.5})
	area({"dur": 0.72, "upd": func(_t, _dt): nube(sety(f.position, f.position.y + 0.8), FUE, 3, {"r": 0.4, "sp": 1, "T": 0.4, "s": 0.7, "s1": 0.1}),
		"end": func():
			if not C.alive(f):
				return
			var p: Vector3 = sety(f.position, 0)
			boomFuego(sety(p, 0.5), 2.6)
			anilloFuego(p, 4, 0.45)
			nube(sety(p, 0.5), FUE, 40, {"sp": 8, "T": 0.5, "s": 0.9, "s1": 0.2})
			for x in foes(f):
				if C.hd(x.position, p) < 3.8:
					herir(f, x, 32.0, {"knock": out_dir(p, x.position) * 7.0})
					quemar(x, 3.0, 8.0)
			C.shake(0.15)})


# LANZALLAMAS
func _fuego_g_0_3(f):
	sx_set(f, "noAtk", 1.6)
	lento(f, 1.6, 0.45)
	var pl := luz(manoP(f), 0xff6a20, 30, 1.6)
	area({"dur": 1.6, "tick": 0.15, "upd": func(_t, _dt):
		if not C.alive(f):
			return
		var fw: Vector3 = f.fwd()
		var h := manoP(f)
		if is_instance_valid(pl):
			pl.global_position = h + fw * 2
		nube(h, [0xff7a1a, 0xffb030, 0xff3a0a, 0xffe08a], 9, {"dir": fw, "sp": 14, "spread": 0.2, "r": 0.1, "T": 0.5, "s": 0.5, "s1": 2.2})
		if randf() < 0.3:
			humoN(h + fw * 4, 0x2a1d18, 1, {"s": 0.8}),
		"on_tick": func():
			if not C.alive(f):
				return
			var fw: Vector3 = f.fwd()
			for x in foes(f):
				var v: Vector3 = sety(x.position - f.position, 0)
				if v.length() < 6.2 and v.normalized().dot(fw) > 0.72:
					herir(f, x, 7.0, {"dot": true})
					quemar(x, 2.0, 6.0)})


# ONDA DE CALOR
func _fuego_g_1_0(f):
	var p: Vector3 = sety(f.position, 0)
	anilloFuego(p, 8, 0.5)
	anilloFuego(p, 6, 0.4)
	nube(sety(p, 0.6), [0xffb56b, 0xff9c3c], 30, {"sp": 9, "T": 0.5, "s": 0.9, "s1": 0.2, "op": 0.6})
	for x in foes(f):
		if C.hd(x.position, p) < 8:
			herir(f, x, 10.0)
			x.est = maxf(0.0, x.est - 0.4)
			sx_set(x, "heat", 3.0)
			C.tag(x, "AGOTADO", Color("ffb36b"))
	sx_set(f, "melena", 6.0)
	cuerpoArde(f, 6, 1.1)


# ASCUAS
func _fuego_g_1_1(f):
	sx_set(f, "embers", 5.0)
	emit(ctr(f), 0xff5a1f, 24, 3, 0.4, 0.25)


# MANO ARDIENTE
func _fuego_g_1_2(f):
	var x = tgt(f, 7.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var p0: Vector3 = f.position
	f.inv = 0.3
	f.play("Aire_M_Arrancada", 0.04, 1.8, true)
	fx_t(0.28, func(u, _dt):
		if not C.alive(f):
			return
		var d: Vector3 = sety(x.position - p0, 0)
		var L := maxf(0.0, d.length() - 1)
		f.position = p0 + d.normalized() * (L * minf(1.0, u * 1.15))
		face(f, x.position)
		var h := wp(f, "LeftHand")
		llama(h, -f.fwd() + JY, 0.7, 0.05, 0.2, 0.25),
		func():
			if not C.alive(f) or not C.alive(x):
				return
			f.play("L_Toque" if f.m.has("L_Toque") else "Aire_M_CastF", 0.05, 1.0, true)
			f.st = "cast"
			f.st_t = 0.5
			var h := wp(f, "LeftHand")
			if C.hd(x.position, f.position) < 1.9:
				for i in 6:
					llama(h, (puntoCuerpo(x) - h).normalized(), 1.2, 0.06, 0.3, 0.4)
				herir(f, x, 16.0, {"stun": 0.5})
				quemar(x, 4.0, 7.0)
				sx_set(x, "ardiendo", 4.0)
				C.tag(x, "EN LLAMAS", _gf())
				C.shake(0.15)
				luz(h, 0xff6a20, 60, 0.3)
			else:
				whiff(f))


# CHISPAS VIVAS
func _fuego_g_1_3(f):
	var fw: Vector3 = f.fwd()
	nube(ctr(f) + fw * 0.6, [0xffb347, 0xffe08a], 40, {"dir": fw, "sp": 12, "spread": 0.35, "T": 0.45, "s": 0.25})
	for x in foes(f):
		var v: Vector3 = sety(x.position - f.position, 0)
		if v.length() < 7.5 and v.normalized().dot(fw) > 0.55:
			sx_set(x, "sparks", 8.0)
			x.set_meta("sparkSrc", f)
			herir(f, x, 6.0)
			C.tag(x, "CHISPAS", Color("ffb347"))
