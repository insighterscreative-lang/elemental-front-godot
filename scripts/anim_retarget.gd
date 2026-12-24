class_name AnimRetarget
extends RefCounted
## Pasa animaciones de Mixamo de un esqueleto a otro.
## Misma idea que knClips() en la web: por cada hueso se toma cuanto giro
## respecto a su pose de reposo en el esqueleto origen y se aplica ese mismo
## giro (en espacio global) sobre la pose de reposo del esqueleto destino.

const FPS := 30.0

static var _src_cache := {}
static var debug := ""


static func norm(bone: String) -> String:
	var n := bone
	var i := n.find("mixamorig")
	if i >= 0:
		n = n.substr(i + 9)
		while n.length() > 0 and (n[0] == ":" or n[0] == "_" or n[0].is_valid_int()):
			n = n.substr(1)
	return n


static func find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var s := find_skeleton(c)
		if s:
			return s
	return null


static func find_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var p := find_player(c)
		if p:
			return p
	return null


## Carga (una sola vez) un archivo de animaciones fuente.
static func source(path: String) -> Dictionary:
	if _src_cache.has(path):
		return _src_cache[path]
	var out := {}
	var ps: PackedScene = load(path)
	if ps == null:
		push_warning("No se pudo cargar " + path)
		_src_cache[path] = out
		return out
	var inst := ps.instantiate()
	var sk := find_skeleton(inst)
	var ap := find_player(inst)
	if sk and ap:
		out = {"node": inst, "skel": sk, "player": ap}
	_src_cache[path] = out
	return out


## Devuelve una Animation lista para el esqueleto destino.
## dst_path: ruta del Skeleton3D relativa al root_node del AnimationPlayer destino.
## En las razas el torso, cuello y cabeza no se calibran por direccion del hueso hijo:
## cada modelo tiene sus huesos del torso puestos distinto y la calibracion los agachaba
static var sin_cal_torso := false


static func _es_torso(n: String) -> bool:
	return n.begins_with("Spine") or n == "Neck" or n == "Head"


static func retarget(src_path: String, clip: String, dst: Skeleton3D, dst_path: String, loop := true, keep_hips := false, mano_medio := false) -> Animation:
	var S := source(src_path)
	if S.is_empty():
		return null
	var ssk: Skeleton3D = S["skel"]
	var sap: AnimationPlayer = S["player"]
	if not sap.has_animation(clip):
		return null
	var a: Animation = sap.get_animation(clip)

	# Mapa nombre normalizado -> indice
	var smap := {}
	for i in ssk.get_bone_count():
		smap[norm(ssk.get_bone_name(i))] = i
	var tmap := {}
	for i in dst.get_bone_count():
		tmap[i] = smap.get(norm(dst.get_bone_name(i)), -1)

	# Pistas de rotacion/posicion del origen por hueso
	var rot_tr := {}
	var pos_tr := {}
	for t in a.get_track_count():
		var p := a.track_get_path(t)
		if p.get_subname_count() == 0:
			continue
		var bi := ssk.find_bone(p.get_concatenated_subnames())
		if bi < 0:
			continue
		match a.track_get_type(t):
			Animation.TYPE_ROTATION_3D:
				rot_tr[bi] = t
			Animation.TYPE_POSITION_3D:
				pos_tr[bi] = t

	if debug == "" or rot_tr.size() < 3:
		var mapped := 0
		for i in tmap:
			if int(tmap[i]) >= 0:
				mapped += 1
		var tys := []
		for t in mini(8, a.get_track_count()):
			tys.append("%d:%s" % [a.track_get_type(t), str(a.track_get_path(t)).get_slice(":", 1)])
		debug = "tipos=" + ",".join(tys) + " largo=%.2f " % a.length + "pistas=%d rot=%d pos=%d huesos_dst=%d mapeados=%d ej_pista=%s ej_dst=%s" % [a.get_track_count(), rot_tr.size(), pos_tr.size(), dst.get_bone_count(), mapped, str(a.track_get_path(0)) if a.get_track_count() > 0 else "-", dst.get_bone_name(0)]

	# Rotaciones globales de reposo
	var sgr := []
	for i in ssk.get_bone_count():
		sgr.append(ssk.get_bone_global_rest(i).basis.get_rotation_quaternion())
	var tgr := []
	for i in dst.get_bone_count():
		tgr.append(dst.get_bone_global_rest(i).basis.get_rotation_quaternion())

	var s_hips: int = smap.get("Hips", -1)
	var t_hips := -1
	for i in dst.get_bone_count():
		if norm(dst.get_bone_name(i)) == "Hips":
			t_hips = i
			break
	var hk := 1.0
	if s_hips >= 0 and t_hips >= 0:
		var sy := ssk.get_bone_rest(s_hips).origin.y
		var ty := dst.get_bone_rest(t_hips).origin.y
		if absf(sy) > 0.0001:
			hk = ty / sy

	var out := Animation.new()
	out.length = a.length
	out.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	var otr := {}
	for i in dst.get_bone_count():
		var ti := out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(ti, NodePath(dst_path + ":" + dst.get_bone_name(i)))
		otr[i] = ti
	var hip_tr := -1
	if t_hips >= 0 and not keep_hips:
		hip_tr = out.add_track(Animation.TYPE_POSITION_3D)
		out.track_set_path(hip_tr, NodePath(dst_path + ":" + dst.get_bone_name(t_hips)))

	# Hijo de cada hueso (para corregir la direccion como hacia la web)
	var tchild := {}
	var schild := {}
	for i in dst.get_bone_count():
		var si: int = tmap[i]
		if si < 0 or norm(dst.get_bone_name(i)) == "Hips":
			continue
		var kids := dst.get_bone_children(i)
		if kids.is_empty():
			continue
		var tc: int = kids[0]
		if mano_medio and norm(dst.get_bone_name(i)).ends_with("Hand"):
			# la mano se orienta con el dedo medio, no con el pulgar
			for kc in kids:
				if "Middle1" in dst.get_bone_name(kc):
					tc = kc
		var sc: int = tmap[tc]
		if sc < 0 or ssk.get_bone_parent(sc) != si:
			continue
		tchild[i] = dst.get_bone_rest(tc).origin
		schild[i] = ssk.get_bone_rest(sc).origin
		if tchild[i].length() < 1e-5 or schild[i].length() < 1e-5:
			tchild.erase(i)
			schild.erase(i)

	var nf := maxi(2, int(round(a.length * FPS)) + 1)
	var sg := []
	sg.resize(ssk.get_bone_count())
	var tg := []
	tg.resize(dst.get_bone_count())
	for f in nf:
		var tm := minf(a.length, float(f) / FPS)
		# Pose global del origen
		for i in ssk.get_bone_count():
			var lq: Quaternion
			if rot_tr.has(i):
				lq = a.rotation_track_interpolate(rot_tr[i], tm)
			else:
				lq = ssk.get_bone_rest(i).basis.get_rotation_quaternion()
			var par := ssk.get_bone_parent(i)
			sg[i] = (sg[par] * lq) if (par >= 0 and sg[par] != null) else lq
		# Pose destino
		for i in dst.get_bone_count():
			var par := dst.get_bone_parent(i)
			var pg: Quaternion = tg[par] if (par >= 0 and tg[par] != null) else Quaternion.IDENTITY
			var si: int = tmap[i]
			var want: Quaternion
			if keep_hips and i == t_hips:
				# Como en la web: los ataques no tocan la cadera (filtran Hips)
				want = pg * dst.get_bone_rest(i).basis.get_rotation_quaternion()
			elif si >= 0:
				var d: Quaternion = sg[si] * (sgr[si] as Quaternion).inverse()
				want = d * tgr[i]
				if tchild.has(i) and not (sin_cal_torso and _es_torso(norm(dst.get_bone_name(i)))):
					var kd: Vector3 = (want * (tchild[i] as Vector3)).normalized()
					var xd: Vector3 = ((sg[si] as Quaternion) * (schild[i] as Vector3)).normalized()
					if kd.dot(xd) < 0.9999:
						want = Quaternion(kd, xd) * want
			else:
				want = pg * dst.get_bone_rest(i).basis.get_rotation_quaternion()
			tg[i] = want.normalized()
			var local: Quaternion = (pg.inverse() * want).normalized()
			out.rotation_track_insert_key(otr[i], tm, local)
		if hip_tr >= 0 and not keep_hips:
			var hp := ssk.get_bone_rest(s_hips).origin
			if pos_tr.has(s_hips):
				hp = a.position_track_interpolate(pos_tr[s_hips], tm)
			out.position_track_insert_key(hip_tr, tm, hp * hk)
	return out



## Version fiel a kClip() de la web: rotaciones locales con calibracion por
## direccion del hueso hijo, usando el reposo del esqueleto xbot como origen.
## La cadera no se toca (la web filtra Hips en los clips de ataque).
static func retarget_local(src_path: String, clip: String, dst: Skeleton3D, dst_path: String, rest_path: String, loop := false, legs := true, with_hips := false) -> Animation:
	var S := source(src_path)
	var R := source(rest_path)
	if S.is_empty() or R.is_empty():
		return null
	var sap: AnimationPlayer = S["player"]
	var ssk: Skeleton3D = S["skel"]
	var xsk: Skeleton3D = R["skel"]
	if not sap.has_animation(clip):
		return null
	var a: Animation = sap.get_animation(clip)
	# La web usa la pose de enlace del skin (Skeleton.pose()) como reposo en kClip
	var X := _rest_info(xsk, true)
	var K := _rest_info(dst, true)
	var out := Animation.new()
	out.length = a.length
	out.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	for t in a.get_track_count():
		if a.track_get_type(t) != Animation.TYPE_ROTATION_3D:
			continue
		var p := a.track_get_path(t)
		if p.get_subname_count() == 0:
			continue
		var n := norm(p.get_concatenated_subnames())
		if (n == "Hips" and not with_hips) or not X.has(n) or not K.has(n):
			continue
		# Version "U" de la web: sin piernas (las pone la animacion de caminar)
		if not legs and ("UpLeg" in n or n.ends_with("Leg") or "Foot" in n or "Toe" in n):
			continue
		var x: Dictionary = X[n]
		var k: Dictionary = K[n]
		var xp: Quaternion = (X[x["par"]]["q"] as Quaternion) if x["par"] != "" and X.has(x["par"]) else Quaternion.IDENTITY
		var kp: Quaternion = (K[k["par"]]["q"] as Quaternion) if k["par"] != "" and K.has(k["par"]) else Quaternion.IDENTITY
		var A: Quaternion = kp.inverse() * _cal(X, K, k["par"]).inverse() * xp
		var B: Quaternion = (x["q"] as Quaternion).inverse() * _cal(X, K, n) * (k["q"] as Quaternion)
		var ti := out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(ti, NodePath(dst_path + ":" + str(k["name"])))
		var nf := maxi(2, int(round(a.length * FPS)) + 1)
		for f in nf:
			var tm := minf(a.length, float(f) / FPS)
			var q: Quaternion = a.rotation_track_interpolate(t, tm)
			out.rotation_track_insert_key(ti, tm, (A * q * B).normalized())
	return out


static func _bind_globals(sk: Skeleton3D) -> Array:
	var skin: Skin = null
	for c in sk.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.skin:
			skin = mi.skin
			break
	var g := []
	g.resize(sk.get_bone_count())
	var have := []
	have.resize(sk.get_bone_count())
	have.fill(false)
	if skin:
		for b in skin.get_bind_count():
			var bi := skin.get_bind_bone(b)
			if bi < 0:
				bi = sk.find_bone(skin.get_bind_name(b))
			if bi >= 0 and bi < g.size():
				g[bi] = skin.get_bind_pose(b).affine_inverse()
				have[bi] = true
	# Huesos sin enlace: los del padre con su reposo local
	for i in sk.get_bone_count():
		if not have[i]:
			var par := sk.get_bone_parent(i)
			g[i] = (g[par] as Transform3D) * sk.get_bone_rest(i) if par >= 0 and g[par] != null else sk.get_bone_global_rest(i)
	return g


static func _rest_info(sk: Skeleton3D, bind := false) -> Dictionary:
	var out := {}
	var bg := _bind_globals(sk) if bind else []
	for i in sk.get_bone_count():
		var n := norm(sk.get_bone_name(i))
		var par := sk.get_bone_parent(i)
		var kids := sk.get_bone_children(i)
		var gt: Transform3D = bg[i] if bind else sk.get_bone_global_rest(i)
		out[n] = {
			"name": sk.get_bone_name(i),
			"q": gt.basis.get_rotation_quaternion(),
			"p": gt.origin,
			"par": norm(sk.get_bone_name(par)) if par >= 0 else "",
			"ch": norm(sk.get_bone_name(kids[0])) if kids.size() > 0 else "",
		}
	return out


static func _cal(X: Dictionary, K: Dictionary, n: String) -> Quaternion:
	if n == "" or n == "Hips" or not X.has(n) or not K.has(n) or (sin_cal_torso and _es_torso(n)):
		return Quaternion.IDENTITY
	var x: Dictionary = X[n]
	var k: Dictionary = K[n]
	if x["ch"] == "" or k["ch"] == "" or not X.has(x["ch"]) or not K.has(k["ch"]):
		return Quaternion.IDENTITY
	var dx: Vector3 = ((X[x["ch"]]["p"] as Vector3) - (x["p"] as Vector3)).normalized()
	var dk: Vector3 = ((K[k["ch"]]["p"] as Vector3) - (k["p"] as Vector3)).normalized()
	if dx.length_squared() < 0.5 or dk.length_squared() < 0.5 or dk.dot(dx) > 0.99999:
		return Quaternion.IDENTITY
	return Quaternion(dk, dx)


static func _all_nodes(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all_nodes(c))
	return out


## Copia en vivo la pose actual de un esqueleto a otro (misma idea que retarget,
## pero cuadro a cuadro). `cache` guarda el mapa de huesos entre llamadas.
static func copiar_pose(ssk: Skeleton3D, dst: Skeleton3D, cache: Dictionary) -> void:
	if cache.get("src") != ssk:
		cache.clear()
		cache["src"] = ssk
		var smap := {}
		for i in ssk.get_bone_count():
			smap[norm(ssk.get_bone_name(i))] = i
		var tmap := []
		var tgr := []
		for i in dst.get_bone_count():
			tmap.append(smap.get(norm(dst.get_bone_name(i)), -1))
			tgr.append(dst.get_bone_global_rest(i).basis.get_rotation_quaternion())
		var sgr := []
		for i in ssk.get_bone_count():
			sgr.append(ssk.get_bone_global_rest(i).basis.get_rotation_quaternion())
		var tch := {}
		var sch := {}
		var th := -1
		for i in dst.get_bone_count():
			if norm(dst.get_bone_name(i)) == "Hips":
				th = i
			var si: int = tmap[i]
			var kids := dst.get_bone_children(i)
			if si < 0 or kids.is_empty() or norm(dst.get_bone_name(i)) == "Hips":
				continue
			var sc: int = tmap[kids[0]]
			if sc < 0 or ssk.get_bone_parent(sc) != si:
				continue
			var a := dst.get_bone_rest(kids[0]).origin
			var b := ssk.get_bone_rest(sc).origin
			if a.length() > 1e-5 and b.length() > 1e-5:
				tch[i] = a
				sch[i] = b
		var sh: int = smap.get("Hips", -1)
		var hk := 1.0
		if sh >= 0 and th >= 0 and absf(ssk.get_bone_rest(sh).origin.y) > 1e-4:
			hk = dst.get_bone_rest(th).origin.y / ssk.get_bone_rest(sh).origin.y
		cache.merge({"tmap": tmap, "tgr": tgr, "sgr": sgr, "tch": tch, "sch": sch, "th": th, "sh": sh, "hk": hk})
	var tmap: Array = cache["tmap"]
	var tgr: Array = cache["tgr"]
	var sgr: Array = cache["sgr"]
	var tch: Dictionary = cache["tch"]
	var sch: Dictionary = cache["sch"]
	var sg := []
	sg.resize(ssk.get_bone_count())
	for i in ssk.get_bone_count():
		var p := ssk.get_bone_parent(i)
		var lq := ssk.get_bone_pose_rotation(i)
		sg[i] = (sg[p] * lq) if p >= 0 else lq
	var tg := []
	tg.resize(dst.get_bone_count())
	for i in dst.get_bone_count():
		var p := dst.get_bone_parent(i)
		var pg: Quaternion = tg[p] if p >= 0 else Quaternion.IDENTITY
		var si: int = tmap[i]
		var want: Quaternion
		if si >= 0:
			want = (sg[si] as Quaternion) * (sgr[si] as Quaternion).inverse() * (tgr[i] as Quaternion)
			if tch.has(i):
				var kd: Vector3 = (want * (tch[i] as Vector3)).normalized()
				var xd: Vector3 = ((sg[si] as Quaternion) * (sch[i] as Vector3)).normalized()
				if kd.dot(xd) < 0.9999:
					want = Quaternion(kd, xd) * want
		else:
			want = pg * dst.get_bone_rest(i).basis.get_rotation_quaternion()
		want = want.normalized()
		tg[i] = want
		dst.set_bone_pose_rotation(i, (pg.inverse() * want).normalized())
	var th: int = cache["th"]
	var sh: int = cache["sh"]
	if th >= 0 and sh >= 0:
		dst.set_bone_pose_position(th, ssk.get_bone_pose_position(sh) * float(cache["hk"]))
