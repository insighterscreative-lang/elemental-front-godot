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
	_towers()
	if web_build("bastion", we, sun):
		_ground_shader()
		for t in find_terrain(400.0):
			terrain_shader(t, 1)
		_altar()
		# Publico de la horda en el anillo de gradas, animado como la web
		var ca := CrowdAnim.new()
		add_child(ca)
		var nc := ca.setup("publico", web_scene, func(x: float, z: float) -> float: return fposmod(atan2(x, z), TAU))
		if Game.shots_dir != "":
			print("PUBLICO animado: ", nc)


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


# ---------------- Torres (TORRE de la web) ----------------
## Torre de madera con escalera: el jugador sube y baja por la escalera y los
## arqueros de la horda se suben arriba en oleadas y jefes.
const WATCH := [[-44.0, 10.0, -0.06], [45.0, 14.0, -0.06], [-16.0, -46.0, -0.06], [40.0, -44.0, 3.12], [-40.0, 40.0, -0.06], [26.0, 46.0, -0.06]]
const LADK := 21
var towers: Array = []


func _towers() -> void:
	for g in GA:
		for sd in [-1.0, 1.0]:
			var a: float = float(g) + sd * (GW + 0.06)
			_tower(sin(a) * RB, cos(a) * RB, a + PI, 0.0, 1.08)
	for w in WATCH:
		_tower(w[0], w[1], atan2(-w[0], -w[1]), w[2], 1.15)


func _tower(x: float, z: float, ry: float, y0: float, sc: float) -> void:
	var t := {"x": x, "z": z, "ry": ry, "y0": y0, "sc": sc, "top": y0 + 5.46 * sc}
	towers.append(t)
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(3.2 * sc, 0.3, 3.2 * sc)
	cs.shape = sh
	body.add_child(cs)
	body.position = Vector3(x, float(t["top"]) - 0.15, z)
	body.rotation.y = ry
	add_child(body)


static func tor_world(t: Dictionary, lx: float, lz: float) -> Vector3:
	var c := cos(float(t["ry"]))
	var s := sin(float(t["ry"]))
	var sc := float(t["sc"])
	lx *= sc
	lz *= sc
	return Vector3(float(t["x"]) + lx * c + lz * s, 0.0, float(t["z"]) - lx * s + lz * c)


static func tor_loc(t: Dictionary, p: Vector3) -> Vector2:
	var dx := p.x - float(t["x"])
	var dz := p.z - float(t["z"])
	var c := cos(float(t["ry"]))
	var s := sin(float(t["ry"]))
	var sc := float(t["sc"])
	return Vector2((dx * c - dz * s) / sc, (dx * s + dz * c) / sc)


static func rung_w(t: Dictionary, i: float) -> Vector3:
	var u := i / float(LADK)
	var w := tor_world(t, 0.0, 3.05 + (1.62 - 3.05) * u)
	w.y = float(t["y0"]) + 6.35 * u * float(t["sc"])
	return w


static func _hd(a: Vector3, t: Dictionary) -> float:
	return Vector2(a.x - float(t["x"]), a.z - float(t["z"])).length()


## 0 nada, 1 trepando (el jugador no hace su fisica), 2 salto desde la escalera
func tower_tick(pl, move: Vector3, dt: float, jump: bool) -> int:
	var C: Dictionary = pl.climb
	var p: Vector3 = pl.global_position
	if not C.is_empty():
		var t: Dictionary = C["t"]
		var to := Vector3(float(t["x"]) - p.x, 0, float(t["z"]) - p.z).normalized()
		var up := move.dot(to) if move.length_squared() > 0.01 else 0.0
		C["v"] = 1.0 if up > 0.3 else (-1.0 if up < -0.3 else 0.0)
		if jump:
			pl.climb = {}
			pl.vy = 2.0
			pl.velocity = -to * 3.0
			pl.on_ground = false
			return 2
		C["u"] = clampf(float(C["u"]) + float(C["v"]) * dt * (1.7 / float(C["L"])), 0.0, 1.0)
		var u: float = C["u"]
		var f := tor_world(t, 0, 3)
		var tp := tor_world(t, 0, 1.62)
		var np := Vector3(f.x + (tp.x - f.x) * u, float(t["y0"]) + u * (float(t["top"]) - float(t["y0"])), f.z + (tp.z - f.z) * u)
		var o := Vector3(np.x - float(t["x"]), 0, np.z - float(t["z"])).normalized()
		np += o * 0.36 * float(t["sc"])
		pl.global_position = np
		pl.velocity = Vector3.ZERO
		pl.vy = 0.0
		pl.on_ground = true
		pl.yaw = atan2(to.x, to.z)
		if u >= 1.0 and float(C["v"]) > 0.0:
			var w := tor_world(t, 0, 1)
			pl.global_position = Vector3(w.x, float(t["top"]) + 0.02, w.z)
			pl.climb = {}
		elif u <= 0.0 and float(C["v"]) < 0.0:
			var w2 := tor_world(t, 0, 3.3)
			pl.global_position = Vector3(w2.x, float(t["y0"]), w2.z)
			pl.climb = {}
		return 1
	if pl.dead or not pl.dash.is_empty():
		return 0
	for t in towers:
		var l := tor_loc(t, p)
		var top: float = t["top"]
		var on_top := absf(p.y - top) < 0.3 and absf(l.x) < 1.75 and absf(l.y) < 1.75
		if on_top:
			var gap := absf(l.x) < 0.42 and l.y > 0.0
			if gap and l.y > 1.25:
				var out := (tor_world(t, 0, 5) - Vector3(float(t["x"]), 0, float(t["z"]))).normalized()
				if move.dot(out) > 0.3:
					pl.climb = {"t": t, "u": 1.0, "v": -1.0, "L": Vector2(1.38 * float(t["sc"]), top - float(t["y0"])).length()}
					return 1
			var lim := 1.45
			if not gap:
				var cx := clampf(l.x, -lim, lim)
				var cz := clampf(l.y, -lim, lim)
				if cx != l.x or cz != l.y:
					var w := tor_world(t, cx, cz)
					pl.global_position.x = w.x
					pl.global_position.z = w.z
			elif l.y > 1.55:
				var w3 := tor_world(t, l.x, 1.55)
				pl.global_position.x = w3.x
				pl.global_position.z = w3.z
		elif p.y < float(t["y0"]) + 0.6 and absf(l.x) < 0.95 and l.y > 2.3 and l.y < 4.3:
			var to2 := Vector3(float(t["x"]) - p.x, 0, float(t["z"]) - p.z).normalized()
			if move.dot(to2) > 0.3:
				pl.climb = {"t": t, "u": 0.0, "v": 1.0, "L": Vector2(1.38 * float(t["sc"]), top - float(t["y0"])).length()}
				return 1
	return 0


## Manos y pies sobre los peldaños (climbPose de la web), en mundo
func climb_targets(pl) -> Dictionary:
	var C: Dictionary = pl.climb
	if C.is_empty():
		return {}
	var t: Dictionary = C["t"]
	var p: Vector3 = pl.global_position
	var sc := float(t["sc"])
	var sp := 6.35 * sc / float(LADK)
	var h := p.y - float(t["y0"])
	var toT := Vector3(float(t["x"]) - p.x, 0, float(t["z"]) - p.z).normalized()
	var side := Vector3(-toT.z, 0, toT.x)
	var limb := func(o: float, base: float, lat: float) -> Vector3:
		var s := h / sp + o
		var n := floorf(s / 2.0) * 2.0
		var fr := s / 2.0 - floorf(s / 2.0)
		var m := 0.0
		if fr > 0.55:
			var x := (fr - 0.55) / 0.45
			m = x * x * (3.0 - 2.0 * x)
		var a := rung_w(t, clampf(n + base, 0, LADK))
		var c := rung_w(t, clampf(n + base + 2.0, 0, LADK))
		var q := a.lerp(c, m)
		q += side * lat * sc
		q += toT * (-sin(m * PI) * 0.12)
		return q
	var mid := rung_w(t, clampf(h / sp + 3.0, 0, LADK))
	return {
		"lf": (limb.call(0.0, 1.0, -0.13) as Vector3) - toT * 0.05,
		"rf": (limb.call(1.0, 1.0, 0.13) as Vector3) - toT * 0.05,
		"lh": (limb.call(1.0, 6.0, -0.22) as Vector3) - toT * 0.04,
		"rh": (limb.call(0.0, 6.0, 0.22) as Vector3) - toT * 0.04,
		"hip": mid - toT * 0.32 * sc,
	}


## Arquero de la horda que aparece arriba de una torre (perchTry)
func perch_try(f, pl) -> void:
	if not (Game.sel_mode in ["oleadas", "jefes"]) or f.weapon != "arco" or randf() > 0.55:
		return
	var L: Array = []
	for t in towers:
		if Vector2(float(t["x"]), float(t["z"])).length() >= Game.arena_r - 1.0 or _hd(pl.global_position, t) <= 8.0:
			continue
		var used := false
		for e in get_parent().get("enemies"):
			if is_instance_valid(e) and e != f and e.get("alive") and is_same(e.get("perch"), t):
				used = true
		if not used:
			L.append(t)
	if L.is_empty():
		return
	var tt: Dictionary = L[randi() % L.size()]
	var w := tor_world(tt, 0, 0)
	f.perch = tt
	f.position = Vector3(w.x, float(tt["top"]), w.z)
	f.vy = 0.0
	f.air = false
	Fx.ring(get_parent(), f.position, Color.hex(0x9b4dffff), 0.5, 1.6, 0.5)


## Si el jugador sube a su torre, el arquero salta afuera (perchTick)
func perch_tick(f, pl) -> void:
	var t: Dictionary = f.perch
	if not f.alive:
		f.perch = {}
		return
	var w := tor_world(t, 0, 0)
	var pp: Vector3 = pl.global_position
	var up: bool = is_same(pl.climb.get("t"), t) or (not pl.dead and pp.y > float(t["top"]) - 1.2 and _hd(pp, t) < 4.0)
	if up:
		var aw := Vector3(float(t["x"]) - pp.x, 0, float(t["z"]) - pp.z)
		if aw.length_squared() < 0.01:
			aw = Vector3(randf() - 0.5, 0, randf() - 0.5)
		aw = aw.normalized()
		var ed := w + aw * 1.9 * float(t["sc"])
		f.perch = {}
		f.position = Vector3(ed.x, float(t["top"]), ed.z)
		f.vel = aw * 5.0
		f.kb = aw * 4.0
		f.vy = 4.5
		f.air = true
		f.yaw = atan2(aw.x, aw.z)
		return
	f.position = Vector3(w.x, float(t["top"]), w.z)
	f.vy = 0.0
	f.air = false
	f.kb = Vector3.ZERO


# ---------------- Altar con cristal (centro del fortin) ----------------
var _cr_mat: StandardMaterial3D
var _cr_light: OmniLight3D
var _cr_t := 0.0


func _altar() -> void:
	# La exportacion trae las primitivas que en la web reemplaza el modelo
	for c in find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		var bb := mi.global_transform * mi.get_aabb()
		var ce := bb.get_center()
		if absf(ce.x) < 1.5 and absf(ce.z) < 1.5 and ce.y > 0.1 and ce.y < 7.0 and bb.size.x < 7.5 and bb.size.z < 7.5:
			mi.visible = false
	var a := place("altar", Vector3.ZERO)
	if a == null:
		return
	var sh: Shader = load("res://shaders/altar_stone.gdshader")
	for c in a.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for si in mi.mesh.get_surface_count():
			var om := mi.mesh.surface_get_material(si)
			var nm := om.resource_name if om else ""
			if nm == "piedra":
				var m := ShaderMaterial.new()
				m.shader = sh
				m.set_shader_parameter("t_c", load("res://assets/tex/altar_c.jpg"))
				m.set_shader_parameter("t_n", load("res://assets/tex/altar_n.jpg"))
				m.set_shader_parameter("t_mo", load("res://assets/tex/altarm_c.jpg"))
				mi.set_surface_override_material(si, m)
			elif nm == "hierro":
				var h := StandardMaterial3D.new()
				h.albedo_texture = load("res://assets/tex/hierro_c.jpg")
				h.normal_enabled = true
				h.normal_texture = load("res://assets/tex/hierro_n.jpg")
				h.roughness = 0.62
				h.metallic = 0.55
				mi.set_surface_override_material(si, h)
			elif nm == "cristal":
				if _cr_mat == null:
					_cr_mat = StandardMaterial3D.new()
					_cr_mat.albedo_color = Color.hex(0x6ab8ffed)
					_cr_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					_cr_mat.emission_enabled = true
					_cr_mat.emission = Color.hex(0x2a7cffff)
					_cr_mat.emission_energy_multiplier = 1.5
					_cr_mat.roughness = 0.12
					_cr_mat.metallic = 0.2
				mi.set_surface_override_material(si, _cr_mat)
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Luz del cristal (la exportada se reemplaza por esta que pulsa)
	for l in find_children("*", "OmniLight3D", true, false):
		var o := l as OmniLight3D
		if Vector2(o.global_position.x, o.global_position.z).length() < 0.5 and absf(o.global_position.y - 3.6) < 0.8:
			lights.erase(o)
			o.queue_free()
	_cr_light = OmniLight3D.new()
	_cr_light.light_color = Color.hex(0x5aa8ffff)
	_cr_light.light_energy = 2.2
	_cr_light.omni_range = 14.0
	_cr_light.position = Vector3(0, 3.6, 0)
	add_child(_cr_light)
	var p := CPUParticles3D.new()
	p.amount = 18
	p.lifetime = 1.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.6, 1.3, 0.6)
	p.position = Vector3(0, 3.7, 0)
	p.direction = Vector3.UP
	p.spread = 30.0
	p.initial_velocity_min = 0.3
	p.initial_velocity_max = 0.6
	p.gravity = Vector3.ZERO
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.0
	var qm := QuadMesh.new()
	qm.size = Vector2(0.25, 0.25)
	var pm := StandardMaterial3D.new()
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	pm.vertex_color_use_as_albedo = true
	pm.albedo_texture = _dot_tex()
	qm.material = pm
	p.mesh = qm
	var gr := Gradient.new()
	gr.set_color(0, Color(0.54, 0.81, 1.0, 1.0))
	gr.set_color(1, Color(0.54, 0.81, 1.0, 0.0))
	p.color_ramp = gr
	add_child(p)


static func _dot_tex() -> Texture2D:
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	var gr := Gradient.new()
	gr.set_color(0, Color(1, 1, 1, 1))
	gr.set_color(1, Color(1, 1, 1, 0))
	g.gradient = gr
	g.width = 32
	g.height = 32
	return g


func _process(dt: float) -> void:
	_cr_t += dt
	if _cr_light:
		_cr_light.light_energy = 2.0 + sin(_cr_t * 2.1) * 0.3
	if _cr_mat:
		_cr_mat.emission_energy_multiplier = 1.4 + sin(_cr_t * 2.1) * 0.35
