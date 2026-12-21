class_name C2UFuego
extends C2URayo
## Ultis de fuego: IGNICIÓN, FÉNIX, HORNO, REMOLINO DE FUEGO (tal cual el prototipo)


func _tirado(x, g: Vector3) -> void:
	x.position = g
	x.play("TR_v_tendido", 0.05, 1, true)
	girar(x, PI / 2)
	x.m.position = Vector3(0, 0.15, 0)
	polvo(sety(g, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.3})


func _fin_x(x) -> void:
	girar(x, 0)
	x.m.position = Vector3.ZERO
	x.paral = 0.0
	if C.alive(x):
		aturdir(x, 1.2)
		x.st = "down"
		x.st_t = 1.2


# IGNICIÓN
func _fuego_g_2_0(f):
	var x = tgt(f, 10.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var c0: Vector3 = f.position
	var xp := c0 + dir * 1.35
	x.position = xp
	face(x, c0)
	var calor := func(v: float) -> String:
		return "brightness(%.2f) saturate(%.2f) sepia(%.2f) contrast(%.2f)" % [0.82 + v * 0.3, 1.1 + v * 0.5, 0.1 + v * 0.45, 1.05 + v * 0.15]
	ultCine(f, x, "IGNICIÓN", 8, func(u, _dt):
		efectosUlt(u, calor.call(minf(1.0, u["t"] / 5.4)))
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			f.play("TR_f_choque", 0.1, 1, true)
			x.play("TR_f_choque", 0.1, 1, true)
			u["sk"] = 0.8
			luz(sety(f.position.lerp(xp, 0.5), 1.5), 0xffd090, 80, 0.3))
		var heat := minf(1.0, t / 5.2)
		if t < 3.3:
			var k := sin(t * 9) * 0.03
			f.position = c0 + dir * k
			x.position = xp + dir * k
			if randf() < 0.25:
				fuego(f.m.hold.global_transform * (puntaLocal(f) * 0.6), 2, {"r": 0.05, "sp": 2.5, "s": 0.18, "T": 0.25, "up": -2})
			if t > 0.4:
				arderCuerpo(f, 0.2 + heat * 2.2, rdt)
			if randf() < heat * 0.6:
				fuego(c0 + Vector3((randf() - 0.5) * 8, 0.05, (randf() - 0.5) * 8), 1, {"s": 0.12, "T": 1.2, "up": 1.5, "sp": 0.2})
		if t > 1.2 and t < 6:
			tickMelena(f, rdt * u["k"], true)
		if t < 1:
			var mid := c0.lerp(xp, 0.5)
			cam(u, sety(mid + sd * (3 - t * 0.6), 1.3), sety(mid, 1.4))
		una(u, "b", 1, func():
			var h := wp(f, "Head")
			cam(u, sety(h + dir * 0.9 + sd * 0.5, h.y), h, true))
		una(u, "c", 1.9, func():
			var h := wp(x, "Head")
			cam(u, sety(h + dir * -0.9 + sd * -0.5, h.y), h, true))
		una(u, "d", 2.6, func():
			x.play("Aire_M_Guardia", 0.15, 1, true)
			var mid := c0.lerp(xp, 0.5)
			cam(u, sety(mid + sd * 4.2, 1.6), sety(mid, 1.2), true))
		una(u, "e", 2.95, func():
			x.yaw += PI
			x.play("Aire_M_Correr", 0.1, 1.2, true)
			u["xr"] = x.position)
		if u["hechos"].has("e") and not u["hechos"].has("f"):
			x.position = (u["xr"] as Vector3) + dir * ((t - 2.95) * 4.5)
		una(u, "f", 3.4, func():
			var fw: Vector3 = x.position
			f.position = fw + dir * -0.75
			face(f, fw)
			f.play("TR_f_agarra", 0.03, 1, true)
			x.play("TR_v_sujeto", 0.08, 1, true)
			x.paral = C.t_now + 99
			u["sk"] = 1.0
			for i in 8:
				fuego(sety(f.position + dir * (-i * 0.4), 1), 6, {"s": 0.6, "T": 0.4})
			u["xs"] = x.position
			cam(u, sety(x.position + dir * 2.6 + sd * 1.6, 1.4), sety(f.position.lerp(x.position, 0.5), 1.3), true))
		if u["hechos"].has("f") and t < 5.4:
			var uu := (t - 3.4) / 2
			arderCuerpo(f, 2 + uu * 5, rdt)
			arderCuerpo(x, 0.8 + uu * 2, rdt)
			fuego(ctr(f), roundi(rdt * 160 * uu), {"r": 0.5, "sp": 2 + uu * 3, "s": 0.6 + uu * 0.6, "T": 0.5, "up": 2})
			if randf() < 0.2:
				golpeUlt(f, x, 1.5)
			var a := uu * 2.2
			var mid: Vector3 = f.position.lerp(x.position, 0.5)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(mid + dir * (cos(a) * 3.2) + sd * (sin(a) * 3.2), 1.3 + uu * 0.6), rdt * 3)
			u["cam"]["m"] = sety(mid, 1.2)
			if uu > 0.7:
				u["sk"] = (uu - 0.7) * 2
		una(u, "g", 4.9, func():
			u["kb"] = 0.5
			u["k"] = 0.5
			luz(ctr(f), 0xffe0a0, 160, 0.8))
		una(u, "h", 5.4, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.8
			C.cam_punch = 8.0
			boomFuego(ctr(f), 5, 420)
			anilloFuego(f.position, 8, 0.7)
			humoF(sety(f.position, 1), 30, {"r": 2, "sp": 3, "s": 2, "s1": 3, "T": 2.4})
			golpeUlt(f, x, 50)
			quemar(x, 5.0, 10.0)
			x.paral = 0.0
			x.play("TR_v_vuelo2", 0.05, 1, true)
			u["x0"] = x.position
			f.play("TR_p_abre2", 0.03, 1, true)
			var mid: Vector3 = f.position + dir * 2.5
			cam(u, sety(mid + sd * 8, 2.4), sety(mid, 1.4), true))
		if u["hechos"].has("h") and t < 6.5:
			var uu := minf(1.0, (t - 5.4) / 1.1)
			x.position = (u["x0"] as Vector3) + dir * (uu * 7)
			x.position.y = sin(uu * PI) * 2.8
			girar(x, -uu * PI * 1.6)
			arderCuerpo(x, 2, rdt)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 4)
		una(u, "i", 6.5, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			_tirado(x, sety((u["x0"] as Vector3) + dir * 7, 0))
			u["sk"] = 1.0)
		if u["hechos"].has("i"):
			arderCuerpo(x, 1, rdt)
		una(u, "j", 6.9, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		if t > 6.9:
			arderCuerpo(f, 1.2, rdt)
			u["cam"]["p"] += dir * (rdt * 0.3)
		u["fin"] = func():
			_fin_x(x)
			sx_set(f, "melena", 4.0))


# FÉNIX
func _fuego_g_2_1(f):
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
	var F := "brightness(.85) saturate(1.2) sepia(.15)"
	var S := {"U": null}
	var propulsa := func(k := 1.0):
		var rdt: float = S["U"]["rdt"]
		for b in ["LeftFoot", "RightFoot", "LeftHand", "RightHand"]:
			fuego(wp(f, b), maxi(1, roundi(rdt * 70 * k)), {"r": 0.05, "v": Vector3(0, -3.5 * k, 0), "sp": 0.6, "s": 0.32 * k + 0.12, "s1": 1.7, "T": 0.3, "up": 2, "dr": 2.5})
	var alas := func(k: float, aleteo: float):
		var rdt: float = S["U"]["rdt"]
		var fw: Vector3 = f.fwd()
		var sdC := Vector3(-fw.z, 0, fw.x)
		var ch := wp(f, "Spine2")
		var n := roundi(rdt * 800 * k)
		for i in n:
			var tt := randf()
			var lado := 1.0 if randf() < 0.5 else -1.0
			var sw := sin(aleteo) * 0.9 * tt
			var q := ch + sdC * (lado * (0.2 + tt * 4.2)) + JY * (sin(tt * PI) * 1.1 - tt * 0.4 + sw) + fw * (-tt * tt * 1.4)
			fuego(q, 1, {"r": 0.2 + (1 - tt) * 0.2, "v": sety(fw * -2, 0.8), "sp": 0.4, "s": 0.95 - tt * 0.4, "s1": 1.5, "T": 0.38, "up": 1.5})
		var i2 := 0
		while i2 < n * 0.35:
			var tt := randf()
			var q := wp(f, "Hips") + fw * (-0.4 - tt * 3.2) + JY * (-tt * 1.2) + sdC * (sin(tt * 9 + S["U"]["t"] * 5) * tt * 0.6)
			fuego(q, 1, {"r": 0.15, "v": fw * -1.5, "sp": 0.3, "s": 0.5 - tt * 0.2, "T": 0.35})
			i2 += 1
		fuego(wp(f, "Head") + Vector3(0, 0.25, 0), roundi(rdt * 50 * k), {"r": 0.1, "v": Vector3(0, 2, 0) + fw * -1, "s": 0.45, "T": 0.4})
	ultCine(f, x, "FÉNIX", 8.2, func(u, _dt):
		S["U"] = u
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("L_Impulso" if f.m.has("L_Impulso") else "Aire_M_SaltoInicio", 0.1, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			polvo(sety(c0, 0.05), 14, {"r": 0.6, "sp": 5, "s": 1.1, "T": 1, "op": 0.35})
			fuego(sety(c0, 0.1), 40, {"r": 0.5, "sp": 4, "s": 0.7, "T": 0.5}))
		una(u, "a2", 0.25, func(): f.play("L_Vuelo" if f.m.has("L_Vuelo") else "Aire_M_Elevado", 0.2, 1, true))
		if t < 2.2:
			var uu := t / 2.2
			var e := 1 - (1 - uu) * (1 - uu)
			var a := atan2(c0.x - xp.x, c0.z - xp.z) + e * 4.2
			var r := 7 - e * 2
			f.position = Vector3(xp.x + sin(a) * r, e * 12, xp.z + cos(a) * r)
			face(f, Vector3(xp.x + sin(a + 0.2) * r, 0, xp.z + cos(a + 0.2) * r))
			propulsa.call(1.2)
			cam(u, f.position + Vector3(sin(a - 0.5) * 4, -1.5, cos(a - 0.5) * 4), ctr(f))
		una(u, "b", 1.3, func(): x.play("TR_v_mira", 0.3, 1, true))
		una(u, "c", 2.2, func():
			f.play("TR_f_reune", 0.25, 1, true)
			face(f, xp)
			u["cp"] = f.position
			cam(u, sety(f.position + f.fwd() * 3, f.position.y + 1.2), ctr(f), true))
		if u["hechos"].has("c") and t < 3.6:
			var uu := (t - 2.2) / 1.4
			f.position = u["cp"]
			f.position.y += sin(t * 3) * 0.1
			arderCuerpo(f, 1 + uu * 6, rdt)
			propulsa.call(0.5)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(ctr(f) + f.fwd() * 2, rdt * 1.5)
			if uu > 0.5:
				u["sk"] = uu - 0.5
		una(u, "d", 3.6, func():
			cuadroImpacto(u)
			u["sk"] = 1.6
			f.play("TR_f_alas", 0.08, 1, true)
			boomFuego(ctr(f), 2.5, 160)
			luz(ctr(f), 0xffa040, 220, 1.2)
			cam(u, sety(f.position + f.fwd() * 9, f.position.y - 2), ctr(f), true))
		if u["hechos"].has("d") and t < 5.5:
			alas.call(1.0, t * 7)
			arderCuerpo(f, 2, rdt)
		una(u, "e", 4.3, func():
			face(x, xp + dir * 5)
			x.play("Aire_M_Correr", 0.15, 1.2, true)
			u["xr"] = x.position
			cam(u, sety(xp + dir * 7 + sd * 2, 1.2), sety(xp, 3), true)
			u["c1"] = f.position)
		if u["hechos"].has("e") and t < 5.5:
			x.position = (u["xr"] as Vector3) + dir * ((t - 4.3) * 4.5)
			var uu := minf(1.0, (t - 4.3) / 1.2)
			var dest := sety(x.position, 0.9)
			f.position = (u["c1"] as Vector3).lerp(dest, uu * uu)
			face(f, sety(dest, f.position.y))
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(f.position.lerp(ctr(x), 0.4), rdt * 5)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(x.position + dir * 6 + sd * 2.5, 1.4), rdt * 3)
		una(u, "f", 5.5, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.8
			C.cam_punch = 8.0
			var g: Vector3 = sety(x.position, 0)
			boomFuego(sety(g, 0.8), 5.5, 480)
			anilloFuego(g, 9, 0.8)
			humoF(sety(g, 1), 30, {"r": 2, "sp": 3, "s": 2, "s1": 3, "T": 2.4})
			grietas(g, 12, 2.4)
			golpeUlt(f, x, 55)
			quemar(x, 5.0, 10.0)
			f.position = g + dir * -1
			f.position.y = 0
			face(f, g)
			f.play("TR_planta", 0.03, 1, true)
			x.play("TR_v_vuelo2", 0.05, 1, true)
			u["x0"] = x.position
			cam(u, sety(g + sd * 8 + dir * -1, 2.2), sety(g, 1.2), true))
		if u["hechos"].has("f") and t < 6.6:
			var uu := minf(1.0, (t - 5.5) / 1.1)
			x.position = (u["x0"] as Vector3) + dir * (uu * 6)
			x.position.y = sin(uu * PI) * 3
			girar(x, -uu * PI * 1.5)
			arderCuerpo(x, 2, rdt)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 4)
			if uu > 0.2:
				u["kb"] = 1.0
				u["k"] = 1.0
		una(u, "g", 6.6, func():
			_tirado(x, sety((u["x0"] as Vector3) + dir * 6, 0))
			u["sk"] = 1.0)
		if u["hechos"].has("g"):
			arderCuerpo(x, 1, rdt)
		una(u, "h", 7, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		if t > 7:
			arderCuerpo(f, 1, rdt)
		u["fin"] = func():
			f.position.y = 0
			_fin_x(x))


# HORNO
func _fuego_g_2_2(f):
	var x = tgt(f, 9.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var c0: Vector3 = f.position
	var xp := c0 + dir * 1.6
	x.position = xp
	face(x, c0)
	var cen := sety(c0.lerp(xp, 0.5), 0)
	var L := 5.0
	var esq := []
	for ab in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
		esq.append(cen + dir * (ab[0] * L) + sd * (ab[1] * L))
	var calor := func(v: float) -> String:
		return "brightness(%.2f) saturate(%.2f) sepia(%.2f)" % [0.8 + v * 0.35, 1.15 + v * 0.5, 0.15 + v * 0.45]
	var golpes := [[0.15, f, "K_slash", x], [0.65, x, "K_attack", f], [1.1, f, "K_slash_3", x], [1.55, x, "K_slash", f], [1.95, f, "K_attack_4", x]]
	ultCine(f, x, "HORNO", 8.4, func(u, _dt):
		efectosUlt(u, calor.call(clampf((u["t"] - 2.2) / 3.4, 0, 1)))
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			f.play("Aire_M_Guardia", 0.2)
			x.play("Aire_M_Guardia", 0.2))
		for i in golpes.size():
			var gl: Array = golpes[i]
			una(u, "g%d" % i, gl[0], func():
				var A = gl[1]
				var B = gl[3]
				var n: String = "Aire_" + gl[2]
				A.play(n if A.m.has(n) else "Aire_M_Golpe", 0.05, 1.4, true)
				later(0.18, func():
					if U == null:
						return
					var nb := "Aire_N_Bloqueo"
					B.play(nb if B.m.has(nb) else "Aire_M_Guardia", 0.05, 1.4, true)
					var m := sety(c0.lerp(xp, 0.5), 1.3)
					destello(m, 0xffd090, 1.2, 0.15)
					fuego(m, 6, {"r": 0.05, "sp": 3, "s": 0.15, "T": 0.3, "up": -3})
					u["sk"] = 0.4))
		if t < 2.2:
			var a := t * 0.8
			cam(u, sety(cen + sd * (cos(a) * 4) + dir * (sin(a) * 4), 1.5), sety(cen, 1.2))
		una(u, "b", 2.2, func():
			f.play("TR_planta", 0.15, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			u["sk"] = 1.2
			cuadroImpacto(u)
			grietas(c0 + dir * 0.6, 8, 1.4)
			cam(u, sety(cen + sd * 9 + dir * -2, 4), sety(cen, 1.5), true))
		if t > 2.2 and t < 6.6:
			var uu := minf(1.0, (t - 2.2) / 1)
			var h := 1 + uu * 3.4
			if t <= 5.6:
				for i in 4:
					muroFuego(esq[i], esq[(i + 1) % 4], h, 1.3 * rdt * 30)
			if randf() < 0.5:
				fuego(cen + Vector3((randf() - 0.5) * 2 * L, 0.05, (randf() - 0.5) * 2 * L), 1, {"s": 0.14, "T": 1.4, "up": 1.8, "sp": 0.2})
		una(u, "c", 3.3, func():
			x.play("TR_v_doblado", 0.4, 1, true)
			var h := wp(x, "Head")
			cam(u, sety(h + dir * -1.4 + sd * 0.6, h.y + 0.1), h, true))
		if t > 3.3 and t < 5.6:
			arderCuerpo(x, 0.5 + (t - 3.3) * 0.6, rdt)
			if randf() < 0.15:
				golpeUlt(f, x, 1.5)
			u["cam"]["p"] += dir * (-rdt * 0.3)
		una(u, "d", 4.4, func():
			x.play("TR_v_rodilla", 0.5, 1, true)
			f.play("TR_b_fin", 0.5, 1, true)
			cam(u, sety(cen + sd * -4 + dir * 3, 1), sety(cen, 1.4), true))
		if t > 4.4 and t < 5.6:
			tickMelena(f, rdt * u["k"], true)
		una(u, "e", 5.6, func():
			cuadroImpacto(u)
			u["kb"] = 0.6
			u["k"] = 0.6
			u["sk"] = 2.6
			C.cam_punch = 7.0
			golpeUlt(f, x, 45)
			quemar(x, 5.0, 10.0)
			luz(sety(cen, 3), 0xff8a30, 260, 1.6)
			cam(u, sety(cen + sd * 14 + dir * -3, 3.5), sety(cen, 3), true))
		if t > 5.6 and t < 7.2:
			var uu := (t - 5.6) / 1.6
			var k := sin(minf(1.0, uu * 2.5) * PI / 2) * (1 - maxf(0.0, uu - 0.6) / 0.4)
			var n := roundi(rdt * 900 * k)
			for i in n:
				fuego(cen + Vector3((randf() - 0.5) * 2.2 * L, 0.1, (randf() - 0.5) * 2.2 * L), 1, {"v": Vector3(0, 9 + randf() * 5, 0), "sp": 0.6, "s": 1.1, "s1": 1.6, "T": 0.7, "up": 2, "dr": 1})
			if randf() < k:
				humoF(cen + Vector3((randf() - 0.5) * 8, 7, (randf() - 0.5) * 8), 2, {"s": 2, "s1": 3, "T": 2})
			if uu > 0.3:
				u["kb"] = 1.0
				u["k"] = 1.0
		una(u, "f", 6.4, func():
			x.play("TR_v_tendido", 0.2, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0))
		if u["hechos"].has("f"):
			arderCuerpo(x, 1, rdt)
		una(u, "g", 7.2, func():
			cam(u, sety(f.position + dir * -2.4 + sd * 1.3, 0.6), hc(f, 0.4), true))
		if t > 7.2:
			arderCuerpo(f, 0.8, rdt)
			u["cam"]["p"] += dir * (-rdt * 0.3)
		u["fin"] = func(): _fin_x(x))


# REMOLINO DE FUEGO
func _fuego_g_2_3(f):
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
	var F := "brightness(.85) saturate(1.25) sepia(.15)"
	var S := {"U": null}
	var hoja := func(k: float):
		var a := manoP(f)
		var b := tip(f)
		var n := roundi(S["U"]["rdt"] * 90 * k)
		for i in n:
			fuego(a.lerp(b, 0.15 + randf() * 0.85), 1, {"r": 0.03, "v": Vector3(0, 1.5, 0), "sp": 0.3, "s": 0.22 * k + 0.1, "s1": 1.6, "T": 0.35, "up": 2.5})
	var remol := func(c: Vector3, r: float, h: float, k: float):
		var n := roundi(S["U"]["rdt"] * 1000 * k)
		for i in n:
			var y := randf() * h
			var rr := r * (0.35 + 0.65 * y / h) * (0.85 + randf() * 0.3)
			var a := randf() * 6.28
			fuego(c + Vector3(cos(a) * rr, y, sin(a) * rr), 1, {"v": Vector3(-sin(a) * 5, 2, cos(a) * 5), "sp": 0.4, "s": 1.05 + y / h * 0.9, "s1": 1.5, "T": 0.45, "up": 0.8, "dr": 1.5})
		if randf() < k * 0.8:
			humoF(c + Vector3((randf() - 0.5) * r, h, (randf() - 0.5) * r), 1, {"s": 1.6, "T": 1.8})
	var cen := sety(c0 + dir * 1.2, 0)
	ultCine(f, x, "REMOLINO DE FUEGO", 8.2, func(u, _dt):
		S["U"] = u
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_f_alto", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2))
		if t < 1.4:
			var uu := t / 1.4
			hoja.call(0.3 + uu * 1.5)
			var tp: Vector3 = f.m.hold.global_transform * (puntaLocal(f) * 0.6)
			cam(u, sety(tp + dir * (1.6 - uu * 0.4) + sd * 0.8, tp.y - 0.3), tp)
			if uu > 0.6:
				luz(tp, 0xff8a30, 30, 0.1)
		una(u, "b", 1.4, func():
			var n := "Aire_K_GS_high_spin_attack"
			f.play(n if f.m.has(n) else "Aire_M_Golpe", 0.08, 0.9, true)
			u["sk"] = 0.8)
		if t > 1.4 and t < 2.6:
			f.yaw += rdt * 11 * u["k"]
			hoja.call(1.6)
			var uu := (t - 1.4) / 1.2
			remol.call(f.position, 1 + uu * 2, 2 + uu * 6, 0.4 + uu * 0.6)
			var a := t * 1.4
			cam(u, c0 + Vector3(cos(a) * (5 + uu * 3), 1.2 + uu * 2, sin(a) * (5 + uu * 3)), sety(c0, 2 + uu * 2))
		una(u, "c", 2.6, func():
			face(f, xp)
			f.play("TR_f_alto", 0.2, 1, true)
			var m2 := c0.lerp(xp, 0.5)
			cam(u, sety(m2 + sd * 13, 4), sety(m2, 4), true)
			x.play("TR_v_sujeto", 0.2, 1, true))
		var rc: Vector3 = c0 if t < 2.6 else c0.lerp(cen, minf(1.0, (t - 2.6) / 1))
		if t > 2.6 and t < 6:
			remol.call(rc, 3.4, 10, 1.0)
		if t > 2.6 and t < 3.6:
			var uu := (t - 2.6) / 1
			x.position = xp.lerp(rc + dir * 2.4, uu * uu)
			face(x, xp + dir * 3)
			if randf() < 0.3:
				polvo(sety(x.position, 0.05), 1, {"dir": -dir, "sp": 2, "s": 0.8, "T": 0.7, "op": 0.3})
		una(u, "d", 3.6, func():
			x.play("TR_v_vuelo2", 0.2, 1, true)
			u["a0"] = atan2(x.position.x - cen.x, x.position.z - cen.z)
			u["sk"] = 0.8)
		if u["hechos"].has("d") and t < 5.6:
			var uu := (t - 3.6) / 2
			var a: float = u["a0"] + uu * 14
			var r := 2.4 - uu * 0.6
			x.position = Vector3(cen.x + sin(a) * r, 0.5 + uu * 5, cen.z + cos(a) * r)
			x.yaw = a + PI / 2
			girar(x, sin(uu * 9) * 0.8)
			arderCuerpo(x, 1.5, rdt)
			if randf() < 0.2:
				golpeUlt(f, x, 2)
			var ca := uu * 3
			cam(u, cen + Vector3(cos(ca) * 9, 2.5 + uu * 4, sin(ca) * 9), ctr(x))
		una(u, "e", 5.6, func():
			cuadroImpacto(u)
			u["kb"] = 0.35
			u["hs"] = 0.35
			u["sk"] = 2.8
			C.cam_punch = 8.0
			boomFuego(ctr(x), 5, 440)
			humoF(ctr(x), 25, {"r": 2, "sp": 3, "s": 2, "s1": 3, "T": 2.2})
			golpeUlt(f, x, 50)
			quemar(x, 5.0, 10.0)
			u["x0"] = x.position
			u["ox"] = sety(x.position - cen, 0).normalized()
			f.play("TR_p_abre2", 0.05, 1, true)
			cam(u, sety(cen + sd * 12, 4), x.position, true))
		if u["hechos"].has("e") and t < 6.8:
			var uu := minf(1.0, (t - 5.6) / 1.2)
			var x0: Vector3 = u["x0"]
			x.position = x0 + (u["ox"] as Vector3) * (uu * 6)
			x.position.y = x0.y * (1 - uu * uu) + sin(uu * PI) * 1.5
			girar(x, -uu * PI * 2)
			arderCuerpo(x, 2, rdt)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 4)
			if uu > 0.2:
				u["kb"] = 1.0
				u["k"] = 1.0
		una(u, "f", 6.8, func():
			_tirado(x, sety((u["x0"] as Vector3) + (u["ox"] as Vector3) * 6, 0))
			u["sk"] = 1.0)
		if u["hechos"].has("f"):
			arderCuerpo(x, 1, rdt)
		una(u, "g", 7.1, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.6), hc(f, 0.4), true))
		if t > 7.1:
			hoja.call(0.6)
		u["fin"] = func(): _fin_x(x))
