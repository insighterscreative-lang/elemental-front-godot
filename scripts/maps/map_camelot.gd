extends MapBase
## PLAZUELA DE CAMELOT (MAPS.camelot.build de la web).
## Plaza empedrada con fuente central, puestos de mercado, arboles,
## faroles con estandartes, casas alrededor y el castillo en la colina.

const ENV := {
	"fog": Color8(0x6a, 0x72, 0x80), "fd": 0.0045,
	"hs": Color8(0x9a, 0xa6, 0xba), "hg": Color8(0x2e, 0x28, 0x1e), "hi": 0.4,
	"sc": Color8(0xff, 0xcd, 0x9a), "si": 1.2, "sp": Vector3(26, 26, 30),
	"ex": 0.88,
}
const GAPS := [0.0, PI * 0.5, PI, PI * 1.5]
var spawn := Vector3(0, 0.1, 12)


func build(we: WorldEnvironment, sun: DirectionalLight3D) -> void:
	if web_build("camelot", we, sun):
		return
	rng.seed = 23
	environment(we, sun, ENV)
	var gm := gold()
	var fm := tex_mat("plaza", Vector3(0.6, 0.6, 1), Color8(0xe0, 0xd8, 0xc8), 0.85)
	disc(60.0, fm, 0.0, 96)
	disc(400.0, tex_mat("h_pasto2", Vector3(0.6, 0.6, 1), Color(0.8, 0.9, 0.75), 1.0), -0.05, 48)
	ground_body(60.0)
	arena_wall(AP)
	for r in [[5.6, 5.85], [13.8, 14.0], [22.0, 22.15], [29.6, 29.85]]:
		ring(r[0], r[1], gm, 0.012, 128)
	for i in 8:
		var a := TAU * i / 8.0
		var p := polar(a, 17.9)
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.01, 24.0)
		add_mesh(bm, gm, Vector3(p.x, 0.012, p.z), a, false)
	_fountain()
	# Puestos del mercado
	var cols := [Color8(0xc8, 0x30, 0x2a), Color8(0x2a, 0x52, 0xa8)]
	var i := 0
	for a in [0.55, 1.05, 2.1, 2.6, 3.7, 4.2, 5.25, 5.75]:
		_stall(polar(a, 25.5), a + PI, cols[i % 2])
		i += 1
	# Jardineras con arboles
	var stone := mat(Color8(0xd8, 0xcc, 0xb4), 0.8)
	var trees := []
	for k in 8:
		var a := TAU * k / 8.0 + PI / 8.0
		var p := polar(a, 17.5)
		box(2.4, 0.6, 2.4, stone, p.x, 0.3, p.z, a)
		box(2.1, 0.05, 2.1, mat(Color8(0x3a, 0x2a, 0x1c)), p.x, 0.62, p.z, a, false)
		trees.append({"x": p.x, "z": p.z, "y": 0.6, "h": 4.6})
		collider(p, 1.4, 2.0)
		var bp := polar(a + 0.13, 17.5)
		box(1.8, 0.12, 0.5, stone, bp.x, 0.5, bp.z, a + PI * 0.5)
	plant("roble_hd", trees.slice(0, 4))
	plant("fresno_hd", trees.slice(4))
	# Faroles con estandartes
	var iron := mat(Color8(0x22, 0x22, 0x22), 0.5, 0.6)
	var ban := mat(Color8(0xb0, 0x24, 0x20), 0.9)
	ban.cull_mode = BaseMaterial3D.CULL_DISABLED
	for k in 12:
		var a := TAU * k / 12.0
		var p := polar(a, 29.0)
		cyl(0.08, 0.12, 4.6, iron, Vector3(p.x, 2.3, p.z), 8)
		box(0.35, 0.45, 0.35, emissive(Color8(0xff, 0xdc, 0x8a), Color8(0xff, 0xaa, 0x40), 2.0), p.x, 4.7, p.z, 0.0, false)
		if k % 3 == 0:
			var l := lamp(Vector3(p.x, 4.6, p.z), Color8(0xff, 0xc0, 0x70), 1.2, 10.0)
			l.set_meta("flicker", 1.2)
		var bp := p + polar(a, -0.5)
		var q := QuadMesh.new()
		q.size = Vector2(0.9, 1.8)
		add_mesh(q, ban, Vector3(bp.x, 3.3, bp.z), a, true)
		collider(p, 0.3, 4.6)
	# Casas alrededor
	for k in 28:
		var a := TAU * k / 28.0 + 0.05
		var skip := false
		for g in GAPS:
			if absf(atan2(sin(a - g), cos(a - g))) < 0.2:
				skip = true
		if skip:
			continue
		_house(a, R(37, 40))
		if rng.randf() < 0.7:
			_house(a + R(-0.05, 0.05), R(48, 56))
	_castle()


func _fountain() -> void:
	var stone := mat(Color8(0xd8, 0xcc, 0xb4), 0.8)
	var stone_d := mat(Color8(0xb8, 0xa8, 0x90), 0.85)
	var water := mat(Color8(0x5a, 0xa8, 0xd0), 0.05, 0.3)
	water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.albedo_color.a = 0.85
	cyl(4.4, 4.6, 0.8, stone_d, Vector3(0, 0.4, 0), 8)
	cyl(4.0, 4.0, 0.05, water, Vector3(0, 0.72, 0), 32)
	cyl(1.1, 1.4, 1.6, stone_d, Vector3(0, 1.6, 0))
	cyl(2.4, 1.6, 0.4, stone, Vector3(0, 2.5, 0))
	cyl(2.2, 2.2, 0.05, water, Vector3(0, 2.66, 0), 32)
	cyl(0.7, 0.9, 1.4, stone_d, Vector3(0, 3.3, 0))
	cyl(1.4, 1.0, 0.35, stone, Vector3(0, 4.1, 0))
	collider(Vector3.ZERO, 4.7, 6.0)
	# Chorros de agua
	var p := CPUParticles3D.new()
	p.amount = 120
	p.lifetime = 0.9
	p.direction = Vector3.UP
	p.spread = 25.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 4.5
	p.gravity = Vector3(0, -9, 0)
	var q := QuadMesh.new()
	q.size = Vector2(0.1, 0.1)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.95, 1.0, 0.7)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.albedo_texture = Fx.glow_tex()
	q.material = m
	p.mesh = q
	add_child(p)
	p.position = Vector3(0, 4.3, 0)


func _stall(p: Vector3, a: float, col: Color) -> void:
	var g := Node3D.new()
	add_child(g)
	g.position = p
	g.rotation.y = a
	var wood := mat(Color8(0x7a, 0x54, 0x34))
	box(3.0, 0.9, 1.4, wood, 0, 0.45, 0, 0.0, true, g)
	for c in [[-1.4, -0.65], [1.4, -0.65], [-1.4, 0.65], [1.4, 0.65]]:
		box(0.1, 2.6, 0.1, wood, c[0], 1.3, c[1], 0.0, true, g)
	var aw := box(3.4, 0.06, 2.0, mat(col), 0, 2.55, 0.2, 0.0, true, g)
	aw.rotation.x = -0.2
	var fr := [Color8(0xd0, 0x40, 0x2a), Color8(0xe8, 0x9e, 0x30), Color8(0x8a, 0xc0, 0x40), Color8(0xc0, 0x60, 0x30)]
	for i in 10:
		var sm := SphereMesh.new()
		sm.radius = 0.12
		sm.height = 0.24
		add_mesh(sm, mat(fr[i % 4]), Vector3(R(-1.2, 1.2), 0.98, R(-0.5, 0.5)), 0.0, false, g)
	for i in 2:
		cyl(0.3, 0.3, 0.7, mat(Color8(0x8a, 0x5e, 0x40)), Vector3(1.9 if i else -1.9, 0.35, 0.4), 10, g)
	collider(p, 1.6, 2.6)


func _house(a: float, r: float) -> void:
	var w := R(6, 8)
	var d := R(6, 8)
	var h := R(7, 11)
	var g := Node3D.new()
	add_child(g)
	g.position = polar(a, r)
	g.rotation.y = a + PI
	var base := tex_mat("ruina", Vector3(2, 1, 1), Color8(0xd8, 0xcc, 0xb4))
	box(w, 3.0, d, base, 0, 1.5, 0, 0.0, true, g)
	box(w + 0.4, h - 3.0, d + 0.4, mat(Color8(0xe8, 0xdc, 0xc0), 0.9), 0, 3.0 + (h - 3.0) * 0.5, 0, 0.0, true, g)
	# Techo a dos aguas
	var roofs := [Color8(0xa8, 0x44, 0x2a), Color8(0x8a, 0x3a, 0x24), Color8(0x6a, 0x4a, 0x3a)]
	var pm := PrismMesh.new()
	var rh := R(2.6, 3.6)
	pm.size = Vector3(d + 1.2, rh, w + 1.0)
	var rf := add_mesh(pm, mat(roofs[rng.randi() % 3], 0.9), Vector3(0, h + rh * 0.5, 0), PI * 0.5, true, g)
	rf.rotation.y = PI * 0.5
	box(0.6, 1.6, 0.6, base, w * 0.3, h + 2.0, 0, 0.0, true, g)
	for i in 3:
		box(1.6, 2.2, 0.05, mat(Color8(0x2a, 0x20, 0x18)), -w / 3.0 + i * w / 3.0, 1.1, -d / 2.0 - 0.06, 0.0, false, g)


func _castle() -> void:
	var hill := SphereMesh.new()
	hill.radius = 140.0
	hill.height = 140.0
	hill.is_hemisphere = true
	add_mesh(hill, mat(Color8(0x4a, 0x6a, 0x34), 1.0), Vector3(0, -95, -230), 0.0, false)
	var cast := tex_mat("bloque", Vector3(4, 4, 1), Color8(0xd0, 0xc8, 0xb8))
	var cone_m := mat(Color8(0x3a, 0x4a, 0x8a), 0.8)
	var base := Vector3(0, 40, -200)
	box(220.0, 26.0, 10.0, cast, base.x, base.y + 8, base.z, 0.0, false)
	for k in 7:
		var x := -90.0 + k * 30.0
		var r := R(6, 9)
		var h := R(40, 70)
		var z := base.z - R(0, 20)
		cyl(r, r * 1.05, h, cast, Vector3(x, base.y + h * 0.5, z), 12)
		cyl(0.0, r * 1.25, h * 0.5, cone_m, Vector3(x, base.y + h + h * 0.25, z), 12)
