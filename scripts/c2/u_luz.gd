class_name C2ULuz
extends C2UTierra
## Ultis de luz: PRISIÓN DE CRISTAL, ESPEJOS, LEGIÓN DE LUZ, LANZA DEL ALBA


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


# PRISIÓN DE CRISTAL: cristales de luz encierran al rival, se cierran sobre él y estallan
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
	var F := "brightness(1.05) saturate(.85) sepia(.15)"
	var cr: Array = []
	var st := {"luz": null, "tick": 0.0}
	ultCine(f, x, "PRISIÓN DE CRISTAL", 6.6, func(u, dt):
		efectosUlt(u, F)
		var t: float = u["t"]
		una(u, "a", 0.0, func():
			filtroC(F)
			f.play("TR_planta", 0.2, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(f.position + dir * 2.2 + sd * 1.4, 0.5), sety(ctr(f), 0.7), true))
		una(u, "b", 0.6, func():
			x.play("TR_v_sujeto", 0.1, 1, true)
			Sfx.play("chime")
			for i in 8:
				cr.append(luzSolida(gRombo(2.4, 0.18, 0.12, 0.15), 0.75))
			var l := OmniLight3D.new()
			l.light_color = LUZ_ORO
			l.omni_range = 5.0
			C.add_child(l)
			l.global_position = xp + Vector3(0, 1.0, 0)
			st["luz"] = l
			for i in 6:
				trozos(xp + Vector3(randf() - 0.5, 0, randf() - 0.5), 1, 3.0, 0.08, 0.8))
		if t > 0.6 and t < 3.4:
			var tt := t - 0.6
			var sube := clampf(tt / 0.2, 0.0, 1.0)
			var cierra := clampf((tt - 0.5) / 2.2, 0.0, 1.0)
			var r := lerpf(1.0, 0.42, cierra * cierra)
			if is_instance_valid(st["luz"]):
				st["luz"].light_energy = 0.5 + 3.0 * cierra
			for i in cr.size():
				if not is_instance_valid(cr[i]):
					continue
				var m: MeshInstance3D = cr[i]
				var a := i / 8.0 * TAU + tt * 0.2
				m.global_position = xp + Vector3(cos(a) * r, -2.0 + 2.0 * sube, sin(a) * r)
				m.look_at(xp + Vector3(cos(a) * r * 0.35, 2.5, sin(a) * r * 0.35), Vector3.RIGHT, true)
				(m.material_override as ShaderMaterial).set_shader_parameter("uG", 1.0 + cierra * 1.5 + 0.2 * sin(tt * 30.0) * cierra)
			st["tick"] += dt
			if st["tick"] > 0.5 and cierra > 0.0:
				st["tick"] = 0.0
				golpeUlt(f, x, 3)
			var ca := 0.9 + tt * 0.2
			cam(u, xp + Vector3(cos(ca) * 3.8, 1.8, sin(ca) * 3.8), sety(xp, 1.0))
		una(u, "c", 3.4, func():
			cuadroImpacto(u)
			u["sk"] = 2.0
			C.cam_punch = 6.0
			golpeUlt(f, x, 42)
			destello(xp + Vector3(0, 1.0, 0), 0xfff2c8, 4.0, 0.7)
			luz(xp + Vector3(0, 1.0, 0), 0xffe9a0, 200, 0.8)
			for m in cr:
				if is_instance_valid(m):
					astillarLuz(m, 6, 0.12)
			if is_instance_valid(st["luz"]):
				st["luz"].queue_free()
			x.play("TR_v_volando", 0.05, 1, true)
			cam(u, sety(xp + sd * 4.5 - dir * 1.0, 1.4), sety(xp, 1.2), true))
		if u["hechos"].has("c") and t < 4.3:
			var uu := clampf((t - 3.4) / 0.9, 0.0, 1.0)
			x.position = xp + dir * 1.6 * uu + Vector3(0, sin(uu * PI) * 1.5, 0)
		una(u, "d", 4.3, func():
			_tendido(x, sety(xp + dir * 1.6, 0))
			u["sk"] = 1.0
			polvo(sety(xp + dir * 1.6, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.3}))
		una(u, "e", 5.0, func():
			f.play("TR_remate", 0.5, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1.0, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			for m in cr:
				quitar(m)
			if is_instance_valid(st["luz"]):
				st["luz"].queue_free()
			_fin_l(x, 1.5))


# ESPEJOS: espejos de luz rodean al rival y le disparan dagas desde todos lados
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
	var F := "brightness(1.05) saturate(.85) sepia(.15)"
	var esp: Array = []
	var st := {"n": 0, "prox": 1.4}
	ultCine(f, x, "ESPEJOS", 7.4, func(u, _dt):
		efectosUlt(u, F)
		var t: float = u["t"]
		una(u, "a", 0.0, func():
			filtroC(F)
			f.play("TR_p_abre", 0.2, 1, true)
			x.play("TR_v_sujeto", 0.1, 1, true)
			cam(u, sety(f.position + dir * 2.0 + sd * 1.3, 0.6), sety(ctr(f), 0.7), true))
		for i in 6:
			una(u, "m%d" % i, 0.3 + 0.1 * i, func():
				var m := luzSolida(gHex(0.42, 0.04), 0.8)
				var a0: float = i / 6.0 * TAU + u["t"] * 0.5
				m.global_position = xp + Vector3(cos(a0) * 2.2, 0.3, sin(a0) * 2.2)
				brilloLuz(m, 0.5, 2.5)
				esp.append(m)
				formarLuz(m, 0.25)
				Sfx.play("chime", -8.0))
		for i in esp.size():
			if not is_instance_valid(esp[i]):
				continue
			var m: MeshInstance3D = esp[i]
			var a := i / 6.0 * TAU + t * 0.5
			var sube := clampf((t - 0.3 - 0.1 * i) / 0.4, 0.0, 1.0)
			m.global_position = xp + Vector3(cos(a) * 2.2, 0.3 + 1.1 * sube, sin(a) * 2.2)
			m.look_at(xp + Vector3(0, 1.1, 0), Vector3.UP)
			m.rotate_object_local(Vector3(1, 0, 0), PI * 0.5)
		if t > 1.0:
			var ca := 0.6 + (t - 1.0) * 0.25
			cam(u, xp + Vector3(cos(ca) * 4.0, 2.0, sin(ca) * 4.0), sety(xp, 1.1))
		# cada espejo dispara dagas, cada vez mas rapido
		if t >= st["prox"] and st["n"] < 22 and esp.size() > 0:
			var j: int = st["n"]
			st["n"] = j + 1
			st["prox"] = t + maxf(0.07, 0.16 - j * 0.004)
			var mo = esp[j % esp.size()]
			if is_instance_valid(mo):
				var m: MeshInstance3D = mo
				var d := luzSolida(gRombo(0.5, 0.07, 0.025))
				var a0: Vector3 = m.global_position
				var b0: Vector3 = ctr(x) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.4
				spr(a0, 0xfff4d0, 0.3, {"T": 0.15, "s1": 0.5})
				vuelaLuz(d, a0, b0, 0.13, func():
					golpeUlt(f, x, 2)
					x.play("TR_v_impacto" if j % 2 == 0 else "TR_v_impacto2", 0.05, 1, true)
					spr(b0, 0xfff0c0, 0.5, {"T": 0.2, "s1": 0.9, "op": 0.8})
					astillarLuz(d, 3, 0.05))
		una(u, "v", 5.2, func():
			for m in esp:
				if is_instance_valid(m):
					var d := luzSolida(gRombo(0.7, 0.09, 0.03))
					vuelaLuz(d, m.global_position, ctr(x), 0.18, func(): astillarLuz(d, 4, 0.06))
			Sfx.play("shoot"))
		una(u, "w", 5.4, func():
			cuadroImpacto(u)
			u["sk"] = 2.0
			C.cam_punch = 6.0
			golpeUlt(f, x, 30)
			destello(ctr(x), 0xfff2c8, 3.0, 0.6)
			for m in esp:
				astillarLuz(m, 10, 0.08)
			x.play("TR_v_volando", 0.05, 1, true)
			cam(u, sety(xp + sd * 4.5, 1.3), sety(xp, 1.0), true))
		if u["hechos"].has("w") and t < 6.2:
			var uu := clampf((t - 5.4) / 0.8, 0.0, 1.0)
			x.position = xp + dir * 1.4 * uu + Vector3(0, sin(uu * PI) * 1.3, 0)
		una(u, "x", 6.2, func():
			_tendido(x, sety(xp + dir * 1.4, 0))
			polvo(sety(xp + dir * 1.4, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.3}))
		u["fin"] = func():
			for m in esp:
				quitar(m)
			_fin_l(x, 1.5))


# LEGIÓN DE LUZ: cuatro clones de luz atacan al rival en cadena y tú rematas
func _luz_g_2_2(f):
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
	var F := "brightness(1.05) saturate(.85) sepia(.15)"
	var ataques := [["TR_r_horiz", 0.3, 0.6], ["TR_r_desc", 0.35, 2.2], ["TR_r_estoc", 0.3, 3.9], ["TR_r_ascen", 0.3, 5.5]]
	var cls: Array = [null, null, null, null]
	ultCine(f, x, "LEGIÓN DE LUZ", 7.0, func(u, _dt):
		efectosUlt(u, F)
		var t: float = u["t"]
		una(u, "a", 0.0, func():
			filtroC(F)
			f.play("TR_carga2", 0.2, 1, true)
			x.play("TR_v_mira", 0.2)
			cam(u, sety(f.position + dir * 1.8 + sd * 1.2, 0.5), sety(ctr(f), 0.6), true))
		var ca := -0.9 + t * 0.2
		if t > 0.8 and t < 4.2:
			cam(u, xp + Vector3(cos(ca) * 4.3, 1.9, sin(ca) * 4.3), sety(xp, 1.0))
		for i in 4:
			var t0 := 0.8 + i * 0.75
			una(u, "c%d" % i, t0, func():
				var at: Array = ataques[i]
				var g := clonCuerpoLuz(f, at[0], at[1])
				var a: float = atan2(sd.z, sd.x) + at[2]
				var desde := xp + Vector3(cos(a), 0, sin(a)) * 2.4
				g.global_position = desde
				g.look_at(Vector3(xp.x, desde.y, xp.z), Vector3.UP, true)
				opGrupo(g, 0.0)
				spr(desde + Vector3(0, 1, 0), 0xfff4d0, 1.0, {"T": 0.25, "s1": 1.5, "op": 0.7})
				Sfx.play("magic", -6.0)
				cls[i] = {"g": g, "desde": desde, "hasta": xp - Vector3(cos(a), 0, sin(a)) * 1.2})
			var c = cls[i]
			if c != null and is_instance_valid(c["g"]):
				var k := t - t0
				if k < 0.15:
					opGrupo(c["g"], 0.85 * k / 0.15)
				elif k > 0.22 and k < 0.36:
					(c["g"] as Node3D).global_position = (c["desde"] as Vector3).lerp(c["hasta"], (k - 0.22) / 0.14)
					spr((c["g"] as Node3D).global_position + Vector3(0, 1.0, 0), 0xffe8a8, 0.2, {"T": 0.2, "s1": 0.0, "op": 0.6})
				elif k >= 0.36:
					golpeUlt(f, x, 9)
					x.play("TR_v_impacto" if i % 2 == 0 else "TR_v_impacto2", 0.05, 1, true)
					Sfx.play("hit_corte", -3.0)
					var pc: Vector3 = (c["g"] as Node3D).global_position + Vector3(0, 1.0, 0)
					for s in 8:
						var sh := luzSolida(gRombo(0.15, 0.05, 0.03), 0.9)
						sh.global_position = pc + Vector3(randf() - 0.5, randf() * 1.4 - 0.7, randf() - 0.5) * 0.4
						astillarLuz(sh, 1, 0.05)
					(c["g"] as Node3D).queue_free()
					cls[i] = null
		una(u, "f", 4.0, func():
			f.play("TR_r_estoc", 0.05, 1, true)
			u["p0"] = f.position
			cam(u, sety(xp + sd * 3.5 - dir * 1.5, 1.2), sety(xp, 1.0), true))
		if u["hechos"].has("f") and t < 4.2:
			f.position = (u["p0"] as Vector3).lerp(xp - dir * 0.9, clampf((t - 4.0) / 0.2, 0.0, 1.0))
		una(u, "g", 4.25, func():
			cuadroImpacto(u)
			u["sk"] = 2.0
			C.cam_punch = 6.0
			golpeUlt(f, x, 30)
			destello(ctr(x), 0xfff2c8, 3.0, 0.6)
			x.play("TR_v_volando", 0.05, 1, true))
		if u["hechos"].has("g") and t < 5.1:
			var uu := clampf((t - 4.25) / 0.85, 0.0, 1.0)
			x.position = xp + dir * 1.8 * uu + Vector3(0, sin(uu * PI) * 1.4, 0)
		una(u, "h", 5.1, func():
			_tendido(x, sety(xp + dir * 1.8, 0))
			polvo(sety(xp + dir * 1.8, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.3}))
		una(u, "i", 5.6, func():
			f.play("TR_remate", 0.5, 1, true)
			cam(u, sety(f.position + dir * 2.0 + sd * 1.0, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			for c in cls:
				if c != null and is_instance_valid(c["g"]):
					(c["g"] as Node3D).queue_free()
			_fin_l(x, 1.5))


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
