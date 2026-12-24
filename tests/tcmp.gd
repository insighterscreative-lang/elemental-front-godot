extends Node3D
## Direccion de cada hueso (en el espacio del modelo) en cada clip, para comparar razas
const H := ["Hips", "Spine", "Spine2", "Neck", "Head", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
const HIJO := {"Hips": "Spine", "Spine": "Spine1", "Spine2": "Neck", "Neck": "Head", "Head": "HeadTop_End", "LeftArm": "LeftForeArm", "LeftForeArm": "LeftHand", "LeftHand": "LeftHandMiddle1", "RightArm": "RightForeArm", "RightForeArm": "RightHand", "RightHand": "RightHandMiddle1", "LeftUpLeg": "LeftLeg", "LeftLeg": "LeftFoot", "LeftFoot": "LeftToeBase", "RightUpLeg": "RightLeg", "RightLeg": "RightFoot", "RightFoot": "RightToeBase"}
func _ready():
	var a := OS.get_cmdline_user_args()
	var m := CharacterModel.new(); add_child(m); m.setup(a[0]); m.set_weapon(a[1], "fuego")
	await get_tree().process_frame
	var out := {}
	var lista := []
	for n in m.player.get_animation_list(): lista.append(str(n))
	lista.append("REST")
	for cl: String in lista:
		if "/" in cl: continue
		var L := 0.0
		if cl != "REST": L = m.player.get_animation(cl).length
		var fr := []
		for i in 8:
			if cl == "REST":
				m.player.stop(); m.skel.reset_bone_poses()
			else:
				m.drive(cl, L * i / 8.0)
			await get_tree().process_frame
			var d := {}
			var inv := m.global_transform.affine_inverse()
			for bn: String in H:
				var b := m._bone(bn); var c := m._bone(HIJO[bn])
				if b < 0 or c < 0: continue
				var v: Vector3 = inv.basis * (m._bw(c) - m._bw(b))
				if v.length() < 1e-4: continue
				v = v.normalized()
				d[bn] = [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]
			fr.append(d)
			if cl == "REST": break
		out[cl] = fr
	print("CMP ", JSON.stringify({"raza": a[0], "c": out}))
	get_tree().quit()
