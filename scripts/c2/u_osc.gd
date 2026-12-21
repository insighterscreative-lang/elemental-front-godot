class_name C2UOsc
extends C2ULuz
## Ultis de oscuridad: ABRAZO DE SOMBRA, ECLIPSE, LEGIÓN, DEVORAR (tal cual el prototipo)


func clonNegro(f):
	var c := C2Luchador.new()
	C.add_child(c)
	c.setup(f.el, false, false)
	var mat := _mat_sombra()
	for mi in c.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = mat
	if c.luz_glow:
		c.luz_glow.light_energy = 0
	c.position = f.position
	c.yaw = f.yaw
	c.rotation.y = c.yaw
	return c


func quitarClon(c) -> void:
	if c != null and is_instance_valid(c):
		c.queue_free()


func charco(p: Vector3, r: float, o2 := 0.95) -> MeshInstance3D:
	var m := malla(g_circle(r, 32), 0x05000a, {"normal": true, "op": o2})
	m.rotation.x = -PI / 2
	m.global_position = sety(p, 0.03)
	return m


func _bone_rot(x, n: String, q: Quaternion) -> void:
	var sk: Skeleton3D = x.m.skel
	var bi := sk.find_bone("mixamorig_" + n)
	if bi >= 0:
		sk.set_bone_pose_rotation(bi, sk.get_bone_pose_rotation(bi) * q)


func _fin_o(x) -> void:
	girar(x, 0)
	x.m.position = Vector3.ZERO
	x.position.y = 0
	x.paral = 0.0
	if C.alive(x):
		aturdir(x, 1.2)
		x.st = "down"
		x.st_t = 1.2


# ABRAZO DE SOMBRA
func _oscuridad_g_2_0(f):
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
	var cen := sety(xp + dir * 1.2, 0)
	var F := "brightness(.7) saturate(.7) hue-rotate(20deg)"
	var pool := malla(g_circle(1, 48), 0x05000a, {"normal": true, "op": 0.95})
	pool.rotation.x = -PI / 2
	pool.global_position = sety(cen, 0.03)
	pool.scale = Vector3.ONE * 0.01
	var ts := []
	for i in 5:
		ts.append({"T": tentaculo(null, 3, 0.15), "a": i / 5.0 * 6.28 + 0.3, "f": randf() * 6, "h": 0.9 + (i % 3) * 0.35})
	var hs := [manoSombra(1.2), manoSombra(1.2)]
	var pies := ["LeftFoot", "RightFoot", "LeftLeg", "RightLeg", "Hips"]
	ultCine(f, x, "ABRAZO DE SOMBRA", 7.2, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_b_canal", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(cen + sd * 4 + dir * -2, 0.6), sety(cen, 0.3), true))
		var rP := 0.5 + t * 3 if t < 1 else (3.5 if t < 4.2 else (3.5 * (1 - (t - 4.2) / 0.5) if t < 4.7 else 0.0))
		if is_instance_valid(pool):
			pool.scale = Vector3.ONE * maxf(0.01, rP)
			if t < 1:
				pool.global_position = sety(f.position.lerp(cen, t * t * (3 - 2 * t)), 0.03)
			else:
				pool.global_position = sety(cen, 0.03)
		if randf() < 0.6:
			humoN(cen + Vector3((randf() - 0.5) * rP * 1.6, 0.1, (randf() - 0.5) * rP * 1.6), 0x3a0a5a, 1, {"r": 0.2, "s": 0.5, "s1": 1.4, "T": 1, "up": 0.8, "op": 0.45})
		una(u, "b", 1, func():
			x.yaw = atan2(dir.x, dir.z)
			x.play("Aire_M_Correr", 0.1, 1.2, true)
			u["x0"] = x.position
			envenenar(x, 6.0)
			cam(u, sety(xp + dir * 5 + sd * 2, 1.2), ctr(x), true))
		if t > 1 and t < 1.7:
			x.position = (u["x0"] as Vector3) + dir * ((t - 1) * 3.4)
			u["cam"]["m"] = ctr(x)
			for i in ts.size():
				var tt: Dictionary = ts[i]
				tt["f"] += rdt * 2.5
				var b := cen + Vector3(cos(tt["a"]) * 2.6, -0.1, sin(tt["a"]) * 2.6)
				tt["T"]["upd"].call(curvaTentaculo(b, wp(x, pies[i]), minf(1.0, (t - 1) * 1.5), tt["f"], 1))
		una(u, "c", 1.7, func():
			x.play("TR_v_tendido", 0.08, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			x.paral = C.t_now + 99
			u["x1"] = x.position
			u["sk"] = 0.9
			polvo(sety(x.position, 0.05), 10, {"r": 0.6, "sp": 3, "s": 1, "T": 1, "op": 0.35}))
		if t > 1.7 and t < 4.2 and u.has("x1"):
			var uu := (t - 1.7) / 2.5
			var e := uu * uu * (3 - 2 * uu)
			x.position = (u["x1"] as Vector3).lerp(cen, e)
			x.position.y = -e * 0.55
			x.yaw += sin(t * 11) * 0.012
			for i in ts.size():
				var tt: Dictionary = ts[i]
				tt["f"] += rdt * 2.5
				var rr := maxf(0.6, 2.6 * (1 - e))
				var b := cen + Vector3(cos(tt["a"]) * rr, -0.1, sin(tt["a"]) * rr)
				tt["T"]["upd"].call(curvaTentaculo(b, wp(x, pies[i]), 1, tt["f"], 1))
			for i in hs.size():
				var H: Dictionary = hs[i]
				var g = H["g"]
				if not is_instance_valid(g):
					continue
				var fp := wp(x, "RightFoot" if i == 1 else "LeftFoot")
				g.global_position = fp + Vector3(0, 0.1, 0)
				g.look_at(Vector3(fp.x, fp.y - 2, fp.z), Vector3(0, 0, 1), true)
				H["cerrar"].call(0.95)
			if randf() < 0.5:
				polvo(sety(x.position, 0.05), 1, {"r": 0.3, "sp": 1, "s": 0.8, "T": 0.8, "op": 0.3})
			if randf() < 0.3:
				golpeUlt(f, x, 2.2)
			if randf() < 0.3:
				humoN(ctr(x), 0x5a1a7a, 1, {"r": 0.3, "s": 0.4, "s1": 1.2, "T": 1, "up": 1, "op": 0.5})
		una(u, "c2", 1.95, func():
			var hx := wp(x, "Head")
			cam(u, sety(hx + dir * 1.7 + sd * 0.5, hx.y + 0.45), hx, true))
		if t > 1.95 and t < 3:
			var hx := wp(x, "Head")
			u["cam"]["m"] = hx
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(hx + dir * 1.7 + sd * 0.5, hx.y + 0.45), rdt * 3)
		una(u, "d", 3, func(): cam(u, sety(cen, 7) + dir * -0.01, cen, true))
		if t > 3 and t < 4.2:
			u["cam"]["p"].y -= rdt * 2
		una(u, "e", 4.2, func():
			u["kb"] = 0.5
			u["k"] = 0.5
			cam(u, sety(cen + sd * 5, 1.4), sety(cen, 0.4), true)
			for tt in ts:
				tt["T"]["fin"].call()
			for H in hs:
				H["fin"].call()
			ts.clear()
			hs.clear()
			var esf := malla(g_sphere(1, 24, 16), 0x07000c, {"normal": true, "op": 0.9})
			esf.global_position = sety(cen, 0.6)
			u["esf"] = esf)
		if u.get("esf") != null and t < 4.75 and is_instance_valid(u["esf"]):
			var uu := (t - 4.2) / 0.55
			u["esf"].scale = Vector3.ONE * (2.6 * (1 - uu) + 0.05)
			x.position.y = -1.05 - uu * 0.6
		una(u, "f", 4.75, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.4
			C.cam_punch = 7.0
			quitar(u.get("esf"))
			u["esf"] = null
			golpeUlt(f, x, 55)
			for i in 24:
				var a := i / 24.0 * 6.28
				humoN(cen + Vector3(cos(a) * 0.5, 0.4, sin(a) * 0.5), 0x12061e, 1, {"r": 0.2, "sp": 7, "s": 0.8, "s1": 2.2, "T": 1.4, "op": 0.7})
			luz(sety(cen, 1), 0x7a2aff, 140, 0.8)
			grietas(cen, 12, 2.4)
			x.position = sety(cen, 0)
			x.paral = 0.0
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0))
		una(u, "g", 5.1, func():
			u["kb"] = 1.0
			u["k"] = 1.0)
		una(u, "h", 5.6, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			quitar(pool)
			quitar(u.get("esf"))
			for tt in ts:
				tt["T"]["fin"].call()
			for H in hs:
				H["fin"].call()
			_fin_o(x))


# ECLIPSE
func _oscuridad_g_2_1(f):
	var x = tgt(f, 14.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	var p0: Vector3 = f.position
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var detras := sety(xp + dir * 1.3, 0)
	var F := "brightness(.72) saturate(.6) hue-rotate(25deg)"
	var pool := charco(p0, 0.9)
	var espadas := []
	var S := {"oculto": null, "luzM": null, "fondo": null}
	var espadaEn := func(pecho: Vector3, d: Vector3):
		var g := Node3D.new()
		C.add_child(g)
		var sw: Node3D = C2Modelo._sw[f.el].instantiate()
		g.add_child(sw)
		var tp := puntaLocal(f)
		var L := tp.length()
		g.quaternion = Quaternion(tp.normalized(), d.normalized())
		g.global_position = pecho + d * (-L * 1.4)
		espadas.append(g)
		fx_t(0.14, func(uu, _d):
			if is_instance_valid(g):
				g.global_position = pecho + d * (-L * (1.4 - uu * 0.7)))
	var tiempos := [4.7, 4.95, 5.15, 5.32, 5.48, 5.62]
	ultCine(f, x, "ECLIPSE", 8.6, func(u, _dt):
		efectosUlt(u, F)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_b_fin", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(p0 + dir * 2.4 + sd * 1, 1.2), ctr(f), true))
		if t < 0.8:
			f.position.y = -t / 0.8 * 1.95
			if randf() < 0.6:
				humoN(sety(p0, 0.2), 0x12061e, 1, {"r": 0.4, "s": 0.5, "s1": 1.2, "T": 0.8, "up": 0.5, "op": 0.6})
		una(u, "b", 0.8, func():
			f.m.visible = false
			var m2 := p0.lerp(xp, 0.5)
			cam(u, sety(m2 + sd * 5, 2.2), m2, true))
		if t > 0.8 and t < 1.6:
			var uu := (t - 0.8) / 0.8
			if is_instance_valid(pool):
				pool.scale = Vector3.ONE * maxf(0.01, 1 - uu * 1.6)
			if u.get("pool2") == null:
				u["pool2"] = charco(detras, 0.9)
			u["pool2"].scale = Vector3.ONE * maxf(0.01, (uu - 0.35) / 0.65)
			u["cam"]["m"] = sety(p0.lerp(detras, minf(1.0, uu * 1.4)), 0.2)
			if randf() < 0.5:
				humoN(sety(detras, 0.1), 0x12061e, 1, {"r": 0.3, "s": 0.4, "s1": 1, "T": 0.6, "op": 0.5})
		una(u, "c", 1.6, func():
			f.position = sety(detras, -1.95)
			face(f, xp)
			f.m.visible = true
			f.play("TR_b_fin", 0.05, 1, true)
			cam(u, sety(xp + dir * -1.6 + sd * 0.6, 1.6), sety(ctr(f), 1.2), true))
		if t > 1.6 and t < 2.4:
			f.position.y = -1.95 * (1 - (t - 1.6) / 0.8)
			humoN(sety(detras, 0.2), 0x12061e, 1, {"r": 0.3, "s": 0.5, "s1": 1.2, "T": 0.8, "up": 0.6, "op": 0.5})
		una(u, "d", 2.4, func():
			f.position.y = 0
			if is_instance_valid(pool):
				pool.visible = false
			var nb := "Aire_N_Bloqueo"
			f.play(nb if f.m.has(nb) else "Aire_M_Guardia", 0.08, 1, true)
			x.play("Aire_K_slash", 0.1, 1.2, true)
			u["kb"] = 0.35
			u["k"] = 0.35
			cam(u, sety(xp + sd * 3, 1.4), sety(xp.lerp(detras, 0.5), 1.2), true))
		if t > 2.4 and t < 2.75:
			x.yaw = C.lerp_ang(x.yaw, atan2(detras.x - xp.x, detras.z - xp.z), rdt * 6)
			f.position = detras + sd * ((t - 2.4) / 0.35 * -0.9)
		una(u, "e", 2.75, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			face(x, f.position)
			var hx := wp(x, "Head")
			var xf: Vector3 = x.fwd()
			f.position = sety(xp + xf * 0.75 + Vector3(-xf.z, 0, xf.x) * -0.15, 0)
			face(f, hx)
			f.play("L_Toque", 0.05, 1, true)
			cam(u, sety(hx + sd * 1.6, hx.y + 0.1), hx, true)
			u["sk"] = 0.6
			u["cs"] = f.position
			u["xs"] = x.position)
		if t > 2.95 and t < 3.25 and u.has("cs"):
			var uu := (t - 2.95) / 0.3
			f.position = sety((u["cs"] as Vector3).lerp(detras, uu), -uu * 1.8)
			x.position = sety((u["xs"] as Vector3).lerp(detras, uu * 0.8), -uu * 1.6)
			if u.get("pool2") != null:
				u["pool2"].scale = Vector3.ONE * (1 + uu * 0.6)
			humoN(sety(detras, 0.2), 0x12061e, 2, {"r": 0.4, "s": 0.5, "s1": 1.3, "T": 0.8, "up": 0.8, "op": 0.6})
			u["cam"]["m"] = ctr(x)
		una(u, "f", 3.25, func():
			cuadroImpacto(u)
			u["sk"] = 1.2
			var ocu := []
			if C.game != null and C.game.get("map") != null and C.game.map.visible:
				ocu.append(C.game.map)
				C.game.map.visible = false
			for n in C.get_children():
				if n == f or n == x or n is Light3D or n is CanvasLayer or n is Camera3D:
					continue
				if n is Node3D and n.visible and not (n is MultiMeshInstance3D):
					ocu.append(n)
					n.visible = false
			var par = C.get_parent()
			if par != null:
				for n in par.get_children():
					if n != C and n is Node3D and not (n is Light3D) and not (n is Camera3D) and n.visible and n != C.game:
						ocu.append(n)
						n.visible = false
			S["oculto"] = ocu
			var fondo := MeshInstance3D.new()
			fondo.mesh = g_sphere(70, 24, 16)
			var mt := StandardMaterial3D.new()
			mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mt.albedo_color = cc(0x020004)
			mt.cull_mode = BaseMaterial3D.CULL_DISABLED
			fondo.material_override = mt
			fondo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			C.add_child(fondo)
			fondo.global_position = xp
			S["fondo"] = fondo
			var lm := OmniLight3D.new()
			lm.light_color = cc(0x9a5aff)
			lm.light_energy = 8 / 6.0
			lm.omni_range = 9
			C.add_child(lm)
			S["luzM"] = lm
			f.m.visible = false
			x.position = sety(xp, 0.3)
			x.play("TR_v_electro", 0.1, 1, true)
			face(x, p0)
			lm.global_position = ctr(x) + x.fwd() * 2
			var ch := wp(x, "Spine2")
			cam(u, sety(ch + x.fwd() * 2.2, ch.y + 0.1), ch, true))
		if t > 3.25 and t < 6 and not (t > 4 and t < 4.65):
			var a := maxf(0.0, t - 4.6) * 0.5
			var ch := wp(x, "Spine2")
			var xf: Vector3 = x.fwd()
			var xs := Vector3(-xf.z, 0, xf.x)
			cam(u, sety(ch + xf * (cos(a) * 2.2) + xs * (sin(a) * 2.2), ch.y + 0.1), ch)
			if randf() < 0.3:
				humoN(ch + Vector3((randf() - 0.5) * 3, (randf() - 0.5) * 2, (randf() - 0.5) * 3), 0x2a0a40, 1, {"r": 0.5, "s": 0.8, "s1": 2, "T": 1.5, "op": 0.35})
		una(u, "g", 4, func():
			var ch := wp(x, "Spine2")
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * 0.22, hx.y + 0.02), sety(ch + x.fwd() * 0.55, ch.y - 0.15), true)
			espadaEn.call(ch, x.fwd())
			u["hs"] = 0.3
			u["sk"] = 1.2
			luz(ch, 0x9a5aff, 60, 0.3)
			golpeUlt(f, x, 25)
			x.play("TR_v_impacto", 0.05, 1, true))
		for i in tiempos.size():
			una(u, "s%d" % i, tiempos[i], func():
				var ch := wp(x, "Spine1" if i % 2 == 1 else "Spine2")
				var a := i * 1.05 + 0.5
				espadaEn.call(ch, Vector3(cos(a), (i % 3 - 1) * 0.35, sin(a)).normalized())
				u["hs"] = 0.08
				u["sk"] = 0.6
				golpeUlt(f, x, 5))
		una(u, "h", 6, func():
			cuadroImpacto(u)
			quitar(u.get("pool2"))
			u["pool2"] = null
			var ocu = S["oculto"]
			if ocu != null:
				for n in ocu:
					if is_instance_valid(n):
						n.visible = true
			S["oculto"] = null
			quitar(S["fondo"])
			quitar(S["luzM"])
			for g in espadas:
				quitar(g)
			espadas.clear()
			f.m.visible = true
			f.position = sety(xp + dir * 1.4, 0)
			face(f, p0)
			f.play("TR_remate", 0.05, 1, true)
			x.position = sety(xp, 0)
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, -PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			u["sk"] = 1.4
			polvo(sety(xp, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.34})
			cam(u, sety(xp + sd * 3.2 + dir * 0.7, 0.8), sety(xp + dir * 0.7, 0.7), true))
		if t > 6.2:
			u["cam"]["p"] += sd * (rdt * 0.4)
		u["fin"] = func():
			quitar(pool)
			quitar(u.get("pool2"))
			if S["oculto"] != null:
				for n in S["oculto"]:
					if is_instance_valid(n):
						n.visible = true
			quitar(S["fondo"])
			quitar(S["luzM"])
			for g in espadas:
				quitar(g)
			f.m.visible = true
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.position.y = 0
			if C.alive(x):
				aturdir(x, 1.4)
				x.st = "down"
				x.st_t = 1.3
			for y in foes(f):
				if y != x and C.hd(y.position, f.position) < 22:
					cegar(y, 3.0))


# LEGIÓN
func _oscuridad_g_2_2(f):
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
	var F := "brightness(.72) saturate(.6) hue-rotate(25deg)"
	var pts := []
	for i in 4:
		var a := atan2(dir.x, dir.z) + PI + (i - 1.5) * 0.9
		pts.append(xp + Vector3(sin(a) * 2.4, 0, cos(a) * 2.4))
	var charcos := []
	for p in pts:
		charcos.append(charco(f.position, 0.7))
	var clones := []
	var golpes := ["Aire_K_slash", "Aire_K_slash_5", "Aire_K_attack_4", "Aire_K_slash_3"]
	var px := ["TR_v_lado", "TR_v_doblado", "TR_v_impacto", "TR_v_lado"]
	var th := [2.3, 2.7, 3.1, 3.45]
	ultCine(f, x, "LEGIÓN", 8.2, func(u, _dt):
		efectosUlt(u, F)
		u["extras"] = clones
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_carga", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(f.position + dir * -2 + sd * 1.8, 1.8), sety(f.position.lerp(xp, 0.4), 0.2), true))
		if t < 1:
			for i in charcos.size():
				if is_instance_valid(charcos[i]):
					charcos[i].global_position = sety(f.position.lerp(pts[i], t), 0.03)
		una(u, "b", 1, func():
			for p in pts:
				var c = clonNegro(f)
				c.position = sety(p, -1.9)
				c.yaw = atan2(xp.x - p.x, xp.z - p.z)
				c.play("Aire_M_Guardia")
				clones.append(c)
			cam(u, sety(xp + dir * 2.5 + sd * 3, 0.6), sety(xp, 0.9), true))
		if t > 1 and t < 2.2:
			var uu := (t - 1) / 1.2
			for i in clones.size():
				var c = clones[i]
				if not is_instance_valid(c):
					continue
				c.position.y = -1.9 * (1 - minf(1.0, uu * 1.3 - i * 0.1))
				if randf() < 0.3:
					humoN(sety(pts[i], 0.2), 0x12061e, 1, {"r": 0.3, "s": 0.4, "s1": 1.1, "T": 0.8, "up": 0.6, "op": 0.5})
			var a := uu * 1.5
			u["cam"]["p"] = xp + Vector3(cos(a) * 4, 0.7, sin(a) * 4)
		for i in th.size():
			una(u, "h%d" % i, th[i], func():
				if i >= clones.size() or not is_instance_valid(clones[i]):
					return
				var c = clones[i]
				var a := atan2(c.position.x - xp.x, c.position.z - xp.z)
				var np := xp + Vector3(sin(a) * 1.3, 0, cos(a) * 1.3)
				humoN(sety(c.position, 1), 0x12061e, 4, {"r": 0.3, "s": 0.5, "s1": 1.2, "T": 0.6})
				c.position = np
				c.yaw = atan2(xp.x - np.x, xp.z - np.z)
				c.play(golpes[i], 0.03, 1.6, true)
				x.yaw = c.yaw + PI + (0.4 if i % 2 == 1 else -0.4)
				x.play(px[i], 0.03, 1, true)
				golpeUlt(f, x, 8)
				envenenar(x, 4.0)
				u["hs"] = 0.1
				u["sk"] = 0.8
				humoN(ctr(x), 0x3a0a5a, 3, {"r": 0.3, "s": 0.5, "s1": 1.2, "T": 0.6})
				var ca := a + 1.8
				cam(u, xp + Vector3(sin(ca) * 3, 1 + (i % 2) * 0.8, cos(ca) * 3), ctr(x), true))
		una(u, "m0", 3.6, func():
			u["ch"] = charco(sety(xp, 0.005), 0.8)
			u["ms"] = [manoSombra(1.1), manoSombra(1.1)]
			x.play("TR_v_sujeto", 0.1, 1, true)
			x.position = xp
			cam(u, sety(xp + dir * -2 + sd * 1.2, 0.5), wp(x, "LeftFoot"), true))
		if u.get("ms") != null:
			var ms: Array = u["ms"]
			for i in ms.size():
				var H: Dictionary = ms[i]
				var g = H["g"]
				if not is_instance_valid(g):
					continue
				var fp := wp(x, "RightFoot" if i == 1 else "LeftFoot")
				var uu := minf(1.0, (t - 3.6) / 0.3)
				g.global_position = fp + Vector3(0, -0.3 + uu * 0.4, 0)
				g.look_at(Vector3(fp.x, fp.y - 2, fp.z), Vector3(0, 0, 1), true)
				H["cerrar"].call(minf(1.0, uu * 1.2))
		una(u, "i", 3.9, func():
			u["kb"] = 0.5
			u["k"] = 0.5
			var todos := clones.duplicate()
			todos.append(f)
			for i in todos.size():
				var c = todos[i]
				if not is_instance_valid(c):
					continue
				var a := i / float(todos.size()) * 6.28
				var np := xp + Vector3(sin(a) * 1.4, 0, cos(a) * 1.4)
				c.position = np
				c.yaw = atan2(xp.x - np.x, xp.z - np.z)
				c.play("TR_r_estoc", 0.05, 1, true)
			cam(u, sety(xp, 5.5) + dir * -2.2, sety(xp, 0.8), true))
		una(u, "j", 4.4, func():
			cuadroImpacto(u)
			u["hs"] = 0.3
			u["sk"] = 1.8
			golpeUlt(f, x, 25)
			x.paral = C.t_now + 99
			cam(u, sety(xp + sd * 3.4, 1.3), ctr(x), true))
		if t > 4.4 and t < 4.95:
			oscurecer(x, minf(0.96, (t - 4.4) / 0.45))
			if randf() < 0.5:
				humoN(ctr(x), 0x12061e, 1, {"r": 0.3, "s": 0.4, "s1": 1, "T": 0.6, "op": 0.6})
		una(u, "j2", 4.95, func():
			cuadroImpacto(u)
			u["kb"] = 0.3
			u["hs"] = 0.35
			u["sk"] = 2.6
			C.cam_punch = 8.0
			golpeUlt(f, x, 35)
			x.paral = 0.0
			if u.get("ms") != null:
				for H in u["ms"]:
					H["fin"].call()
				u["ms"] = null
			quitar(u.get("ch"))
			u["ch"] = null
			for i in 36:
				humoN(ctr(x), 0x12061e if i % 2 == 1 else 0x3a0a5a, 1, {"r": 0.2, "sp": 9, "s": 0.9, "s1": 2.6, "T": 1.4, "op": 0.8})
			luz(ctr(x), 0x7a2aff, 220, 1)
			grietas(xp, 12, 2.6)
			x.play("TR_v_vuelo2", 0.05, 1, true)
			u["x0"] = x.position
			cam(u, sety(xp + sd * 6, 1.6), ctr(x), true))
		if u["hechos"].has("j2") and t < 5.9:
			var uu := minf(1.0, (t - 4.95) / 0.95)
			x.position = u["x0"]
			x.position.y = sin(uu * PI) * 3.5
			girar(x, -uu * PI * 2)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 6)
			if uu > 0.2:
				u["kb"] = 1.0
				u["k"] = 1.0
		una(u, "k", 5.9, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			x.position = sety(xp, 0)
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			polvo(sety(xp, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.34})
			u["sk"] = 1.0)
		if t > 6.1 and t < 7.1:
			for c in clones:
				if is_instance_valid(c):
					c.position.y -= rdt * 2.2
					if randf() < 0.3:
						humoN(sety(c.position, 0.3), 0x12061e, 1, {"r": 0.3, "s": 0.5, "s1": 1.2, "T": 0.8, "op": 0.5})
		una(u, "l", 6.7, func():
			f.play("TR_b_fin", 0.5, 1, true)
			cam(u, f.position + Vector3(1.8, 0.5, 1.8), hc(f, 0.3), true))
		u["fin"] = func():
			for c in clones:
				quitarClon(c)
			for m in charcos:
				quitar(m)
			if u.get("ms") != null:
				for H in u["ms"]:
					H["fin"].call()
			quitar(u.get("ch"))
			later(3, func(): restaurarColor(x))
			girar(x, 0)
			x.m.position = Vector3.ZERO
			if C.alive(x):
				aturdir(x, 1.2)
				x.st = "down"
				x.st_t = 1.2
			sx_set(f, "legion", 6.0))


# DEVORAR
func _oscuridad_g_2_3(f):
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
	var tras := sety(xp + dir * 1, 0)
	var F := "brightness(.7) saturate(.55) hue-rotate(25deg)"
	var pool := charco(xp, 0.8)
	var S := {"cl": null, "tent": null}
	var giros := {}
	var act := {}
	var HUES := ["LeftArm", "LeftForeArm", "RightArm", "RightForeArm", "LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg", "Spine1", "Neck"]
	var tq := [3.2, 3.9, 4.6, 5.2, 5.8, 6.4]
	ultCine(f, x, "DEVORAR", 9.8, func(u, _dt):
		efectosUlt(u, F)
		u["extras"] = [S["cl"]] if S["cl"] != null else []
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(F)
			f.play("TR_b_canal", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2)
			cam(u, sety(xp + dir * -2.5 + sd * 1.4, 0.4), sety(xp + dir * 0.5, 0.1), true))
		if t < 1 and is_instance_valid(pool):
			pool.global_position = sety(xp.lerp(tras, t), 0.03)
		una(u, "b", 1, func():
			var cl = clonNegro(x)
			cl.position = sety(tras, -1.9)
			cl.yaw = atan2(xp.x - tras.x, xp.z - tras.z)
			cl.play("Aire_M_Guardia")
			S["cl"] = cl
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * 1.6 + sd * 0.5, hx.y + 0.1), hx + dir * 0.6, true))
		var cl = S["cl"]
		var vivo: bool = cl != null and is_instance_valid(cl)
		if t > 1 and t < 2.2 and vivo:
			cl.position.y = -1.9 * (1 - (t - 1) / 1.2)
			if randf() < 0.4:
				humoN(sety(tras, 0.2), 0x12061e, 1, {"r": 0.3, "s": 0.5, "s1": 1.2, "T": 0.8, "up": 0.6, "op": 0.5})
		una(u, "c", 2.2, func():
			if is_instance_valid(S["cl"]):
				S["cl"].position.y = 0
				S["cl"].play("Aire_A1_V3_Estocada", 0.05, 1.3, true)
			cam(u, sety(xp + sd * 3 + dir * 0.4, 1.3), sety(xp + dir * 0.5, 1.1), true))
		una(u, "d", 2.55, func():
			cuadroImpacto(u)
			u["hs"] = 0.3
			u["sk"] = 1.4
			x.play("TR_v_impacto", 0.03, 1, true)
			golpeUlt(f, x, 20)
			luz(ctr(x), 0x7a2aff, 80, 0.4)
			S["tent"] = tentaculo(null, 1.5, 0.1))
		if t > 2.55 and t < 7 and vivo:
			var uu := (t - 2.55) / 4.45
			oscurecer(x, minf(0.92, uu * 1.1))
			x.position.y = uu * 1.6
			cl.position.y = uu * 1.6
			if S["tent"] != null:
				S["tent"]["upd"].call([wp(cl, "RightHand"), wp(cl, "Spine2").lerp(wp(x, "Spine1"), 0.5) + Vector3(0, 0.2, 0), wp(x, "Spine1")])
			if randf() < 0.3:
				golpeUlt(f, x, 2)
			if randf() < 0.4:
				humoN(ctr(x), 0x12061e, 1, {"r": 0.3, "s": 0.4, "s1": 1.2, "T": 1, "up": 0.6, "op": 0.6})
			var a := (t - 2.55) * 0.4
			var hx := wp(x, "Head")
			cam(u, hx + Vector3(cos(a) * 2.6, -0.4, sin(a) * 2.6), sety(hx, hx.y - 0.3))
		for i in tq.size():
			una(u, "q%d" % i, tq[i], func():
				var n: String = HUES[(i * 3) % HUES.size()]
				var n2: String = HUES[(i * 3 + 5) % HUES.size()]
				giros[n] = giros.get(n, 0.0) + 0.9
				giros[n2] = giros.get(n2, 0.0) + 0.7
				u["hs"] = 0.12
				u["sk"] = 1.0
				golpeUlt(f, x, 4))
		u["post"] = func(u2, _d):
			if u2["t"] < 2.55 or u2["t"] > 7.1:
				return
			var ax := Vector3(0.3, 1, 0.5).normalized()
			for n in giros:
				act[n] = act.get(n, 0.0) + (giros[n] - act.get(n, 0.0)) * minf(1.0, u2["rdt"] * 1.8)
				_bone_rot(x, n, Quaternion(ax, act[n]))
			var esp := 0.5 + 0.5 * sin(u2["t"] * 23) * sin(u2["t"] * 7.3)
			for n in ["Spine", "Spine2", "Neck", "LeftArm", "RightArm", "LeftUpLeg", "RightUpLeg"]:
				if randf() < 0.55:
					_bone_rot(x, n, Quaternion(Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized(), (randf() - 0.5) * 0.22 * esp))
		una(u, "e", 7, func():
			cuadroImpacto(u)
			u["hs"] = 0.35
			u["sk"] = 2.0
			C.cam_punch = 6.0
			if S["tent"] != null:
				S["tent"]["fin"].call()
				S["tent"] = null
			quitarClon(S["cl"])
			u["extras"] = []
			S["cl"] = null
			for i in 18:
				humoN(ctr(x), 0x12061e, 1, {"r": 0.2, "sp": 6, "s": 0.7, "s1": 2, "T": 1.2, "op": 0.7})
			golpeUlt(f, x, 35)
			u["y0"] = x.position.y
			x.play("TR_v_volando", 0.05, 1, true))
		if u["hechos"].has("e") and t < 7.6:
			var uu := minf(1.0, (t - 7) / 0.6)
			x.position.y = u["y0"] * (1 - uu * uu)
		una(u, "f", 7.6, func():
			x.position.y = 0
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			u["sk"] = 1.0
			polvo(sety(xp, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.34})
			f.play("TR_b_fin", 0.5, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * 1, 0.5), hc(f, 0.4), true))
		u["fin"] = func():
			quitar(pool)
			if S["tent"] != null:
				S["tent"]["fin"].call()
			quitarClon(S["cl"])
			later(3, func(): restaurarColor(x))
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.position.y = 0
			if C.alive(x):
				aturdir(x, 1.2)
				x.st = "down"
				x.st_t = 1.2
				sx_set(x, "devour", 6.0))
