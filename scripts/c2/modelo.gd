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
	play("Aire_M_Guardia")

static var _gw: AnimationLibrary


## caminar en guardia (piernas y cadera), hecho en Blender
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
