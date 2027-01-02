class_name C2UAire
extends C2UBase
## Ultis de aire: TEMPESTAD, PRENSA, OJO DE LA TORMENTA, ALIENTO DEL CIELO (tal cual el prototipo)

const ABAJO := Vector3(0, -1, 0)


func _caida(x) -> void:
	girar(x, 0)
	x.m.position = Vector3.ZERO
	x.position.y = 0
	limpiarTerreno(2.5)
	if C.alive(x):
		aturdir(x, 1.3)
		x.st = "down"
		x.st_t = 1.2


# TEMPESTAD
func _aire_g_2_0(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var F := "brightness(.7) saturate(.6) contrast(1.15)"
	var S := {"TO": null}
	ultCine(f, x, "TEMPESTAD", 7.4, func(u, _dt):
		efectosUlt(u, F)
		if S["TO"] != null:
			S["TO"]["upd"].call(u["rdt"] * u["k"], 1.0)
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_b_invoca", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(f.position + dir * 2.6 + sd * 1, 0.4), sety(ctr(f), 3), true))
		if u["t"] < 1.3:
			for k in 2:
				humoN(f.position + Vector3((randf() - 0.5) * 14, 9 + randf() * 3, (randf() - 0.5) * 14), 0x2a2e36, 1, {"r": 2, "s": 3, "s1": 6, "T": 3, "sp": 0.4, "op": 0.55})
			remolinoHebrasAire(sety(xp, 0.1), 0.6 + u["t"], {"n": 2, "y0": 0, "alto": 1 + u["t"] * 2, "sube": 0.6, "arc": 2.5, "T": 0.5, "op": 0.55})
			polvo(sety(xp, 0.05), 1, {"r": 1.2, "sp": 2, "s": 0.9, "T": 1, "op": 0.3})
		una(u, "b", 1.3, func():
			cuadroImpacto(u)
			u["sk"] = 1.0
			S["TO"] = tornado(xp, {"h": 8, "r": 1.8, "esc": 20})
			x.play("TR_v_electro", 0.2, 1, true)
			u["x0"] = x.position)
		if u["t"] > 1.3 and u["t"] < 3.9:
			var uu: float = (u["t"] - 1.3) / 2.6
			x.position = u["x0"]
			x.position.y = (1 - (1 - uu) * (1 - uu)) * 5
			x.yaw += u["rdt"] * (3 + uu * 6) * u["k"]
			remolinoHebrasAire(x.position, 1.4, {"n": 2, "y0": -1, "alto": 3, "sube": 0.5, "arc": 3, "T": 0.4, "op": 0.55})
			if randf() < 0.3:
				var a := randf() * 6.28
				var d := Vector3(cos(a), (randf() - 0.5) * 0.5, sin(a))
				rafagaConoAire(ctr(x) + d * -3, d, 4.5, 0.1, {"n": 5, "op": 0.7, "T": 0.3})
				golpeUlt(f, x, 2)
				x.play("TR_v_lado" if randf() < 0.5 else "TR_v_doblado", 0.06, 1, true)
			var a2: float = (u["t"] - 1.3) * 0.7
			cam(u, xp + Vector3(cos(a2) * 7, 0.6 + uu * 3, sin(a2) * 7), ctr(x))
		una(u, "c", 3.9, func():
			u["kb"] = 0.55
			u["k"] = 0.55
			f.play("TR_e_esfuerzo", 0.2, 1, true)
			var h := wp(f, "Head")
			cam(u, sety(f.position + dir * 2.4 + sd * 0.8, 0.4), sety(h, h.y + 0.8), true))
		if u["t"] > 3.9 and u["t"] < 4.5:
			for k in 3:
				var a := randf() * 6.28
				var q: Vector3 = f.position + Vector3(cos(a) * 4, 6 + randf() * 3, sin(a) * 4)
				var rh := wp(f, "RightHand")
				hebraAire(curvaRafagaAire(q, (rh - q).normalized(), q.distance_to(rh) * 0.9, {"bend": 0.3}), {"w": 0.014, "T": 0.4, "len": 0.6, "op": 0.6})
		una(u, "d", 4.5, func():
			f.play("TR_e_lanza", 0.03, 1, true)
			u["sk"] = 1.2
			cuadroImpacto(u)
			u["kb"] = 0.4
			u["k"] = 0.4
			u["y0"] = x.position.y
			x.play("TR_v_vuelo2", 0.05, 1, true)
			if S["TO"] != null:
				S["TO"]["fin"].call()
				S["TO"] = null
			cam(u, sety(xp + sd * 6.5 + dir * -1.5, 1.2), sety(xp, 2.5), true))
		if u["hechos"].has("d") and u["t"] < 4.85:
			var uu: float = (u["t"] - 4.5) / 0.35
			x.position.y = u["y0"] * (1 - uu * uu)
			girar(x, -uu * PI * 0.5)
			for i in 3:
				rafagaConoAire(sety(ctr(x), x.position.y + 6), ABAJO, 7, 0.25, {"n": 8, "op": 0.75, "T": 0.3})
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), u["rdt"] * 10)
		una(u, "e", 4.85, func():
			cuadroImpacto(u)
			u["kb"] = 1.0
			u["k"] = 1.0
			u["hs"] = 0.35
			u["sk"] = 2.6
			C.cam_punch = 8.0
			golpeUlt(f, x, 45)
			x.position = sety(xp, 0)
			x.play("TR_v_tendido", 0.03, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.12, 0)
			crater(xp, 2.6, 12, 0.35)
			for i in 6:
				rafagaConoAire(sety(xp, 6), ABAJO, 6.5, 0.45, {"n": 12, "op": 0.7, "T": 0.35})
			for i in 20:
				var a := i / 20.0 * 6.28
				hebraAire(curvaRafagaAire(sety(xp, 0.2), Vector3(cos(a), 0.05, sin(a)), 4 + randf() * 2, {"bend": 0.1}), {"w": 0.02, "T": 0.45, "len": 0.7, "op": 0.7})
			polvo(sety(xp, 0.05), 30, {"r": 1.5, "sp": 8, "s": 1.4, "T": 1.6, "op": 0.45})
			cam(u, sety(xp + sd * 4 + dir * -1.2, 1), sety(xp, 0.3), true))
		una(u, "f", 6, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			if S["TO"] != null:
				S["TO"]["fin"].call()
			_caida(x))


# PRENSA
func _aire_g_2_1(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var F := "brightness(.75) saturate(.65) contrast(1.15)"
	var objs := []
	var S := {"pared": null}
	ultCine(f, x, "PRENSA", 7.6, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var kk: float = u["k"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_b_libera", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(f.position + dir * -1.6 + sd * 0.9, 1.6), ctr(x), true))
		una(u, "b", 0.7, func():
			cuadroImpacto(u)
			u["sk"] = 1.6
			x.play("TR_v_doblado", 0.05, 1, true)
			cam(u, sety(xp + sd * 4, 4.5), sety(xp, 0.5), true)
			crater(xp, 1.8, 10, 0.15))
		if u["t"] > 0.7 and u["t"] < 4.4:
			if randf() < 0.5:
				rafagaConoAire(sety(xp, 5), ABAJO, 5, 0.35, {"n": 4, "op": 0.5, "T": 0.3})
			if randf() < 0.4:
				polvo(sety(xp, 0.05), 1, {"r": 1, "sp": 4, "s": 1, "T": 0.9, "op": 0.34})
		una(u, "c", 1.5, func():
			cam(u, sety(xp + sd * 7 + dir * -3, 2.2), sety(xp, 1), true)
			for i in 6:
				var a := i / 6.0 * 6.28 + 0.3
				var m: MeshInstance3D = rocaM(0.4 + randf() * 0.3)
				TERR.append(m)
				var p := xp + Vector3(cos(a) * 9, 0.5, sin(a) * 9)
				m.global_position = p
				objs.append({"m": m, "p": p, "t0": 1.9 + i * 0.38, "a": a}))
		for o in objs:
			var m = o["m"]
			if not is_instance_valid(m):
				continue
			if o.has("vel"):
				var v: Vector3 = o["vel"]
				v.y -= 16 * rdt * kk
				m.global_position += v * (rdt * kk)
				m.rotation.x += o["w"] * rdt
				m.rotation.z += o["w"] * 0.7 * rdt
				if m.global_position.y < 0.3:
					m.global_position.y = 0.3
					v *= 0.4
					v.y = absf(v.y) * 0.3
					o["w"] *= 0.5
				o["vel"] = v
				continue
			if u["t"] < o["t0"] - 0.5:
				continue
			if u["t"] < o["t0"]:
				m.global_position.y = 0.5 + (u["t"] - (o["t0"] - 0.5)) * 2
				m.rotation.x += rdt * 4
				if randf() < 0.5:
					hebraAire(curvaRafagaAire(m.global_position, (sety(xp, 1) - m.global_position).normalized(), 2.5, {"bend": 0.2}), {"w": 0.012, "T": 0.3, "len": 0.5, "op": 0.55})
				continue
			var uu := minf(1.0, (u["t"] - o["t0"]) / 0.25)
			m.global_position = sety(o["p"], 1.5).lerp(ctr(x), uu)
			if uu >= 1:
				var d: Vector3 = sety(m.global_position - o["p"], 0).normalized()
				var v := d * (6 + randf() * 4)
				v.y = 4 + randf() * 3
				o["vel"] = v
				o["w"] = 6 + randf() * 6
				escombros(ctr(x), 8, {"sp": 5, "up": 3})
				polvo(ctr(x), 4, {"r": 0.4, "sp": 3, "s": 0.8, "T": 0.8, "op": 0.35})
				golpeUlt(f, x, 6)
				u["hs"] = 0.1
				u["sk"] = 1.0
				x.play("TR_v_lado" if randf() < 0.5 else "TR_v_doblado", 0.04, 1, true)
				var ca: float = o["a"] + PI * 0.6
				cam(u, xp + Vector3(cos(ca) * 4.2, 1.3, sin(ca) * 4.2), ctr(x), true)
		una(u, "d", 4.4, func():
			u["kb"] = 0.6
			u["k"] = 0.6
			f.play("TR_e_lanza", 0.1, 1, true)
			var g := Node3D.new()
			C.add_child(g)
			var pl := capaVientoAire(g_box(7, 0.25, 7), 0xf0f8ff, 0.8, 3.0)
			C.remove_child(pl)
			g.add_child(pl)
			g.global_position = sety(xp, 10)
			S["pared"] = g
			cam(u, sety(xp + sd * 9 + dir * -2, 0.6), sety(xp, 5), true))
		if u["hechos"].has("d") and not u["hechos"].has("e") and S["pared"] != null:
			var g = S["pared"]
			var uu := minf(1.0, (u["t"] - 4.4) / 0.55)
			g.global_position.y = 10 - uu * uu * 9.4
			for i in 10:
				var q = g.global_position + Vector3((randf() - 0.5) * 7, 0, (randf() - 0.5) * 7)
				hebraAire([sety(q, q.y + 1.4), q], {"w": 0.014, "T": 0.2, "len": 0.9, "op": 0.55})
			for i in 4:
				var a := randf() * 6.28
				var q = g.global_position + Vector3(cos(a) * 3.6, 0, sin(a) * 3.6)
				hebraAire(curvaRafagaAire(q, Vector3(cos(a), 0.3, sin(a)), 1.5, {"bend": 0.3}), {"w": 0.015, "T": 0.3, "len": 0.6, "op": 0.6})
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(g.global_position.lerp(xp, 0.4), rdt * 6)
		una(u, "e", 4.95, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.8
			C.cam_punch = 8.0
			golpeUlt(f, x, 45)
			x.position.y = 0
			x.play("TR_v_tendido", 0.03, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.1, 0)
			if S["pared"] != null:
				quitar(S["pared"])
				S["pared"] = null
			crater(xp, 3.2, 14, 0.3)
			for i in 28:
				var a := i / 28.0 * 6.28
				hebraAire(curvaRafagaAire(sety(xp, 0.2), Vector3(cos(a), 0.05, sin(a)), 5 + randf() * 3, {"bend": 0.1}), {"w": 0.022, "T": 0.5, "len": 0.7, "op": 0.75})
			polvo(sety(xp, 0.05), 34, {"r": 2.2, "sp": 9, "s": 1.6, "T": 1.8, "op": 0.48})
			escombros(xp, 18, {"sp": 7, "up": 4})
			cam(u, sety(xp + sd * 5, 1.4), sety(xp, 0.3), true))
		una(u, "f", 5.35, func():
			u["kb"] = 1.0
			u["k"] = 1.0)
		una(u, "g", 6.2, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			if S["pared"] != null:
				quitar(S["pared"])
			for o in objs:
				quitarYa(o["m"])
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.position.y = 0
			limpiarTerreno(2.5)
			if C.alive(x):
				aturdir(x, 1.4)
				x.st = "down"
				x.st_t = 1.3)


# OJO DE LA TORMENTA
func _aire_g_2_2(f):
	var x = tgt(f, 10.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var xp: Vector3 = x.position
	var cen: Vector3 = sety(f.position.lerp(xp, 0.5), 0)
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var F := "brightness(.75) saturate(.6) contrast(1.15)"
	var S := {"TO": null}
	var golpes := [2.9, 3.15, 3.38, 3.6, 3.8, 4.0]
	var pc := ["TR_r_horiz", "TR_r_ascen", "TR_r_desc", "TR_r_estoc", "TR_r_horiz", "TR_r_ascen"]
	var px := ["TR_v_lado", "TR_v_doblado", "TR_v_impacto2", "TR_v_lado", "TR_v_doblado", "TR_v_impacto2"]
	ultCine(f, x, "OJO DE LA TORMENTA", 8.2, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		if S["TO"] != null:
			S["TO"]["upd"].call(rdt * u["k"], 1.0)
		una(u, "a", 0, func():
			filtroC(F)
			f.play("Aire_K_GS_high_spin_attack", 0.1, 0.8, true)
			x.play("Aire_M_Guardia", 0.2))
		if u["t"] < 1.3:
			f.yaw += rdt * 10 * u["k"]
			hebraAire(curvaRafagaAire(tip(f), -f.fwd(), 1.6, {"bend": 0.5}), {"w": 0.014, "T": 0.3, "len": 0.5, "op": 0.6})
			remolinoHebrasAire(sety(f.position, 0.2), 1 + u["t"] * 3, {"n": 2, "y0": 0, "alto": 2.4, "sube": 0.5, "arc": 3, "T": 0.5, "op": 0.55})
			var a: float = u["t"] * 2
			cam(u, f.position + Vector3(cos(a) * 3.4, 0.9, sin(a) * 3.4), ctr(f))
		una(u, "b", 1.3, func():
			cuadroImpacto(u)
			u["sk"] = 1.4
			face(f, xp)
			S["TO"] = tornado(cen, {"h": 14, "r": 6.5, "esc": 40})
			f.m.visible = false
			x.play("TR_v_sujeto", 0.2, 1, true)
			u["a0"] = atan2(x.position.x - cen.x, x.position.z - cen.z)
			u["r0"] = x.position.distance_to(cen)
			cam(u, sety(cen + sd * 16, 4), sety(cen, 4), true))
		if u["t"] > 1.3 and u["t"] < 4.3:
			var uu := minf(1.0, (u["t"] - 1.3) / 0.8)
			var a: float = u["a0"] + (u["t"] - 1.3) * 3.2
			var r: float = u["r0"] + (4.6 - u["r0"]) * uu
			x.position = Vector3(cen.x + sin(a) * r, uu * (1.4 + sin(u["t"] * 2) * 0.6), cen.z + cos(a) * r)
			x.yaw = a + PI / 2
			if u["t"] > 2.1:
				una(u, "v", u["t"], func(): x.play("TR_v_vuelo2", 0.3, 1, true))
			girar(x, sin(u["t"] * 3) * 0.5)
			if u["t"] < 2.9:
				var ca: float = (u["t"] - 1.3) * 0.5
				cam(u, cen + Vector3(cos(ca) * 13, 3, sin(ca) * 13), ctr(x))
		for i in golpes.size():
			una(u, "h%d" % i, golpes[i], func():
				f.m.visible = true
				var xd: Vector3 = sety(x.position - cen, 0).normalized()
				var a := (1.0 if i % 2 == 1 else -1.0) * (0.8 + i * 0.2)
				var np: Vector3 = sety(x.position, 0) + xd.rotated(JY, a) * 1.3
				np.y = x.position.y
				f.position = np
				face(f, sety(x.position, np.y))
				for k in 4:
					hebraAire(curvaRafagaAire(sety(np, np.y + 0.8) + xd * -3, xd, 3, {"bend": 0.2}), {"w": 0.016, "T": 0.3, "len": 0.6, "op": 0.6})
				f.play(pc[i], 0.03, 1, true)
				x.play(px[i], 0.03, 1, true)
				golpeUlt(f, x, 7)
				u["hs"] = 0.08
				u["sk"] = 0.7
				rafagaConoAire(ctr(x), (x.position - np).normalized(), 3, 0.25, {"n": 8, "op": 0.6, "T": 0.25})
				later(0.12, func():
					if U != null and not u["hechos"].has("c"):
						f.m.visible = false)
				var ca := atan2(x.position.x - cen.x, x.position.z - cen.z) + (0.9 if i % 2 == 1 else -0.9)
				cam(u, cen + Vector3(sin(ca) * 8, x.position.y + 1.2, cos(ca) * 8), ctr(x), true))
		una(u, "c", 4.3, func():
			f.m.visible = true
			f.position = sety(cen + dir * -7, 0)
			face(f, cen)
			f.play("TR_e_esfuerzo", 0.1, 1, true)
			u["xc"] = x.position
			cam(u, sety(cen + sd * 12, 3), sety(cen, 5), true))
		if u["hechos"].has("c") and u["t"] < 4.9:
			var uu: float = (u["t"] - 4.3) / 0.6
			x.position = (u["xc"] as Vector3).lerp(sety(cen, 5), uu)
			girar(x, uu * 2)
		una(u, "d", 4.9, func():
			f.play("TR_e_lanza", 0.03, 1, true)
			u["kb"] = 0.5
			u["k"] = 0.5
			u["sk"] = 1.5
			cuadroImpacto(u))
		if u["hechos"].has("d") and not u["hechos"].has("e"):
			var uu := minf(1.0, (u["t"] - 4.9) / 0.35)
			x.position = sety(cen, 5 * (1 - uu * uu))
			for i in 4:
				var a := randf() * 6.28
				var q := cen + Vector3(cos(a) * 5, 12, sin(a) * 5)
				rafagaConoAire(q, (sety(cen, x.position.y) - q).normalized(), 10, 0.3, {"n": 8, "op": 0.7, "T": 0.3})
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 8)
		una(u, "e", 5.25, func():
			cuadroImpacto(u)
			u["kb"] = 1.0
			u["k"] = 1.0
			u["hs"] = 0.35
			u["sk"] = 2.8
			C.cam_punch = 9.0
			golpeUlt(f, x, 45)
			if S["TO"] != null:
				S["TO"]["fin"].call()
				S["TO"] = null
			x.position = sety(cen, 0)
			x.play("TR_v_tendido", 0.03, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.1, 0)
			crater(cen, 3.4, 14, 0.35)
			for i in 30:
				var a := i / 30.0 * 6.28
				hebraAire(curvaRafagaAire(sety(cen, 0.2), Vector3(cos(a), 0.05, sin(a)), 6 + randf() * 3, {"bend": 0.1}), {"w": 0.022, "T": 0.5, "len": 0.7, "op": 0.75})
			polvo(sety(cen, 0.05), 40, {"r": 3, "sp": 9, "s": 1.8, "T": 2, "op": 0.48})
			escombros(cen, 20, {"sp": 8, "up": 5})
			cam(u, sety(cen + sd * 5 + dir * -1, 1.3), sety(cen, 0.3), true))
		una(u, "f", 6.6, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			f.m.visible = true
			if S["TO"] != null:
				S["TO"]["fin"].call()
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.position.y = 0
			limpiarTerreno(2.5)
			if C.alive(x):
				aturdir(x, 1.4)
				x.st = "down"
				x.st_t = 1.3)


# ALIENTO DEL CIELO
func _aire_g_2_3(f):
	var x = tgt(f, 16.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	face(x, f.position)
	var xp: Vector3 = x.position
	var c0: Vector3 = f.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var F := "brightness(.78) saturate(.55) contrast(1.2)"
	var y0: float = f.yaw
	var HOJ := []
	var cuchilla := func(desde: Vector3, k: float):
		var m := capaVientoAire(g_torus(0.95 * k, 0.09 * k, 8, 28, 2.2), 0xf4fbff, 0.95, 4.0)
		m.global_position = desde
		var v := (ctr(x) - desde).normalized()
		m.look_at(desde + v, JY if absf(v.y) < 0.95 else Vector3(1, 0, 0), true)
		m.rotate_object_local(Vector3(0, 0, 1), randf() * 6.28)
		HOJ.append({"m": m, "v": v, "sp": 18 + k * 4, "k": k, "hit": false})
	var fases := ["TR_e_esfuerzo", "TR_p_abre2", "TR_v_sujeto", "TR_e_lanza", "TR_p_cruce", "TR_p_abre2"]
	ultCine(f, x, "ALIENTO DEL CIELO", 8.6, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		una(u, "a", 0, func():
			filtroC(F)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(c0 + dir * 2.4 + sd * 0.6, 1.2), wp(f, "Head"), true))
		if u["t"] < 1.8:
			var fase := int(u["t"] * 6)
			una(u, "z%d" % fase, u["t"], func(): f.play(fases[fase % 6], 0.06, 1, true))
			f.yaw = y0 + sin(u["t"] * 7) * (0.4 + u["t"] * 0.5)
			u["sk"] = 0.2 + u["t"] * 0.4
			remolinoHebrasAire(sety(c0, 0.2), 0.8 + u["t"], {"n": 2, "y0": 0, "alto": 2.5, "sube": 0.6, "arc": 3, "T": 0.4, "op": 0.5})
			polvo(sety(c0, 0.05), 1, {"r": 1, "sp": 3, "s": 0.9, "T": 0.8, "op": 0.3})
			if u["cam"] != null:
				u["cam"]["m"] = wp(f, "Head")
		una(u, "b", 1.8, func():
			f.yaw = y0
			f.play("TR_p_abre2", 0.05, 1, true)
			cuadroImpacto(u)
			u["sk"] = 1.2
			cam(u, sety(xp + sd * 9 + dir * -4, 3), sety(xp, 1), true))
		if u["t"] > 1.8 and u["t"] < 6.6:
			var k: float = 1.0 if u["t"] < 6 else 1 - (u["t"] - 6) / 0.6
			var i := 0
			while i < 6 * k:
				var a: float = u["t"] * 0.7 + (i % 3) * 2.1 + (randf() - 0.5) * 0.8
				var d := Vector3(cos(a), (randf() - 0.5) * 0.1, sin(a))
				var q := xp + Vector3((randf() - 0.5) * 26, 0.3 + randf() * 4, (randf() - 0.5) * 26)
				hebraAire(curvaRafagaAire(q, d, 3 + randf() * 4, {"bend": 0.25}), {"w": 0.012, "T": 0.45, "len": 0.5, "op": 0.45})
				i += 1
			if randf() < 0.6 * k:
				polvo(xp + Vector3((randf() - 0.5) * 20, 0.05, (randf() - 0.5) * 20), 1, {"dir": Vector3(cos(u["t"]), 0, sin(u["t"])), "sp": 6, "s": 1.4, "T": 1.2, "op": 0.3})
		una(u, "c", 2.4, func():
			x.play("TR_v_busca", 0.2, 1, true)
			u["yb"] = x.yaw)
		if u["t"] > 2.4 and u["t"] < 5.6:
			var uu: float = (u["t"] - 2.4) / 3.2
			x.yaw = u["yb"] + sin(u["t"] * 4.5) * 1.4
			var ritmo := 0.32 - uu * 0.22
			if not u.has("ultC") or u["t"] - u["ultC"] > ritmo:
				u["ultC"] = u["t"]
				var a := randf() * 6.28
				var el := (randf() - 0.2) * 1.2
				var d := Vector3(cos(a) * cos(el), sin(el) * 0.6 + 0.2, sin(a) * cos(el))
				cuchilla.call(ctr(x) + d * 9, 0.5 + uu * 1.6)
			var ca: float = (u["t"] - 2.4) * 0.6
			cam(u, xp + Vector3(cos(ca) * (5 - uu), 1.2 + uu, sin(ca) * (5 - uu)), ctr(x))
		for i in range(HOJ.size() - 1, -1, -1):
			var h: Dictionary = HOJ[i]
			var m = h["m"]
			if not is_instance_valid(m):
				HOJ.remove_at(i)
				continue
			m.global_position += h["v"] * (h["sp"] * rdt * u["k"])
			m.rotate_object_local(Vector3(0, 0, 1), rdt * 10)
			if not h["hit"] and m.global_position.distance_to(ctr(x)) < 0.6 + h["k"] * 0.3:
				h["hit"] = true
				golpeUlt(f, x, 2 + h["k"] * 2)
				u["sk"] = maxf(u["sk"], 0.3 + h["k"] * 0.4)
				u["hs"] = 0.04
				x.play("TR_v_lado" if randf() < 0.5 else "TR_v_doblado", 0.04, 1, true)
				later(0.18, func():
					if U != null and not u["hechos"].has("d"):
						x.play("TR_v_busca", 0.15, 1, true))
			if h["hit"]:
				op(m, op_de(m) * 0.9)
			if m.global_position.distance_to(xp) > 14 or op_de(m) < 0.05:
				quitar(m)
				HOJ.remove_at(i)
		una(u, "d", 5.6, func():
			u["kb"] = 0.35
			u["k"] = 0.35
			for i in 14:
				var a := i / 14.0 * 6.28
				var d := Vector3(cos(a), 0.25 * (1.0 if i % 2 == 1 else -0.4), sin(a))
				cuchilla.call(ctr(x) + d * 8, 1.6)
			x.play("TR_v_mira", 0.1, 1, true)
			cam(u, sety(xp + sd * 7, 2.5), ctr(x), true))
		una(u, "e", 6.05, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			cuadroImpacto(u)
			u["sk"] = 2.0
			var m := capaVientoAire(g_torus(5.4, 0.45, 10, 48, PI * 0.8), 0xffffff, 1.0, 4.0)
			m.global_position = sety(xp, 9)
			m.look_at(m.global_position + sd, JY, true)
			m.rotate_object_local(Vector3(0, 0, 1), PI * 0.6)
			u["gc"] = m
			cam(u, sety(xp + sd * 12, 2), sety(xp, 4), true))
		if u["hechos"].has("e") and u.get("gc") != null and u["t"] < 6.35:
			var uu: float = (u["t"] - 6.05) / 0.3
			if is_instance_valid(u["gc"]):
				u["gc"].global_position.y = 9 - uu * 9
		una(u, "f", 6.35, func():
			if u.get("gc") != null:
				quitar(u["gc"])
				u["gc"] = null
			cuadroImpacto(u)
			u["hs"] = 0.4
			u["sk"] = 3.0
			C.cam_punch = 9.0
			golpeUlt(f, x, 45)
			x.play("TR_v_tendido", 0.03, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.1, 0)
			fractura(xp + sd * -5, xp + sd * 5, 0.3, {"w": 0.4})
			crater(xp, 2, 10, 0.25)
			polvo(sety(xp, 0.05), 30, {"r": 2, "sp": 8, "s": 1.5, "T": 1.8, "op": 0.45})
			cam(u, sety(xp + dir * -4 + sd * 1.5, 1.2), sety(xp, 0.3), true))
		una(u, "g", 6.9, func():
			u["kb"] = 0.5
			u["k"] = 0.5)
		una(u, "h", 7.4, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			f.yaw = y0
			for h in HOJ:
				quitar(h["m"])
			girar(x, 0)
			x.m.position = Vector3.ZERO
			limpiarTerreno(2.5)
			if C.alive(x):
				aturdir(x, 1.4)
				x.st = "down"
				x.st_t = 1.3)

