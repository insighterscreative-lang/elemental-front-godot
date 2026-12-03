class_name MapBase
extends Node3D
## Utilidades comunes de los mapas (box, cyl, ring, polar, materiales, arboles).

const AP := 31.0
const ARENA_R := 29.5

var colliders: Array = []
var lights: Array[OmniLight3D] = []
var _t := 0.0
var rng := RandomNumberGenerator.new()

static var _nat: Node3D
static var _nat_parts := {}


func R(a: float, b: float) -> float:
	return rng.randf_range(a, b)


func polar(a: float, r: float, y := 0.0) -> Vector3:
	return Vector3(sin(a) * r, y, cos(a) * r)


func tex(name: String) -> Texture2D:
	for d in ["tex", "tex_hd"]:
		var p := "res://assets/%s/%s.jpg" % [d, name]
		if ResourceLoader.exists(p):
			return load(p)
	return null


func mat(c: Color, rough := 0.85, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


func tex_mat(name: String, uv := Vector3(1, 1, 1), tint := Color.WHITE, rough := 0.9) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex(name + "_c")
	var n := tex(name + "_n")
	if n:
		m.normal_enabled = true
		m.normal_texture = n
		m.normal_scale = 0.8
	m.albedo_color = tint
	m.roughness = rough
	m.uv1_scale = uv
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


func gold() -> StandardMaterial3D:
	var m := mat(Color8(0xd4, 0xa0, 0x40), 0.35, 0.85)
	m.emission_enabled = true
	m.emission = Color8(0x2a, 0x1a, 0x04)
	m.emission_energy_multiplier = 0.6
	return m


func emissive(c: Color, e: Color, k := 1.2) -> StandardMaterial3D:
	var m := mat(c)
	m.emission_enabled = true
	m.emission = e
	m.emission_energy_multiplier = k
	return m


func add_mesh(mesh: Mesh, m: Material, pos: Vector3, ry := 0.0, shadow := true, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	(parent if parent else self).add_child(mi)
	mi.position = pos
	mi.rotation.y = ry
	return mi


func box(w: float, h: float, d: float, m: Material, x: float, y: float, z: float, ry := 0.0, shadow := true, parent: Node = null) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = Vector3(w, h, d)
	return add_mesh(bm, m, Vector3(x, y, z), ry, shadow, parent)


func cyl(r1: float, r2: float, h: float, m: Material, pos: Vector3, seg := 24, parent: Node = null) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r1
	cm.bottom_radius = r2
	cm.height = h
	cm.radial_segments = seg
	return add_mesh(cm, m, pos, 0.0, true, parent)


func cone(r: float, h: float, m: Material, pos: Vector3, seg := 12) -> MeshInstance3D:
	return cyl(0.0, r, h, m, pos, seg)


func ring(r0: float, r1: float, m: Material, y := 0.012, seg := 96, a0 := 0.0, a1 := TAU) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in seg:
		var t0 := a0 + (a1 - a0) * i / seg
		var t1 := a0 + (a1 - a0) * (i + 1) / seg
		var p0 := Vector3(sin(t0) * r0, 0, cos(t0) * r0)
		var p1 := Vector3(sin(t0) * r1, 0, cos(t0) * r1)
		var p2 := Vector3(sin(t1) * r1, 0, cos(t1) * r1)
		var p3 := Vector3(sin(t1) * r0, 0, cos(t1) * r0)
		for p in [p0, p2, p1, p0, p3, p2]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(p.x, p.z) * 0.25)
			st.add_vertex(p)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	mi.position.y = y
	return mi


func disc(r: float, m: Material, y := 0.0, seg := 96) -> MeshInstance3D:
	return ring(0.0, r, m, y, seg)


func ground_body(r: float) -> void:
	var body := StaticBody3D.new()
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(r * 2.2, 1.0, r * 2.2)
	cs.shape = sh
	cs.position.y = -0.5
	body.add_child(cs)
	add_child(body)


func arena_wall(r: float) -> void:
	# Borde invisible: el jugador no sale de la arena
	for i in 24:
		var a := TAU * i / 24.0
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(2.0 * r * sin(PI / 24.0) + 0.4, 6.0, 1.0)
		cs.shape = sh
		body.add_child(cs)
		body.position = polar(a, r + 0.5, 3.0)
		body.rotation.y = a
		add_child(body)


func collider(p: Vector3, r: float, h: float, solid := true) -> void:
	colliders.append({"x": p.x, "z": p.z, "r": r, "h": h})
	if solid:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = r
		sh.height = h
		cs.shape = sh
		cs.position.y = h * 0.5
		body.add_child(cs)
		body.position = Vector3(p.x, 0, p.z)
		add_child(body)


func place(model: String, pos: Vector3, ry := 0.0, sc := 1.0) -> Node3D:
	var p := "res://assets/models/%s.glb" % model
	if not ResourceLoader.exists(p):
		return null
	var n: Node3D = (load(p) as PackedScene).instantiate()
	add_child(n)
	n.position = pos
	n.rotation.y = ry
	n.scale = Vector3.ONE * sc
	return n


func lamp(p: Vector3, c: Color, energy := 1.6, rng_m := 11.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = energy
	l.omni_range = rng_m
	add_child(l)
	l.position = p
	lights.append(l)
	return l


func environment(we: WorldEnvironment, sun: DirectionalLight3D, e: Dictionary) -> void:
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = e.get("top", (e["hs"] as Color).darkened(0.35))
	sm.sky_horizon_color = e.get("hor", e["fog"])
	sm.ground_bottom_color = e["hg"]
	sm.ground_horizon_color = e.get("hor", e["fog"])
	sm.sun_angle_max = 20.0
	sky.sky_material = sm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = float(e["hi"]) * 1.6
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = e["ex"]
	env.fog_enabled = true
	env.fog_light_color = e["fog"]
	env.fog_density = float(e["fd"]) * 0.6
	env.fog_sky_affect = 0.6
	env.glow_enabled = true
	env.glow_intensity = 0.6
	env.glow_bloom = 0.08
	env.ssao_enabled = true
	env.ssao_intensity = 1.2
	we.environment = env
	sun.light_color = e["sc"]
	sun.light_energy = e["si"]
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 80.0
	sun.look_at_from_position(e["sp"], Vector3.ZERO, Vector3.UP)


# ------------------------------------------------------------------
# Arboles y plantas reales (naturaleza.glb, natPlant de la web)
# ------------------------------------------------------------------

static func nat_parts(kind: String) -> Array:
	if _nat_parts.has(kind):
		return _nat_parts[kind]
	if _nat == null:
		var ps: PackedScene = load("res://assets/models/naturaleza.glb")
		_nat = ps.instantiate() if ps else Node3D.new()
	var out := []
	var lo := INF
	var hi := -INF
	var bx := AABB()
	var first := true
	for n in _all(_nat):
		if n is MeshInstance3D and ("|" + kind + "|") in str(n.name) or (n is MeshInstance3D and str(n.name).ends_with("|" + kind)):
			var mi := n as MeshInstance3D
			var tr := _nat_xf(mi)
			var bb := tr * mi.get_aabb()
			lo = minf(lo, bb.position.y)
			hi = maxf(hi, bb.end.y)
			bx = bb if first else bx.merge(bb)
			first = false
			out.append([mi.mesh, tr])
	var c := bx.get_center()
	var res := {"parts": out, "h": maxf(0.01, hi - lo) if out.size() > 0 else 1.0, "c": Vector3(c.x, lo if out.size() > 0 else 0.0, c.z)}
	_nat_parts[kind] = [res]
	return [res]


static func _nat_xf(n: Node3D) -> Transform3D:
	var t := n.transform
	var p := n.get_parent()
	while p and p != _nat:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _nat_xf_of(n: Node3D, root: Node) -> Transform3D:
	var t := n.transform
	var p := n.get_parent()
	while p and p != root:
		if p is Node3D:
			t = (p as Node3D).transform * t
		p = p.get_parent()
	return t


static func _all(n: Node) -> Array:
	var out := [n]
	for c in n.get_children():
		out.append_array(_all(c))
	return out


## Planta varios arboles iguales con MultiMesh (rapido aunque sean muchos).
func plant(kind: String, spots: Array) -> void:
	var info: Dictionary = nat_parts(kind)[0]
	var parts: Array = info["parts"]
	if parts.is_empty():
		return
	for part in parts:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part[0]
		mm.instance_count = spots.size()
		for i in spots.size():
			var s: Dictionary = spots[i]
			var k: float = float(s["h"]) / float(info["h"])
			var b := Basis(Vector3.UP, float(s.get("ry", R(0, TAU)))).scaled(Vector3.ONE * k)
			var tr := Transform3D(b, Vector3(s["x"], float(s.get("y", 0.0)), s["z"]))
			var center := Transform3D(Basis.IDENTITY, -(info["c"] as Vector3))
			mm.set_instance_transform(i, tr * center * (part[1] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		add_child(mmi)


func tick(dt: float) -> void:
	_t += dt
	fires_tick()
	for i in lights.size():
		if lights[i].has_meta("flicker"):
			lights[i].light_energy = float(lights[i].get_meta("flicker")) + sin(_t * 9.0 + i * 1.7) * 0.2 + sin(_t * 23.0 + i) * 0.1


# ------------------------------------------------------------------
# Escenario exportado tal cual desde la web (assets/maps/<k>.glb)
# ------------------------------------------------------------------

const WEB_SKY := {
	"santuario": "float h=d.y;vec3 top=vec3(.04,.06,.13);vec3 mid=vec3(.20,.22,.32);vec3 hor=vec3(.72,.42,.26);vec3 c=mix(hor,mid,smoothstep(0.,.2,h));c=mix(c,top,smoothstep(.2,.75,h));if(h<0.)c=mix(hor,vec3(.16,.15,.18),smoothstep(0.,-.15,h));return c;",
	"elfo": "float h=d.y;vec3 top=vec3(.08,.16,.26);vec3 hor=vec3(.46,.52,.44);vec3 c=mix(hor,top,smoothstep(0.,.55,h));if(h<0.)c=mix(hor,vec3(.12,.18,.12),smoothstep(0.,-.2,h));return c;",
	"liza": "float h=max(d.y,0.);vec3 c=mix(vec3(.80,.84,.86),vec3(.30,.50,.82),smoothstep(0.,.55,h));vec3 sd=normalize(vec3(.45,.6,.3));float dd=max(dot(d,sd),0.);c+=vec3(1.,.9,.7)*(pow(dd,260.)*2.+pow(dd,10.)*.22);if(d.y<0.)c=mix(c,vec3(.55,.6,.6),smoothstep(0.,-.15,d.y));return c;",
	"bastion": "float y=d.y;vec3 c=mix(vec3(.93,.66,.46),vec3(.42,.55,.74),smoothstep(0.,.55,y));c=mix(c,vec3(.98,.8,.55),pow(max(0.,dot(d,normalize(vec3(-.6,.35,.42)))),18.)*.8);vec2 q=d.xz/(y+.25)*2.;float cl=nz(q)*.6+nz(q*2.3)*.4;c=mix(c,vec3(.95,.82,.74),smoothstep(.45,.8,cl)*smoothstep(.03,.3,y)*.7);if(y<0.)c=vec3(.25,.27,.24);return c;",
	"camelot": "float y=d.y;vec3 c=mix(vec3(.66,.56,.48),vec3(.24,.28,.36),smoothstep(0.,.6,y));vec2 q=d.xz/(y+.25)*2.;float cl=nz(q)*.6+nz(q*2.3)*.4;c=mix(c,vec3(.42,.43,.47),smoothstep(.3,.7,cl)*smoothstep(.02,.25,y)*.9);if(y<0.)c=vec3(.2,.21,.2);return c;",
}
var web_scene: Node3D = null
var web_fires: Array = []  # [Sprite3D, base escala, fase]
static var _fire_tex: Texture2D


static func fire_tex() -> Texture2D:
	if _fire_tex:
		return _fire_tex
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.6, 1.0])
	g.colors = PackedColorArray([Color(1, 0.98, 0.86, 1), Color(1, 0.75, 0.31, 0.95), Color(1, 0.35, 0.08, 0.45), Color(1, 0.16, 0, 0)])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.62)
	gt.fill_to = Vector2(0.5, 0.12)
	gt.width = 128
	gt.height = 128
	_fire_tex = gt
	return gt


func web_build(k: String, we: WorldEnvironment, sun: DirectionalLight3D) -> bool:
	var gp := "res://assets/maps/%s.glb" % k
	if not ResourceLoader.exists(gp):
		return false
	var info: Dictionary = {}
	var f := FileAccess.open("res://assets/maps/%s.json" % k, FileAccess.READ)
	if f:
		var j = JSON.parse_string(f.get_as_text())
		if j is Dictionary:
			info = j
	var sc: Node3D = (load(gp) as PackedScene).instantiate()
	add_child(sc)
	web_scene = sc
	for mi in sc.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.get_aabb().size.length() > 1200.0:
			m.queue_free()
			continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# Rayos de luz y brillos (MeshBasicMaterial aditivo en la web)
		if m.mesh:
			for si in m.mesh.get_surface_count():
				var bm := m.mesh.surface_get_material(si) as StandardMaterial3D
				if bm and bm.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and bm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED and bm.albedo_color.a < 0.6:
					bm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
					bm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
					m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Colores por vertice (terreno, rocas): la web los usa siempre que existen
		if m.mesh:
			for si in m.mesh.get_surface_count():
				if m.mesh.surface_get_format(si) & Mesh.ARRAY_FORMAT_COLOR:
					var mt := m.mesh.surface_get_material(si) as StandardMaterial3D
					if mt and not mt.vertex_color_use_as_albedo:
						mt.vertex_color_use_as_albedo = true
	var env: Dictionary = info.get("env", {})
	web_environment(k, we, sun, env)
	var R: float = float(info.get("R", 29.5))
	ground_body(maxf(R, 40.0) * 2.0)
	for c in info.get("col", []):
		collider(Vector3(float(c["x"]), 0, float(c["z"])), float(c["r"]), float(c["h"]))
	for l in info.get("lights", []):
		if str(l["t"]) != "PointLight":
			continue
		var p: Array = l["p"]
		var o := lamp(Vector3(p[0], p[1], p[2]), Color.hex((int(l["c"]) << 8) | 0xff).linear_to_srgb(), float(l["i"]), maxf(float(l["d"]), 1.0) if float(l["d"]) > 0.0 else 40.0)
		o.omni_attenuation = 0.4
		o.set_meta("flicker", float(l["i"]))
	var i := 0
	for s in info.get("sprites", []):
		var p: Array = s["p"]
		var sp := Sprite3D.new()
		sp.texture = fire_tex()
		sp.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		sp.shaded = false
		sp.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
		sp.modulate = Color.hex((int(s["c"]) << 8) | 0xff)
		var sz: Array = s["s"]
		sp.pixel_size = 1.0 / 128.0
		sp.scale = Vector3(float(sz[0]), float(sz[1]), 1)
		sp.position = Vector3(p[0], p[1], p[2])
		if s.get("add", false):
			var mt := StandardMaterial3D.new()
			mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
			mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mt.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
			mt.albedo_texture = fire_tex()
			mt.albedo_color = sp.modulate
			mt.no_depth_test = false
			mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
			sp.material_override = mt
		add_child(sp)
		web_fires.append([sp, sp.scale, float(i) * 1.37])
		i += 1
	return true


func web_environment(k: String, we: WorldEnvironment, sun: DirectionalLight3D, e: Dictionary) -> void:
	var hs := Color.hex((int(e.get("hs", 0x8a94b8)) << 8) | 0xff)
	var hg := Color.hex((int(e.get("hg", 0x2a1e16)) << 8) | 0xff)
	var hi: float = float(e.get("hi", 0.42)) * 1.7
	var sh := Shader.new()
	sh.code = """shader_type sky;
uniform vec3 hs; uniform vec3 hg; uniform float hi; uniform float ex = 1.0; uniform bool srgb_in = false;
// La web dibuja el cielo sin tonemap: se deshace el ACES de Godot para que se vea igual
vec3 untone(vec3 raw){
	vec3 y = pow(clamp(raw, 0.0, 0.98), vec3(2.2));
	vec3 a = 1.0 - y * 0.983729; vec3 b = 0.0245786 - y * 0.432951; vec3 c = -(0.000090537 + y * 0.238081);
	vec3 x = (-b + sqrt(b * b - 4.0 * a * c)) / (2.0 * a);
	vec3 l = x / (1.8 * ex);
	// En Compatibilidad el color del cielo entra como sRGB
	return srgb_in ? mix(12.92 * l, 1.055 * pow(l, vec3(1.0 / 2.4)) - 0.055, step(vec3(0.0031308), l)) : l;
}
float hh(vec2 p){return fract(sin(dot(p,vec2(12.9,78.2)))*43758.5);}
float nz(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hh(i),hh(i+vec2(1,0)),f.x),mix(hh(i+vec2(0,1)),hh(i+vec2(1,1)),f.x),f.y);}
vec3 bg(vec3 d){%s}
void sky(){
	if (AT_CUBEMAP_PASS) {
		COLOR = mix(hg, hs, EYEDIR.y * 0.5 + 0.5) * hi;
	} else {
		COLOR = untone(bg(EYEDIR));
	}
}
""" % WEB_SKY.get(k, WEB_SKY["santuario"] if k == "santuario" else "return vec3(0.0);")
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("hs", Vector3(hs.r, hs.g, hs.b))
	sm.set_shader_parameter("hg", Vector3(hg.r, hg.g, hg.b))
	sm.set_shader_parameter("hi", hi)
	var sky := Sky.new()
	sky.sky_material = sm
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	# HemisphereLight de la web: ambiente con el promedio y una luz desde arriba con la mitad de la diferencia
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(((hs + hg) * 0.5 * hi).r, ((hs + hg) * 0.5 * hi).g, ((hs + hg) * 0.5 * hi).b).linear_to_srgb()
	env.ambient_light_energy = 1.0
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var up := DirectionalLight3D.new()
	var dc := (hs - hg) * 0.5 * hi
	up.light_color = Color(maxf(dc.r, 0.0), maxf(dc.g, 0.0), maxf(dc.b, 0.0)).linear_to_srgb()
	up.light_energy = 1.0
	up.light_specular = 0.0
	up.shadow_enabled = false
	add_child(up)
	up.rotation_degrees = Vector3(-90, 0, 0)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	# Mismo ACES que la web: exposicion * 1.15 / 0.6 (Godot ya multiplica por 1.8)
	var exg: float = float(e.get("ex", 0.9)) * 1.15 / (0.6 * 1.8)
	env.tonemap_exposure = exg
	env.tonemap_white = 16.0
	sm.set_shader_parameter("ex", exg)
	sm.set_shader_parameter("srgb_in", RenderingServer.get_current_rendering_method() == "gl_compatibility")
	var fc := untone_color(Color.hex((int(e.get("fog", 0x3c3a44)) << 8) | 0xff), exg)
	var fd: float = float(e.get("fd", 0.0068))
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_light_color = fc
	env.fog_light_energy = 1.0
	env.fog_density = 1.0
	env.fog_depth_begin = 0.0
	env.fog_depth_end = 2.2 / fd
	env.fog_depth_curve = 1.8
	env.fog_sky_affect = 0.0
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.03
	env.glow_hdr_threshold = 1.2
	we.environment = env
	var sp: Array = e.get("sp", [-40, 15, -20])
	sun.light_color = Color.hex((int(e.get("sc", 0xff9e60)) << 8) | 0xff).linear_to_srgb()
	sun.light_energy = float(e.get("si", 1.4)) * 1.2
	sun.shadow_enabled = true
	sun.shadow_bias = 0.03
	sun.directional_shadow_max_distance = 90.0
	sun.look_at_from_position(Vector3(sp[0], sp[1], sp[2]), Vector3.ZERO, Vector3.UP)
	var warm := DirectionalLight3D.new()
	warm.light_color = Color.hex((int(e.get("wc", 0x6a7fc8)) << 8) | 0xff).linear_to_srgb()
	warm.light_energy = float(e.get("wi", 0.34)) * 1.3
	add_child(warm)
	warm.look_at_from_position(Vector3(25, 14, 20), Vector3.ZERO, Vector3.UP)


## Color que, despues del ACES de Godot, se ve igual al color plano de la web.
static func untone_color(raw: Color, exg: float) -> Color:
	var out := []
	for ch in [raw.r, raw.g, raw.b]:
		var y: float = pow(clampf(ch, 0.0, 0.98), 2.2)
		var a := 1.0 - y * 0.983729
		var b := 0.0245786 - y * 0.432951
		var c := -(0.000090537 + y * 0.238081)
		var x := (-b + sqrt(b * b - 4.0 * a * c)) / (2.0 * a)
		out.append(x / (1.8 * exg))
	return Color(out[0], out[1], out[2]).linear_to_srgb()


## Terreno con el shader de la web (kind 0 liza, 1 colinas del bastion)
func terrain_shader(mi: MeshInstance3D, kind: int) -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/terrain_web.gdshader")
	m.set_shader_parameter("kind", kind)
	for k in [["tG1", "h_pasto_c"], ["tG2", "h_pasto2_c"], ["tG3", "h_pasto3_c"], ["tG4", "h_mixto_c"], ["tS", "h_seco_c"], ["tD", "h_tierra_c"], ["tR", "m_roca_c"], ["tR2", "m_roca2_c"], ["tSn", "m_nieve_c"], ["tN1", "h_pasto_n"], ["tND", "h_tierra_n"], ["tNR", "m_roca_n"], ["rG1", "h_pasto_c"], ["rG2", "h_pasto2_c"], ["rS", "h_seco_c"]]:
		m.set_shader_parameter(k[0], tex(k[1]))
	mi.material_override = m


## Malla de terreno grande sin textura (la que la web pinta con shader)
func find_terrain(min_size: float) -> Array:
	var out := []
	for c in find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		if mi.mesh == null or mi.material_override:
			continue
		var bb := mi.get_aabb()
		if bb.size.x < min_size or bb.size.z < min_size or bb.size.length() > 1500.0:
			continue
		var mt := mi.mesh.surface_get_material(0) as StandardMaterial3D
		if mt and mt.albedo_texture == null:
			out.append(mi)
	return out


func fires_tick() -> void:
	for x in web_fires:
		var sp: Sprite3D = x[0]
		var b: Vector3 = x[1]
		var ph: float = x[2]
		var k := 1.0 + 0.18 * sin(_t * 9.0 + ph) + 0.1 * sin(_t * 23.0 + ph)
		sp.scale = Vector3(b.x * k, b.y * k, 1)
