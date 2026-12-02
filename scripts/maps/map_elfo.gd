extends MapBase
## ARENA DEL BOSQUE ELFICO (MAPS.elfo.build de la web).
## Arena de piedra clara con anillos dorados, pilares con cristales,
## baranda, escaleras, portal, y un bosque alrededor.

const ENV := {
	"fog": Color8(0x2c, 0x3c, 0x32), "fd": 0.0095,
	"hs": Color8(0x8a, 0xa8, 0x94), "hg": Color8(0x16, 0x22, 0x0f), "hi": 0.38,
	"sc": Color8(0xff, 0xde, 0xa0), "si": 1.3, "sp": Vector3(30, 38, 14),
	"ex": 0.86, "top": Color(0.08, 0.16, 0.26), "hor": Color(0.46, 0.52, 0.44),
}
const GAPS := [0.0, PI * 0.5, PI, PI * 1.5]


func build(we: WorldEnvironment, sun: DirectionalLight3D) -> void:
	if web_build("elfo", we, sun):
		return
	rng.seed = 11
	environment(we, sun, ENV)
	var gm := gold()
	# Pasto alrededor
	var grass := tex_mat("h_pasto", Vector3(0.6, 0.6, 1), Color(0.85, 0.95, 0.8), 1.0)
	disc(400.0, grass, -0.03, 64)
	# Piso de la arena
	var fm := tex_mat("plaza", Vector3(0.6, 0.6, 1), Color8(0xd8, 0xd4, 0xcc))
	var top := disc(AP + 1.4, fm, 0.0, 96)
	top.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var edge := cyl(AP + 1.4, AP + 1.8, 1.2, tex_mat("bloque", Vector3(30, 1, 1), Color8(0xe8, 0xe4, 0xda)), Vector3(0, -0.61, 0), 96)
	(edge.mesh as CylinderMesh).cap_top = false
	(edge.mesh as CylinderMesh).cap_bottom = false
	edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ground_body(AP + 2.0)
	arena_wall(AP + 1.0)
	# Anillos y rayos dorados
	for r in [[6.5, 6.75], [7.1, 7.2], [17.3, 17.42], [28.4, 28.6]]:
		ring(r[0], r[1], gm, 0.012, 128)
	for i in 8:
		var a := TAU * i / 8.0
		var p := polar(a, 21.6)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.01, 15.4)
		add_mesh(bm, gm, Vector3(p.x, 0.012, p.z), a, false)
	# Emblema central
	var emb := emissive(Color8(0x9f, 0xf5, 0xdc), Color8(0x2a, 0x7a, 0x5a), 0.6)
	emb.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	emb.albedo_color.a = 0.12
	ring(5.6, 6.3, emb, 0.01, 64)
	# Baranda alrededor
	var bal := tex_mat("bloque", Vector3(1, 1, 1), Color8(0xee, 0xea, 0xe0))
	for i in 96:
		var a := (i + 0.5) / 96.0 * TAU
		if _in_gap(a, 0.13):
			continue
		var p := polar(a, AP + 0.9)
		var w := TAU * (AP + 0.9) / 96.0 + 0.05
		box(w, 0.16, 0.4, bal, p.x, 0.88, p.z, a, false)
		box(w, 0.12, 0.42, bal, p.x, 0.06, p.z, a, false)
		box(0.12, 0.8, 0.12, bal, p.x, 0.46, p.z, a, false)
	# Pilares con cristales
	for k in 16:
		var a := TAU * k / 16.0 + PI / 16.0
		_pillar(polar(a, AP + 1.2), 2.6, k % 4 == 0, gm)
	for a in GAPS:
		for sd in [-1.0, 1.0]:
			_pillar(polar(a, AP + 1.2) + polar(a + PI * 0.5, 4.4 * sd), 3.4, false, gm)
	# Escaleras de salida
	for a in GAPS:
		for i in 6:
			var p := polar(a, AP + 1.4 + i * 0.62 + 0.31)
			box(7.0, 0.4, 0.62, bal, p.x, -0.2 - i * 0.4, p.z, a, false)
	# Portal elfico al norte
	_portal(gm)
	# Bosque
	var spots := {"roble_hd": [], "fresno_hd": [], "alamo_hd": [], "roble_ld": [], "fresno_ld": [], "pinoA_ld": [], "pinoB_ld": []}
	for i in 34:
		var a := TAU * i / 34.0 + R(-0.05, 0.05)
		var p := polar(a, R(48, 70))
		spots[["roble_hd", "fresno_hd", "alamo_hd"][i % 3]].append({"x": p.x, "z": p.z, "h": R(14, 22)})
	for i in 40:
		var a := TAU * i / 40.0 + R(-0.05, 0.05)
		var p := polar(a, R(85, 170))
		spots[["roble_ld", "fresno_ld", "pinoA_ld", "pinoB_ld"][i % 4]].append({"x": p.x, "z": p.z, "h": R(18, 30)})
	for i in 14:
		var a := TAU * i / 14.0 + 0.11
		if _in_gap(a, 0.2):
			continue
		var p := polar(a, R(36, 42))
		spots["fresno_hd"].append({"x": p.x, "z": p.z, "h": R(7, 10)})
	for k in spots:
		plant(k, spots[k])
	var bushes := []
	for i in 70:
		var a := R(0, TAU)
		var p := polar(a, R(35, 60))
		if _in_gap(a, 0.12):
			continue
		bushes.append({"x": p.x, "z": p.z, "h": R(1.2, 2.4)})
	plant("arbusto1_ld", bushes.slice(0, 35))
	plant("arbusto2_ld", bushes.slice(35))
	var flowers := []
	for i in 60:
		var p := polar(R(0, TAU), R(34, 46))
		flowers.append({"x": p.x, "z": p.z, "h": R(0.3, 0.5)})
	plant("flor_blanca", flowers.slice(0, 20))
	plant("flor_azul", flowers.slice(20, 40))
	plant("flor_amarilla", flowers.slice(40))
	# Rocas grandes al fondo
	var rocks := []
	for i in 10:
		var p := polar(TAU * i / 10.0 + 0.3, R(58, 75))
		rocks.append({"x": p.x, "z": p.z, "h": R(5, 12)})
	plant("roca1", rocks.slice(0, 5))
	plant("roca2", rocks.slice(5))


func _in_gap(a: float, w: float) -> bool:
	for g in GAPS:
		if absf(atan2(sin(a - g), cos(a - g))) < w:
			return true
	return false


func _pillar(p: Vector3, h: float, light: bool, gm: Material) -> void:
	var sm := tex_mat("pilar", Vector3(1, 2, 1), Color8(0xe8, 0xe4, 0xd4))
	box(0.55, h, 0.55, sm, p.x, h * 0.5, p.z)
	box(0.72, 0.16, 0.72, gm, p.x, h + 0.08, p.z)
	box(0.72, 0.16, 0.72, gm, p.x, 0.08, p.z)
	cyl(0.42, 0.18, 0.3, gm, Vector3(p.x, h + 0.3, p.z), 6)
	var cr := emissive(Color8(0x6a, 0xb8, 0xff), Color8(0x2a, 0x7c, 0xff), 2.5)
	var om := SphereMesh.new()
	om.radius = 0.32
	om.height = 0.64
	om.radial_segments = 4
	om.rings = 2
	add_mesh(om, cr, Vector3(p.x, h + 0.75, p.z), 0.0, false)
	collider(p, 0.45, h + 1.0)
	if light:
		var l := lamp(Vector3(p.x, h + 0.9, p.z), Color8(0x7f, 0xcf, 0xff), 1.1, 12.0)
		l.set_meta("flicker", 1.1)


func _portal(gm: Material) -> void:
	var a := PI
	var c := polar(a, AP + 1.4 + 6 * 0.62 + 8.6)
	var am := tex_mat("pilar", Vector3(1, 1, 1), Color8(0xe8, 0xe4, 0xd4))
	# Arco
	for i in 20:
		var t := PI * i / 19.0
		var p := c + polar(a + PI * 0.5, cos(t) * 3.2) + Vector3(0, sin(t) * 6.4 + 0.3, 0)
		var sm := SphereMesh.new()
		sm.radius = 0.42
		sm.height = 0.84
		add_mesh(sm, am, p, 0.0)
	var door := emissive(Color8(0x9f, 0xf5, 0xdc), Color8(0x7f, 0xe0, 0xff), 1.6)
	door.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	door.albedo_color.a = 0.55
	door.cull_mode = BaseMaterial3D.CULL_DISABLED
	var q := QuadMesh.new()
	q.size = Vector2(5.6, 6.4)
	add_mesh(q, door, c + Vector3(0, 3.4, 0), a, false)
	lamp(c + Vector3(0, 3, 0), Color8(0x7f, 0xe0, 0xff), 2.0, 18.0)
	for sd in [-1.0, 1.0]:
		_pillar(c + polar(a + PI * 0.5, 7.4 * sd), 4.0, true, gm)
