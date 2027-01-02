class_name C2HAire
extends C2Habs
## Aire: habilidades del prototipo pasadas tal cual (lógica y efectos)


func _ga() -> Color:
	return cc(GC["aire"])


# GOLPE DE VIENTO
func _aire_g_0_0(f):
	var fw: Vector3 = f.fwd()
	var o: Vector3 = f.position + fw * 0.6
	o.y = f.position.y + 0.25
	rafagaConoAire(o, fw, 8, 0.5, {"n": 30, "h": 1.6})
	for i in range(1, 7):
		later(i * 0.045 + 0.001, func(): polvo(sety(f.position + fw * (i * 1.15), 0.05), 2, {"r": 0.25 + i * 0.22, "dir": fw, "sp": 4.5, "s": 0.7, "T": 1, "op": 0.28}))
	escombros(f.position + fw * 1.3, 8, {"dir": fw, "sp": 7, "up": 1.5})
	C.shake(0.12)
	cono(f, 7.5, 0.6, func(x, v, _d):
		herir(f, x, 30.0, {"knock": v.normalized() * 22.0, "up": 4.5})
		polvo(sety(x.position, 0.05), 4, {"r": 0.4, "dir": fw, "sp": 3, "s": 0.8}))


# SALTO DE VIENTO
func _aire_g_0_1(f):
	var a: Vector3 = f.position
	var tp: Vector3 = ahead(f, 10.0, 7.0)
	var v: Vector3 = sety(tp - a, 0)
	var L := clampf(v.length(), 3.0, 9.0)
	lanzar_self(f, v.normalized() * (L / 0.8), 12.0)
	emit(sety(a, 0.3), GC["aire"], 20, 5, 0.5, 0.35)
	area({"dur": 0.85, "upd": func(_t, _dt): nube(sety(f.position, f.position.y + 0.6), [GC["aire"], 0xffffff], 2, {"r": 0.4, "sp": 1, "T": 0.4, "s": 0.4}),
		"end": func():
			if not C.alive(f):
				return
			var p: Vector3 = sety(f.position, 0)
			emit(sety(p, 0.4), GC["aire"], 24, 6, 0.4, 0.3)
			for x in foes(f):
				if C.hd(x.position, p) < 3.4:
					herir(f, x, 22.0, {"knock": out_dir(p, x.position) * 9.0, "up": 2.0})})


# PRESIÓN
func _aire_g_0_2(f):
	var tp: Vector3 = ahead(f, 9.0, 6.0)
	var c := sety(tp, 1)
	remolinoHebrasAire(c, 2.4, {"n": 16, "cierra": true, "y0": -0.8, "alto": 1.6, "T": 0.35, "arc": 3, "op": 0.6})
	var sh := capaVientoAire(g_sphere(1, 32, 20), 0xeef8ff, 0, 3)
	sh.global_position = c
	var st := {"t": 0.0}
	fx_t(0.35, func(u, dt):
		st["t"] += dt * 2
		capa_t(sh, st["t"])
		sh.scale = Vector3.ONE * (1.7 - u * 1.2)
		op(sh, 0.9 * u),
		func():
			quitar(sh)
			var ex := capaVientoAire(g_sphere(1, 32, 20), 0xffffff, 0.8, 4)
			ex.global_position = c
			var s2 := {"t": 0.0}
			fx_t(0.35, func(u, dt):
				ex.scale = Vector3.ONE * (0.5 + u * 3.2)
				op(ex, 0.8 * (1 - u))
				s2["t"] += dt * 3
				capa_t(ex, s2["t"]), func(): quitar(ex))
			for i in 24:
				var d := Vector3(randf() - 0.5, (randf() - 0.25) * 0.7, randf() - 0.5).normalized()
				hebraAire(curvaRafagaAire(c + d * 0.3, d, 2.4 + randf() * 1.6, {"bend": 0.5}), {"w": 0.01 + randf() * 0.014, "T": 0.3, "len": 0.45, "op": 0.6})
			polvo(sety(tp, 0.05), 14, {"r": 1, "sp": 5, "s": 1, "T": 1.1, "op": 0.36})
			escombros(tp, 10, {"sp": 6, "up": 2})
			C.shake(0.2)
			for x in foes(f):
				if C.hd(x.position, tp) < 3.3:
					herir(f, x, 30.0, {"stun": 1.0, "knock": out_dir(tp, x.position) * 8.0, "up": 4.0})
					C.tag(x, "DERRIBADO", _ga()))


# ESTRUENDO
func _aire_g_0_3(f):
	var h: Vector3 = ctr(f)
	var fw: Vector3 = f.fwd()
	for i in 4:
		later(i * 0.07 + 0.001, func():
			var q: Vector3 = h + fw * (1.2 + i * 1.9)
			var m := capaVientoAire(g_torus(1, 0.09, 8, 48), 0xffffff, 0.7, 3)
			m.global_position = q
			m.look_at(q + fw, JY, true)
			var s := {"t": 0.0}
			fx_t(0.32, func(u, dt):
				if not is_instance_valid(m):
					return
				m.scale = Vector3.ONE * ((1.2 + i * 0.7) * (0.5 + u * 0.8))
				op(m, 0.7 * (1 - u))
				s["t"] += dt * 4
				capa_t(m, s["t"])
				m.global_position += fw * (dt * 6), func(): quitar(m)))
	rafagaConoAire(h + fw * 0.5, fw, 8, 0.55, {"n": 22, "h": 0.8, "bend": 0.05, "T": 0.25, "op": 0.45})
	for i in range(1, 6):
		later(i * 0.05 + 0.001, func(): polvo(sety(f.position + fw * (i * 1.4), 0.05), 2, {"r": 0.3 + i * 0.3, "dir": fw, "sp": 3, "s": 0.6, "T": 0.8, "op": 0.25}))
	C.shake(0.15)
	cono(f, 8.0, 0.55, func(x, _v, _d):
		herir(f, x, 14.0, {"stun": 1.2})
		sx_set(x, "vuln", 1.2)
		C.tag(x, "ATURDIDO", _ga()))


# CORRIENTE
func _aire_g_1_0(f):
	var x = tgt(f, 13.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var d: float = C.hd(f.position, x.position)
	var dir: Vector3 = sety(x.position - f.position, 0).normalized()
	var pull := d > 5.5
	var fa: Vector3 = ctr(x) if pull else ctr(f)
	var fb: Vector3 = ctr(f) if pull else ctr(x)
	var fd := (fb - fa).normalized()
	var L := fa.distance_to(fb)
	for i in 26:
		var a := fa + Vector3((randf() - 0.5) * 1.4, (randf() - 0.5) * 1.4, (randf() - 0.5) * 1.4)
		hebraAire(curvaRafagaAire(a, fd, L * (0.7 + randf() * 0.4), {"bend": 0.35, "lift": 0.3}), {"w": 0.008 + randf() * 0.016, "T": 0.4 + randf() * 0.15, "del": randf() * 0.25, "len": 0.35, "op": 0.55})
	polvo(sety(x.position, 0.05), 10, {"r": 0.6, "dir": sety(fd, 0).normalized(), "sp": 4 if pull else 3, "s": 0.8, "T": 1, "op": 0.3})
	if pull:
		var v0: Vector3 = x.position
		fx_t(0.42, func(u, _dt):
			if not C.alive(x):
				return
			var tg: Vector3 = f.position + dir * 1.6
			var e := 1.0 - pow(1.0 - u, 2.5)
			x.position.x = v0.x + (tg.x - v0.x) * e
			x.position.z = v0.z + (tg.z - v0.z) * e
			x.vel = Vector3.ZERO
			x.yaw = atan2(f.position.x - x.position.x, f.position.z - x.position.z)
			if randf() < 0.5:
				polvo(sety(x.position, 0.05), 1, {"r": 0.3, "s": 0.6, "T": 0.8, "op": 0.28}))
		aturdir(x, 0.4)
	else:
		C.empujar(x, dir * 16.0, 2.0)
	herir(f, x, 12.0)
	C.tag(x, "ATRAÍDO" if pull else "EMPUJADO", _ga())


# ESCUDO DE VIENTO
func _aire_g_1_1(f):
	sx_set(f, "windSh", 3.0)
	var sh := capaVientoAire(g_sphere(1.15, 32, 20), 0xeef8ff, 0, 2.5)
	var st := {"t": 0.0}
	area({"dur": 3.0, "upd": func(t, dt):
		if not is_instance_valid(sh):
			return
		sh.global_position = ctr(f)
		st["t"] += dt
		capa_t(sh, st["t"])
		op(sh, 0.32 * minf(1.0, minf(t * 5, (3 - t) * 3)))
		if randf() < dt * 9:
			remolinoHebrasAire(ctr(f), 1.1, {"n": 2, "y0": -0.9, "alto": 1.8, "sube": 0.3, "T": 0.4, "arc": 2.5, "op": 0.5})
		if randf() < dt * 5:
			polvo(sety(f.position, 0.05), 1, {"r": 0.8, "sp": 1.5, "s": 0.6, "T": 0.9, "op": 0.22}),
		"end": func(): quitar(sh)})


# ASFIXIA
func _aire_g_1_2(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	sx_set(x, "asfix", 3.0)
	cegar(x, 3.0)
	sx_set(x, "noRegen", 3.0)
	C.tag(x, "ASFIXIA", _ga())
	var b := capaVientoAire(g_sphere(0.34, 24, 16), 0xeef8ff, 0, 4)
	var st := {"t": 0.0}
	area({"dur": 3.0, "tick": 0.5, "upd": func(t, dt):
		if not is_instance_valid(b):
			return
		if not C.alive(x):
			b.visible = false
			return
		var hp := sety(ctr(x), x.position.y + 1.65)
		b.global_position = hp
		st["t"] += dt
		capa_t(b, st["t"])
		op(b, 0.75 * minf(1.0, minf(t * 5, (3 - t) * 3)))
		if randf() < dt * 8:
			remolinoHebrasAire(hp, 0.32, {"n": 1, "y0": -0.15, "alto": 0.3, "T": 0.35, "arc": 4, "w": 0.006, "op": 0.6, "len": 0.6}),
		"on_tick": func():
			if C.alive(x):
				herir(f, x, 8.0, {"dot": true}),
		"end": func(): quitar(b)})


# RÁFAGA ASCENDENTE
func _aire_g_1_3(f):
	var x = tgt(f, 10.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var q: Vector3 = sety(x.position, 0)
	herir(f, x, 18.0, {"lift": 10.5})
	for o in alrededor(f, x, q, 2.2):
		herir(f, o, 12.0, {"lift": 8.0})
	sx_set(x, "noBlk", 2.4)
	C.tag(x, "EN EL AIRE", _ga())
	remolinoHebrasAire(sety(q, 0.2), 0.9, {"n": 22, "y0": 0, "alto": 0.6, "sube": 3.2, "arc": 6, "T": 0.55, "op": 0.6})
	polvo(sety(q, 0.05), 12, {"r": 0.7, "sp": 3.5, "up": 1.2, "s": 0.9, "T": 1.1, "op": 0.34})
	escombros(q, 8, {"sp": 2, "up": 7})
	var d: Vector3 = sety(x.position - f.position, 0)
	var L := d.length()
	lanzar_self(f, d.normalized() * (maxf(0.0, L - 1.3) / 0.55), 10.5)
	f.aire_n = 0
	f.salto_v = false
	f.lanz_o = null
	f.rec = 0.2
	f.play("Aire_M_SaltoInicio", 0.05, 1.6, true)
	polvo(sety(f.position, 0.05), 6, {"r": 0.4, "sp": 2.5, "s": 0.7, "T": 0.9, "op": 0.3})
	if f.jug:
		C.evento("¡ATÁCALO MIENTRAS CAEN!", Color("9ff3df"), 0.7)


# HURACÁN (v:E)
func _aire_v_E(f):
	f.play("Aire_K_GS_high_spin_attack", 0.05, 1.1, true)
	fx_t(0.7, func(u, _dt):
		var tp := tip(f)
		hebraAire(curvaRafagaAire(tp, -f.fwd(), 1.4 + u * 2, {"bend": 0.6}), {"w": 0.015, "T": 0.3, "len": 0.5, "op": 0.65})
		if randf() < 0.6:
			polvo(sety(f.position, 0.05), 1, {"r": 0.8 + u * 2, "sp": 3, "s": 0.9, "T": 0.9, "op": 0.3}))
	fx_t(2.2, func(_u, dt):
		if randf() < dt * 22:
			remolinoHebrasAire(sety(f.position, f.position.y + 0.2), 1.6 + randf() * 2.6, {"n": 2, "y0": 0, "alto": 2.2, "sube": 0.4, "arc": 2.2, "T": 0.45, "w": 0.016, "op": 0.55})
		if randf() < dt * 14:
			var an := randf() * 6.28
			var r := 2 + randf() * 2.5
			polvo(Vector3(f.position.x + cos(an) * r, 0.05, f.position.z + sin(an) * r), 1, {"dir": Vector3(-sin(an), 0, cos(an)), "sp": 4, "s": 0.9, "T": 0.9, "op": 0.3})
		for o in foes(f):
			if (o.position).distance_to(f.position) > 4.8:
				continue
			var d: Vector3 = sety(f.position - o.position, 0)
			var tg := Vector3(-d.z, 0, d.x).normalized()
			o.vel += tg * (dt * 18) + d.normalized() * (dt * 6),
		func():
			var c: Vector3 = f.position
			for i in 20:
				var d := Vector3(randf() - 0.5, 0.05, randf() - 0.5).normalized()
				hebraAire(curvaRafagaAire(c + Vector3(0, 0.3 + randf() * 1.4, 0) + d * 0.6, d, 4 + randf() * 2, {"bend": 0.4}), {"w": 0.014, "T": 0.32, "len": 0.45, "op": 0.6})
			polvo(sety(c, 0.05), 16, {"r": 1.5, "sp": 6, "s": 1.1, "T": 1.1, "op": 0.34})
			escombros(c, 10, {"r": 3, "sp": 6, "up": 2})
			for o in foes(f):
				if o.position.distance_to(f.position) <= 5.0:
					danio(f, o, 6.0, {"emp": 14.0, "fuerte": true}))

