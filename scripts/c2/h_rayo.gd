class_name C2HRayo
extends C2HAire
## Rayo: habilidades del prototipo pasadas tal cual (lógica y efectos)


func _gr() -> Color:
	return cc(GC["rayo"])


func enemigos_cerca(f, p: Vector3, r: float) -> Array:
	var l := []
	for o in C.rivales(f):
		if not o.dead and o.position.distance_to(p) <= r and absf(o.position.y - p.y) < 2.6:
			l.append(o)
	return l


# INSTINTO VOLTAICO
func _rayo_g_0_0(f):
	sx_set(f, "dodge", 4.0)
	electroCuerpo(f, 10)


# TOQUE PARALIZANTE
func _rayo_g_0_1(f):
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
		var L := maxf(0.0, d.length() - 1.0)
		f.position = p0 + d.normalized() * (L * minf(1.0, u * 1.15))
		face(f, x.position)
		var h := wp(f, "LeftHand")
		chispazo(h, h + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5, COLS["rayo"]),
		func():
			if not C.alive(f) or not C.alive(x):
				return
			f.play("L_Toque" if f.m.has("L_Toque") else "Aire_M_CastF", 0.05, 1.0, true)
			f.st = "cast"
			f.st_t = 0.55
			var h := wp(f, "LeftHand")
			if C.hd(x.position, f.position) < 1.9:
				for i in 6:
					chispazo(h, puntoCuerpo(x), COLS["rayo"])
				electroCuerpo(x, 8)
				herir(f, x, 20.0, {"stun": 1.3})
				x.paral = C.t_now + maxf(1.3, x.st_t)
				C.tag(x, "PARALIZADO", _gr())
				C.shake(0.15)
			else:
				whiff(f))


# GUARDIA CONDUCTORA
func _rayo_g_0_2(f):
	sx_set(f, "guardiaC", 5.0)
	f.set_meta("gcN", 0)
	C.poner_guardia(f, true)
	var t := tip(f)
	var h := manoP(f)
	for i in 6:
		chispazo(h, t, COLS["rayo"], 0.9)
	electroEnvolver(f, 6)


# PULSO NERVIOSO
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
		var h := wp(f, "RightHand")
		for i in 4:
			chispazo(h, puntoCuerpo(x), COLS["rayo"], 0.8)
		herir(f, x, 10.0, {"stun": 0.3})
		sx_set(x, "invertido", 2.0)
		electroEnvolver(x, 8)
		C.tag(x, "CONTROLES INVERTIDOS", _gr())
		C.shake(0.15))


# DESTELLO
func _rayo_g_1_0(f):
	var x = tgt(f, 11.0)
	var a: Vector3 = f.position
	var dir: Vector3 = sety(x.position - a, 0) if x != null else f.fwd()
	var L := minf(10.0, (dir.length() if x != null else 7.0) + 2.5)
	dir = dir.normalized()
	var en := sety(a + dir * L, 0)
	for y in foes(f):
		if seg_dist(sety(y.position, 0), sety(a, 0), en) < 1.8:
			herir(f, y, 42.0, {"stun": 0.5})
	rayo(sety(a, 1), sety(en, 1), GC["rayo"], 0.4, 0.016, 3)
	f.position = en
	f.inv = 0.3
	if x != null:
		face(f, x.position)
	else:
		f.yaw = atan2(dir.x, dir.z)
	C.shake(0.2)


# SUELO CARGADO
func _rayo_g_1_1(f):
	var SR := 3.0
	var gl := OmniLight3D.new()
	gl.light_color = cc(COLS["rayo"])
	gl.light_energy = 0
	gl.omni_range = 7
	C.add_child(gl)
	later(5, func(): quitar(gl))
	for i in 12:
		var a := i / 12.0 * 6.28
		arcoSuelo(f.position, Vector3(cos(a), 0, sin(a)), SR)
	area({"dur": 5.0, "tick": 0.25, "upd": func(_t, _dt):
		if is_instance_valid(gl):
			gl.global_position = sety(f.position, 0.4)
			gl.light_energy = (4 + randf() * 6) / 6.0
		for k in 2:
			if randf() < 0.8:
				var an := randf() * 6.28
				var rr := randf() * SR * 0.85
				var p: Vector3 = f.position + Vector3(sin(an) * rr, 0, cos(an) * rr)
				arcoSuelo(p, Vector3(sin(an + 1.6), 0, cos(an + 1.6)), 0.8 + randf() * 1.2)
				if randf() < 0.25:
					chispazo(sety(p, 0.05), sety(p, 0.4 + randf() * 0.6) + Vector3((randf() - 0.5) * 0.3, 0, (randf() - 0.5) * 0.3), COLS["rayo"], 0.7),
		"on_tick": func():
			if not C.alive(f):
				return
			for x in foes(f):
				if C.hd(x.position, f.position) < SR and x.position.y < 0.6:
					lento(x, 0.35, 0.55)
					sx_set(x, "noDash", 0.35)
					herir(f, x, 3.0, {"dot": true})
					if randf() < 0.5:
						chispazo(sety(x.position, 0.05), puntoCuerpo(x), COLS["rayo"])})


# CAMPO REPULSOR
func _rayo_g_1_2(f):
	sx_set(f, "repulsor", 3.5)
	electroEnvolver(f, 10)
	for i in 10:
		var a := i / 10.0 * 6.28
		arcoSuelo(f.position, Vector3(cos(a), 0, sin(a)), 2.6)
	C.shake(0.15)


# PIES DE RAYO
func _rayo_g_1_3(f):
	sx_set(f, "piesR", 5.0)
	electroEnvolver(f, 8)
	for pie in ["LeftFoot", "RightFoot"]:
		var b := wp(f, pie)
		for i in 3:
			chispazo(b, b + Vector3(randf() - 0.5, randf() * 0.3, randf() - 0.5) * 0.8, COLS["rayo"], 0.7)


# RAYO ENCADENADO (v:Q)
func _rayo_v_Q(f):
	var a := manoP(f)
	var o = objetivo(f, 10.0, 0.3)
	var hechos := {}
	if o == null:
		rayo(a, frente(f, 8, 1.1), COLS["rayo"], 0.3)
		return
	for i in 3:
		if o == null:
			break
		var b: Vector3 = sety(o.position, o.position.y + 1.2)
		rayo(a, b, COLS["rayo"], 0.35, 0.045, 3)
		danio(f, o, 7.0 if i > 0 else 11.0, {"aturde": 0.45, "ignora": i > 0})
		hechos[o] = true
		a = b
		var mejor = null
		var bd := INF
		for x in C.rivales(f):
			if x.dead or hechos.has(x):
				continue
			var dd: float = x.position.distance_to(b)
			if dd < 6 and dd < bd:
				bd = dd
				mejor = x
		o = mejor
	C.shake(0.2)


# EMBESTIDA VOLTAICA (v:E)
func _rayo_v_E(f):
	var o = objetivo(f, 8.0, 0.5)
	var p0: Vector3 = f.position
	var dir: Vector3 = sety(o.position - p0, 0).normalized() if o != null else f.fwd()
	var L: float = clampf(o.position.distance_to(p0) - 1.1, 0.0, 7.0) if o != null else 5.0
	f.inv = 0.45
	if o != null:
		face(f, o.position)
	electroEnvolver(f, 8)
	if f.m.has("Aire_N_A3_V2_Embestida"):
		f.play("Aire_N_A3_V2_Embestida", 0.04, 2.4, true)
	fx_t(0.3, func(u, _dt):
		if f.dead:
			return
		f.position = p0 + dir * (L * u * u)
		electroEnvolver(f, 2)
		if randf() < 0.6:
			arcoSuelo(f.position, -dir, 1.2),
		func():
			if f.dead:
				return
			f.play("Aire_A1_V3_Estocada", 0.03, 1.7, true)
			f.st = "cast"
			f.st_t = 0.35
			later(0.12, func():
				if f.dead:
					return
				var tp := tip(f)
				for i in 4:
					chispazo(tp, tp + dir * (1 + randf()) + Vector3((randf() - 0.5) * 0.5, (randf() - 0.5) * 0.5, (randf() - 0.5) * 0.5), COLS["rayo"], 0.9)
				var ok := false
				for x in enemigos_cerca(f, f.position + dir * 1.2, 1.7):
					ok = true
					danio(f, x, 16.0, {"emp": 15.0, "fuerte": true})
					electroEnvolver(x, 10)
				if ok:
					C.shake(0.35)
					luz(tp, COLS["rayo"], 60, 0.3)))


# ONDA DE CHOQUE (v:F)
func _rayo_v_F(f):
	var p: Vector3 = f.position
	var ola := func(n: int, L: float):
		for i in n:
			var a := float(i) / n * PI * 2 + randf() * 0.3
			arcoSuelo(p, Vector3(cos(a), 0, sin(a)), L + randf() * 1.5)
	ola.call(18, 4.5)
	later(0.12, func(): ola.call(12, 3.0))
	electroEnvolver(f, 14, 1)
	luz(sety(p, 1), COLS["rayo"], 90, 0.45)
	for i in 10:
		var a := randf() * 6.28
		var r := 0.5 + randf() * 2.5
		var q := p + Vector3(cos(a) * r, 0, sin(a) * r)
		later(randf() * 0.2, func(): chispazo(sety(q, 0.05), sety(q, 0.8 + randf() * 1.2), COLS["rayo"], 0.9))
	polvo(sety(p, 0.05), 16, {"r": 0.8, "sp": 6, "s": 1.1, "T": 1, "op": 0.32})
	escombros(p, 6, {"sp": 4, "up": 3, "s": 0.04})
	for o in enemigos_cerca(f, p, 4.8):
		danio(f, o, 10.0, {"emp": 13.0, "fuerte": true})
		electroEnvolver(o, 6)
	C.shake(0.4)
	C.cam_punch = 3.0


func guardia_conductora(o, f, perfecto: bool) -> void:
	var t := tip(o)
	for i in 4:
		chispazo(t, puntoCuerpo(f), COLS["rayo"], 1)
	electroEnvolver(f, 6)
	if perfecto:
		f.paral = C.t_now + 1.5
		aturdir(f, 1.5)
		C.tag(f, "PARALIZADO", _gr())
	else:
		aturdir(f, 0.6)
	var n: int = int(o.get_meta("gcN", 0)) + 1
	o.set_meta("gcN", n)
	if n % 3 == 0:
		for y in C.rivales(o):
			if C.alive(y) and C.hd(y.position, o.position) < 7:
				chispazo(t, puntoCuerpo(y), COLS["rayo"], 1.2)
				electroEnvolver(y, 8)
				aturdir(y, 0.8)
		C.shake(0.25)
		luz(t, COLS["rayo"], 70, 0.4)
