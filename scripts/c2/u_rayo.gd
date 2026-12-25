class_name C2URayo
extends C2UAire
## Ultis de rayo: BOBINA, PERCEPCIÓN, TRUENO DE UN SOLO PASO, RÁFAGA LÍMITE (tal cual el prototipo)

const GRIS := "saturate(.15) contrast(1.25) brightness(.85) hue-rotate(-15deg)"


func revesEspada(f, on: bool) -> void:
	var h: Node3D = f.m.hold
	if not f.has_meta("gripBase"):
		f.set_meta("gripBase", h.transform)
	var base: Transform3D = f.get_meta("gripBase")
	h.transform = base
	if on:
		var tp := puntaLocal(f).normalized()
		var ax := tp.cross(Vector3(0, 0, 1) if absf(tp.z) < 0.9 else Vector3(1, 0, 0)).normalized()
		h.transform = base * Transform3D(Basis(ax, PI), Vector3.ZERO)


## imagen congelada de electricidad con la pose actual
func fantasma(f) -> Dictionary:
	var g := C2Modelo.new()
	C.add_child(g)
	g.setup(f.el)
	g.global_transform = f.m.global_transform
	for i in f.m.skel.get_bone_count():
		g.skel.set_bone_pose(i, f.m.skel.get_bone_pose(i))
	var mats := []
	for mi in g.find_children("*", "MeshInstance3D", true, false):
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mt.albedo_color = Color(cc(0x8fdcff), 0.5)
		(mi as MeshInstance3D).material_override = mt
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mats.append(mt)
	var tp := tip(f)
	var st := {"viva": true}
	var bpos := func(n: String) -> Vector3:
		var bi := g.skel.find_bone("mixamorig_" + n)
		return g.skel.global_transform * g.skel.get_bone_global_pose(bi).origin if bi >= 0 else g.global_position
	var arcos := func():
		if not is_instance_valid(g):
			return
		var par: Array = CADENAS[randi() % CADENAS.size()]
		chispazo(bpos.call(par[0]), bpos.call(par[1]), COLS["rayo"], 0.7, 0.12)
	fx_t(30, func(_u, _dt):
		if st["viva"] and randf() < 0.4:
			arcos.call()
		if st["viva"]:
			for m in mats:
				m.albedo_color.a = 0.38 + randf() * 0.14)
	return {"tip": tp,
		"descarga": func():
			st["viva"] = false
			for i in 5:
				arcos.call()
			fx_t(0.35, func(u, _dt):
				for m in mats:
					m.albedo_color.a = 0.9 * (1 - u)),
		"quitar": func():
			st["viva"] = false
			if is_instance_valid(g):
				g.queue_free()}


func _suelo(f) -> Vector3:
	return sety(tip(f), 0.05)


# BOBINA
func _rayo_g_2_0(f):
	var x = tgt(f, 9.0)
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
	var S := {"H": null, "H2": null}
	# los demas enemigos cercanos tambien reciben el mismo rayo
	var O := []
	ultCine(f, x, "BOBINA", 7.6, func(u, _dt):
		efectosUlt(u)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(BASE_F)
			f.play("TR_planta", 0.35, 1, true)
			x.play("Aire_M_Guardia", 0.2))
		if t < 0.55:
			var uu := t / 0.55
			cam(u, sety(f.position + dir * 2.6 + sd * 1.6, 0.5 + uu * 0.2), sety(ctr(f), 0.8))
		una(u, "g0", 0.5, func():
			var g := _suelo(f)
			u["sk"] = 0.9
			cuadroImpacto(u)
			grietas(g, 7, 1.1)
			polvo(g, 10, {"r": 0.4, "sp": 3, "s": 0.9, "T": 1, "op": 0.35})
			escombros(g, 6, {"sp": 3, "up": 3})
			electroEnvolver(f, 6, 1)
			for i in 8:
				var a := i / 8.0 * 6.28
				arcoSuelo(g, Vector3(cos(a), 0, sin(a)), 1.6))
		if t > 0.5 and t < 1.7:
			var uu := (t - 0.5) / 1.2
			var g := _suelo(f)
			var a := 0.6 + uu * 1.6
			var r := 3.2 - uu * 0.5
			cam(u, sety(f.position + dir * (cos(a) * r) + sd * (sin(a) * r), 0.4 + uu * 0.9), sety(ctr(f), 0.7 + uu * 0.5))
			for k in 2:
				var an := t * 13 + k * PI
				var y := fmod(t * 1.7 + k * 0.5, 1.0) * 2.4
				var rr := 0.6 + y * 0.1
				var q: Vector3 = f.position + Vector3(cos(an) * rr, y, sin(an) * rr)
				var q2: Vector3 = f.position + Vector3(cos(an + 0.7) * rr, y + 0.2, sin(an + 0.7) * rr)
				chispazo(q, q2, COLS["rayo"], 1.1, 0.2)
			electroEnvolver(f, 1 + int(uu * 2), 1 + uu * 0.4)
			if randf() < 0.35:
				arcoSuelo(g, Vector3(randf() - 0.5, 0, randf() - 0.5).normalized(), 1.2 + uu * 2.4)
		una(u, "b", 1.7, func():
			cuadroImpacto(u)
			u["sk"] = 1.0
			var g := _suelo(f)
			var L := g.distance_to(sety(xp, 0.05))
			for i in 4:
				arcoSuelo(g, sety(xp - g, 0).normalized().rotated(JY, (i - 1.5) * 0.08), L)
			x.play("TR_v_electro", 0.15, 1, true)
			x.paral = C.t_now + 99
			S["H"] = hazFino(g, puntoCuerpo(x), COLS["rayo"], 0.03)
			S["H2"] = hazFino(g, puntoCuerpo(x), COLS["rayo"], 0.012)
			for o in alrededor(f, x, f.position, 9.0):
				if esquivoUlt(o):
					continue
				var L2 := g.distance_to(sety(o.position, 0.05))
				for i in 3:
					arcoSuelo(g, sety(o.position - g, 0).normalized().rotated(JY, (i - 1) * 0.08), L2)
				o.play("TR_v_electro", 0.15, 1, true)
				o.paral = C.t_now + 99
				O.append({"o": o, "p0": o.position, "d": sety(o.position - f.position, 0).normalized(), "H": hazFino(g, puntoCuerpo(o), COLS["rayo"], 0.03), "H2": hazFino(g, puntoCuerpo(o), COLS["rayo"], 0.012)})
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * 1.9 + sd * 0.4, hx.y - 0.1), hx, true))
		if u["hechos"].has("b") and t < 4.4 and S["H"] != null:
			var uu := minf(1.0, (t - 1.7) / 2.2)
			var g := _suelo(f)
			x.position.y = sin(uu * PI / 2) * 0.9
			S["H"]["upd"].call(g, puntoCuerpo(x))
			S["H2"]["upd"].call(g, puntoCuerpo(x))
			electroEnvolver(x, 2, 1.2)
			electroEnvolver(f, 1)
			if randf() < 0.25:
				golpeUlt(f, x, 1.5)
			for e in O:
				var o = e["o"]
				if e["H"] == null:
					continue
				o.position.y = sin(uu * PI / 2) * 0.9
				e["H"]["upd"].call(g, puntoCuerpo(o))
				e["H2"]["upd"].call(g, puntoCuerpo(o))
				electroEnvolver(o, 1, 1.1)
				if randf() < 0.25:
					golpeUlt(f, o, 1.5)
			if randf() < 0.3:
				var a := randf() * 6.28
				var q := xp + Vector3(cos(a) * 0.9, 0.05, sin(a) * 0.9)
				chispazo(q, puntoCuerpo(x), COLS["rayo"], 1, 0.15)
			if t < 2.7:
				var hx := wp(x, "Head")
				u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(hx + x.fwd() * 1.1, hx.y), rdt * 0.8)
				u["cam"]["m"] = hx
		una(u, "c", 2.7, func():
			var mid := sety(f.position.lerp(xp, 0.5), 1)
			cam(u, sety(mid + sd * 6, 1.1), mid, true))
		if t > 2.7 and t < 3.7:
			u["cam"]["p"] += dir * (rdt * 0.8)
			if randf() < 0.12:
				u["sk"] = 0.5
				golpeUlt(f, x, 3)
				electroEnvolver(x, 6, 1.3)
				for e in O:
					golpeUlt(f, e["o"], 3)
					electroEnvolver(e["o"], 4, 1.2)
		una(u, "d", 3.7, func():
			u["kb"] = 0.6
			u["k"] = 0.6
			var h := wp(f, "Head")
			cam(u, sety(h + dir * -1.5 + sd * -0.7, h.y + 0.2), sety(ctr(x), x.position.y + 1), true))
		una(u, "e", 4.4, func():
			cuadroImpacto(u)
			u["kb"] = 0.4
			u["hs"] = 0.3
			u["sk"] = 2.4
			C.cam_punch = 7.0
			f.play("TR_r_ascen", 0.03, 1, true)
			if S["H"] != null:
				S["H"]["fin"].call()
				S["H2"]["fin"].call()
				S["H"] = null
			var g := _suelo(f)
			for i in 9:
				arcoSuelo(g, dir.rotated(JY, (i - 4) * 0.12), 4 + randf() * 3)
			grietas(g, 10, 1.6)
			polvo(g, 16, {"r": 0.6, "sp": 5, "s": 1.1, "T": 1.2, "op": 0.38})
			electroEnvolver(x, 22, 1.6)
			luz(ctr(x), COLS["rayo"], 160, 0.8)
			golpeUlt(f, x, 45)
			x.paral = 0.0
			for e in O:
				var o = e["o"]
				if e["H"] != null:
					e["H"]["fin"].call()
					e["H2"]["fin"].call()
					e["H"] = null
				electroEnvolver(o, 14, 1.4)
				golpeUlt(f, o, 45)
				o.paral = 0.0
				o.play("TR_v_volando", 0.05, 1, true)
				e["p0"] = o.position
			x.play("TR_v_volando", 0.05, 1, true)
			u["x0"] = x.position
			var mid := sety(f.position.lerp(xp, 0.6), 1.4)
			cam(u, sety(mid + sd * 5.5 + dir * 1, 1.6), mid, true))
		if u["hechos"].has("e") and t < 5.3:
			var uu := minf(1.0, (t - 4.4) / 0.9)
			var x0: Vector3 = u["x0"]
			x.position = x0 + dir * (uu * 4.5)
			x.position.y = x0.y * (1 - uu) + sin(uu * PI) * 0.6
			for e in O:
				var o = e["o"]
				var p0: Vector3 = e["p0"]
				o.position = p0 + (e["d"] as Vector3) * (uu * 3.5)
				o.position.y = p0.y * (1 - uu) + sin(uu * PI) * 0.5
			if randf() < 0.6:
				electroEnvolver(x, 1, 1.1)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 8)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(x.position + sd * 3.8 + dir * -1.2, 1.1), rdt * 6)
		una(u, "f", 5.3, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			u["g0"] = sety(xp + dir * 4.5, 0)
			x.position = u["g0"]
			x.play("TR_v_rodilla", 0.12, 1, true)
			u["sk"] = 1.0
			polvo(sety(u["g0"], 0.05), 10, {"dir": dir, "sp": 4, "s": 1, "T": 1.2, "op": 0.35})
			cam(u, sety(u["g0"] + dir * 2.6 + sd * 2.2, 0.6), sety(u["g0"], 0.8), true))
		if u["hechos"].has("f") and t < 6.2:
			var uu := minf(1.0, (t - 5.3) / 0.6)
			x.position = (u["g0"] as Vector3) + dir * ((1 - (1 - uu) * (1 - uu)) * 1.6)
			if uu < 1 and randf() < 0.7:
				polvo(sety(x.position, 0.05), 1, {"dir": dir, "sp": 2, "s": 0.8, "T": 0.8, "op": 0.3})
				arcoSuelo(x.position, -dir, 1)
			if randf() < 0.35:
				electroEnvolver(x, 1, 1)
			una(u, "f2", 5.9, func(): x.paral = C.t_now + 99)
		una(u, "g", 6.3, func():
			f.play("TR_b_fin", 0.7, 1, true)
			cam(u, sety(f.position + dir * 2.4 + sd * 1.2, 0.5), hc(f, 0.4), true)
			for i in 6:
				humoN(sety(f.position, 0.3 + randf() * 1.4), 0x3a3a44, 1, {"r": 0.3, "s": 0.5, "s1": 1.4, "T": 1.5, "sp": 0.3, "up": 0.6, "op": 0.35}))
		if t > 6.3:
			u["cam"]["p"] += dir * (-rdt * 0.35)
			if randf() < 0.3:
				electroEnvolver(f, 1, 0.7)
		u["fin"] = func():
			if S["H"] != null:
				S["H"]["fin"].call()
				S["H2"]["fin"].call()
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.position.y = 0
			x.paral = 0.0
			if C.alive(x):
				aturdir(x, 1.6)
			for e in O:
				var o = e["o"]
				if e["H"] != null:
					e["H"]["fin"].call()
					e["H2"]["fin"].call()
				if is_instance_valid(o):
					o.position.y = 0
					o.paral = 0.0
					if C.alive(o):
						aturdir(o, 1.6))


# PERCEPCIÓN
func _rayo_g_2_1(f):
	var x = tgt(f, 11.0)
	var fw: Vector3 = f.fwd()
	var sd := Vector3(-fw.z, 0, fw.x)
	var lento_t := func():
		area({"dur": 7.0, "tick": 0.1, "upd": func(_t, _dt):
			if C.alive(f) and randf() < 0.4:
				electroCuerpo(f, 1),
			"on_tick": func():
				if not C.alive(f):
					return
				for y in foes(f):
					if C.hd(y.position, f.position) < 30:
						sx_set(y, "tiempo", 0.2)})
		later(7, func(): filtroC(""))
	var intro := func(u: Dictionary):
		una(u, "a", 0, func():
			filtroC(BASE_F)
			f.play("TR_p_cruce", 0.35, 1, true))
		if u["t"] < 1.9:
			var uu: float = u["t"] / 1.9
			var h := wp(f, "Head")
			var r := 3.2 - uu * 2.45
			cam(u, sety(h + fw * r + sd * (0.35 * (1 - uu)), h.y - 0.25 + uu * 0.2), sety(h, h.y - 0.05))
			for tt in [0.55, 1.1, 1.6]:
				una(u, "l%s" % tt, tt, func():
					u["sk"] = 0.25
					electroEnvolver(f, 3, 0.8)
					luz(h, COLS["rayo"], 25, 0.2))
			if randf() < 0.15:
				electroEnvolver(f, 1, 0.6)
		una(u, "b", 1.9, func():
			cuadroImpacto(u)
			u["baseF"] = GRIS
			u["sk"] = 1.4
			f.play("TR_p_abre2", 0.05, 1, true)
			electroEnvolver(f, 18, 1.4)
			luz(ctr(f) + fw * -1.5, COLS["rayo"], 200, 0.8)
			cam(u, sety(f.position + fw * 3.4 + sd * 0.4, 1.05), sety(ctr(f), f.position.y + 1.3), true)
			for i in 26:
				var o := ctr(f) + fw * -0.3
				var q := o + fw * -(2 + randf() * 4) + sd * ((randf() - 0.5) * 7) + Vector3(0, (randf() - 0.3) * 4, 0)
				chispazo(o, q, COLS["rayo"], 1.3, 0.5)
			for i in 40:
				var a := i / 40.0 * 6.28
				arcoSuelo(f.position, Vector3(cos(a), 0, sin(a)), 9 + randf() * 8, COLS["rayo"], 0.7)
			polvo(sety(f.position, 0.05), 20, {"r": 1, "sp": 7, "s": 1.2, "T": 1.2, "op": 0.3}))
	if x == null or esquivoUlt(x):
		if x != null:
			C.tag(x, "ESQUIVÓ")
		ultCine(f, null, "PERCEPCIÓN", 3.6, func(u, _dt):
			efectosUlt(u)
			intro.call(u)
			if u["t"] > 1.9:
				var uu := minf(1.0, (u["t"] - 1.9) / 1.6)
				var e := 1 - (1 - uu) * (1 - uu)
				cam(u, sety(f.position + fw * (2.5 + e * 8) + sd * (e * 3), 1.4 + e * 8), ctr(f))
			u["fin"] = func():
				filtroC(GRIS)
				lento_t.call())
		return
	face(f, x.position)
	face(x, f.position)
	var xp: Vector3 = x.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd2: Vector3 = ds[1]
	var fant := []
	var PC := ["TR_r_horiz", "TR_r_ascen", "TR_r_desc", "TR_r_estoc", "TR_r_horiz", "TR_r_ascen"]
	var T0 := [3.6, 3.95, 4.3, 4.62, 4.92, 5.2]
	ultCine(f, x, "PERCEPCIÓN", 8.9, func(u, _dt):
		efectosUlt(u)
		intro.call(u)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "x0", 0, func(): x.play("Aire_M_Guardia", 0.2))
		if t > 2.4 and t < 2.9:
			var uu := (t - 2.4) / 0.5
			var e := 1 - (1 - uu) * (1 - uu)
			cam(u, sety(f.position + fw * (2.5 + e * 6) + sd * (e * 2.5), 1.4 + e * 6), ctr(f).lerp(ctr(x), e * 0.5))
		una(u, "c", 2.9, func():
			var n := "Aire_N_Bloqueo"
			x.play(n if x.m.has(n) else "Aire_M_Guardia", 1.6, 0.035, true)
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * 1.5 + sd2 * 0.45, hx.y - 0.05), hx, true))
		if t > 2.9 and t < 3.6:
			var hx := wp(x, "Head")
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(hx + x.fwd() * 1, hx.y), rdt * 0.6)
			u["cam"]["m"] = hx
			for tt in [3.05, 3.4]:
				una(u, "lt%s" % tt, tt, func(): u["sk"] = 0.2)
		una(u, "r0", 3.2, func():
			f.play("TR_p_arranque", 0.1, 1, true)
			electroEnvolver(f, 10, 1.2)
			var h := wp(f, "Head")
			cam(u, sety(f.position + dir * 2.2 + sd2 * 1.3, 0.45), sety(h, h.y - 0.3), true))
		if t > 3.2 and t < 3.6:
			if randf() < 0.5:
				arcoSuelo(f.position, (-dir).rotated(JY, randf() - 0.5), 1.5)
			electroEnvolver(f, 1, 1.1)
		for i in T0.size():
			una(u, "h%d" % i, T0[i], func():
				var a := fmod(i * 2.1 + 0.9, 6.28)
				var np := xp + Vector3(sin(a) * 1.45, 0, cos(a) * 1.45)
				var o0: Vector3 = f.position
				for k in 5:
					chispazo(sety(o0.lerp(np, k / 5.0), 1 + randf() * 0.3), sety(o0.lerp(np, (k + 1) / 5.0), 1 + randf() * 0.3), COLS["rayo"], 1, 0.35)
				f.position = np
				face(f, xp)
				f.play(PC[i], 0.03, 1, true)
				electroEnvolver(f, 8, 1.2)
				luz(ctr(x), COLS["rayo"], 40, 0.15)
				later(0.09, func():
					if U != null:
						fant.append(fantasma(f))
					chispazo(tip(f), puntoCuerpo(x), COLS["rayo"], 1, 0.3))
				var ca := a + (2.2 if i % 2 == 1 else -2.2)
				var cd := 2.8 + (i % 3) * 0.5
				cam(u, xp + Vector3(sin(ca) * cd, 0.9 + (i % 3) * 0.6, cos(ca) * cd), sety(ctr(x), x.position.y + 1.15), true))
		una(u, "d", 5.55, func():
			f.position = xp + dir * 2.2
			face(f, xp)
			f.yaw += PI
			f.play("TR_b_fin", 0.08, 1, true)
			x.m.set_ts(0.4)
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * 1.7 + sd2 * 1.3, hx.y + 0.35), sety(hx, hx.y - 0.2), true)
			u["kb"] = 0.7
			u["k"] = 0.7)
		una(u, "e", 6.15, func():
			cuadroImpacto(u)
			u["kb"] = 0.35
			u["hs"] = 0.35
			u["sk"] = 2.4
			C.cam_punch = 8.0
			for g in fant:
				chispazo(g["tip"], puntoCuerpo(x), COLS["rayo"], 1.4, 0.4)
				g["descarga"].call()
			electroEnvolver(x, 26, 1.6)
			luz(ctr(x), COLS["rayo"], 170, 0.8)
			golpeUlt(f, x, 55)
			for i in 18:
				var a := i / 18.0 * 6.28
				arcoSuelo(xp, Vector3(cos(a), 0, sin(a)), 3 + randf() * 2)
			grietas(xp, 10, 2)
			x.play("TR_v_impacto2", 0.03, 1, true)
			u["x0"] = x.position
			cam(u, sety(xp + sd2 * 4.5 + dir * -1.5, 1.3), ctr(x), true))
		una(u, "e2", 6.4, func(): x.play("TR_v_vuelo2", 0.2, 1, true))
		if u["hechos"].has("e") and t < 7.3:
			var uu := minf(1.0, (t - 6.15) / 1.15)
			var e := uu * 0.3 if uu < 0.2 else 0.06 + (uu - 0.2) / 0.8 * 0.94
			x.position = (u["x0"] as Vector3) + dir * (-e * 6.5)
			x.position.y = sin(e * PI) * 2.6
			girar(x, e * PI * 1.1)
			if randf() < 0.6:
				electroEnvolver(x, 1, 1.1)
				chispazo(ctr(x), ctr(x) + dir * 1.2, COLS["rayo"], 1, 0.3)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 8)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(x.position + sd2 * 3.8 + dir * 1.6, x.position.y + 1), rdt * 6)
		una(u, "f", 7.3, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			var g := sety(xp + dir * -6.5, 0)
			u["gs"] = g
			x.position = g
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			x.paral = C.t_now + 99
			u["sk"] = 1.0
			polvo(sety(g, 0.05), 14, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.34})
			cam(u, sety(f.position + dir * 2.3 + sd2 * 1, 0.5), hc(f, 0.4), true))
		if u["hechos"].has("f") and t < 7.7:
			var uu := (t - 7.3) / 0.4
			x.position = (u["gs"] as Vector3) + dir * (-(1 - (1 - uu) * (1 - uu)) * 1.1)
			if randf() < 0.6:
				polvo(sety(x.position, 0.05), 1, {"dir": -dir, "sp": 2, "s": 0.9, "T": 0.8, "op": 0.3})
		if t > 7.3:
			u["cam"]["p"] += dir * (rdt * 0.35)
		u["fin"] = func():
			for g in fant:
				g["quitar"].call()
			x.m.set_ts(1.0)
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.paral = 0.0
			if C.alive(x):
				aturdir(x, 1.2)
				x.st = "down"
				x.st_t = 1.2
			lento_t.call()
			later(0.01, func(): filtroC(GRIS)))


# TRUENO DE UN SOLO PASO
func _rayo_g_2_2(f):
	var x = tgt(f, 14.0)
	if x == null:
		return whiff(f)
	if esquivoUlt(x):
		C.tag(x, "ESQUIVÓ")
		return
	face(f, x.position)
	var p0: Vector3 = f.position
	var ds := dir_sd(f, x)
	var dir: Vector3 = ds[0]
	var sd: Vector3 = ds[1]
	var xp: Vector3 = x.position
	var fin := xp + dir * 4
	face(x, p0)
	var base := "brightness(.78) saturate(.85) hue-rotate(-8deg)"
	ultCine(f, x, "TRUENO DE UN SOLO PASO", 7.6, func(u, _dt):
		efectosUlt(u, base)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(base)
			f.play("TR_t_iai", 0.25, 1, true)
			x.play("Aire_M_Guardia", 0.2))
		if t < 1.6:
			var uu := t / 1.6
			electroEnvolver(f, 1 + int(uu * 3), 0.9 + uu * 0.6)
			if randf() < 0.35:
				arcoSuelo(f.position, Vector3(randf() - 0.5, 0, randf() - 0.5).normalized(), 1 + uu * 2)
			if randf() < 0.2:
				polvo(sety(f.position, 0.05), 1, {"r": 1.2, "sp": 1.5, "s": 0.9, "T": 1, "op": 0.25})
			if t < 1.15:
				var a := -1.9 + uu * 1.5
				var r := 4.5 - uu * 2
				cam(u, sety(f.position + dir * (cos(a) * r) + sd * (sin(a) * r), 0.35 + uu * 1.2), sety(ctr(f), f.position.y + 0.5 + uu * 0.3))
		una(u, "b", 0.9, func(): f.play("TR_t_iai2", 0.3, 1, true))
		una(u, "c", 1.15, func():
			u["k"] = 0.45
			var h := wp(f, "Head")
			cam(u, sety(h + dir * 0.95 + sd * 0.25, h.y + 0.05), h, true))
		una(u, "d", 1.6, func():
			u["k"] = 1.0
			cuadroImpacto(u)
			u["sk"] = 1.2
			f.position = fin
			face(f, xp)
			f.yaw += PI
			f.play("TR_t_corte", 0.02, 1, true)
			x.play("TR_v_impacto2", 0.02, 1, true)
			for i in 3:
				rayo(sety(p0, 0.9 + i * 0.15), sety(fin, 1 - i * 0.1), GC["rayo"], 1.6, 0.012 if i > 0 else 0.035, 4)
			electroEnvolver(x, 12, 1.3)
			golpeUlt(f, x, 20)
			for i in 8:
				arcoSuelo(p0.lerp(fin, i / 8.0), sd * (1.0 if randf() < 0.5 else -1.0), 1.5)
			u["k"] = 0.035
			u["bt"] = 0.0)
		if u["hechos"].has("d") and not u["hechos"].has("e"):
			u["bt"] += rdt
			var a: float = u["bt"] * 2.6
			var mid := sety(xp.lerp(fin, 0.3), 1.1)
			cam(u, sety(mid + sd * (cos(a) * 4.2) + dir * (sin(a) * 4.2), 2 + sin(a * 0.5) * 0.4), mid, true)
			if u["bt"] > 1.1:
				una(u, "e", 0, func(): u["k"] = 1.0)
		una(u, "f", 1.66, func():
			x.play("TR_v_vuelo2", 0.2, 1, true)
			u["x0"] = x.position)
		if u["hechos"].has("f") and t < 3.45:
			var uu := minf(1.0, (t - 1.66) / 1.4)
			var e := 1 - (1 - uu) * (1 - uu)
			x.position = (u["x0"] as Vector3) + dir * (e * 1.2)
			x.position.y = e * 4.6
			girar(x, -e * PI * 0.9)
			if randf() < 0.5:
				electroEnvolver(x, 1)
		una(u, "g", 1.95, func():
			f.play("TR_t_impulso", 0.12, 1, true)
			polvo(sety(f.position, 0.05), 6, {"r": 0.5, "sp": 2, "s": 0.9, "T": 0.8, "op": 0.3}))
		una(u, "g2", 2.2, func():
			f.play("TR_t_ascenso", 0.15, 1, true)
			grietas(f.position, 6, 1)
			polvo(sety(f.position, 0.05), 12, {"r": 0.6, "sp": 4, "s": 1, "T": 1, "op": 0.35})
			arcoSuelo(f.position, -dir, 2)
			u["c1"] = f.position)
		if u["hechos"].has("g2") and t < 3.25:
			var uu := (t - 2.2) / 1.05
			var e := 1 - (1 - uu) * (1 - uu)
			f.position = (u["c1"] as Vector3).lerp(xp + dir * 0.6, e)
			f.position.y = e * 7.4
			face(f, xp)
			electroEnvolver(f, 1, 1.1)
			var mid: Vector3 = f.position.lerp(x.position, 0.5)
			cam(u, sety(mid + sd * 5.2 + dir * -1, maxf(0.8, mid.y - 1)), sety(mid, mid.y + 0.4))
		una(u, "i", 3.25, func():
			u["k"] = 0.4
			var tp := tip(f)
			electroEnvolver(f, 18, 1.5)
			luz(tp, COLS["rayo"], 140, 0.6)
			u["sk"] = 0.6
			f.play("TR_t_picado", 0.15, 1, true)
			cam(u, sety(f.position + sd * -2.4 + dir * 1.4, f.position.y - 1.2), sety(f.position, f.position.y + 0.6), true))
		if u["hechos"].has("i") and t < 3.45:
			var t2 := tip(f)
			for k in 2:
				chispazo(t2 + Vector3((randf() - 0.5) * 0.6, (randf() - 0.5) * 0.6, (randf() - 0.5) * 0.6), t2, COLS["rayo"], 1, 0.2)
		una(u, "j", 3.45, func():
			u["k"] = 0.6
			u["c0"] = f.position
			u["xy0"] = x.position.y
			u["xa"] = x.position)
		if u["hechos"].has("j") and not u["hechos"].has("k"):
			var uu := minf(1.0, (t - 3.45) / 0.4)
			var u2 := minf(1.0, (t - 3.45) / 0.3)
			var xa: Vector3 = u["xa"]
			if not u["hechos"].has("j2"):
				x.position.y = u["xy0"] * (1 - u2 * u2)
				x.position.x = xa.x + (xp.x - xa.x) * u2
				x.position.z = xa.z + (xp.z - xa.z) * u2
				girar(x, -PI * 0.9 + u2 * PI * 0.4)
			una(u, "j2", 3.75, func():
				x.position = sety(xp, 0)
				x.play("TR_v_tendido", 0.03, 1, true)
				girar(x, PI / 2)
				x.m.position = Vector3(0, 0.15, 0)
				polvo(sety(xp, 0.05), 14, {"r": 1, "sp": 4, "s": 1.1, "T": 1.2, "op": 0.38})
				u["sk"] = 0.8)
			var ch: Vector3 = sety(wp(x, "Spine2"), 0) if u["hechos"].has("j2") else xp
			var dest := ch + dir * -0.45
			var c0: Vector3 = u["c0"]
			f.position = Vector3(c0.x + (dest.x - c0.x) * uu, c0.y * (1 - uu * uu), c0.z + (dest.z - c0.z) * uu)
			face(f, ch)
			electroEnvolver(f, 3, 1.3)
			var mid: Vector3 = f.position.lerp(x.position, 0.5)
			var sep := maxf(3.0, f.position.distance_to(x.position) * 0.9 + 2.4)
			cam(u, sety(mid + sd * sep + dir * -1, mid.y * 0.6 + 0.7), sety(mid, mid.y * 0.8 + 0.5))
		una(u, "k", 3.85, func():
			cuadroImpacto(u)
			u["k"] = 0.03
			u["fr"] = 0.0
			u["sk"] = 2.5
			C.cam_punch = 8.0
			var ch := sety(wp(x, "Spine2"), 0)
			f.position = ch + dir * -0.45
			f.position.y = 0
			face(f, ch)
			f.play("TR_t_clavado", 0.02, 1, true)
			x.paral = C.t_now + 99
			golpeUlt(f, x, 55)
			cam(u, sety(ch + sd * 2.6 + dir * -0.6, 0.55), sety(ch, 0.55), true))
		if u["hechos"].has("k") and not u["hechos"].has("l"):
			u["fr"] += rdt
			if u["fr"] > 0.38:
				una(u, "l", 0, func():
					u["k"] = 0.3
					electroEnvolver(x, 18, 1.5)
					electroEnvolver(f, 12, 1.3)
					luz(sety(xp, 1.2), COLS["rayo"], 170, 1)
					for i in 28:
						var a := i / 28.0 * 6.28
						arcoSuelo(xp, Vector3(cos(a), 0, sin(a)), 4 + randf() * 4)
					grietas(xp, 14, 2.4)
					polvo(sety(xp, 0.05), 30, {"r": 1.5, "sp": 7, "s": 1.4, "T": 1.6, "op": 0.42})
					escombros(xp, 22, {"sp": 7, "up": 7}))
		una(u, "m", 4.25, func(): u["k"] = 1.0)
		if t > 4.25 and t < 6.2:
			var a := (t - 4.25) * 0.55
			var r := 5.5 - (t - 4.25) * 1
			var c0: Vector3 = f.position.lerp(x.position, 0.5)
			cam(u, sety(c0 + sd * (cos(a) * r) + dir * (-sin(a) * r), 1 + (t - 4.25) * 0.3), sety(c0, 0.6))
			if randf() < 0.3:
				arcoSuelo(xp, Vector3(randf() - 0.5, 0, randf() - 0.5).normalized(), 2.5)
			if randf() < 0.5:
				electroEnvolver(x, 1)
		una(u, "n", 5.4, func():
			revesEspada(f, false)
			f.play("TR_remate", 0.9, 1, true))
		una(u, "o", 6.2, func():
			cam(u, sety(f.position + dir * 2.2 + sd * -1, 0.45), hc(f, 0.5), true))
		if t > 6.2:
			u["cam"]["p"] += dir * (-rdt * 0.4)
			if randf() < 0.4:
				electroEnvolver(f, 1, 0.8)
		u["fin"] = func():
			revesEspada(f, false)
			x.m.rotation.x = 0
			x.m.position = Vector3.ZERO
			x.paral = 0.0
			if C.alive(x):
				aturdir(x, 1.6)
				x.st = "down"
				x.st_t = 1.4)


# RÁFAGA LÍMITE
func _rayo_g_2_3(f):
	var x = tgt(f, 7.0)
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
	var T0 := [1.0, 1.45, 1.85, 2.2, 2.5, 2.78]
	var PC := ["TR_r_horiz", "TR_r_ascen", "TR_r_desc", "TR_r_estoc", "TR_r_horiz", "TR_r_ascen"]
	var PV := ["TR_v_lado", "TR_v_doblado", "TR_v_impacto2", "TR_v_doblado", "TR_v_lado", "TR_v_impacto2"]
	var giro := [0.6, 0.0, 0.0, 0.0, -0.6, 0.0]
	ultCine(f, x, "RÁFAGA LÍMITE", 7.4, func(u, _dt):
		efectosUlt(u)
		var rdt: float = u["rdt"]
		var t: float = u["t"]
		una(u, "a", 0, func():
			filtroC(BASE_F)
			f.play("TR_p_arranque", 0.3, 1, true)
			x.play("Aire_M_Guardia", 0.2))
		if t < 1:
			cam(u, sety(f.position + dir * (1.6 - t * 0.5) + sd * 0.9, 0.35 + t * 0.5), wp(f, "Head"))
			electroEnvolver(f, 2 + int(t * 3), 1 + t * 0.5)
			if randf() < 0.4:
				arcoSuelo(f.position, Vector3(randf() - 0.5, 0, randf() - 0.5).normalized(), 2)
		if t > 1 and t < 3.1 and u.has("yawT"):
			var d: float = u["yawT"] - x.yaw
			d = atan2(sin(d), cos(d))
			x.yaw += d * minf(1.0, rdt * u["k"] * 5)
		for i in T0.size():
			una(u, "h%d" % i, T0[i], func():
				var a := fmod(i * 2.3 + 0.6, 6.28)
				var np := xp + Vector3(sin(a) * 1.5, 0, cos(a) * 1.5)
				var o0: Vector3 = f.position
				for k in 6:
					chispazo(sety(o0.lerp(np, k / 6.0), 0.9 + randf() * 0.4), sety(o0.lerp(np, (k + 1) / 6.0), 0.9 + randf() * 0.4), COLS["rayo"], 1.2, 0.45)
				f.m.visible = true
				f.position = np
				face(f, xp)
				f.yaw += giro[i]
				f.play(PC[i], 0.03, 1, true)
				electroEnvolver(f, 10, 1.3)
				x.play(PV[i], 0.03, 1, true)
				x.position.y = 0
				electroEnvolver(x, 10, 1.3)
				golpeUlt(f, x, 7)
				u["hs"] = 0.09
				u["sk"] = 0.9
				if i == 0:
					cuadroImpacto(u)
				luz(ctr(x), COLS["rayo"], 70, 0.2)
				later(0.12, func():
					if U == null:
						return
					u["yawT"] = atan2(np.x - xp.x, np.z - xp.z)
					var n := "Aire_N_Bloqueo" if i % 2 == 1 else "Aire_K_slash"
					x.play(n if x.m.has(n) else "Aire_M_Guardia", 0.12, 0.75, true)
					later(0.1, func():
						if U != null:
							f.m.visible = false
							for k in 4:
								chispazo(sety(np, 0.4 + k * 0.4), sety(np, 0.6 + k * 0.4) + sd * ((randf() - 0.5) * 0.8), COLS["rayo"], 1, 0.3)))
				var ca := a + (1.9 if i % 2 == 1 else -1.9)
				var cd := 2.6 + (i % 3) * 0.6
				cam(u, xp + Vector3(sin(ca) * cd, 0.7 + (i % 3) * 0.7, cos(ca) * cd), sety(ctr(x), x.position.y + 1.1), true))
		una(u, "b", 3.1, func():
			f.m.visible = false
			f.position = xp + dir * -0.3
			f.position.y = 9
			x.play("TR_v_busca", 0.3, 1, true)
			u["yb"] = x.yaw
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * 1.6 + sd * 0.5, hx.y - 0.1), hx, true))
		if u["hechos"].has("b") and t < 4.1:
			x.yaw = u["yb"] + sin((t - 3.1) * 5) * 0.9
			u["cam"]["m"] = wp(x, "Head")
			if randf() < 0.15:
				electroEnvolver(x, 1, 1)
		una(u, "c", 4.1, func():
			x.play("TR_v_mira", 0.25, 1, true)
			face(x, sety(f.position, 0) + dir * -1)
			f.m.visible = true
			f.play("TR_t_picado", 0.05, 1, true)
			face(f, xp)
			u["kb"] = 0.6
			u["k"] = 0.6
			var hx := wp(x, "Head")
			cam(u, sety(hx + x.fwd() * -0.9 + sd * 0.45, hx.y - 0.15), f.position.lerp(hx, 0.12), true)
			u["c0"] = f.position)
		if u["hechos"].has("c") and t < 4.9:
			var uu := minf(1.0, (t - 4.1) / 0.8)
			var dest := xp + dir * -0.55
			var c0: Vector3 = u["c0"]
			f.position = Vector3(c0.x + (dest.x - c0.x) * uu, c0.y * (1 - uu * uu), c0.z + (dest.z - c0.z) * uu)
			electroEnvolver(f, 2, 1.3)
			var tp := tip(f)
			chispazo(tp, tp + Vector3(0, 1.2, 0), COLS["rayo"], 1, 0.25)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(sety(f.position, f.position.y + 0.8), rdt * 10)
			if uu > 0.55:
				u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(xp + sd * 4.5, 1.2), rdt * 5)
				u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 5)
		una(u, "v", 4.9, func():
			cuadroImpacto(u)
			u["kb"] = 0.35
			u["hs"] = 0.35
			u["sk"] = 2.6
			C.cam_punch = 8.0
			f.position = xp + dir * -0.55
			f.position.y = 0
			f.play("TR_planta", 0.02, 1, true)
			golpeUlt(f, x, 35)
			electroEnvolver(x, 26, 1.6)
			electroEnvolver(f, 14, 1.4)
			luz(ctr(x), COLS["rayo"], 220, 1)
			for i in 30:
				var a := i / 30.0 * 6.28
				arcoSuelo(xp, Vector3(cos(a), 0, sin(a)), 4 + randf() * 4)
			for i in 16:
				var a := i / 16.0 * 6.28
				var q := xp + Vector3(cos(a) * 2.5, 0.2 + randf() * 2.5, sin(a) * 2.5)
				chispazo(ctr(x), q, COLS["rayo"], 1.2, 0.4)
			grietas(xp, 14, 2.6)
			polvo(sety(xp, 0.05), 30, {"r": 1.5, "sp": 8, "s": 1.4, "T": 1.6, "op": 0.42})
			escombros(xp, 20, {"sp": 7, "up": 7})
			x.play("TR_v_vuelo2", 0.05, 1, true)
			u["x0"] = x.position
			cam(u, sety(xp + sd * 5 + dir * -1.5, 1.4), ctr(x), true))
		if u["hechos"].has("v") and t < 6:
			var uu := minf(1.0, (t - 4.9) / 1.1)
			x.position = (u["x0"] as Vector3) + dir * (uu * 5)
			x.position.y = sin(uu * PI) * 2
			girar(x, -uu * PI * 1.5)
			if randf() < 0.5:
				electroEnvolver(x, 1, 1.1)
			u["cam"]["m"] = (u["cam"]["m"] as Vector3).lerp(ctr(x), rdt * 8)
			u["cam"]["p"] = (u["cam"]["p"] as Vector3).lerp(sety(x.position + sd * 3.8 + dir * -1.6, x.position.y + 1), rdt * 6)
		una(u, "w", 6, func():
			u["kb"] = 1.0
			u["k"] = 1.0
			var g := sety(xp + dir * 5, 0)
			x.position = g
			x.play("TR_v_tendido", 0.05, 1, true)
			girar(x, PI / 2)
			x.m.position = Vector3(0, 0.15, 0)
			x.paral = C.t_now + 99
			polvo(sety(g, 0.05), 12, {"r": 1, "sp": 4, "s": 1, "T": 1.2, "op": 0.34})
			u["sk"] = 0.8
			var m2: Vector3 = g.lerp(f.position, 0.5)
			cam(u, sety(m2 + sd * 6, 1.6), sety(m2, 0.6), true))
		una(u, "x", 6.5, func():
			f.play("TR_b_fin", 0.6, 1, true)
			cam(u, sety(f.position + dir * 2.2 + sd * -1.1, 0.5), hc(f, 0.4), true))
		if t > 6.5:
			u["cam"]["p"] += dir * (-rdt * 0.35)
			if randf() < 0.3:
				electroEnvolver(f, 1, 0.7)
		u["fin"] = func():
			f.m.visible = true
			girar(x, 0)
			x.m.position = Vector3.ZERO
			x.paral = 0.0
			if C.alive(x):
				aturdir(x, 1.2)
				x.st = "down"
				x.st_t = 1.2)
