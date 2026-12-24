extends Node3D
## Mide problemas en cada animacion de una raza: estiramiento de malla, rodillas al reves y saltos bruscos
const ORDEN := ["idle", "walk", "run", "walkB", "runB", "strL", "strR", "block", "jump"]
const MAYORES := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
var m: CharacterModel
var tris := []      # [a, b, c] indices into V
var V := []         # [mesh_idx, vert local pos, [bind idx...], [w...]]
var mis := []
var rest_len := PackedFloat32Array()
var res := {}
var h := 1.8

func _ready():
	var a := OS.get_cmdline_user_args()
	m = CharacterModel.new(); add_child(m); m.setup(a[0])
	m.set_weapon(a[1], "fuego")
	if a.size() > 2 and a[2] != "":
		m.bloqueo_propio(a[2])
	h = clampf(m.height, 1.0, 3.5)
	_preparar()
	await get_tree().process_frame
	_rest()
	var lista: Array = Array(m.player.get_animation_list())
	var clips := []
	for n in ORDEN:
		if n in lista or (n == "block" and m._blq): clips.append(n)
	for n in lista:
		var s := str(n)
		if s.begins_with("mx_") and not s in ["mx_walkB", "mx_runB", "mx_strL", "mx_strR"] and not (m.una_mano and s in CharacterModel.DOS_MANOS):
			clips.append(s)
	for cl in clips:
		await _clip(cl)
	for d in [["guardia_adelante", Vector3(0, 0, 2)], ["guardia_atras", Vector3(0, 0, -2)], ["guardia_izq", Vector3(2, 0, 0)], ["guardia_der", Vector3(-2, 0, 0)]]:
		await _guardia(d[0], d[1])
	print("DIAG ", JSON.stringify({"raza": a[0], "h": h, "clips": res}))
	get_tree().quit()

func _preparar():
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var msh: Mesh = (mi as MeshInstance3D).mesh
		if mi.skin == null or msh == null or not (msh is ArrayMesh): continue
		if mi.get_parent() is BoneAttachment3D: continue
		mis.append(mi)
	var rng := RandomNumberGenerator.new(); rng.seed = 7
	for k in mis.size():
		var mi: MeshInstance3D = mis[k]
		var msh: ArrayMesh = mi.mesh
		for si in msh.get_surface_count():
			var ar := msh.surface_get_arrays(si)
			var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]
			var bo = ar[Mesh.ARRAY_BONES]; var we = ar[Mesh.ARRAY_WEIGHTS]
			if bo == null or we == null: continue
			var nb: int = bo.size() / vs.size()
			var ix: PackedInt32Array = ar[Mesh.ARRAY_INDEX]
			var ntri := ix.size() / 3
			var cnt := mini(ntri, int(2500 / maxf(1.0, mis.size())))
			var memo := {}
			for q in cnt:
				var t := rng.randi_range(0, ntri - 1)
				var tri := []
				for e in 3:
					var vi: int = ix[t * 3 + e]
					var key := "%d_%d_%d" % [k, si, vi]
					if not memo.has(key):
						var bs := []; var ws := []
						for j in nb:
							if float(we[vi * nb + j]) > 0.001:
								bs.append(int(bo[vi * nb + j])); ws.append(float(we[vi * nb + j]))
						memo[key] = V.size(); V.append([k, vs[vi], bs, ws])
					tri.append(memo[key])
				tris.append(tri)

func _bindmap(mi: MeshInstance3D) -> Array:
	var sk: Skin = mi.skin
	var out := []
	for b in sk.get_bind_count():
		var bi := sk.get_bind_bone(b)
		if bi < 0: bi = m.skel.find_bone(sk.get_bind_name(b))
		out.append([bi, sk.get_bind_pose(b)])
	return out

var _bm := []
func _skin() -> PackedVector3Array:
	if _bm.is_empty():
		for mi in mis: _bm.append(_bindmap(mi))
	var gp := {}
	var P := PackedVector3Array(); P.resize(V.size())
	for i in V.size():
		var v: Array = V[i]
		var acc := Vector3.ZERO
		var bm: Array = _bm[v[0]]
		for j in (v[2] as Array).size():
			var bx: Array = bm[v[2][j]]
			var bi: int = bx[0]
			if not gp.has(bi): gp[bi] = m.skel.get_bone_global_pose(bi)
			acc += (gp[bi] * (bx[1] as Transform3D) * (v[1] as Vector3)) * float(v[3][j])
		P[i] = acc
	return P

func _rest():
	m.player.stop()
	m.skel.reset_bone_poses()
	var P := _skin()
	rest_len.resize(tris.size() * 3)
	for t in tris.size():
		var tr: Array = tris[t]
		for e in 3:
			rest_len[t * 3 + e] = maxf(1e-5, P[tr[e]].distance_to(P[tr[(e + 1) % 3]]))

func _region(t: int) -> String:
	var v: Array = V[tris[t][0]]
	var bm: Array = _bm[v[0]]
	var bj := 0
	for j in (v[3] as Array).size():
		if v[3][j] > v[3][bj]: bj = j
	return AnimRetarget.norm(m.skel.get_bone_name(bm[v[2][bj]][0]))

var _prev := {}
func _medir(cl: String, tm: float) -> Dictionary:
	var P := _skin()
	var malos := 0; var peor := 1.0; var peor_t := -1
	for t in tris.size():
		var tr: Array = tris[t]
		var mx := 0.0; var mn := 99.0
		for e in 3:
			if rest_len[t * 3 + e] < 0.006 * h: continue
			var r := P[tr[e]].distance_to(P[tr[(e + 1) % 3]]) / rest_len[t * 3 + e]
			mx = maxf(mx, r); mn = minf(mn, r)
		var sev := maxf(mx, 1.0 / maxf(mn, 0.01))
		if mx == 0.0: continue
		if mx > 1.8 or mn < 0.4: malos += 1
		if sev > peor: peor = sev; peor_t = t
	var out := {"t": snappedf(tm, 0.01), "estirada": snappedf(100.0 * malos / maxf(1, tris.size()), 0.1), "peor": snappedf(peor, 0.01), "zona": _region(peor_t) if peor_t >= 0 else ""}
	# rodillas al reves
	var fw := m.global_transform.basis.z.normalized()
	var rod := []
	for sd in ["Left", "Right"]:
		var hb := m._bone(sd + "UpLeg"); var kb := m._bone(sd + "Leg"); var fb := m._bone(sd + "Foot")
		if hb < 0 or kb < 0 or fb < 0: continue
		var H := m._bw(hb); var K := m._bw(kb); var F := m._bw(fb)
		var ang := rad_to_deg((K - H).angle_to(F - K))
		var off := (K - (H + F) * 0.5).dot(fw)
		var de_pie := m._bw(m._bone("Hips")).y - m.global_position.y > 0.38 * h
		if de_pie and ang > 20.0 and off < -0.03 * h: rod.append(sd)
	if not rod.is_empty(): out["rodilla_al_reves"] = rod
	# saltos bruscos entre muestras seguidas
	var saltos := []
	for bn in MAYORES:
		var bi := m._bone(bn)
		if bi < 0: continue
		var q := m.skel.get_bone_global_pose(bi).basis.get_rotation_quaternion()
		if _prev.has(bn) and rad_to_deg(q.angle_to(_prev[bn])) > 75.0: saltos.append(bn)
		_prev[bn] = q
	if not saltos.is_empty(): out["salto"] = saltos
	return out

func _guardar(cl: String, ms: Array):
	var peor := {}
	var est := 0.0; var rod := 0; var sal := 0
	for x in ms:
		if peor.is_empty() or float(x["peor"]) > float(peor["peor"]): peor = x
		est = maxf(est, float(x["estirada"]))
		if x.has("rodilla_al_reves"): rod += 1
		if x.has("salto"): sal += 1
	res[cl] = {"estirada_max_%": est, "peor": peor.get("peor", 1.0), "zona": peor.get("zona", ""), "t_peor": peor.get("t", 0), "rodilla_al_reves": rod, "saltos": sal, "muestras": ms.size(), "detalle_saltos": ms.filter(func(x): return x.has("salto")).map(func(x): return [x["t"], x["salto"]]).slice(0, 3)}

func _clip(cl: String):
	var an := m.player.get_animation("blq/block" if cl == "block" and m._blq else cl)
	if an == null: return
	var L: float = an.length
	var n := clampi(int(L * 15.0), 6, 40)
	var ms := []
	_prev = {}
	for i in n:
		var tm := L * float(i) / float(n)
		m._lz_w = 1.0
		m.drive(cl, tm)
		await get_tree().process_frame
		if i == 0:
			for w in 6: await get_tree().process_frame
			m.drive(cl, tm); await get_tree().process_frame
			_prev = {}
		ms.append(_medir(cl, tm))
	_guardar(cl, ms)

func _guardia(nombre: String, mv: Vector3):
	var ms := []
	_prev = {}
	for i in 45:
		m.guard_pose(null, -10.0, mv, 3.0)
		await get_tree().process_frame
		if i == 8: _prev = {}
		if i % 3 == 0 and i >= 8: ms.append(_medir(nombre, i / 60.0))
	m.guard_off()
	_guardar(nombre, ms)
