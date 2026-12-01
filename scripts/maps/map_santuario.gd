extends Node3D
## Mapa SANTUARIO ENANO (equivale a MAPS.santuario.build en la web).
## Arena octogonal de piedra con anillos dorados, columnas y braseros.

const AP := 31.0
var CR := AP / cos(PI / 8.0)
const ARENA_R := 29.5

## Valores de ambiente de la web: niebla, cielo, sol.
const ENV := {
	"fog": Color8(0x3c, 0x3a, 0x44), "fd": 0.0068,
	"hs": Color8(0x8a, 0x94, 0xb8), "hg": Color8(0x2a, 0x1e, 0x16), "hi": 0.42,
	"sc": Color8(0xff, 0x9e, 0x60), "si": 1.4, "sp": Vector3(-40, 15, -20),
	"ex": 0.9,
}

var colliders: Array = []  # [{x,z,r,h}] para la camara, como en la web
var lights: Array[OmniLight3D] = []
var _t := 0.0


func build(world_env: WorldEnvironment, sun: DirectionalLight3D) -> void:
	_environment(world_env, sun)
	_floor()
	_rings()
	_walls()
	_pillars()
	_braziers()
	_rocks()


func _environment(we: WorldEnvironment, sun: DirectionalLight3D) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = (ENV["hs"] as Color).darkened(0.35)
	mat.sky_horizon_color = ENV["fog"]
	mat.ground_bottom_color = ENV["hg"]
	mat.ground_horizon_color = ENV["fog"]
	mat.sun_angle_max = 20.0
	sky.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = ENV["hi"] * 1.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = ENV["ex"]
	env.fog_enabled = true
	env.fog_light_color = ENV["fog"]
	env.fog_density = ENV["fd"] * 0.6
	env.fog_sky_affect = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.ssao_enabled = true
	env.ssao_intensity = 1.2
	we.environment = env

	sun.light_color = ENV["sc"]
	sun.light_energy = ENV["si"]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 70.0
	var p: Vector3 = ENV["sp"]
	sun.look_at_from_position(p, Vector3.ZERO, Vector3.UP)


func _tex(name: String) -> Texture2D:
	var p := "res://assets/tex/%s.jpg" % name
	if ResourceLoader.exists(p):
		return load(p)
	return null


func _stone_mat(c: String, uv := Vector3(1, 1, 1), tint := Color.WHITE) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = _tex(c + "_c")
	var n := _tex(c + "_n")
	if n:
		m.normal_enabled = true
		m.normal_texture = n
		m.normal_scale = 0.8
	m.albedo_color = tint
	m.roughness = 0.9
	m.uv1_scale = uv
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func _floor() -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = CR
	cm.bottom_radius = CR * 1.02
	cm.height = 2.4
	cm.radial_segments = 8
	cm.rings = 1
	mi.mesh = cm
	mi.position.y = -1.2
	mi.rotation.y = PI / 8.0
	mi.material_override = _stone_mat("plaza", Vector3(12, 12, 1))
	add_child(mi)
	# Banda interior mas clara
	var band := _ring_mesh(6.6, 14.2, _stone_mat("plaza2", Vector3(6, 6, 1), Color8(0xc8, 0xb9, 0xa2)), 96)
	band.position.y = 0.004
	add_child(band)
	# Colision del piso
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(CR * 2.2, 1.0, CR * 2.2)
	cs.shape = sh
	cs.position.y = -0.5
	body.add_child(cs)
	add_child(body)


func _gold() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color8(0x9a, 0x6a, 0x2a)
	m.metallic = 0.9
	m.roughness = 0.42
	m.emission_enabled = true
	m.emission = Color8(0x2a, 0x16, 0x04)
	m.emission_energy_multiplier = 0.6
	return m


func _rings() -> void:
	var g := _gold()
	for r in [[6.45, 6.65], [6.95, 7.05], [14.1, 14.35], [14.7, 14.8], [28.6, 28.85]]:
		var m := _ring_mesh(r[0], r[1], g, 128)
		m.position.y = 0.012
		add_child(m)


## Anillo plano (como RingGeometry de three.js).
func _ring_mesh(r0: float, r1: float, mat: Material, seg := 64) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in seg:
		var a0 := TAU * i / seg
		var a1 := TAU * (i + 1) / seg
		var p0 := Vector3(sin(a0) * r0, 0, cos(a0) * r0)
		var p1 := Vector3(sin(a0) * r1, 0, cos(a0) * r1)
		var p2 := Vector3(sin(a1) * r1, 0, cos(a1) * r1)
		var p3 := Vector3(sin(a1) * r0, 0, cos(a1) * r0)
		for p in [p0, p2, p1, p0, p3, p2]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p.x, p.z) * 0.25)
			st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func _walls() -> void:
	# Muro octogonal bajo alrededor de la arena + colision circular
	var mat := _stone_mat("ruina", Vector3(4, 1, 1))
	for i in 8:
		var a := TAU * i / 8.0
		var w := 2.0 * CR * sin(PI / 8.0)
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(w, 1.6, 1.2)
		mi.mesh = bm
		mi.material_override = mat
		var r := AP + 0.6
		mi.position = Vector3(sin(a) * r, 0.8, cos(a) * r)
		mi.rotation.y = a
		add_child(mi)
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(w + 0.5, 6.0, 1.2)
		cs.shape = sh
		body.add_child(cs)
		body.position = Vector3(sin(a) * r, 3.0, cos(a) * r)
		body.rotation.y = a
		add_child(body)


func _place(model: String, pos: Vector3, ry := 0.0, sc := 1.0, col_r := 0.0, col_h := 0.0) -> Node3D:
	var p := "res://assets/models/%s.glb" % model
	if not ResourceLoader.exists(p):
		return null
	var ps: PackedScene = load(p)
	var n: Node3D = ps.instantiate()
	n.position = pos
	n.rotation.y = ry
	n.scale = Vector3.ONE * sc
	add_child(n)
	if col_r > 0.0:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = col_r
		sh.height = col_h
		cs.shape = sh
		cs.position.y = col_h * 0.5
		body.add_child(cs)
		body.position = pos
		add_child(body)
		colliders.append({"x": pos.x, "z": pos.z, "r": col_r, "h": col_h})
	return n


func _pillars() -> void:
	for i in 8:
		var a := TAU * i / 8.0 + PI / 8.0
		var r := 24.5
		_place("columna", Vector3(sin(a) * r, 0, cos(a) * r), a, 1.0, 0.9, 7.0)


func _braziers() -> void:
	for i in 4:
		var a := TAU * i / 4.0
		var r := 17.5
		var pos := Vector3(sin(a) * r, 0, cos(a) * r)
		_place("brasero", pos, a, 1.0, 0.6, 1.4)
		var l := OmniLight3D.new()
		l.light_color = Color8(0xff, 0x8a, 0x3a)
		l.light_energy = 2.2
		l.omni_range = 11.0
		l.position = pos + Vector3(0, 1.8, 0)
		add_child(l)
		lights.append(l)


func _rocks() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 10:
		var a := rng.randf() * TAU
		var r := rng.randf_range(34.0, 46.0)
		_place("menhir" if i % 2 == 0 else "menhir2", Vector3(sin(a) * r, 0, cos(a) * r), rng.randf() * TAU, rng.randf_range(0.9, 1.6))


func tick(dt: float) -> void:
	_t += dt
	for i in lights.size():
		lights[i].light_energy = 2.0 + sin(_t * 9.0 + i * 1.7) * 0.25 + sin(_t * 23.0 + i) * 0.12
