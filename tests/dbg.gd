extends Node
const ARMA := {"lancero": ["lanza_orco", "lanza"], "rompe": ["martillo_luc", "hacha"], "rompescudos": ["martillo_luc", "hacha"], "pesado": ["martillo_luc", "hacha"], "chaman": ["baculo", "hacha"]}
func _ready():
	var L: Array = ["orco_guerrero","orco_hachero","orco_lancero","orco_pesado","orco_rompe","orco_domador","chaman_horda","duende_infanteria","duende_lancero","duende_hostigador","ogro_guerrero","ogro_lanzador","ogro_rompescudos","orco_caudillo","general"]
	if OS.get_cmdline_user_args().size() > 0: L = OS.get_cmdline_user_args()
	for nm in L:
		var m := CharacterModel.new(); add_child(m); m.setup(nm if nm == "general" else "race_" + nm)
		var arma := ["espada", "espada"] if nm == "general" else ["hacha_luc", "hacha"]
		for k in ARMA:
			if k in nm: arma = ARMA[k]
		m.set_weapon(arma[0], "fuego")
		m.bloqueo_propio(arma[1])
		var ap: AnimationPlayer = m.player
		var sk := m.skel
		for c in m.find_children("*", "SkeletonModifier3D", true, false): c.free()
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		ap.play("blq/block", 0.0); ap.seek(0.15, true)
		for bi in m._grip_bones:
			sk.set_bone_pose_rotation(bi, sk.get_bone_rest(bi).basis.get_rotation_quaternion() * (m._grip_bones[bi] as Quaternion))
		for nmb in ["RightHandMiddle1","RightHandMiddle2","RightHandMiddle3","RightHandMiddle4"]:
			var bi2 := m._bone(nmb)
			if bi2 < 0: continue
			var exp: Quaternion = m._dedos_humanos("Right").get(bi2, Quaternion())
			print("Q ", nm, " ", nmb, " grip=", m._grip_bones.has(bi2), " ang_pose_vs_rest=", sk.get_bone_rest(bi2).basis.get_rotation_quaternion().angle_to(sk.get_bone_pose_rotation(bi2)), " exp=", exp.get_angle(), " pos=", sk.get_bone_global_pose(bi2).origin)
		# eje del arma en espacio esqueleto
		var w: Node3D = m.weapon_r
		var pts := []
		for mi in w.find_children("*", "MeshInstance3D", true, false) + ([w] if w is MeshInstance3D else []):
			var mm := mi as MeshInstance3D
			if mm.mesh == null: continue
			var ba: Node = mm
			while ba and not (ba is BoneAttachment3D): ba = ba.get_parent()
			var t: Transform3D = sk.get_bone_global_pose((ba as BoneAttachment3D).bone_idx) * SiegeCrowd._rel(mm, ba)
			for si in mm.mesh.get_surface_count():
				var vs: PackedVector3Array = mm.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
				for vi in range(0, vs.size(), maxi(1, vs.size() / 300)): pts.append(t * vs[vi])
		var c := Vector3.ZERO
		for p in pts: c += p
		c /= pts.size()
		var d := Vector3(1, 1, 1).normalized()
		for it in 30:
			var nd := Vector3.ZERO
			for p in pts: nd += (p - c) * (p - c).dot(d)
			d = nd.normalized()
		var res: String = nm
		for sd in ["Right", "Left"]:
			var fc := Vector3.ZERO; var n := 0
			for f in ["Index", "Middle", "Ring", "Pinky"]:
				for i in [1,2,3,4]:
					var b := m._bone(sd + "Hand" + f + str(i))
					if b >= 0: fc += sk.get_bone_global_pose(b).origin; n += 1
			fc /= max(n, 1)
			var mk: Dictionary = m._marco_mano(sd)
			if true:
				var gh: Transform3D = mk["g"]
				fc = sk.get_bone_global_pose(m._bone(sd + "Hand")) * (gh.affine_inverse() * ((mk["o"] as Vector3) + (mk["B"] as Basis) * m._puno(sd)))
				res += " [fingeravg-vs-puno %.3f]" % ((fc - (sk.get_bone_global_pose(m._bone(sd + "Hand")) * (gh.affine_inverse() * ((mk["o"] as Vector3) + (mk["B"] as Basis) * m._puno(sd))))).length())
			var v := fc - c
			var perp := (v - d * v.dot(d)).length()
			res += "  %s perp=%.3f along=%.2f" % [sd, perp, v.dot(d)]
		print("R ", res, "  hl=%.3f" % float(m._marco_mano("Right").get("hl", 0.0)))
	get_tree().quit()
