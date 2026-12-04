class_name VfxRayo
extends Node3D
## Efectos de electricidad realistas del elemento rayo (los del video de prueba).
## Un solo nodo dibuja todos los rayos de la escena en una malla por cuadro.

# Con luz de dia el halo azul es lo que recorta el rayo contra el fondo claro
const C_GLOW := Color(0.25, 0.45, 1.0, 0.08)
const C_HALO := Color(0.35, 0.6, 1.0, 0.55)
const C_CORE := Color(2.6, 2.8, 3.2, 1.0)
const MAX_BODY := 10
const MAX_LIGHTS := 4

static var inst: VfxRayo

var im: ImmediateMesh
var fx: Array = []
var blades: Array = []
var lines: Array = []
var lights: Array = []
var sparks: Array = []
var smoke_tex: Texture2D
var t := 0.0


## Devuelve el nodo de efectos de la escena actual (lo crea si hace falta)
static func get_for(parent: Node) -> VfxRayo:
	if is_instance_valid(inst) and inst.is_inside_tree():
		return inst
	if parent == null or not parent.is_inside_tree():
		return null
	inst = VfxRayo.new()
	parent.add_child(inst)
	return inst


## Es un color electrico (azul celeste del rayo)
static func is_volt(c: Color) -> bool:
	return c.s > 0.3 and c.h > 0.5 and c.h < 0.64 and c.v > 0.5


func _ready() -> void:
	top_level = true
	im = ImmediateMesh.new()
	var mi := MeshInstance3D.new()
	mi.mesh = im
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.albedo_texture = _soft_tex()
	m.disable_fog = true
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.extra_cull_margin = 16384.0
	add_child(mi)
	for i in MAX_LIGHTS:
		var l := OmniLight3D.new()
		l.light_color = Color(0.55, 0.75, 1.0)
		l.light_energy = 0.0
		l.visible = false
		add_child(l)
		lights.append(l)


func _soft_tex() -> Texture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.5, Color(1, 1, 1, 1))
	g.add_point(0.3, Color(1, 1, 1, 0.35))
	g.add_point(0.7, Color(1, 1, 1, 0.35))
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.width = 64
	tx.height = 4
	return tx


# ------------------------------------------------------------------
# API
# ------------------------------------------------------------------

## Rayo entre dos puntos: golpea 3 veces por el mismo camino y se apaga.
## Si cae desde arriba hacia el suelo se dibuja como rayo del cielo.
func bolt(a: Vector3, b: Vector3, width := 0.12) -> void:
	if a.y - b.y > 6.0 and b.y < 1.6 and Vector2(a.x - b.x, a.z - b.z).length() < a.y - b.y:
		sky(Vector3(b.x, 0.0, b.z), b.y > 0.4)
		return
	var w := clampf(width * 0.55, 0.05, 0.14)
	fx.append({"k": "bolt", "t": 0.0, "life": 0.6, "a": a, "b": b, "w": w, "path": [], "rs": false, "sp": false})


## Rayo que cae del cielo con guia escalonada, quemadura, chispas y humo
func sky(gp: Vector3, _on_body := false) -> void:
	var top := gp + Vector3(randf_range(-2.5, 2.5), 24.0, randf_range(-5.0, -2.0))
	fx.append({"k": "sky", "t": 0.0, "life": 0.95, "a": top, "b": gp, "path": [], "lead": [], "gr": [], "rs": false, "hit": false})


## Chispas recorriendo el cuerpo de alguien (aturdido o en Bobina)
func body(node: Node3D, dur: float) -> void:
	if node == null or dur <= 0.0:
		return
	for f in fx:
		if f["k"] == "body" and f["n"] == node:
			f["life"] = maxf(float(f["life"]), float(f["t"]) + dur)
			return
	var n := 0
	for f in fx:
		if f["k"] == "body":
			n += 1
	if n >= MAX_BODY:
		return
	fx.append({"k": "body", "t": 0.0, "life": dur, "n": node, "slot": -1, "L": []})


## Arcos en la hoja mientras el arma esta cargada
func blade_on(holder: Node3D) -> void:
	if not blades.has(holder):
		blades.append(holder)


## Carga de energia en la mano: se junta y estalla
func charge(holder: Node3D) -> void:
	fx.append({"k": "charge", "t": 0.0, "life": 0.85, "n": holder, "slot": -1, "L": [], "bf": false})


## Onda de choque electrica a ras de suelo
func shock(p: Vector3, r: float) -> void:
	fx.append({"k": "shock", "t": 0.0, "life": 0.9, "p": Vector3(p.x, 0.0, p.z), "r": r, "slot": -1, "L": [], "sb": false})


## Estela electrica al esquivar o al teletransportarse
func trail(a: Vector3, b: Vector3, life := 0.7) -> void:
	if a.distance_to(b) < 0.3:
		return
	fx.append({"k": "trail", "t": 0.0, "life": life, "a": a, "b": b, "slot": -1, "L": []})


## Llamar cada cuadro mientras alguien corre o esquiva: deja estela por tramos
func run(node: Node3D) -> void:
	var p := node.global_position + Vector3(0, 1.0, 0)
	var k := "vr_run"
	if not node.has_meta(k) or float(node.get_meta("vr_run_t")) < t - 0.3:
		node.set_meta(k, p)
		node.set_meta("vr_run_t", t)
		return
	var last: Vector3 = node.get_meta(k)
	node.set_meta("vr_run_t", t)
	if last.distance_to(p) > 0.9:
		trail(last, p, 0.45)
		_spark_burst(node.global_position + Vector3(0, 0.1, 0), 3, 2.0)
		node.set_meta(k, p)


# ------------------------------------------------------------------
# Cada cuadro
# ------------------------------------------------------------------

func _process(dt: float) -> void:
	t += dt
	lines.clear()
	var lt_req := []
	for i in range(fx.size() - 1, -1, -1):
		var f: Dictionary = fx[i]
		f["t"] = float(f["t"]) + dt
		if float(f["t"]) >= float(f["life"]):
			fx.remove_at(i)
			continue
		var r = call("_fx_" + str(f["k"]), f)
		if r is Array and r.size() == 3:
			lt_req.append(r)
	for i in range(blades.size() - 1, -1, -1):
		var h = blades[i]
		if not is_instance_valid(h) or not h.is_inside_tree() or float(h.get("imbue_t")) <= 0.0 or str(h.get("el")) != "rayo" or h.get("dead"):
			blades.remove_at(i)
			continue
		var r2 = _fx_blade(h)
		if r2 is Array:
			lt_req.append(r2)
	_lights(lt_req)
	for i in range(sparks.size() - 1, -1, -1):
		sparks[i][1] -= dt
		if sparks[i][1] <= 0.0:
			if is_instance_valid(sparks[i][0]):
				sparks[i][0].queue_free()
			sparks.remove_at(i)
	_redraw()


## Las luces mas fuertes del cuadro se asignan a las luces reales
func _lights(req: Array) -> void:
	req.sort_custom(func(x, y): return x[1] > y[1])
	for i in MAX_LIGHTS:
		var l: OmniLight3D = lights[i]
		if i < req.size() and float(req[i][1]) > 0.05:
			l.visible = true
			l.global_position = req[i][0]
			l.light_energy = req[i][1]
			l.omni_range = req[i][2]
		else:
			l.visible = false


# ------------------------------------------------------------------
# Efectos
# ------------------------------------------------------------------

func _fx_bolt(f: Dictionary):
	var x: float = f["t"]
	var p := _pulse(x)
	if p <= 0.0:
		return null
	if x > 0.09 and not f["rs"]:
		f["rs"] = true
		f["path"] = []
	if (f["path"] as Array).is_empty():
		f["path"] = _bolt(f["a"], f["b"], f["w"], 0.22, 2)
	_add(f["path"], p)
	if not f["sp"]:
		f["sp"] = true
		_spark_burst(f["b"], 18, 5.0)
	var a: Vector3 = f["a"]
	var b: Vector3 = f["b"]
	return [(a + b) * 0.5 + Vector3(0, 0.6, 0), 4.0 * p, 10.0]


func _fx_sky(f: Dictionary):
	var cyc: float = f["t"]
	var top: Vector3 = f["a"]
	var gp: Vector3 = f["b"]
	if cyc < 0.12:
		if (f["lead"] as Array).is_empty():
			f["lead"] = _bolt(top, gp, 0.05, 0.3, 3)
		var k := cyc / 0.12
		var yc := lerpf(top.y, gp.y, k)
		for l in f["lead"]:
			var cut := []
			for q in l["p"]:
				if (q as Vector3).y >= yc:
					cut.append(q)
			if cut.size() > 1:
				lines.append({"p": cut, "w0": 0.04, "w1": 0.02, "a": 0.35})
		return [gp + Vector3(0, 6, 0), 1.5 * k, 22.0]
	var x := cyc - 0.12
	var p := _pulse(x)
	if p <= 0.0:
		return null
	if x > 0.09 and not f["rs"]:
		f["rs"] = true
		f["path"] = []
	if (f["path"] as Array).is_empty():
		f["path"] = _bolt(top, gp, 0.09, 0.26, 3)
	_add(f["path"], p)
	if not f["hit"]:
		f["hit"] = true
		_spark_burst(gp + Vector3(0, 0.05, 0), 50, 8.0, Vector3.UP, 80.0)
		_scorch(gp)
		_smoke(gp + Vector3(0, 0.3, 0))
		var gm = get_parent()
		if gm and gm.has_method("shake"):
			gm.shake(0.12)
	if (f["gr"] as Array).is_empty():
		var R := []
		for i in 6:
			var a := randf() * TAU
			R.append_array(_bolt(gp + Vector3(0, 0.03, 0), gp + Vector3(sin(a) * randf_range(1.2, 2.6), 0.03, cos(a) * randf_range(1.2, 2.6)), 0.06, 0.3, 1))
		f["gr"] = R
	_add(f["gr"], p)
	return [gp + Vector3(0, 3, 0), 12.0 * p, 24.0]


func _fx_body(f: Dictionary):
	var n = f["n"]
	if not is_instance_valid(n) or not n.is_inside_tree() or n.get("dead") == true or n.get("alive") == false:
		f["life"] = 0.0
		return null
	var slot := int(float(f["t"]) * 14.0)
	if slot != int(f["slot"]):
		f["slot"] = slot
		var B := _bones(n)
		var R := []
		if B.size() >= 4:
			for i in 2:
				var i0 := randi() % B.size()
				var i1 := randi() % B.size()
				var p0: Vector3 = B[i0] + _rv(0.1)
				var p1: Vector3 = (B[i1] + _rv(0.1)) if B[i0].distance_to(B[i1]) < 0.6 else p0 + _rv(0.35)
				R.append_array(_bolt(p0, p1, 0.05, 0.35, 1))
			if randf() < 0.07:
				_spark_burst(B[randi() % B.size()], 5, 1.8)
		f["L"] = R
	# El ultimo cuarto de segundo se apaga
	var fade := clampf((float(f["life"]) - float(f["t"])) / 0.25, 0.0, 1.0)
	_add(f["L"], fade)
	return [(n as Node3D).global_position + Vector3(0, 1.0, 0), randf_range(1.0, 2.0) * fade, 4.0]


func _fx_charge(f: Dictionary):
	var h = f["n"]
	if not is_instance_valid(h) or not h.is_inside_tree():
		f["life"] = 0.0
		return null
	var hand := _hand(h)
	var cyc: float = f["t"]
	if cyc < 0.55:
		var r := 0.1 + cyc * 0.3
		var slot := int(cyc * 20.0)
		if slot != int(f["slot"]):
			f["slot"] = slot
			var R := []
			for i in 5:
				var o := _rv(1.0).normalized() * (r + 0.6)
				R.append_array(_bolt(hand + o, hand + o.normalized() * r * 0.5, 0.04, 0.3, 1))
			for i in 2:
				var o2 := _rv(1.0).normalized() * r
				R.append_array(_bolt(hand + o2, hand - o2, 0.03, 0.4, 0))
			f["L"] = R
		_add(f["L"], 0.6 + cyc * 0.6)
		return [hand, 1.0 + cyc * 5.0, 4.0 + cyc * 4.0]
	if not f["bf"]:
		f["bf"] = true
		_spark_burst(hand, 22, 4.0, Vector3.UP, 80.0)
	var k := 1.0 - (cyc - 0.55) / 0.3
	return [hand, 5.0 * k, 8.0]


func _fx_shock(f: Dictionary):
	var cyc: float = f["t"]
	var R0: float = f["r"]
	var c: Vector3 = f["p"]
	var r := 0.4 + (R0 - 0.4) * clampf(cyc / 0.6, 0.0, 1.0)
	var fade := clampf(1.0 - (cyc - 0.35) / 0.55, 0.0, 1.0)
	var slot := int(cyc * 20.0)
	if slot != int(f["slot"]):
		f["slot"] = slot
		var R := []
		var segs := clampi(int(r * 3.0), 8, 18)
		var a0 := randf() * TAU
		for i in segs:
			var a := a0 + TAU * i / segs
			var b := a + TAU / segs * randf_range(0.6, 1.0)
			R.append_array(_bolt(c + Vector3(sin(a) * r, 0.05, cos(a) * r), c + Vector3(sin(b) * r, 0.05, cos(b) * r), 0.07, 0.35, 0))
		for i in 5:
			var a2 := randf() * TAU
			var p0 := c + Vector3(sin(a2) * r, 0.05, cos(a2) * r)
			R.append_array(_bolt(p0, p0 + Vector3(0, randf_range(0.5, 1.1), 0) + _rv(0.3), 0.05, 0.35, 0))
		f["L"] = R
		if randf() < 0.4:
			var a3 := randf() * TAU
			_spark_burst(c + Vector3(sin(a3) * r, 0.05, cos(a3) * r), 4, 2.5)
	_add(f["L"], fade)
	if not f["sb"]:
		f["sb"] = true
		_spark_burst(c + Vector3(0, 0.1, 0), 30, 6.0, Vector3.UP, 85.0)
		_scorch(c, 0.6)
	return [c + Vector3(0, 3.0, 0), 5.0 * fade, r + 6.0]


func _fx_trail(f: Dictionary):
	var cyc: float = f["t"]
	var fade := clampf(1.0 - cyc / float(f["life"]), 0.0, 1.0)
	var slot := int(cyc * 16.0)
	var a: Vector3 = f["a"]
	var b: Vector3 = f["b"]
	if slot != int(f["slot"]):
		f["slot"] = slot
		var R := []
		for j in 3:
			R.append_array(_bolt(a + Vector3(0, randf_range(-0.5, 0.5), 0), b + Vector3(0, randf_range(-0.5, 0.5), 0), 0.06, 0.08, 2))
		f["L"] = R
	_add(f["L"], fade)
	return [b, 3.0 * fade, 9.0]


## Arcos pegados al filo: el rayo se guarda relativo a la hoja y se recoloca
## cada cuadro, siempre dentro del ancho real del metal en cada tramo
func _fx_blade(h):
	var m = h.get("model")
	if m == null or not is_instance_valid(m) or m.weapon_r == null:
		return null
	var bl := _blade(m)
	if bl.is_empty():
		return null
	var a: Vector3 = bl[0]
	var b: Vector3 = bl[1]
	var wd: Vector3 = bl[2]
	var nd: Vector3 = bl[3]
	var PW: Array = bl[4]
	var PT: Array = bl[5]
	var cam := get_viewport().get_camera_3d()
	if cam and nd.dot(cam.global_position - (a + b) * 0.5) < 0.0:
		nd = -nd
	var hw: float = PW[3]
	var slot := int(t * 24.0)
	var L: Array
	if h.has_meta("vr_slot") and int(h.get_meta("vr_slot")) == slot:
		L = h.get_meta("vr_L")
	else:
		var R := []
		for sd in [-1.0, 1.0]:
			R.append_array(_bolt(a + wd * hw * sd, b, 0.03, 0.035, 0, 0.9))
		for i in 3:
			var u := randf_range(0.0, 0.85)
			var v := clampf(u + randf_range(0.06, 0.16), 0.0, 1.0)
			var s0 := -1.0 if randf() < 0.5 else 1.0
			R.append_array(_bolt(a.lerp(b, u) + wd * hw * s0, a.lerp(b, v) - wd * hw * s0, 0.028, 0.06, 0, 0.9))
		var ax := (b - a).normalized()
		for l in R:
			var Q := []
			for p in l["p"]:
				Q.append(Vector2((p - a).dot(ax) / a.distance_to(b), (p - a).dot(wd)))
			l["p"] = Q
		L = R
		h.set_meta("vr_slot", slot)
		h.set_meta("vr_L", L)
	var ax2 := (b - a).normalized()
	var ln := a.distance_to(b)
	var W := []
	for l in L:
		var P := []
		for q in l["p"]:
			P.append(a + ax2 * q.x * ln + wd * q.y)
		var c: Dictionary = l.duplicate()
		c["p"] = P
		c["blade"] = true
		W.append(c)
	_add(_on_blade(W, a, b, wd, nd, PW, PT))
	return [a.lerp(b, 0.6), randf_range(1.2, 2.0), 3.5]


# ------------------------------------------------------------------
# Geometria
# ------------------------------------------------------------------

## Rayo fractal: desplazamiento del punto medio con ramas que se afinan
func _bolt(a: Vector3, b: Vector3, w: float, rough := 0.28, depth := 2, alpha := 1.0) -> Array:
	var pts := [a, b]
	var d := a.distance_to(b) * rough
	var lv := clampi(int(log(maxf(a.distance_to(b), 0.06) / 0.05) / log(2.0)), 2, 7)
	for l in lv:
		var np := [pts[0]]
		for i in pts.size() - 1:
			var p0: Vector3 = pts[i]
			var p1: Vector3 = pts[i + 1]
			var mid := (p0 + p1) * 0.5
			var dir := (p1 - p0).normalized()
			var r := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))
			r -= dir * r.dot(dir)
			np.append(mid + r * d)
			np.append(p1)
		pts = np
		d *= 0.5
	var L := [{"p": pts, "w0": w, "w1": w * 0.35, "a": alpha}]
	if depth > 0:
		var nb := randi_range(1, 2 + depth)
		for j in nb:
			var i0 := randi_range(int(pts.size() * 0.15), int(pts.size() * 0.8))
			var s: Vector3 = pts[i0]
			var rest := s.distance_to(b)
			var dir2 := (b - a).normalized()
			var off := Vector3(randf_range(-1, 1), randf_range(-0.6, 0.6), randf_range(-1, 1)).normalized()
			var e := s + (dir2 * 0.6 + off * 0.8).normalized() * rest * randf_range(0.2, 0.5)
			var f := float(i0) / pts.size()
			L.append_array(_bolt(s, e, w * lerpf(1.0, 0.35, f) * 0.5, rough * 1.1, depth - 1, alpha * 0.8))
	return L


## Pulso de descarga: 3 golpes seguidos por el mismo camino y luego se apaga
func _pulse(x: float) -> float:
	if x < 0.0:
		return 0.0
	if x < 0.06:
		return 1.0
	if x < 0.09:
		return 0.15
	if x < 0.15:
		return 0.9
	if x < 0.19:
		return 0.2
	if x < 0.24:
		return 0.75
	return maxf(0.0, 0.5 * (1.0 - (x - 0.24) / 0.3))


func _add(L: Array, a := 1.0) -> void:
	for l in L:
		var c: Dictionary = l.duplicate()
		c["a"] = float(l["a"]) * a
		lines.append(c)


func _rv(s: float) -> Vector3:
	return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * s


func _hand(h) -> Vector3:
	var m = h.get("model")
	if m != null and is_instance_valid(m) and m.skel != null:
		var b: int = m._bone("RightHand")
		if b >= 0:
			return m.skel.global_transform * m.skel.get_bone_global_pose(b).origin
	return (h as Node3D).global_position + Vector3(0.3, 1.2, 0)


## Huesos del cuerpo; sin esqueleto, puntos dentro de una capsula
func _bones(n) -> Array:
	var L := []
	var m = n.get("model")
	if m != null and is_instance_valid(m) and m.skel != null:
		for nm in ["Head", "Spine2", "Spine", "Hips", "LeftArm", "RightArm", "LeftForeArm", "RightForeArm", "LeftHand", "RightHand", "LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]:
			var b: int = m._bone(nm)
			if b >= 0:
				L.append(m.skel.global_transform * m.skel.get_bone_global_pose(b).origin)
	if L.size() < 4:
		var p: Vector3 = (n as Node3D).global_position
		for i in 10:
			L.append(p + Vector3(randf_range(-0.3, 0.3), randf_range(0.2, 1.7), randf_range(-0.3, 0.3)))
	return L


## Eje y perfil real de la hoja por tramos, medido en la malla del arma
func _blade(m) -> Array:
	var w: Node3D = m.weapon_r
	if w == null or not w.is_inside_tree():
		return []
	var inv := w.global_transform.affine_inverse()
	var key := "vr_prof"
	if not w.has_meta(key):
		var bb := AABB()
		var first := true
		var ms := w.find_children("*", "MeshInstance3D", true, false)
		if ms.is_empty():
			return []
		for c in ms:
			var mi := c as MeshInstance3D
			var lb := (inv * mi.global_transform) * mi.get_aabb()
			bb = lb if first else bb.merge(lb)
			first = false
		var ax := bb.get_longest_axis_index()
		var e0 := bb.get_center()
		var e1 := bb.get_center()
		e0[ax] = bb.position[ax]
		e1[ax] = bb.end[ax]
		var hand := _hand_of_model(m)
		var hl: Vector3 = inv * hand
		var tip_l := e1 if absf(e1[ax] - hl[ax]) > absf(e0[ax] - hl[ax]) else e0
		var base_ax: float = lerpf(hl[ax], tip_l[ax], 0.24)
		var sz := bb.size
		var ax2 := 0
		var best := -1.0
		for i in 3:
			if i != ax and sz[i] > best:
				best = sz[i]
				ax2 = i
		var ax3 := 3 - ax - ax2
		var bins := []
		for i in 12:
			bins.append([9.0, -9.0, 9.0, -9.0])
		for c in ms:
			var mi := c as MeshInstance3D
			if mi.mesh == null:
				continue
			var tr := inv * mi.global_transform
			for si in mi.mesh.get_surface_count():
				for v in mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
					var q: Vector3 = tr * v
					var f := (q[ax] - base_ax) / (tip_l[ax] - base_ax)
					if f >= 0.0 and f < 1.0:
						var B: Array = bins[int(f * 12)]
						B[0] = minf(B[0], q[ax2]); B[1] = maxf(B[1], q[ax2])
						B[2] = minf(B[2], q[ax3]); B[3] = maxf(B[3], q[ax3])
		var pw := []
		var pt := []
		var cx := 0.0
		var cn := 0.0
		var nb := 0
		for B in bins:
			if B[0] > B[1]:
				pw.append(0.0)
				pt.append(0.0)
				continue
			pw.append((B[1] - B[0]) * 0.5)
			pt.append((B[3] - B[2]) * 0.5)
			cx += (B[1] + B[0]) * 0.5
			cn += (B[3] + B[2]) * 0.5
			nb += 1
		if nb == 0:
			return []
		# Tramos vacios toman el ancho del vecino
		for i in 12:
			if pw[i] <= 0.0:
				pw[i] = pw[i - 1] if i > 0 else 0.02
				pt[i] = pt[i - 1] if i > 0 else 0.01
		var la := Vector3.ZERO
		la[ax2] = cx / nb
		la[ax3] = cn / nb
		la[ax] = base_ax
		var lb2 := la
		lb2[ax] = tip_l[ax]
		w.set_meta(key, [la, lb2, ax2, ax3, pw, pt])
	var P: Array = w.get_meta(key)
	var basis := w.global_transform.basis
	var wv := Vector3.ZERO
	wv[int(P[2])] = 1.0
	var nv := Vector3.ZERO
	nv[int(P[3])] = 1.0
	var sw := (basis * wv).length()
	var st := (basis * nv).length()
	var pw2 := []
	var pt2 := []
	for i in 12:
		pw2.append(float(P[4][i]) * sw)
		pt2.append(float(P[5][i]) * st)
	return [w.global_transform * P[0], w.global_transform * P[1], (basis * wv).normalized(), (basis * nv).normalized(), pw2, pt2]


func _hand_of_model(m) -> Vector3:
	if m.skel != null:
		var b: int = m._bone("RightHand")
		if b >= 0:
			return m.skel.global_transform * m.skel.get_bone_global_pose(b).origin
	return (m as Node3D).global_position + Vector3(0, 1.0, 0)


func _prof(P: Array, f: float) -> float:
	var x := clampf(f * 12.0 - 0.5, 0.0, 11.0)
	var i := int(x)
	return lerpf(P[i], P[mini(i + 1, 11)], x - i) * (1.0 - smoothstep(0.96, 1.0, f))


## Coloca un rayo sobre la cara de la hoja: nunca mas ancho que el filo en cada tramo
func _on_blade(L: Array, a: Vector3, b: Vector3, wd: Vector3, nd: Vector3, PW: Array, PT: Array) -> Array:
	var ax := (b - a).normalized()
	var ln := a.distance_to(b)
	for l in L:
		var P: Array = l["p"]
		for i in P.size():
			var p: Vector3 = P[i]
			var tt := clampf((p - a).dot(ax), 0.0, ln)
			var e := _prof(PW, tt / ln) * 0.92
			var x := clampf((p - a).dot(wd), -e, e)
			var th := _prof(PT, tt / ln) * (1.0 - absf(x) / maxf(e / 0.92, 0.001)) + 0.003
			P[i] = a + ax * tt + wd * x + nd * th
	return L


# ------------------------------------------------------------------
# Chispas, quemadura y humo
# ------------------------------------------------------------------

func _spark_burst(p: Vector3, n: int, spd: float, up := Vector3.UP, spread := 70.0) -> void:
	if sparks.size() > 40:
		return
	var s := CPUParticles3D.new()
	s.one_shot = true
	s.amount = n
	s.lifetime = 0.9
	s.explosiveness = 0.95
	s.direction = up
	s.spread = spread
	s.initial_velocity_min = spd * 0.4
	s.initial_velocity_max = spd
	s.gravity = Vector3(0, -12, 0)
	s.damping_min = 0.5
	s.damping_max = 1.5
	s.lifetime_randomness = 0.6
	var q := SphereMesh.new()
	q.radius = 0.012
	q.height = 0.024
	q.radial_segments = 6
	q.rings = 3
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.disable_fog = true
	q.material = m
	s.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(1.6, 1.8, 2.0, 1))
	g.set_color(1, Color(0.2, 0.4, 1.0, 0))
	g.add_point(0.4, Color(0.7, 0.85, 1.4, 1))
	s.color_ramp = g
	s.position = p
	add_child(s)
	s.emitting = true
	sparks.append([s, 1.6])


## Marca quemada en el suelo con brillo que pasa de azul a naranja
func _scorch(p: Vector3, t0 := 0.0) -> void:
	for add in [false, true]:
		var d := MeshInstance3D.new()
		var q := PlaneMesh.new()
		var sz := 1.6 if add else 2.2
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
				var gc := Color(0.7, 0.85, 1.6).lerp(Color(1.4, 0.55, 0.15), clampf(k / 1.2, 0.0, 1.0))
				gc.a = clampf(1.0 - k / 3.5, 0.0, 1.0)
				dm.albedo_color = gc, t0, 3.5, 3.5 - t0)
		else:
			tw.tween_method(func(k: float):
				dm.albedo_color = Color(0.05, 0.045, 0.04, 0.32 * clampf(1.0 - (k - 2.5) / 1.5, 0.0, 1.0)), t0, 4.0, 4.0 - t0)
		tw.tween_callback(d.queue_free)


func _smoke(p: Vector3) -> void:
	var s := CPUParticles3D.new()
	s.one_shot = true
	s.amount = 10
	s.lifetime = 2.6
	s.explosiveness = 0.7
	s.direction = Vector3.UP
	s.spread = 25.0
	s.initial_velocity_min = 0.4
	s.initial_velocity_max = 1.1
	s.gravity = Vector3(0, 0.15, 0)
	s.damping_min = 0.3
	s.damping_max = 0.6
	s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	s.emission_sphere_radius = 0.5
	var sq := QuadMesh.new()
	sq.size = Vector2(1.0, 1.0)
	var smat := StandardMaterial3D.new()
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	smat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	smat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	smat.vertex_color_use_as_albedo = true
	smat.albedo_texture = Fx.glow_tex()
	smat.disable_fog = true
	sq.material = smat
	s.mesh = sq
	var sc := Curve.new()
	sc.add_point(Vector2(0, 0.5))
	sc.add_point(Vector2(1, 1.0))
	s.scale_amount_curve = sc
	s.scale_amount_min = 1.0
	s.scale_amount_max = 2.2
	var sg := Gradient.new()
	sg.set_color(0, Color(0.32, 0.34, 0.38, 0.0))
	sg.set_color(1, Color(0.3, 0.31, 0.34, 0.0))
	sg.add_point(0.15, Color(0.32, 0.34, 0.38, 0.09))
	s.color_ramp = sg
	s.position = p
	add_child(s)
	s.emitting = true
	sparks.append([s, 3.6])


# ------------------------------------------------------------------
# Dibujo
# ------------------------------------------------------------------

func _redraw() -> void:
	im.clear_surfaces()
	if lines.is_empty():
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return
	var cp := cam.global_position
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in lines:
		var a: float = l["a"]
		if a <= 0.01:
			continue
		var bl: bool = l.get("blade", false)
		var wk := 1.0 if bl else 1.3
		var w0: float = l["w0"] * wk
		var w1: float = l["w1"] * wk
		# En la hoja el resplandor es corto para no salirse del metal
		var gm := 2.5 if bl else 6.0
		var hm := 2.2 if bl else 1.6
		var cg := C_GLOW
		cg.a *= a
		var ch := C_HALO
		ch.a = minf(1.0, ch.a * a * (1.5 if bl else 1.0))
		var cc := C_CORE
		cc.a = minf(1.0, a * 1.2)
		_ribbon(l["p"], w0 * gm, w1 * gm, cg, cp)
		_ribbon(l["p"], w0 * hm, w1 * hm, ch, cp)
		_ribbon(l["p"], w0 * 0.4, w1 * 0.3, cc, cp)
	im.surface_end()


## Cinta que mira a la camara, con grosor que se afina de w0 a w1
func _ribbon(pts: Array, w0: float, w1: float, c: Color, cp: Vector3) -> void:
	var n := pts.size()
	if n < 2:
		return
	var L := []
	var R := []
	for i in n:
		var p: Vector3 = pts[i]
		var d: Vector3 = pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]
		if d.length_squared() < 1e-8:
			d = Vector3.UP
		var s := d.cross(p - cp).normalized() * lerpf(w0, w1, float(i) / (n - 1))
		L.append(p - s)
		R.append(p + s)
	for i in n - 1:
		for v in [[L[i], 0.0], [R[i], 1.0], [R[i + 1], 1.0], [L[i], 0.0], [R[i + 1], 1.0], [L[i + 1], 0.0]]:
			im.surface_set_color(c)
			im.surface_set_uv(Vector2(v[1], 0.5))
			im.surface_add_vertex(v[0])
