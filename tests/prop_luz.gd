extends Node3D
## Propuesta en video del kit nuevo de luz: la luz como materia con la que se crean armas, clones y herramientas.
## No toca el juego: todo se arma aqui con las piezas de efectos que ya existen.
var C: Combate2
var H
var P
var E
var demos: Array = []
var k := -1
var t := 0.0
var fi := 0
var cam_fn: Callable
var carpeta := "/tmp/pl"
var paso := 1.0 / 30.0

const ORO := Color(1.0, 0.74, 0.22)
const SH_SOLIDA := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform vec3 uC = vec3(1.0, 0.82, 0.42);
uniform float uOp = 1.0;
uniform float uG = 1.0;
void fragment() {
	// cristal de luz: centro dorado translucido y bordes blancos encendidos
	float fr = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	vec3 borde = vec3(1.0, 0.97, 0.88);
	ALBEDO = mix(uC * 1.6, borde * 1.3, pow(fr, 1.2)) * (0.85 + 0.4 * uG);
	ALPHA = uOp * (0.78 + 0.22 * fr);
}"""


func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.42, 0.48, 0.56); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.5, 0.46, 0.4); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	C.start(null, "luz", "fuego", "practica", "normal")
	C.cuenta = 0.0
	C.EN[0].bot = false
	C.EN[0].pasivo = true
	H = C.habs
	P = C.P
	E = C.EN[0]
	demos = [
		["Q  DAGAS DE LUZ", 3.4, _dagas],
		["Q  JABALINA", 4.2, _jabalina],
		["E  CEGAR", 3.4, _cegar],
		["E  CADENAS DE LUZ", 3.8, _cadenas],
		["F  SEGUNDA ESPADA", 4.4, _segunda],
		["F  ESCUDO DE LUZ", 3.8, _escudo],
		["F  CLON DE LUZ", 4.0, _clon],
		["F  SANAR", 4.2, _sanar],
		["R  ESPEJOS", 7.5, _espejos],
		["R  LEGION DE LUZ", 6.5, _legion],
		["R  PRISION DE CRISTAL", 6.0, _prision],
		["DASH MANTENIDO  GANCHO", 3.4, _gancho],
	]
	_prep()


func _prep() -> void:
	DirAccess.make_dir_recursive_absolute(carpeta)
	FileAccess.open(carpeta + "/seg.txt", FileAccess.WRITE).close()


# ---------------- piezas de luz ----------------
## rombo alargado (hoja de daga, punta de lanza): punta en +Z
func g_rombo(L: float, w: float, th: float, atras := 0.12) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pf := Vector3(0, 0, L)
	var pb := Vector3(0, 0, -L * atras)
	var b := 0.18 * L
	var an := [Vector3(w, 0, b), Vector3(0, th, b), Vector3(-w, 0, b), Vector3(0, -th, b)]
	for i in 4:
		var a: Vector3 = an[i]
		var c: Vector3 = an[(i + 1) % 4]
		st.add_vertex(pf); st.add_vertex(c); st.add_vertex(a)
		st.add_vertex(pb); st.add_vertex(a); st.add_vertex(c)
	st.generate_normals()
	return st.commit()


func g_hex(r: float, th: float) -> CylinderMesh:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = th
	cm.radial_segments = 6
	cm.rings = 1
	return cm


func solida(mesh: Mesh, op := 1.0) -> MeshInstance3D:
	return H.shader_malla(mesh, "luz_solida", SH_SOLIDA, {"uC": ORO, "uOp": op, "uG": 1.0})


func brillo(n: Node3D, I := 1.2, r := 4.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = ORO
	l.light_energy = I
	l.omni_range = r
	n.add_child(l)
	return l


## se arma con un destello y crece desde cero
func aparecer(m: Node3D, T := 0.15) -> void:
	var s0 := m.scale
	m.scale = s0 * 0.01
	H.spr(m.global_position, 0xfff4d0, 0.35, {"T": 0.25, "s1": 0.7})
	H.fx_t(T, func(u, _dt):
		if is_instance_valid(m):
			m.scale = s0 * maxf(0.01, u))


## se rompe en astillas de luz
func romper(m: Node3D, n := 8, s := 0.08) -> void:
	if not is_instance_valid(m):
		return
	var p := m.global_position
	for i in n:
		var a := solida(g_rombo(s * (1.0 + randf()), s * 0.35, s * 0.25), 0.9)
		a.global_position = p + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.3
		a.rotation = Vector3(randf(), randf(), randf()) * TAU
		var v := Vector3(randf() - 0.5, randf() * 0.8, randf() - 0.5).normalized() * (2.0 + randf() * 3.0)
		var rv := Vector3(randf(), randf(), randf()) * 12.0
		H.fx_t(0.5 + randf() * 0.3, func(u, dt):
			if not is_instance_valid(a):
				return
			v.y -= 9.0 * dt
			a.global_position += v * dt
			a.rotation += rv * dt
			H.op(a, 0.9 * (1.0 - u)),
			func(): H.quitar(a))
	for i in 6:
		H.spr(p, 0xffe6a0, 0.08, {"v": Vector3(randf() - 0.5, randf(), randf() - 0.5) * 3.0, "T": 0.5, "s1": 0.0, "g": -4.0})
	H.spr(p, 0xfff4d0, 0.5, {"T": 0.2, "s1": 0.9, "op": 0.8})
	H.quitar(m)


func vuela(m: Node3D, a: Vector3, b: Vector3, T: float, fin := Callable()) -> void:
	m.global_position = a
	if a.distance_to(b) > 0.01:
		m.look_at(b, Vector3.UP, true)
	H.fx_t(T, func(u, _dt):
		if is_instance_valid(m):
			m.global_position = a.lerp(b, u)
			H.spr(m.global_position, 0xffd070, 0.22, {"T": 0.22, "s1": 0.0, "op": 0.7}),
		fin)


func hueso_t(f, n: String) -> Transform3D:
	var bi: int = f.m.skel.find_bone("mixamorig_" + n)
	return f.m.skel.global_transform * f.m.skel.get_bone_global_pose(bi)


## copia de luz del cuerpo en una pose (de un clip en un momento dado)
func clon_pose(clip := "", tt := 0.0) -> Node3D:
	var prev: String = P.m.cur
	var prev_t: float = P.m.ap.current_animation_position
	var prev_sp: float = P.m.ap.speed_scale
	if clip != "":
		P.m.play_at(clip, tt, 0.0)
	var g := Node3D.new()
	C.add_child(g)
	g.global_transform = P.m.model.global_transform
	for mi in P.m.model.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		if m3.skin == null or not m3.visible:
			continue
		var am := m3.bake_mesh_from_current_skeleton_pose()
		if am == null:
			continue
		var s := solida(am, 0.85)
		s.reparent(g, false)
		s.transform = P.m.model.global_transform.affine_inverse() * m3.global_transform
	if clip != "":
		P.m.play(prev, 0.0, 1.0, true)
		P.m.ap.seek(prev_t, true)
		P.m.ap.speed_scale = prev_sp
	return g


func op_g(g: Node3D, v: float) -> void:
	for c in g.get_children():
		if c is MeshInstance3D:
			H.op(c, v)


func golpe_e(clip := "TR_v_impacto") -> void:
	E.play(clip, 0.05, 1.0, true)
	H.spr(E.ctr(), 0xfff0c0, 0.6, {"T": 0.2, "s1": 1.0, "op": 0.8})


# ---------------- demos ----------------
func _dagas() -> void:
	cam_lado()
	P.play("TR_e_lanza", 0.06, 1.0, true)
	H.later(0.3, _dagas_sale)


func _dagas_sale() -> void:
	var base: Vector3 = H.punta(P)
	for i in 3:
		var d := solida(g_rombo(0.6, 0.085, 0.03))
		d.global_position = base + Vector3(0.0, 0.05 * i, 0)
		aparecer(d, 0.1)
		var dst: Vector3 = E.ctr() + Vector3(0, (i - 1) * 0.25, 0)
		var ori: Vector3 = base + Vector3((i - 1) * 0.15, 0, 0.2)
		H.later(0.12 + 0.05 * i, _daga_vuela.bind(d, ori, dst, i))


func _daga_vuela(d: Node3D, ori: Vector3, dst: Vector3, i: int) -> void:
	vuela(d, ori, dst, 0.22, _daga_pega.bind(d, i))


func _daga_pega(d: Node3D, i: int) -> void:
	golpe_e("TR_v_impacto" if i % 2 == 0 else "TR_v_impacto2")
	H.later(0.5, romper.bind(d, 5, 0.06))


func _jabalina() -> void:
	cam_lado()
	P.play("TR_carga", 0.08, 1.0, true)
	var lz := Node3D.new()
	C.add_child(lz)
	var punta := solida(g_rombo(0.45, 0.09, 0.03, 0.3))
	punta.reparent(lz, false)
	punta.position = Vector3(0, 0, 1.0)
	var asta := solida(g_rombo(1.1, 0.025, 0.025, 0.85))
	asta.reparent(lz, false)
	brillo(lz, 1.5)
	var sigue := {"on": true}
	aparecer(lz, 0.5)
	H.fx_t(1.0, func(_u, _dt):
		if sigue["on"] and is_instance_valid(lz):
			var hm: Vector3 = H.manoP(P)
			lz.global_position = hm + Vector3(0, 0.15, 0)
			lz.look_at(hm + Vector3(0, 0.25, 4.0), Vector3.UP, true))
	H.later(1.0, func():
		P.play("TR_e_lanza", 0.06, 1.0, true))
	H.later(1.3, func():
		sigue["on"] = false
		var a: Vector3 = lz.global_position
		var b: Vector3 = E.ctr() + Vector3(0, 0.1, 0)
		var c := b + (b - a).normalized() * 1.2 + Vector3(0, -0.9, 0)
		vuela(lz, a, b, 0.14, func():
			golpe_e("TR_v_impacto2")
			H.later(0.3, func(): E.play("TR_v_sujeto", 0.1, 1.0, true))
			var e0: Vector3 = E.position
			H.fx_t(0.25, func(u, _dt):
				if is_instance_valid(lz):
					lz.global_position = b.lerp(c, u)
					E.position = e0 + Vector3(0, 0, 0.5 * u))
			H.later(1.7, func(): romper(lz, 12, 0.1))))


func _cegar() -> void:
	cam_lado()
	P.play("TR_p_concentra", 0.08, 1.0, true)
	H.later(0.55, func():
		var hp: Vector3 = H.punta(P).lerp(H.manoP(P), 0.5)
		H.destello(hp, 0xfff2c8, 0.8, 0.5)
		# el reflejo de la hoja viaja como un haz fino hasta los ojos
		var ojos: Vector3 = H.hueso(E, "Head") + Vector3(0, 0.05, 0)
		var hz := solida(g_rombo(hp.distance_to(ojos), 0.05, 0.05, 0.0), 0.5)
		hz.global_position = hp
		hz.look_at(ojos, Vector3.UP, true)
		H.fx_t(0.4, func(u, _dt):
			H.op(hz, 0.6 * (1.0 - u)), func(): H.quitar(hz))
		H.later(0.08, func():
			H.destello(ojos, 0xffffff, 1.4, 0.6)
			E.play("Aire_M_Aturdido", 0.05, 1.0, true)
			for i in 10:
				H.spr(ojos, 0xfff4d0, 0.06, {"v": Vector3(randf() - 0.5, randf() - 0.2, randf() - 0.5) * 2.0, "T": 1.2, "s1": 0.0}))
		H.later(0.4, func(): P.play("Aire_M_Guardia", 0.2)))


func _cadenas() -> void:
	cam_lado()
	P.play("TR_e_lanza", 0.06, 1.0, true)
	var esl: Array = []
	var e0: Vector3 = E.position
	H.later(0.3, func():
		for i in 22:
			var tm := TorusMesh.new()
			tm.inner_radius = 0.035
			tm.outer_radius = 0.065
			tm.rings = 8
			tm.ring_segments = 6
			var s := solida(tm)
			s.visible = false
			esl.append(s)
		var ext := {"k": 0.0}
		H.fx_t(2.3, func(u, _dt):
			var a: Vector3 = H.manoP(P)
			var b: Vector3 = E.ctr()
			var tt: float = u * 2.3
			var kk := clampf(tt / 0.22, 0.0, 1.0)
			if tt > 1.0:
				kk = 1.0
			for i in esl.size():
				var s: MeshInstance3D = esl[i]
				if not is_instance_valid(s):
					continue
				var f := float(i) / (esl.size() - 1)
				s.visible = f <= kk
				var q := a.lerp(b, f * kk / maxf(kk, 0.001) * kk)
				q.y += sin(f * PI) * 0.15 * (1.0 - clampf((tt - 0.5) * 3.0, 0.0, 1.0))
				s.global_position = q
				var d := (b - a).normalized()
				s.look_at(q + d, Vector3.UP)
				if i % 2 == 1:
					s.rotate_object_local(Vector3(0, 0, 1), PI * 0.5)
				s.rotate_object_local(Vector3(1, 0, 0), PI * 0.5))
		H.later(0.25, func():
			golpe_e("TR_v_sujeto")
			var anillo := solida(TorusMesh.new())
			(anillo.mesh as TorusMesh).inner_radius = 0.32
			(anillo.mesh as TorusMesh).outer_radius = 0.38
			anillo.global_position = E.ctr()
			aparecer(anillo, 0.1)
			H.fx_t(1.6, func(_u, _dt):
				if is_instance_valid(anillo):
					anillo.global_position = E.ctr(), func(): romper(anillo, 8)))
		H.later(0.75, func():
			P.play("Aire_M_Atras", 0.06, 1.2, true)
			H.fx_t(0.45, func(u, _dt):
				E.position = e0.lerp(Vector3(0, 0, 1.3), u * u)))
		H.later(1.3, func():
			golpe_e("TR_v_impacto")
			P.play("TR_r_horiz", 0.05, 1.0, true))
		H.later(2.3, func():
			for s in esl:
				if is_instance_valid(s) and randf() < 0.4:
					romper(s, 2, 0.05)
				else:
					H.quitar(s)))


func _segunda() -> void:
	E.position = Vector3(0, 0, 1.7)
	cam_lado()
	P.play("TR_p_abre", 0.08, 1.0, true)
	var esp := Node3D.new()
	C.add_child(esp)
	var hoja := solida(g_rombo(0.95, 0.045, 0.012, 0.02))
	hoja.reparent(esp, false)
	var guarda := solida(BoxMesh.new())
	(guarda.mesh as BoxMesh).size = Vector3(0.22, 0.03, 0.04)
	guarda.reparent(esp, false)
	var mango := solida(g_rombo(0.16, 0.02, 0.02, 0.9))
	mango.reparent(esp, false)
	mango.position = Vector3(0, 0, -0.03)
	brillo(esp, 0.9, 3.0)
	# agarre espejado del arma real: misma posicion relativa a la mano, en la otra mano
	var rel: Transform3D = hueso_t(P, "RightHand").affine_inverse() * P.m.hold.global_transform
	var M := Basis.from_scale(Vector3(-1, 1, 1))
	var rel_l := Transform3D(M * rel.basis * M, M * rel.origin)
	H.later(0.35, func(): aparecer(esp, 0.3))
	H.fx_t(4.2, func(_u, _dt):
		if is_instance_valid(esp):
			var tf: Transform3D = hueso_t(P, "LeftHand") * rel_l
			esp.global_transform = Transform3D(tf.basis.orthonormalized(), tf.origin), func(): romper(esp, 10))
	var golpes := [["TR_r_horiz", 1.0], ["TR_r_desc", 1.75], ["TR_r_ascen", 2.5], ["TR_r_estoc", 3.2]]
	for g in golpes:
		H.later(g[1], func():
			P.play(g[0], 0.06, 1.15, true)
			H.later(0.3, func(): golpe_e("TR_v_impacto" if randf() < 0.5 else "TR_v_impacto2")))


func _escudo() -> void:
	cam_lado()
	P.play("Aire_M_GuardiaF", 0.1, 1.0, true)
	var es := solida(g_hex(0.5, 0.05), 0.9)
	brillo(es, 1.0, 3.0)
	var sig := {"on": true}
	H.later(0.2, func(): aparecer(es, 0.15))
	H.fx_t(3.6, func(_u, _dt):
		if is_instance_valid(es) and sig["on"]:
			var p: Vector3 = hueso_t(P, "LeftForeArm").origin.lerp(H.mano(P), 0.5) + Vector3(0, 0, 0.2)
			es.global_position = p
			es.look_at(p + Vector3(0, 0, 1), Vector3.UP)
			es.rotate_object_local(Vector3(1, 0, 0), PI * 0.5), func(): romper(es, 10))
	# el rival lanza una bola de fuego, el escudo la devuelve
	H.later(0.7, func(): E.play("TR_e_lanza", 0.06, 1.0, true))
	H.later(1.0, func():
		var bola := Node3D.new()
		C.add_child(bola)
		var a: Vector3 = E.ctr() + Vector3(0, 0.2, -0.4)
		var b: Vector3 = P.ctr() + Vector3(0.1, 0.1, 0.45)
		H.fx_t(0.4, func(u, _dt):
			var q := a.lerp(b, u)
			H.fuego(q, 3, {"r": 0.12, "v": Vector3.ZERO, "sp": 0.4, "s": 0.35, "T": 0.2}), func():
			H.destello(b, 0xfff2c8, 1.0, 0.35)
			var c: Vector3 = E.ctr()
			H.fx_t(0.3, func(u, _dt):
				var q := b.lerp(c, u)
				H.spr(q, 0xfff0b0, 0.25, {"T": 0.15, "s1": 0.05})
				H.fuego(q, 2, {"r": 0.1, "v": Vector3.ZERO, "sp": 0.3, "s": 0.3, "T": 0.18}), func():
				golpe_e("TR_v_impacto2")
				H.quitar(bola))))


func _clon() -> void:
	cam_lado()
	P.play("Aire_M_Guardia", 0.05)
	var cl := {}
	H.later(0.35, func():
		cl["g"] = clon_pose()
		op_g(cl["g"], 0.0)
		H.fx_t(0.2, func(u, _dt):
			if is_instance_valid(cl["g"]):
				op_g(cl["g"], 0.85 * u))
		H.spr(P.ctr(), 0xfff4d0, 1.0, {"T": 0.3, "s1": 1.6, "op": 0.7})
		P.play("Aire_M_Der", 0.05, 1.3, true)
		var p0: Vector3 = P.position
		H.fx_t(0.3, func(u, _dt):
			P.position = p0 + Vector3(-2.4 * (1.0 - pow(1.0 - u, 2.0)), 0, 0))
		H.later(0.35, func(): P.play("Aire_M_Guardia", 0.15)))
	# el rival cae en la trampa y ataca al clon
	H.later(0.9, func():
		E.play("Aire_M_Correr", 0.1, 1.0, true)
		var e0: Vector3 = E.position
		H.fx_t(0.5, func(u, _dt):
			E.position = e0.lerp(Vector3(0, 0, 1.2), u)))
	H.later(1.4, func(): E.play("TR_r_horiz", 0.05, 1.0, true))
	H.later(1.75, func():
		var g: Node3D = cl["g"]
		var pc: Vector3 = g.global_position + Vector3(0, 1.0, 0)
		for i in 14:
			var a := solida(g_rombo(0.14 + randf() * 0.1, 0.05, 0.03), 0.9)
			a.global_position = pc + Vector3(randf() - 0.5, randf() * 1.6 - 0.8, randf() - 0.5) * 0.5
			a.rotation = Vector3(randf(), randf(), randf()) * TAU
			var v := Vector3(randf() - 0.5, randf() * 0.6, randf() - 0.5).normalized() * (2.0 + randf() * 3.0)
			H.fx_t(0.7, func(u, dt):
				if is_instance_valid(a):
					v.y -= 9.0 * dt
					a.global_position += v * dt
					a.rotation += Vector3(7, 5, 3) * dt
					H.op(a, 0.9 * (1.0 - u)), func(): H.quitar(a))
		H.destello(pc, 0xfff2c8, 1.6, 0.4)
		E.play("Aire_M_Aturdido", 0.1, 1.0, true)
		g.queue_free())
	H.later(2.3, func():
		var p0: Vector3 = P.position
		P.play("TR_r_estoc", 0.05, 1.0, true)
		H.fx_t(0.25, func(u, _dt):
			P.position = p0.lerp(Vector3(-0.7, 0, 0.6), u))
		H.later(0.3, func(): golpe_e("TR_v_impacto2")))


func _sanar() -> void:
	cam_cerca()
	P.play("TR_p_concentra", 0.1, 1.0, true)
	var huesos := ["Spine2", "Spine", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "Hips", "Neck"]
	var placas: Array = []
	for i in huesos.size():
		var hn: String = huesos[i]
		H.later(0.3 + 0.06 * i, func():
			var pl := solida(g_hex(0.14, 0.025), 0.95)
			placas.append(pl)
			var desde: Vector3 = P.ctr() + Vector3(randf() - 0.5, randf() - 0.2, randf() - 0.5).normalized() * 1.2
			var tt := {"t": 0.0}
			H.fx_t(3.4 - 0.06 * i, func(u, dt):
				if not is_instance_valid(pl):
					return
				tt["t"] += dt
				var bp: Vector3 = H.hueso(P, hn)
				var fuera: Vector3 = bp - Vector3(P.position.x, bp.y, P.position.z)
				if fuera.length() < 0.05:
					fuera = P.fwd()
				fuera = fuera.normalized()
				var dst := bp + fuera * 0.11
				var kk := clampf(tt["t"] / 0.25, 0.0, 1.0)
				pl.global_position = desde.lerp(dst, kk * kk)
				pl.look_at(pl.global_position + fuera, Vector3.UP if absf(fuera.y) < 0.9 else Vector3.RIGHT)
				pl.rotate_object_local(Vector3(1, 0, 0), PI * 0.5)
				(pl.material_override as ShaderMaterial).set_shader_parameter("uG", 0.8 + 0.5 * sin(tt["t"] * 8.0))
				if randf() < 0.05:
					H.spr(pl.global_position, 0xffe8a8, 0.05, {"v": Vector3(0, 1.0, 0), "T": 0.6, "s1": 0.0}), func(): romper(pl, 2, 0.04)))
	var halo := brillo(P, 0.0, 3.5)
	halo.position = Vector3(0, 1.1, 0.4)
	H.fx_t(3.6, func(u, _dt):
		if is_instance_valid(halo):
			halo.light_energy = 1.4 * sin(u * PI), func(): H.quitar(halo))


func _espejos() -> void:
	var esp: Array = []
	var c: Vector3 = E.position
	E.play("TR_v_sujeto", 0.1, 1.0, true)
	P.play("TR_p_abre", 0.1, 1.0, true)
	cam_fn = func(tt: float):
		var a := 0.6 + tt * 0.25
		C.cam.global_position = c + Vector3(cos(a) * 3.9, 2.0, sin(a) * 3.9)
		C.cam.look_at(c + Vector3(0, 1.1, 0), Vector3.UP)
	for i in 6:
		H.later(0.2 + 0.1 * i, func():
			var m := solida(g_hex(0.42, 0.04), 0.8)
			brillo(m, 0.5, 2.5)
			esp.append(m)
			var a0 := i / 6.0 * TAU
			var tt := {"t": 0.0}
			H.fx_t(6.0 - 0.1 * i, func(_u, dt):
				if not is_instance_valid(m):
					return
				tt["t"] += dt
				var a: float = a0 + tt["t"] * 0.5
				var sube := clampf(tt["t"] / 0.4, 0.0, 1.0)
				var p := c + Vector3(cos(a) * 2.2, 0.3 + 1.1 * sube, sin(a) * 2.2)
				m.global_position = p
				m.look_at(c + Vector3(0, 1.1, 0), Vector3.UP)
				m.rotate_object_local(Vector3(1, 0, 0), PI * 0.5), func(): romper(m, 10, 0.08))
			aparecer(m, 0.25))
	# cada espejo dispara dagas, cada vez mas rapido
	var n := 22
	for j in n:
		var tj := 1.2 + j * (0.16 - j * 0.003)
		H.later(tj, func():
			if esp.is_empty():
				return
			var m: MeshInstance3D = esp[j % esp.size()]
			if not is_instance_valid(m):
				return
			var d := solida(g_rombo(0.5, 0.07, 0.025))
			var a: Vector3 = m.global_position
			var b: Vector3 = E.ctr() + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.4
			H.spr(a, 0xfff4d0, 0.3, {"T": 0.15, "s1": 0.5})
			vuela(d, a, b, 0.14, func():
				golpe_e("TR_v_impacto" if j % 2 == 0 else "TR_v_impacto2")
				romper(d, 3, 0.05)))
	H.later(5.3, func():
		for m in esp:
			if is_instance_valid(m):
				var d := solida(g_rombo(0.6, 0.08, 0.03))
				vuela(d, m.global_position, E.ctr(), 0.18, func(): romper(d, 4, 0.06))
		H.later(0.2, func():
			H.destello(E.ctr(), 0xfff2c8, 3.0, 0.6)
			E.play("TR_v_volando", 0.05, 1.0, true)
			C.shake(0.5)))


func _legion() -> void:
	var c: Vector3 = E.position
	E.position = Vector3(0, 0, 3.0)
	c = E.position
	P.play("TR_carga2", 0.1, 1.0, true)
	cam_fn = func(tt: float):
		var a := -0.9 + tt * 0.2
		C.cam.global_position = c + Vector3(cos(a) * 4.3, 1.9, sin(a) * 4.3)
		C.cam.look_at(c + Vector3(0, 1.0, -0.6), Vector3.UP)
	var ataques := [["TR_r_horiz", 0.3, 0.6], ["TR_r_desc", 0.35, 2.2], ["TR_r_estoc", 0.3, 3.9], ["TR_r_ascen", 0.3, 5.5]]
	for i in 4:
		H.later(0.8 + i * 0.75, func():
			var at: Array = ataques[i]
			var g := clon_pose(at[0], at[1])
			var a: float = at[2]
			var desde := c + Vector3(cos(a), 0, sin(a)) * 2.4
			var hasta := c - Vector3(cos(a), 0, sin(a)) * 1.2
			g.global_position = desde
			g.look_at(Vector3(c.x, desde.y, c.z), Vector3.UP, true)
			op_g(g, 0.0)
			H.spr(desde + Vector3(0, 1, 0), 0xfff4d0, 1.0, {"T": 0.25, "s1": 1.5, "op": 0.7})
			H.fx_t(0.15, func(u, _dt):
				if is_instance_valid(g):
					op_g(g, 0.85 * u))
			H.later(0.22, func():
				H.fx_t(0.14, func(u, _dt):
					if is_instance_valid(g):
						g.global_position = desde.lerp(hasta, u)
						H.spr(g.global_position + Vector3(0, 1.0, 0), 0xffe8a8, 0.2, {"T": 0.2, "s1": 0.0, "op": 0.6}), func():
					golpe_e("TR_v_impacto" if i % 2 == 0 else "TR_v_impacto2")
					if is_instance_valid(g):
						var pc := g.global_position + Vector3(0, 1.0, 0)
						for s in 8:
							var sh := solida(g_rombo(0.15, 0.05, 0.03), 0.9)
							sh.global_position = pc + Vector3(randf() - 0.5, randf() * 1.4 - 0.7, randf() - 0.5) * 0.4
							romper(sh, 1, 0.05)
						g.queue_free())))
	H.later(4.0, func():
		P.play("TR_r_estoc", 0.05, 1.0, true)
		var p0: Vector3 = P.position
		H.fx_t(0.2, func(u, _dt):
			P.position = p0.lerp(c - Vector3(0, 0, 0.9), u)))
	H.later(4.25, func():
		H.destello(E.ctr(), 0xfff2c8, 3.0, 0.6)
		E.play("TR_v_volando", 0.05, 1.0, true)
		C.shake(0.5))


func _prision() -> void:
	var c: Vector3 = E.position
	P.play("TR_planta", 0.1, 1.0, true)
	cam_fn = func(tt: float):
		var a := 0.9 + tt * 0.18
		C.cam.global_position = c + Vector3(cos(a) * 3.6, 1.8, sin(a) * 3.6)
		C.cam.look_at(c + Vector3(0, 1.0, 0), Vector3.UP)
	var cr: Array = []
	H.later(0.5, func():
		E.play("TR_v_sujeto", 0.1, 1.0, true)
		for i in 8:
			var m := solida(g_rombo(2.4, 0.18, 0.12, 0.15), 0.75)
			cr.append(m)
		var luzc := OmniLight3D.new()
		luzc.light_color = ORO
		luzc.omni_range = 5.0
		C.add_child(luzc)
		luzc.global_position = c + Vector3(0, 1.0, 0)
		var tt := {"t": 0.0}
		H.fx_t(3.3, func(_u, dt):
			tt["t"] += dt
			var sube := clampf(tt["t"] / 0.2, 0.0, 1.0)
			var cierra := clampf((tt["t"] - 0.6) / 2.2, 0.0, 1.0)
			var r := lerpf(1.0, 0.42, cierra * cierra)
			if is_instance_valid(luzc):
				luzc.light_energy = 0.5 + 3.0 * cierra
			for i in cr.size():
				var m: MeshInstance3D = cr[i]
				if not is_instance_valid(m):
					continue
				var a: float = i / 8.0 * TAU + tt["t"] * 0.2
				var base := c + Vector3(cos(a) * r, -2.0 + 2.0 * sube, sin(a) * r)
				m.global_position = base
				var arriba := c + Vector3(cos(a) * r * 0.35, 2.5, sin(a) * r * 0.35)
				m.look_at(arriba, Vector3.RIGHT, true)
				(m.material_override as ShaderMaterial).set_shader_parameter("uG", 1.0 + cierra * 1.5 + 0.2 * sin(tt["t"] * 30.0) * cierra), func():
			# estalla
			H.destello(c + Vector3(0, 1.0, 0), 0xfff2c8, 4.0, 0.7)
			C.shake(0.6)
			for m in cr:
				if is_instance_valid(m):
					romper(m, 6, 0.12)
			if is_instance_valid(luzc):
				luzc.queue_free()
			E.play("TR_v_volando", 0.05, 1.0, true)
			var e0: Vector3 = E.position
			H.fx_t(0.9, func(u, _dt):
				E.position = e0 + Vector3(0, sin(u * PI) * 1.5, 1.5 * u))
			H.later(0.9, func(): E.play("TR_v_tendido", 0.1, 1.0, true)))
		for i in 6:
			H.trozos(c + Vector3(randf() - 0.5, 0, randf() - 0.5), 1, 3.0, 0.08, 0.8))


func _gancho() -> void:
	E.position = Vector3(-2.6, 0, 3.0)
	cam_fn = func(_tt: float):
		C.cam.global_position = Vector3(3.4, 1.5, 3.2)
		C.cam.look_at(Vector3(0, 0.9, 3.2), Vector3.UP)
	P.play("TR_e_lanza", 0.06, 1.2, true)
	var dst := Vector3(-0.6, 0.02, 6.5)
	H.later(0.25, func():
		var d := solida(g_rombo(0.5, 0.07, 0.025))
		var a: Vector3 = H.manoP(P)
		vuela(d, a, dst + Vector3(0, 0.15, 0), 0.18, func():
			H.spr(dst, 0xfff4d0, 0.6, {"T": 0.3, "s1": 1.0})
			H.polvo(dst, 4, {"r": 0.2, "sp": 1.5, "s": 0.4, "T": 0.5, "op": 0.25})
			# hilo de luz de la mano a la daga y el jalon
			var hilo := solida(g_rombo(1.0, 0.012, 0.012, 0.0), 0.8)
			var p0: Vector3 = P.position
			var tt := {"t": 0.0}
			H.fx_t(0.75, func(_u, dt):
				tt["t"] += dt
				var hm: Vector3 = H.manoP(P)
				var L := hm.distance_to(dst + Vector3(0, 0.15, 0))
				if is_instance_valid(hilo):
					hilo.global_position = hm
					hilo.look_at(dst + Vector3(0, 0.15, 0), Vector3.UP, true)
					hilo.scale = Vector3(1, 1, maxf(L, 0.01))
				if tt["t"] > 0.12:
					var kk := clampf((tt["t"] - 0.12) / 0.32, 0.0, 1.0)
					P.position = p0.lerp(dst - Vector3(0, 0.02, 0.6), kk * kk)
					if randf() < 0.7:
						H.spr(P.ctr(), 0xffe8a8, 0.15, {"T": 0.25, "s1": 0.0, "op": 0.6}), func():
				H.quitar(hilo)
				romper(d, 6, 0.06))
			H.later(0.12, func(): P.play("Aire_M_Adelante", 0.05, 1.5, true))
			H.later(0.5, func(): P.play("Aire_M_Guardia", 0.1))))


# ---------------- camaras ----------------
func cam_lado() -> void:
	cam_fn = func(_tt: float):
		var m: Vector3 = (P.position + E.position) * 0.5
		C.cam.global_position = m + Vector3(3.6, 1.45, 0.0)
		C.cam.look_at(m + Vector3(0, 1.0, 0), Vector3.UP)


func cam_cerca() -> void:
	cam_fn = func(_tt: float):
		C.cam.global_position = P.position + Vector3(1.1, 1.35, 1.5)
		C.cam.look_at(P.position + Vector3(0, 1.0, 0), Vector3.UP)


# ---------------- bucle ----------------
func _sig() -> void:
	k += 1
	if k >= demos.size():
		get_tree().quit()
		return
	var sol := OS.get_environment("SOLO")
	if sol != "" and not (str(k) in sol.split(",")):
		_sig()
		return
	P.position = Vector3.ZERO; P.yaw = 0.0; P.vel = Vector3.ZERO; P.vy = 0.0; P.atk = null; P.dash = null
	E.position = Vector3(0, 0, 5.0); E.yaw = PI; E.vel = Vector3.ZERO; E.vy = 0.0
	P.hp = P.hp_max; E.hp = E.hp_max
	P.st = "cast"; P.st_t = 99.0
	E.st = "stun"; E.st_t = 99.0
	P.play("Aire_M_Guardia", 0.0, 1.0, true)
	E.play("Aire_M_Guardia", 0.0, 1.0, true)
	var d: Array = demos[k]
	var fo := FileAccess.open(carpeta + "/seg.txt", FileAccess.READ_WRITE)
	fo.seek_end()
	fo.store_line("%d|%s" % [fi, d[0]])
	fo.close()
	t = 0.0
	(d[2] as Callable).call()


func _process(_dt):
	var dt := paso
	if k >= demos.size():
		return
	if k < 0:
		t += dt
		C.tick(dt)
		if t > 0.6:
			_sig()
		return
	P.st = "cast"; P.st_t = 99.0
	E.st = "stun"; E.st_t = 99.0
	E.yaw = atan2(P.position.x - E.position.x, P.position.z - E.position.z)
	C.tick(dt)
	t += dt
	if C.hud:
		C.hud.visible = false
	if cam_fn.is_valid():
		cam_fn.call(t)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg(carpeta + "/f_%05d.jpg" % fi, 0.85)
	fi += 1
	if k < demos.size() and t >= float(demos[k][1]):
		for i in 25:
			C.tick(dt)
		_sig()
