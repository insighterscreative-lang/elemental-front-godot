extends "res://tests/prop_luz.gd"
## Las 13 ideas de dash mantenido de luz que propuso ChatGPT, en camara lenta.
const D := 5.5  # distancia del dash
const TD := 0.55  # duracion del avance


func _ready():
	carpeta = "/tmp/pd"
	paso = 1.0 / 60.0  # media velocidad: se ve en camara lenta
	super._ready()
	demos = [
		["1  CUÑA DE LUZ", 1.3, _cuna],
		["2  CINTA DE LUZ", 1.4, _cinta],
		["3  LANZA TRANSVERSAL", 1.3, _lanza_t],
		["4  RUEDA SEGMENTADA", 1.3, _rueda],
		["5  FILO DE TRAYECTORIA", 1.3, _filo],
		["6  CARCASA DE LUZ", 1.3, _carcasa],
		["7  MANOS DE LUZ", 1.7, _manos],
		["8  ESCUDO ACORDEÓN", 1.6, _acordeon],
		["9  COLUMNAS DE APOYO", 1.6, _columnas],
		["10  ESPADA PROPULSORA", 1.6, _espada_p],
		["11  CÚPULA RODANTE", 1.3, _cupula],
		["12  MURO DE REBOTE", 1.8, _muro],
		["13  SERPIENTE DE LUZ", 1.5, _serpiente],
	]
	_prep()


# ---------------- ayudas ----------------
func cam_dash() -> void:
	E.position = Vector3(-3.5, 0, 2.8)
	cam_fn = func(_tt: float):
		C.cam.global_position = Vector3(4.3, 1.5, 2.9)
		C.cam.look_at(Vector3(0, 0.9, 2.9), Vector3.UP)


## avance con curva de velocidad; devuelve nada, mueve al jugador
func avanzar(desde: float, T: float, dist: float, ease := 2.0, lado := 0.0) -> void:
	var p0: Vector3 = P.position
	H.later(desde, func():
		var a: Vector3 = P.position
		H.fx_t(T, func(u, _dt):
			var k := 1.0 - pow(1.0 - u, ease)
			P.position = a + Vector3(sin(k * PI) * lado, 0, dist * k)))


## avance a empujones (varios impulsos seguidos)
func impulsos(t0: float, n: int, cada: float, dist: float) -> void:
	for i in n:
		avanzar(t0 + i * cada, cada * 0.9, dist / n, 3.0)


func pega(m: Node3D, off: Vector3, T: float, fin := true) -> void:
	H.fx_t(T, func(_u, _dt):
		if is_instance_valid(m):
			m.global_position = P.position + off, func():
		if fin:
			romper(m, 10, 0.1))


func caja(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


# ---------------- las 13 ideas ----------------
func _cuna() -> void:
	cam_dash()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var f := Vector3(0, 0.8, 0.9)
	var v := [Vector3(-0.6, 0.0, 0), Vector3(0.6, 0.0, 0), Vector3(0.6, 1.6, 0), Vector3(-0.6, 1.6, 0)]
	for i in 4:
		st.add_vertex(f); st.add_vertex(v[(i + 1) % 4]); st.add_vertex(v[i])
	st.add_vertex(v[0]); st.add_vertex(v[1]); st.add_vertex(v[2])
	st.add_vertex(v[0]); st.add_vertex(v[2]); st.add_vertex(v[3])
	st.generate_normals()
	var m := solida(st.commit(), 0.8)
	brillo(m, 1.2)
	m.global_position = P.position + Vector3(0, 0, 0.7)
	aparecer(m, 0.12)
	P.play("DashR_Ade", 0.05, 1.0, true)
	avanzar(0.15, TD, D)
	pega(m, Vector3(0, 0, 0.7), 0.15 + TD + 0.05)


func _cinta() -> void:
	cam_dash()
	P.play("TR_e_lanza", 0.05, 1.4, true)
	var dst: Vector3 = P.position + Vector3(0, 1.0, D + 0.6)
	var seg: Array = []
	for i in 16:
		var s := solida(caja(Vector3(0.18, 0.02, 0.4)), 0.85)
		s.visible = false
		seg.append(s)
	var tt := {"t": 0.0}
	H.fx_t(0.2 + TD + 0.15, func(_u, dt):
		tt["t"] += dt
		var cin: Vector3 = H.hueso(P, "Hips") + Vector3(0, 0.05, 0)
		var sale: float = clampf(tt["t"] / 0.18, 0.0, 1.0)
		for i in seg.size():
			var s: MeshInstance3D = seg[i]
			var f: float = float(i) / (seg.size() - 1)
			s.visible = f <= sale
			var q: Vector3 = cin.lerp(dst, f)
			q.x += sin(f * TAU + tt["t"] * 20.0) * 0.06 * (1.0 - f)
			s.global_position = q
			s.look_at(dst, Vector3.UP)
			s.rotate_object_local(Vector3(0, 0, 1), f * 3.0 + tt["t"] * 6.0), func():
		for s in seg:
			romper(s, 1, 0.05))
	H.later(0.2, func(): P.play("DashF_Ade", 0.05, 1.0, true))
	avanzar(0.2, TD, D, 2.6)


func _lanza_t() -> void:
	cam_dash()
	var lz := solida(g_rombo(3.0, 0.11, 0.05, 0.4), 0.85)
	brillo(lz, 1.2)
	P.play("DashF_Ade", 0.05, 1.0, true)
	var off := Vector3(0.0, 0.75, 0.2)
	lz.global_position = P.position + off
	lz.look_at(lz.global_position + Vector3(0, 0, 1), Vector3.UP, true)
	aparecer(lz, 0.12)
	avanzar(0.12, TD, D)
	H.fx_t(0.12 + TD, func(u, _dt):
		if is_instance_valid(lz):
			lz.global_position = P.position + off + Vector3(0, 0, 0.6 * u)
			H.spr(lz.global_position + Vector3(0, 0, 2.6), 0xffd070, 0.25, {"T": 0.2, "s1": 0.0, "op": 0.6}), func(): romper(lz, 12, 0.12))


func _rueda() -> void:
	cam_dash()
	P.play("DashL_Ade", 0.05, 1.0, true)
	var seg: Array = []
	for i in 12:
		seg.append(solida(caja(Vector3(0.5, 0.06, 0.24)), 0.85))
	var tt := {"t": 0.0}
	H.fx_t(0.1 + TD + 0.1, func(_u, dt):
		tt["t"] += dt
		var c: Vector3 = P.position + Vector3(0, 0.75, 0)
		var giro: float = -tt["t"] * 14.0
		for i in seg.size():
			var s: MeshInstance3D = seg[i]
			var a: float = i / 12.0 * TAU + giro
			s.global_position = c + Vector3(0, sin(a), cos(a)) * 0.85
			s.look_at(c, Vector3.RIGHT)
			# los segmentos aparecen y desaparecen
			s.visible = fmod(a * 3.0 + tt["t"] * 9.0, TAU) > 1.2
		, func():
		for s in seg:
			romper(s, 1, 0.06))
	avanzar(0.1, TD, D)


func _filo() -> void:
	cam_dash()
	var h := solida(g_rombo(1.2, 0.9, 0.03, 1.0), 0.8)
	brillo(h, 1.4)
	var off := Vector3(0, 1.0, 1.0)
	h.global_position = P.position + off
	h.look_at(h.global_position + Vector3(0, 1, 0), Vector3(0, 0, 1), true)
	var base := h.basis
	aparecer(h, 0.12)
	P.play("DashR_Ade", 0.05, 1.0, true)
	avanzar(0.15, TD, D)
	H.fx_t(0.15 + TD + 0.05, func(_u, _dt):
		if is_instance_valid(h):
			h.global_position = P.position + off
			H.spr(h.global_position + Vector3(randf() - 0.5, randf() - 0.5, 0) * 1.6, 0xfff0c0, 0.1, {"v": Vector3(randf() - 0.5, randf() - 0.5, 0) * 3.0, "T": 0.3, "s1": 0.0}), func(): romper(h, 14, 0.12))


func _carcasa() -> void:
	cam_dash()
	var sm := SphereMesh.new()
	sm.radius = 0.5
	sm.height = 1.0
	sm.radial_segments = 8
	sm.rings = 5
	var c := solida(sm, 0.45)
	c.scale = Vector3(1.2, 1.5, 2.6)
	brillo(c, 1.4)
	P.play("Dash_Ade", 0.05, 1.0, true)
	var off := Vector3(0, 0.9, 0.15)
	c.global_position = P.position + off
	c.rotation = Vector3(-0.35, 0, 0)
	aparecer(c, 0.15)
	avanzar(0.18, TD, D)
	H.fx_t(0.18 + TD, func(_u, _dt):
		if is_instance_valid(c):
			c.global_position = P.position + off
			(c.material_override as ShaderMaterial).set_shader_parameter("uG", 1.0 + 0.5 * randf())
			H.spr(c.global_position - Vector3(0, 0, 1.2), 0xffd070, 0.3, {"T": 0.25, "s1": 0.0, "op": 0.5}), func(): romper(c, 16, 0.14))


func mano_luz() -> Node3D:
	var g := Node3D.new()
	C.add_child(g)
	var palma := solida(caja(Vector3(0.55, 0.65, 0.14)), 0.85)
	palma.reparent(g, false)
	for i in 4:
		var d := solida(caja(Vector3(0.11, 0.42, 0.11)), 0.85)
		d.reparent(g, false)
		d.position = Vector3(-0.2 + i * 0.135, 0.52, 0)
	var pu := solida(caja(Vector3(0.12, 0.34, 0.12)), 0.85)
	pu.reparent(g, false)
	pu.position = Vector3(0.36, 0.05, 0)
	pu.rotation.z = -0.7
	brillo(g, 0.8, 3.0)
	return g


func _manos() -> void:
	cam_dash()
	P.play("Dash_Ade", 0.05, 0.9, true)
	for i in 3:
		H.later(0.05 + i * 0.3, func():
			var g := mano_luz()
			var lado: float = -0.35 if i % 2 == 0 else 0.35
			var a: Vector3 = P.position + Vector3(lado + 0.35, 1.1, -1.2)
			g.global_position = a
			g.rotation = Vector3(PI * 0.5, 0, 0)
			g.scale = Vector3.ONE * 1.9
			aparecer(g, 0.08)
			H.fx_t(0.22, func(u, _dt):
				if is_instance_valid(g):
					var k: float = 1.0 - pow(1.0 - clampf((u - 0.3) / 0.7, 0.0, 1.0), 3.0)
					g.global_position = a + Vector3(0, 0, 1.1 * k), func(): romper(g, 10, 0.1)))
	impulsos(0.12, 3, 0.3, D)


func _acordeon() -> void:
	cam_dash()
	P.play("DashS_Ade", 0.05, 1.0, true)
	var pan: Array = []
	for i in 6:
		pan.append(solida(caja(Vector3(0.28, 1.7, 0.05)), 0.8))
	var tt := {"t": 0.0}
	H.fx_t(0.95, func(_u, dt):
		tt["t"] += dt
		var ciclo: float = fmod(tt["t"], 0.3) / 0.3
		var abre: float = 0.35 + 0.65 * abs(cos(ciclo * PI))
		var c: Vector3 = P.position + Vector3(0, 0.95, 0.75)
		for i in pan.size():
			var s: MeshInstance3D = pan[i]
			var x: float = (i - 2.5) * 0.27 * abre
			var zz: float = (0.18 if i % 2 == 0 else -0.0) * (1.0 - abre) * 2.0
			s.global_position = c + Vector3(x, 0, zz)
			s.rotation.y = (0.9 if i % 2 == 0 else -0.9) * (1.0 - abre), func():
		for s in pan:
			romper(s, 3, 0.08))
	impulsos(0.1, 3, 0.3, D)


func _columnas() -> void:
	cam_dash()
	P.play("DashR_Ade", 0.05, 1.0, true)
	for i in 4:
		H.later(0.06 + i * 0.22, func():
			var pie: Vector3 = H.hueso(P, "LeftFoot" if i % 2 == 0 else "RightFoot")
			var col := solida(g_rombo(1.6, 0.16, 0.16, 0.05), 0.85)
			var b: Vector3 = Vector3(pie.x, 0.0, pie.z - 1.1)
			col.global_position = b
			col.look_at(b + Vector3(0, 0.7, 1.0), Vector3.UP, true)
			col.scale = Vector3(1, 1, 0.05)
			H.fx_t(0.1, func(u, _dt):
				if is_instance_valid(col):
					col.scale = Vector3(1, 1, maxf(0.05, u)))
			H.spr(pie, 0xfff4d0, 0.5, {"T": 0.2, "s1": 0.9})
			H.later(0.45, func(): romper(col, 6, 0.1)))
	impulsos(0.1, 4, 0.22, D)


func _espada_p() -> void:
	cam_dash()
	P.play("DashF_Ade", 0.05, 0.8, true)
	for i in 2:
		H.later(0.05 + i * 0.5, func():
			var e := Node3D.new()
			C.add_child(e)
			var hoja := solida(g_rombo(2.6, 0.22, 0.05, 0.02), 0.85)
			hoja.reparent(e, false)
			var gu := solida(caja(Vector3(0.7, 0.08, 0.1)), 0.85)
			gu.reparent(e, false)
			brillo(e, 1.2)
			var b: Vector3 = P.position + Vector3(0, 0.0, -0.5)
			e.global_position = b
			# clavada en el piso detras, inclinada; al estirarse lo empuja
			e.look_at(b + Vector3(0, -1.0, -0.6), Vector3.UP, true)
			aparecer(e, 0.08)
			H.fx_t(0.22, func(u, _dt):
				if is_instance_valid(e):
					e.global_position = b + Vector3(0, 1.4 * u, 0.9 * u)
					e.scale = Vector3(1, 1, 1.0 + 0.5 * u), func(): H.later(0.2, func(): romper(e, 10, 0.12))))
	impulsos(0.12, 2, 0.5, D)


func _cupula() -> void:
	cam_dash()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 1.0
	sm.is_hemisphere = true
	sm.radial_segments = 10
	sm.rings = 4
	var c := solida(sm, 0.45)
	brillo(c, 1.4)
	P.play("DashF_Ade", 0.05, 1.0, true)
	c.global_position = P.position
	aparecer(c, 0.15)
	avanzar(0.15, TD, D)
	var tt := {"t": 0.0}
	H.fx_t(0.15 + TD + 0.05, func(_u, dt):
		tt["t"] += dt
		if is_instance_valid(c):
			c.global_position = P.position + Vector3(0, 0.05, 0)
			c.rotation = Vector3(sin(tt["t"] * 20.0) * 0.25, tt["t"] * 8.0, 0), func(): romper(c, 16, 0.14))


func _muro() -> void:
	cam_dash()
	for i in 3:
		H.later(0.02 + i * 0.36, func():
			P.play("Aire_M_Golpe" if i % 2 == 0 else "Aire_M_Golpe2", 0.04, 1.6, true)
			var m := solida(g_hex(0.65, 0.06), 0.85)
			var p: Vector3 = P.position + Vector3(0, 1.1, 0.6)
			m.global_position = p
			m.look_at(p + Vector3(0, 0, 1), Vector3.UP)
			m.rotate_object_local(Vector3(1, 0, 0), PI * 0.5)
			aparecer(m, 0.06)
			H.later(0.13, func():
				H.spr(p, 0xfff4d0, 0.8, {"T": 0.2, "s1": 1.4, "op": 0.8})
				romper(m, 8, 0.08)))
	impulsos(0.15, 3, 0.36, D)


func _serpiente() -> void:
	cam_dash()
	P.play("DashF_Ade", 0.05, 0.9, true)
	var n := 14
	var seg: Array = []
	var p0: Vector3 = P.position
	var camino := func(f: float) -> Vector3:
		return p0 + Vector3(sin(f * TAU * 1.0) * 0.6, 0.35, f * (D + 0.5))
	for i in n:
		var s := solida(g_rombo(0.45, 0.16, 0.1, 0.5), 0.85)
		s.visible = false
		seg.append(s)
	var tt := {"t": 0.0}
	H.fx_t(0.15 + TD + 0.2, func(_u, dt):
		tt["t"] += dt
		var sale: float = clampf(tt["t"] / 0.3, 0.0, 1.0)
		for i in n:
			var s: MeshInstance3D = seg[i]
			var f: float = float(i) / (n - 1)
			s.visible = f <= sale
			var q: Vector3 = camino.call(f)
			s.global_position = q
			var q2: Vector3 = camino.call(minf(f + 0.02, 1.0))
			if q2.distance_to(q) > 0.001:
				s.look_at(q2, Vector3.UP, true)
		var k: float = clampf((tt["t"] - 0.15) / TD, 0.0, 1.0)
		k = 1.0 - pow(1.0 - k, 2.0)
		var pp: Vector3 = camino.call(k * 0.93)
		P.position = Vector3(pp.x, 0.0, pp.z), func():
		for s in seg:
			romper(s, 1, 0.06))
