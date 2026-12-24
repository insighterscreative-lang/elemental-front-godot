class_name C2HLuz
extends C2HTierra
## Luz: habilidades del prototipo pasadas tal cual (lógica y efectos)


func _gl() -> Color:
	return cc(GC["luz"])


## clon de luz: mismo cuerpo con material aditivo
func clonLuz(f) -> C2Modelo:
	var c := C2Modelo.new()
	C.add_child(c)
	c.setup(f.el)
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mt.albedo_color = Color(cc(0xffe6a0), 0.55)
	for mi in c.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = mt
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var l := OmniLight3D.new()
	l.light_color = cc(COLS["luz"])
	l.light_energy = 1.5 / 3.0
	l.omni_range = 3
	c.hold.add_child(l)
	c.global_position = f.position
	c.rotation.y = f.yaw
	return c


func blancura() -> void:
	if C.hud:
		C.hud.blancura(1.2)


# LANZA SOLAR
func _luz_g_0_0(f):
	var from := manoP(f)
	var x0 = tgt(f, 24.0)
	haz(f, from, apuntar(f, from, x0), 24.0, 1.1, 40.0, GC["luz"])


# DESTELLO CEGADOR
func _luz_g_0_1(f):
	var tp := tip(f)
	var fw: Vector3 = f.fwd()
	destello(tp, 0xfff4c0, 5, 0.45)
	luz(tp, 0xffffff, 140, 0.5)
	for i in 14:
		var d := fw.rotated(JY, (randf() - 0.5) * 1.3)
		d.y = (randf() - 0.3) * 0.5
		hebra(curvaRafaga(tp, d.normalized(), 3 + randf() * 4, {"bend": 0.1, "lift": 0.1}), {"col": 0xfff0b0, "w": 0.014, "T": 0.3, "len": 0.7, "op": 0.75})
	if C.P in C.rivales(f) and C.P.position.distance_to(f.position) < 9:
		blancura()
	cono(f, 8.0, 0.3, func(x, _v, _d):
		cegar(x, 2.5)
		herir(f, x, 8.0)
		C.tag(x, "CEGADO", _gl()))


# REFLEJOS
func _luz_g_0_2(f):
	var x = tgt(f, 12.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	C.tag(x, "REFLEJOS", _gl())
	var cls: Array = []
	for i in 2:
		var c := clonLuz(f)
		var a: float = f.yaw + (1.7 if i == 1 else -1.7)
		c.global_position = f.position + Vector3(sin(a) * 1.4, 0, cos(a) * 1.4)
		c.play("Aire_M_Guardia")
		destello(c.global_position + Vector3(0, 1.1, 0), 0xfff4c0, 2, 0.3)
		cls.append(c)
	var gs := [0.3, 0.65, 1.0, 1.35, 1.7, 2.05]
	var st := {"gi": 0}
	var golpes := ["Aire_K_slash", "Aire_K_slash_5", "Aire_K_attack_4", "Aire_K_slash_3"]
	fx_t(2.5, func(u, dt):
		var t: float = u * 2.5
		for c in cls:
			if is_instance_valid(c):
				c.avanzar(dt)
		var gi: int = st["gi"]
		if gi < gs.size() and t >= gs[gi]:
			var c = cls[gi % 2]
			if C.alive(x) and is_instance_valid(c):
				var a := atan2(c.global_position.x - x.position.x, c.global_position.z - x.position.z) + (1.0 if gi % 2 == 1 else -1.0) * (1.1 + randf() * 0.8)
				var np: Vector3 = sety(x.position + Vector3(sin(a) * 1.3, 0, cos(a) * 1.3), 0)
				hebra([sety(c.global_position, 1), sety(c.global_position.lerp(np, 0.5), 1.15), sety(np, 1)], {"col": 0xfff0b0, "w": 0.03, "T": 0.3, "len": 0.8, "op": 0.7})
				c.global_position = np
				c.rotation.y = atan2(x.position.x - np.x, x.position.z - np.z)
				c.play(golpes[gi % 4], 0.03, 1.7, true)
				herir(f, x, 7.0)
				cegar(x, 0.4)
				destello(ctr(x), 0xfff4c0, 1.4, 0.2)
			st["gi"] = gi + 1,
		func():
			for c in cls:
				if is_instance_valid(c):
					destello(c.global_position + Vector3(0, 1.1, 0), 0xffffff, 2.4, 0.3)
					c.queue_free())


# QUEMADURA SOLAR
func _luz_g_0_3(f):
	var x = tgt(f, 16.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var st := {"p": sety(x.position, 0)}
	var disc := disco(0.6, GC["luz"], 0.3)
	disc.global_position = sety(st["p"], 0.06)
	luz(sety(st["p"], 3), 0xffe9a0, 60, 3)
	area({"dur": 3.0, "tick": 0.3, "obj": disc, "upd": func(t, _dt):
		if C.alive(x):
			st["p"] = (st["p"] as Vector3).lerp(sety(x.position, 0), 0.2)
		var p: Vector3 = st["p"]
		if is_instance_valid(disc):
			disc.global_position = sety(p, 0.06)
			var rr := 0.8 + minf(1.0, t) * 1.4
			disc.scale = Vector3(rr, rr, 1)
			if randf() < 0.5:
				var a := randf() * 6.28
				var q := p + Vector3(sin(a) * rr * 0.7, 0.05, cos(a) * rr * 0.7)
				hebra([q, q + Vector3((randf() - 0.5) * 0.3, 0.8, 0), q + Vector3(0, 1.8, (randf() - 0.5) * 0.3)], {"col": 0xffd070, "w": 0.012, "T": 0.5, "len": 0.5, "op": 0.55}),
		"on_tick": func():
			for y in foes(f):
				if C.hd(y.position, st["p"]) < 2.4:
					herir(f, y, 8.0, {"dot": true})
					quemar(y, 1.0, 4.0)})


# BENDICIÓN
func _luz_g_1_0(f):
	curar(f, C.VIDA0 * 0.14)
	emit(ctr(f), 0x7dff9e, 24, 3, 0.5, 0.25)
	pilar(f.position, 0x7dff9e, 4, 0.8, 0.8)


# ESCUDO DE LUZ
func _luz_g_1_1(f):
	f.inv = maxf(f.inv, 1.6)
	sx_set(f, "glow", 1.6)
	flash(ctr(f), 0xffffff, 6)
	esfera(ctr(f), GC["luz"], 1, 1.4, 1.6, 0.3)


# ESPEJISMO
func _luz_g_1_2(f):
	sx_set(f, "mirage", 3.0)
	emit(ctr(f), GC["luz"], 24, 3, 0.5, 0.25)


# CALOR SOLAR
func _luz_g_1_3(f):
	sx_set(f, "noAtk", 3.0)
	lento(f, 3.0, 0.6)
	var st := {"foc": tgt(f, 18.0)}
	var cn := malla(g_cyl(0.0, 1.1, 3.6, 28, 1, true), 0xffd88a, {"op": 0})
	var pl := luz(f.position, 0xffd070, 50, 3.1)
	area({"dur": 3.0, "tick": 0.2, "upd": func(_t, _dt):
		if not C.alive(f) or not is_instance_valid(cn):
			return
		st["foc"] = tgt(f, 18.0)
		var foc = st["foc"]
		if foc != null:
			if not f.jug:
				face(f, foc.position)
			var top: Vector3 = sety(foc.position, foc.position.y + 4)
			cn.global_position = sety(foc.position, foc.position.y + 1.8)
			op(cn, 0.16)
			if is_instance_valid(pl):
				pl.global_position = top
			spr(top, 0xffe7a0, 1.1, {"T": 0.2, "s1": 1.3, "op": 0.7})
			if randf() < 0.6:
				var a := randf() * 6.28
				var q: Vector3 = foc.position + Vector3(sin(a) * 0.5, 0.2, cos(a) * 0.5)
				hebra([q, q + Vector3(0.15, 0.9, 0), q + Vector3(-0.1, 2, 0.1)], {"col": 0xffb060, "w": 0.012, "T": 0.45, "len": 0.5, "op": 0.5})
		else:
			op(cn, 0),
		"on_tick": func():
			var foc = st["foc"]
			if foc != null and C.alive(foc):
				herir(f, foc, 7.0, {"dot": true})
				quemar(foc, 1.0, 3.0)
				for o in alrededor(f, foc, foc.position, 1.4):
					herir(f, o, 5.0, {"dot": true}),
		"end": func(): quitar(cn)})


# CÍRCULO SAGRADO (v:F)
func _luz_v_F(f):
	var p: Vector3 = sety(f.position, 0)
	var ms := []
	for e in [[4.2, 4.4, 64], [2.6, 2.7, 64], [0.5, 0.6, 6]]:
		var m := malla(g_ring(e[0], e[1], e[2]), 0xffe04a)
		m.rotation.x = -PI / 2
		m.global_position = sety(p, 0.06)
		ms.append(m)
	for i in 6:
		var a := i / 6.0 * PI * 2
		pilar(p + Vector3(cos(a) * 4.3, 0, sin(a) * 4.3), 0xffe04a, 9, 0.12, 3.5)
	var toc := {}
	fx_t(3.5, func(u, dt):
		for i in ms.size():
			var m = ms[i]
			if is_instance_valid(m):
				m.rotation.z += dt * (i - 1) * 0.8
				op(m, 0.9 * minf(1.0, minf(u * 8, (1 - u) * 6)))
		if f.position.distance_to(p) < 4.4:
			f.hp = minf(f.hp_max, f.hp + dt * 12 * 0.45)
		nube(p + Vector3((randf() - 0.5) * 8, 0, (randf() - 0.5) * 8), 0xffe04a, 1, {"sp": 0.5, "up": 4, "T": 1, "s": 0.15})
		for o in enemigos_cerca(f, p, 4.3):
			var t: float = toc.get(o, 0.0) + dt
			toc[o] = t
			if t > 0.5:
				toc[o] = 0.0
				danio(f, o, 3.0, {"ignora": true})
				o.vel *= 0.5,
		func():
			for m in ms:
				quitar(m))
