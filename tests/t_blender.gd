extends SceneTree
func _init():
	for k in ["race_ogro_lanzador", "race_chaman_horda", "race_orco_guerrero"]:
		var m = load("res://scripts/character_model.gd").new()
		root.add_child(m)
		m.setup(k)
		if k == "race_ogro_lanzador":
			m.set_weapon("punos", "tierra")
		elif k == "race_chaman_horda":
			m.set_weapon("baculo", "luz")
		else:
			m.set_weapon("hacha_luc", "fuego")
		var ms = m._marca()
		print("T ", k, " anims ", m.player.get_animation_list().filter(func(n): return str(n).begins_with("mx_p") or str(n).begins_with("mx_cast") or n == "block"), " grip ", m._grip_bones.size(), " izq ", m._grip_izq.size(), " marca ", ms.get("arma", ""), " ", ms.get("lado", ""), " arma ", m.weapon_r != null, " blarma ", m._bl_arma, " ownblock ", m._own_block)
	quit()
