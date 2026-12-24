extends Node
# mide cuanto se aparta cada hueso de su pose de idle en cada animacion (columna, cuello, cabeza, hombros)
func _ready():
	var tot := {}
	for nm in OS.get_cmdline_user_args():
		var m := CharacterModel.new()
		add_child(m)
		m.setup(nm if nm == "general" else "race_" + nm)
		var ap: AnimationPlayer = m.player
		var sk: Skeleton3D = m.skel
		var idle := ap.get_animation("idle") if ap.has_animation("idle") else null
		var ref := {}
		if idle:
			for t in idle.get_track_count():
				if idle.track_get_type(t) == Animation.TYPE_ROTATION_3D and idle.track_get_key_count(t) > 0:
					ref[str(idle.track_get_path(t)).get_slice(":", 1)] = idle.track_get_key_value(t, 0)
		for an in ap.get_animation_list():
			var a := ap.get_animation(an)
			for t in a.get_track_count():
				if a.track_get_type(t) != Animation.TYPE_ROTATION_3D: continue
				var bn := str(a.track_get_path(t)).get_slice(":", 1)
				var key := AnimRetarget.norm(bn)
				if not (key in ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "RightShoulder", "Hips"]): continue
				var r: Quaternion = ref.get(bn, sk.get_bone_rest(sk.find_bone(bn)).basis.get_rotation_quaternion())
				var mx := 0.0
				for k in a.track_get_key_count(t):
					mx = maxf(mx, rad_to_deg(r.angle_to(a.track_get_key_value(t, k))))
				if not tot.has(key): tot[key] = []
				tot[key].append([mx, nm + ":" + str(an)])
		m.free()
	for key in tot:
		var L: Array = tot[key]
		L.sort_custom(func(x, y): return x[0] > y[0])
		var v := L.map(func(x): return x[0]); v.sort()
		print(key, " med=", int(v[v.size() / 2]), " p90=", int(v[int(v.size() * 0.9)]), " top=", L.slice(0, 6).map(func(x): return "%s %d" % [x[1], int(x[0])]))
	get_tree().quit()
