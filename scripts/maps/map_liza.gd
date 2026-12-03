extends MapBase
## LIZA DEL TORNEO (MAPS.liza de la web): campo de justas con la valla
## central, tribunas con publico, palco y mastiles con estandartes.

const ENV := {
	"fog": Color8(0x9a, 0xa8, 0xb8), "fd": 0.0032,
	"hs": Color8(0xbc, 0xd0, 0xec), "hg": Color8(0x3a, 0x34, 0x24), "hi": 0.55,
	"sc": Color8(0xff, 0xf1, 0xd6), "si": 1.55, "sp": Vector3(40, 60, 25),
	"ex": 0.95,
}
var spawn := Vector3(40, 0.1, -1.75)
var arena_r := 46.0


func build(we: WorldEnvironment, sun: DirectionalLight3D) -> void:
	rng.seed = 31
	# Escenario exportado de la web; el publico se pone aparte
	if web_build("liza", we, sun):
		for t in find_terrain(200.0):
			terrain_shader(t, 0)
		# Publico de las tribunas, animado como la web
		var ca := CrowdAnim.new()
		add_child(ca)
		var nc := ca.setup("publico_h", web_scene, func(x: float, z: float) -> float: return (x + (200.0 if z > 0.0 else 0.0)) / 40.0)
		if Game.shots_dir != "":
			print("PUBLICO animado: ", nc)
		return
	environment(we, sun, ENV)
	disc(400.0, tex_mat("h_pasto", Vector3(0.6, 0.6, 1), Color(0.9, 1.0, 0.85), 1.0), -0.02, 48)
	ground_body(120.0)
	# Pista de tierra
	var dirt := tex_mat("h_tierra", Vector3(27, 3.5, 1), Color.WHITE, 1.0)
	var bm := BoxMesh.new()
	bm.size = Vector3(110, 0.04, 14)
	add_mesh(bm, dirt, Vector3(0, 0.0, 0), 0.0, false)
	# Valla central (tilt)
	var x := -48.0
	while x <= 48.0:
		place("valla", Vector3(x, 0, 0), 0.0, 1.0)
		x += 6.1
	# Tribunas y palco a ambos lados
	for sd: float in [-1.0, 1.0]:
		for i in 5:
			var tx := -36.0 + i * 18.0
			if sd < 0 and i == 2:
				place("palco", Vector3(tx, 0, sd * 15.0), PI if sd > 0 else 0.0, 1.2)
			else:
				place("tribuna", Vector3(tx, 0, sd * 14.5), PI if sd > 0 else 0.0, 1.0)
		for i in 8:
			var mx := -49.0 + i * 14.0
			place("mastil", Vector3(mx, 0, sd * 9.0), 0.0, 1.0)
			var ban := mat(Color8(0x1d, 0x3a, 0x86) if i % 2 == 0 else Color8(0x8e, 0x1c, 0x1a), 0.9)
			ban.cull_mode = BaseMaterial3D.CULL_DISABLED
			var q := QuadMesh.new()
			q.size = Vector2(1.0, 2.2)
			add_mesh(q, ban, Vector3(mx, 4.0, sd * 9.0 + 0.1), 0.0, false)
	_crowd()
	# Bosque lejano
	var spots := []
	for i in 50:
		var a := rng.randf() * TAU
		var p := polar(a, R(90, 170))
		spots.append({"x": p.x, "z": p.z, "h": R(14, 26)})
	plant("roble_ld", spots.slice(0, 25))
	plant("pinoA_ld", spots.slice(25))


## Publico en las gradas: figuras con distintas poses (publico.glb).
func _crowd() -> void:
	var ps: PackedScene = load("res://assets/models/publico.glb")
	if ps == null:
		return
	var src := ps.instantiate()
	var poses := []
	for n in MapBase._all(src):
		if n is MeshInstance3D:
			poses.append(n)
	if poses.is_empty():
		return
	var groups := {}
	for sd: float in [-1.0, 1.0]:
		for i in 5:
			var tx := -36.0 + i * 18.0
			if sd < 0 and i == 2:
				continue
			for row in 4:
				for k in 14:
					if rng.randf() > 0.7:
						continue
					var lx := -5.5 + k * 0.85 + (row % 2) * 0.3
					var lz := sd * (14.5 + 1.6 - row * 0.95) * -1.0
					var y := 0.6 + row * 1.15
					var pi := rng.randi() % poses.size()
					if not groups.has(pi):
						groups[pi] = []
					groups[pi].append(Transform3D(Basis(Vector3.UP, (0.0 if sd > 0 else PI) + R(-0.3, 0.3)).scaled(Vector3.ONE * R(0.7, 0.85)), Vector3(tx + lx, y, sd * 14.5 - sd * (1.6 - row * 0.95))))
	for pi in groups:
		var mi: MeshInstance3D = poses[pi]
		var xf := MapBase._nat_xf_of(mi, src)
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mi.mesh
		var L: Array = groups[pi]
		mm.instance_count = L.size()
		for i in L.size():
			mm.set_instance_transform(i, (L[i] as Transform3D) * Transform3D(xf.basis, Vector3.ZERO))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		add_child(mmi)
