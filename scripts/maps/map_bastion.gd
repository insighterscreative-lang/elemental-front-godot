extends MapBase
## EL BASTIÓN DEL VALLE (MAPS.bastion de la web): fortin redondo con cuatro
## puertas; las oleadas de la horda llegan por tres caminos.

const RB := 15.0
const GA := [PI, -2.3, 2.3, 0.0]
const GW := 0.22
const SPAWN := [Vector3(0, 0, -47), Vector3(-36, 0, -31), Vector3(36, 0, -31)]
var spawn := Vector3(0, 0.1, 6)
var spawn_pts: Array = SPAWN
var arena_r := 52.0


func build(we: WorldEnvironment, sun: DirectionalLight3D) -> void:
	if web_build("bastion", we, sun):
		_ground_shader()
		for t in find_terrain(400.0):
			terrain_shader(t, 1)


## El suelo de la web mezcla pasto, musgo, tierra y la plaza con una mascara
func _ground_shader() -> void:
	var sh: Shader = load("res://shaders/bastion_ground.gdshader")
	for c in find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null:
			continue
		var bb := mi.get_aabb()
		var dims := [bb.size.x, bb.size.y, bb.size.z]
		dims.sort()
		if dims[0] > 1.0 or dims[1] < 100.0 or dims[2] > 200.0:
			continue
		var old := mi.mesh.surface_get_material(0) as StandardMaterial3D
		if old == null or old.albedo_texture == null:
			continue
		var m := ShaderMaterial.new()
		m.shader = sh
		m.set_shader_parameter("base_tex", old.albedo_texture)
		m.set_shader_parameter("base_col", old.albedo_color)
		m.set_shader_parameter("tMk", load("res://assets/maps/bastion_mk.png"))
		for k in [["tG1", "h_pasto_c"], ["tG2", "h_pasto2_c"], ["tD", "h_tierra_c"], ["tM", "h_musgo_c"], ["tG3", "h_pasto3_c"], ["tG4", "h_mixto_c"], ["tP", "plaza_c"], ["tP2", "plaza2_c"], ["tN1", "h_pasto_n"], ["tND", "h_tierra_n"], ["tNM", "h_musgo_n"], ["tNP", "plaza_n"], ["tNP2", "plaza2_n"], ["rG1", "h_pasto_c"], ["rG2", "h_pasto2_c"], ["rM", "h_musgo_c"]]:
			m.set_shader_parameter(k[0], tex(k[1]))
		mi.material_override = m


static func _ang_d(a: float, b: float) -> float:
	return absf(atan2(sin(a - b), cos(a - b)))


## Rodea el muro y entra por la puerta mas cercana (MAPS.bastion.nav)
func nav(p: Vector3, tp: Vector3) -> Vector3:
	var fr := Vector2(p.x, p.z).length()
	var tr := Vector2(tp.x, tp.z).length()
	var fa := atan2(p.x, p.z)
	var fin := fr < RB
	var tin := tr < RB
	if fin == tin:
		if fin:
			return tp
		var vx := tp.x - p.x
		var vz := tp.z - p.z
		var l2 := vx * vx + vz * vz
		if l2 <= 0.0:
			l2 = 1.0
		var u := clampf(-(p.x * vx + p.z * vz) / l2, 0.0, 1.0)
		var cx := p.x + vx * u
		var cz := p.z + vz * u
		if Vector2(cx, cz).length() > RB + 1.6:
			return tp
		var ta := atan2(tp.x, tp.z)
		var sg := 1.0 if sin(ta - fa) >= 0.0 else -1.0
		var q := polar(fa + sg * 0.55, maxf(RB + 3.2, fr * 0.98))
		q.y = tp.y
		return q
	var g: float = GA[0]
	var bd := 9.0
	for a in GA:
		var d := _ang_d(a, fa) + _ang_d(a, atan2(tp.x, tp.z)) * 0.35
		if d < bd:
			bd = d
			g = a
	var in_gate := _ang_d(g, fa) < GW * 0.55 and fr > RB - 3.0 and fr < RB + 3.5
	var r := (RB + 3.4 if fin else RB - 3.4) if in_gate else (RB - 2.6 if fin else RB + 2.8)
	var q2 := polar(g, r)
	q2.y = tp.y
	return q2
