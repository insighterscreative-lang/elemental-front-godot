extends Node
# Mide el agarre a dos manos del humano (guardia hecha en Blender) y lo guarda como referencia
func fr(sk: Skeleton3D, g: Callable, sd: String) -> Dictionary:
	var h: Vector3 = g.call(sd + "Hand").origin
	var m: Vector3 = g.call(sd + "HandMiddle1").origin
	var i: Vector3 = g.call(sd + "HandIndex1").origin
	var p: Vector3 = g.call(sd + "HandPinky1").origin
	var f := (m - h).normalized()
	var lat := (i - p); lat = (lat - f * lat.dot(f)).normalized()
	var n := f.cross(lat) if sd == "Right" else lat.cross(f)
	return {"o": h, "b": Basis(f, lat, n), "hl": (m - h).length()}
func _ready():
	var sc = load("res://assets/models/c2/cuerpo.glb").instantiate()
	add_child(sc)
	var sk: Skeleton3D = sc.find_children("*", "Skeleton3D", true, false)[0]
	var G: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/c2/guardia.json"))
	for bn in G:
		var bi := sk.find_bone(bn)
		if bi >= 0:
			var q: Array = G[bn]
			sk.set_bone_pose_rotation(bi, Quaternion(q[0], q[1], q[2], q[3]))
	var g := func(n: String) -> Transform3D: return sk.get_bone_global_pose(sk.find_bone("mixamorig_" + n))
	var R := fr(sk, g, "Right")
	var L := fr(sk, g, "Left")
	# espada: agarre del juego en la mano derecha y eje largo de la malla
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/c2/meta.json"))
	var e: Array = meta["grip"]["fuego"]
	var hold := Transform3D(Basis(Vector3(e[0], e[1], e[2]), Vector3(e[4], e[5], e[6]), Vector3(e[8], e[9], e[10])), Vector3(e[12], e[13], e[14]))
	var sw = load("res://assets/models/c2/sw_fuego.glb").instantiate()
	add_child(sw)
	var hand: Transform3D = g.call("RightHand")
	var pts := []
	for mi in sw.find_children("*", "MeshInstance3D", true, false):
		var t: Transform3D = hand * hold * SiegeCrowd._rel(mi, sw)
		for si in mi.mesh.get_surface_count():
			var vs: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			for vi in range(0, vs.size(), maxi(1, vs.size() / 500)):
				pts.append(t * vs[vi])
	var c := Vector3.ZERO
	for p in pts: c += p
	c /= pts.size()
	var xx := 0.0; var yy := 0.0; var zz := 0.0; var xy := 0.0; var xz := 0.0; var yz := 0.0
	for p in pts:
		var q: Vector3 = p - c
		xx += q.x*q.x; yy += q.y*q.y; zz += q.z*q.z; xy += q.x*q.y; xz += q.x*q.z; yz += q.y*q.z
	var a := Vector3(1, 1, 1).normalized()
	for it in 50:
		a = Vector3(xx*a.x + xy*a.y + xz*a.z, xy*a.x + yy*a.y + yz*a.z, xz*a.x + yz*a.y + zz*a.z).normalized()
	# la hoja apunta lejos de la mano derecha
	if (c - (R["o"] as Vector3)).dot(a) < 0: a = -a
	var palmaR: Vector3 = R["o"] + (R["b"] as Basis).x * R["hl"] * 0.55
	var gR := c + a * (palmaR - c).dot(a)
	var u: Vector3 = (R["b"] as Basis).z
	u = (u - a * u.dot(a)).normalized()
	var W := Transform3D(Basis(a, u, a.cross(u)), gR)
	var HR := Transform3D(R["b"], R["o"])
	var HL := Transform3D(L["b"], L["o"])
	var mR: Transform3D = HR.affine_inverse() * W   # arma vista desde la mano derecha
	var mL: Transform3D = W.affine_inverse() * HL   # mano izquierda vista desde el arma
	var dedos := {}
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		if ("Thumb" in n or "Index" in n or "Middle" in n or "Ring" in n or "Pinky" in n) and not ("Meta" in n) and n[n.length() - 1] in ["1", "2", "3"]:
			var q := sk.get_bone_rest(i).basis.get_rotation_quaternion().inverse() * sk.get_bone_pose_rotation(i)
			dedos[n.replace("mixamorig_", "")] = [q.x, q.y, q.z, q.w]
	var tf := func(t: Transform3D, s: float) -> Array:
		var b := t.basis
		return [b.x.x, b.x.y, b.x.z, b.y.x, b.y.y, b.y.z, b.z.x, b.z.y, b.z.z, t.origin.x / s, t.origin.y / s, t.origin.z / s]
	var out := {"mR": tf.call(mR, R["hl"]), "mL": tf.call(mL, R["hl"]), "dedos": dedos, "hlR": R["hl"]}
	var f := FileAccess.open("res://assets/models/c2/agarre_humano.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(out, " "))
	f.close()
	print("REF ok dedos=", dedos.size(), " hl=", R["hl"], " gR-palma=", gR.distance_to(palmaR), " izq-der=", (L["o"] as Vector3).distance_to(R["o"]))
	get_tree().quit()
