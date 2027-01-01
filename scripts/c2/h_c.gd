class_name C2HC
extends C2HOsc
## Modo elemental C, arma cargada y estela de la espada: pasados tal cual del prototipo

const WTINT := {"rayo": [null, 0x6fd2ff, 0.55], "fuego": [null, 0x5a1800, 0.35], "tierra": [0x7a6a58, 0x3a2810, 0.2], "aire": [null, 0xcff0ff, 0.25], "luz": [0xfffaf0, 0xfff0b8, 3.2], "oscuridad": [0x12031c, 0x2a0650, 0.55]}
const NT := 24
static var FLAME_T: ImageTexture


static func _flame_tex() -> ImageTexture:
	if FLAME_T != null:
		return FLAME_T
	var W := 64
	var H := 128
	var im := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var ty := float(y) / H
			var half := 30.0 * pow(sin(PI * clampf(ty, 0, 1)), 0.7) * pow(ty, 0.55)
			if absf(x - 32.0) > half:
				im.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var d := Vector2(x - 32.0, y - 88.0).length() / 40.0
			var c: Color
			if d < 0.25:
				c = Color(1, 1, 0.9).lerp(Color(1, 0.78, 0.31, 0.95), d / 0.25)
			elif d < 0.6:
				c = Color(1, 0.78, 0.31, 0.95).lerp(Color(1, 0.35, 0.04, 0.5), (d - 0.25) / 0.35)
			else:
				c = Color(1, 0.35, 0.04, 0.5).lerp(Color(0.78, 0.08, 0, 0), clampf((d - 0.6) / 0.4, 0, 1))
			im.set_pixel(x, y, c)
	FLAME_T = ImageTexture.create_from_image(im)
	return FLAME_T


func activar_c(f) -> bool:
	if C.cuenta > 0.0 or f.dead or f.cds["C"] > 0.0 or f.atk != null or C.ocupado(f) or C.ultis.activo():
		return false
	var el: String = f.el
	f.cds["C"] = C.CCD
	f.c_hits = 0
	var colx: Color = cc(COLS[el])
	if el == "aire":
		f.charge = CDUR
		if f.jug:
			C.evento("ARMA CARGADA: " + C.NOM[el], colx)
		onda(f.position, COLS[el], 1.6, 0.5)
		return true
	f.st = "cast"
	f.st_t = 1.3
	f.guard = false
	f.vel = Vector3.ZERO
	f.atk = null
	if f.manten != null:
		soltar_manten(f, false)
	if el in ["fuego", "rayo", "luz"]:
		f.play("TR_c_filo0", 0.15, 1.0, true)
		later(0.35, func():
			if C.alive(f) and f.st == "cast":
				f.play("TR_c_filo1", 0.7, 1.0, true))
		var lz := luz(wp(f, "LeftHand"), COLS[el], 30, 1.3)
		fx_t(1.25, func(u, dt):
			if not C.alive(f):
				return
			dt = dt if dt else 0.016
			var a: Vector3 = manoP(f)
			var b := tip(f)
			var h := clampf((u - 0.22) / 0.6, 0.08, 1.0)
			var lh := wp(f, "LeftHand")
			if is_instance_valid(lz):
				lz.global_position = lh
			var n := maxi(1, roundi(dt * 140 * h))
			for i in n:
				var q := a.lerp(b, 0.1 + randf() * 0.9 * h)
				if el == "fuego":
					fuego(q, 1, {"r": 0.02, "v": Vector3(0, 1.3, 0), "sp": 0.25, "s": 0.17, "s1": 1.6, "T": 0.32, "up": 2.5})
				elif el == "rayo":
					if randf() < 0.25:
						chispazo(q, q + Vector3((randf() - 0.5) * 0.35, (randf() - 0.5) * 0.35, (randf() - 0.5) * 0.35), COLS["rayo"], 1, 0.12)
				elif randf() < 0.3:
					destello(q, 0xfff2c0, 0.35, 0.1)
			if el == "fuego":
				fuego(lh, 1, {"r": 0.03, "s": 0.2, "T": 0.25, "v": Vector3(0, 0.8, 0), "sp": 0.2})
			elif el == "rayo" and randf() < 0.3:
				electroEnvolver(f, 1, 0.9))
	elif el == "tierra":
		f.play("TR_e_esfuerzo", 0.15, 1.0, true)
		later(0.75, func():
			if C.alive(f) and f.st == "cast":
				f.play("TR_planta", 0.1, 1.0, true))
		# las rocas salen del suelo alrededor, flotan y vuelan a pegarse al cuerpo
		grietas_suelo(sety(f.position, 0), 2.6, 2.6, 9)
		var pz := []
		var mat := mat_piedra()
		for i in 12:
			var a := i / 12.0 * TAU
			var r := 1.8 + randf() * 0.8
			var m := piedra_m(g_roca_irreg(0.16 + randf() * 0.12), true, false, mat)
			m.global_position = f.position + Vector3(cos(a) * r, -0.3, sin(a) * r)
			pz.append({"m": m, "p0": m.global_position, "h": 1.0 + (i % 3) * 0.45})
			trozos(sety(m.global_position, 0.05), 2, 2.5, 0.07, 0.8)
		fx_t(1.25, func(u, _dt):
			for i in pz.size():
				var o: Dictionary = pz[i]
				if not is_instance_valid(o["m"]):
					continue
				var arriba := sety(o["p0"], float(o["h"]))
				if u < 0.55:
					var k: float = u / 0.55
					o["m"].global_position = (o["p0"] as Vector3).lerp(arriba, 1.0 - (1.0 - k) * (1.0 - k))
				else:
					var k2: float = (u - 0.55) / 0.45
					o["m"].global_position = arriba.lerp(f.position + Vector3(0, 1.1, 0), k2 * k2)
					o["m"].scale = Vector3.ONE * maxf(0.2, 1.0 - k2 * 0.6)
				o["m"].rotation += Vector3(0.12, 0.08, 0.05),
			func():
				for o in pz:
					quitar(o["m"]))
		later(0.78, func():
			if not C.alive(f):
				return
			trozos(sety(f.position, 0.1), 8, 4.0, 0.12, 1.2)
			C.shake(0.35)
			limpiarTerreno(4))
	elif el == "oscuridad":
		f.play("TR_p_cruce", 0.15, 1.0, true)
		later(0.65, func():
			if C.alive(f) and f.st == "cast":
				f.play("TR_p_abre2", 0.08, 1.0, true))
		fx_t(1.2, func(u, _dt):
			if not C.alive(f):
				return
			oscurecer(f, minf(0.94, u * 1.1))
			if randf() < 0.6:
				humoN(sety(f.position, 0.2 + u * 1.6), 0x12061e, 1, {"r": 0.4, "s": 0.5, "s1": 1.2, "T": 0.8, "up": 0.6, "op": 0.6}))
		later(0.65, func():
			if C.alive(f):
				luz(ctr(f), 0x7a2aff, 90, 0.5)
				C.shake(0.2))
	later(1.3, func():
		if not C.alive(f):
			return
		if f.st == "cast":
			f.st = "idle"
			f.st_t = 0.0
		iniciar_c(f))
	if f.jug:
		C.evento("MODO ELEMENTAL: " + C.NOM[el], colx, 1.2)
	return true


func iniciar_c(f) -> void:
	var el: String = f.el
	f.modo_c = el
	f.charge = CDUR
	sx_set(f, "c" + el, CDUR)
	if el == "rayo":
		sx_set(f, "armaduraR", CDUR)
	elif el == "tierra":
		f.armadura = C.t_now + CDUR
		sx_set(f, "steady", CDUR)
		f.m.scale = Vector3.ONE * 1.1
		# armadura de piedra completa: pecho, espalda, hombros, brazos, cintura, piernas y casco
		f.set_meta("rocas", armadura_piedra(f, true))
	elif el == "luz":
		f.luz_n = 3
		f.luz_t = 0.0
		f.luz_stack = 0
		var g: Node3D = load("res://assets/models/c2/sw_luz.glb").instantiate()
		C.add_child(g)
		g.scale = Vector3.ONE * 0.62
		for mi in g.find_children("*", "MeshInstance3D", true, false):
			var mt := StandardMaterial3D.new()
			mt.albedo_color = cc(0xfff6d8)
			mt.emission_enabled = true
			mt.emission = cc(0xffd77a)
			mt.emission_energy_multiplier = 1.6
			(mi as MeshInstance3D).material_override = mt
		f.set_meta("espCorta", g)
	elif el == "oscuridad":
		oscurecer(f, 0.94)
		for e in f.get_meta("col_orig", []):
			var mt: StandardMaterial3D = e[0]
			mt.emission_enabled = true
			mt.emission = cc(0x3a0a6a)
			mt.emission_energy_multiplier = 0.55
		var ts := []
		for i in 3:
			ts.append({"T": tentaculo(null, 1.7, 0.07), "f": i * 2.1, "lado": i - 1})
		f.set_meta("tents", ts)


func fin_c(f) -> void:
	var el: String = f.modo_c
	f.modo_c = ""
	f.charge = 0.0
	if el == "tierra":
		f.armadura = 0.0
		f.m.scale = Vector3.ONE
		quitar_armadura(f.get_meta("rocas", []))
		f.remove_meta("rocas")
	elif el == "luz":
		var g = (f.get_meta("espCorta") if f.has_meta("espCorta") else null)
		if g != null and is_instance_valid(g):
			g.queue_free()
		f.remove_meta("espCorta")
		f.luz_stack = 0
	elif el == "oscuridad":
		restaurarColor(f)
		for e in f.get_meta("col_orig", []):
			e[0].emission_enabled = false
		for t in f.get_meta("tents", []):
			t["T"]["fin"].call()
		f.remove_meta("tents")
		humoN(ctr(f), 0x12061e, 8, {"r": 0.5, "s": 0.6, "s1": 1.4, "T": 0.9})


func tick_c(f, dt: float) -> void:
	arma_cargada(f, dt)
	estela(f)
	var el: String = f.modo_c
	if el == "":
		return
	if f.dead or not sx_on(f, "c" + el):
		fin_c(f)
		return
	var a: Vector3 = manoP(f)
	var b := tip(f)
	if el == "fuego":
		var n := maxi(1, roundi(dt * 70))
		for i in n:
			fuego(a.lerp(b, 0.15 + randf() * 0.85), 1, {"r": 0.02, "v": Vector3(0, 1.1, 0), "sp": 0.25, "s": 0.15, "s1": 1.6, "T": 0.28, "up": 2.5})
	elif el == "rayo":
		if randf() < dt * 14:
			var q := a.lerp(b, randf())
			chispazo(q, q + Vector3((randf() - 0.5) * 0.4, (randf() - 0.5) * 0.4, (randf() - 0.5) * 0.4), COLS["rayo"], 1, 0.1)
		if randf() < dt * 9:
			electroEnvolver(f, 1, 1)
	elif el == "tierra":
		if f.dash != null and randf() < dt * 20:
			polvo(sety(f.position, 0.05), 1, {"r": 0.4, "sp": 2, "s": 1, "T": 0.8, "op": 0.35})
		f.paral = 0.0
	elif el == "luz":
		f.hp = minf(f.hp_max, f.hp + 1.8 * dt)
		f.luz_t += dt
		if f.luz_n < 3 and f.luz_t > 1.2:
			f.luz_t = 0.0
			f.luz_n += 1
			destello(wp(f, "LeftHand"), 0xfff2c0, 0.6, 0.15)
		var g = (f.get_meta("espCorta") if f.has_meta("espCorta") else null)
		if g != null and is_instance_valid(g):
			g.visible = f.luz_n > 0
			var h := wp(f, "LeftHand")
			var fa := wp(f, "LeftForeArm")
			g.global_position = h
			var d := (h - fa).normalized()
			if d.length() > 0.1:
				g.quaternion = Quaternion(JY, d)
			if randf() < dt * 6:
				destello(h, 0xfff2c0, 0.25, 0.1)
	elif el == "oscuridad":
		var fw: Vector3 = f.fwd()
		var sd := Vector3(-fw.z, 0, fw.x)
		var base := wp(f, "Spine2") + fw * -0.12
		for t in f.get_meta("tents", []):
			t["f"] += dt * 2
			t["T"]["upd"].call(curvaTentaculo(base, base + fw * -1.1 + sd * (t["lado"] * 0.8) + Vector3(0, 0.5 + sin(t["f"]) * 0.3, 0), 1, t["f"], 1))
		if randf() < dt * 5:
			humoN(ctr(f), 0x12061e, 1, {"r": 0.4, "s": 0.4, "s1": 1, "T": 0.7, "up": 0.5, "op": 0.45})


func ataque_dist_c(f) -> bool:
	var el: String = f.modo_c
	if el == "":
		return false
	var x = tgt(f, 22.0) if f.jug else C.objetivo_de(f)
	if not C.alive(x):
		return false
	var d: float = C.hd(x.position, f.position)
	if d < 4.5 or d > 22.0:
		return false
	if el == "tierra":
		if C.t_now < f.roca_t:
			return false
		f.roca_t = C.t_now + 0.8
		face(f, x.position)
		f.rk = rocaM(0.5)
		f.rk.global_position = ctr(f) + f.fwd() * 0.7
		sx_set(f, "rock", 1.0)
		roca_lanzar(f)
		return true
	if el == "luz":
		if f.luz_n <= 0 or C.t_now < f.luz_lt:
			return false
		f.luz_n -= 1
		f.luz_lt = C.t_now + 0.35
		face(f, x.position)
		f.play("Aire_M_Cast2", 0.06, 1.8, true)
		var src = (f.get_meta("espCorta") if f.has_meta("espCorta") else null)
		var g: Node3D = (src as Node3D).duplicate() if src != null and is_instance_valid(src) else Node3D.new()
		C.add_child(g)
		g.visible = true
		g.global_position = wp(f, "LeftHand")
		var st := {"hit": false}
		fx_t(1.0, func(_u, dt):
			if st["hit"] or not is_instance_valid(g):
				return
			dt = dt if dt else 0.016
			var to := ctr(x)
			var v: Vector3 = to - g.global_position
			if v.length() < 0.7:
				st["hit"] = true
				g.visible = false
				herir(f, x, 14.0)
				destello(to, 0xfff2c0, 1.4, 0.15)
				return
			v = v.normalized()
			g.global_position += v * (24 * dt)
			g.quaternion = Quaternion(JY, v)
			hebra([g.global_position - v * 0.8, g.global_position], {"col": 0xffe6a0, "w": 0.02, "T": 0.2, "len": 0.8, "op": 0.6}),
			func(): quitar(g))
		return true
	if el == "oscuridad":
		if C.t_now < f.sombra_t:
			return false
		f.sombra_t = C.t_now + 3.0
		face(f, x.position)
		f.play("Aire_M_Cast2", 0.06, 1.5, true)
		_sombra_caza(f, x)
		return true
	return false


func roca_lanzar(f) -> void:
	var m: MeshInstance3D = f.rk
	f.rk = null
	f.sx["rock"] = 0.0
	if m == null or not is_instance_valid(m):
		return
	var x = tgt(f, 20.0)
	var from := m.global_position
	var v := apuntar(f, from, x) * 24.0
	f.play("Aire_M_Cast2", 0.06, 1.6, true)
	var st := {"hit": false}
	fx_t(1.1, func(_u, dt):
		if st["hit"] or not is_instance_valid(m):
			return
		m.global_position += v * dt
		m.rotation.x += 0.2
		for y in foes(f):
			if ctr(y).distance_to(m.global_position) < 1.3:
				st["hit"] = true
				herir(f, y, 34.0, {"stun": 0.6, "knock": sety(v, 0).normalized() * 7.0})
				emit(m.global_position, GC["tierra"], 16, 4, 0.4)
				humoN(m.global_position, 0x8a7a64, 6)
				m.visible = false
				break,
		func(): quitar(m))


func _sombra_caza(f, x) -> void:
	var m := malla(g_circle(0.75, 24), 0x05000a, {"normal": true, "op": 0.95})
	m.rotation.x = -PI / 2
	var st := {"p": sety(f.position + f.fwd(), 0.03), "fin": false}
	m.global_position = st["p"]
	fx_t(3.6, func(u, dt):
		if st["fin"]:
			return
		dt = dt if dt else 0.016
		if not C.alive(x):
			st["fin"] = true
			return
		var v: Vector3 = sety(x.position, 0.03) - st["p"]
		var d := v.length()
		st["p"] += v.normalized() * minf(d, 6.2 * dt)
		if is_instance_valid(m):
			m.global_position = st["p"]
			m.scale = Vector3.ONE * (1 + sin(u * 30) * 0.06)
		if randf() < 0.6:
			humoN(sety(st["p"], 0.15), 0x12061e, 1, {"r": 0.3, "s": 0.4, "s1": 1, "T": 0.6, "up": 0.5, "op": 0.55})
		if d < 0.8:
			st["fin"] = true
			_atrapa_sombra(f, x, st["p"]),
		func(): quitar(m))


func _atrapa_sombra(f, x, p: Vector3) -> void:
	sx_set(x, "hold", 1.8)
	aturdir(x, 0.8)
	herir(f, x, 14.0)
	envenenar(x, 3.0)
	C.shake(0.45)
	luz(sety(p, 1), 0x7a2aff, 110, 0.6)
	if x.jug:
		miedo()
		C.evento("¡TE ATRAPARON LAS SOMBRAS!", Color("b07aff"), 1.2)
	var ts := []
	for i in 5:
		ts.append({"T": tentaculo(null, 2.6, 0.12), "a": i / 5.0 * 6.28, "f": randf() * 6, "h": 0.3 + i * 0.3})
	for i in 16:
		humoN(sety(p, 0.3), 0x12061e, 1, {"r": 0.3, "sp": 4, "s": 0.6, "s1": 1.6, "T": 1, "op": 0.7})
	fx_t(1.9, func(u, dt):
		var k = u / 0.15 if u < 0.15 else ((1 - u) / 0.2 if u > 0.8 else 1.0)
		for t in ts:
			t["f"] += (dt if dt else 0.016) * 3
			var b := p + Vector3(cos(t["a"]) * 0.9, -0.1, sin(t["a"]) * 0.9)
			t["T"]["upd"].call(curvaTentaculo(b, sety(x.position, x.position.y + t["h"]), maxf(0.01, k), t["f"], 1.4)),
		func():
			for t in ts:
				t["T"]["fin"].call())


# ------------------------------------------------------------ arma cargada (C activo o arma de aire)
func tintar_arma(f, el) -> void:
	if f.get_meta("swTint", "") == (el if el != null else ""):
		return
	f.set_meta("swTint", el if el != null else "")
	for mi in f.m.sw.find_children("*", "MeshInstance3D", true, false):
		var g := mi as MeshInstance3D
		if not g.has_meta("mat0"):
			g.set_meta("mat0", g.material_override)
		if el == null:
			g.material_override = g.get_meta("mat0")
			continue
		var T: Array = WTINT[el]
		var base: Material = g.get_meta("mat0") if g.get_meta("mat0") != null else (g.mesh.surface_get_material(0) if g.mesh else null)
		var mt: StandardMaterial3D = (base.duplicate() as StandardMaterial3D) if base is StandardMaterial3D else StandardMaterial3D.new()
		if T[0] != null:
			mt.albedo_color = cc(T[0])
			mt.albedo_texture = null
		mt.emission_enabled = true
		mt.emission = cc(T[1])
		mt.emission_energy_multiplier = T[2]
		g.material_override = mt


func arma_cargada(f, dt: float) -> void:
	var on: bool = f.charge > 0.0 and not f.dead
	var ct: float = (float(f.get_meta("cargaT", 0.0)) + dt) if on else 0.0
	f.set_meta("cargaT", ct)
	tintar_arma(f, f.el if (on and ct > 0.15) else null)
	for k in ["llamas", "halos"]:
		for s in f.get_meta(k, []):
			if is_instance_valid(s):
				s.visible = false
	if not on or not f.m.sw.visible:
		return
	var k := minf(1.0, ct / 0.4)
	var t: float = C.t_now
	var a: Vector3 = manoP(f)
	var b := tip(f)
	var H := func(u: float) -> Vector3: return a.lerp(b, u)
	var R := func() -> Vector3: return a.lerp(b, 0.3 + randf() * 0.7)
	var el: String = f.el
	if el == "fuego":
		if not f.has_meta("llamas"):
			var ll := []
			for i in 6:
				var mt := StandardMaterial3D.new()
				mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
				mt.billboard_keep_scale = true
				mt.albedo_texture = _flame_tex()
				mt.albedo_color = Color(1, 1, 1, 0.85)
				var q := MeshInstance3D.new()
				var qm := QuadMesh.new()
				qm.size = Vector2(1, 1)
				q.mesh = qm
				q.material_override = mt
				q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				C.add_child(q)
				ll.append(q)
			f.set_meta("llamas", ll)
		var ll: Array = f.get_meta("llamas")
		for i in ll.size():
			var m = ll[i]
			var p: Vector3 = H.call(0.3 + 0.7 * i / 5.0)
			var fk := (1 + 0.25 * sin(t * 17 + i * 2.3) + 0.15 * sin(t * 31 + i)) * k
			m.visible = true
			m.global_position = Vector3(p.x + 0.03 * sin(t * 9 + i), p.y + 0.2 * fk, p.z)
			m.scale = Vector3(0.4 * fk, 0.78 * fk, 1)
		if randf() < dt * 60 * k:
			nube(R.call(), [0xffd060, 0xff8a18], 1, {"r": 0.03, "sp": 0.8, "up": 2.2, "T": 0.45, "s": 0.2, "s1": 0.04, "g": 3})
	elif el == "rayo":
		if randf() < dt * 20 * k:
			chispazo(R.call(), R.call(), COLS["rayo"])
		if randf() < dt * 7 * k:
			var p: Vector3 = R.call()
			chispazo(p, p + Vector3(randf() - 0.5, randf() * 1.4 - 0.5, randf() - 0.5).normalized() * (0.4 + randf() * 0.5), COLS["rayo"])
	elif el == "luz":
		if not f.has_meta("halos"):
			var hs := []
			for i in 3:
				var m := MeshInstance3D.new()
				var qm := QuadMesh.new()
				qm.size = Vector2(1, 1)
				m.mesh = qm
				var mt := StandardMaterial3D.new()
				mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
				mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
				mt.billboard_keep_scale = true
				mt.albedo_texture = TXS
				mt.albedo_color = cc(0xfff0c0)
				m.material_override = mt
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				C.add_child(m)
				hs.append(m)
			f.set_meta("halos", hs)
		var hs: Array = f.get_meta("halos")
		for i in hs.size():
			var m = hs[i]
			m.visible = true
			m.global_position = H.call(0.3 + 0.7 * (i + 0.5) / 3.0)
			m.scale = Vector3.ONE * ((0.55 + 0.08 * sin(t * 5.5 + i)) * k)
			(m.material_override as StandardMaterial3D).albedo_color.a = 0.75 * k
		if randf() < dt * 10 * k:
			nube(R.call(), 0xfff4c8, 1, {"r": 0.02, "sp": 0.3, "up": 2, "T": 0.6, "s": 0.06})
	elif el == "oscuridad":
		if randf() < dt * 18 * k:
			humoN(R.call(), 0x1c0630, 1, {"r": 0.02, "s": 0.18, "s1": 0.5, "T": 1, "sp": 0.3, "up": 2, "op": 0.7})
		if randf() < dt * 6 * k:
			nube(R.call(), 0x7a28d0, 1, {"r": 0.02, "sp": 0.4, "up": 1.5, "T": 0.6, "s": 0.1})
	elif el == "tierra":
		if randf() < dt * 5 * k:
			nube(R.call(), 0x4a3a2c, 1, {"r": 0.02, "normal": true, "op": 1, "sp": 1.2, "up": 1, "T": 0.7, "s": 0.05, "g": -9})
		if randf() < dt * 6 * k:
			nube(R.call(), 0x8a7458, 1, {"r": 0.03, "normal": true, "op": 0.6, "sp": 0.3, "T": 0.7, "s": 0.2, "s1": 0.35, "g": -2})
	elif el == "aire":
		if randf() < dt * 9 * k:
			var ax := (b - a).normalized()
			var n1 := JY.cross(ax)
			if n1.length_squared() < 0.01:
				n1 = Vector3(1, 0, 0)
			n1 = n1.normalized()
			var n2 := ax.cross(n1)
			var u0 := 0.3 + randf() * 0.5
			var ph := randf() * 6.28
			var pts := []
			for i in 15:
				var tt := i / 14.0
				var an := ph + tt * 7
				var r := 0.07 + 0.05 * sin(tt * 3.14)
				pts.append((H.call(u0 + tt * 0.45) as Vector3) + n1 * (cos(an) * r) + n2 * (sin(an) * r))
			hebra(pts, {"w": 0.006, "T": 0.3, "len": 0.6, "op": 0.7})


# ------------------------------------------------------------ estela de la espada
func estela(f) -> void:
	var a = f.atk
	var activo: bool = a != null and not a["aereo"] and a["t"] > a["h0"] - 0.2 and a["t"] < a["ultimo"] + 0.1
	var T = f.get_meta("trail") if f.has_meta("trail") else null
	if T == null:
		var im := ImmediateMesh.new()
		var mi := MeshInstance3D.new()
		mi.mesh = im
		var mt := StandardMaterial3D.new()
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.vertex_color_use_as_albedo = true
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		mt.albedo_color = Color(1, 1, 1, 0.85)
		mi.material_override = mt
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.extra_cull_margin = 100
		C.add_child(mi)
		T = {"m": mi, "im": im, "pts": []}
		f.set_meta("trail", T)
	var pts: Array = T["pts"]
	if activo:
		var pl := puntaLocal(f)
		var hold: Node3D = f.m.hold
		var pa: Vector3 = hold.global_transform * pl
		var pb: Vector3 = hold.global_transform * (pl * 0.25)
		var dv := pa - pb
		# si la espada salto de golpe (cambio de pose, forcejeo), la estela empieza de nuevo
		if pts.size() > 0 and ((pts[0][0] as Vector3).distance_to(pb + dv * 1.3) > 1.1):
			pts.clear()
		pts.push_front([pb + dv * 1.3, pb + dv * 0.05])
		if pts.size() > NT:
			pts.resize(NT)
	elif pts.size() > 0:
		pts.pop_back()
	var im: ImmediateMesh = T["im"]
	im.clear_surfaces()
	if pts.size() < 2:
		return
	var c: Color = cc(COLS[f.el]) if f.charge > 0.0 else Color(1, 1, 1).lerp(cc(COLS[f.el]), 0.55)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := pts.size()
	for i in n - 1:
		var k0 := maxf(0.0, 1.0 - float(i) / maxf(1, n - 1))
		var k1 := maxf(0.0, 1.0 - float(i + 1) / maxf(1, n - 1))
		var p0: Array = pts[i]
		var p1: Array = pts[i + 1]
		var c0 := Color(c.r * k0, c.g * k0, c.b * k0)
		var c0b := Color(c.r * k0 * 0.3, c.g * k0 * 0.3, c.b * k0 * 0.3)
		var c1 := Color(c.r * k1, c.g * k1, c.b * k1)
		var c1b := Color(c.r * k1 * 0.3, c.g * k1 * 0.3, c.b * k1 * 0.3)
		im.surface_set_color(c0); im.surface_add_vertex(p0[0])
		im.surface_set_color(c0b); im.surface_add_vertex(p0[1])
		im.surface_set_color(c1); im.surface_add_vertex(p1[0])
		im.surface_set_color(c0b); im.surface_add_vertex(p0[1])
		im.surface_set_color(c1b); im.surface_add_vertex(p1[1])
		im.surface_set_color(c1); im.surface_add_vertex(p1[0])
	im.surface_end()
