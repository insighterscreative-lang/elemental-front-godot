class_name SiegeCrowd
extends RefCounted
## Multitud del asedio (CROWD de la web): cada tipo de soldado se "hornea"
## en unas pocas poses estaticas (quieto, paso A, paso B, preparar, golpe,
## escudo) y se dibuja con MultiMesh, asi caben miles en pantalla.

## 12 cuadros como CR_FR de la web: 0 y 1 quieto, 2 a 5 paso, 6 a 9 golpe (o tensar el arco),
## 10 escudo y 11 escudo arriba. Modo: "s" segundos, "f" fraccion del clip, "h" fraccion del golpe, "r" recuperacion.
const POSES := [["idle", 0.0, "s"], ["idle", 0.5, "f"], ["walk", 0.0, "f"], ["walk", 0.25, "f"], ["walk", 0.5, "f"], ["walk", 0.75, "f"],
	["slash", 0.0, "h"], ["slash", 0.5, "h"], ["slash", 1.0, "h"], ["slash", 0.6, "r"], ["block", 0.35, "s"], ["block", 0.6, "s"]]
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
		var v: float = p[1]
		var mode: String = p[2]
		m.shield_blk = clip == "block"
		var hit := 0.0
		# La horda con clips Mixamo usa su propio tajo (RMX de la web)
		if clip == "slash" and m.player and m.player.has_animation("mx_mHoriz"):
			clip = "mx_mHoriz"
			hit = 0.6
		elif clip == "slash":
			hit = m.hit_time("slash") + 0.05
		if m.player and m.player.has_animation(clip):
			var ln := m.player.get_animation(clip).length
			var t := v
			match mode:
				"f":
					t = v * ln
				"h":
					t = v * hit
				"r":
					t = hit + v * maxf(0.0, ln - hit)
			m.player.play(clip, 0.0)
			m.player.seek(minf(t, ln), true)
			m._process(0.0)
		elif m.player and m.player.has_animation("idle"):
			m.player.play("idle", 0.0)
			m.player.seek(0.0, true)
		out.append(_bake(m))
	host.remove_child(m)
	m.queue_free()
	cache[key] = out
	return out


## Malla animada por vertices a partir de los 12 cuadros horneados (crBake de la web)
static var vat_cache := {}


static func vat_mesh(key: String, frames: Array) -> ArrayMesh:
	if vat_cache.has(key):
		return vat_cache[key]
	var base: ArrayMesh = frames[0]
	var out := ArrayMesh.new()
	var sh: Shader = load("res://shaders/crowd_vat.gdshader")
	var nf := frames.size()
	for si in base.get_surface_count():
		var a0 := base.surface_get_arrays(si)
		var n: int = (a0[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		var rows := maxi(1, ceili(n / 1024.0))
		var pf := PackedFloat32Array()
		pf.resize(1024 * rows * nf * 4)
		var nfa := PackedFloat32Array()
		nfa.resize(1024 * rows * nf * 4)
		for f in nf:
			var af: Array = (frames[f] as ArrayMesh).surface_get_arrays(si)
			var vv: PackedVector3Array = af[Mesh.ARRAY_VERTEX]
			var nn = af[Mesh.ARRAY_NORMAL]
			for i in mini(n, vv.size()):
				var o := ((f * rows + i / 1024) * 1024 + i % 1024) * 4
				pf[o] = vv[i].x
				pf[o + 1] = vv[i].y
				pf[o + 2] = vv[i].z
				pf[o + 3] = 1.0
				if nn is PackedVector3Array and i < nn.size():
					nfa[o] = nn[i].x
					nfa[o + 1] = nn[i].y
					nfa[o + 2] = nn[i].z
				else:
					nfa[o + 1] = 1.0
		var ip := Image.create_from_data(1024, rows * nf, false, Image.FORMAT_RGBAF, pf.to_byte_array())
		var inn := Image.create_from_data(1024, rows * nf, false, Image.FORMAT_RGBAF, nfa.to_byte_array())
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a0)
		var mat := ShaderMaterial.new()
		mat.shader = sh
		mat.set_shader_parameter("tPos", ImageTexture.create_from_image(ip))
		mat.set_shader_parameter("tNor", ImageTexture.create_from_image(inn))
		mat.set_shader_parameter("rows", rows)
		var om := base.surface_get_material(si)
		if om is BaseMaterial3D:
			var bm := om as BaseMaterial3D
			mat.set_shader_parameter("albedo", bm.albedo_color)
			if bm.albedo_texture:
				mat.set_shader_parameter("tex", bm.albedo_texture)
				mat.set_shader_parameter("has_tex", true)
			mat.set_shader_parameter("rough", bm.roughness)
			mat.set_shader_parameter("metal", bm.metallic)
		out.surface_set_material(si, mat)
	# La caja tiene que abarcar todos los cuadros (si no, se recorta al animar)
	vat_cache[key] = out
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
