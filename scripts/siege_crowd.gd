class_name SiegeCrowd
extends RefCounted
## Multitud del asedio (CROWD de la web): cada tipo de soldado se "hornea"
## en unas pocas poses estaticas (quieto, paso A, paso B, preparar, golpe,
## escudo) y se dibuja con MultiMesh, asi caben miles en pantalla.

const POSES := [["idle", 0.0], ["walk", 0.12], ["walk", 0.45], ["slash", 0.25], ["slash", -1.0], ["block", 0.35], ["walk", 0.29], ["walk", 0.62]]
const P_IDLE := 0
const P_WALK_A := 1
const P_WALK_B := 2
const P_WIND := 3
const P_HIT := 4
const P_BLOCK := 5

static var cache := {}


## Devuelve un Array de Mesh (una por pose) para ese modelo con su arma.
static func poses_for(host: Node, model_name: String, weapon: String, el: String) -> Array:
	var key := "%s|%s|%s" % [model_name, weapon, el]
	if cache.has(key):
		return cache[key]
	var m := CharacterModel.new()
	m.position = Vector3(0, -500, 0)
	host.add_child(m)
	m.setup(model_name)
	# "arma+esc_luz" o "arma+esc_orco": con escudo; "arco_raza": arco y carcaj
	var wq := weapon.split("+")
	var w0: String = wq[0]
	if w0.begins_with("arco_"):
		m.set_bow(w0.substr(5), not (model_name in ["race_orco_arquero", "race_duende_arquero"]))
	elif w0 != "" and w0 != "arco":
		m.set_weapon(w0, el)
	if wq.size() > 1:
		m.set_shield(wq[1] == "esc_orco")
	var out := []
	for p in POSES:
		var clip: String = p[0]
		var t: float = p[1]
		m.shield_blk = clip == "block"
		# La horda con clips Mixamo usa su propio tajo (RMX de la web)
		if clip == "slash" and m.player and m.player.has_animation("mx_mHoriz"):
			clip = "mx_mHoriz"
			if t < 0.0:
				t = 0.6
			else:
				t = 0.3
		if m.player and m.player.has_animation(clip):
			if t < 0.0:
				t = m.hit_time(clip) + 0.05
			m.player.play(clip, 0.0)
			m.player.seek(t, true)
			m._process(0.0)
		elif m.player and m.player.has_animation("idle"):
			m.player.play("idle", 0.0)
			m.player.seek(0.0, true)
		out.append(_bake(m))
	host.remove_child(m)
	m.queue_free()
	cache[key] = out
	return out


static func _rel(n: Node3D, root: Node3D) -> Transform3D:
	var t := Transform3D.IDENTITY
	var p: Node = n
	while p and p != root:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _bake(m: CharacterModel) -> ArrayMesh:
	var am := ArrayMesh.new()
	for node in AnimRetarget._all_nodes(m):
		if not (node is MeshInstance3D):
			continue
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var skel: Skeleton3D = null
		if mi.skin and not mi.skeleton.is_empty():
			skel = mi.get_node_or_null(mi.skeleton) as Skeleton3D
		var mats: Array[Transform3D] = []
		var rigid := _rel(mi, m)
		if skel:
			var sx := _rel(skel, m)
			var sk := mi.skin
			for i in sk.get_bind_count():
				var b := sk.get_bind_bone(i)
				if b < 0:
					b = skel.find_bone(sk.get_bind_name(i))
				var bp := skel.get_bone_global_pose(b) if b >= 0 else Transform3D.IDENTITY
				mats.append(sx * bp * sk.get_bind_pose(i))
		for s in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var nv := v.size()
			var ov := PackedVector3Array()
			ov.resize(nv)
			var on := PackedVector3Array()
			on.resize(nv)
			var has_n := nr.size() == nv
			if skel and arr[Mesh.ARRAY_BONES] != null and mats.size() > 0:
				var bones: PackedInt32Array = arr[Mesh.ARRAY_BONES]
				var w: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
				var k := bones.size() / maxi(1, nv)
				for i in nv:
					var o := i * k
					var best := 0
					var bw := w[o]
					for j in range(1, k):
						if w[o + j] > bw:
							bw = w[o + j]
							best = j
					var bi := bones[o + best]
					var M: Transform3D = mats[bi] if bi < mats.size() else Transform3D.IDENTITY
					if bw > 0.8:
						ov[i] = M * v[i]
					else:
						var p := Vector3.ZERO
						var ws := 0.0
						for j in k:
							var ww := w[o + j]
							if ww < 0.05:
								continue
							var bj := bones[o + j]
							if bj < mats.size():
								p += (mats[bj] * v[i]) * ww
								ws += ww
						ov[i] = p / ws if ws > 0.0 else M * v[i]
					if has_n:
						on[i] = (M.basis * nr[i]).normalized()
			else:
				for i in nv:
					ov[i] = rigid * v[i]
					if has_n:
						on[i] = (rigid.basis * nr[i]).normalized()
			var na := []
			na.resize(Mesh.ARRAY_MAX)
			na[Mesh.ARRAY_VERTEX] = ov
			if has_n:
				na[Mesh.ARRAY_NORMAL] = on
			na[Mesh.ARRAY_TEX_UV] = arr[Mesh.ARRAY_TEX_UV]
			na[Mesh.ARRAY_INDEX] = arr[Mesh.ARRAY_INDEX]
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, na)
			var mat := mi.get_active_material(s)
			if mat:
				am.surface_set_material(am.get_surface_count() - 1, mat)
	return am
