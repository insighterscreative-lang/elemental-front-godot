extends MapBase
## Campo de la PRIMERA GRAN GUERRA (sgBuild de la web): llanura que se
## quema hacia el lado del ejercito de Lucifer, montanas alrededor,
## campamentos, estandartes y hogueras.

const ENV := {
	"fog": Color8(0x6b, 0x64, 0x60), "fd": 0.0019,
	"hs": Color8(0xcf, 0xd8, 0xe8), "hg": Color8(0x3a, 0x30, 0x24), "hi": 0.85,
	"sc": Color8(0xff, 0xd3, 0x9a), "si": 2.05, "sp": Vector3(25, 70, 230),
	"ex": 1.0, "top": Color8(0x4a, 0x55, 0x6a), "hor": Color8(0xb0, 0x8a, 0x6a),
}
var spawn := Vector3(0, 0.1, 80)
var fires: Array = []


static func noise(x: float, z: float) -> float:
	return sin(x * 0.031 + z * 0.017) * 0.5 + sin(x * 0.07 - z * 0.05) * 0.3 + sin(x * 0.19 + z * 0.23) * 0.2


static func dev(z: float, x: float) -> float:
	return clampf((60.0 - (z + noise(x, z) * 28.0)) / 320.0, 0.0, 1.0)


static func hsh(i: int, j: int) -> float:
	var h := (i * 374761393 + j * 668265263) & 0xffffffff
	h = ((h ^ (h >> 13)) * 1274126177) & 0xffffffff
	return float((h ^ (h >> 16)) & 0xffffffff) / 4294967295.0


static func vn(x: float, z: float) -> float:
	var i := int(floor(x))
	var j := int(floor(z))
	var fx := x - i
	var fz := z - j
	var u := fx * fx * (3.0 - 2.0 * fx)
	var v := fz * fz * (3.0 - 2.0 * fz)
	var a := hsh(i, j)
	var b := hsh(i + 1, j)
	var c := hsh(i, j + 1)
	var d := hsh(i + 1, j + 1)
	return (a + (b - a) * u + (c - a) * v + (a - b - c + d) * u * v) * 2.0 - 1.0


static func ridge(x: float, z: float) -> float:
	var s := 0.0
	var a := 1.0
	var f := 1.0
	var w := 1.0
	var t := 0.0
	for k in 5:
		var n := 1.0 - absf(vn(x * f + k * 17.3, z * f - k * 9.1))
		n *= n
		n *= w
		w = minf(1.0, n * 1.6)
		s += n * a
		t += a
		a *= 0.5
		f *= 2.03
	return s / t


static func mtn(o: float, x: float, z: float) -> float:
	if o <= 0.0:
		return 0.0
	var ramp := minf(1.0, o / 80.0)
	var ms := vn(x / 300.0 + 3.1, z / 300.0 - 1.7) * 0.5 + 0.5
	var r := ridge(x / 175.0, z / 175.0)
	return o * 0.5 + ramp * ((70.0 + ms * 170.0) * (0.3 + 0.7 * pow(r, 1.4)) + vn(x / 26.0, z / 26.0) * 5.0)


static func height(x: float, z: float) -> float:
	var ax := absf(x)
	var ox := maxf(0.0, ax - 300.0)
	var oz := maxf(0.0, z - 420.0) + maxf(0.0, -610.0 - z)
	if x <= 0.0:
		return mtn(Vector2(ox, oz).length(), x, z)
	var hr := minf(1.0, ox / 50.0)
	var hl := ox * 0.14 + hr * (18.0 + 26.0 * (vn(x / 70.0, z / 70.0) * 0.5 + 0.5) + 8.0 * vn(x / 23.0 + 5.0, z / 23.0))
	return maxf(hl if ox > 0.0 else 0.0, mtn(Vector2(maxf(0.0, ox - 250.0), oz).length(), x, z))


static func color(x: float, z: float) -> Color:
	var d := dev(z, x)
	var n := (noise(x * 3.0, z * 3.0) + 1.0) * 0.5
	var g := Color8(0x4f, 0x7a, 0x32).lerp(Color8(0x6f, 0x8f, 0x3a), n * 0.6)
	var dry := Color8(0x8a, 0x82, 0x48)
	var dirt := Color8(0x5e, 0x4a, 0x33)
	var burn := Color8(0x2a, 0x24, 0x20)
	var ash := Color8(0x1a, 0x16, 0x14)
	var c: Color
	if d < 0.25:
		c = g.lerp(dry, d / 0.25)
	elif d < 0.5:
		c = dry.lerp(dirt, (d - 0.25) / 0.25)
	elif d < 0.78:
		c = dirt.lerp(burn, (d - 0.5) / 0.28)
	else:
		c = burn.lerp(ash, (d - 0.78) / 0.22)
	if z > 150.0 and z < 200.0 and absf(x) < 160.0:
		c = c.lerp(Color8(0x6a, 0x5a, 0x3e), 0.35)
	return c


func build(we: WorldEnvironment, sun: DirectionalLight3D) -> void:
	rng.seed = 77
	environment(we, sun, ENV)
	sun.directional_shadow_max_distance = 120.0
	(we.environment as Environment).fog_density = 0.0012
	_terrain()
	ground_body(420.0)
	# Campamentos: tiendas y estandartes detras de cada ejercito
	for i in 14:
		var x := -130.0 + i * 20.0 + R(-4, 4)
		place("tienda", Vector3(x, 0, 205 + R(-8, 8)), PI + R(-0.3, 0.3), 1.0)
		place("tienda", Vector3(x * 0.9, 0, -235 + R(-8, 8)), R(-0.3, 0.3), 1.0)
	for i in 10:
		place("mastil", Vector3(-120 + i * 26.0, 0, 170), 0.0, 1.3)
		place("mastil", Vector3(-120 + i * 26.0, 0, -200), 0.0, 1.3)
	# Hogueras humeando en el campo quemado
	for i in 26:
		var p := Vector3(R(-260, 260), 0, R(-420, -40))
		if absf(p.x) < 150 and p.z > -230:
			continue
		place("fogata", p, R(0, TAU), 1.4)
		var l := OmniLight3D.new()
		l.light_color = Color8(0xff, 0x8a, 0x3a)
		l.light_energy = 2.5
		l.omni_range = 14.0
		l.position = p + Vector3(0, 1.5, 0)
		add_child(l)
		fires.append(l)
	# Arboles en la parte verde (lado aliado)
	var spots := []
	for i in 70:
		var x := R(-320, 320)
		var z := R(230, 420)
		spots.append({"x": x, "z": z, "h": R(12, 22)})
	plant("roble_ld", spots.slice(0, 40))
	plant("pinoA_ld", spots.slice(40))


func _terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var W := 1400.0
	var D := 1420.0
	var nx := 175
	var nz := 178
	var z0 := -110.0 - D * 0.5
	var x0 := -W * 0.5
	for j in nz + 1:
		for i in nx + 1:
			var x := x0 + W * i / nx
			var z := z0 + D * j / nz
			st.set_color(color(x, z))
			st.set_uv(Vector2(x, z) / 6.0)
			st.add_vertex(Vector3(x, height(x, z) - 0.02, z))
	for j in nz:
		for i in nx:
			var a := j * (nx + 1) + i
			st.add_index(a)
			st.add_index(a + 1)
			st.add_index(a + nx + 1)
			st.add_index(a + 1)
			st.add_index(a + nx + 2)
			st.add_index(a + nx + 1)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = tex("h_seco_c")
	m.uv1_scale = Vector3(1, 1, 1)
	m.roughness = 1.0
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func tick(dt: float) -> void:
	super.tick(dt)
	for l in fires:
		(l as OmniLight3D).light_energy = 2.2 + sin(Time.get_ticks_msec() * 0.011 + (l as Node3D).position.x) * 0.5
