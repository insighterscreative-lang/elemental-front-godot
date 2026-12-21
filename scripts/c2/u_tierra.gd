class_name C2UTierra
extends C2UFuego
## Ultis de tierra: TERREMOTO, LLUVIA DE ESCOMBROS, PRISIÓN DE ROCA, HUNDIMIENTO (tal cual el prototipo)

const FT := "brightness(.82) sepia(.35) saturate(.9)"


func ov(c: Color, a: float) -> void:
	_capa()
	_blanco.color = Color(c.r, c.g, c.b, a)


func _fin_t(x, t := 1.2) -> void:
	girar(x, 0)
	x.m.position = Vector3.ZERO
	x.position.y = 0
	x.paral = 0.0
	limpiarTerreno(2.5)
	if C.alive(x):
		aturdir(x, t)
		x.st = "down"
		x.st_t = t


# TERREMOTO
func _tierra_g_2_0(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var c0: Vector3 = f.position
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var esp := []
	var S := {"pil": null}
	var te := [2.25, 2.3, 2.36, 2.41, 2.47, 2.52, 2.58]
	ultCine(f, x, "TERREMOTO", 7.4, func(u, _dt):
		efectosUlt(u, FT)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(FT)
			f.play("TR_e_esfuerzo", 0.2, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(c0 + dir * 2.4 + sd * 1.4, 0.5), ctr(f), true))
		una(u, "b", 0.55, func():
			f.play("TR_planta", 0.04, 1, true)
			cuadroImpacto(u)
			u["sk"] = 1.6
			C.cam_punch = 5.0
			crater(c0 + dir * 0.6, 1.3, 8, 0.15)
			fractura(c0 + dir * 1.2, xp, 1.1, {"w": 0.3})
			for i in 3:
				var a := (i - 1) * 0.9
				fractura(c0, c0 + dir.rotated(JY, PI + a) * 4, 0.9)
			var m2 := c0.lerp(xp, 0.5)
			cam(u, sety(m2 + sd * 6, 2.2), sety(m2, 0.3), true))
		if t > 0.55 and t < 1.8:
			u["sk"] = maxf(u["sk"], 0.5)
			u["cam"]["p"] += dir * (rdt * 1.5)
		una(u, "c", 1.7, func():
			crater(xp, 2.3, 12, 0.3)
			x.play("TR_v_doblado", 0.1, 1, true)
			u["sk"] = 1.4
			cam(u, sety(xp + dir * -3 + sd * 1.5, 1.2), ctr(x), true))
		if t > 1.7 and t < 2.2:
			x.position.y = -(t - 1.7) * 0.3
		for i in te.size():
			una(u, "e%d" % i, te[i], func():
				var a := i / 7.0 * 6.28 + 0.4
				var r := 1.3 + randf() * 0.5
				var base := xp + Vector3(cos(a) * r, 0, sin(a) * r)
				var tc := ctr(x) + Vector3((randf() - 0.5) * 0.3, (randf() - 0.3) * 0.5, (randf() - 0.5) * 0.3)
				esp.append(espina(base, base + (tc - base) * 1.9))
				golpeUlt(f, x, 5)
				u["sk"] = 1.0
				u["hs"] = 0.06
				if i == 0:
					x.play("TR_v_impacto2", 0.03, 1, true)
					x.paral = C.t_now + 99
					cuadroImpacto(u))
		if t > 2.25 and t < 3.5:
			var a := (t - 2.25) * 1.2
			cam(u, xp + Vector3(cos(a) * 3.4, 1.2 + (t - 2.25) * 0.4, sin(a) * 3.4), ctr(x))
			if t > 2.6 and t < 2.62:
				u["kb"] = 0.6
				u["k"] = 0.6
		una(u, "f", 3.5, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			for m in esp:
				if not is_instance_valid(m):
					continue
				escombros(sety(m.global_position, 0.5), 4, {"sp": 3, "up": 2})
				var mm: MeshInstance3D = m
				fx_t(0.3, func(uu, _d):
					if is_instance_valid(mm):
						mm.scale = Vector3.ONE * maxf(0.01, 1 - uu), func(): quitarYa(mm))
			x.paral = 0.0
			x.play("TR_v_doblado", 0.1, 1, true))
		una(u, "g", 3.85, func():
			var pil := solida(g_cyl(0.7, 1.1, 4, 7), _mat_tierra())
			pil.global_position = sety(xp, -2.2)
			TERR.append(pil)
			S["pil"] = pil
			cuadroImpacto(u)
			u["sk"] = 2.0
			golpeUlt(f, x, 20)
			x.play("TR_v_vuelo2", 0.05, 1, true)
			escombros(xp, 14, {"sp": 6, "up": 7})
			polvo(sety(xp, 0.05), 18, {"r": 1.2, "sp": 5, "s": 1.3, "T": 1.3, "op": 0.4})
			cam(u, sety(xp + sd * 7 + dir * -2, 1), sety(xp, 4), true))
		if u["hechos"].has("g") and t < 5.4:
			var uu := minf(1.0, (t - 3.85) / 0.2)
			if S["pil"] != null and is_instance_valid(S["pil"]):
				S["pil"].global_position.y = -2.2 + uu * 3.2
			var v := minf(1.0, (t - 3.85) / 1.55)
			if t < 4.6:
				var e := minf(1.0, (t - 3.85) / 0.75)
				x.position.y = 1.8 + (1 - (1 - e) * (1 - e)) * 5
				if t > 4.2:
					u["kb"] = 0.5
					u["k"] = 0.5
			else:
				var e := (t - 4.6) / 0.8
				x.position.y = 6.8 * (1 - e * e)
				u["kb"] = 1.0
				u["k"] = 1.0
			girar(x, -v * PI * 1.4)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 5)
		una(u, "g2", 4.7, func():
			var pil = S["pil"]
			if pil != null and is_instance_valid(pil):
				escombros(sety(pil.global_position, 1.5), 20, {"sp": 4, "up": 3})
				fx_t(0.4, func(uu, _d):
					if is_instance_valid(pil):
						pil.scale = Vector3(1, 1 - uu * 0.9, 1), func(): quitarYa(pil)))
		una(u, "h", 5.4, func():
			x.position = sety(xp, 0)
			x.play("TR_v_tendido", 0.03, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.12, 0)
			u["sk"] = 2.0
			polvo(sety(xp, 0.05), 24, {"r": 1.5, "sp": 5, "s": 1.4, "T": 1.6, "op": 0.42})
			escombros(xp, 12, {"sp": 5, "up": 4})
			cam(u, sety(xp + sd * 4 + dir * -1, 1.2), sety(xp, 0.4), true)
			golpeUlt(f, x, 25))
		una(u, "i", 6.2, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		u["fin"] = func(): _fin_t(x))


# LLUVIA DE ESCOMBROS
func _tierra_g_2_1(f):
	var x = tgt(f, 14.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var c0: Vector3 = f.position
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var mid := c0.lerp(xp, 0.45)
	var R := []
	var pila := []
	var S := {"gran": null}
	var y0: float = f.yaw
	ultCine(f, x, "LLUVIA DE ESCOMBROS", 8.6, func(u, _dt):
		efectosUlt(u, FT)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(FT)
			f.play("TR_e_esfuerzo", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(c0 + dir * 2 + sd * 0.8, 0.3), sety(ctr(f), 1.3), true))
		if t < 2.1:
			f.yaw = y0 + (randf() - 0.5) * 0.04 * minf(1.0, t)
			u["sk"] = maxf(u["sk"], 0.15 + t * 0.2)
		for i in 9:
			una(u, "r%d" % i, 0.3 + i * 0.17, func():
				var a := i / 9.0 * 6.28 + 0.3
				var r := 3 + (i % 3) * 1.4
				var p := mid + Vector3(cos(a) * r, 0, sin(a) * r)
				crater(p, 0.9, 6, 0.15)
				var m := rocaM(0.45 + randf() * 0.35)
				m.global_position = sety(p, 0.2)
				TERR.append(m)
				R.append({"m": m, "p": p, "y1": 3.2 + randf() * 1.4, "t0": u["t"], "rot": Vector3(randf(), randf(), randf())})
				u["sk"] = 0.6)
		for o in R:
			if o.get("vuela", false):
				continue
			var m = o["m"]
			if not is_instance_valid(m):
				continue
			var uu := minf(1.0, (t - o["t0"]) / 1.4)
			var e := uu * uu * (3 - 2 * uu)
			var p: Vector3 = o["p"]
			m.global_position = Vector3(p.x + sin(t * 13 + o["y1"]) * 0.03, 0.2 + (o["y1"] - 0.2) * e, p.z)
			m.rotation.x += rdt * o["rot"].x
			m.rotation.y += rdt * o["rot"].y
			if randf() < 0.1:
				escombros(sety(m.global_position, m.global_position.y - 0.4), 1, {"sp": 1, "up": 0})
		una(u, "b", 1.25, func(): cam(u, sety(mid + sd * -11, 2.5), sety(mid, 2.6), true))
		una(u, "c", 2.2, func():
			f.play("TR_e_lanza", 0.08, 1, true)
			f.yaw = y0
			cam(u, sety(xp + sd * 5 + dir * -2, 1.8), sety(xp, 1), true))
		for i in R.size():
			var o: Dictionary = R[i]
			var m = o["m"]
			if not is_instance_valid(m):
				continue
			var tt := 2.25 + i * 0.24
			if t > tt and not o.get("vuela", false):
				o["vuela"] = true
				o["a"] = m.global_position
				o["t1"] = t
				var k := pila.size()
				o["dest"] = xp + Vector3((randf() - 0.5) * 0.9, 0.25 + int(k / 3) * 0.32, (randf() - 0.5) * 0.9)
				pila.append(o)
			if o.get("vuela", false) and not o.get("llego", false):
				var uu := minf(1.0, (t - o["t1"]) / 0.22)
				m.global_position = (o["a"] as Vector3).lerp(o["dest"], uu)
				m.global_position.y += sin(uu * PI) * 0.8
				if uu >= 1:
					o["llego"] = true
					golpeUlt(f, x, 4)
					u["sk"] = 0.9
					u["hs"] = 0.05
					polvo(sety(o["dest"], 0.1), 6, {"r": 0.4, "sp": 3, "s": 1, "T": 1, "op": 0.38})
					escombros(o["dest"], 4, {"sp": 3, "up": 2})
					var k := pila.find(o)
					if k < 3:
						x.play("TR_v_lado" if k % 2 == 1 else "TR_v_doblado", 0.04, 1, true)
					elif k == 3:
						x.play("TR_v_rodilla", 0.1, 1, true)
					elif k == 5:
						x.play("TR_v_tendido", 0.1, 1, true)
						girar(x, PI / 2)
						x.m.position = Vector3(0, 0.12, 0)
		una(u, "d", 4.6, func():
			var gr := rocaM(2.1)
			gr.global_position = sety(xp, 10)
			TERR.append(gr)
			S["gran"] = gr
			cam(u, sety(xp + sd * 9 + dir * -3, 0.8), sety(xp, 5), true)
			escombros(gr.global_position, 10, {"sp": 2, "up": 0}))
		if u["hechos"].has("d") and not u["hechos"].has("e") and S["gran"] != null and is_instance_valid(S["gran"]):
			var gr = S["gran"]
			if t < 5.1:
				gr.global_position.y = 10 + sin(t * 20) * 0.05
				gr.rotation.y += rdt
			else:
				var uu := minf(1.0, (t - 5.1) / 0.32)
				gr.global_position.y = 10 - uu * uu * 8.4
				u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(gr.global_position.lerp(xp, 0.4), rdt * 8)
		una(u, "e", 5.42, func():
			cuadroImpacto(u)
			u["hs"] = 0.3
			u["sk"] = 3.0
			C.cam_punch = 9.0
			golpeUlt(f, x, 45)
			crater(xp, 3.2, 14, 0.35)
			polvo(sety(xp, 0.1), 60, {"r": 3, "sp": 9, "s": 2.4, "T": 2.6, "op": 0.55})
			escombros(xp, 30, {"sp": 8, "up": 7}))
		una(u, "f", 5.6, func(): u["ov"] = 0.0)
		if u["hechos"].has("f"):
			if t < 6.6:
				u["ov"] = minf(1.0, (t - 5.6) / 0.45)
			else:
				u["ov"] = maxf(0.0, 1 - (t - 6.6) / 0.9)
			ov(cc(0x8b7a63), u["ov"])
		una(u, "g", 6.3, func():
			for o in R:
				quitarYa(o["m"])
			if S["gran"] != null:
				quitarYa(S["gran"])
			x.position = sety(xp, 0)
			polvo(sety(xp, 0.1), 30, {"r": 3.5, "sp": 1, "s": 2.2, "T": 3, "op": 0.45})
			cam(u, sety(xp + sd * 6 + dir * -2, 1.6), sety(xp, 0.4), true))
		una(u, "h", 7.5, func():
			f.play("TR_b_fin", 0.5, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		u["fin"] = func():
			blanco(0.0)
			f.yaw = y0
			for o in R:
				quitarYa(o["m"])
			if S["gran"] != null:
				quitarYa(S["gran"])
			_fin_t(x, 1.3))


# PRISIÓN DE ROCA
func _tierra_g_2_2(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var c0: Vector3 = f.position
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var N := 11
	var M := []
	for i in N:
		var m := solida(g_box(1.15, 3.6, 0.55), _mat_tierra())
		m.visible = false
		TERR.append(m)
		M.append({"m": m, "a": i / float(N) * 6.28, "j": (randf() - 0.5) * 0.2})
	var radio := func(t: float) -> float:
		if t < 1.4:
			return 2.3
		if t < 4:
			return 2.3 - (floor((t - 1.4) * 2.5) / 6.5) * 1.3 * ((t - 1.4) / 2.6) * 1.3
		if t < 4.6:
			return maxf(0.42, 1 - (t - 4) * 1.1)
		return 0.42
	var oscs := [0, 0.9, -0.7, 1.6, -1.4, 2.4, -2.2, 0.4]
	ultCine(f, x, "PRISIÓN DE ROCA", 8, func(u, _dt):
		var t: float = u["t"]
		var rdt: float = u["rdt"]
		efectosUlt(u, ("brightness(%.2f) sepia(.4) contrast(1.2)" % maxf(0.18, 0.6 - maxf(0.0, t - 1) * 0.11)) if (t > 1 and t < 4.6) else FT)
		una(u, "a", 0, func():
			filtroC(FT)
			f.play("TR_e_lanza", 0.2, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(c0.lerp(xp, 0.5) + sd * 7, 2.4), sety(xp, 1.2), true))
		var r: float = radio.call(t)
		for i in M.size():
			var o: Dictionary = M[i]
			var m = o["m"]
			if not is_instance_valid(m):
				continue
			var st := 0.2 + i * 0.06
			if t < st:
				continue
			m.visible = true
			var uu := minf(1.0, (t - st) / 0.35)
			var inc := minf(0.35, 0.12 + (2.3 - r) * 0.2)
			m.global_position = Vector3(xp.x + cos(o["a"]) * r, -1.9 + uu * 3.6, xp.z + sin(o["a"]) * r)
			if not o.has("v"):
				m.rotation = Vector3(0, -o["a"] + PI / 2, 0)
				m.rotate_object_local(Vector3(1, 0, 0), -inc + o["j"] * 0.3)
			if uu < 1 and randf() < 0.3:
				escombros(sety(m.global_position, 0.1), 1, {"sp": 2, "up": 2})
		una(u, "b", 0.9, func():
			u["sk"] = 1.0
			crater(xp, 2.8, 10, 0.1))
		una(u, "c", 1.3, func():
			x.play("TR_v_empuja", 0.15, 1, true)
			u["yb"] = x.yaw
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * -0.75, hx.y + 0.35), sety(hx + x.fwd() * 1.5, hx.y - 0.3), true))
		if t > 1.3 and t < 4.6:
			var k := int((t - 1.3) * 2.2)
			x.yaw = u["yb"] + oscs[k % 8]
			if t > 2.6:
				una(u, "c%d" % k, t, func(): x.play("TR_v_sujeto" if k % 2 == 1 else "TR_v_empuja", 0.08, 1, true))
			var hx := wp(x, "Head")
			var rr := minf(0.75, r * 0.5)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(hx + x.fwd() * -rr, hx.y + 0.35), rdt * 6)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(sety(hx + x.fwd() * 1.5, hx.y - 0.3), rdt * 4)
			if randf() < 0.25:
				u["sk"] = 0.5 + (t - 1.3) * 0.2
				escombros(sety(xp, 3), 2, {"sp": 0.5, "up": -1, "r": r * 1.5})
				polvo(sety(xp, 2.5), 1, {"r": r * 0.7, "sp": 0.5, "s": 0.8, "T": 1, "op": 0.3})
			if t > 3.6 and randf() < 0.2:
				golpeUlt(f, x, 2)
		una(u, "d", 4, func(): x.play("TR_v_rodilla", 0.25, 1, true))
		una(u, "e", 4.5, func():
			cuadroImpacto(u)
			u["sk"] = 2.4
			golpeUlt(f, x, 30))
		una(u, "f", 4.7, func(): cam(u, sety(xp + sd * 7 + dir * -2.5, 1.6), sety(xp, 1.6), true))
		if t > 4.7 and t < 5.4:
			u["sk"] = 0.6 + (t - 4.7)
			if randf() < 0.4:
				escombros(sety(xp, 1 + randf() * 2), 2, {"sp": 2, "up": 1, "r": 1})
		una(u, "g", 5.4, func():
			cuadroImpacto(u)
			u["hs"] = 0.3
			u["sk"] = 2.6
			C.cam_punch = 7.0
			golpeUlt(f, x, 25)
			for o in M:
				if not is_instance_valid(o["m"]):
					continue
				var v: Vector3 = sety(o["m"].global_position - xp, 0).normalized() * (5 + randf() * 3)
				v.y = 3 + randf() * 3
				o["v"] = v
				o["w"] = Vector3(randf() * 4, randf() * 4, randf() * 4)
			polvo(sety(xp, 0.1), 40, {"r": 1.5, "sp": 7, "s": 1.8, "T": 2, "op": 0.45})
			escombros(xp, 26, {"sp": 8, "up": 7}))
		if u["hechos"].has("g"):
			for o in M:
				if not o.has("v") or not is_instance_valid(o["m"]):
					continue
				var m = o["m"]
				var v: Vector3 = o["v"]
				v.y -= 14 * rdt * u["k"]
				o["pos"] = (o.get("pos", m.global_position) as Vector3) + v * (rdt * u["k"])
				var p: Vector3 = o["pos"]
				if p.y < 0.3:
					p.y = 0.3
					v = Vector3.ZERO
				o["pos"] = p
				o["v"] = v
				m.global_position = p
				var mov := 1.0 if v.length_squared() > 0 else 0.0
				m.rotation.x += o["w"].x * rdt * mov
				m.rotation.z += o["w"].z * rdt * mov
		una(u, "h", 6.1, func():
			var hx := wp(x, "Head")
			cam(u, sety(xp + dir * -2.2 + sd * 1, 1), sety(hx, hx.y - 0.3), true))
		una(u, "i", 7, func():
			f.play("TR_b_fin", 0.5, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		u["fin"] = func():
			for o in M:
				quitarYa(o["m"])
			limpiarTerreno(2.5)
			if C.alive(x):
				aturdir(x, 1.5))


# HUNDIMIENTO
func _tierra_g_2_3(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var c0: Vector3 = f.position
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var S := {"roca": null}
	var top := sety(xp + dir * -0.6, 7.5)
	ultCine(f, x, "HUNDIMIENTO", 8, func(u, _dt):
		efectosUlt(u, FT)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(FT)
			f.play("TR_e_esfuerzo", 0.3, 1, true)
			x.play("TR_v_busca", 0.3, 1, true)
			u["yb"] = x.yaw
			var hx := wp(x, "Head")
			cam(u, sety(hx + dir * -1.8 + sd * 0.8, hx.y), sety(hx, hx.y - 0.5), true))
		for i in 6:
			una(u, "f%d" % i, 0.2 + i * 0.12, func():
				var a := i / 6.0 * 6.28 + 0.5
				fractura(xp, xp + Vector3(cos(a) * 3.2, 0, sin(a) * 3.2), 0.7, {"w": 0.16})
				u["sk"] = 0.5)
		una(u, "b", 1.1, func(): crater(xp, 2.4, 12, 0.55))
		if t < 2.6:
			x.yaw = u["yb"] + sin(t * 3.2) * 0.8
			x.position.y = -minf(0.75, maxf(0.0, t - 0.8) * 0.45)
			if randf() < 0.2:
				polvo(sety(xp, 0.05), 2, {"r": 1.4, "sp": 1, "s": 1, "T": 1.2, "op": 0.32})
			u["sk"] = maxf(u["sk"], 0.25)
			var hx := wp(x, "Head")
			if u["cam"] != null:
				u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(sety(hx, hx.y - 0.4), rdt * 3)
		una(u, "c", 1.7, func(): cam(u, sety(xp + dir * 1.5 + sd * 2, 1), sety(c0, 1), true))
		una(u, "c2", 1.85, func():
			f.m.visible = false
			polvo(sety(c0, 0.05), 12, {"r": 0.6, "sp": 3, "s": 1, "T": 1, "op": 0.35})
			escombros(c0, 6, {"sp": 3, "up": 5}))
		una(u, "d", 2.6, func():
			x.play("TR_v_mira", 0.3, 1, true)
			face(x, sety(top, 0))
			var roca := rocaM(1.5)
			roca.global_position = top
			TERR.append(roca)
			S["roca"] = roca
			f.m.visible = true
			f.position = sety(top, top.y + 1.3)
			face(f, xp)
			f.play("TR_b_fin", 0.05, 1, true)
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * -0.9, hx.y - 0.1), top, true))
		var roca = S["roca"]
		var viva: bool = roca != null and is_instance_valid(roca)
		if u["hechos"].has("d") and t < 3.6 and viva:
			roca.global_position.y = top.y + sin(t * 2) * 0.12
			roca.rotation.y += rdt * 0.4
			f.position.y = roca.global_position.y + 1.3
			if randf() < 0.3:
				escombros(sety(roca.global_position, roca.global_position.y - 1.2), 1, {"sp": 0.5, "up": -1})
		una(u, "e", 3.6, func():
			f.play("TR_e_patada1", 0.08, 1, true)
			cam(u, sety(top + sd * 4.5, top.y + 0.8), sety(top, top.y + 0.8), true))
		if u["hechos"].has("e") and not u["hechos"].has("g"):
			var uu := minf(1.0, (t - 3.6) / 0.35)
			f.position.y = top.y + 1.3 + sin(uu * PI) * 1.2
		una(u, "f2", 3.8, func():
			u["sk"] = 0.8
			escombros(sety(top, top.y + 1), 6, {"sp": 3, "up": 1})
			polvo(sety(top, top.y + 1), 4, {"r": 0.5, "sp": 2, "s": 0.8, "T": 0.8, "op": 0.35}))
		una(u, "g", 3.95, func():
			f.play("TR_e_patada2", 0.04, 1, true)
			cuadroImpacto(u)
			u["hs"] = 0.15
			u["sk"] = 1.6
			C.cam_punch = 6.0
			escombros(sety(top, top.y + 1), 10, {"sp": 5, "up": 1})
			if viva:
				u["r0"] = roca.global_position
			cam(u, sety(xp + sd * 8 + dir * -3, 1.4), xp.lerp(top, 0.5), true))
		if u["hechos"].has("g") and not u["hechos"].has("h") and viva and u.has("r0"):
			var uu := minf(1.0, (t - 3.95) / 0.28)
			roca.global_position = (u["r0"] as Vector3).lerp(sety(xp, 0.6), uu * uu)
			roca.rotation.x += rdt * 8
			f.position.y = top.y + 1.3 - uu * 1.5
			if randf() < 0.6:
				polvo(roca.global_position, 1, {"r": 0.5, "sp": 0.5, "s": 1, "T": 0.5, "op": 0.3})
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(roca.global_position, rdt * 10)
		una(u, "h", 4.23, func():
			cuadroImpacto(u)
			u["hs"] = 0.35
			u["sk"] = 3.0
			C.cam_punch = 9.0
			golpeUlt(f, x, 50)
			crater(xp, 3.4, 14, 0.5)
			polvo(sety(xp, 0.1), 50, {"r": 2.5, "sp": 8, "s": 2, "T": 2.2, "op": 0.5})
			escombros(xp, 34, {"sp": 9, "up": 8})
			x.play("TR_v_tendido", 0.03, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.1, 0)
			x.position.y = -0.4
			if viva:
				roca.scale = Vector3(1.2, 0.5, 1.2)
			cam(u, sety(xp + sd * 6 + dir * -2, 2), sety(xp, 0.3), true))
		if u["hechos"].has("h") and t < 5.2:
			var uu := (t - 4.23) / 0.9
			f.position.y = maxf(0.0, top.y - 0.2 - uu * uu * top.y * 1.2)
			f.position.x = xp.x - dir.x * (2 + uu)
			f.position.z = xp.z - dir.z * (2 + uu)
		una(u, "i", 5.2, func():
			f.position.y = 0
			f.play("TR_planta", 0.05, 1, true)
			polvo(sety(f.position, 0.05), 10, {"r": 0.6, "sp": 3, "s": 1, "T": 1, "op": 0.35})
			var rc = S["roca"]
			if rc != null and is_instance_valid(rc):
				escombros(rc.global_position, 18, {"sp": 4, "up": 3})
				quitarYa(rc)
				S["roca"] = null)
		una(u, "j", 6.2, func():
			f.play("TR_b_fin", 0.5, 1, true)
			cam(u, sety(f.position + dir * -2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		u["fin"] = func():
			f.m.visible = true
			f.position.y = 0
			if S["roca"] != null:
				quitarYa(S["roca"])
			_fin_t(x, 1.3))
