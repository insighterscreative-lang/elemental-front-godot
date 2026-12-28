extends Node3D
## Revisor automatico de animaciones del jugador (C2): busca munecas dobladas, arma que atraviesa
## el cuerpo, pies hundidos o flotando, saltos bruscos entre cuadros y cortes al repetir.
## Escribe /tmp/rev/datos.json y una imagen por problema en /tmp/rev/
const SALIDA := "/tmp/rev"
var m: C2Modelo
var sk: Skeleton3D
var c: Camera3D
var marca: MeshInstance3D
var B := {}
var datos := []
var fotos := []
var fi := 0
var espera := 0

func _ready():
	DirAccess.make_dir_recursive_absolute(SALIDA)
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.13, 0.14, 0.17); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(14, 14); fl.mesh = pm
	var fmt := StandardMaterial3D.new(); fmt.albedo_color = Color(0.27, 0.29, 0.28); fl.material_override = fmt; add_child(fl)
	m = C2Modelo.new(); add_child(m); m.setup("rayo")
	sk = m.skel
	c = Camera3D.new(); add_child(c); c.current = true; c.fov = 30.0
	marca = MeshInstance3D.new()
	var sm := SphereMesh.new(); sm.radius = 0.06; sm.height = 0.12; marca.mesh = sm
	var mm := StandardMaterial3D.new(); mm.albedo_color = Color(1, 0.15, 0.1); mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mm.no_depth_test = true; marca.material_override = mm
	add_child(marca)
	for n in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "LeftHandMiddle1", "RightHandMiddle1"]:
		B[n] = sk.find_bone(m._hueso(n))
	_analizar()

func _g(n: String) -> Vector3:
	var i: int = B.get(n, -1)
	if i < 0:
		return Vector3.ZERO
	return sk.global_transform * sk.get_bone_global_pose(i).origin

func _pose(clip: String, t: float) -> void:
	m.ap.play(clip, 0.0)
	m.ap.seek(t, true)
	sk.force_update_all_bone_transforms()

## puntos a lo largo del arma, en el espacio del agarre
func _puntos_arma() -> Array:
	var ab := AABB()
	var hay := false
	var inv: Transform3D = m.hold.global_transform.affine_inverse()
	for mi in m.sw.find_children("*", "MeshInstance3D", true, false):
		var g := mi as MeshInstance3D
		var a: AABB = inv * g.global_transform * g.get_aabb()
		ab = a if not hay else ab.merge(a)
		hay = true
	if not hay:
		return []
	var ej := ab.get_longest_axis_index()
	var P := []
	for k in 12:
		var p := ab.get_center()
		p[ej] = ab.position[ej] + ab.size[ej] * (float(k) + 0.5) / 12.0
		P.append(p)
	return P

func _dseg(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var u := clampf((p - a).dot(ab) / maxf(1e-6, ab.length_squared()), 0.0, 1.0)
	return p.distance_to(a + ab * u)

func _qang(a: Quaternion, b: Quaternion) -> float:
	return rad_to_deg(2.0 * acos(clampf(absf(a.normalized().dot(b.normalized())), 0.0, 1.0)))

var suelo0 := 0.0

func _ang(a: Vector3, b: Vector3) -> float:
	if a.length() < 1e-5 or b.length() < 1e-5:
		return 0.0
	return rad_to_deg(a.normalized().angle_to(b.normalized()))

func _analizar() -> void:
	m.play("Aire_M_Reposo", 0.0, 1.0, true)
	sk.force_update_all_bone_transforms()
	var PA := _puntos_arma()
	_pose("Aire_M_Reposo", 0.0)
	suelo0 = minf(minf(_g("LeftFoot").y, _g("LeftToeBase").y), minf(_g("RightFoot").y, _g("RightToeBase").y))
	var nombres := []
	for n in m.ap.get_animation_list():
		var s := str(n)
		if s.begins_with("TR_") or s.begins_with("GU_") or s == "RESET":
			continue
		nombres.append(s)
	nombres.sort()
	var huesos := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
	for clip in nombres:
		var a: Animation = m.ap.get_animation(clip)
		var L := a.length
		var n := maxi(2, int(L * 30.0) + 1)
		var prob := {}
		var prev := {}
		var primero := {}
		var pies_y := []
		for k in n:
			var t := minf(L, float(k) / 30.0)
			_pose(clip, t)
			var rot := {}
			for h in huesos:
				var i: int = B[h]
				if i >= 0:
					rot[h] = sk.get_bone_global_pose(i).basis.get_rotation_quaternion()
			# saltos bruscos
			if k > 0:
				for h in rot:
					var d := _qang(prev[h], rot[h])
					if d > 45.0:
						_anota(prob, "brusco", d, t, _g(h), "%s gira %d° de golpe" % [h, int(d)])
			else:
				primero = rot.duplicate()
			prev = rot
			# munecas
			for lado in ["Left", "Right"]:
				var fa := _g(lado + "ForeArm")
				var hn := _g(lado + "Hand")
				var md := _g(lado + "HandMiddle1")
				var w := _ang(hn - fa, md - hn)
				if w > 58.0:
					_anota(prob, "muneca", w, t, hn, "muñeca %s doblada %d°" % ["izquierda" if lado == "Left" else "derecha", int(w)])
				var ar := _g(lado + "Arm")
				var e := _ang(fa - ar, hn - fa)
				if e > 155.0:
					_anota(prob, "codo", e, t, fa, "codo %s doblado %d°" % ["izquierdo" if lado == "Left" else "derecho", int(e)])
			# arma contra el cuerpo
			if not PA.is_empty():
				var gt: Transform3D = m.hold.global_transform
				var rh := _g("RightHand")
				var cap := [["torso", _g("Hips"), _g("Neck"), 0.13], ["cabeza", _g("Head"), _g("Head") + Vector3(0, 0.16, 0), 0.1], ["pierna izq.", _g("LeftUpLeg"), _g("LeftLeg"), 0.075], ["pierna der.", _g("RightUpLeg"), _g("RightLeg"), 0.075], ["brazo izq.", _g("LeftArm"), _g("LeftForeArm"), 0.045]]
				for p0 in PA:
					var p: Vector3 = gt * (p0 as Vector3)
					if p.distance_to(rh) < 0.16:
						continue
					for cp in cap:
						var dd := _dseg(p, cp[1], cp[2])
						if dd < cp[3]:
							_anota(prob, "arma", (cp[3] - dd) * 1000.0, t, p, "el arma atraviesa %s" % cp[0])
			# pies
			var yl := minf(_g("LeftFoot").y, _g("LeftToeBase").y)
			var yr := minf(_g("RightFoot").y, _g("RightToeBase").y)
			pies_y.append(minf(yl, yr) - suelo0)
			var bajo := minf(yl, yr) - suelo0
			if bajo < -0.04:
				_anota(prob, "pies", -bajo * 1000.0, t, _g("LeftFoot") if yl < yr else _g("RightFoot"), "pie hundido %d cm en el suelo" % int(-bajo * 100.0))
		# flotando: en clips de suelo, ningun pie toca en todo el clip
		var suelo: bool = clip in C2Modelo.LOOPS
		if suelo and not pies_y.is_empty():
			var mn: float = pies_y.min()
			if mn > 0.12:
				_pose(clip, 0.0)
				_anota(prob, "flota", mn * 1000.0, 0.0, _g("LeftFoot"), "los pies no tocan el suelo (%d cm)" % int(mn * 100.0))
		# corte al repetir
		if clip in C2Modelo.LOOPS:
			var peor := 0.0
			var ph := ""
			for h in primero:
				var d2 := _qang(primero[h], prev[h])
				if d2 > peor:
					peor = d2
					ph = h
			if peor > 14.0:
				_pose(clip, 0.0)
				_anota(prob, "bucle", peor, L, _g(ph), "salto al repetir: %s cambia %d°" % [ph, int(peor)])
		var lista := []
		for tipo in prob:
			lista.append(prob[tipo])
		datos.append({"clip": clip, "largo": L, "bucle": clip in C2Modelo.LOOPS, "problemas": lista})
		for p in lista:
			fotos.append([clip, p])
	printerr("analizadas ", datos.size(), " fotos ", fotos.size())

func _anota(prob: Dictionary, tipo: String, val: float, t: float, pt: Vector3, txt: String) -> void:
	var e: Dictionary = prob.get(tipo, {"tipo": tipo, "max": -1.0, "n": 0})
	e["n"] = int(e["n"]) + 1
	if val > float(e["max"]):
		e["max"] = val
		e["t"] = t
		e["txt"] = txt
		e["pt"] = [pt.x, pt.y, pt.z]
	prob[tipo] = e

func _process(_dt):
	if fi >= fotos.size():
		if espera == 0:
			var f := FileAccess.open(SALIDA + "/datos.json", FileAccess.WRITE)
			f.store_string(JSON.stringify(datos))
			f.close()
			printerr("REVISA OK")
		espera += 1
		if espera > 2:
			get_tree().quit()
		return
	var F: Array = fotos[fi]
	var p: Dictionary = F[1]
	if espera == 0:
		_pose(F[0], float(p["t"]))
		var pt := Vector3(p["pt"][0], p["pt"][1], p["pt"][2])
		marca.global_position = pt
		var ang := deg_to_rad(35.0 if pt.x < 0.0 else -35.0)
		var foco := Vector3(pt.x * 0.5, clampf(pt.y, 0.35, 1.5), pt.z * 0.5)
		c.position = foco + Vector3(sin(ang), 0, cos(ang)) * 2.6 + Vector3(0, 0.3, 0)
		c.look_at(foco)
		espera = 1
		return
	espera += 1
	if espera < 4:
		return
	p["img"] = "p_%03d.jpg" % fi
	get_viewport().get_texture().get_image().save_jpg(SALIDA + "/" + str(p["img"]), 0.82)
	fi += 1
	espera = 0
