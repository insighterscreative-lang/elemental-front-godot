class_name C2HTierra
extends C2HFuego
## Tierra: habilidades del prototipo pasadas tal cual (lógica y efectos)

const TIE_C := Color("d8c0a8")


func hundir(x, t: float) -> void:
	# el suelo se abre en un hoyo y el rival se hunde hasta las rodillas; al final sale
	var c: Vector3 = sety(x.position, 0)
	grietas_suelo(c, 2.4, t + 0.6, 9)
	trozos(c, 7, 3.0, 0.1, 1.0)
	humoN(x.position, 0x8a7a64, 7, {"s": 0.9})
	C.shake(0.15)
	var g := Node3D.new()
	C.add_child(g)
	g.global_position = Vector3(c.x, 0.02, c.z)
	# hoyo oscuro de borde irregular
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 18
	var radios := []
	for i in n:
		radios.append(0.85 + randf() * 0.25)
	for i in n:
		var a0 := TAU * i / n
		var a1 := TAU * (i + 1) / n
		var r0: float = radios[i]
		var r1: float = radios[(i + 1) % n]
		for q in [Vector3.ZERO, Vector3(cos(a1) * r1, 0, sin(a1) * r1), Vector3(cos(a0) * r0, 0, sin(a0) * r0)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(q)
	var hoyo := MeshInstance3D.new()
	hoyo.mesh = st.commit()
	var mt := StandardMaterial3D.new()
	mt.albedo_color = Color(0.06, 0.045, 0.035)
	mt.roughness = 1.0
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	hoyo.material_override = mt
	hoyo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	g.add_child(hoyo)
	# placas del suelo partidas, inclinadas hacia el hoyo
	var mat := mat_piedra()
	for i in 11:
		var a := TAU * i / 11.0 + randf() * 0.2
		var rr: float = radios[int(float(i) / 11.0 * n) % n] + 0.12
		var m := piedra_m(g_bloque(0.42 + randf() * 0.2, 0.12, 0.32 + randf() * 0.12, 0.2, 2), false, false, mat)
		g.add_child(m)
		m.position = Vector3(cos(a) * rr, 0.0, sin(a) * rr)
		m.rotation = Vector3(0, -a + PI / 2, 0)
		m.rotate_object_local(Vector3.RIGHT, 0.35 + randf() * 0.2)
	g.scale = Vector3.ONE * 0.2
	fx_t(t, func(u, _dt):
		var tt: float = u * t
		if is_instance_valid(g):
			g.scale = Vector3.ONE * minf(1.0, 0.2 + tt * 6.0)
		if C.alive(x) and is_instance_valid(x.m):
			var k: float = minf(1.0, tt / 0.25) if tt < t - 0.3 else maxf(0.0, (t - tt) / 0.3)
			x.m.position.y = -0.62 * k,
		func():
			if is_instance_valid(x) and is_instance_valid(x.m):
				x.m.position.y = 0.0
			trozos(c, 6, 3.5, 0.1, 1.0)
			humoN(c, 0x8a7a64, 4)
			quitar(g))


# PICOS
func _tierra_g_0_0(f):
	var a: Vector3 = f.position
	var x0 = tgt(f, 10.0)
	var fw: Vector3 = f.fwd()
	if x0 != null:
		fw = sety(x0.position - a, 0).normalized()
		face(f, x0.position)
	var hit := {}
	for i in 5:
		later(i * 0.05 + 0.001, func():
			var q := sety(a + fw * (1.8 + i * 1.6), 0)
			pico(q, 1 + i * 0.06, GC["tierra"])
			C.shake(0.06)
			for x in foes(f):
				if not hit.has(x) and C.hd(x.position, q) < 1.5:
					hit[x] = true
					herir(f, x, 36.0, {"lift": 5.5}))


# MURO DE ROCA
func _tierra_g_0_1(f):
	var fw: Vector3 = f.fwd()
	var p := sety(f.position + fw * 2.6, 0)
	var n := Vector3(-fw.z, 0, fw.x)
	C.shake(0.12)
	humoN(p, 0x8a7a64, 8, {"r": 2.2, "s": 1.0})
	for i in range(-2, 3):
		grietas_suelo(p + n * (i * 0.95), 1.3, 2.4, 4)
	trozos(p, 12, 5.5, 0.16)
	var g := Node3D.new()
	C.add_child(g)
	g.global_position = Vector3(p.x, 0, p.z)
	g.rotation.y = atan2(fw.x, fw.z)
	# muro de piedras apiladas: tres hileras trabadas, la de arriba mas chica y dentada, y escombros al pie
	var mat := mat_piedra()
	var y0 := 0.0
	for fila in 3:
		var arriba := fila == 2
		var hf := (0.62 + randf() * 0.12) if arriba else (0.8 + randf() * 0.12)
		var x := -2.45 - (randf() * 0.35 if fila % 2 == 1 else 0.0)
		while x < 2.4:
			var w := 0.55 + randf() * 0.5
			if x + w > 2.45:
				w = 2.45 - x
			if w < 0.3:
				break
			var h := hf * (0.9 + randf() * 0.2)
			var d := (0.62 + randf() * 0.1) if arriba else (0.82 + randf() * 0.16)
			var m := piedra_m(g_bloque(w * 1.08, h * 1.06, d, 0.2 if arriba else 0.13, 2), false, false, mat)
			g.add_child(m)
			m.position = Vector3(x + w * 0.5, y0 + h * 0.5, (randf() - 0.5) * 0.12)
			m.rotation = Vector3((randf() - 0.5) * 0.1, (randf() - 0.5) * 0.14, (randf() - 0.5) * 0.12)
			x += w * (0.94 + randf() * 0.04)
		y0 += hf * 0.93
	for i in 8:
		var lado := 1.0 if i % 2 == 0 else -1.0
		var m := piedra_m(g_roca_irreg(0.22 + randf() * 0.18), false, false, mat)
		g.add_child(m)
		m.position = Vector3(-2.3 + randf() * 4.6, 0.02, lado * (0.5 + randf() * 0.15))
		m.rotation = Vector3(randf(), randf() * TAU, randf())
	var obs: Array = []
	for i in range(-2, 3):
		var q := p + n * (i * 0.95)
		var ob := {"p": q, "r": 0.62}
		C.obst.append(ob)
		obs.append(ob)
	for x in foes(f):
		for o in obs:
			if C.hd(x.position, o["p"]) < 1.7:
				herir(f, x, 24.0, {"stun": 0.5})
				C.empujar(x, fw * 10.0)
				C.tag(x, "EMPUJADO", TIE_C)
				break
	var MU := {"a": p - n * 2.5, "b": p + n * 2.5, "c": p, "vivo": true, "hp": 170.0}
	muros.append(MU)
	var romper := func():
		MU["vivo"] = false
		muros.erase(MU)
		if is_instance_valid(g):
			g.queue_free()
		for o in obs:
			C.obst.erase(o)
			trozos(sety(o["p"], 0.8), 6, 5.0, 0.24, 1.8)
		humoN(p, 0x8a7a64, 8, {"r": 2.2})
		C.shake(0.15)
	area({"dur": 7.0, "upd": func(t, dt):
		if not MU["vivo"]:
			return
		if is_instance_valid(g):
			g.position.y = -2.7 * (1.0 - minf(1.0, t / 0.25))
		for x in foes(f):
			if x.atk != null:
				for o in obs:
					if C.hd(x.position, o["p"]) < 2.0:
						MU["hp"] -= 60.0 * dt
						break
		if MU["hp"] <= 0.0:
			romper.call(),
		"end": func():
			if MU["vivo"]:
				romper.call()})


func _muro_golpe(M: Dictionary) -> void:
	M["hp"] = float(M.get("hp", 0.0)) - 25.0
	trozos(sety(M.get("c", M["a"]), 1.4), 4, 3.5, 0.1, 1.0)


# PISOTÓN
func _tierra_g_0_2(f):
	var p: Vector3 = sety(f.position, 0)
	C.shake(0.2)
	for k in 6:
		var a := k / 6.0 * 6.28
		pico(Vector3(p.x + sin(a) * 2.4, 0, p.z + cos(a) * 2.4), 0.55, GC["tierra"])
	grietas_suelo(p, 3.0, 2.2, 8)
	trozos(p, 10, 6.0, 0.14)
	humoN(p, 0x8a7a64, 8, {"r": 2.5})
	for x in foes(f):
		if C.hd(x.position, p) < 4.4:
			herir(f, x, 22.0, {"stun": 0.8})
			sx_set(x, "noBlk", 1.2)
			C.tag(x, "SIN EQUILIBRIO", TIE_C)


# ROCA
func _tierra_g_0_3(f):
	if f.rk != null and is_instance_valid(f.rk):
		return false
	emit(sety(f.position, 0.3), GC["tierra"], 16, 3, 0.5, 0.3)
	f.rk = rocaM(0.55)
	f.rk.global_position = ctr(f) + f.fwd() * 0.75
	sx_set(f, "rock", 3.0)


# CORAZA
func _tierra_g_1_0(f):
	sx_set(f, "coraza", 6.0)
	trozos(sety(f.position, 0.1), 8, 3.0, 0.1, 0.9)
	humoN(f.position, 0x8a7a64, 4, {"s": 0.8})
	# pecho, espalda y hombros cubiertos de roca mientras dura
	var piezas := armadura_piedra(f, false)
	fx_t(6.0, func(u, _dt):
		if not sx_on(f, "coraza") and u > 0.1:
			quitar_armadura(piezas)
			piezas.clear(),
		func(): quitar_armadura(piezas))


# HUNDIR
func _tierra_g_1_1(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var p: Vector3 = sety(x.position, 0)
	raiz(x, 2.2)
	herir(f, x, 24.0)
	hundir(x, 2.2)
	for o in alrededor(f, x, p, 2.4):
		raiz(o, 1.2)
		herir(f, o, 14.0)
	C.tag(x, "HUNDIDO", TIE_C)
	later(1.8, func():
		if C.alive(x):
			lento(x, 1.5, 0.6))


# FIRMEZA
func _tierra_g_1_2(f):
	sx_set(f, "firm", 5.0)
	# los pies quedan anclados: rocas que suben y abrazan los tobillos
	brote(sety(f.position, 0), 0.8, 4)
	var g := Node3D.new()
	f.add_child(g)
	for i in 6:
		var a := TAU * i / 6.0 + randf() * 0.4
		var m := piedra_m(g_roca_irreg(0.13 + randf() * 0.07), false)
		g.add_child(m)
		m.position = Vector3(sin(a) * 0.3, 0.05, cos(a) * 0.26)
	fx_t(5.0, func(u, _dt):
		if is_instance_valid(g):
			g.position.y = -0.3 * (1.0 - minf(1.0, u * 5.0 / 0.2))
			if not sx_on(f, "firm") and u > 0.1:
				g.queue_free(),
		func():
			if is_instance_valid(g):
				trozos(f.position, 5, 2.5, 0.09, 0.8)
				g.queue_free())


# ARMA DE PIEDRA
func _tierra_g_1_3(f):
	sx_set(f, "stoneW", 6.0)
	trozos(manoP(f), 6, 3.0, 0.08, 0.8)
	# la hoja se cubre de roca: astillas a lo largo de la espada
	var g := Node3D.new()
	f.m.hold.add_child(g)
	var pt := puntaLocal(f)
	var ms := []
	for i in 6:
		var u0 := 0.22 + i * 0.13
		var m := piedra_m(g_roca_irreg(0.075 + randf() * 0.04), false)
		g.add_child(m)
		m.position = pt * u0 + Vector3((randf() - 0.5) * 0.03, (randf() - 0.5) * 0.03, (randf() - 0.5) * 0.03)
		m.scale = Vector3.ONE * 0.01
		ms.append(m)
	fx_t(6.0, func(u, _dt):
		if not is_instance_valid(g):
			return
		for i in ms.size():
			var k: float = clampf(u * 6.0 / 0.25 - i * 0.12, 0.0, 1.0)
			(ms[i] as Node3D).scale = Vector3.ONE * maxf(0.01, k)
		if not sx_on(f, "stoneW") and u > 0.1:
			g.queue_free(),
		func():
			if is_instance_valid(g):
				trozos(tip(f), 5, 2.5, 0.07, 0.8)
				g.queue_free())


# ROCA LANZADA (v:E)
func _tierra_v_E(f):
	var r := piedra(0.6)
	var o = objetivo(f, 16.0, 0.4)
	var ini: Vector3 = sety(f.position + f.fwd() * 1.2, 1.6)
	var dir: Vector3 = (sety(o.position, o.position.y + 1) - ini).normalized() if o != null else f.fwd()
	r.global_position = ini
	humoN(f.position + f.fwd() * 1.2, 0x8a7a64, 6, {"s": 0.7})
	proyectil(f, {"pos": ini, "dir": dir, "vel": 17.0, "alc": 18.0, "r": 0.7,
		"upd": func(p):
			if is_instance_valid(r):
				r.global_position = p["pos"]
				r.rotation.x += 0.25
				r.rotation.z += 0.15
			if randf() < 0.5:
				humoN(p["pos"], 0x8a7a64, 1, {"s": 0.4, "T": 0.6}),
		"fin": func(p):
			quitar(r)
			trozos(sety(p["pos"], maxf(0.3, p["pos"].y)), 12, 6.5, 0.17, 1.6)
			grietas_suelo(sety(p["pos"], 0), 1.4, 2.0, 6)
			humoN(p["pos"], 0x8a7a64, 10, {"sp": 3})
			C.shake(0.3),
		"golpe": func(x): danio(f, x, 16.0, {"emp": 12.0, "fuerte": true})})
