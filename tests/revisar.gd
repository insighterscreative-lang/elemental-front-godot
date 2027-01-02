extends SceneTree
## Revisa cuadro por cuadro una animacion contra reglas del cuerpo humano.
## Uso: CLIPS=a,b,c godot -s res://tests/revisar.gd   (EL=elemento opcional)
var m: C2Modelo
var B := {}
var SK: Transform3D

func g(n: String) -> Vector3:
	return (SK * m._fk(B[n])).origin

func gb(n: String) -> Basis:
	return (SK * m._fk(B[n])).basis.orthonormalized()

func ang(a: Vector3, b: Vector3, c: Vector3) -> float:
	# angulo de flexion en b (0 = recto)
	return 180.0 - rad_to_deg((a - b).angle_to(c - b))

func _init():
	m = C2Modelo.new()
	root.add_child(m)
	m.setup(OS.get_environment("EL") if OS.get_environment("EL") != "" else "tierra")
	await process_frame
	for n in ["Hips", "Spine", "Spine2", "Neck", "Head", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"]:
		B[n] = m.skel.find_bone(m._hueso(n))
	SK = m._xf_modelo(m.skel)
	if "Patin_Luz" in OS.get_environment("CLIPS"):
		m.crear_patinaje()
	for clip in OS.get_environment("CLIPS").split(","):
		var a := m.ap.get_animation(clip)
		if a == null:
			print("NO EXISTE ", clip); continue
		var fallas := {}
		var nf := int(a.length * 30.0) + 1
		for k in nf:
			var t := minf(a.length, k / 30.0)
			m._poner_pose(a, t)
			var F := []
			for s in ["Left", "Right"]:
				var hip := g(s + "UpLeg"); var kn := g(s + "Leg"); var an := g(s + "Foot"); var toe := g(s + "ToeBase")
				var fk := ang(hip, kn, an)
				# una rodilla humana se dobla hasta unos 155° (sentado sobre los talones)
				if fk > 155.0: F.append("rodilla %s doblada %d°" % [s, fk])
				# la rodilla debe ir hacia donde apuntan los dedos o la pelvis (no al reves)
				var pie_dir := Vector3(toe.x - an.x, 0, toe.z - an.z).normalized()
				var kd := kn - (hip + an) * 0.5
				var pelv := (g("LeftUpLeg") - g("RightUpLeg")).cross(Vector3.UP)
				pelv = Vector3(pelv.x, 0, pelv.z).normalized()
				var kh := Vector3(kd.x, 0, kd.z).normalized()
				if fk > 15.0 and kh.dot(pie_dir) < -0.2 and kh.dot(pelv) < -0.2:
					F.append("rodilla %s hacia atras" % s)
				# pie hundido o dedos bajo el piso (medido contra el reposo del esqueleto: tobillo 0.098, dedos -0.037)
				if an.y < 0.065: F.append("pie %s hundido (%.2f)" % [s, an.y])
				if toe.y < -0.065: F.append("dedos %s bajo el piso (%.2f)" % [s, toe.y])
				var sh := g(s + "Arm"); var el := g(s + "ForeArm"); var wr := g(s + "Hand")
				var ek := ang(sh, el, wr)
				if ek > 150.0: F.append("codo %s doblado %d°" % [s, ek])
				var wk := rad_to_deg(gb(s + "Hand").y.normalized().angle_to((wr - el).normalized()))
				if wk > 60.0: F.append("muñeca %s doblada %d°" % [s, wk])
			var hp := g("Hips"); var hd := g("Head")
			var col := rad_to_deg((hd - hp).angle_to(Vector3.UP))
			if col > 40.0: F.append("columna inclinada %d°" % col)
			var cu := rad_to_deg(gb("Head").y.angle_to(gb("Spine2").y))
			if cu > 45.0: F.append("cuello doblado %d°" % cu)
			var aL := g("LeftFoot"); var aR := g("RightFoot")
			if aL.y < 0.14 and aR.y < 0.14:
				var p := Vector2(hp.x, hp.z); var l := Vector2(aL.x, aL.z); var r := Vector2(aR.x, aR.z)
				var seg := r - l
				var u := clampf((p - l).dot(seg) / maxf(0.0001, seg.length_squared()), 0.0, 1.0)
				var dist := (l + seg * u).distance_to(p)
				if dist > 0.24: F.append("fuera de equilibrio (%.2f m)" % dist)
			for f in F:
				var key: String = f.split(" ")[0] + " " + f.split(" ")[1]
				if not fallas.has(key):
					fallas[key] = []
				fallas[key].append([k, f])
		var txt := ""
		for key in fallas:
			var L: Array = fallas[key]
			txt += "\n   %s: %d de %d cuadros (ej. cuadro %d: %s)" % [key, L.size(), nf, L[0][0], L[0][1]]
		print("REV ", clip, " (", nf, " cuadros)", txt if txt != "" else "  OK")
	quit()
