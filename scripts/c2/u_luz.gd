class_name C2ULuz
extends C2UTierra
## Ultis de luz: SANTUARIO, PRISMA, AMANECER, LANZA DEL ALBA (tal cual el prototipo)


static func g_octa() -> ArrayMesh:
	var V := PackedVector3Array([Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, -1, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)])
	var I := PackedInt32Array([0, 2, 4, 0, 4, 3, 0, 3, 5, 0, 5, 2, 1, 2, 5, 1, 5, 3, 1, 3, 4, 1, 4, 2])
	return _plano_caras(V, I)


func _tendido(x, g: Vector3) -> void:
	x.position = g
	x.play("TR_v_tendido", 0.05, 1, true)
	girar(x, PI / 2)
	x.m.position = Vector3(0, 0.15, 0)


func _fin_l(x, ciega := 0.0) -> void:
	girar(x, 0)
	x.m.position = Vector3.ZERO
	x.position.y = 0
	if C.alive(x):
		aturdir(x, 1.3)
		if ciega > 0:
			cegar(x, ciega)
		x.st = "down"
		x.st_t = 1.2


# SANTUARIO
func _luz_g_2_0(f):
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
	var cen := sety(f.position.lerp(xp, 0.5), 0)
	var F := "brightness(1.05) saturate(.8) sepia(.2)"
	ultCine(f, x, "SANTUARIO", 7, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_clavado", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(f.position + dir * 2 + sd * 1.3, 0.4), sety(ctr(f), 0.6), true))
		una(u, "b", 0.7, func():
			u["sk"] = 0.8
			luz(sety(f.position, 0.5), 0xffe9a0, 120, 1)
			destello(sety(f.position, 0.2), 0xfff4c0, 3, 0.5))
		if t > 0.7 and t < 3:
			for k in 2:
				espiralLuz(cen, 3 + randf() * 4, 6 + randf() * 3, randf() * 6.28)
			var a := (t - 0.7) * 0.6
			cam(u, cen + Vector3(cos(a) * 9, 2 + (t - 0.7), sin(a) * 9), sety(cen, 1.6))
		una(u, "c", 3, func():
			cuadroImpacto(u)
			u["sk"] = 1.2
			x.play("TR_v_electro", 0.1, 1, true)
			cam(u, sety(xp + sd * 3, 1.1), ctr(x), true))
		if t > 3 and t < 4.8:
			var uu := (t - 3) / 1.8
			x.position.y = uu * 1.6
			for k in 2:
				espiralLuz(x.position, 0.7, 2.2, randf() * 6.28, x.position.y)
			if randf() < 0.3:
				golpeUlt(f, x, 2)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(xp + sd * 4, 1.6 + uu), rdt * 2)
			u["cam"]["m"] = ctr(x)
		una(u, "d", 4.4, func():
			u["kb"] = 0.5
			u["k"] = 0.5
			f.play("TR_b_libera", 0.1, 1, true))
		una(u, "e", 4.8, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.2
			C.cam_punch = 6.0
			golpeUlt(f, x, 45)
			curar(f, C.VIDA0 * 0.2)
			for i in 24:
				var d := Vector3(cos(i / 24.0 * 6.28), (randf() - 0.3) * 0.6, sin(i / 24.0 * 6.28))
				hebra(curvaRafaga(ctr(x), d, 5 + randf() * 3, {"bend": 0.3}), {"col": 0xfff0b0, "w": 0.02, "T": 0.5, "len": 0.8, "op": 0.8})
			destello(ctr(x), 0xffffff, 6, 0.6)
			luz(ctr(x), 0xffe9a0, 200, 0.8)
			x.play("TR_v_volando", 0.05, 1, true)
			u["y0"] = x.position.y)
		if u["hechos"].has("e") and t < 5.3:
			var uu := minf(1.0, (t - 4.8) / 0.5)
			x.position.y = u["y0"] * (1 - uu * uu)
		una(u, "f", 5.3, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			x.position.y = 0
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			polvo(sety(xp, 0.05), 14, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.3})
			cam(u, sety(xp + sd * 4, 1.2), sety(xp, 0.4), true))
		una(u, "g", 5.9, func():
			f.play("TR_remate", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			_fin_l(x, 2.0)
			sx_set(f, "glow", 4.0))


# PRISMA
func _luz_g_2_1(f):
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
	var F := "brightness(.95) saturate(.85) contrast(1.1)"
	var cr := []
	var colsH := [0xfff0b0, 0xffc8f0, 0xb8f0ff]
	ultCine(f, x, "PRISMA", 7, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_p_concentra", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(f.position + dir * -1.6 + sd * 0.9, 1.6), ctr(x), true))
		una(u, "b", 0.6, func():
			x.play("TR_v_electro", 0.2, 1, true)
			cam(u, sety(xp + sd * 4.5, 1.4), sety(xp, 1.2), true)
			for i in 7:
				var a := i / 7.0 * 6.28
				var h := 2.4 + randf() * 1.2
				var m := solida(g_octa(), 0xfff6d8, {"em": 0xffd77a, "emi": 0.6, "op": 0.45, "rough": 0.1, "sombra": false})
				(m.material_override as StandardMaterial3D).depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				m.scale = Vector3(0.35, 0.001, 0.35)
				m.global_position = Vector3(xp.x + cos(a) * 1.2, 0, xp.z + sin(a) * 1.2)
				m.rotation = Vector3(cos(a) * -0.25, a, sin(a) * 0.25)
				cr.append({"m": m, "h": h}))
		if t > 0.6 and t < 1.6:
			var uu := t - 0.6
			for o in cr:
				var m = o["m"]
				if is_instance_valid(m):
					m.scale.y = maxf(0.001, o["h"] * minf(1.0, uu * 1.4))
					m.global_position.y = m.scale.y * 0.5
		una(u, "c", 1.8, func():
			f.play("TR_r_horiz", 0.05, 1, true)
			f.position = xp + dir * -1.8
			cuadroImpacto(u)
			u["sk"] = 1.0
			cam(u, sety(xp + dir * -4 + sd * 2, 1.3), ctr(x), true))
		if t > 1.9 and t < 4.4 and cr.size() > 0:
			if randf() < 0.7:
				var i := randi() % cr.size()
				var j := (i + 2 + randi() % 3) % cr.size()
				var a := sety(cr[i]["m"].global_position, 0.4 + randf() * 2)
				var b := sety(cr[j]["m"].global_position, 0.4 + randf() * 2)
				hebra([a, a.lerp(b, 0.5), b], {"col": colsH[randi() % 3], "w": 0.022, "T": 0.3, "len": 0.9, "op": 0.85})
			if randf() < 0.25:
				golpeUlt(f, x, 3)
				x.play("TR_v_lado" if randf() < 0.5 else "TR_v_doblado", 0.05, 1, true)
				u["sk"] = 0.4
			var a2 := (t - 1.9) * 0.9
			cam(u, xp + Vector3(cos(a2) * 4, 1.4 + sin(a2) * 0.6, sin(a2) * 4), ctr(x))
		una(u, "d", 4.1, func():
			u["kb"] = 0.5
			u["k"] = 0.5
			f.play("TR_r_estoc", 0.1, 1, true))
		una(u, "e", 4.5, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.4
			C.cam_punch = 7.0
			golpeUlt(f, x, 45)
			destello(ctr(x), 0xffffff, 6, 0.6)
			luz(ctr(x), 0xfff0c0, 220, 0.8)
			for o in cr:
				var v: Vector3 = sety(o["m"].global_position - xp, 0).normalized() * (6 + randf() * 4)
				v.y = 3 + randf() * 3
				o["v"] = v
			x.play("TR_v_volando", 0.05, 1, true)
			u["x0"] = x.position
			cam(u, sety(xp + sd * 6, 1.6), ctr(x), true))
		if u["hechos"].has("e"):
			for o in cr:
				var m = o["m"]
				if not is_instance_valid(m) or not o.has("v"):
					continue
				var v: Vector3 = o["v"]
				v.y -= 9 * rdt * u["k"]
				o["v"] = v
				m.global_position += v * (rdt * u["k"])
				m.rotation.x += rdt * 5
				var mt: StandardMaterial3D = m.material_override
				mt.albedo_color.a = maxf(0.0, mt.albedo_color.a - rdt * 0.3)
			if t < 5.4:
				var uu := (t - 4.5) / 0.9
				x.position = (u["x0"] as Vector3) + dir * (uu * 4)
				x.position.y = sin(uu * PI) * 2
				girar(x, -uu * PI * 2)
				u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 5)
		una(u, "f", 5.4, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			var g := sety(xp + dir * 4, 0)
			_tendido(x, g)
			polvo(sety(g, 0.05), 14, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.3})
			u["sk"] = 1.2)
		una(u, "g", 6, func():
			f.play("TR_remate", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			for o in cr:
				quitar(o["m"])
			_fin_l(x, 1.5))


# AMANECER
func _luz_g_2_2(f):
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
	var F := "brightness(.85) saturate(.9) sepia(.15)"
	var S := {"sol": null}
	ultCine(f, x, "AMANECER", 6.8, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_salto", 0.1, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(c0 + dir * 3 + sd * 1, 0.3), ctr(f), true))
		if t < 1.2:
			var uu := t / 1.2
			f.position = c0 + dir * (uu * 1.5)
			f.position.y = (1 - (1 - uu) * (1 - uu)) * 6
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(f), rdt * 8)
		una(u, "b", 1.1, func():
			f.play("TR_apice", 0.2, 1, true)
			var sol := OmniLight3D.new()
			sol.light_color = cc(0xffe2a0)
			sol.light_energy = 0
			sol.omni_range = 60
			C.add_child(sol)
			S["sol"] = sol
			u["sp"] = sety(f.position + dir * -3, f.position.y + 2.5)
			sol.global_position = u["sp"]
			cam(u, sety(xp + dir * 1.2 + sd * 0.8, 0.4), u["sp"], true))
		if u["hechos"].has("b") and t < 3.4:
			var uu := minf(1.0, (t - 1.1) / 1.5)
			var sp: Vector3 = u["sp"]
			if S["sol"] != null and is_instance_valid(S["sol"]):
				S["sol"].light_energy = uu * 300 / 35.0
			spr(sp, 0xffffff, 2 + uu * 5, {"T": 0.12, "s1": 2.4 + uu * 6, "op": 1})
			spr(sp, 0xffc860, 4 + uu * 10, {"T": 0.12, "s1": 5 + uu * 12, "op": 0.75})
			if randf() < 0.8:
				var a := randf() * 6.28
				var d := Vector3(cos(a), sin(a), 0).rotated(JY, atan2(dir.x, dir.z))
				hebra(curvaRafaga(sp, d, 3 + uu * 5, {"bend": 0.05, "lift": 0.05}), {"col": 0xffe0a0, "w": 0.02, "T": 0.3, "len": 0.6, "op": 0.6})
			filtroC("brightness(%.2f) saturate(.9) sepia(.15)" % (0.85 + uu * 0.6))
		una(u, "c", 2.2, func():
			x.play("TR_v_doblado", 0.2, 1, true)
			cegar(x, 3.0)
			cam(u, sety(xp + dir * -2.5 + sd * 1.2, 1.6), ctr(x), true))
		una(u, "d", 3, func():
			f.play("TR_picado", 0.1, 1, true)
			u["c1"] = f.position
			cam(u, sety(xp + sd * 6, 2.5), sety(f.position.lerp(xp, 0.5), 2), true))
		if u["hechos"].has("d") and t < 3.4:
			var uu := (t - 3) / 0.4
			var c1: Vector3 = u["c1"]
			f.position = c1.lerp(xp + dir * -0.9, uu * uu)
			f.position.y = c1.y * (1 - uu * uu)
			hebra([sety(f.position, f.position.y + 1), sety(f.position, f.position.y + 2.5)], {"col": 0xfff0b0, "w": 0.03, "T": 0.2, "len": 0.7, "op": 0.7})
		una(u, "e", 3.4, func():
			cuadroImpacto(u)
			u["hs"] = 0.35
			u["sk"] = 2.6
			C.cam_punch = 7.0
			f.position.y = 0
			f.play("TR_clavado", 0.03, 1, true)
			golpeUlt(f, x, 50)
			filtroC(F)
			if S["sol"] != null and is_instance_valid(S["sol"]):
				S["sol"].light_energy = 120 / 35.0
			for i in 36:
				var a := i / 36.0 * 6.28
				hebra(curvaRafaga(sety(xp, 0.15), Vector3(cos(a), 0.02, sin(a)), 6 + randf() * 5, {"bend": 0.15, "lift": 0}), {"col": 0xffe6a0, "w": 0.025, "T": 0.55, "len": 0.7, "op": 0.8})
			destello(sety(xp, 0.5), 0xffffff, 7, 0.6)
			polvo(sety(xp, 0.05), 24, {"r": 1.5, "sp": 7, "s": 1.3, "T": 1.4, "op": 0.35})
			x.play("TR_v_volando", 0.05, 1, true)
			u["x0"] = x.position
			cam(u, sety(xp + sd * 5, 1.3), ctr(x), true))
		if u["hechos"].has("e") and t < 4.4:
			var uu := t - 3.4
			x.position = (u["x0"] as Vector3) + dir * (uu * 3)
			x.position.y = sin(uu * PI) * 1.8
			girar(x, -uu * PI * 2)
			if S["sol"] != null and is_instance_valid(S["sol"]):
				S["sol"].light_energy = maxf(0.0, 120 * (1 - uu)) / 35.0
		una(u, "f", 4.4, func():
			_tendido(x, sety(xp + dir * 3, 0))
			u["sk"] = 1.0)
		una(u, "g", 5.3, func():
			f.play("TR_remate", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			quitar(S["sol"])
			f.position.y = 0
			_fin_l(x, 2.5)
			sx_set(f, "glow", 4.0))


# LANZA DEL ALBA
func _luz_g_2_3(f):
	var x = tgt(f, 20.0)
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
	var F := "brightness(.8) saturate(.85) sepia(.15)"
	var S := {"lz": null, "lp": null}
	ultCine(f, x, "LANZA DEL ALBA", 6.6, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_carga2", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2))
		if t < 1.8:
			var tp := tip(f)
			var uu := t / 1.8
			for k in 2:
				var a := randf() * 6.28
				var o := tp + Vector3(cos(a) * 2.5, (randf() - 0.3) * 2, sin(a) * 2.5)
				hebra([o, o.lerp(tp, 0.5) + Vector3(0, 0.3, 0), tp], {"col": 0xfff0b0, "w": 0.014, "T": 0.35, "len": 0.6, "op": 0.7})
			spr(tp, 0xfff4c0, 0.3 + uu * 0.9, {"T": 0.1, "s1": 0.5 + uu, "op": 0.9})
			var h := wp(f, "Head")
			var r := 2.6 - uu * 1.2
			cam(u, sety(h + dir * (r * 0.8) + sd * (r * 0.6), h.y), tp)
		una(u, "b", 1.8, func():
			cuadroImpacto(u)
			u["sk"] = 1.4
			f.play("TR_r_estoc", 0.03, 1, true)
			var lz := Node3D.new()
			C.add_child(lz)
			var m1 := malla(g_octa(), 0xfff6d0, {"op": 0.95})
			m1.scale = Vector3(0.12, 2.4, 0.12)
			var m2 := malla(g_octa(), 0xffc860, {"op": 0.4})
			m2.scale = Vector3(0.3, 2.8, 0.3)
			for m in [m1, m2]:
				C.remove_child(m)
				lz.add_child(m)
			lz.quaternion = Quaternion(JY, dir)
			u["l0"] = ctr(f) + dir * 1.2
			lz.global_position = u["l0"]
			S["lz"] = lz
			var lp := OmniLight3D.new()
			lp.light_color = cc(0xffe0a0)
			lp.light_energy = 120 / 35.0
			lp.omni_range = 14
			C.add_child(lp)
			S["lp"] = lp
			var m3 = f.position.lerp(xp, 0.5)
			cam(u, sety(m3 + sd * 6, 1.5), sety(m3, 1.2), true))
		var lz = S["lz"]
		var vivo: bool = lz != null and is_instance_valid(lz)
		if u["hechos"].has("b") and not u["hechos"].has("c") and vivo:
			var uu := minf(1.0, (t - 1.8) / 0.35)
			lz.global_position = (u["l0"] as Vector3).lerp(ctr(x), uu)
			S["lp"].global_position = lz.global_position
			hebra([lz.global_position + dir * -2.5, lz.global_position], {"col": 0xffe0a0, "w": 0.03, "T": 0.25, "len": 0.8, "op": 0.6})
		una(u, "c", 2.15, func():
			cuadroImpacto(u)
			u["kb"] = 0.25
			u["k"] = 0.25
			u["hs"] = 0.3
			u["sk"] = 2.4
			C.cam_punch = 7.0
			golpeUlt(f, x, 25)
			destello(ctr(x), 0xffffff, 5, 0.5)
			x.play("TR_v_impacto", 0.03, 1, true)
			u["x0"] = x.position
			cam(u, sety(xp + dir * 2.4 + sd * 1.2, 1.3), ctr(x), true))
		una(u, "c2", 2.5, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			x.play("TR_v_volando", 0.05, 1, true)
			cam(u, sety(xp + dir * 4 + sd * 7, 1.8), sety(xp + dir * 4, 1), true))
		if u["hechos"].has("c2") and t < 3.5:
			var uu := t - 2.5
			x.position = (u["x0"] as Vector3) + dir * (uu * 8)
			x.position.y = 0.6
			if vivo:
				lz.global_position = ctr(x) + dir * 0.2
				S["lp"].global_position = lz.global_position
			hebra([ctr(x) + dir * -3, ctr(x)], {"col": 0xffe0a0, "w": 0.03, "T": 0.25, "len": 0.8, "op": 0.6})
			if randf() < 0.4:
				polvo(sety(x.position, 0.05), 1, {"dir": dir, "sp": 4, "s": 0.9, "T": 0.8, "op": 0.3})
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 6)
		una(u, "d", 3.5, func():
			var g := sety((u["x0"] as Vector3) + dir * 8, 0)
			_tendido(x, g)
			if is_instance_valid(S["lz"]):
				S["lz"].quaternion = Quaternion(JY, (Vector3(0, -1, 0) + dir * 0.25).normalized())
				S["lz"].global_position = sety(g, 1.4)
			u["sk"] = 1.6
			polvo(sety(g, 0.05), 16, {"r": 1, "sp": 5, "s": 1.1, "T": 1.2, "op": 0.35})
			cam(u, sety(g + sd * 3.5 + dir * -1.5, 1.2), sety(g, 0.6), true))
		una(u, "e", 4.3, func():
			cuadroImpacto(u)
			u["hs"] = 0.3
			u["sk"] = 2.2
			golpeUlt(f, x, 35)
			var g: Vector3 = sety(S["lz"].global_position, 0.5) if is_instance_valid(S["lz"]) else sety(x.position, 0.5)
			destello(g, 0xffffff, 7, 0.6)
			luz(g, 0xffe0a0, 220, 0.8)
			for i in 26:
				var d := Vector3(cos(i / 26.0 * 6.28), randf() * 0.8, sin(i / 26.0 * 6.28))
				hebra(curvaRafaga(g, d.normalized(), 4 + randf() * 3, {"bend": 0.2}), {"col": 0xfff0b0, "w": 0.02, "T": 0.5, "len": 0.8, "op": 0.8})
			quitar(S["lz"])
			S["lz"] = null
			quitar(S["lp"]))
		una(u, "f", 5.2, func():
			f.play("TR_remate", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			quitar(S["lz"])
			quitar(S["lp"])
			_fin_l(x))
