class_name CrowdAnim
extends Node3D
## Publico animado de las gradas (crowdLite de la web). Toma las figuras fijas
## que trae el escenario exportado, las quita y las reemplaza por el mismo
## publico en los mismos asientos, cambiando de pose (idle, arriba, puno,
## senala, fuerza), saltando y haciendo la ola cada 30 a 60 segundos.

const POSES := ["idle", "arriba", "puno", "senala", "fuerza"]

## Euforia del publico: sube con cada enemigo caido (PUB.hype de la web)
static var hype := 0.0

var seats: Array = []
var groups := {}  # mk -> {pose -> MultiMesh}
var wave := -1.0
var wave_t := 0.0
var t := 0.0
var _buf := {}  # MultiMesh -> PackedFloat32Array
var _cnt := {}


static func _vc(m: Mesh) -> int:
	var n := 0
	for si in m.get_surface_count():
		n += m.surface_get_array_len(si)
	return n


## file: modelo de poses; scene: escenario exportado; seat_a: angulo de la ola
func setup(file: String, scene: Node, seat_a: Callable) -> int:
	var ps: PackedScene = load("res://assets/models/%s.glb" % file)
	if ps == null:
		return 0
	var src := ps.instantiate()
	var MD := {}
	var key := {}  # "vc|alto" -> [mk, pose]
	for n in src.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		var parts := String(mi.name).split("__")
		if parts.size() < 2 or not parts[1] in POSES:
			continue
		if not MD.has(parts[0]):
			MD[parts[0]] = {}
		MD[parts[0]][parts[1]] = mi.mesh
		key["%d|%.2f" % [_vc(mi.mesh), mi.mesh.get_aabb().size.y]] = [parts[0], parts[1]]
	src.queue_free()
	if MD.is_empty() or scene == null:
		return 0
	# Busca las figuras fijas del escenario
	var inv := (scene as Node3D).global_transform.affine_inverse() if scene.is_inside_tree() else Transform3D.IDENTITY
	for n in scene.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var k = key.get("%d|%.2f" % [_vc(mi.mesh), mi.mesh.get_aabb().size.y])
		if k == null:
			continue
		if not MD[k[0]].has("_b_" + k[1]):
			MD[k[0]]["_b_" + k[1]] = mi.mesh
		var xf := _rel(mi, scene)
		var sc := xf.basis.get_scale()
		var fw := xf.basis.z
		seats.append({
			"mk": k[0], "x": xf.origin.x, "y": xf.origin.y, "z": xf.origin.z,
			"yaw": atan2(fw.x, fw.z), "sc": sc, "pose": "idle",
			"tt": randf() * 3.0, "ph": randf() * 9.0, "sp": 0.8 + randf() * 0.5,
		})
		mi.queue_free()
	if seats.is_empty():
		return 0
	# Las figuras quedaron grabadas a media animacion: el suelo de cada una es
	# el mas bajo entre sus vecinas
	var cell := {}
	for s in seats:
		var c := Vector2i(int(floor(s.x / 3.0)), int(floor(s.z / 3.0)))
		cell[c] = minf(cell.get(c, 1e9), s.y)
	for s in seats:
		var c := Vector2i(int(floor(s.x / 3.0)), int(floor(s.z / 3.0)))
		var lo := 1e9
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				var cc := Vector2i(c.x + dx, c.y + dz)
				if cell.has(cc) and absf(cell[cc] - s.y) < 0.45:
					lo = minf(lo, cell[cc])
		s.y = minf(s.y, lo)
		s["a"] = seat_a.call(s.x, s.z)
	# Un MultiMesh por figura y pose
	var per := {}
	for s in seats:
		per[s.mk] = per.get(s.mk, 0) + 1
	for mk in per:
		groups[mk] = {}
		for pn in POSES:
			# Se usa la figura del escenario si existe (mismo aspecto que antes)
			var mesh: Mesh = MD[mk].get("_b_" + pn, MD[mk].get(pn, MD[mk].get("idle")))
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = mesh
			mm.instance_count = per[mk]
			mm.visible_instance_count = 0
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(mmi)
			groups[mk][pn] = mm
			var b := PackedFloat32Array()
			b.resize(per[mk] * 12)
			_buf[mm] = b
	wave_t = 20.0 + randf() * 20.0
	_tick(0.016)
	return seats.size()


static func _rel(n: Node3D, top: Node) -> Transform3D:
	var xf := n.transform
	var p := n.get_parent()
	while p != null and p != top:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf


func _process(dt: float) -> void:
	if not is_visible_in_tree() or seats.is_empty():
		return
	_tick(minf(0.1, dt))


func _tick(dt: float) -> void:
	t += dt
	var hy := hype
	wave_t -= dt
	if wave_t <= 0.0 and wave < 0.0:
		wave = 0.0
	if wave >= 0.0:
		wave += dt * 1.9
		if wave > 6.6:
			wave = -1.0
			wave_t = 30.0 + randf() * 30.0
	for mm in _buf:
		_cnt[mm] = 0
	for s in seats:
		s.tt -= dt * (1.0 + hy * 1.5)
		var pose: String = s.pose
		if s.tt <= 0.0:
			var r := randf()
			pose = "arriba" if r < 0.3 + hy * 0.3 else ("puno" if r < 0.5 else ("senala" if r < 0.62 else ("fuerza" if r < 0.74 else "idle")))
			s.tt = 0.5 + randf() * (2.2 - hy * 1.2)
		var jy := 0.0
		var in_wave := wave >= 0.0 and absf(fposmod(s.a - wave + 9.42, 6.283) - 3.14) < 0.22
		if in_wave:
			pose = "arriba"
			jy = 0.35
		if pose == "arriba" or pose == "puno":
			jy = maxf(jy, absf(sin(t * s.sp * 5.0 + s.ph)) * (0.12 + hy * 0.22))
		else:
			jy = maxf(jy, absf(sin(t * s.sp * 2.0 + s.ph)) * 0.03)
		if not in_wave:
			s.pose = pose
		var mm: MultiMesh = groups[s.mk][pose]
		var b: PackedFloat32Array = _buf[mm]
		var i: int = _cnt[mm]
		_cnt[mm] = i + 1
		var yw: float = s.yaw + sin(t * 0.7 + s.ph) * 0.08
		var c := cos(yw)
		var sn := sin(yw)
		var sc: Vector3 = s.sc
		var o := i * 12
		# Fila por fila de la matriz 3x4 (rotacion en Y por escala)
		b[o] = c * sc.x; b[o + 1] = 0.0; b[o + 2] = sn * sc.z; b[o + 3] = s.x
		b[o + 4] = 0.0; b[o + 5] = sc.y; b[o + 6] = 0.0; b[o + 7] = s.y + jy
		b[o + 8] = -sn * sc.x; b[o + 9] = 0.0; b[o + 10] = c * sc.z; b[o + 11] = s.z
	for mm in _buf:
		var b: PackedFloat32Array = _buf[mm]
		(mm as MultiMesh).buffer = b
		(mm as MultiMesh).visible_instance_count = _cnt[mm]
