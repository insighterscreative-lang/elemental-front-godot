class_name VfxFuego
extends Node3D
## Efectos de fuego realistas del elemento fuego (los del video de prueba).
## Llamas, explosiones y humo son secuencias horneadas de una simulacion de
## fluidos (assets/fx), reproducidas por particulas con assets/../flipbook.

const MAX_BODY := 8
const MAX_LIGHTS := 4

static var inst: VfxFuego

var t := 0.0
var temp: Array = []  # [nodo, vida]
var bodies: Array = []  # {n, life, fx: [particulas]}
var blades: Array = []  # {h, fx: [llamas, brasas]}
var follow: Array = []  # {n (proyectil), root, trails, prev, done}
var throwers: Array = []  # {h, life, f, sm}
var lights: Array = []
var lreq: Array = []
var _mats := {}
var _ember_mesh: SphereMesh
var _fnz: FastNoiseLite


static func get_for(parent: Node) -> VfxFuego:
	if is_instance_valid(inst) and inst.is_inside_tree():
		return inst
	if parent == null or not parent.is_inside_tree():
		return null
	inst = VfxFuego.new()
	parent.add_child(inst)
	return inst


## Es un color de fuego (naranja o rojo intenso)
static func is_fire(c: Color) -> bool:
	return c.s > 0.55 and c.v > 0.6 and (c.h < 0.11 or c.h > 0.97)


func _ready() -> void:
	top_level = true
	_fnz = FastNoiseLite.new()
	_fnz.frequency = 0.9
	_ember_mesh = SphereMesh.new()
	_ember_mesh.radius = 0.014
	_ember_mesh.height = 0.028
	_ember_mesh.radial_segments = 6
	_ember_mesh.rings = 3
	var em := StandardMaterial3D.new()
	em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	em.vertex_color_use_as_albedo = true
	em.disable_fog = true
	_ember_mesh.material = em
	for i in MAX_LIGHTS:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.55, 0.2)
		l.visible = false
		add_child(l)
		lights.append(l)


# ------------------------------------------------------------------
# Piezas
# ------------------------------------------------------------------

func _fb_mat(atlas: String, bright: float) -> ShaderMaterial:
	var key := "%s_%.2f" % [atlas, bright]
	if _mats.has(key):
		return _mats[key]
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/flipbook.gdshader")
	m.set_shader_parameter("atlas", load("res://assets/fx/%s.png" % atlas))
	m.set_shader_parameter("bright", bright)
	m.set_shader_parameter("lit", 1.0 if atlas.begins_with("humo") else 0.0)
	m.set_shader_parameter("floor_fade", 0.5 if atlas.begins_with("humo") else 0.12)
	# Con luz de dia el humo toma el ambiente del mapa, no queda negro
	m.set_shader_parameter("amb", Vector3(1.15, 1.1, 1.08))
	m.set_shader_parameter("amb_add", Vector3(0.3, 0.29, 0.28))
	_mats[key] = m
	return m


func _fb(amount: int, life: float, size: float, atlas: String, bright: float, vel: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = maxi(1, amount)
	p.lifetime = life
	p.lifetime_randomness = 0.3
	p.direction = Vector3.UP
	p.spread = 15.0
	p.initial_velocity_min = vel * 0.4
	p.initial_velocity_max = vel
	p.gravity = Vector3.ZERO
	p.damping_min = 0.5
	p.damping_max = 1.0
	p.anim_speed_min = 1.0
	p.anim_speed_max = 1.0
	var q := QuadMesh.new()
	q.size = Vector2(size, size)
	q.material = _fb_mat(atlas, bright)
	p.mesh = q
	p.scale_amount_min = 0.75
	p.scale_amount_max = 1.25
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.06, Color(1, 1, 1, 1))
	g.add_point(0.85, Color(1, 1, 1, 1))
	p.color_ramp = g
	return p


## Llamas simuladas: cada particula es una llama real que nace, sube y se vuelve humo
func _flames(amount: int, life: float, size: float, vel := 0.6) -> CPUParticles3D:
	var at := "llama_a" if randf() < 0.5 else "llama_b"
	var sz := size * 2.6
	var p := _fb(amount, maxf(life * 1.6, 0.8), sz, at, 2.2, vel * 0.5)
	(p.mesh as QuadMesh).center_offset = Vector3(0, sz * 0.38, 0)
	return p


func _smoke(amount: int, life: float, size: float) -> CPUParticles3D:
	var p := _fb(amount, life, size * 2.2, "humo_%d" % randi_range(4, 6), 1.0, 0.4)
	p.gravity = Vector3(0, 0.2, 0)
	p.angle_min = -25.0
	p.angle_max = 25.0
	return p


func _embers(amount: int, life: float, spd := 1.5) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.amount = maxi(1, amount)
	p.lifetime = life
	p.lifetime_randomness = 0.6
	p.direction = Vector3.UP
	p.spread = 45.0
	p.initial_velocity_min = spd * 0.3
	p.initial_velocity_max = spd
	p.gravity = Vector3(0, 0.6, 0)
	p.damping_min = 0.2
	p.damping_max = 0.8
	p.mesh = _ember_mesh
	p.tangential_accel_min = -1.5
	p.tangential_accel_max = 1.5
	var g := Gradient.new()
	g.set_color(0, Color(2.0, 1.4, 0.6, 1))
	g.set_color(1, Color(0.6, 0.1, 0.02, 0))
	g.add_point(0.5, Color(1.8, 0.6, 0.15, 1))
	p.color_ramp = g
	return p


func _add_tmp(n: Node3D, pos: Vector3, life: float) -> void:
	add_child(n)
	n.global_position = pos
	if n is CPUParticles3D:
		(n as CPUParticles3D).emitting = true
	temp.append([n, life])


## Apaga un emisor y lo borra cuando terminan sus particulas
func _retire(n: Node, life := 2.5) -> void:
	if not is_instance_valid(n):
		return
	if n is CPUParticles3D:
		(n as CPUParticles3D).emitting = false
	for c in n.get_children():
		if c is CPUParticles3D:
			(c as CPUParticles3D).emitting = false
	temp.append([n, life])


func _light(p: Vector3, e: float, r: float) -> void:
	lreq.append([p, e, r])


func _flick() -> float:
	return 0.82 + 0.36 * (_fnz.get_noise_1d(t * 6.0) * 0.5 + 0.5)


# ------------------------------------------------------------------
# API
# ------------------------------------------------------------------

## Explosion simulada que se vuelve humo, con brasas, quemadura y destello
func explode(p: Vector3, s: float) -> void:
	var gp := Vector3(p.x, maxf(0.0, p.y - 0.5), p.z)
	for i in 3:
		var f := _fb(1, 2.2, 3.4 * s * (1.0 - i * 0.15), "explosion", 2.4, 0.0)
		f.one_shot = true
		f.explosiveness = 1.0
		f.lifetime_randomness = 0.0
		_add_tmp(f, gp + Vector3(randf_range(-0.3, 0.3) * s, (0.9 + i * 0.25) * s, randf_range(-0.3, 0.3) * s), 2.6)
	var sm := _smoke(6, 3.5, 1.2 * s)
	sm.one_shot = true
	sm.explosiveness = 0.5
	sm.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	sm.emission_sphere_radius = 0.6 * s
	_add_tmp(sm, gp + Vector3(0, 1.2 * s, 0), 4.0)
	var eb := _embers(int(40 * s), 1.6, 7.0 * s)
	eb.one_shot = true
	eb.explosiveness = 0.95
	eb.spread = 80.0
	eb.gravity = Vector3(0, -9.0, 0)
	_add_tmp(eb, gp + Vector3(0, 0.2, 0), 2.2)
	_scorch(gp, s)
	temp.append([null, 0.8, gp + Vector3(0, 1.0 * s, 0), 14.0 * s, 10.0 + 4.0 * s])


## Fuego que queda ardiendo en el suelo un tiempo
func ground_fire(p: Vector3, r: float, dur: float) -> void:
	var gf := _flames(int(clampf(r * 9.0, 12.0, 60.0)), 0.7, 0.45, 0.4)
	gf.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	gf.emission_sphere_radius = r * 0.5
	gf.scale_amount_min = 0.6
	_add_tmp(gf, Vector3(p.x, 0.08, p.z), dur + 1.4)
	var tw := gf.create_tween()
	tw.tween_interval(dur)
	tw.tween_callback(func(): gf.emitting = false)
	temp.append([null, dur, Vector3(p.x, 1.2, p.z), 3.0, r + 5.0])


## Anillo de fuego que se expande desde un punto
func ring(p: Vector3, r: float) -> void:
	var c := Vector3(p.x, 0.0, p.z)
	var rf := _flames(int(clampf(r * 30.0, 60.0, 190.0)), 0.75, 0.95 * clampf(r / 7.0, 0.6, 1.0), 0.4)
	rf.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	rf.emission_ring_axis = Vector3.UP
	rf.emission_ring_height = 0.05
	rf.emission_ring_radius = 0.5
	rf.emission_ring_inner_radius = 0.45
	var rs := _smoke(int(clampf(r * 6.0, 20.0, 40.0)), 2.2, 1.0)
	rs.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	rs.emission_ring_axis = Vector3.UP
	rs.emission_ring_height = 0.1
	rs.emission_ring_radius = 0.5
	rs.emission_ring_inner_radius = 0.45
	_add_tmp(rf, c, 2.4)
	_add_tmp(rs, c, 3.6)
	var eb := _embers(40, 1.0, 5.0)
	eb.one_shot = true
	eb.explosiveness = 0.9
	eb.spread = 80.0
	eb.gravity = Vector3(0, -8, 0)
	_add_tmp(eb, c + Vector3(0, 0.2, 0), 1.5)
	var tw := rf.create_tween()
	tw.tween_method(func(k: float):
		var rr := 0.5 + (r - 0.5) * k
		if is_instance_valid(rf):
			rf.emission_ring_radius = rr
			rf.emission_ring_inner_radius = rr * 0.92
		if is_instance_valid(rs):
			rs.emission_ring_radius = rr
			rs.emission_ring_inner_radius = rr * 0.92, 0.0, 1.0, r / 7.0 * 0.45)
	tw.tween_interval(0.35)
	tw.tween_callback(func():
		if is_instance_valid(rf):
			rf.emitting = false
		if is_instance_valid(rs):
			rs.emitting = false)
	temp.append([null, 0.9, c + Vector3(0, 1.5, 0), 7.0, r + 6.0])


## Cuerpo en llamas mientras dure la quemadura
func burning(node: Node3D, dur: float) -> void:
	if node == null or dur <= 0.0:
		return
	for b in bodies:
		if b["n"] == node:
			b["life"] = maxf(float(b["life"]), dur)
			return
	if bodies.size() >= MAX_BODY:
		return
	var fx := []
	for bn in ["Spine2", "Hips", "LeftArm", "RightArm", "LeftLeg", "RightLeg"]:
		var f := _flames(12, 0.6, 0.22, 0.4)
		f.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		f.emission_sphere_radius = 0.09
		f.set_meta("bone", bn)
		fx.append(f)
	var eb := _embers(14, 1.6, 1.2)
	eb.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	eb.emission_sphere_radius = 0.4
	eb.set_meta("bone", "Spine")
	fx.append(eb)
	var sm := _smoke(8, 2.5, 0.7)
	sm.set_meta("bone", "Head")
	fx.append(sm)
	for f in fx:
		add_child(f)
		f.emitting = true
	bodies.append({"n": node, "life": dur, "fx": fx})


## Llamas en la hoja mientras el arma esta cargada
func blade_on(holder: Node3D) -> void:
	for b in blades:
		if b["h"] == holder:
			return
	var f := _flames(70, 0.55, 0.16, 0.4)
	f.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	var e := _embers(14, 1.4, 0.8)
	e.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	add_child(f)
	add_child(e)
	f.emitting = true
	e.emitting = true
	blades.append({"h": holder, "fx": [f, e]})


## Convierte un proyectil en bola de fuego con estela continua
func fireball(n: Node3D, size := 1.0) -> void:
	var root := Node3D.new()
	add_child(root)
	root.global_position = n.global_position
	var core := _flames(40, 0.35, 0.35 * size, 0.3)
	core.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	core.emission_sphere_radius = 0.12 * size
	core.local_coords = true
	root.add_child(core)
	var tr := []
	for i in 8:
		var e := _flames(14, 0.45, 0.3 * size, 0.2)
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		e.emission_sphere_radius = 0.08 * size
		root.add_child(e)
		tr.append(e)
	for i in 3:
		var s := _smoke(10, 1.4, 0.45 * size)
		s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		s.emission_sphere_radius = 0.1
		root.add_child(s)
		tr.append(s)
	for c in root.get_children():
		(c as CPUParticles3D).emitting = true
	follow.append({"n": n, "root": root, "tr": tr, "prev": n.global_position, "size": size, "rock": null})


## Meteoro: roca ardiendo con estela gruesa (sigue al nodo que cae)
func meteor(n: Node3D) -> void:
	var root := Node3D.new()
	add_child(root)
	root.global_position = n.global_position
	var core := _flames(60, 0.3, 1.0, 0.5)
	core.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	core.emission_sphere_radius = 0.3
	core.local_coords = true
	root.add_child(core)
	var tr := []
	for i in 12:
		var e := _flames(30, 0.8, 1.0, 0.3)
		e.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		e.emission_sphere_radius = 0.25
		root.add_child(e)
		tr.append(e)
	for i in 4:
		var s := _smoke(14, 2.2, 1.1)
		s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		s.emission_sphere_radius = 0.35
		root.add_child(s)
		tr.append(s)
	var rock := MeshInstance3D.new()
	var sp := SphereMesh.new()
	sp.radius = 0.35
	sp.height = 0.7
	rock.mesh = sp
	var rm := StandardMaterial3D.new()
	rm.albedo_color = Color(0.15, 0.08, 0.05)
	rm.emission_enabled = true
	rm.emission = Color(1.0, 0.35, 0.08)
	rm.emission_energy_multiplier = 2.0
	rock.material_override = rm
	root.add_child(rock)
	for c in root.get_children():
		if c is CPUParticles3D:
			(c as CPUParticles3D).emitting = true
	follow.append({"n": n, "root": root, "tr": tr, "prev": n.global_position, "size": 2.5, "rock": rock})


## Lanzallamas desde la mano durante un tiempo
func thrower(holder: Node3D, dur: float) -> void:
	var f := _flames(260, 0.7, 0.45, 10.0)
	f.spread = 7.0
	f.damping_min = 4.0
	f.damping_max = 6.0
	(f.mesh as QuadMesh).center_offset = Vector3.ZERO
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.25))
	sc.add_point(Vector2(0.5, 2.0))
	sc.add_point(Vector2(1, 3.2))
	f.scale_amount_curve = sc
	var sm := _smoke(40, 1.8, 0.9)
	sm.initial_velocity_min = 3.0
	sm.initial_velocity_max = 5.0
	sm.damping_min = 2.0
	sm.damping_max = 3.0
	add_child(f)
	add_child(sm)
	f.emitting = true
	sm.emitting = true
	throwers.append({"h": holder, "life": dur, "f": f, "sm": sm})


## Llamar cada cuadro mientras alguien esquiva o vuela: deja fuego en el camino
func run(node: Node3D) -> void:
	var p := node.global_position
	if not node.has_meta("vf_run") or float(node.get_meta("vf_run_t")) < t - 0.3:
		node.set_meta("vf_run", p)
		node.set_meta("vf_run_t", t)
		return
	var last: Vector3 = node.get_meta("vf_run")
	node.set_meta("vf_run_t", t)
	var d := last.distance_to(p)
	if d < 0.45:
		return
	var n := mini(3, int(d / 0.45))
	for j in n:
		var q := last.lerp(p, float(j + 1) / n)
		var gf := _flames(8, 0.55, 0.28, 0.4)
		gf.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		gf.emission_sphere_radius = 0.18
		_add_tmp(gf, q + Vector3(randf_range(-0.12, 0.12), 0.05, randf_range(-0.12, 0.12)), 1.6)
		var tw := gf.create_tween()
		tw.tween_interval(1.0 + randf() * 0.2)
		tw.tween_callback(func():
			if is_instance_valid(gf):
				gf.emitting = false)
	node.set_meta("vf_run", p)
	temp.append([null, 0.3, p + Vector3(0, 1.0, 0), 3.5, 8.0])


# ------------------------------------------------------------------
# Cada cuadro
# ------------------------------------------------------------------

func _process(dt: float) -> void:
	t += dt
	lreq.clear()
	var fl := _flick()
	# Temporales (nodos) y destellos de luz que se apagan
	for i in range(temp.size() - 1, -1, -1):
		var x: Array = temp[i]
		x[1] = float(x[1]) - dt
		if x[0] == null and x.size() > 2:
			if float(x[1]) > 0.0:
				_light(x[2], float(x[3]) * clampf(float(x[1]) / 0.5, 0.0, 1.0) * fl, x[4])
		if float(x[1]) <= 0.0:
			if x[0] != null and is_instance_valid(x[0]):
				x[0].queue_free()
			temp.remove_at(i)
	_tick_bodies(dt, fl)
	_tick_blades(fl)
	_tick_follow(dt, fl)
	_tick_throwers(dt, fl)
	_lights_apply()


func _tick_bodies(dt: float, fl: float) -> void:
	for i in range(bodies.size() - 1, -1, -1):
		var b: Dictionary = bodies[i]
		b["life"] = float(b["life"]) - dt
		var n = b["n"]
		var gone: bool = not is_instance_valid(n) or not n.is_inside_tree() or n.get("dead") == true or n.get("alive") == false
		if gone or float(b["life"]) <= 0.0:
			for f in b["fx"]:
				_retire(f, 2.6)
			bodies.remove_at(i)
			continue
		var m = n.get("model")
		for f in b["fx"]:
			var bn := str(f.get_meta("bone"))
			var p: Vector3 = (n as Node3D).global_position + Vector3(0, 1.0, 0)
			if m != null and is_instance_valid(m) and m.skel != null:
				var bi: int = m._bone(bn)
				if bi >= 0:
					p = m.skel.global_transform * m.skel.get_bone_global_pose(bi).origin
			(f as Node3D).global_position = p
		_light((n as Node3D).global_position + Vector3(0, 1.4, 0), 2.2 * fl, 5.0)


func _tick_blades(fl: float) -> void:
	for i in range(blades.size() - 1, -1, -1):
		var b: Dictionary = blades[i]
		var h = b["h"]
		var ok: bool = is_instance_valid(h) and h.is_inside_tree() and float(h.get("imbue_t")) > 0.0 and str(h.get("el")) == "fuego" and not h.get("dead")
		var m = h.get("model") if is_instance_valid(h) else null
		if not ok or m == null or not is_instance_valid(m) or m.weapon_r == null:
			for f in b["fx"]:
				_retire(f, 2.0)
			blades.remove_at(i)
			continue
		var ab := _blade_axis(m)
		var a: Vector3 = ab[0]
		var e: Vector3 = ab[1]
		var mid := (a + e) * 0.5
		var ln := a.distance_to(e)
		var yb := (e - a).normalized()
		var xb := yb.cross(Vector3.FORWARD).normalized()
		if xb.length_squared() < 0.01:
			xb = Vector3.RIGHT
		var zb := xb.cross(yb).normalized()
		for f in b["fx"]:
			(f as Node3D).global_transform = Transform3D(Basis(xb, yb, zb), mid)
			(f as CPUParticles3D).emission_box_extents = Vector3(0.02, ln * 0.5, 0.02)
		_light(mid + Vector3(0, 0.2, 0), 1.8 * fl, 4.5)


## Eje del arma: de la mano hacia la punta, empezando despues de la guarda
func _blade_axis(m) -> Array:
	var w: Node3D = m.weapon_r
	var hand := (m as Node3D).global_position + Vector3(0, 1.0, 0)
	if m.skel != null:
		var bi: int = m._bone("RightHand")
		if bi >= 0:
			hand = m.skel.global_transform * m.skel.get_bone_global_pose(bi).origin
	if not w.has_meta("vf_ax"):
		var inv := w.global_transform.affine_inverse()
		var bb := AABB()
		var first := true
		for c in w.find_children("*", "MeshInstance3D", true, false):
			var mi := c as MeshInstance3D
			var lb := (inv * mi.global_transform) * mi.get_aabb()
			bb = lb if first else bb.merge(lb)
			first = false
		var ax := bb.get_longest_axis_index()
		var e0 := bb.get_center()
		var e1 := bb.get_center()
		e0[ax] = bb.position[ax]
		e1[ax] = bb.end[ax]
		var hl: Vector3 = inv * hand
		w.set_meta("vf_ax", e1 if e1.distance_to(hl) > e0.distance_to(hl) else e0)
	var tip: Vector3 = w.global_transform * (w.get_meta("vf_ax") as Vector3)
	return [hand.lerp(tip, 0.24), tip]


func _tick_follow(_dt: float, fl: float) -> void:
	for i in range(follow.size() - 1, -1, -1):
		var f: Dictionary = follow[i]
		var n = f["n"]
		var root: Node3D = f["root"]
		if not is_instance_valid(n) or not n.is_inside_tree():
			if f["rock"] != null and is_instance_valid(f["rock"]):
				(f["rock"] as Node3D).visible = false
			_retire(root, 2.6)
			follow.remove_at(i)
			continue
		var cur: Vector3 = (n as Node3D).global_position
		var prev: Vector3 = f["prev"]
		root.global_position = cur
		# Los emisores de estela se reparten en el tramo recorrido este cuadro
		var tr: Array = f["tr"]
		for j in tr.size():
			if is_instance_valid(tr[j]):
				(tr[j] as Node3D).global_position = prev.lerp(cur, float(j + 1) / tr.size())
		f["prev"] = cur
		_light(cur, (3.0 + float(f["size"]) * 1.5) * fl, 6.0 + float(f["size"]) * 4.0)


func _tick_throwers(dt: float, fl: float) -> void:
	for i in range(throwers.size() - 1, -1, -1):
		var x: Dictionary = throwers[i]
		x["life"] = float(x["life"]) - dt
		var h = x["h"]
		var alive_h: bool = is_instance_valid(h) and h.is_inside_tree() and h.get("dead") != true and h.get("alive") != false
		if not alive_h or float(x["life"]) <= 0.0:
			_retire(x["f"], 1.6)
			_retire(x["sm"], 2.2)
			throwers.remove_at(i)
			continue
		var yaw := float(h.get("yaw")) if h.get("yaw") != null else 0.0
		var fw := Vector3(sin(yaw), 0, cos(yaw))
		var hand := (h as Node3D).global_position + Vector3(0, 1.25, 0) + fw * 1.0
		var f: CPUParticles3D = x["f"]
		var sm: CPUParticles3D = x["sm"]
		f.global_position = hand
		f.direction = fw + Vector3(0, 0.04, 0)
		sm.global_position = hand + fw * 1.5 + Vector3(0, 0.3, 0)
		sm.direction = fw + Vector3(0, 0.3, 0)
		_light(hand + fw * 2.5 + Vector3(0, 0.5, 0), 5.0 * fl, 9.0)


## Las luces mas fuertes del cuadro se asignan a luces reales, y la mayor
## ilumina el humo (luz global del shader)
func _lights_apply() -> void:
	lreq.sort_custom(func(x, y): return x[1] > y[1])
	for i in MAX_LIGHTS:
		var l: OmniLight3D = lights[i]
		if i < lreq.size() and float(lreq[i][1]) > 0.05:
			l.visible = true
			l.global_position = lreq[i][0]
			l.light_energy = lreq[i][1]
			l.omni_range = lreq[i][2]
		else:
			l.visible = false
	if lreq.size() > 0:
		RenderingServer.global_shader_parameter_set("fire_light_pos", lreq[0][0])
		RenderingServer.global_shader_parameter_set("fire_light_e", lreq[0][1])
	else:
		RenderingServer.global_shader_parameter_set("fire_light_e", 0.0)


## Quemadura en el suelo con brasa que pasa de naranja a rojo
func _scorch(p: Vector3, s: float) -> void:
	for add in [false, true]:
		var d := MeshInstance3D.new()
		var q := PlaneMesh.new()
		var sz := (2.0 if add else 3.0) * s
		q.size = Vector2(sz, sz)
		d.mesh = q
		var dm := StandardMaterial3D.new()
		dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		dm.disable_fog = true
		if add:
			dm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		dm.albedo_texture = Fx.glow_tex()
		dm.albedo_color = Color(0, 0, 0, 0)
		d.material_override = dm
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(d)
		d.global_position = Vector3(p.x, 0.016 if add else 0.012, p.z)
		var tw := d.create_tween()
		if add:
			tw.tween_method(func(k: float):
				var gc := Color(1.8, 0.7, 0.2).lerp(Color(0.8, 0.12, 0.03), clampf(k / 2.5, 0.0, 1.0))
				gc.a = clampf(1.0 - k / 5.0, 0.0, 1.0)
				dm.albedo_color = gc, 0.0, 5.0, 5.0)
		else:
			tw.tween_method(func(k: float):
				dm.albedo_color = Color(0.05, 0.035, 0.025, 0.45 * clampf(1.0 - (k - 4.5) / 1.5, 0.0, 1.0)), 0.0, 6.0, 6.0)
		tw.tween_callback(d.queue_free)
