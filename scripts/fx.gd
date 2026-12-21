class_name Fx
extends RefCounted
## Efectos visuales (equivalen a fxRing, emitV, fxArc, fxTelegraph, dmgNum de la web).


static var _glow: Texture2D


## Textura redonda y suave para las chispas (GLOW_T de la web).
static func glow_tex() -> Texture2D:
	if _glow == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.35, Color(1, 1, 1, 0.55))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_glow = t
	return _glow


static func _mat(c: Color, additive := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if additive:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.no_depth_test = false
	return m


static func _annulus(r0: float, r1: float, a0 := 0.0, a1 := TAU, seg := 48) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in seg:
		var t0 := a0 + (a1 - a0) * i / seg
		var t1 := a0 + (a1 - a0) * (i + 1) / seg
		var p0 := Vector3(sin(t0) * r0, 0, cos(t0) * r0)
		var p1 := Vector3(sin(t0) * r1, 0, cos(t0) * r1)
		var p2 := Vector3(sin(t1) * r1, 0, cos(t1) * r1)
		var p3 := Vector3(sin(t1) * r0, 0, cos(t1) * r0)
		for p in [p0, p1, p2, p0, p2, p3]:
			st.add_vertex(p)
	return st.commit()


## Anillo que se expande y se desvanece.
static func ring(parent: Node, pos: Vector3, c: Color, r0: float, r1: float, life: float) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _annulus(0.85, 1.0)
	var m := _mat(c)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = pos + Vector3(0, 0.06, 0)
	mi.scale = Vector3.ONE * maxf(0.01, r0)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * r1, life).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tw.tween_property(m, "albedo_color:a", 0.0, life)
	tw.chain().tween_callback(mi.queue_free)


## Chispas que salen de un punto.
static func burst(parent: Node, pos: Vector3, c: Color, n := 12, speed := 4.0, life := 0.5, size := 0.12) -> void:
	if Engine.has_meta("c2"):
		return
	if parent == null or not parent.is_inside_tree():
		return
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.explosiveness = 1.0
	p.amount = maxi(1, int(round(n * Game.pt_k())))
	p.lifetime = life
	p.direction = Vector3.UP
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -6, 0)
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var q := QuadMesh.new()
	q.size = Vector2(size, size) * 2.2
	var m := _mat(c)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.vertex_color_use_as_albedo = true
	m.albedo_texture = glow_tex()
	q.material = m
	p.mesh = q
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = g
	parent.add_child(p)
	p.global_position = pos
	p.emitting = true
	var tw := p.create_tween()
	tw.tween_interval(life + 0.2)
	tw.tween_callback(p.queue_free)


## Arco de corte del arma.
static func arc(parent: Node, pos: Vector3, yaw: float, rng: float, width: float, c: Color, life := 0.25, tilt := 0.0) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var w := minf(width, PI * 1.6)
	mi.mesh = _annulus(rng * 0.55, rng, -w * 0.5, w * 0.5, 24)
	var m := _mat(Color(c.r, c.g, c.b, 0.75))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = pos
	mi.rotation = Vector3(0, yaw, tilt)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(m, "albedo_color:a", 0.0, life)
	tw.tween_property(mi, "scale", Vector3.ONE * 1.12, life)
	tw.chain().tween_callback(mi.queue_free)


## Zona de aviso en el piso antes de un golpe fuerte.
static func telegraph(parent: Node, pos: Vector3, r: float, c: Color, life: float) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	mi.mesh = _annulus(0.0, r, 0.0, TAU, 40)
	var m := _mat(Color(c.r, c.g, c.b, 0.18), false)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = Vector3(pos.x, 0.03, pos.z)
	var edge := MeshInstance3D.new()
	edge.mesh = _annulus(r * 0.94, r, 0.0, TAU, 40)
	var me := _mat(Color(c.r, c.g, c.b, 0.8))
	edge.material_override = me
	mi.add_child(edge)
	var tw := mi.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.45, life)
	tw.tween_callback(mi.queue_free)


## Numero de dano flotante.
static func number(parent: Node, pos: Vector3, text: String, c: Color) -> void:
	if Engine.has_meta("no_num"):
		return
	if parent == null or not parent.is_inside_tree():
		return
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.font = UIStyle.head_font()
	l.font_size = 40
	l.pixel_size = 0.0011
	l.fixed_size = true
	l.outline_size = 12
	l.modulate = c
	l.outline_modulate = Color(0, 0, 0, 0.8)
	parent.add_child(l)
	l.global_position = pos + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	var tw := l.create_tween().set_parallel(true)
	tw.tween_property(l, "global_position:y", pos.y + 1.0, 0.8).set_ease(Tween.EASE_OUT)
	tw.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.chain().tween_callback(l.queue_free)


## Destello de luz breve.
static func flash(parent: Node, pos: Vector3, c: Color, energy := 3.0, rng := 8.0, life := 0.2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = energy
	l.omni_range = rng
	parent.add_child(l)
	l.global_position = pos
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, life)
	tw.tween_callback(l.queue_free)


## Rayo electrico en zigzag entre dos puntos (fxBolt).
static func bolt(parent: Node, a: Vector3, b: Vector3, c: Color, width := 0.12, life := 0.25) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	# Electricidad realista para el rayo
	if VfxRayo.is_volt(c):
		var v := VfxRayo.get_for(parent)
		if v:
			v.bolt(a, b, width)
			return
	var im := ImmediateMesh.new()
	var m := _mat(c)
	var mi := MeshInstance3D.new()
	mi.mesh = im
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	var n := maxi(4, int(a.distance_to(b) / 0.8))
	var pts: Array[Vector3] = []
	var side := (b - a).cross(Vector3.UP).normalized()
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	for i in n + 1:
		var t := float(i) / n
		var p := a.lerp(b, t)
		if i > 0 and i < n:
			p += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.35
		pts.append(p)
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var up := Vector3.UP * width
		var sd := side * width
		for q in [[p0 - up, p0 + up, p1 + up], [p0 - up, p1 + up, p1 - up], [p0 - sd, p0 + sd, p1 + sd], [p0 - sd, p1 + sd, p1 - sd]]:
			for v in q:
				im.surface_add_vertex(v)
	im.surface_end()
	var tw := mi.create_tween()
	tw.tween_property(m, "albedo_color:a", 0.0, life)
	tw.tween_callback(mi.queue_free)
	flash(parent, b, c, 3.0, 8.0, life)


## Columna de luz (fxPillar).
static func pillar(parent: Node, p: Vector3, c: Color, r: float, h: float, life: float) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r * 0.7
	cm.bottom_radius = r
	cm.height = h
	cm.cap_top = false
	cm.cap_bottom = false
	mi.mesh = cm
	var m := _mat(Color(c.r, c.g, c.b, 0.7))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = Vector3(p.x, h * 0.5, p.z)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(m, "albedo_color:a", 0.0, life)
	tw.tween_property(mi, "scale", Vector3(0.3, 1.0, 0.3), life)
	tw.chain().tween_callback(mi.queue_free)


## Esfera que crece y se desvanece (fxSphere).
static func sphere(parent: Node, p: Vector3, c: Color, r0: float, r1: float, life: float, alpha := 0.6) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	mi.mesh = sm
	var m := _mat(Color(c.r, c.g, c.b, alpha))
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	mi.global_position = p
	mi.scale = Vector3.ONE * maxf(0.01, r0)
	var tw := mi.create_tween().set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * maxf(0.01, r1), life).set_ease(Tween.EASE_OUT)
	tw.tween_property(m, "albedo_color:a", 0.0, life)
	tw.chain().tween_callback(mi.queue_free)


## Punta de roca que sale del suelo (spike).
static func spike(parent: Node, p: Vector3, s: float, c: Color) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.02
	cm.bottom_radius = 0.55 * s
	cm.height = 2.2 * s
	cm.radial_segments = 6
	mi.mesh = cm
	var m := StandardMaterial3D.new()
	m.albedo_color = c.darkened(0.45)
	m.roughness = 0.95
	mi.material_override = m
	parent.add_child(mi)
	mi.global_position = Vector3(p.x, -1.1 * s, p.z)
	mi.rotation = Vector3(randf_range(-0.2, 0.2), randf() * TAU, randf_range(-0.2, 0.2))
	var tw := mi.create_tween()
	tw.tween_property(mi, "global_position:y", 1.0 * s, 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_interval(1.0)
	tw.tween_property(mi, "global_position:y", -1.2 * s, 0.5)
	tw.tween_callback(mi.queue_free)
	burst(parent, Vector3(p.x, 0.3, p.z), c, 10, 5.0, 0.4, 0.18)
