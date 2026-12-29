extends Node3D
## Video a animacion: lee los puntos 3D del cuerpo (MediaPipe, ya suavizados), arma una animacion
## en el esqueleto del jugador, la exporta a .glb (para Blender o el juego) y graba dos vistas.
## Entradas por entorno: POSE (json), SALIDA (carpeta), NOMBRE (nombre de la animacion)
var m: C2Modelo
var sk: Skeleton3D
var c: Camera3D
var B := {}
var anim: Animation
var fps := 30.0
var rfps := 30.0
var nfr := 0
var fi := 0
var vista := 0
var esp := 0
var out := ""
var W := 960
var H := 540

const HUESOS := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "LeftHandMiddle1", "RightHandMiddle1", "LeftHandIndex1", "RightHandIndex1", "LeftHandPinky1", "RightHandPinky1"]

func _ready():
	out = OS.get_environment("SALIDA")
	if OS.get_environment("DIAG") != "":
		ANG = [0.0, 90.0, 40.0]
		NOM = ["frente", "lado", "diagonal"]
	for nn in NOM:
		DirAccess.make_dir_recursive_absolute(out + "/" + nn)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.13, 0.14, 0.17); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); sun.shadow_enabled = true; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(14, 14); fl.mesh = pm
	var fmt := StandardMaterial3D.new(); fmt.albedo_color = Color(0.27, 0.29, 0.28); fl.material_override = fmt; add_child(fl)
	m = C2Modelo.new(); add_child(m); m.setup("rayo")
	m.sw.visible = OS.get_environment("ARMA") != ""
	sk = m.skel
	for n in HUESOS:
		B[n] = sk.find_bone(m._hueso(n))
	c = Camera3D.new(); add_child(c); c.current = true; c.fov = 34.0
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(OS.get_environment("POSE")))
	fps = float(d["fps"])
	if d.has("raiz"):
		raiz = d["raiz"]
	if d.has("pie"):
		pieA = d["pie"]
	if d.has("pieRest"):
		pieRestD = d["pieRest"]
	_construir(d["w"])
	if OS.get_environment("GUARDAR") != "":
		anim.loop_mode = Animation.LOOP_LINEAR
		anim.length += 1.0 / fps
		ResourceSaver.save(anim, OS.get_environment("GUARDAR"))
		printerr("GUARDADO ", OS.get_environment("GUARDAR"), " largo ", anim.length, " cadera ", hipMed)
		get_tree().quit()
		return
	var lib := AnimationLibrary.new()
	lib.add_animation("v2a", anim)
	m.ap.add_animation_library("v2a", lib)
	_exportar()
	rfps = float(OS.get_environment("RFPS")) if OS.get_environment("RFPS") != "" else fps
	nfr = int(floor(anim.length * rfps)) + 1

## puntos de MediaPipe en coordenadas del juego: el personaje mira a +Z (a la camara)
func _p(f: Array, i: int) -> Vector3:
	var q: Array = f[i]
	return Vector3(float(q[0]), -float(q[1]), -float(q[2]))

func _gp(n: String) -> Transform3D:
	return sk.get_bone_global_pose(B[n])

func _base(lat: Vector3, up: Vector3) -> Basis:
	var x := lat.normalized()
	var z := x.cross(up).normalized()
	var y := z.cross(x).normalized()
	return Basis(x, y, z)

## gira el hueso (en espacio del esqueleto) con R y guarda su rotacion local
func _girar(n: String, R: Basis) -> void:
	var i: int = B[n]
	if i < 0:
		return
	var g := sk.get_bone_global_pose(i).basis.orthonormalized()
	var p := sk.get_bone_parent(i)
	var pg: Basis = sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis()
	sk.set_bone_pose_rotation(i, (pg.inverse() * (R * g)).get_rotation_quaternion())
	sk.force_update_all_bone_transforms()

var ZT := float(OS.get_environment("ZT")) if OS.get_environment("ZT") != "" else 0.5
var raiz := []
var pieA := []
var pieOff := {}
var hipMed := 0.0
var pieRestD := {}
var ANG := [0.0, 90.0]
var NOM := ["frente", "lado"]
var gN0 := Basis()
var gH0 := Basis()

## pone la rotacion global del hueso (espacio del esqueleto)
func _poner(n: String, G: Basis) -> void:
	var i: int = B[n]
	if i < 0:
		return
	var p := sk.get_bone_parent(i)
	var pg: Basis = sk.get_bone_global_pose(p).basis.orthonormalized() if p >= 0 else Basis()
	sk.set_bone_pose_rotation(i, (pg.inverse() * G).get_rotation_quaternion())
	sk.force_update_all_bone_transforms()

var latPie := {}

## gira el pie sobre su eje para que la planta quede de plano (sin que el pie se tuerza de costado)
func _planta(s: String) -> void:
	var n := s + "Foot"
	if B[n] < 0 or B[s + "ToeBase"] < 0 or not latPie.has(s):
		return
	var g := _gp(n).basis.orthonormalized()
	var D := (_gp(s + "ToeBase").origin - _gp(n).origin).normalized()
	var Lc: Vector3 = (g * latPie[s]).normalized()
	var Ld := Vector3.UP.cross(D)
	if Ld.length() < 0.2:
		return
	Ld = Ld.normalized()
	if Ld.dot(Lc) < 0.0:
		Ld = -Ld
	Lc = (Lc - D * Lc.dot(D)).normalized()
	var a := Lc.signed_angle_to(Ld, D)
	_girar(n, Basis(D, a))

## apunta el hueso n para que su hijo h quede en la direccion D
func _apuntar(n: String, h: String, D: Vector3) -> void:
	if B[n] < 0 or B[h] < 0 or D.length() < 1e-5:
		return
	var a := _gp(n).origin
	var dc := (_gp(h).origin - a).normalized()
	_girar(n, Basis(Quaternion(dc, D.normalized())))

func _construir(Wf: Array) -> void:
	anim = Animation.new()
	anim.length = maxf(0.05, float(Wf.size() - 1) / fps)
	anim.loop_mode = Animation.LOOP_LINEAR if OS.get_environment("BUCLE") != "" else Animation.LOOP_NONE
	var pre := NodePath(str(m.ap.get_animation("Aire_M_Reposo").track_get_path(0)).get_slice(":", 0))
	var tr := {}
	for n in HUESOS:
		if B[n] >= 0:
			var t := anim.add_track(Animation.TYPE_ROTATION_3D)
			anim.track_set_path(t, NodePath(str(pre) + ":" + sk.get_bone_name(B[n])))
			tr[n] = t
	var th := anim.add_track(Animation.TYPE_POSITION_3D)
	anim.track_set_path(th, NodePath(str(pre) + ":" + sk.get_bone_name(B["Hips"])))
	# dedos: la mano relajada del reposo
	m.ap.play("Aire_M_Reposo", 0.0); m.ap.seek(0.0, true); sk.force_update_all_bone_transforms()
	var dedos := {}
	for i in sk.get_bone_count():
		var bn := sk.get_bone_name(i)
		if "Hand" in bn and ("Index" in bn or "Middle" in bn or "Ring" in bn or "Pinky" in bn or "Thumb" in bn):
			dedos[i] = sk.get_bone_pose_rotation(i)
	m.ap.stop()
	# pose de descanso (T) como punto de partida de cada cuadro
	sk.reset_bone_poses()
	sk.force_update_all_bone_transforms()
	var hip0 := sk.get_bone_pose_position(B["Hips"])
	var suelo0: float = minf(_gp("LeftToeBase").origin.y, _gp("LeftFoot").origin.y)
	var hipY0: float = _gp("Hips").origin.y
	hipMed = (sk.global_transform * _gp("Hips").origin).y - (sk.global_transform * Vector3(0, suelo0, 0)).y
	var rHip := _base(_gp("LeftUpLeg").origin - _gp("RightUpLeg").origin, Vector3.UP)
	var rPe := _base(_gp("LeftArm").origin - _gp("RightArm").origin, Vector3.UP)
	var rCab := _base(_gp("LeftArm").origin - _gp("RightArm").origin, Vector3.UP)
	for sd in ["Left", "Right"]:
		if B[sd + "Foot"] >= 0:
			latPie[sd] = (_gp(sd + "Foot").basis.orthonormalized().inverse() * Vector3(1, 0, 0)).normalized()
			if pieRestD.has(sd) and B[sd + "ToeBase"] >= 0:
				var dr := (_gp(sd + "ToeBase").origin - _gp(sd + "Foot").origin).normalized()
				pieOff[sd] = rad_to_deg(asin(-dr.y)) - float(pieRestD[sd])
	gN0 = _gp("Neck").basis.orthonormalized()
	gH0 = _gp("Head").basis.orthonormalized()
	var inv := sk.global_transform.basis.orthonormalized().inverse()
	for k in Wf.size():
		var f: Array = Wf[k]
		var P := func(i: int) -> Vector3: return inv * _p(f, i)
		sk.reset_bone_poses()
		for i in dedos:
			sk.set_bone_pose_rotation(i, dedos[i])
		sk.force_update_all_bone_transforms()
		var hl: Vector3 = P.call(23)
		var hr: Vector3 = P.call(24)
		var sl: Vector3 = P.call(11)
		var sr: Vector3 = P.call(12)
		var hm := (hl + hr) * 0.5
		var sm := (sl + sr) * 0.5
		# cadera y pecho con orientacion completa; la columna reparte el giro entre ambos
		# la profundidad de MediaPipe exagera la inclinacion del torso: se atenua
		var vt := sm - hm
		vt.z *= ZT
		var tHip := _base(hl - hr, vt)
		var tPe := _base(sl - sr, vt)
		var Rh := tHip * rHip.inverse()
		_girar("Hips", Rh)
		var Rp := (tPe * rPe.inverse()) * Rh.inverse()
		var qp := Rp.get_rotation_quaternion()
		for n in ["Spine", "Spine1", "Spine2"]:
			_girar(n, Basis(Quaternion().slerp(qp, 0.34)))
		# cabeza: orejas a los lados, nariz al frente
		var el: Vector3 = P.call(7)
		var er: Vector3 = P.call(8)
		var nz: Vector3 = P.call(0)
		var em := (el + er) * 0.5
		var fwdC := (nz - em)
		var latC := (el - er).normalized()
		var fC := (fwdC.normalized() + Vector3.UP * 0.2).normalized()
		var tCab := _base(latC, fC.cross(latC))
		var Rc := tCab * rCab.inverse()
		_poner("Neck", Basis(Quaternion().slerp(Rc.get_rotation_quaternion(), 0.45)) * gN0)
		_poner("Head", Rc * gH0)
		# brazos y piernas: cada hueso apunta a la siguiente articulacion
		for L in [["Left", 11, 13, 15, 19, 17], ["Right", 12, 14, 16, 20, 18]]:
			var s: String = L[0]
			_apuntar(s + "Arm", s + "ForeArm", P.call(L[2]) - P.call(L[1]))
			_apuntar(s + "ForeArm", s + "Hand", P.call(L[3]) - P.call(L[2]))
			var mano: Vector3 = (P.call(L[4]) + P.call(L[5])) * 0.5 - P.call(L[3])
			_apuntar(s + "Hand", s + "HandMiddle1", mano)
		for L in [["Left", 23, 25, 27, 31], ["Right", 24, 26, 28, 32]]:
			var s: String = L[0]
			_apuntar(s + "UpLeg", s + "Leg", P.call(L[2]) - P.call(L[1]))
			_apuntar(s + "Leg", s + "Foot", P.call(L[3]) - P.call(L[2]))
			var Dp: Vector3 = P.call(L[4]) - P.call(L[3])
			if pieOff.has(s) and Dp.length() > 1e-4:
				# los huesos del pie de la captura y del personaje no tienen la misma inclinacion en reposo
				var ax := Dp.normalized().cross(Vector3.DOWN)
				if ax.length() > 0.05:
					Dp = Basis(ax.normalized(), deg_to_rad(pieOff[s])) * Dp
			_apuntar(s + "Foot", s + "ToeBase", Dp)
			_planta(s)
		# altura: el pie mas bajo queda en el suelo
		var bajo: float = minf(minf(_gp("LeftToeBase").origin.y, _gp("LeftFoot").origin.y), minf(_gp("RightToeBase").origin.y, _gp("RightFoot").origin.y))
		var dy := suelo0 - bajo
		if not pieA.is_empty():
			# captura real: el pie mas bajo queda a la altura que tenia en los datos (apoyado o en el aire)
			dy = suelo0 + float(pieA[mini(k, pieA.size() - 1)]) * (hipY0 - suelo0) - bajo
		elif not raiz.is_empty():
			dy = suelo0 + float(raiz[mini(k, raiz.size() - 1)]) * (hipY0 - suelo0) - _gp("Hips").origin.y
		var hp := hip0 + Vector3(0, dy, 0) / maxf(0.001, sk.global_transform.basis.get_scale().y)
		var t := float(k) / fps
		for n in tr:
			anim.rotation_track_insert_key(tr[n], t, sk.get_bone_pose_rotation(B[n]))
		anim.position_track_insert_key(th, t, hp)

func _exportar() -> void:
	# copia del modelo solo con esta animacion, para Blender
	var raiz := Node3D.new()
	raiz.name = "Jugador"
	var cp: Node3D = m.model.duplicate()
	raiz.add_child(cp)
	var ap2: AnimationPlayer = cp.find_children("*", "AnimationPlayer", true, false)[0]
	for ln in ap2.get_animation_library_list():
		ap2.remove_animation_library(ln)
	var lib := AnimationLibrary.new()
	lib.add_animation(OS.get_environment("NOMBRE") if OS.get_environment("NOMBRE") != "" else "video", anim)
	ap2.add_animation_library("", lib)
	add_child(raiz)
	raiz.visible = false
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var e := doc.append_from_scene(raiz, st)
	if e == OK:
		e = doc.write_to_filesystem(st, out + "/animacion.glb")
	printerr("GLB ", e)
	raiz.queue_free()

func _process(_dt):
	if vista >= ANG.size():
		printerr("V2A OK")
		get_tree().quit()
		return
	if esp == 0:
		m.ap.play("v2a/v2a", 0.0)
		m.ap.seek(minf(float(fi) / rfps, anim.length), true)
		sk.force_update_all_bone_transforms()
		var ang: float = ANG[vista]
		if OS.get_environment("PIES") != "":
			c.position = Vector3(sin(deg_to_rad(ang)), 0, cos(deg_to_rad(ang))) * 1.7 + Vector3(0, 0.45, 0)
			c.look_at(Vector3(0, 0.12, 0))
		else:
			c.position = Vector3(sin(deg_to_rad(ang)), 0, cos(deg_to_rad(ang))) * 4.6 + Vector3(0, 1.1, 0)
			c.look_at(Vector3(0, 0.9, 0))
		esp = 1
		return
	esp += 1
	if esp < 3:
		return
	get_viewport().get_texture().get_image().save_jpg("%s/%s/f_%05d.jpg" % [out, NOM[vista], fi], 0.85)
	esp = 0
	fi += 1
	if fi >= nfr:
		fi = 0
		vista += 1
