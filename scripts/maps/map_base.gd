class_name MapBase
extends Node3D
## Utilidades comunes de los mapas (box, cyl, ring, polar, materiales, arboles).

const AP := 31.0
const ARENA_R := 29.5

var colliders: Array = []
var lights: Array[OmniLight3D] = []
var _t := 0.0
var rng := RandomNumberGenerator.new()

static var _nat: Node3D
static var _nat_parts := {}


func R(a: float, b: float) -> float:
	return rng.randf_range(a, b)


func polar(a: float, r: float, y := 0.0) -> Vector3:
	return Vector3(sin(a) * r, y, cos(a) * r)


func tex(name: String) -> Texture2D:
	for d in ["tex", "tex_hd"]:
		var p := "res://assets/%s/%s.jpg" % [d, name]
		if ResourceLoader.exists(p):
			return load(p)
	return null


func mat(c: Color, rough := 0.85, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func tex_mat(name: String, uv := Vector3(1, 1, 1), tint := Color.WHITE, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(name + "_c")
	var n := tex(name + "_n")
	if n:
		m.normal_enabled = true
		m.normal_texture = n
		m.normal_scale = 0.8
	m.albedo_color = tint
	m.roughness = rough
	m.uv1_scale = uv
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func gold() -> StandardMaterial3D:
	var m := mat(Color8(0xd4, 0xa0, 0x40), 0.35, 0.85)
	m.emission_enabled = true
	m.emission = Color8(0x2a, 0x1a, 0x04)
	m.emission_energy_multiplier = 0.6
	return m


func emissive(c: Color, e: Color, k := 1.2) -> StandardMaterial3D:
	var m := mat(c)
	m.emission_enabled = true
	m.emission = e
	m.emission_energy_multiplier = k
	return m


func add_mesh(mesh: Mesh, m: Material, pos: Vector3, ry := 0.0, shadow := true, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(mi)
	mi.position = pos
	mi.rotation.y = ry
	return mi


func box(w: float, h: float, d: float, m: Material, x: float, y: float, z: float, ry := 0.0, shadow := true, parent: Node = null) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	return add_mesh(bm, m, Vector3(x, y, z), ry, shadow, parent)


func cyl(r1: float, r2: float, h: float, m: Material, pos: Vector3, seg := 24, parent: Node = null) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r1
	cm.bottom_radius = r2
	cm.height = h
	cm.radial_segments = seg
	return add_mesh(cm, m, pos, 0.0, true, parent)


func cone(r: float, h: float, m: Material, pos: Vector3, seg := 12) -> MeshInstance3D:
	return cyl(0.0, r, h, m, pos, seg)


func ring(r0: float, r1: float, m: Material, y := 0.012, seg := 96, a0 := 0.0, a1 := TAU) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in seg:
		var t0 := a0 + (a1 - a0) * i / seg
		var t1 := a0 + (a1 - a0) * (i + 1) / seg
		var p0 := Vector3(sin(t0) * r0, 0, cos(t0) * r0)
		var p1 := Vector3(sin(t0) * r1, 0, cos(t0) * r1)
		var p2 := Vector3(sin(t1) * r1, 0, cos(t1) * r1)
		var p3 := Vector3(sin(t1) * r0, 0, cos(t1) * r0)
		for p in [p0, p2, p1, p0, p3, p2]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p.x, p.z) * 0.25)
			st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position.y = y
	return mi


func disc(r: float, m: Material, y := 0.0, seg := 96) -> MeshInstance3D:
	return ring(0.0, r, m, y, seg)


func ground_body(r: float) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(r * 2.2, 1.0, r * 2.2)
	cs.shape = sh
	cs.position.y = -0.5
	body.add_child(cs)
	add_child(body)


func arena_wall(r: float) -> void:
	# Borde invisible: el jugador no sale de la arena
	for i in 24:
		var a := TAU * i / 24.0
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(2.0 * r * sin(PI / 24.0) + 0.4, 6.0, 1.0)
		cs.shape = sh
		body.add_child(cs)
		body.position = polar(a, r + 0.5, 3.0)
		body.rotation.y = a
		add_child(body)


func collider(p: Vector3, r: float, h: float, solid := true) -> void:
	colliders.append({"x": p.x, "z": p.z, "r": r, "h": h})
	if solid:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = r
		sh.height = h
		cs.shape = sh
		cs.position.y = h * 0.5
		body.add_child(cs)
		body.position = Vector3(p.x, 0, p.z)
		add_child(body)


func place(model: String, pos: Vector3, ry := 0.0, sc := 1.0) -> Node3D:
	var p := "res://assets/models/%s.glb" % model
	if not ResourceLoader.exists(p):
		return null
	var n: Node3D = (load(p) as PackedScene).instantiate()
	add_child(n)
	n.position = pos
	n.rotation.y = ry
	n.scale = Vector3.ONE * sc
	return n


func lamp(p: Vector3, c: Color, energy := 1.6, rng_m := 11.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = energy
	l.omni_range = rng_m
	add_child(l)
	l.position = p
	lights.append(l)
	return l


func environment(we: WorldEnvironment, sun: DirectionalLight3D, e: Dictionary) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = e.get("top", (e["hs"] as Color).darkened(0.35))
	sm.sky_horizon_color = e.get("hor", e["fog"])
	sm.ground_bottom_color = e["hg"]
	sm.ground_horizon_color = e.get("hor", e["fog"])
	sm.sun_angle_max = 20.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = float(e["hi"]) * 1.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = e["ex"]
	env.fog_enabled = true
	env.fog_light_color = e["fog"]
	env.fog_density = float(e["fd"]) * 0.6
	env.fog_sky_affect = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.ssao_enabled = true
	env.ssao_intensity = 1.2
	we.environment = env
	sun.light_color = e["sc"]
	sun.light_energy = e["si"]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	sun.look_at_from_position(e["sp"], Vector3.ZERO, Vector3.UP)


# ------------------------------------------------------------------
# Arboles y plantas reales (naturaleza.glb, natPlant de la web)
# ------------------------------------------------------------------

static func nat_parts(kind: String) -> Array:
	if _nat_parts.has(kind):
		return _nat_parts[kind]
	if _nat == null:
		var ps: PackedScene = load("res://assets/models/naturaleza.glb")
		_nat = ps.instantiate() if ps else Node3D.new()
	var out := []
	var lo := INF
	var hi := -INF
	var bx := AABB()
	var first := true
	for n in _all(_nat):
		if n is MeshInstance3D and ("|" + kind + "|") in str(n.name) or (n is MeshInstance3D and str(n.name).ends_with("|" + kind)):
			var mi := n as MeshInstance3D
			var tr := _nat_xf(mi)
			var bb := tr * mi.get_aabb()
			lo = minf(lo, bb.position.y)
			hi = maxf(hi, bb.end.y)
			bx = bb if first else bx.merge(bb)
			first = false
			out.append([mi.mesh, tr])
	var c := bx.get_center()
	var res := {"parts": out, "h": maxf(0.01, hi - lo) if out.size() > 0 else 1.0, "c": Vector3(c.x, lo if out.size() > 0 else 0.0, c.z)}
	_nat_parts[kind] = [res]
	return [res]


static func _nat_xf(n: Node3D) -> Transform3D:
	var t := n.transform
	var p := n.get_parent()
	while p and p != _nat:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _nat_xf_of(n: Node3D, root: Node) -> Transform3D:
	var t := n.transform
	var p := n.get_parent()
	while p and p != root:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _all(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all(c))
	return out


## Planta varios arboles iguales con MultiMesh (rapido aunque sean muchos).
func plant(kind: String, spots: Array) -> void:
	var info: Dictionary = nat_parts(kind)[0]
	var parts: Array = info["parts"]
	if parts.is_empty():
		return
	for part in parts:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part[0]
		mm.instance_count = spots.size()
		for i in spots.size():
			var s: Dictionary = spots[i]
			var k: float = float(s["h"]) / float(info["h"])
			var b := Basis(Vector3.UP, float(s.get("ry", R(0, TAU)))).scaled(Vector3.ONE * k)
			var tr := Transform3D(b, Vector3(s["x"], float(s.get("y", 0.0)), s["z"]))
			var center := Transform3D(Basis.IDENTITY, -(info["c"] as Vector3))
			mm.set_instance_transform(i, tr * center * (part[1] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mmi)


func tick(dt: float) -> void:
	_t += dt
	for i in lights.size():
		if lights[i].has_meta("flicker"):
			lights[i].light_energy = float(lights[i].get_meta("flicker")) + sin(_t * 9.0 + i * 1.7) * 0.2 + sin(_t * 23.0 + i) * 0.1
