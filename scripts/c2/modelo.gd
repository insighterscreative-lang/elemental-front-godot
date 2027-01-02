class_name C2Modelo
extends Node3D

const COL := {"rayo": Color("5ad0ff"), "fuego": Color("ff5a1e"), "tierra": Color("c98a3a"), "aire": Color("5affc8"), "luz": Color("ffe04a"), "oscuridad": Color("a040ff")}
const LOOPS := ["Aire_M_Guardia", "Aire_M_GuardiaF", "Aire_M_Adelante", "Aire_M_Atras", "Aire_M_Izq", "Aire_M_Der", "Aire_M_Correr", "Aire_M_Caminar", "Aire_M_Reposo", "reposo_Aire", "Aire_M_Aturdido", "Aire_M_Elevado", "L_Guardia", "L_Adelante", "L_Atras", "L_Izq", "L_Der", "L_Correr", "L_Caminar", "L_reposo"]

static var _cuerpo: PackedScene
static var _sw := {}
static var _grip := {}

var el := "aire"
var model: Node3D
var skel: Skeleton3D
var ap: AnimationPlayer
var up: AnimationPlayer
var hold: Node3D
var sw: Node3D
var cur := ""
var cur_speed := 1.0
var up_name := ""
static var _guardia := {}
## En linea: el luchador de otro jugador solo hace lo que llega por la red (red_bloq);
## el tuyo avisa cada animacion nueva (red_cb)
var red_bloq := false
var red_forz := false
var red_cb := Callable()
var pm_ult := []

static func _meta() -> void:
	if not _grip.is_empty():
		return
	var f := FileAccess.open("res://assets/models/c2/meta.json", FileAccess.READ)
	var j = JSON.parse_string(f.get_as_text())
	for k in j["grip"]:
		var e: Array = j["grip"][k]
		_grip[k] = Transform3D(Basis(Vector3(e[0], e[1], e[2]), Vector3(e[4], e[5], e[6]), Vector3(e[8], e[9], e[10])), Vector3(e[12], e[13], e[14]))

func setup(element: String, tinte := false) -> void:
	el = element
	_meta()
	if _cuerpo == null:
		_cuerpo = load("res://assets/models/c2/cuerpo.glb")
	model = _cuerpo.instantiate()
	add_child(model)
	skel = model.find_children("*", "Skeleton3D", true, false)[0]
	ap = model.find_children("*", "AnimationPlayer", true, false)[0]
	var c := Color(0.706, 0.706, 0.729).lerp(COL[el], 0.4)
	if tinte:
		c = Color(1, 0.42, 0.32)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.metallic = 0.1
		m.roughness = 0.55
		(mi as MeshInstance3D).material_override = m
	for n in ap.get_animation_list():
		var a := ap.get_animation(n)
		a.loop_mode = Animation.LOOP_LINEAR if n in LOOPS else Animation.LOOP_NONE
	_pasos_guardia()
	_mocap_pasos()
	_relajar_izq("Aire_M_Reposo")
	_brazos_paso("Aire_M_Caminar")
	for cl in MOCAP:
		if cl != "Aire_M_Caminar":
			_brazos_paso(cl)
	up = AnimationPlayer.new()
	up.name = "Arriba"
	ap.get_parent().add_child(up)
	up.root_node = ap.root_node
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	up.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	var lib := AnimationLibrary.new()
	if _guardia.is_empty() and FileAccess.file_exists("res://assets/models/c2/guardia.json"):
		_guardia = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/c2/guardia.json"))
	for n in ap.get_animation_list():
		if str(n).begins_with("GU_"):
			# la guardia solo mueve el torso, brazos y cabeza: las piernas siguen caminando
			var a: Animation = ap.get_animation(n).duplicate()
			for i in range(a.get_track_count() - 1, -1, -1):
				var bn := str(a.track_get_path(i)).get_slice(":", 1)
				if bn.ends_with("Hips") or "Leg" in bn or "Foot" in bn or "Toe" in bn:
					a.remove_track(i)
				elif n == "GU_R" and _guardia.has(bn) and a.track_get_type(i) == Animation.TYPE_ROTATION_3D:
					# guardia a dos manos hecha en Blender
					var q: Array = _guardia[bn]
					for k in a.track_get_key_count(i):
						a.track_set_key_value(i, k, Quaternion(q[0], q[1], q[2], q[3]))
			lib.add_animation(n, a)
	up.add_animation_library("", lib)
	var ba := BoneAttachment3D.new()
	ba.bone_name = _hueso("RightHand")
	skel.add_child(ba)
	hold = Node3D.new()
	hold.transform = _grip[el]
	ba.add_child(hold)
	if not _sw.has(el):
		_sw[el] = load("res://assets/models/c2/sw_%s.glb" % el)
	sw = _sw[el].instantiate()
	hold.add_child(sw)
	_guardia_combate()
	_dashes()
	if element == "luz":
		crear_patinaje()
	play("Aire_M_Guardia")

static var _gw: AnimationLibrary


## caminar en guardia (piernas y cadera), hecho en Blender
## Cuerpo de captura real (Carnegie Mellon y Ohio State) para desplazarse: piernas, cadera, torso,
## cabeza y brazo libre; el brazo de la espada y los dedos siguen siendo los del clip
const MOCAP := {"Aire_M_Caminar": "Caminar", "Aire_M_Adelante": "Adelante", "Aire_M_Correr": "Correr", "Aire_M_Atras": "Atras", "Aire_M_Izq": "Izq", "Aire_M_Der": "Der", "gw/CJ_Atras": "CJ_Atras"}
const PIERNAS := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand"]

func _mocap_pasos() -> void:
	var nombres := {}
	for h in PIERNAS:
		var i := skel.find_bone(_hueso(h))
		if i >= 0:
			nombres[skel.get_bone_name(i)] = true
	for clip in MOCAP:
		var ruta := "res://assets/models/c2/mocap/%s.res" % MOCAP[clip]
		if not ap.has_animation(clip) or not ResourceLoader.exists(ruta):
			continue
		var a := ap.get_animation(clip)
		if a.has_meta("mocap"):
			continue
		a.set_meta("mocap", true)
		var src: Animation = load(ruta)
		var pre := str(a.track_get_path(0)).get_slice(":", 0)
		var ratio := src.length / maxf(0.01, a.length)
		# en los pasos laterales el actor mira al suelo: ahi la cabeza se queda la del clip
		var usar := nombres.duplicate()
		if MOCAP[clip] in ["Izq", "Der"]:
			for h in ["Neck", "Head"]:
				var ih := skel.find_bone(_hueso(h))
				if ih >= 0:
					usar.erase(skel.get_bone_name(ih))
		for t in range(a.get_track_count() - 1, -1, -1):
			if usar.has(str(a.track_get_path(t)).get_slice(":", 1)):
				a.remove_track(t)
		# el resto del cuerpo se estira al largo del nuevo ciclo, para que siga en bucle
		for t in a.get_track_count():
			for k in range(a.track_get_key_count(t) - 1, -1, -1):
				a.track_set_key_time(t, k, a.track_get_key_time(t, k) * ratio)
		for t in src.get_track_count():
			var hueso := str(src.track_get_path(t)).get_slice(":", 1)
			if not usar.has(hueso):
				continue
			var nt := a.add_track(src.track_get_type(t))
			a.track_set_path(nt, NodePath(pre + ":" + hueso))
			a.track_set_interpolation_type(nt, src.track_get_interpolation_type(t))
			for k in src.track_get_key_count(t):
				a.track_insert_key(nt, src.track_get_key_time(t, k), src.track_get_key_value(t, k))
			# los pies no: su giro cambia rapido al despegar y el reparto los deja de puntas
			if not (hueso.contains("Foot") or hueso.contains("Toe")):
				_cerrar_ciclo(a, nt)
		a.length = src.length
		a.loop_mode = Animation.LOOP_LINEAR
		_limitar_pies(a, pre)


## El tobillo no se dobla mas de lo natural: al despegar, el pie quedaba de punta y torcido
func _limitar_pies(a: Animation, pre: String) -> void:
	for nb in ["LeftFoot", "RightFoot"]:
		var i := skel.find_bone(_hueso(nb))
		if i < 0:
			continue
		var t := a.find_track(NodePath(pre + ":" + skel.get_bone_name(i)), Animation.TYPE_ROTATION_3D)
		if t < 0:
			continue
		var r0: Quaternion = skel.get_bone_rest(i).basis.get_rotation_quaternion()
		var maxA := deg_to_rad(42.0)
		for k in a.track_get_key_count(t):
			var q: Quaternion = a.track_get_key_value(t, k)
			var d: Quaternion = r0.inverse() * q
			if d.w < 0.0:
				d = -d
			# giro sobre el eje del pie (se tuerce de lado) casi nada; doblez del tobillo hasta maxA
			var tw := Quaternion(0.0, d.y, 0.0, d.w)
			if tw.length() < 0.0001:
				tw = Quaternion.IDENTITY
			tw = tw.normalized()
			var sw: Quaternion = d * tw.inverse()
			var aT := tw.get_angle()
			var maxT := deg_to_rad(10.0)
			if aT > maxT:
				tw = Quaternion.IDENTITY.slerp(tw, maxT / aT)
			var aS := sw.get_angle()
			if aS > maxA:
				sw = Quaternion.IDENTITY.slerp(sw, maxA / aS)
			if OS.get_environment("PIESDBG") != "":
				printerr("PIE ", a.resource_name, " ", nb, " ", k, " tw ", snappedf(rad_to_deg(aT), 1), " sw ", snappedf(rad_to_deg(aS), 1))
			a.track_set_key_value(t, k, r0 * (sw * tw))


## Que el final del ciclo empalme con el inicio: la diferencia se reparte a lo largo de todo el ciclo
func _cerrar_ciclo(a: Animation, t: int) -> void:
	var n := a.track_get_key_count(t)
	if n < 4:
		return
	var L := a.track_get_key_time(t, n - 1)
	if L <= 0.0:
		return
	var v0 = a.track_get_key_value(t, 0)
	var vU = a.track_get_key_value(t, n - 1)
	var vP = a.track_get_key_value(t, n - 2)
	if v0 is Quaternion:
		# donde estaria el siguiente cuadro si siguiera igual
		var paso: Quaternion = (vP as Quaternion).inverse() * (vU as Quaternion)
		var sig: Quaternion = (vU as Quaternion) * paso
		var dif: Quaternion = sig.inverse() * (v0 as Quaternion)
		for k in n:
			var f := a.track_get_key_time(t, k) / (L + (L / float(n - 1)))
			a.track_set_key_value(t, k, (a.track_get_key_value(t, k) as Quaternion) * Quaternion.IDENTITY.slerp(dif, f))
	elif v0 is Vector3:
		var sig3: Vector3 = vU + (vU - vP)
		var dif3: Vector3 = v0 - sig3
		for k in n:
			var f3 := a.track_get_key_time(t, k) / (L + (L / float(n - 1)))
			a.track_set_key_value(t, k, a.track_get_key_value(t, k) + dif3 * f3)


func _pasos_guardia() -> void:
	if not ResourceLoader.exists("res://assets/models/c2/guardia_pasos.res"):
		return
	var ref := ap.get_animation("L_Guardia")
	var pre := str(ref.track_get_path(0)).get_slice(":", 0)
	if _gw == null or not _gw.has_meta("pre") or _gw.get_meta("pre") != pre:
		var src: AnimationLibrary = load("res://assets/models/c2/guardia_pasos.res")
		_gw = AnimationLibrary.new()
		for n in src.get_animation_list():
			var a: Animation = src.get_animation(n).duplicate(true)
			for i in a.get_track_count():
				a.track_set_path(i, NodePath(pre + ":" + str(a.track_get_path(i)).get_slice(":", 1)))
			a.loop_mode = Animation.LOOP_NONE if str(n).begins_with("GD_") else Animation.LOOP_LINEAR
			_gw.add_animation(n, a)
		_gw.set_meta("pre", pre)
	ap.add_animation_library("gw", _gw)


## En reposo el brazo izquierdo iba doblado sin hacer nada: se deja colgando suelto,
## con el codo apenas doblado y el leve balanceo de la respiracion del clip original
func _relajar_izq(clip: String) -> void:
	if not ap.has_animation(clip):
		return
	var a := ap.get_animation(clip)
	if a.has_meta("izq_relajada"):
		return
	a.set_meta("izq_relajada", true)
	var iS := skel.find_bone(_hueso("LeftShoulder"))
	var iA := skel.find_bone(_hueso("LeftArm"))
	var iF := skel.find_bone(_hueso("LeftForeArm"))
	var iH := skel.find_bone(_hueso("LeftHand"))
	var iL := skel.find_bone(_hueso("LeftUpLeg"))
	var iR := skel.find_bone(_hueso("RightUpLeg"))
	if iA < 0 or iF < 0 or iH < 0 or iL < 0 or iR < 0:
		return
	var pre := str(a.track_get_path(0)).get_slice(":", 0)
	var tA := a.find_track(NodePath(pre + ":" + skel.get_bone_name(iA)), Animation.TYPE_ROTATION_3D)
	var tF := a.find_track(NodePath(pre + ":" + skel.get_bone_name(iF)), Animation.TYPE_ROTATION_3D)
	if tA < 0 or tF < 0:
		return
	var pose := func(t: float) -> void:
		ap.play(clip, 0.0)
		ap.seek(t, true)
		skel.force_update_all_bone_transforms()
	var gp := func(i: int) -> Transform3D:
		return skel.get_bone_global_pose(i)
	# direccion media del brazo en el clip, para conservar solo su balanceo
	var media := Vector3.ZERO
	var dirs := []
	for k in a.track_get_key_count(tA):
		pose.call(a.track_get_key_time(tA, k))
		var d: Vector3 = ((gp.call(iF) as Transform3D).origin - (gp.call(iA) as Transform3D).origin).normalized()
		dirs.append(d)
		media += d
	media = media / maxf(1.0, dirs.size())
	for k in a.track_get_key_count(tA):
		pose.call(a.track_get_key_time(tA, k))
		var gA: Transform3D = gp.call(iA)
		var gF: Transform3D = gp.call(iF)
		var par: Transform3D = gp.call(skel.get_bone_parent(iA))
		var up := Vector3.UP
		var lado: Vector3 = ((gp.call(iL) as Transform3D).origin - (gp.call(iR) as Transform3D).origin)
		lado.y = 0.0
		lado = lado.normalized()
		var fw := lado.cross(up).normalized()
		var D1 := (-up * 0.95 + lado * 0.2 + fw * 0.06 + ((dirs[k] as Vector3) - media) * 0.6).normalized()
		var cur := (gF.origin - gA.origin).normalized()
		var nb := Basis(Quaternion(cur, D1)) * gA.basis.orthonormalized()
		a.track_set_key_value(tA, k, (par.basis.orthonormalized().inverse() * nb).get_rotation_quaternion())
	for k in a.track_get_key_count(tF):
		pose.call(a.track_get_key_time(tF, k))
		var gA2: Transform3D = gp.call(iA)
		var gF2: Transform3D = gp.call(iF)
		var gH2: Transform3D = gp.call(iH)
		var lado2: Vector3 = ((gp.call(iL) as Transform3D).origin - (gp.call(iR) as Transform3D).origin)
		lado2.y = 0.0
		lado2 = lado2.normalized()
		var fw2 := lado2.cross(Vector3.UP).normalized()
		var d1 := (gF2.origin - gA2.origin).normalized()
		var D2 := (d1 * cos(deg_to_rad(16.0)) + fw2 * sin(deg_to_rad(16.0))).normalized()
		var cur2 := (gH2.origin - gF2.origin).normalized()
		var nf := Basis(Quaternion(cur2, D2)) * gF2.basis.orthonormalized()
		a.track_set_key_value(tF, k, (gA2.basis.orthonormalized().inverse() * nf).get_rotation_quaternion())
	ap.stop()


## Al caminar la espada giraba, la muñeca se doblaba y el brazo izquierdo quedaba raro:
## la derecha lleva la espada firme al costado (la muñeca como en reposo) y la izquierda cuelga suelta;
## los dos brazos se balancean al ritmo de las piernas, contrarios a la pierna de su lado
func _brazos_paso(clip: String) -> void:
	if not ap.has_animation(clip) or not ap.has_animation("Aire_M_Reposo"):
		return
	var a := ap.get_animation(clip)
	if a.has_meta("brazos_paso"):
		return
	a.set_meta("brazos_paso", true)
	var B := {}
	for n in ["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "RightUpLeg", "RightLeg"]:
		B[n] = skel.find_bone(_hueso(n))
		if B[n] < 0:
			return
	var pre := str(a.track_get_path(0)).get_slice(":", 0)
	var tr := func(an: Animation, n: String) -> int:
		return an.find_track(NodePath(pre + ":" + skel.get_bone_name(B[n])), Animation.TYPE_ROTATION_3D)
	var pose := func(t: float) -> void:
		ap.play(clip, 0.0)
		ap.seek(t, true)
		skel.force_update_all_bone_transforms()
	var gp := func(i: int) -> Transform3D:
		return skel.get_bone_global_pose(i)
	var mc := a.has_meta("mocap")
	# en los clips de captura real: torso menos encorvado y cabeza firme; brazo libre con vaiven propio
	var corre := clip.contains("Correr") or clip.contains("CJ_")
	var amp := 1.9 if corre else 1.0
	_enderezar(a, pre, pose, gp, 0.7 if not mc else (0.6 if corre else 0.5))
	var ejes := func() -> Array:
		var lado: Vector3 = (gp.call(B["LeftUpLeg"]) as Transform3D).origin - (gp.call(B["RightUpLeg"]) as Transform3D).origin
		lado.y = 0.0
		lado = lado.normalized()
		var fw := lado.cross(Vector3.UP).normalized()
		# vaiven: cuanto va adelante la rodilla izquierda (+1 adelante, -1 atras)
		var hl: Vector3 = (gp.call(B["LeftUpLeg"]) as Transform3D).origin
		var kl: Vector3 = (gp.call(B["LeftLeg"]) as Transform3D).origin
		var s := clampf((kl - hl).dot(fw) / maxf(0.01, (kl - hl).length()) / 0.45, -1.0, 1.0)
		return [lado, fw, s]
	# brazo y antebrazo hacia una direccion dada, conservando el giro del hueso
	var apuntar := func(an: Animation, nb: String, hijo: String, D: Vector3) -> void:
		var t := an.find_track(NodePath(pre + ":" + skel.get_bone_name(B[nb])), Animation.TYPE_ROTATION_3D)
		if t < 0:
			return
		for k in an.track_get_key_count(t):
			pose.call(an.track_get_key_time(t, k))
			var E: Array = ejes.call()
			var lado: Vector3 = E[0]
			var fw: Vector3 = E[1]
			var sw: float = E[2]
			var g: Transform3D = gp.call(B[nb])
			var gc: Transform3D = gp.call(B[hijo]) if hijo != "" else g
			var par: Transform3D = gp.call(skel.get_bone_parent(B[nb]))
			var d: Vector3 = (D as Vector3)
			var dd := Vector3.ZERO
			match nb:
				"LeftArm":
					dd = (-Vector3.UP * 0.95 + lado * 0.12 + fw * (0.02 - sw * 0.3 * amp)).normalized()
				"RightArm":
					dd = (-Vector3.UP * 0.95 - lado * (0.1 if corre else 0.22) + fw * (0.1 + sw * 0.32 * amp)).normalized()
				"LeftForeArm":
					var up1: Vector3 = ((gc.origin - g.origin).normalized())
					var ag := deg_to_rad(16.0 + maxf(0.0, -sw) * 18.0)
					dd = (up1 * cos(ag) + fw * sin(ag)).normalized()
				"RightForeArm":
					var up2: Vector3 = ((gc.origin - g.origin).normalized())
					var ag2 := deg_to_rad(38.0 + maxf(0.0, sw) * 12.0)
					dd = (up2 * cos(ag2) + fw * sin(ag2)).normalized()
			if d != Vector3.ZERO:
				dd = d
			var cur: Vector3
			if nb.ends_with("ForeArm"):
				var gh: Transform3D = gp.call(B[nb.replace("ForeArm", "Hand")])
				cur = (gh.origin - g.origin).normalized()
				# el antebrazo se dobla respecto al brazo: la direccion base es la del brazo
				var ga: Transform3D = gp.call(B[nb.replace("ForeArm", "Arm")])
				var up3: Vector3 = (g.origin - ga.origin).normalized()
				var ag3 := deg_to_rad((72.0 if corre else 38.0) + maxf(0.0, -sw) * 22.0) if nb.begins_with("Left") else deg_to_rad((68.0 if corre else 38.0) + maxf(0.0, sw) * 14.0)
				dd = (up3 * cos(ag3) + fw * sin(ag3)).normalized()
			else:
				cur = (gc.origin - g.origin).normalized()
			var nbas := Basis(Quaternion(cur, dd)) * g.basis.orthonormalized()
			an.track_set_key_value(t, k, (par.basis.orthonormalized().inverse() * nbas).get_rotation_quaternion())
	if mc or not _izq_mocap(a, pre, B, pose, gp, ejes):
		apuntar.call(a, "LeftArm", "LeftForeArm", Vector3.ZERO)
		apuntar.call(a, "LeftForeArm", "", Vector3.ZERO)
	# brazo derecho: la misma postura del reposo respecto al pecho (espada firme, muñeca recta),
	# solo con el vaiven del paso desde el hombro
	var iC := skel.find_bone(_hueso("Spine2"))
	if iC < 0:
		ap.stop()
		return
	ap.play("Aire_M_Reposo", 0.0)
	ap.seek(0.0, true)
	skel.force_update_all_bone_transforms()
	var relA: Basis = (gp.call(iC) as Transform3D).basis.orthonormalized().inverse() * (gp.call(B["RightArm"]) as Transform3D).basis.orthonormalized()
	var locF: Quaternion = skel.get_bone_pose_rotation(B["RightForeArm"])
	var locH: Quaternion = skel.get_bone_pose_rotation(B["RightHand"])
	# hombro derecho como en reposo (respecto al pecho): no se sube ni se va adelante al correr
	var iRS := skel.find_bone(_hueso("RightShoulder"))
	if iRS >= 0:
		var locS: Quaternion = skel.get_bone_pose_rotation(iRS)
		var pS := NodePath(pre + ":" + skel.get_bone_name(iRS))
		var tS2 := a.find_track(pS, Animation.TYPE_ROTATION_3D)
		if tS2 < 0:
			tS2 = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(tS2, pS)
		while a.track_get_key_count(tS2) > 0:
			a.track_remove_key(tS2, 0)
		a.rotation_track_insert_key(tS2, 0.0, locS)
		a.rotation_track_insert_key(tS2, a.length, locS)
		skel.force_update_all_bone_transforms()
	# muñeca izquierda recta, alineada con el antebrazo (como en reposo): ya no se gira raro
	var tHL: int = tr.call(a, "LeftHand")
	var iMid := skel.find_bone(_hueso("LeftHandMiddle1"))
	var iIdx := skel.find_bone(_hueso("LeftHandIndex1"))
	var iMen := skel.find_bone(_hueso("LeftHandPinky1"))
	if tHL >= 0 and iMid >= 0:
		for k in a.track_get_key_count(tHL):
			pose.call(a.track_get_key_time(tHL, k))
			var gFL: Transform3D = gp.call(B["LeftForeArm"])
			var gHL: Transform3D = gp.call(B["LeftHand"])
			var gM: Transform3D = gp.call(iMid)
			var dF := (gHL.origin - gFL.origin).normalized()
			var dH := (gM.origin - gHL.origin).normalized()
			var nH := Basis(Quaternion(dH, dF)) * gHL.basis.orthonormalized()
			# palma hacia el muslo: el pulgar mira adelante
			if iIdx >= 0 and iMen >= 0:
				var E2: Array = ejes.call()
				var fw3: Vector3 = E2[1]
				var q0 := Quaternion(dH, dF)
				var ip: Vector3 = q0 * ((gp.call(iIdx) as Transform3D).origin - (gp.call(iMen) as Transform3D).origin)
				ip = (ip - dF * ip.dot(dF)).normalized()
				var obj := (fw3 - dF * fw3.dot(dF)).normalized()
				if ip.length() > 0.1 and obj.length() > 0.1:
					var ang := ip.signed_angle_to(obj, dF)
					nH = Basis(dF, ang) * nH
			a.track_set_key_value(tHL, k, (gFL.basis.orthonormalized().inverse() * nH).get_rotation_quaternion())
	ap.play("Aire_M_Reposo", 0.0)
	ap.seek(0.0, true)
	skel.force_update_all_bone_transforms()
	var tA: int = tr.call(a, "RightArm")
	if corre:
		# al correr el brazo de la espada va pegado al cuerpo y se balancea con el paso
		for pair in [["RightForeArm", locF], ["RightHand", locH]]:
			var t3: int = tr.call(a, pair[0])
			if t3 >= 0:
				for k in a.track_get_key_count(t3):
					a.track_set_key_value(t3, k, pair[1])
		apuntar.call(a, "RightArm", "RightForeArm", Vector3.ZERO)
		apuntar.call(a, "RightForeArm", "", Vector3.ZERO)
		tA = -1
	if tA >= 0:
		for k in a.track_get_key_count(tA):
			pose.call(a.track_get_key_time(tA, k))
			var E: Array = ejes.call()
			var lado: Vector3 = E[0]
			var sw: float = E[2]
			var gC: Transform3D = gp.call(iC)
			var par: Transform3D = gp.call(skel.get_bone_parent(B["RightArm"]))
			var nA := Basis(Quaternion(lado, deg_to_rad(-sw * 18.0))) * (gC.basis.orthonormalized() * relA)
			a.track_set_key_value(tA, k, (par.basis.orthonormalized().inverse() * nA).get_rotation_quaternion())
	for pair in ([["RightHand", locH]] if corre else [["RightForeArm", locF], ["RightHand", locH]]):
		var t2: int = tr.call(a, pair[0])
		if t2 >= 0:
			for k in a.track_get_key_count(t2):
				a.track_set_key_value(t2, k, pair[1])
	if not mc:
		_izq_guardia(a, pre, B, iC, pose, gp)
	ap.stop()


## Brazo izquierdo en guardia al caminar: la misma postura del brazo izquierdo de la guardia de combate
## (codo doblado, puño frente al pecho), respecto al pecho para que acompañe el torso
func _izq_guardia(a: Animation, pre: String, B: Dictionary, iC: int, pose: Callable, gp: Callable) -> void:
	var g := "Aire_M_Guardia"
	if not ap.has_animation(g):
		return
	ap.play(g, 0.0)
	ap.seek(0.0, true)
	skel.force_update_all_bone_transforms()
	var relA: Basis = (gp.call(iC) as Transform3D).basis.orthonormalized().inverse() * (gp.call(B["LeftArm"]) as Transform3D).basis.orthonormalized()
	var iFA: int = B["LeftForeArm"]
	var iH: int = B["LeftHand"]
	var locF0: Quaternion = skel.get_bone_pose_rotation(iFA)
	var locH0: Quaternion = skel.get_bone_pose_rotation(iH)
	# puño cerrado: cada falange se dobla hacia la palma
	var gH: Transform3D = gp.call(iH)
	var bm := skel.find_bone(_hueso("LeftHandMiddle1"))
	var bi := skel.find_bone(_hueso("LeftHandIndex1"))
	var bp := skel.find_bone(_hueso("LeftHandPinky1"))
	var dedos := {}
	if bm >= 0 and bi >= 0 and bp >= 0:
		var dH := ((gp.call(bm) as Transform3D).origin - gH.origin).normalized()
		var sd := ((gp.call(bi) as Transform3D).origin - (gp.call(bp) as Transform3D).origin).normalized()
		var pn := dH.cross(sd).normalized()
		var bm3 := skel.find_bone(_hueso("LeftHandMiddle3"))
		if bm3 >= 0 and ((gp.call(bm3) as Transform3D).origin - (gp.call(bm) as Transform3D).origin).dot(pn) < 0.0:
			pn = -pn
		for dedo in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
			var angs := [34.0, 44.0, 30.0] if dedo != "Thumb" else [6.0, 16.0, 18.0]
			for j in 3:
				var b := skel.find_bone(_hueso("LeftHand%s%d" % [dedo, j + 1]))
				var bh := skel.find_bone(_hueso("LeftHand%s%d" % [dedo, j + 2]))
				if b < 0:
					continue
				skel.force_update_all_bone_transforms()
				var gb: Transform3D = gp.call(b)
				var d: Vector3 = ((gp.call(bh) as Transform3D).origin - gb.origin).normalized() if bh >= 0 else (gb.basis * skel.get_bone_rest(b).origin).normalized()
				if bh < 0:
					var par0: Transform3D = gp.call(skel.get_bone_parent(b))
					d = (gb.origin - par0.origin).normalized()
				var objetivo := pn if dedo != "Thumb" else (pn * 0.6 + sd * -0.4).normalized()
				var ax := d.cross(objetivo)
				if ax.length() < 0.001:
					continue
				var nb := Basis(ax.normalized(), deg_to_rad(float(angs[j]))) * gb.basis.orthonormalized()
				var pg: Transform3D = gp.call(skel.get_bone_parent(b))
				var lq := (pg.basis.orthonormalized().inverse() * nb).get_rotation_quaternion()
				skel.set_bone_pose_rotation(b, lq)
				dedos[b] = lq
	var tA := a.find_track(NodePath(pre + ":" + skel.get_bone_name(B["LeftArm"])), Animation.TYPE_ROTATION_3D)
	if tA < 0:
		return
	var offH := skel.get_bone_rest(iH).origin.normalized()
	var datos := []
	for k in a.track_get_key_count(tA):
		var t := a.track_get_key_time(tA, k)
		pose.call(t)
		var gC: Transform3D = gp.call(iC)
		var par: Transform3D = gp.call(skel.get_bone_parent(B["LeftArm"]))
		var lado: Vector3 = (gp.call(B["LeftUpLeg"]) as Transform3D).origin - (gp.call(B["RightUpLeg"]) as Transform3D).origin
		lado.y = 0.0
		lado = lado.normalized()
		var fw := lado.cross(Vector3.UP).normalized()
		var bA: Basis = gC.basis.orthonormalized() * relA
		# estilo souls: brazo al costado algo adelantado, balanceo corto contrario a la pierna izquierda
		var sw := 0.0
		var cad: Vector3 = ((gp.call(B["LeftUpLeg"]) as Transform3D).origin + (gp.call(B["RightUpLeg"]) as Transform3D).origin) * 0.5
		sw = clampf(((gp.call(B["LeftLeg"]) as Transform3D).origin - cad).dot(fw) / 0.2, -1.0, 1.0)
		var D1 := (-Vector3.UP * 0.93 + fw * (0.06 - sw * 0.2) + lado * 0.12).normalized()
		var dA := (bA * skel.get_bone_rest(iFA).origin.normalized()).normalized()
		bA = Basis(Quaternion(dA, D1)) * bA
		# codo apenas doblado hacia adelante
		var bF: Basis = bA * Basis(locF0)
		var dF := (bF * offH).normalized()
		var D2 := (D1 * cos(deg_to_rad(15.0)) + fw * sin(deg_to_rad(15.0))).normalized()
		bF = Basis(Quaternion(dF, D2)) * bF
		# muñeca recta con el antebrazo
		var bH: Basis = bF * Basis(locH0)
		var dHh: Vector3 = (bH * skel.get_bone_rest(bm).origin.normalized()).normalized() if bm >= 0 else D2
		bH = Basis(Quaternion(dHh, D2)) * bH
		datos.append([t, (par.basis.orthonormalized().inverse() * bA).get_rotation_quaternion(), (bA.inverse() * bF).get_rotation_quaternion(), (bF.inverse() * bH).get_rotation_quaternion()])
	for k in datos.size():
		a.track_set_key_value(tA, k, datos[k][1])
	for pair in [[iFA, 2], [iH, 3]]:
		var path := NodePath(pre + ":" + skel.get_bone_name(pair[0]))
		var ti := a.find_track(path, Animation.TYPE_ROTATION_3D)
		if ti < 0:
			ti = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(ti, path)
		while a.track_get_key_count(ti) > 0:
			a.track_remove_key(ti, 0)
		for d in datos:
			a.rotation_track_insert_key(ti, float(d[0]), d[pair[1]])
	for b in dedos:
		var path2 := NodePath(pre + ":" + skel.get_bone_name(b))
		var t2 := a.find_track(path2, Animation.TYPE_ROTATION_3D)
		if t2 < 0:
			t2 = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t2, path2)
		while a.track_get_key_count(t2) > 0:
			a.track_remove_key(t2, 0)
		a.rotation_track_insert_key(t2, 0.0, dedos[b])

## Brazo izquierdo al caminar sacado de una caminata real (captura de movimiento del pack de hacha):
## el brazo tiene la misma orientacion en el mundo que en la captura (no se inclina con el torso agachado),
## y antebrazo, muñeca y dedos copian la captura; la fase se alinea con la pierna izquierda
func _izq_mocap(a: Animation, pre: String, B: Dictionary, pose: Callable, gp: Callable, ejes: Callable) -> bool:
	var src := "res://assets/models/mx_loco_axe.glb"
	if not ResourceLoader.exists(src):
		return false
	var mc := AnimRetarget.retarget(src, "lWalk", skel, pre, true, false, true)
	if mc == null:
		return false
	var lib := AnimationLibrary.new()
	lib.add_animation("w", mc)
	ap.add_animation_library("tmpizq", lib)
	var clip := ""
	for n in ap.get_animation_list():
		if ap.get_animation(n) == a:
			clip = str(n)
	var La := a.length
	var Lm := mc.length
	# fase: momento en que la rodilla izquierda va mas adelante, en cada animacion
	var pico := func(nombre: String, L: float) -> float:
		var best := -9.0
		var bt := 0.0
		for i in 40:
			var t := L * i / 40.0
			ap.play(nombre, 0.0)
			ap.seek(t, true)
			skel.force_update_all_bone_transforms()
			var E: Array = ejes.call()
			if float(E[2]) > best:
				best = float(E[2])
				bt = t
		return bt
	var pa: float = pico.call(clip, La)
	var pm: float = pico.call("tmpizq/w", Lm)
	var hijos := []
	for i in skel.get_bone_count():
		var n := AnimRetarget.norm(skel.get_bone_name(i))
		if n.begins_with("LeftForeArm") or n.begins_with("LeftHand"):
			hijos.append(i)
	# dedos relajados como en reposo (los de la captura quedaban como garra)
	ap.play("Aire_M_Reposo", 0.0)
	ap.seek(0.0, true)
	skel.force_update_all_bone_transforms()
	var dedos := {}
	for i in hijos:
		var n2 := AnimRetarget.norm(skel.get_bone_name(i))
		if n2.begins_with("LeftHand") and n2 != "LeftHand":
			dedos[i] = skel.get_bone_pose_rotation(i)
	var tA := a.find_track(NodePath(pre + ":" + skel.get_bone_name(B["LeftArm"])), Animation.TYPE_ROTATION_3D)
	if tA < 0:
		ap.remove_animation_library("tmpizq")
		return false
	var tiempos := []
	for k in a.track_get_key_count(tA):
		tiempos.append(a.track_get_key_time(tA, k))
	var datos := []
	for t in tiempos:
		var tm := fposmod((float(t) - pa) / La * Lm + pm, Lm)
		ap.play("tmpizq/w", 0.0)
		ap.seek(tm, true)
		skel.force_update_all_bone_transforms()
		var loc := {}
		for i in hijos:
			var q: Quaternion = skel.get_bone_pose_rotation(i)
			# dedos a medio cerrar: mitad captura, mitad reposo (ni garra ni mano muerta)
			loc[i] = (dedos[i] as Quaternion).slerp(q, 0.55) if dedos.has(i) else q
		datos.append([(gp.call(B["LeftArm"]) as Transform3D).basis.orthonormalized(), loc])
	# balanceo mas amplio: se exagera el vaiven del brazo y del antebrazo respecto a su postura media
	var amp := func(qs: Array, f: float) -> Array:
		var m := qs[0] as Quaternion
		var acc := Vector4.ZERO
		for q in qs:
			var qq: Quaternion = q
			if qq.dot(m) < 0.0:
				qq = -qq
			acc += Vector4(qq.x, qq.y, qq.z, qq.w)
		acc = acc.normalized()
		var media := Quaternion(acc.x, acc.y, acc.z, acc.w)
		var out := []
		for q in qs:
			var d: Quaternion = media.inverse() * (q as Quaternion)
			if d.w < 0.0:
				d = -d
			var ang := d.get_angle()
			var ax := d.get_axis() if ang > 0.0001 else Vector3.UP
			out.append(media * Quaternion(ax, ang * f))
		return out
	var qa := []
	for d in datos:
		qa.append((d[0] as Basis).get_rotation_quaternion())
	qa = amp.call(qa, 0.0)
	var iFA := B["LeftForeArm"] as int
	var qf := []
	for d in datos:
		qf.append(d[1][iFA])
	qf = amp.call(qf, 0.0)
	for k in datos.size():
		datos[k][0] = Basis(qa[k] as Quaternion)
		datos[k][1][iFA] = qf[k]
	# postura natural: el brazo baja recto desde el hombro (no hacia atras), el codo apenas
	# doblado hacia adelante; asi no parece roto
	var offF := skel.get_bone_rest(iFA).origin.normalized()
	var offH := skel.get_bone_rest(B["LeftHand"]).origin.normalized()
	pose.call(float(tiempos[0]))
	var E0: Array = ejes.call()
	var lado0: Vector3 = E0[0]
	var fw0: Vector3 = E0[1]
	var D1 := (-Vector3.UP * 0.97 + lado0 * 0.14 + fw0 * 0.04).normalized()
	var D2 := (D1 * cos(deg_to_rad(24.0)) + fw0 * sin(deg_to_rad(24.0))).normalized()
	for k in datos.size():
		var bA: Basis = datos[k][0]
		var dA := (bA * offF).normalized()
		bA = Basis(Quaternion(dA, D1)) * bA
		datos[k][0] = bA
		var bF: Basis = bA * Basis(datos[k][1][iFA] as Quaternion)
		var dF := (bF * offH).normalized()
		bF = Basis(Quaternion(dF, D2)) * bF
		datos[k][1][iFA] = (bA.inverse() * bF).get_rotation_quaternion()
	for k in tiempos.size():
		pose.call(float(tiempos[k]))
		var par: Transform3D = gp.call(skel.get_bone_parent(B["LeftArm"]))
		# un poco hacia afuera, para que la mano no se cruce delante del cuerpo
		var E3: Array = ejes.call()
		var lado3: Vector3 = E3[0]
		var abre := Basis()
		a.track_set_key_value(tA, k, (par.basis.orthonormalized().inverse() * (abre * (datos[k][0] as Basis))).get_rotation_quaternion())
	for i in hijos:
		var path := NodePath(pre + ":" + skel.get_bone_name(i))
		var ti := a.find_track(path, Animation.TYPE_ROTATION_3D)
		if ti < 0:
			ti = a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(ti, path)
		else:
			while a.track_get_key_count(ti) > 0:
				a.track_remove_key(ti, 0)
		for k in tiempos.size():
			a.rotation_track_insert_key(ti, float(tiempos[k]), datos[k][1][i])
	ap.remove_animation_library("tmpizq")
	a.set_meta("izq_mocap", true)
	return true


## Endereza el torso: el pecho se lleva hacia la vertical (fraccion f) y la cabeza conserva su mirada
func _enderezar(a: Animation, pre: String, pose: Callable, gp: Callable, f: float) -> void:
	var iS := skel.find_bone(_hueso("Spine"))
	var iN := skel.find_bone(_hueso("Neck"))
	var iHd := skel.find_bone(_hueso("Head"))
	if iS < 0 or iN < 0 or iHd < 0:
		return
	var tS := a.find_track(NodePath(pre + ":" + skel.get_bone_name(iS)), Animation.TYPE_ROTATION_3D)
	if tS < 0:
		return
	var datos := []
	for k in a.track_get_key_count(tS):
		var t := a.track_get_key_time(tS, k)
		pose.call(t)
		var gS: Transform3D = gp.call(iS)
		var gHd: Transform3D = gp.call(iHd)
		var d := ((gp.call(iN) as Transform3D).origin - gS.origin).normalized()
		var obj := d.lerp(Vector3.UP, f).normalized()
		var nS := Basis(Quaternion(d, obj)) * gS.basis.orthonormalized()
		var par: Transform3D = gp.call(skel.get_bone_parent(iS))
		var lqS := (par.basis.orthonormalized().inverse() * nS).get_rotation_quaternion()
		skel.set_bone_pose_rotation(iS, lqS)
		skel.force_update_all_bone_transforms()
		var parH: Transform3D = gp.call(skel.get_bone_parent(iHd))
		var uH := (gHd.basis.orthonormalized() * skel.get_bone_rest(iHd).origin.normalized()).normalized()
		if skel.get_bone_rest(iHd).origin.length() < 0.001:
			uH = d
		var bHd := Basis(Quaternion(uH, uH.lerp(Vector3.UP, 0.8).normalized())) * gHd.basis.orthonormalized()
		var lqH := (parH.basis.orthonormalized().inverse() * bHd).get_rotation_quaternion()
		datos.append([t, lqS, lqH])
	for k in datos.size():
		a.track_set_key_value(tS, k, datos[k][1])
	var path := NodePath(pre + ":" + skel.get_bone_name(iHd))
	var tH := a.find_track(path, Animation.TYPE_ROTATION_3D)
	if tH < 0:
		tH = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(tH, path)
	while a.track_get_key_count(tH) > 0:
		a.track_remove_key(tH, 0)
	for d2 in datos:
		a.rotation_track_insert_key(tH, float(d2[0]), d2[2])

## ---------- Guardia anatomica ----------
## Postura de combate: piernas separadas de costado con las rodillas flexionadas, el lado de la espada adelante,
## la espada con la punta hacia el rival y la muñeca recta, y la mano libre activa delante del cuerpo.
const GUARDIA_CLIPS := ["Aire_M_Guardia", "Aire_M_Adelante", "Aire_M_Atras", "Aire_M_Izq", "Aire_M_Der", "gw/CJ_Atras", "gw/CJ_Adelante", "gw/CJ_Izq", "gw/CJ_Der"]

## transformacion de un nodo hijo al espacio del modelo (sirve aunque el modelo aun no este en la escena)
func _xf_modelo(n: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var x: Node = n
	while x != null and x != self:
		if x is Node3D:
			t = (x as Node3D).transform * t
		x = x.get_parent()
	return t


## pose global de un hueso calculada a mano (espacio del esqueleto)
func _fk(i: int) -> Transform3D:
	var t := Transform3D.IDENTITY
	var x := i
	while x >= 0:
		var l := Transform3D(Basis(skel.get_bone_pose_rotation(x)).scaled(skel.get_bone_pose_scale(x)), skel.get_bone_pose_position(x))
		t = l * t
		x = skel.get_bone_parent(x)
	return t


## pone el esqueleto en la pose de un clip en el tiempo t, leyendo las pistas directo
func _poner_pose(a: Animation, t: float) -> void:
	skel.reset_bone_poses()
	for tr in a.get_track_count():
		var bn := str(a.track_get_path(tr)).get_slice(":", 1)
		var i := skel.find_bone(bn)
		if i < 0:
			continue
		match a.track_get_type(tr):
			Animation.TYPE_ROTATION_3D:
				skel.set_bone_pose_rotation(i, a.rotation_track_interpolate(tr, t))
			Animation.TYPE_POSITION_3D:
				skel.set_bone_pose_position(i, a.position_track_interpolate(tr, t))
	skel.force_update_all_bone_transforms()


## codo (o rodilla) de una cadena de dos huesos: hombro S, mano H, largos L1 y L2, hacia donde se dobla (polo)
func _codo(S: Vector3, H: Vector3, L1: float, L2: float, polo: Vector3) -> Vector3:
	var d := H - S
	var D := clampf(d.length(), 0.001, (L1 + L2) * 0.999)
	var dn := d.normalized()
	var a := (L1 * L1 - L2 * L2 + D * D) / (2.0 * D)
	var h := sqrt(maxf(0.0, L1 * L1 - a * a))
	var pp := (polo - dn * polo.dot(dn))
	if pp.length() < 0.0001:
		pp = Vector3.UP.cross(dn)
	return S + dn * a + pp.normalized() * h


## direccion de la hoja en el espacio de la mano (desde el agarre hacia la punta)
func _hoja_local() -> Vector3:
	var best := Vector3(0, 0, 0.9)
	var bd := -1.0
	for mi in sw.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		var t := Transform3D.IDENTITY
		var x: Node = mi
		while x != null and x != hold:
			if x is Node3D:
				t = (x as Node3D).transform * t
			x = x.get_parent()
		for sf in mesh.get_surface_count():
			var V: PackedVector3Array = mesh.surface_get_arrays(sf)[Mesh.ARRAY_VERTEX]
			var st := maxi(1, V.size() / 3000)
			for i in range(0, V.size(), st):
				var q: Vector3 = t * V[i]
				if q.length_squared() > bd:
					bd = q.length_squared()
					best = q
	return (hold.transform.basis * best).normalized()


func _guardia_combate() -> void:
	if not ap.has_animation("Aire_M_Guardia") or ap.get_animation("Aire_M_Guardia").has_meta("guardia_anat"):
		return
	_piernas_guardia("Aire_M_Guardia")
	for c in GUARDIA_CLIPS:
		if ap.has_animation(c):
			_brazos_guardia(c)
	ap.get_animation("Aire_M_Guardia").set_meta("guardia_anat", true)


## piernas en postura de combate para la guardia quieta
func _piernas_guardia(clip: String) -> void:
	var a := ap.get_animation(clip)
	var pre := str(a.track_get_path(0)).get_slice(":", 0)
	var SK := _xf_modelo(skel)
	var gm := func(i: int) -> Transform3D:
		return SK * _fk(i) if i >= 0 else SK
	var B := {}
	for n in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]:
		B[n] = skel.find_bone(_hueso(n))
		if B[n] < 0:
			return
	var girar := func(i: int, R: Basis) -> void:
		var g: Transform3D = gm.call(i)
		var par: Transform3D = gm.call(skel.get_bone_parent(i))
		skel.set_bone_pose_rotation(i, (par.basis.orthonormalized().inverse() * (R * g.basis.orthonormalized())).get_rotation_quaternion())
		skel.force_update_all_bone_transforms()
	var apuntar := func(i: int, hijo: int, hacia: Vector3) -> void:
		var g: Transform3D = gm.call(i)
		var d0: Vector3 = ((gm.call(hijo) as Transform3D).origin - g.origin).normalized()
		var d1 := (hacia - g.origin).normalized()
		var ax := d0.cross(d1)
		if ax.length() > 0.0001:
			girar.call(i, Basis(ax.normalized(), d0.angle_to(d1)))
	var huesos := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
	var rot := {}
	for n in huesos:
		rot[n] = []
	var hpos := []
	var nk := int(ceil(a.length * 20.0)) + 1
	for k in nk:
		var t := minf(a.length, float(k) / 20.0)
		_poner_pose(a, t)
		var hip: Vector3 = (gm.call(B["Hips"]) as Transform3D).origin
		var c := Vector3(hip.x, 0, hip.z)
		var pieL0: Transform3D = gm.call(B["LeftFoot"])
		var pieR0: Transform3D = gm.call(B["RightFoot"])
		# pies: el derecho (lado de la espada) adelante mirando al rival, el izquierdo atras y abierto
		# altura del tobillo apoyado (como en el reposo del esqueleto), sin hundirse
		var yR := maxf(pieR0.origin.y, 0.1)
		var yL := maxf(pieL0.origin.y, 0.1)
		var TR := Transform3D(Basis(Vector3.UP, deg_to_rad(6.0)) * pieR0.basis.orthonormalized(), c + Vector3(-0.09, yR, 0.2))
		var TL := Transform3D(Basis(Vector3.UP, deg_to_rad(48.0)) * pieL0.basis.orthonormalized(), c + Vector3(0.13, yL, -0.19))
		# cadera baja y girada: el hombro derecho va adelante; el pecho y la cabeza vuelven a mirar al rival
		var hi: int = B["Hips"]
		var parH: Transform3D = gm.call(skel.get_bone_parent(hi))
		skel.set_bone_pose_position(hi, skel.get_bone_pose_position(hi) + parH.basis.inverse() * Vector3(0, -0.085, -0.02))
		skel.force_update_all_bone_transforms()
		girar.call(hi, Basis(Vector3.UP, deg_to_rad(24.0)))
		girar.call(B["Spine"], Basis(Vector3(1, 0, 0), deg_to_rad(4.0)) * Basis(Vector3.UP, deg_to_rad(-6.0)))
		girar.call(B["Spine2"], Basis(Vector3.UP, deg_to_rad(-6.0)))
		girar.call(B["Neck"], Basis(Vector3.UP, deg_to_rad(-6.0)))
		girar.call(B["Head"], Basis(Vector3.UP, deg_to_rad(-6.0)))
		for lado in [["Left", TL], ["Right", TR]]:
			var up_i: int = B[lado[0] + "UpLeg"]
			var lg_i: int = B[lado[0] + "Leg"]
			var ft_i: int = B[lado[0] + "Foot"]
			var S: Vector3 = (gm.call(up_i) as Transform3D).origin
			var K: Vector3 = (gm.call(lg_i) as Transform3D).origin
			var F: Vector3 = (gm.call(ft_i) as Transform3D).origin
			var T: Transform3D = lado[1]
			# la rodilla va hacia donde apuntan los dedos del pie
			var dedos := T.basis * (pieL0.basis.orthonormalized().inverse() * Vector3(0, 0, 1)) if lado[0] == "Left" else T.basis * (pieR0.basis.orthonormalized().inverse() * Vector3(0, 0, 1))
			dedos = Vector3(dedos.x, 0, dedos.z).normalized()
			# y un poco hacia afuera, para que no se junten las rodillas
			var afuera := Vector3(1, 0, 0) if lado[0] == "Left" else Vector3(-1, 0, 0)
			var E := _codo(S, T.origin, (K - S).length(), (F - K).length(), (dedos + afuera * 0.45 + Vector3(0, 0.15, 0)).normalized())
			apuntar.call(up_i, lg_i, E)
			apuntar.call(lg_i, ft_i, T.origin)
			var pf: Transform3D = gm.call(skel.get_bone_parent(ft_i))
			skel.set_bone_pose_rotation(ft_i, (pf.basis.orthonormalized().inverse() * T.basis).get_rotation_quaternion())
			skel.force_update_all_bone_transforms()
		for n in huesos:
			rot[n].append([t, skel.get_bone_pose_rotation(B[n])])
		hpos.append([t, skel.get_bone_pose_position(hi)])
	for n in huesos:
		_pista_rot(a, pre, skel.get_bone_name(B[n]), rot[n])
	var path := NodePath(pre + ":" + skel.get_bone_name(B["Hips"]))
	var tp := a.find_track(path, Animation.TYPE_POSITION_3D)
	if tp < 0:
		tp = a.add_track(Animation.TYPE_POSITION_3D)
		a.track_set_path(tp, path)
	while a.track_get_key_count(tp) > 0:
		a.track_remove_key(tp, 0)
	for d in hpos:
		a.position_track_insert_key(tp, float(d[0]), d[1])


## reemplaza las llaves de rotacion de un hueso en un clip
func _pista_rot(a: Animation, pre: String, bone: String, datos: Array) -> void:
	var path := NodePath(pre + ":" + bone)
	var tr := a.find_track(path, Animation.TYPE_ROTATION_3D)
	if tr < 0:
		tr = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(tr, path)
	while a.track_get_key_count(tr) > 0:
		a.track_remove_key(tr, 0)
	for d in datos:
		a.rotation_track_insert_key(tr, float(d[0]), d[1])


## brazos de la guardia: mano de la espada delante del pecho con la punta hacia el rival y la muñeca recta,
## mano libre activa delante del cuerpo
func _brazos_guardia(clip: String) -> void:
	var a := ap.get_animation(clip)
	var pre := str(a.track_get_path(0)).get_slice(":", 0)
	var SK := _xf_modelo(skel)
	var gm := func(i: int) -> Transform3D:
		return SK * _fk(i) if i >= 0 else SK
	var B := {}
	for n in ["LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"]:
		B[n] = skel.find_bone(_hueso(n))
		if B[n] < 0:
			return
	var poner := func(i: int, hijo: int, hacia: Vector3) -> void:
		var g: Transform3D = gm.call(i)
		var d0: Vector3 = ((gm.call(hijo) as Transform3D).origin - g.origin).normalized()
		var d1 := (hacia - g.origin).normalized()
		var gb := g.basis.orthonormalized()
		var ax := d0.cross(d1)
		if ax.length() > 0.0001:
			gb = Basis(ax.normalized(), d0.angle_to(d1)) * gb
		var par: Transform3D = gm.call(skel.get_bone_parent(i))
		skel.set_bone_pose_rotation(i, (par.basis.orthonormalized().inverse() * gb).get_rotation_quaternion())
		skel.force_update_all_bone_transforms()
	var rotar_a := func(i: int, actual: Vector3, quiero: Vector3) -> void:
		var g: Transform3D = gm.call(i)
		var gb := g.basis.orthonormalized()
		var ax := actual.cross(quiero)
		if ax.length() > 0.0001:
			gb = Basis(ax.normalized(), actual.angle_to(quiero)) * gb
		var par: Transform3D = gm.call(skel.get_bone_parent(i))
		skel.set_bone_pose_rotation(i, (par.basis.orthonormalized().inverse() * gb).get_rotation_quaternion())
		skel.force_update_all_bone_transforms()
	var hoja := _hoja_local()
	var fw := Vector3(0, 0, 1)
	var izq := Vector3(1, 0, 0)
	var up := Vector3.UP
	var datos := {}
	for n in B:
		datos[n] = []
	var nk := int(ceil(a.length * 20.0)) + 1
	for k in nk:
		var t := minf(a.length, float(k) / 20.0)
		_poner_pose(a, t)
		var SR: Vector3 = (gm.call(B["RightArm"]) as Transform3D).origin
		var SL: Vector3 = (gm.call(B["LeftArm"]) as Transform3D).origin
		var mid := (SR + SL) * 0.5
		var cx := Vector3(mid.x, 0, mid.z)
		# brazo de la espada
		var H := cx + fw * 0.4 - izq * 0.07 + up * (SR.y - 0.36)
		var ER: Vector3 = (gm.call(B["RightForeArm"]) as Transform3D).origin
		var HR: Vector3 = (gm.call(B["RightHand"]) as Transform3D).origin
		var E := _codo(SR, H, (ER - SR).length(), (HR - ER).length(), (-up * 0.8 - izq * 0.55 - fw * 0.2).normalized())
		poner.call(B["RightArm"], B["RightForeArm"], E)
		poner.call(B["RightForeArm"], B["RightHand"], H)
		# la hoja apunta al rival, un poco hacia arriba
		var d1 := (fw * 0.82 + up * 0.5 + izq * 0.12).normalized()
		var gh: Transform3D = gm.call(B["RightHand"])
		var actual := (SK.basis * (_fk(B["RightHand"]).basis.orthonormalized() * hoja)).normalized()
		rotar_a.call(B["RightHand"], actual, d1)
		# mano libre
		var HL := cx + fw * 0.3 + izq * 0.1 + up * (SL.y - 0.24)
		var EL0: Vector3 = (gm.call(B["LeftForeArm"]) as Transform3D).origin
		var HL0: Vector3 = (gm.call(B["LeftHand"]) as Transform3D).origin
		var EL := _codo(SL, HL, (EL0 - SL).length(), (HL0 - EL0).length(), (-up * 0.8 + izq * 0.55 - fw * 0.2).normalized())
		poner.call(B["LeftArm"], B["LeftForeArm"], EL)
		poner.call(B["LeftForeArm"], B["LeftHand"], HL)
		# muñeca recta: los dedos siguen la linea del antebrazo, apenas hacia arriba
		var ghl: Transform3D = gm.call(B["LeftHand"])
		var ante := (HL - EL).normalized()
		rotar_a.call(B["LeftHand"], ghl.basis.orthonormalized().y.normalized(), (ante + up * 0.15).normalized())
		for n in B:
			datos[n].append([t, skel.get_bone_pose_rotation(B[n])])
	for n in B:
		_pista_rot(a, pre, skel.get_bone_name(B[n]), datos[n])


## ---------- Dashes ----------
## Se arman a partir de los pasos en guardia (pies reales y la guardia nueva) con impulso, inclinacion hacia donde va,
## frenado al final y los pies fijos en el piso. [base, direccion en el modelo, inclinacion, saltito]
const DASHES := {"Dash_Ade": ["Aire_M_Adelante", Vector3(0, 0, 1), 20.0, 0.05], "Dash_Atr": ["Aire_M_Atras", Vector3(0, 0, -1), -8.0, 0.15], "Dash_Izq": ["Aire_M_Izq", Vector3(1, 0, 0), 30.0, 0.11], "Dash_Der": ["Aire_M_Der", Vector3(-1, 0, 0), 26.0, 0.11]}
## dashes con salto alto (tierra y fuego): agacha, recoge las piernas en el aire y cae amortiguando
const DASHES_S := {"DashS_Ade": ["Aire_M_Guardia", Vector3(0, 0, 1), 14.0], "DashS_Atr": ["Aire_M_Guardia", Vector3(0, 0, -1), -8.0], "DashS_Izq": ["Aire_M_Guardia", Vector3(1, 0, 0), 16.0], "DashS_Der": ["Aire_M_Guardia", Vector3(-1, 0, 0), 16.0]}

func _dashes() -> void:
	if ap.has_animation("Dash_Ade"):
		return
	var lib: AnimationLibrary = ap.get_animation_library("")
	for n in DASHES:
		var a := _crear_dash(DASHES[n][0], DASHES[n][1], DASHES[n][2], DASHES[n][3])
		if a != null:
			lib.add_animation(n, a)
			# al inclinarse, la espada no debe caerse: se rehace el agarre de guardia sobre el dash
			_brazos_guardia(n)
	for n in DASHES_S:
		var a := _crear_dash(DASHES_S[n][0], DASHES_S[n][1], DASHES_S[n][2], 0.0, 0.32)
		if a != null:
			lib.add_animation(n, a)
			_brazos_guardia(n)
	for n in DASHES:
		var ln: String = n.replace("Dash_", "DashL_")
		var l := _crear_dash("Aire_M_Guardia", DASHES[n][1], 26.0 if DASHES[n][1].z > 0.5 else 30.0, 0.0, 0.3, 0.0, 0.22)
		if l != null:
			lib.add_animation(ln, l)
			_brazos_guardia(ln)
	# por elemento: rayo corre a pasos rapidisimos, fuego se impulsa con los puños, aire con un empujon de la palma
	for n in DASHES:
		var dm: Vector3 = DASHES[n][1]
		var rn: String = n.replace("Dash_", "DashR_")
		# rayo: corre casi derecho, solo un poco inclinado hacia adelante (sin doblarse al costado)
		var lr := 10.0 if dm.z > 0.5 else (-4.0 if dm.z < -0.5 else 5.0)
		var r := _crear_dash(DASHES[n][0], dm, lr, 0.03, 0.0, 2.6)
		if r != null:
			lib.add_animation(rn, r)
			_brazos_guardia(rn)
		var fn: String = n.replace("Dash_", "DashF_")
		# fuego: se desliza por el piso con los pies apoyados, agachado, empujado por el fuego de las manos
		var f := _crear_dash("Aire_M_Guardia", dm, 8.0 if dm.z > -0.5 else -5.0, 0.0, 0.0, 0.0, 0.13)
		if f != null:
			lib.add_animation(fn, f)
			_brazos_guardia(fn)
			# empuja con la mano del lado hacia donde lanza el fuego (sin cruzar el brazo por delante de la cara)
			var mf: Array = ["Left", "Right"]
			if -dm.x > 0.3:
				mf = ["Left"]
			elif -dm.x < -0.3:
				mf = ["Right"]
			_brazos_empuje(fn, dm, mf, 0.06, 0.62)
		var an: String = n.replace("Dash_", "DashA_")
		var a2 := _crear_dash(DASHES[n][0], dm, DASHES[n][2] * 0.6, DASHES[n][3] * 0.6)
		if a2 != null:
			lib.add_animation(an, a2)
			_brazos_guardia(an)
			_brazos_empuje(an, dm, ["Right"] if -dm.x < -0.3 else ["Left"], 0.02, 0.42)


func _crear_dash(base_n: String, dirm: Vector3, lean_max: float, salto: float, recoge := 0.0, ciclos := 1.3, agacha := 0.0) -> Animation:
	if not ap.has_animation(base_n):
		return null
	var base := ap.get_animation(base_n)
	var pre := str(base.track_get_path(0)).get_slice(":", 0)
	var B := {}
	for n in ["Hips", "Spine", "Spine1", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]:
		var i := skel.find_bone(_hueso(n))
		if i < 0:
			return null
		B[n] = i
	var SK := _xf_modelo(skel)
	var gm := func(i: int) -> Transform3D:
		return SK * _fk(i) if i >= 0 else SK
	var girar := func(i: int, R: Basis) -> void:
		var g: Transform3D = gm.call(i)
		var par: Transform3D = gm.call(skel.get_bone_parent(i))
		skel.set_bone_pose_rotation(i, (par.basis.orthonormalized().inverse() * (R * g.basis.orthonormalized())).get_rotation_quaternion())
		skel.force_update_all_bone_transforms()
	var apuntar := func(i: int, hijo: int, hacia: Vector3) -> void:
		var g: Transform3D = gm.call(i)
		var d0: Vector3 = ((gm.call(hijo) as Transform3D).origin - g.origin).normalized()
		var d1 := (hacia - g.origin).normalized()
		var ax := d0.cross(d1)
		if ax.length() > 0.0001:
			girar.call(i, Basis(ax.normalized(), d0.angle_to(d1)))
	var L := 0.5
	var nk := 16
	var eje := Vector3.UP.cross(dirm).normalized()
	var huesos := []
	for t in base.get_track_count():
		if base.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			var i := skel.find_bone(str(base.track_get_path(t)).get_slice(":", 1))
			if i >= 0:
				huesos.append(i)
	var rot := {}
	for i in huesos:
		rot[i] = []
	var hpos := []
	var hips_i: int = B["Hips"]
	for k in nk + 1:
		var u := float(k) / nk
		var tt := u * L
		_poner_pose(base, fmod(u * base.length * ciclos, base.length) if recoge == 0.0 else 0.0)
		var pieL: Transform3D = gm.call(B["LeftFoot"])
		var pieR: Transform3D = gm.call(B["RightFoot"])
		var rodL: Vector3 = (gm.call(B["LeftLeg"]) as Transform3D).origin
		var rodR: Vector3 = (gm.call(B["RightLeg"]) as Transform3D).origin
		# impulso: se agacha y carga, empuja inclinado hacia donde va, y al final frena echando el peso atras
		var baja := 0.075 * smoothstep(0.0, 0.16, u) * (1.0 - smoothstep(0.62, 1.0, u))
		if agacha > 0.0:
			baja = agacha * smoothstep(0.0, 0.18, u) * (1.0 - smoothstep(0.72, 1.0, u))
		if recoge > 0.0 and agacha == 0.0:
			# carga antes de saltar y amortigua al caer
			baja = 0.11 * sin(clampf(u / 0.2, 0.0, 1.0) * PI) + 0.12 * sin(clampf((u - 0.78) / 0.22, 0.0, 1.0) * PI)
			var aire := sin(clampf((u - 0.18) / 0.62, 0.0, 1.0) * PI)
			# en el aire recoge las piernas: los pies suben hacia la cadera, el de atras un poco mas
			pieL.origin.y += recoge * aire * (1.0 if pieL.origin.dot(dirm) < pieR.origin.dot(dirm) else 0.75)
			pieR.origin.y += recoge * aire * (1.0 if pieR.origin.dot(dirm) < pieL.origin.dot(dirm) else 0.75)
		if recoge > 0.0 and agacha > 0.0:
			var bola := smoothstep(0.08, 0.25, u) * (1.0 - smoothstep(0.75, 0.95, u))
			pieL.origin.y += recoge * bola
			pieR.origin.y += recoge * bola
		var carga := sin(clampf(u / 0.16, 0.0, 1.0) * PI) * -4.0
		var lean := lean_max * smoothstep(0.1, 0.32, u) * (1.0 - smoothstep(0.6, 0.86, u)) + carga
		if agacha == 0.0:
			lean -= lean_max * 0.45 * sin(clampf((u - 0.66) / 0.34, 0.0, 1.0) * PI)
		# un saltito en el medio: los pies se despegan del piso
		var sube := salto * sin(clampf((u - 0.18) / 0.5, 0.0, 1.0) * PI)
		pieL.origin.y += sube * 0.85
		pieR.origin.y += sube * 0.85
		var parH: Transform3D = gm.call(skel.get_bone_parent(hips_i))
		var off := Vector3(0, sube - baja, 0) - dirm * 0.04 * sin(clampf((u - 0.7) / 0.3, 0.0, 1.0) * PI)
		skel.set_bone_pose_position(hips_i, skel.get_bone_pose_position(hips_i) + parH.basis.inverse() * off)
		skel.force_update_all_bone_transforms()
		girar.call(hips_i, Basis(eje, deg_to_rad(lean * 0.3)))
		girar.call(B["Spine"], Basis(eje, deg_to_rad(lean * 0.35)))
		girar.call(B["Spine1"], Basis(eje, deg_to_rad(lean * 0.35)))
		# piernas: los pies se quedan donde estaban (sin patinar ni hundirse)
		for lado in [["Left", pieL, rodL], ["Right", pieR, rodR]]:
			var up_i: int = B[lado[0] + "UpLeg"]
			var lg_i: int = B[lado[0] + "Leg"]
			var ft_i: int = B[lado[0] + "Foot"]
			var S: Vector3 = (gm.call(up_i) as Transform3D).origin
			var K: Vector3 = (gm.call(lg_i) as Transform3D).origin
			var F: Vector3 = (gm.call(ft_i) as Transform3D).origin
			var T: Vector3 = (lado[1] as Transform3D).origin
			var polo: Vector3 = ((lado[2] as Vector3) - (S + T) * 0.5)
			if polo.length() < 0.01:
				polo = Vector3(0, 0, 1)
			var E := _codo(S, T, (K - S).length(), (F - K).length(), polo.normalized())
			apuntar.call(up_i, lg_i, E)
			apuntar.call(lg_i, ft_i, T)
			var pf: Transform3D = gm.call(skel.get_bone_parent(ft_i))
			skel.set_bone_pose_rotation(ft_i, (pf.basis.orthonormalized().inverse() * (lado[1] as Transform3D).basis.orthonormalized()).get_rotation_quaternion())
			skel.force_update_all_bone_transforms()
		for i in huesos:
			rot[i].append([tt, skel.get_bone_pose_rotation(i)])
		hpos.append([tt, skel.get_bone_pose_position(hips_i)])
	var a := Animation.new()
	a.length = L
	a.loop_mode = Animation.LOOP_NONE
	for i in huesos:
		var tr := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(tr, NodePath(pre + ":" + skel.get_bone_name(i)))
		for d in rot[i]:
			a.rotation_track_insert_key(tr, d[0], d[1])
	var tp := a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(tp, NodePath(pre + ":" + skel.get_bone_name(hips_i)))
	for d in hpos:
		a.position_track_insert_key(tp, d[0], d[1])
	return a


## Empuje con las manos hacia el lado contrario del dash (los puños de fuego, la palma de aire).
## Las manos se estiran hacia atras de la direccion del dash entre 'desde' y 'hasta' y luego vuelven a la guardia.
func _brazos_empuje(clip: String, dirm: Vector3, manos: Array, desde: float, hasta: float) -> void:
	var a := ap.get_animation(clip)
	var pre := str(a.track_get_path(0)).get_slice(":", 0)
	var SK := _xf_modelo(skel)
	var gm := func(i: int) -> Transform3D:
		return SK * _fk(i) if i >= 0 else SK
	var B := {}
	for m in manos:
		for h in ["Arm", "ForeArm", "Hand"]:
			var i := skel.find_bone(_hueso(m + h))
			if i < 0:
				return
			B[m + h] = i
	var poner := func(i: int, hijo_o: Vector3, hacia_desde: Vector3, hacia: Vector3) -> void:
		var g: Transform3D = gm.call(i)
		var d0 := (hijo_o - g.origin).normalized()
		var d1 := (hacia - hacia_desde).normalized()
		var ax := d0.cross(d1)
		var gb := g.basis.orthonormalized()
		if ax.length() > 0.0001:
			gb = Basis(ax.normalized(), d0.angle_to(d1)) * gb
		var par: Transform3D = gm.call(skel.get_bone_parent(i))
		skel.set_bone_pose_rotation(i, (par.basis.orthonormalized().inverse() * gb).get_rotation_quaternion())
		skel.force_update_all_bone_transforms()
	var atras := -dirm
	var n_k := int(ceil(a.length * 20.0)) + 1
	var datos := {}
	for k in B:
		datos[k] = []
	for k in n_k:
		var t := minf(a.length, float(k) / 20.0)
		var u := t / a.length
		_poner_pose(a, t)
		var w := smoothstep(desde, desde + 0.1, u) * (1.0 - smoothstep(hasta - 0.12, hasta, u))
		for m in manos:
			var S: Vector3 = (gm.call(B[m + "Arm"]) as Transform3D).origin
			var E0: Vector3 = (gm.call(B[m + "ForeArm"]) as Transform3D).origin
			var H0: Vector3 = (gm.call(B[m + "Hand"]) as Transform3D).origin
			var L1 := (E0 - S).length()
			var L2 := (H0 - E0).length()
			var lado := Vector3(1, 0, 0) if m == "Left" else Vector3(-1, 0, 0)
			# hacia atras del cuerpo el hombro no se estira tanto: la mano va mas baja
			var baja := 0.25 + 0.45 * maxf(0.0, atras.dot(Vector3(0, 0, -1)))
			var dirp := (atras + Vector3(0, -baja, 0) + lado * 0.25).normalized()
			var HP := S + dirp * (L1 + L2) * 0.92
			var H := H0.lerp(HP, w)
			var polo := (Vector3.DOWN * 0.7 + lado * 0.6 + dirm * 0.2).normalized()
			var E := _codo(S, H, L1, L2, polo)
			poner.call(B[m + "Arm"], E0, S, E)
			var E1: Vector3 = (gm.call(B[m + "ForeArm"]) as Transform3D).origin
			poner.call(B[m + "ForeArm"], (gm.call(B[m + "Hand"]) as Transform3D).origin, E1, H)
			# muñeca recta: la mano sigue al antebrazo, con la palma (o el puño) hacia atras
			if w > 0.01:
				var gh: Transform3D = gm.call(B[m + "Hand"])
				var hb := gh.basis.orthonormalized()
				var d0 := hb.y.normalized()
				var d1 := d0.lerp(dirp, w).normalized()
				var ax := d0.cross(d1)
				if ax.length() > 0.0001:
					hb = Basis(ax.normalized(), d0.angle_to(d1)) * hb
				var par: Transform3D = gm.call(skel.get_bone_parent(B[m + "Hand"]))
				skel.set_bone_pose_rotation(B[m + "Hand"], (par.basis.orthonormalized().inverse() * hb).get_rotation_quaternion())
				skel.force_update_all_bone_transforms()
		for kb in B:
			datos[kb].append([t, skel.get_bone_pose_rotation(B[kb])])
	for kb in datos:
		_pista_rot(a, pre, skel.get_bone_name(B[kb]), datos[kb])


func _hueso(n: String) -> String:
	for i in skel.get_bone_count():
		var b := skel.get_bone_name(i)
		if b.ends_with(n) and (b.length() == n.length() or b[b.length() - n.length() - 1] == "_" or b[b.length() - n.length() - 1] == ":"):
			return b
	return n

func has(n: String) -> bool:
	return ap.has_animation(n)

func play(n: String, fade := 0.12, speed := 1.0, reset := false) -> void:
	if red_bloq and not red_forz:
		return
	if not ap.has_animation(n):
		return
	if posando:
		posando = false
		ap.active = true
	if cur == n and not reset:
		return
	ap.speed_scale = 1.0
	ap.play(n, fade, speed)
	if reset:
		ap.seek(0.0, true)
	cur = n
	cur_speed = speed
	if red_cb.is_valid():
		red_cb.call(n, fade, speed, reset)


func set_ts(v: float) -> void:
	if red_bloq and not red_forz:
		return
	ap.speed_scale = v / maxf(0.001, cur_speed)


func play_at(n: String, tt: float, fade := 0.12) -> void:
	if red_bloq and not red_forz:
		return
	if cur != n:
		play(n, fade, 1.0, true)
	ap.speed_scale = 0.0
	ap.seek(clampf(tt, 0.0, ap.current_animation_length * 0.999), true)


var posando := false
var _poses := {}


func _pose(n: String) -> Dictionary:
	if _poses.has(n):
		return _poses[n]
	var d := {}
	var a := ap.get_animation(n)
	if a:
		for i in a.get_track_count():
			var path := str(a.track_get_path(i))
			var bn := path.get_slice(":", 1)
			var bi := skel.find_bone(bn)
			if bi < 0 or a.track_get_key_count(i) == 0:
				continue
			var ty := a.track_get_type(i)
			if ty == Animation.TYPE_ROTATION_3D:
				d[bi] = [a.track_get_key_value(i, 0), d.get(bi, [null, null])[1]]
			elif ty == Animation.TYPE_POSITION_3D:
				d[bi] = [d.get(bi, [null, null])[0], a.track_get_key_value(i, 0)]
	_poses[n] = d
	return d


## mezcla poses fijas (TR_) por peso, encima de lo que haya
func pose_mix(nombres: Array, pesos: Array) -> void:
	if red_bloq and not red_forz:
		return
	pm_ult = [nombres, pesos]
	if not posando:
		posando = true
		ap.active = false
		up.stop()
		up_name = ""
		cur = ""
	var P := []
	for n in nombres:
		P.append(_pose(n))
	var tot := 0.0
	for w in pesos:
		tot += maxf(0.001, w)
	for bi in P[0]:
		var q := Quaternion(0, 0, 0, 0)
		var pz := Vector3.ZERO
		var hay_p := false
		for k in P.size():
			var e = P[k].get(bi, null)
			if e == null:
				continue
			var w := maxf(0.001, pesos[k]) / tot
			if e[0] != null:
				var qq: Quaternion = e[0]
				if q.dot(qq) < 0.0:
					qq = -qq
				q += qq * w
			if e[1] != null:
				pz += e[1] * w
				hay_p = true
		if q.length_squared() > 0.0:
			skel.set_bone_pose_rotation(bi, q.normalized())
		if hay_p:
			skel.set_bone_pose_position(bi, pz)

func play_up(n: String) -> void:
	if red_bloq and not red_forz:
		return
	if n == up_name:
		return
	up_name = n
	if n == "":
		up.stop()
	else:
		up.speed_scale = 1.0
		up.play(n)
		up.seek(0.0, true)
		up.speed_scale = 0.0

func avanzar(dt: float) -> void:
	if not posando:
		ap.advance(dt)
		if up_name != "":
			up.advance(0.0)


func t() -> float:
	return ap.current_animation_position

func largo() -> float:
	return ap.current_animation_length


## Patinaje (dash mantenido de luz): zancadas alternadas como un patinador.
## Un pie se desliza bajo el cuerpo mientras el otro empuja en diagonal hacia afuera y atras, se levanta y vuelve.
## El cuerpo va bajo, inclinado hacia adelante, y se balancea sobre el pie que desliza. Clip en bucle de 1 s (dos zancadas).
func crear_patinaje(nombre := "Patin_Luz", base_n := "Aire_M_Reposo") -> void:
	if ap.has_animation(nombre) or not ap.has_animation(base_n):
		return
	var base := ap.get_animation(base_n)
	var pre := str(base.track_get_path(0)).get_slice(":", 0)
	var B := {}
	for n in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot", "LeftShoulder", "LeftArm", "LeftForeArm"]:
		var i := skel.find_bone(_hueso(n))
		if i < 0:
			return
		B[n] = i
	var SK := _xf_modelo(skel)
	var gm := func(i: int) -> Transform3D:
		return SK * _fk(i) if i >= 0 else SK
	var girar := func(i: int, R: Basis) -> void:
		var g: Transform3D = gm.call(i)
		var par: Transform3D = gm.call(skel.get_bone_parent(i))
		skel.set_bone_pose_rotation(i, (par.basis.orthonormalized().inverse() * (R * g.basis.orthonormalized())).get_rotation_quaternion())
		skel.force_update_all_bone_transforms()
	var apuntar := func(i: int, hijo: int, hacia: Vector3) -> void:
		var g: Transform3D = gm.call(i)
		var d0: Vector3 = ((gm.call(hijo) as Transform3D).origin - g.origin).normalized()
		var d1 := (hacia - g.origin).normalized()
		var ax := d0.cross(d1)
		if ax.length() > 0.0001:
			girar.call(i, Basis(ax.normalized(), d0.angle_to(d1)))
	var huesos := []
	for t in base.get_track_count():
		if base.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			var i := skel.find_bone(str(base.track_get_path(t)).get_slice(":", 1))
			if i >= 0 and not (i in huesos):
				huesos.append(i)
	for n in B:
		if not (B[n] in huesos):
			huesos.append(B[n])
	var rot := {}
	for i in huesos:
		rot[i] = []
	var hpos := []
	var hips_i: int = B["Hips"]
	var L := 1.0
	var nk := 24
	var FW := Vector3(0, 0, 1)
	var IZQ := Vector3(1, 0, 0)
	var Y0 := 0.098  # tobillo apoyado
	for k in nk + 1:
		var u := float(k) / nk
		_poner_pose(base, 0.0)
		var pies := {"Left": gm.call(B["LeftFoot"]), "Right": gm.call(B["RightFoot"])}
		# balanceo: el peso va sobre el pie que desliza (izquierdo la primera mitad, derecho la segunda)
		var bal := cos(u * TAU)  # +1 sobre el izquierdo, -1 sobre el derecho
		var baja := 0.16 + 0.025 * cos(u * TAU * 2.0)  # baja mas al empujar
		var parH: Transform3D = gm.call(skel.get_bone_parent(hips_i))
		var off := Vector3(0.09 * bal, -baja, 0.03)
		skel.set_bone_pose_position(hips_i, skel.get_bone_pose_position(hips_i) + parH.basis.inverse() * off)
		skel.force_update_all_bone_transforms()
		# inclinado hacia adelante, la cadera gira un poco hacia el pie que desliza
		girar.call(hips_i, Basis(Vector3.UP, deg_to_rad(7.0 * bal)) * Basis(IZQ, deg_to_rad(16.0)))
		girar.call(B["Spine"], Basis(IZQ, deg_to_rad(4.0)) * Basis(FW, deg_to_rad(-3.0 * bal)))
		girar.call(B["Spine1"], Basis(IZQ, deg_to_rad(3.0)) * Basis(Vector3.UP, deg_to_rad(-9.0 * bal)))
		girar.call(B["Spine2"], Basis(Vector3.UP, deg_to_rad(-6.0 * bal)))
		# la cabeza mira al frente
		girar.call(B["Neck"], Basis(IZQ, deg_to_rad(-12.0)))
		girar.call(B["Head"], Basis(IZQ, deg_to_rad(-10.0)))
		# brazo libre: se balancea cruzando el cuerpo, contrario a la pierna que empuja
		girar.call(B["LeftArm"], Basis(Vector3.UP, deg_to_rad(-28.0 * bal)) * Basis(IZQ, deg_to_rad(-22.0 - 18.0 * bal)))
		# piernas
		for lado in ["Left", "Right"]:
			var sg := 1.0 if lado == "Left" else -1.0
			# fase propia: 0..0.5 desliza bajo el cuerpo, 0.5..0.82 empuja afuera y atras, 0.82..1 se levanta y vuelve
			var s := fmod(u + (0.0 if lado == "Left" else 0.5), 1.0)
			var x := 0.0
			var z := 0.0
			var y := Y0
			var abre := 0.0
			if s < 0.5:
				var q := s / 0.5
				x = sg * (0.11 + 0.03 * q) + 0.09 * bal
				z = lerpf(0.12, 0.0, q)
				abre = 6.0
			elif s < 0.82:
				var q := smoothstep(0.0, 1.0, (s - 0.5) / 0.32)
				x = sg * lerpf(0.14, 0.5, q)
				z = lerpf(0.0, -0.36, q)
				abre = lerpf(6.0, 38.0, q)
			else:
				var q := smoothstep(0.0, 1.0, (s - 0.82) / 0.18)
				x = sg * lerpf(0.5, 0.12, q)
				z = lerpf(-0.36, 0.12, q)
				y = Y0 + 0.2 * sin(q * PI)
				abre = lerpf(38.0, 6.0, q)
			var pf: Transform3D = pies[lado]
			var T := Vector3(x, y, z)
			var fb := Basis(Vector3.UP, deg_to_rad(abre * sg)) * pf.basis.orthonormalized()
			var up_i: int = B[lado + "UpLeg"]
			var lg_i: int = B[lado + "Leg"]
			var ft_i: int = B[lado + "Foot"]
			var S: Vector3 = (gm.call(up_i) as Transform3D).origin
			var K: Vector3 = (gm.call(lg_i) as Transform3D).origin
			var F: Vector3 = (gm.call(ft_i) as Transform3D).origin
			# rodilla hacia adelante y un poco afuera, siguiendo la punta del pie
			var polo := (Basis(Vector3.UP, deg_to_rad(abre * sg)) * FW) * 1.0 + IZQ * sg * 0.25
			var E := _codo(S, T, (K - S).length(), (F - K).length(), polo.normalized())
			apuntar.call(up_i, lg_i, E)
			apuntar.call(lg_i, ft_i, T)
			var pp: Transform3D = gm.call(skel.get_bone_parent(ft_i))
			skel.set_bone_pose_rotation(ft_i, (pp.basis.orthonormalized().inverse() * fb).get_rotation_quaternion())
			skel.force_update_all_bone_transforms()
		for i in huesos:
			rot[i].append([u * L, skel.get_bone_pose_rotation(i)])
		hpos.append([u * L, skel.get_bone_pose_position(hips_i)])
	var a := Animation.new()
	a.length = L
	a.loop_mode = Animation.LOOP_LINEAR
	for i in huesos:
		var tr := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(tr, NodePath(pre + ":" + skel.get_bone_name(i)))
		for d in rot[i]:
			a.rotation_track_insert_key(tr, d[0], d[1])
	var tp := a.add_track(Animation.TYPE_POSITION_3D)
	a.track_set_path(tp, NodePath(pre + ":" + skel.get_bone_name(hips_i)))
	for d in hpos:
		a.position_track_insert_key(tp, d[0], d[1])
	ap.get_animation_library("").add_animation(nombre, a)
