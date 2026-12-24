extends Node
# vuelca las animaciones de cada enemigo tal como las arma el juego (poses globales de cada hueso)
# y su arma en la mano (malla + posicion respecto a la mano)
const ARMA := {"lancero": ["lanza_orco", "lanza"], "arquero": ["arco", "arco"], "rompe": ["martillo_luc", "hacha"], "rompescudos": ["martillo_luc", "hacha"], "pesado": ["martillo_luc", "hacha"], "chaman": ["baculo", "hacha"]}
func _ready():
	for nm in OS.get_cmdline_user_args():
		var m := CharacterModel.new()
		add_child(m)
		m.setup(nm if nm == "general" else "race_" + nm)
		var arma := ["espada", "espada"] if nm == "general" else ["hacha_luc", "hacha"]
		for k in ARMA:
			if k in nm:
				arma = ARMA[k]
		if arma[0] == "arco":
			m.set_bow("horda", false)
		else:
			m.set_weapon(arma[0], "rayo" if nm == "general" else "fuego")
		m.bloqueo_propio(arma[1])
		var ap: AnimationPlayer = m.player
		var sk: Skeleton3D = m.skel
		for c in m.find_children("*", "SkeletonModifier3D", true, false):
			c.free()
		ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		var out := {"bones": [], "rest": [], "anims": {}, "armas": []}
		for i in sk.get_bone_count():
			out["bones"].append(sk.get_bone_name(i))
			out["rest"].append(_m(sk.get_bone_global_rest(i)))
		var j := 0
		for w in [m.weapon_r, m.weapon_l]:
			if w == null or not is_instance_valid(w):
				continue
			var ba: Node = w
			while ba and not (ba is BoneAttachment3D):
				ba = ba.get_parent()
			var rel: Transform3D = SiegeCrowd._rel(w, ba)
			var t0: Transform3D = w.transform
			w.transform = Transform3D.IDENTITY
			var doc := GLTFDocument.new()
			var st := GLTFState.new()
			var f := "/tmp/en/arma_%s_%d.glb" % [nm, j]
			if doc.append_from_scene(w, st) == OK and doc.write_to_filesystem(st, f) == OK:
				out["armas"].append({"glb": f, "hueso": (ba as BoneAttachment3D).bone_name, "rel": _m(rel)})
			w.transform = t0
			j += 1
		for an in ap.get_animation_list():
			var a := ap.get_animation(an)
			var fr := []
			var n := maxi(1, int(round(a.length * 30.0)))
			ap.play(an, 0.0)
			for k in n + 1:
				ap.seek(minf(a.length, k / 30.0), true)
				# dedos cerrados sobre el arma, como los pone el juego en cada cuadro
				for bi in m._grip_bones:
					sk.set_bone_pose_rotation(bi, sk.get_bone_rest(bi).basis.get_rotation_quaternion() * (m._grip_bones[bi] as Quaternion))
				var pose := []
				for i in sk.get_bone_count():
					pose.append(_m(sk.get_bone_global_pose(i)))
				fr.append(pose)
			out["anims"][str(an).replace("blq/", "nuevo_")] = {"loop": a.loop_mode != Animation.LOOP_NONE, "f": fr}
		var fo := FileAccess.open("/tmp/en/%s.json" % nm, FileAccess.WRITE)
		fo.store_string(JSON.stringify(out))
		fo.close()
		print("DUMP ", nm, " anims=", out["anims"].size(), " armas=", out["armas"].size())
		m.free()
	get_tree().quit()
func _m(t: Transform3D) -> Array:
	var b := t.basis
	return [b.x.x, b.y.x, b.z.x, t.origin.x, b.x.y, b.y.y, b.z.y, t.origin.y, b.x.z, b.y.z, b.z.z, t.origin.z]
