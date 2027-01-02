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


# ---------- LUZ COMO MATERIA: armas, cadenas, escudos y clones de luz solida ----------

## pieza de luz que vuela hacia un rival siguiendolo; al llegar llama a 'al_pegar'
func _luzHacia(m: Node3D, a: Vector3, x, T: float, al_pegar: Callable) -> void:
	m.global_position = a
	fx_t(T, func(u, _dt):
		if not is_instance_valid(m):
			return
		var b: Vector3 = ctr(x) if C.alive(x) else m.global_position
		var q := a.lerp(b, u)
		if q.distance_to(m.global_position) > 0.001:
			m.look_at(q + (q - m.global_position), Vector3.UP, true)
		m.global_position = q
		spr(q, 0xffd070, 0.2, {"T": 0.2, "s1": 0.0, "op": 0.7}),
		al_pegar)


# DAGAS DE LUZ (Q): la espada se carga y lanza tres dagas en abanico
func _luz_g_0_3(f):
	var x = tgt(f, 18.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var base: Vector3 = tip(f)
	Sfx.play("shoot", -3.0)
	for i in 3:
		var d := luzSolida(gRombo(0.6, 0.085, 0.03))
		d.global_position = base + Vector3(0, 0.06 * i, 0)
		formarLuz(d, 0.08)
		var sd: Vector3 = Vector3(-f.fwd().z, 0, f.fwd().x)
		var ori: Vector3 = base + sd * (i - 1) * 0.18
		later(0.06 + 0.05 * i, _daga_sale.bind(f, x, d, ori, i))


func _daga_sale(f, x, d: Node3D, ori: Vector3, i: int) -> void:
	var T := clampf(ori.distance_to(ctr(x)) / 26.0, 0.08, 0.6)
	_luzHacia(d, ori, x, T, _daga_pega.bind(f, x, d, i))


func _daga_pega(f, x, d: Node3D, _i: int) -> void:
	if C.alive(x) and x.position.distance_to(d.global_position) < 2.2:
		herir(f, x, 12.0)
		Sfx.play("hit_dagas", -4.0)
	later(0.35, astillarLuz.bind(d, 5, 0.06))


# JABALINA (Q): forma una lanza de luz en la mano y la arroja; atraviesa y deja al rival clavado
func _luz_g_1_3(f):
	var x = tgt(f, 22.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var lz := Node3D.new()
	C.add_child(lz)
	var pu := luzSolida(gRombo(0.45, 0.09, 0.03, 0.3))
	pu.reparent(lz, false)
	pu.position = Vector3(0, 0, 1.0)
	var asta := luzSolida(gRombo(1.1, 0.025, 0.025, 0.85))
	asta.reparent(lz, false)
	brilloLuz(lz, 1.5)
	var a: Vector3 = manoP(f) + Vector3(0, 0.15, 0)
	lz.global_position = a
	lz.look_at(ctr(x), Vector3.UP, true)
	formarLuz(lz, 0.12)
	Sfx.play("light", -2.0)
	var T := clampf(a.distance_to(ctr(x)) / 30.0, 0.08, 0.7)
	later(0.12, func(): _luzHacia(lz, a, x, T, _jabalina_pega.bind(f, x, lz)))


func _jabalina_pega(f, x, lz: Node3D) -> void:
	if not is_instance_valid(lz):
		return
	if C.alive(x) and x.position.distance_to(lz.global_position) < 2.5:
		var d: Vector3 = C.flat(x.position - f.position).normalized()
		herir(f, x, 38.0, {"knock": d * 3.0})
		sx_set(x, "root", 0.9)
		C.tag(x, "CLAVADO", LUZ_C)
		Sfx.play("hit_lanza", -2.0)
		# atraviesa y se clava en el piso detras del rival
		var b := lz.global_position
		var c := b + d * 1.1 + Vector3(0, -0.95, 0)
		fx_t(0.2, func(u, _dt):
			if is_instance_valid(lz):
				lz.global_position = b.lerp(c, u))
		later(1.4, astillarLuz.bind(lz, 12, 0.1))
	else:
		astillarLuz(lz, 10, 0.1)


# CEGAR (E): un reflejo de sol sale de la hoja de la espada hacia los ojos de los rivales del frente
func _luz_g_0_1(f):
	var hp: Vector3 = tip(f).lerp(manoP(f), 0.45)
	destello(hp, 0xfff2c8, 1.2, 0.45)
	luz(hp, 0xffffff, 90, 0.4)
	Sfx.play("light")
	if C.P in C.rivales(f) and C.P.position.distance_to(f.position) < 9 and C.P.fwd().dot(C.flat(f.position - C.P.position).normalized()) > 0.2:
		blancura()
	cono(f, 9.0, 0.35, func(x, _v, _d):
		var ojos: Vector3 = wp(x, "Head") + Vector3(0, 0.05, 0)
		var hz := luzSolida(gRombo(hp.distance_to(ojos), 0.05, 0.05, 0.0), 0.5)
		hz.global_position = hp
		hz.look_at(ojos, Vector3.UP, true)
		fx_t(0.35, func(u, _dt):
			op(hz, 0.6 * (1.0 - u)), func(): quitar(hz))
		destello(ojos, 0xffffff, 1.2, 0.5)
		cegar(x, 2.5)
		herir(f, x, 8.0)
		C.tag(x, "CEGADO", _gl()))


# CADENAS DE LUZ (E): una cadena atrapa al rival y lo jala hacia ti
func _luz_g_0_2(f):
	var x = tgt(f, 11.0)
	if x == null:
		return whiff(f)
	face(f, x.position)
	var esl: Array = []
	for i in 20:
		var tm := TorusMesh.new()
		tm.inner_radius = 0.035
		tm.outer_radius = 0.065
		tm.rings = 8
		tm.ring_segments = 6
		var s := luzSolida(tm)
		s.visible = false
		esl.append(s)
	Sfx.play("chime", -3.0)
	var st := {"t": 0.0, "pega": false}
	fx_t(1.2, func(_u, dt):
		st["t"] += dt
		var a: Vector3 = manoP(f)
		var b: Vector3 = ctr(x) if C.alive(x) else a
		var kk := clampf(st["t"] / 0.18, 0.0, 1.0)
		for i in esl.size():
			var s: MeshInstance3D = esl[i]
			if not is_instance_valid(s):
				continue
			var fr := float(i) / (esl.size() - 1)
			s.visible = fr <= kk
			var q := a.lerp(b, fr * kk)
			s.global_position = q
			var dd := b - a
			if dd.length() > 0.01:
				s.look_at(q + dd, Vector3.UP if absf(dd.normalized().y) < 0.95 else Vector3.RIGHT)
			if i % 2 == 1:
				s.rotate_object_local(Vector3(0, 0, 1), PI * 0.5)
			s.rotate_object_local(Vector3(1, 0, 0), PI * 0.5)
		if kk >= 1.0 and not st["pega"]:
			st["pega"] = true
			_cadena_jala(f, x), func():
		for s in esl:
			if is_instance_valid(s) and randf() < 0.35:
				astillarLuz(s, 2, 0.05)
			else:
				quitar(s))


func _cadena_jala(f, x) -> void:
	if not C.alive(x) or esquivo(x, false):
		return
	herir(f, x, 10.0, {"stun": 0.6})
	C.tag(x, "ATRAPADO", LUZ_C)
	var e0: Vector3 = x.position
	var dst: Vector3 = f.position + C.flat(x.position - f.position).normalized() * 1.4
	fx_t(0.35, func(u, _dt):
		if C.alive(x):
			var q := e0.lerp(dst, u * u)
			x.position = Vector3(q.x, x.position.y, q.z))


# SANAR (F): placas de luz se arman sobre el cuerpo como una armadura y lo curan mientras duran
func _luz_g_1_0(f):
	var huesos := ["Spine2", "Spine", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "Hips", "Neck"]
	Sfx.play("magic", -3.0)
	for i in huesos.size():
		later(0.05 * i, _placa_sanar.bind(f, huesos[i], 2.6 - 0.05 * i))
	# cura por tramos mientras dura la armadura
	for k in 5:
		later(0.5 * (k + 1), func():
			if C.alive(f):
				curar(f, C.VIDA0 * 0.032))


func _placa_sanar(f, hn: String, dur: float) -> void:
	var pl := luzSolida(gHex(0.14, 0.025), 0.95)
	var desde: Vector3 = ctr(f) + Vector3(randf() - 0.5, randf() - 0.2, randf() - 0.5).normalized() * 1.1
	var st := {"t": 0.0}
	fx_t(dur, func(_u, dt):
		if not is_instance_valid(pl) or not C.alive(f):
			return
		st["t"] += dt
		var bp: Vector3 = wp(f, hn)
		var fuera: Vector3 = bp - Vector3(f.position.x, bp.y, f.position.z)
		if fuera.length() < 0.05:
			fuera = f.fwd()
		fuera = fuera.normalized()
		var k := clampf(st["t"] / 0.25, 0.0, 1.0)
		pl.global_position = desde.lerp(bp + fuera * 0.11, k * k)
		pl.look_at(pl.global_position + fuera, Vector3.UP if absf(fuera.y) < 0.9 else Vector3.RIGHT)
		pl.rotate_object_local(Vector3(1, 0, 0), PI * 0.5)
		(pl.material_override as ShaderMaterial).set_shader_parameter("uG", 0.8 + 0.5 * sin(st["t"] * 8.0))
		if randf() < 0.05:
			spr(pl.global_position, 0x9dffb0, 0.05, {"v": Vector3(0, 1.0, 0), "T": 0.6, "s1": 0.0}), func(): astillarLuz(pl, 2, 0.04))


# ESCUDO DE LUZ (F): un escudo solido en el brazo; nada te dana mientras dura
func _luz_g_1_1(f):
	f.inv = maxf(f.inv, 1.6)
	sx_set(f, "glow", 1.6)
	var es := luzSolida(gHex(0.5, 0.05), 0.9)
	brilloLuz(es, 1.0, 3.0)
	Sfx.play("block", -4.0)
	var st := {"primero": true}
	fx_t(1.6, func(_u, _dt):
		if not is_instance_valid(es) or not C.alive(f):
			return
		var p: Vector3 = wp(f, "LeftForeArm").lerp(wp(f, "LeftHand"), 0.5) + f.fwd() * 0.22
		es.global_position = p
		es.look_at(p + f.fwd(), Vector3.UP)
		es.rotate_object_local(Vector3(1, 0, 0), PI * 0.5)
		if st["primero"]:
			st["primero"] = false
			formarLuz(es, 0.12), func(): astillarLuz(es, 10, 0.1))


# CLON DE LUZ (F): deja una copia de luz que distrae; los ataques contra ti fallan mientras dura
func _luz_g_1_2(f):
	var c := clonLuz(f)
	c.global_position = f.position
	c.rotation.y = f.yaw
	c.play("Aire_M_Guardia")
	destello(f.position + Vector3(0, 1.1, 0), 0xfff4c0, 1.6, 0.3)
	sx_set(f, "mirage", 2.5)
	# tu te apartas a un lado mientras el rival mira al clon
	var sd: Vector3 = Vector3(-f.fwd().z, 0, f.fwd().x) * (1.0 if randf() < 0.5 else -1.0)
	var p0: Vector3 = f.position
	fx_t(0.25, func(u, _dt):
		if C.alive(f):
			f.position = p0 + sd * 2.2 * (1.0 - pow(1.0 - u, 2.0)))
	Sfx.play("magic", -4.0)
	fx_t(2.5, func(_u, dt):
		if is_instance_valid(c):
			c.avanzar(dt), func():
		if is_instance_valid(c):
			var pc: Vector3 = c.global_position + Vector3(0, 1.0, 0)
			destello(pc, 0xfff2c8, 1.6, 0.4)
			for i in 12:
				var a := luzSolida(gRombo(0.14 + randf() * 0.1, 0.05, 0.03), 0.9)
				a.global_position = pc + Vector3(randf() - 0.5, randf() * 1.6 - 0.8, randf() - 0.5) * 0.5
				astillarLuz(a, 1, 0.05)
			c.queue_free())


# SEGUNDA ESPADA (F): crea una espada de luz en la mano libre; tus golpes pegan mas fuerte mientras dura
func _luz_v_F(f):
	var dur := 6.0
	sx_set(f, "espada2", dur)
	var esp := Node3D.new()
	C.add_child(esp)
	var hoja := luzSolida(gRombo(0.95, 0.045, 0.012, 0.02))
	hoja.reparent(esp, false)
	var guarda := luzSolida(gCaja(Vector3(0.22, 0.03, 0.04)))
	guarda.reparent(esp, false)
	var mango := luzSolida(gRombo(0.16, 0.02, 0.02, 0.9))
	mango.reparent(esp, false)
	mango.position = Vector3(0, 0, -0.03)
	brilloLuz(esp, 0.9, 3.0)
	# agarre espejado del arma real: misma posicion relativa a la mano, en la otra mano
	var sk: Skeleton3D = f.m.skel
	var rh := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("mixamorig_RightHand"))
	var rel: Transform3D = rh.affine_inverse() * f.m.hold.global_transform
	var M := Basis.from_scale(Vector3(-1, 1, 1))
	var rel_l := Transform3D(M * rel.basis * M, M * rel.origin)
	var li := sk.find_bone("mixamorig_LeftHand")
	var st := {"primero": true}
	Sfx.play("desenvainar", -3.0)
	fx_t(dur, func(_u, _dt):
		if not is_instance_valid(esp):
			return
		if not C.alive(f):
			quitar(esp)
			return
		var tf: Transform3D = sk.global_transform * sk.get_bone_global_pose(li) * rel_l
		esp.global_transform = Transform3D(tf.basis.orthonormalized(), tf.origin)
		if st["primero"]:
			st["primero"] = false
			formarLuz(esp, 0.25), func(): astillarLuz(esp, 10, 0.08))
