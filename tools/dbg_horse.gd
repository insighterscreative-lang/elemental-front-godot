extends SceneTree
func _init():
	var ps: PackedScene = load("res://assets/models/caballo.glb")
	var h = ps.instantiate()
	root.add_child(h)
	var ap := AnimRetarget.find_player(h)
	ap.play("c_Canter")
	ap.seek(0.2, true)
	var sk: Skeleton3D = h.find_child("Skeleton3D", true, false)
	var mi: MeshInstance3D = h.find_child("node_0", true, false)
	var skin := mi.skin
	var mats := []
	for i in skin.get_bind_count():
		var b := skin.get_bind_bone(i)
		if b < 0:
			b = sk.find_bone(skin.get_bind_name(i))
		mats.append(sk.global_transform * sk.get_bone_global_pose(b) * skin.get_bind_pose(i))
	var arr := mi.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
	var w: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
	var k := bones.size() / v.size()
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := -lo
	for i in range(0, v.size(), 7):
		var p: Vector3 = mats[bones[i * k]] * v[i]
		lo = lo.min(p)
		hi = hi.max(p)
	print("skinned aabb lo=", lo, " hi=", hi, " size=", hi - lo)
	print("bone0 ", sk.get_bone_name(0), " rest=", sk.get_bone_rest(0))
	quit()
