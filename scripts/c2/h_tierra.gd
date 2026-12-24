class_name C2HTierra
extends C2HFuego
## Tierra: habilidades del prototipo pasadas tal cual (lógica y efectos)

const TIE_C := Color("d8c0a8")


func hundir(x, t: float) -> void:
	var m := solida(g_cyl(0.9, 1.2, 0.5, 12), 0x6b5a46)
	m.global_position = sety(x.position, 0.25)
	humoN(x.position, 0x8a7a64, 6)
	later(t, func(): quitar(m))


# PICOS
func _tierra_g_0_0(f):
	var a: Vector3 = f.position
	var x0 = tgt(f, 10.0)
	var fw: Vector3 = f.fwd()
	if x0 != null:
		fw = sety(x0.position - a, 0).normalized()
		face(f, x0.position)
	var hit := {}
	for i in 5:
		later(i * 0.05 + 0.001, func():
			var q := sety(a + fw * (1.8 + i * 1.6), 0)
			pico(q, 1 + i * 0.06, GC["tierra"])
			C.shake(0.06)
			for x in foes(f):
				if not hit.has(x) and C.hd(x.position, q) < 1.5:
					hit[x] = true
					herir(f, x, 36.0, {"lift": 5.5}))


# MURO DE ROCA
func _tierra_g_0_1(f):
	var fw: Vector3 = f.fwd()
	var p := sety(f.position + fw * 2.6, 0)
	var n := Vector3(-fw.z, 0, fw.x)
	C.shake(0.12)
	emit(sety(p, 0.3), GC["tierra"], 20, 4, 0.5, 0.35)
	humoN(p, 0x8a7a64, 6, {"r": 2, "s": 0.9})
	var g := Node3D.new()
	C.add_child(g)
	var obs: Array = []
	for i in range(-2, 3):
		var q := p + n * (i * 0.95)
		var m := solida(g_box(1.05, 2.6, 0.8), 0x7d6a52, {"add": false})
		g.add_child(m)
		m.global_position = Vector3(q.x, 1.3, q.z)
		m.rotation.y = atan2(fw.x, fw.z)
		var ob := {"p": q, "r": 0.62}
		C.obst.append(ob)
		obs.append(ob)
	for x in foes(f):
		for o in obs:
			if C.hd(x.position, o["p"]) < 1.7:
				herir(f, x, 24.0, {"stun": 0.5})
				C.empujar(x, fw * 10.0)
				C.tag(x, "EMPUJADO", TIE_C)
				break
	var MU := {"a": p - n * 2.5, "b": p + n * 2.5, "c": p, "vivo": true, "hp": 170.0}
	muros.append(MU)
	var romper := func():
		MU["vivo"] = false
		muros.erase(MU)
		if is_instance_valid(g):
			g.queue_free()
		for o in obs:
			C.obst.erase(o)
		emit(sety(p, 1.2), GC["tierra"], 30, 5, 0.6, 0.4)
		humoN(p, 0x8a7a64, 6, {"r": 2})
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
			romper.call(),
		"end": func():
			if MU["vivo"]:
				romper.call()})


func _muro_golpe(M: Dictionary) -> void:
	M["hp"] = float(M.get("hp", 0.0)) - 25.0
	emit(sety(M.get("c", M["a"]), 1.4), GC["tierra"], 6, 3, 0.3, 0.25)


# PISOTÓN
func _tierra_g_0_2(f):
	var p: Vector3 = sety(f.position, 0)
	C.shake(0.2)
	for k in 6:
		var a := k / 6.0 * 6.28
		pico(Vector3(p.x + sin(a) * 2.4, 0, p.z + cos(a) * 2.4), 0.55, GC["tierra"])
	emit(sety(p, 0.3), GC["tierra"], 24, 5, 0.5, 0.35)
	humoN(p, 0x8a7a64, 8, {"r": 2.5})
	for x in foes(f):
		if C.hd(x.position, p) < 4.4:
			herir(f, x, 22.0, {"stun": 0.8})
			sx_set(x, "noBlk", 1.2)
			C.tag(x, "SIN EQUILIBRIO", TIE_C)


# ROCA
func _tierra_g_0_3(f):
	if f.rk != null and is_instance_valid(f.rk):
		return false
	emit(sety(f.position, 0.3), GC["tierra"], 16, 3, 0.5, 0.3)
	f.rk = rocaM(0.55)
	f.rk.global_position = ctr(f) + f.fwd() * 0.75
	sx_set(f, "rock", 3.0)


# CORAZA
func _tierra_g_1_0(f):
	sx_set(f, "coraza", 6.0)
	emit(ctr(f), GC["tierra"], 24, 3, 0.5, 0.3)


# HUNDIR
func _tierra_g_1_1(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var p: Vector3 = sety(x.position, 0)
	emit(sety(p, 0.2), GC["tierra"], 16, 3, 0.5, 0.3)
	raiz(x, 2.2)
	herir(f, x, 24.0)
	hundir(x, 2.2)
	for o in alrededor(f, x, p, 2.4):
		raiz(o, 1.2)
		herir(f, o, 14.0)
	C.tag(x, "HUNDIDO", TIE_C)
	later(1.8, func():
		if C.alive(x):
			lento(x, 1.5, 0.6))


# FIRMEZA
func _tierra_g_1_2(f):
	sx_set(f, "firm", 5.0)


# ARMA DE PIEDRA
func _tierra_g_1_3(f):
	sx_set(f, "stoneW", 6.0)
	emit(manoP(f), GC["tierra"], 20, 3, 0.4, 0.25)


# ROCA LANZADA (v:E)
func _tierra_v_E(f):
	var r := piedra(0.6)
	var o = objetivo(f, 16.0, 0.4)
	var ini: Vector3 = sety(f.position + f.fwd() * 1.2, 1.6)
	var dir: Vector3 = (sety(o.position, o.position.y + 1) - ini).normalized() if o != null else f.fwd()
	r.global_position = ini
	humoN(f.position + f.fwd() * 1.2, 0x8a7a64, 6, {"s": 0.7})
	proyectil(f, {"pos": ini, "dir": dir, "vel": 17.0, "alc": 18.0, "r": 0.7,
		"upd": func(p):
			if is_instance_valid(r):
				r.global_position = p["pos"]
				r.rotation.x += 0.25
				r.rotation.z += 0.15
			if randf() < 0.5:
				humoN(p["pos"], 0x8a7a64, 1, {"s": 0.4, "T": 0.6}),
		"fin": func(p):
			quitar(r)
			for i in 7:
				var k := piedra(0.12 + randf() * 0.15)
				k.global_position = p["pos"]
				var st := {"v": Vector3((randf() - 0.5) * 8, 3 + randf() * 4, (randf() - 0.5) * 8)}
				fx_t(1.0, func(_u, dt):
					if not is_instance_valid(k):
						return
					var v: Vector3 = st["v"]
					v.y -= 18 * dt
					k.global_position += v * dt
					if k.global_position.y < 0.1:
						k.global_position.y = 0.1
						v = Vector3.ZERO
					st["v"] = v, func(): quitar(k))
			humoN(p["pos"], 0x8a7a64, 10, {"sp": 3})
			C.shake(0.3),
		"golpe": func(x): danio(f, x, 16.0, {"emp": 12.0, "fuerte": true})})
