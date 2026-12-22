class_name CharacterModel
extends Node3D
## Modelo 3D de un personaje (soldado de cada elemento o raza) con sus
## animaciones de Mixamo pasadas a su esqueleto.

const SRC_BASE := "res://assets/models/xbot.glb"
const SRC_FH := "res://assets/models/xb_fh.glb"
## Clips que se preparan al cargar: [archivo, clip origen, nombre final, bucle]
## Animaciones propias hechas en Blender (Rayo): nombre del juego -> nombre en el archivo
const OWN := {"idle": "p_idle", "walk": "p_walk", "run": "p_run", "slash": "p_atk1", "slash5": "p_atk2", "slash3": "p_atk3", "block": "p_block", "dash": "p_dash", "hit": "p_hit", "death": "p_death"}
const OWN_LOOP := ["idle", "walk", "run"]
## Clips de ataque: la cadera queda como en la animacion base (igual que la web)
const ATK_CLIPS := ["slash", "slash3", "slash5", "block", "jump", "thrust", "spin", "slam", "jatk"]
## Momento del impacto dentro de cada clip (XB_FH.map y RG_HIT de la web)
const HIT_T := {"slash": 0.57, "slash5": 0.4, "slash3": 1.17, "thrust": 0.43, "spin": 0.5, "slam": 1.4, "jatk": 1.2}
## Impacto en los clips del caballero de rayo (RG_FH.hit de la web)
const HIT_T_RAYO := {"slash": 0.57, "slash5": 0.63, "slash3": 1.17}
## Ataques propios del caballero de aire (rig nuevo): clip del glb -> nombre en el juego
const AIRE_MOVE := ["walk", "run", "runB", "strL", "strR", "jump", "block"]
const AIRE_CLIPS := {"reposo_Aire": "idle", "Aire_A1_V1_CorteHorizontal": "a1v1", "Aire_A1_V2_DiagonalAscendente": "a1v2", "Aire_A1_V3_Estocada": "a1v3",
	"Aire_A1_V4_AscendenteAvance": "a1v4", "Aire_A1_V5_Descendente": "a1v5", "Aire_A2_V1_DobleHorizontal_pulido": "a2v1",
	"Aire_A2_V2_DobleCorteX_pulido": "a2v2", "Aire_A2_V3_ComboHorizontal_pulido": "a2v3", "Aire_A2_V4_DobleAvance_pulido": "a2v4",
	"Aire_A2_V5_Helicoidal_pasos3": "a2v5", "Aire_A3_V1_EstocadaAerea": "a3v1", "Aire_A3_V2": "a3v2",
	"Aire_A3_V3_GiroAscendente": "a3v3", "Aire_A3_V4_EmbestidaLateral": "a3v4", "Aire_A3_V5_DescensoPicado_pulido": "a3v5",
	"Aire_A4_V1_DanzaCeleste_Lamina": "a4v1", "Aire_A4_V2_GiroCelestial_Lamina": "a4v2", "Aire_A4_V3_VorticeAereo": "a4v3",
	"Aire_A4_V4_EspiralCortante": "a4v4"}
## Donde va la espada del aire respecto a su mano derecha (sacado del Agarre de Blender)
const AIRE_GRIP := Transform3D(Basis(Vector3(-0.073996, 0.976136, -0.204167), Vector3(0.186290, 0.214654, 0.958759), Vector3(0.979705, 0.032911, -0.197729)), Vector3(0.069102, 0.114071, 0.020995))
## Impacto principal de cada ataque del aire (el clip corre al tiempo del golpe)
const HIT_T_AIRE := {"a1v1": 0.46, "a1v2": 0.25, "a1v3": 0.333, "a1v4": 0.333, "a1v5": 0.267,
	"a2v1": 0.267, "a2v2": 0.23, "a2v3": 0.3, "a2v4": 0.333, "a2v5": 0.667,
	"a3v1": 0.375, "a3v2": 1.567, "a3v3": 0.792, "a3v4": 0.5, "a3v5": 0.7, "a4v1": 0.9, "a4v2": 1.0, "a4v3": 0.767, "a4v4": 0.467}
## Guardias del caballero de rayo, una por tipo de golpe: 0 izquierda,
## 1 derecha, 2 baja, 3 alta. [tiempo de la guardia, tiempo del retroceso, duracion]
const RG_BLKV := [[0.0, 0.167, 0.4], [0.4, 0.567, 0.4], [0.8, 0.967, 0.4], [1.2, 1.367, 0.4]]
const CLIPS := [
	[SRC_BASE, "idle", "idle", true],
	[SRC_BASE, "walk", "walk", true],
	[SRC_BASE, "run", "run", true],
	[SRC_FH, "runB", "runB", true],
	[SRC_FH, "strL", "strL", true],
	[SRC_FH, "strR", "strR", true],
	[SRC_FH, "jump", "jump", false],
	[SRC_FH, "slash", "slash", false],
	[SRC_FH, "slash3", "slash3", false],
	[SRC_FH, "slash5", "slash5", false],
	[SRC_FH, "block", "block", false],
	[SRC_FH, "thrust", "thrust", false],
	[SRC_FH, "spin", "spin", false],
	[SRC_FH, "slam", "slam", false],
	[SRC_FH, "jatk", "jatk", false],
]

static var _anim_cache := {}

## Curvatura de dedos para agarrar el arma (GRIP_D de la web, x,y,z,w).
const GRIP := {
	"RightHandIndex1": [0.2699, -0.1403, 0.0564, 0.9509], "RightHandIndex2": [0.8329, 0.0074, 0.0037, 0.5533], "RightHandIndex3": [0.2867, -0.0078, 0.0161, 0.9579],
	"RightHandMiddle1": [0.7746, -0.0007, 0.1005, 0.6244], "RightHandMiddle2": [0.5076, -0.0023, 0.0063, 0.8615], "RightHandMiddle3": [0.2707, -0.0201, 0.005, 0.9624],
	"RightHandRing1": [0.7988, 0.0405, 0.0923, 0.5931], "RightHandRing2": [0.3523, -0.0049, 0.0063, 0.9359], "RightHandRing3": [0.4314, -0.0124, 0.0012, 0.9021],
	"RightHandPinky1": [0.7988, 0.0405, 0.0923, 0.5931], "RightHandPinky2": [0.3523, -0.0049, 0.0063, 0.9359], "RightHandPinky3": [0.4314, -0.0124, 0.0012, 0.9021],
	"RightHandThumb1": [-0.0559, -0.1125, 0.0282, 0.9917], "RightHandThumb2": [0.0857, 0.1627, 0.3496, 0.9187], "RightHandThumb3": [0.0241, -0.0091, 0.4492, 0.8931],
	"LeftHandIndex1": [0.6144, -0.0939, -0.0377, 0.7825], "LeftHandIndex2": [0.398, -0.0188, -0.0153, 0.9171], "LeftHandIndex3": [0.6332, -0.031, 0.0351, 0.7726],
	"LeftHandMiddle1": [0.6664, -0.0982, -0.0976, 0.7327], "LeftHandMiddle2": [0.5939, 0.0, 0.01, 0.8045], "LeftHandMiddle3": [0.1731, -0.0098, 0.0068, 0.9848],
	"LeftHandRing1": [0.6998, -0.1877, -0.0734, 0.6853], "LeftHandRing2": [0.4305, -0.0061, 0.0025, 0.9025], "LeftHandRing3": [0.3395, 0.0225, -0.0834, 0.9366],
	"LeftHandPinky1": [0.6998, -0.1877, -0.0734, 0.6853], "LeftHandPinky2": [0.4305, -0.0061, 0.0025, 0.9025], "LeftHandPinky3": [0.3395, 0.0225, -0.0834, 0.9366],
	"LeftHandThumb1": [0.0303, -0.0805, 0.0337, 0.9957], "LeftHandThumb2": [0.0927, 0.0721, -0.3256, 0.9382], "LeftHandThumb3": [0.3348, 0.379, -0.4312, 0.7472],
}
## Arma de cada tipo: [archivo, nodo dentro del archivo ("" = todo), escala, mano izquierda tambien]
const WEAPONS := {
	"lanza": ["armas", "lanza_luz", 1.0, false],
	"martillo": ["armas", "martillo_hum", 1.0, false],
	"dagas": ["armas", "daga_luz", 1.0, true],
	"hacha": ["armas", "hacha_hum", 1.0, false],
	"hacha_ena": ["armas", "hacha_ena", 1.0, false],
	"martillo_ena": ["armas", "martillo_ena", 1.0, false],
	"lanza_orco": ["armas", "lanza_orco", 1.0, false],
	"hacha_luc": ["armas", "hacha_luc", 1.0, false],
	"martillo_luc": ["armas", "martillo_luc", 1.0, false],
	"dagas_luc": ["armas", "daga_luc", 1.0, true],
	"baculo": ["armas2", "baculo_runas", 1.0, false],
}

var weapon_r: Node3D
var weapon_l: Node3D
var _grip_bones := {}  # indice -> Quaternion de agarre
var _grip_on := true

var kind := ""
var model: Node3D
var skel: Skeleton3D
var player: AnimationPlayer
var cur := ""
var height := 1.8


## Como la web (modelFor y rgActive): el guerrero del rayo con su modelo
## propio solo cuando lleva espada; con otra arma usa el modelo comun del rayo
static func kind_for(el: String, wp: String) -> String:
	if wp == "espada" and el == "rayo":
		return "rayog"
	# El caballero de aire con espada usa su rig nuevo con sus propias animaciones
	if wp == "espada" and el == "aire" and ResourceLoader.exists("res://assets/models/aire_rig.glb"):
		return "aireg"
	if wp == "espada" and el in RG_ELS:
		return el + "g"
	return el


## Caballeros que con espada usan las animaciones del de rayo (modelo propio + "g").
## Vacio: las animaciones del rayo son solo del rayo.
const RG_ELS := []


## Usa el juego de animaciones del caballero de rayo (propias + rg_fh + rg_blk)
func rayo_set() -> bool:
	return kind == "rayog" or use_rg or (kind.ends_with("g") and kind.trim_suffix("g") in RG_ELS)


## Para modelos de prueba: usar el juego de animaciones del caballero de rayo
var use_rg := false


func setup(model_name: String) -> void:
	kind = model_name
	process_priority = 10
	var mf := model_name
	if mf.ends_with("g") and mf.trim_suffix("g") in RG_ELS:
		mf = mf.trim_suffix("g")
	var path := "res://assets/models/%s.glb" % mf
	# Caballero de aire con espada: rig nuevo con sus ataques propios
	if model_name == "aireg" and ResourceLoader.exists("res://assets/models/aire_rig.glb"):
		path = "res://assets/models/aire_rig.glb"
	if model_name.begins_with("res://"):
		path = model_name
	var ps: PackedScene = load(path)
	if ps == null:
		push_warning("Modelo no encontrado: " + path)
		_fallback()
		return
	model = ps.instantiate()
	add_child(model)
	_strip(model)
	# Igual que knightMat de la web: todo modelo de caballero o raza (menos xbot)
	if model_name.ends_with(".fbx"):
		_pbr(model, model_name.get_base_dir())
	elif model_name != "xbot":
		_armorize(model)
	skel = AnimRetarget.find_skeleton(model)
	_measure()
	if skel:
		_build_anims()
		_add_foot_fix()


const _ARMOR_SH := preload("res://shaders/armor_env.gdshader")
static var _armor_env: ImageTexture


## Cielo que se refleja en la armadura (armorEnv de la web: degradado y luces).
static func armor_env() -> ImageTexture:
	if _armor_env:
		return _armor_env
	var w := 512
	var h := 256
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var st := [[0.0, Color("9db0d0")], [0.45, Color("e8d0a8")], [0.52, Color("8a7a66")], [1.0, Color("1c1814")]]
	for y in h:
		var t := (float(y) + 0.5) / float(h)
		var c: Color = st[0][1]
		for i in st.size() - 1:
			var a: float = st[i][0]
			var b: float = st[i + 1][0]
			if t >= a and t <= b:
				c = (st[i][1] as Color).lerp(st[i + 1][1], (t - a) / (b - a))
		for x in w:
			img.set_pixel(x, y, c)
	for r in [[60, 40, 90, 26], [300, 70, 40, 50], [420, 30, 60, 20]]:
		img.fill_rect(Rect2i(r[0], r[1], r[2], r[3]), Color(1, 0.98, 0.94, 0.95))
	img.generate_mipmaps()
	_armor_env = ImageTexture.create_from_image(img)
	return _armor_env


## Material de armadura de la web (armorize): metal 0.5, rugosidad 0.48.
func _armorize(n: Node) -> void:
	for c in n.get_children():
		_armorize(c)
	if n is MeshInstance3D and (n as MeshInstance3D).mesh:
		var mi := n as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			var m := mi.mesh.surface_get_material(s) as StandardMaterial3D
			if m == null:
				continue
			m = m.duplicate()
			m.metallic = 0.5
			m.roughness = 0.48
			m.metallic_texture = null
			m.roughness_texture = null
			var nx := ShaderMaterial.new()
			nx.shader = _ARMOR_SH
			nx.set_shader_parameter("albedo_tex", m.albedo_texture)
			nx.set_shader_parameter("albedo", m.albedo_color)
			nx.set_shader_parameter("env_tex", armor_env())
			m.next_pass = nx
			mi.set_surface_override_material(s, m)


## Modelo de prueba con sus propias texturas (color, normal, metal, rugosidad)
func _pbr(n: Node, dir: String) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load(dir + "/color.png")
	m.normal_enabled = true
	m.normal_texture = load(dir + "/normal.png")
	m.metallic = 1.0
	m.metallic_texture = load(dir + "/metal.png")
	m.roughness = 1.0
	m.roughness_texture = load(dir + "/rugosidad.png")
	for c in n.find_children("*", "MeshInstance3D", true, false):
		var mi := c as MeshInstance3D
		for s in mi.mesh.get_surface_count():
			mi.set_surface_override_material(s, m)


static var _strip_cache := {}


## Quita mallas sobrantes (igual que la web quitaba "soldado_blue").
func _strip(n: Node) -> void:
	for c in n.get_children():
		_strip(c)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		# En la web cada material es una malla aparte y solo se quita la de soldado_blue
		var n_s := mi.mesh.get_surface_count() if mi.mesh else 0
		for si in range(n_s - 1, -1, -1):
			var m: Material = mi.mesh.surface_get_material(si)
			if m and "soldado_blue" in m.resource_name:
				if n_s == 1:
					mi.queue_free()
					return
				if mi.mesh is ArrayMesh:
					var am: ArrayMesh = _strip_cache.get(mi.mesh)
					if am == null:
						am = (mi.mesh as ArrayMesh).duplicate()
						am.surface_remove(si)
						_strip_cache[mi.mesh] = am
					mi.mesh = am
				return


func _measure() -> void:
	var aabb := AABB()
	var first := true
	for mi in _meshes(model):
		var b := mi.get_aabb()
		b = mi.global_transform * b if mi.is_inside_tree() else b
		if first:
			aabb = b
			first = false
		else:
			aabb = aabb.merge(b)
	if not first and aabb.size.y > 0.01:
		height = aabb.size.y
		# Algunos modelos vienen en otra escala: se llevan a 1.8 m
		if height < 0.5 or height > 4.0:
			model.scale *= 1.8 / height
			height = 1.8


func _meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out


func _build_anims() -> void:
	# Se reemplaza el AnimationPlayer importado (vacio) por uno propio.
	player = AnimationPlayer.new()
	player.name = "Anim"
	add_child(player)
	player.root_node = player.get_path_to(model)
	var lib: AnimationLibrary
	if _anim_cache.has(kind):
		lib = _anim_cache[kind]
	else:
		lib = AnimationLibrary.new()
		var sp := str(model.get_path_to(skel))
		var own := AnimRetarget.find_player(model)
		for c in CLIPS:
			var nm: String = c[2]
			# Aire: por ahora solo toma el movimiento generico; reposo y ataques son suyos
			if kind == "aireg" and not (nm in AIRE_MOVE):
				continue
			if own and OWN.has(nm) and own.has_animation(OWN[nm]):
				continue
			var a: Animation
			if c[0] == SRC_FH:
				# Locomocion con piernas; ataques solo con la parte de arriba
				a = AnimRetarget.retarget_local(c[0], c[1], skel, sp, SRC_BASE, c[3], not (nm in ATK_CLIPS))
			else:
				a = AnimRetarget.retarget(c[0], c[1], skel, sp, c[3], nm in ATK_CLIPS)
			if a:
				lib.add_animation(nm, a)
		if kind != "aireg":
			_hips_from_idle(lib, sp)
		if own:
			for nm in OWN:
				if own.has_animation(OWN[nm]):
					var a: Animation = own.get_animation(OWN[nm]).duplicate()
					# Rutas relativas al modelo (el reproductor propio cuelga del modelo)
					var base := str(model.get_path_to(own.get_node(own.root_node)))
					for t in a.get_track_count():
						var tp := str(a.track_get_path(t))
						if base != "." and base != "":
							a.track_set_path(t, NodePath(base + "/" + tp))
					a.loop_mode = Animation.LOOP_LINEAR if nm in OWN_LOOP else Animation.LOOP_NONE
					if lib.has_animation(nm):
						lib.remove_animation(nm)
					lib.add_animation(nm, a)
			own.stop()
		if kind == "rayog":
			_rg_clips(lib)
		elif rayo_set():
			_rg_retarget(lib, sp)
		if own and kind == "aireg":
			_aire_clips(lib, own)
		_mx_clips(lib)
		if kind.begins_with("race_") or kind == "general":
			_limitar(lib)
		_anim_cache[kind] = lib
	player.add_animation_library("", lib)
	play("idle")


## Ataques propios del caballero de aire (vienen dentro de aire_rig.glb)
func _aire_clips(lib: AnimationLibrary, own: AnimationPlayer) -> void:
	var base := str(model.get_path_to(own.get_node(own.root_node)))
	for an in own.get_animation_list():
		var key: String = AIRE_CLIPS.get(str(an).get_file(), "")
		if key == "":
			continue
		var a: Animation = own.get_animation(an).duplicate()
		for t in a.get_track_count():
			var tp := str(a.track_get_path(t))
			if base != "." and base != "":
				a.track_set_path(t, NodePath(base + "/" + tp))
		a.loop_mode = Animation.LOOP_LINEAR if key == "idle" else Animation.LOOP_NONE
		if key != "idle":
			_take_root_motion(a)
		if lib.has_animation(key):
			lib.remove_animation(key)
		lib.add_animation(key, a)
	# Lo que el aire aun no tiene hecho se queda en su reposo (nada del rayo)
	if lib.has_animation("idle"):
		for nm in ["walk", "run", "runB", "walkB", "strL", "strR", "block", "dash", "hit", "death", "jump"]:
			if not lib.has_animation(nm):
				var r: Animation = lib.get_animation("idle").duplicate()
				r.loop_mode = Animation.LOOP_LINEAR if nm in ["walk", "run", "runB", "walkB", "strL", "strR"] else Animation.LOOP_NONE
				lib.add_animation(nm, r)


## El avance de la cadera en el suelo sale del clip y lo hace el personaje:
## la cadera queda en su sitio (solo sube y baja) y el avance se guarda aparte.
func _take_root_motion(a: Animation) -> void:
	var th := -1
	var tr := -1
	var tq := -1
	for t in a.get_track_count():
		var p := str(a.track_get_path(t))
		var ty := a.track_get_type(t)
		if ty == Animation.TYPE_POSITION_3D and p.ends_with(":mixamorig_Hips"):
			th = t
		elif ty == Animation.TYPE_POSITION_3D and p.ends_with(":Root"):
			tr = t
		elif ty == Animation.TYPE_ROTATION_3D and p.ends_with(":Root"):
			tq = t
	if th < 0:
		return
	# Posicion de la cadera respecto al esqueleto = Root + giro de Root * cadera
	var n := int(ceil(a.length * 30.0)) + 1
	var ts := PackedFloat32Array()
	var os := PackedVector3Array()
	var rp := PackedVector3Array()
	var hp := PackedVector3Array()
	var r0 := a.position_track_interpolate(tr, 0.0) if tr >= 0 else Vector3.ZERO
	var g0 := Vector3.ZERO
	for i in n:
		var t := minf(a.length, i / 30.0)
		var r := a.position_track_interpolate(tr, t) if tr >= 0 else Vector3.ZERO
		var q := a.rotation_track_interpolate(tq, t) if tq >= 0 else Quaternion.IDENTITY
		var g := r + q * a.position_track_interpolate(th, t)
		if i == 0:
			g0 = g
		var o := Vector3(g.x - g0.x, 0.0, g.z - g0.z)
		var r2 := Vector3(r0.x, r.y, r0.z)
		ts.append(t)
		os.append(o)
		rp.append(r2)
		hp.append(q.inverse() * (g - o - r2))
	if os[n - 1].length() < 0.02 and _rm_max(os) < 0.05:
		return
	if tr >= 0:
		while a.track_get_key_count(tr) > 0:
			a.track_remove_key(tr, 0)
	while a.track_get_key_count(th) > 0:
		a.track_remove_key(th, 0)
	for i in n:
		if tr >= 0:
			a.position_track_insert_key(tr, ts[i], rp[i])
		a.position_track_insert_key(th, ts[i], hp[i])
	a.set_meta("rm_t", ts)
	a.set_meta("rm_o", os)


func _rm_max(os: PackedVector3Array) -> float:
	var m := 0.0
	for o in os:
		m = maxf(m, o.length())
	return m


var _rm_clip := ""
var _rm_last := 0.0
var _rm_acc := Vector3.ZERO


func _rm_off(a: Animation, t: float) -> Vector3:
	var ts: PackedFloat32Array = a.get_meta("rm_t")
	var os: PackedVector3Array = a.get_meta("rm_o")
	if t <= ts[0]:
		return os[0]
	for i in range(1, ts.size()):
		if t <= ts[i]:
			return os[i - 1].lerp(os[i], (t - ts[i - 1]) / maxf(0.0001, ts[i] - ts[i - 1]))
	return os[os.size() - 1]


## Avance del clip entre el cuadro anterior y este, en el mundo
func _rm_step(n: String, t: float) -> void:
	var a: Animation = player.get_animation(n)
	if not a.has_meta("rm_t") or skel == null:
		_rm_clip = ""
		return
	if n != _rm_clip:
		_rm_acc = Vector3.ZERO
	var prev := 0.0 if (n != _rm_clip or t < _rm_last) else _rm_last
	var d := _rm_off(a, t) - _rm_off(a, prev)
	_rm_clip = n
	_rm_last = t
	var w := skel.global_transform.basis * d
	_rm_acc += Vector3(w.x, 0.0, w.z)


## Avance pendiente del ataque (lo usa el personaje para moverse)
func take_rm() -> Vector3:
	var r := _rm_acc
	_rm_acc = Vector3.ZERO
	return r


func has_rm(n: String) -> bool:
	return player != null and player.has_animation(n) and player.get_animation(n).has_meta("rm_t")


## Clips Mixamo propios de cada raza de la horda (mxLoad de la web): ataques y muertes
func _mx_clips(lib: AnimationLibrary) -> void:
	if not kind.begins_with("race_"):
		return
	var path := "res://assets/models/mx_%s.glb" % kind.substr(5)
	if not ResourceLoader.exists(path):
		return
	var ps: PackedScene = load(path)
	if ps == null:
		return
	var inst: Node = ps.instantiate()
	var ap := AnimRetarget.find_player(inst)
	if ap:
		var sp := str(model.get_path_to(skel))
		var bones := {}
		for i in skel.get_bone_count():
			bones[skel.get_bone_name(i)] = true
		for nm in ap.get_animation_list():
			var src: Animation = ap.get_animation(nm)
			var a := Animation.new()
			a.length = src.length
			a.loop_mode = Animation.LOOP_NONE
			for t in src.get_track_count():
				var tp := str(src.track_get_path(t))
				# Sin piel en el glb los huesos vienen como nodos: el hueso es el ultimo tramo de la ruta
				var bone := tp.get_slice(":", 1) if ":" in tp else tp.get_file()
				if bone == "" or not bones.has(bone) or src.track_get_type(t) == Animation.TYPE_SCALE_3D:
					continue
				var bn := AnimRetarget.norm(bone)
				if bn.contains("HandIndex") or bn.contains("HandMiddle") or bn.contains("HandRing") or bn.contains("HandPinky") or bn.contains("HandThumb"):
					continue
				var ni := a.add_track(src.track_get_type(t))
				a.track_set_path(ni, NodePath(sp + ":" + bone))
				a.track_set_interpolation_type(ni, src.track_get_interpolation_type(t))
				for k in src.track_get_key_count(t):
					a.track_insert_key(ni, src.track_get_key_time(t, k), src.track_get_key_value(t, k))
			if a.get_track_count() > 0:
				lib.add_animation("mx_" + nm, a)
	inst.free()


## Giros maximos de columna, cuello, cabeza y clavicula respecto a la pose de reposo (idle).
## Lo que sobra pasa al hueso hijo, asi brazos y cabeza siguen apuntando a donde iban
## pero sin que el torso, el cuello o los hombros se doblen de forma imposible.
const LIMITES := {"Spine": 30.0, "Spine1": 30.0, "Spine2": 30.0, "Neck": 30.0, "Head": 40.0, "LeftShoulder": 25.0, "RightShoulder": 25.0}
const HIJOS := {"Spine": ["Spine1"], "Spine1": ["Spine2"], "Spine2": ["Neck", "LeftShoulder", "RightShoulder"], "Neck": ["Head"], "LeftShoulder": ["LeftArm"], "RightShoulder": ["RightArm"]}
const ORDEN := ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "RightShoulder"]


func _limitar(lib: AnimationLibrary) -> void:
	if skel == null:
		return
	var sp := str(model.get_path_to(skel))
	var hb := {}
	for k in ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "RightShoulder", "LeftArm", "RightArm"]:
		var b := _bone(k)
		if b >= 0:
			hb[k] = skel.get_bone_name(b)
	if not hb.has("Spine2"):
		return
	var idle: Animation = lib.get_animation("idle") if lib.has_animation("idle") else null
	var ref := {}
	for k in hb:
		var q := skel.get_bone_rest(skel.find_bone(hb[k])).basis.get_rotation_quaternion()
		if idle:
			var t := idle.find_track(NodePath(sp + ":" + hb[k]), Animation.TYPE_ROTATION_3D)
			if t >= 0 and idle.track_get_key_count(t) > 0:
				q = idle.track_get_key_value(t, 0)
		ref[k] = q
	for an in lib.get_animation_list():
		var a: Animation = lib.get_animation(an)
		if an == "idle" or a.has_meta("limitado"):
			continue
		a.set_meta("limitado", true)
		var n := maxi(1, int(ceil(a.length * 30.0)))
		var tr := {}
		var Q := {}
		var toca := false
		for k in hb:
			var t := a.find_track(NodePath(sp + ":" + hb[k]), Animation.TYPE_ROTATION_3D)
			tr[k] = t
			var L := []
			for i in n + 1:
				var tm := minf(a.length, i / 30.0)
				L.append(a.rotation_track_interpolate(t, tm) if t >= 0 else ref[k])
			Q[k] = L
		for i in n + 1:
			for k in ORDEN:
				if not hb.has(k):
					continue
				var q: Quaternion = Q[k][i]
				var r: Quaternion = ref[k]
				var rel := r.inverse() * q
				var ang := rad_to_deg(rel.get_angle())
				if ang > 180.0:
					ang = 360.0 - ang
				var lim: float = LIMITES[k]
				if ang <= lim + 0.01:
					continue
				toca = true
				var q2 := r * Quaternion.IDENTITY.slerp(rel, lim / ang)
				Q[k][i] = q2
				# el hijo recibe lo que sobra para quedar orientado igual en el mundo
				var resto := q2.inverse() * q
				for h in HIJOS.get(k, []):
					if hb.has(h):
						Q[h][i] = resto * Q[h][i]
		if not toca:
			continue
		for k in hb:
			var t: int = tr[k]
			if t < 0:
				t = a.add_track(Animation.TYPE_ROTATION_3D)
				a.track_set_path(t, NodePath(sp + ":" + hb[k]))
			else:
				while a.track_get_key_count(t) > 0:
					a.track_remove_key(t, 0)
			for i in n + 1:
				a.rotation_track_insert_key(t, minf(a.length, i / 30.0), (Q[k][i] as Quaternion).normalized())


## Rayo usa los clips hechos para su esqueleto (rg_fh, rg_blk, rg_jr), como RG_FH en la web.
const RG_SRC := [
	["rg_fh", {"slash": "slash", "slash5": "slash5", "slash3": "slash3", "jatk": "jatk", "jump": "jump", "runB": "runB", "walkB": "walkB", "strL": "strL", "strR": "strR", "run": "runF", "walk": "walkF"}],
	["rg_blk", {"block": "block", "guardias": "guardias"}],
]
const RG_LOOP := ["run", "walk", "runB", "walkB", "strL", "strR"]


func _rg_clips(lib: AnimationLibrary) -> void:
	for src in RG_SRC:
		var ps: PackedScene = load("res://assets/models/%s.glb" % src[0])
		if ps == null:
			continue
		var inst: Node = ps.instantiate()
		var ap := AnimRetarget.find_player(inst)
		if ap:
			var mp: Dictionary = src[1]
			for nm in mp:
				if not ap.has_animation(mp[nm]):
					continue
				var a: Animation = ap.get_animation(mp[nm]).duplicate()
				a.loop_mode = Animation.LOOP_LINEAR if nm in RG_LOOP else Animation.LOOP_NONE
				if lib.has_animation(nm):
					lib.remove_animation(nm)
				lib.add_animation(nm, a)
		inst.free()


## Pies apuntando al frente despues de cada animacion
func _add_foot_fix() -> void:
	_upper = UpperPose.new()
	_upper.name = "Torso"
	skel.add_child(_upper)
	var ff := FootFix.new()
	ff.name = "Pies"
	skel.add_child(ff)
	ff.setup(skel, self)


var _upper: UpperPose


## Huesos de la parte de arriba (todo menos cadera y piernas)
func _is_upper(bn: String) -> bool:
	var n := AnimRetarget.norm(bn)
	return not (n == "Hips" or "UpLeg" in n or n.ends_with("Leg") or "Foot" in n or "Toe" in n)


## Guardia completa: quieto se usa el clip entero; caminando, las piernas
## caminan hacia donde se mueve y el torso queda en la pose de guardia.
## mv: velocidad horizontal en el mundo
func guard_pose(att, hit_t: float, mv: Vector3, walk_ref := 2.6) -> void:
	var clip := ""
	var t := 0.0
	if rayo_set() and has_anim("guardias"):
		clip = "guardias"
		t = _guard_t(att, hit_t)
	elif has_anim("block"):
		clip = "block"
		t = 0.06
	if clip == "":
		return
	var sp := Vector2(mv.x, mv.z).length()
	if sp < 0.4 or _upper == null:
		if _upper:
			_upper.target = 0.0
		drive(clip, t)
		return
	# Direccion del paso respecto a donde mira el personaje
	var ya := rotation.y
	var fw := Vector3(sin(ya), 0, cos(ya))
	var lf := Vector3(cos(ya), 0, -sin(ya))
	var dn := Vector3(mv.x, 0, mv.z) / sp
	var f := dn.dot(fw)
	var l := dn.dot(lf)
	var leg := "walk"
	if absf(l) > absf(f):
		leg = "strL" if l > 0.0 else "strR"
	elif f < 0.0:
		leg = "walkB" if has_anim("walkB") else "runB"
	if not has_anim(leg):
		leg = "walk"
	_fh_t = 0.0
	play(leg, 0.15, clampf(sp / walk_ref, 0.6, 1.4))
	# Pose de guardia del torso sacada del clip en ese instante
	var a: Animation = player.get_animation(clip)
	var rots := {}
	for ti in a.get_track_count():
		if a.track_get_type(ti) != Animation.TYPE_ROTATION_3D:
			continue
		var bn := str(a.track_get_path(ti)).get_slice(":", 1)
		var bi := skel.find_bone(bn)
		if bi < 0 or not _is_upper(bn):
			continue
		rots[bi] = a.rotation_track_interpolate(ti, clampf(t, 0.0, a.length))
	_upper.rots = rots
	_upper.target = 1.0


## Clip de paso segun hacia donde se mueve respecto a donde mira el personaje:
## adelante, atras o de costado (el personaje no se da vuelta)
func step_clip(mv: Vector3, fwd_clip := "run") -> String:
	var sp := Vector2(mv.x, mv.z).length()
	if sp < 0.01:
		return fwd_clip
	var ya := rotation.y
	var dn := Vector3(mv.x, 0, mv.z) / sp
	var f := dn.dot(Vector3(sin(ya), 0, cos(ya)))
	var l := dn.dot(Vector3(cos(ya), 0, -sin(ya)))
	var c := fwd_clip
	if absf(l) > absf(f) * 1.2:
		c = "strL" if l > 0.0 else "strR"
	elif f < 0.0:
		c = "runB"
	return c if has_anim(c) else fwd_clip


## Sin guardia: la capa del torso se apaga
func guard_off() -> void:
	if _upper:
		_upper.target = 0.0


## Las animaciones del caballero de rayo pasadas al esqueleto de otro caballero
func _rg_retarget(lib: AnimationLibrary, sp: String) -> void:
	for nm in OWN:
		var a := AnimRetarget.retarget("res://assets/models/rayog.glb", OWN[nm], skel, sp, nm in OWN_LOOP)
		if a:
			if lib.has_animation(nm):
				lib.remove_animation(nm)
			lib.add_animation(nm, a)
	for src in RG_SRC:
		var mp: Dictionary = src[1]
		for nm in mp:
			var a := AnimRetarget.retarget("res://assets/models/%s.glb" % src[0], mp[nm], skel, sp, nm in RG_LOOP)
			if a:
				if lib.has_animation(nm):
					lib.remove_animation(nm)
				lib.add_animation(nm, a)


## Guardia segun el golpe que viene (rgBlkPose de la web): se sostiene la
## guardia que corresponde y al recibir el impacto retrocede y vuelve suave.
var _gk := 2
var _g_t := -9.0
var _g_lb := -9.0


static func guard_of(A) -> int:
	if A == null or not is_instance_valid(A):
		return -1
	if (A as Node3D).global_position.y > 0.12:
		return 3
	var at = A.get("atk")
	if not (at is Dictionary) or (at as Dictionary).is_empty() or not at.has("step"):
		return -1
	var ps: Dictionary = at["step"]
	var pz := str(ps.get("pose", ""))
	if pz in ["s3", "fhC", "m3", "mA", "d4", "t1", "t2", "t3"] or ps.get("heavy", false):
		return 2
	if pz in ["s2", "fhB", "d1", "d3", "mB"]:
		return 1
	if pz in ["s1", "fhA", "d2"]:
		return 0
	return -1


func guard_drive(att, hit_t: float) -> bool:
	if not rayo_set() or not has_anim("guardias"):
		return false
	drive("guardias", _guard_t(att, hit_t))
	return true


func _guard_t(att, hit_t: float) -> float:
	var now := Time.get_ticks_msec() / 1000.0
	var g := guard_of(att)
	if g >= 0 and g != _gk:
		_gk = g
		_g_t = -9.0
	if hit_t > _g_lb + 0.02:
		_g_lb = hit_t
		_g_t = now
		if g < 0:
			_gk = (_gk + 1) % 4
	var v: Array = RG_BLKV[_gk]
	var u := now - _g_t
	var t: float = float(v[0])
	if u < float(v[2]):
		t = float(v[0]) + (float(v[1]) - float(v[0])) * _imp(u / float(v[2]))
	return t


## Golpe en la guardia: entra rapido y vuelve suave
static func _imp(x: float) -> float:
	if x < 0.18:
		return sin(x / 0.18 * PI / 2.0)
	var y := 1.0 - (x - 0.18) / 0.82
	return y * y * (3.0 - 2.0 * y)


## Arma en la mano derecha (y en la izquierda para las dagas).
## Aspecto de espada (cust.sw de la web): "el" elemental, "cl" clasica, "sl" sable de luz
var sw_skin := "el"


func set_weapon(kind: String, el: String, sw := "") -> void:
	if sw != "":
		sw_skin = sw
	for w in [weapon_r, weapon_l]:
		if w and is_instance_valid(w):
			w.get_parent().queue_free()
	weapon_r = null
	weapon_l = null
	if skel == null or kind == "arco":
		return
	var file := "sw_" + el
	if self.kind == "rayog":
		file = "sw_rayog"
	var node := ""
	var both := false
	if WEAPONS.has(kind):
		file = WEAPONS[kind][0]
		node = WEAPONS[kind][1]
		both = WEAPONS[kind][3]
	if kind == "espada" and (sw_skin == "sl" or (sw_skin == "cl" and self.kind != "rayog")):
		if self.kind == "rayog" and sw_skin == "sl":
			# Rayo: el sable va dentro de su espada (RG.sab en la web)
			weapon_r = _attach(file, node, "Right")
			if weapon_r:
				for c in weapon_r.find_children("*", "MeshInstance3D", true, false):
					(c as MeshInstance3D).visible = false
				var sb := saber_mesh(el)
				sb.position.z = -0.35
				weapon_r.add_child(sb)
		else:
			weapon_r = _attach_node(saber_mesh(el) if sw_skin == "sl" else classic_sword(el), "Right")
		_setup_grip()
		return
	weapon_r = _attach(file, node, "Right")
	# Caballero de aire: su espada va en la mano tal como en Blender (objeto Agarre)
	# y los dedos los ponen sus animaciones
	if self.kind == "aireg" and file == "sw_aire" and weapon_r:
		(weapon_r.get_parent() as Node3D).transform = AIRE_GRIP
		_grip_bones.clear()
		return
	if both:
		weapon_l = _attach(file, node, "Left")
	_setup_grip()


func _attach_node(w: Node3D, side: String) -> Node3D:
	var hb := _bone(side + "Hand")
	if hb < 0:
		w.queue_free()
		return null
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(hb)
	skel.add_child(ba)
	var holder := Node3D.new()
	ba.add_child(holder)
	holder.add_child(w)
	holder.transform = _grip_xf(hb, side)
	return w


const SABER_COL := {"rayo": 0x5ad0ff, "fuego": 0xff4a14, "tierra": 0xffa62a, "aire": 0x5affc8, "luz": 0xffe04a, "oscuridad": 0xa040ff}


static func _std(col: Color, metal: float, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = metal
	m.roughness = rough
	return m


static func _unlit(col: Color, a: float, add: bool) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(col.r, col.g, col.b, a)
	if a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	if add:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	return m


static func _cyl_z(g: Node3D, r1: float, r2: float, h: float, m: Material, z: float) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = r1
	cm.bottom_radius = r2
	cm.height = h
	cm.radial_segments = 16
	var o := MeshInstance3D.new()
	o.mesh = cm
	o.material_override = m
	o.rotation.x = PI * 0.5
	o.position.z = z
	g.add_child(o)
	return o


static func _box(g: Node3D, sx: float, sy: float, sz: float, m: Material, z: float) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = Vector3(sx, sy, sz)
	var o := MeshInstance3D.new()
	o.mesh = bm
	o.material_override = m
	o.position.z = z
	g.add_child(o)
	return o


## Sable de luz (saberMesh de la web)
static var _wpk := {}


## Malla de un paquete de armas (wpkMesh de la web): solo la geometria, sin la transformacion del nodo
static func wpk_mesh(file: String, name: String) -> MeshInstance3D:
	var key := file + "|" + name
	if not _wpk.has(key):
		var ps: PackedScene = load("res://assets/models/%s.glb" % file)
		var mesh: Mesh = null
		var mats := []
		if ps:
			var inst: Node = ps.instantiate()
			for n in AnimRetarget._all_nodes(inst):
				if n is MeshInstance3D and (str(n.name) == name or str(n.name).ends_with("|" + name) or str(n.get_parent().name) == name):
					mesh = (n as MeshInstance3D).mesh
					# El material puede venir en el nodo y no en la malla
					for si in mesh.get_surface_count():
						mats.append((n as MeshInstance3D).get_active_material(si))
					break
			inst.free()
		_wpk[key] = [mesh, mats] if mesh else null
	if _wpk[key] == null:
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = _wpk[key][0]
	var ms: Array = _wpk[key][1]
	for si in ms.size():
		if ms[si]:
			mi.set_surface_override_material(si, ms[si])
	return mi


static func saber_mesh(el: String) -> Node3D:
	var g := Node3D.new()
	var c := Color.hex((int(SABER_COL.get(el, 0x5ad0ff)) << 8) | 0xff)
	# Empunadura del paquete de armas (saberHilt): carmesi para fuego, oscuridad y tierra
	var h := wpk_mesh("armas2", "sable_carmesi" if el in ["fuego", "oscuridad", "tierra"] else "sable_verde")
	if h:
		h.scale = Vector3.ONE * 0.66
		h.position.z = 0.25
		g.add_child(h)
	else:
		var metal := _std(Color.hex(0xb8bcc4ff), 0.95, 0.28)
		_cyl_z(g, 0.03, 0.03, 0.3, metal, 0.25)
	var L := 0.9
	var core := _unlit(Color(1.6, 1.6, 1.6), 1.0, false)
	_cyl_z(g, 0.011, 0.013, L, core, 0.155 + L / 2.0 + 0.25)
	var GH := L + 0.02
	_cyl_z(g, 0.034, 0.036, GH, _unlit(c * 1.5, 0.55, true), 0.155 + GH / 2.0 + 0.25)
	_cyl_z(g, 0.1, 0.1, GH, _unlit(c * 1.5, 0.14, true), 0.155 + GH / 2.0 + 0.25)
	var tip := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.011
	sm.height = 0.022
	tip.mesh = sm
	tip.material_override = core
	tip.position.z = 0.155 + L + 0.25
	g.add_child(tip)
	var ol := OmniLight3D.new()
	ol.light_color = c
	ol.light_energy = 0.6
	ol.omni_range = 2.2
	ol.position.z = 0.8
	g.add_child(ol)
	return g


## Espada clasica (la de makeWeapon de la web)
static func classic_sword(el: String) -> Node3D:
	var g := Node3D.new()
	var wood := _std(Color.hex(0x6b4a2eff), 0.0, 0.8)
	var dark := _std(Color.hex(0x30323dff), 0.6, 0.4)
	var metal := _std(Color.hex(0x9aa3b5ff), 0.85, 0.3)
	var acc := StandardMaterial3D.new()
	var ec := Game.el_color(el) if el != "" else Color.WHITE
	acc.albedo_color = ec
	acc.emission_enabled = true
	acc.emission = ec
	acc.emission_energy_multiplier = 1.6
	acc.roughness = 0.4
	_cyl_z(g, 0.028, 0.028, 0.3, wood, -0.04)
	_box(g, 0.06, 0.06, 0.05, dark, -0.21)
	_box(g, 0.26, 0.045, 0.055, dark, 0.13)
	_box(g, 0.065, 0.02, 0.82, metal, 0.565)
	_box(g, 0.016, 0.024, 0.74, acc, 0.55)
	return g


func _bone(n: String) -> int:
	for i in skel.get_bone_count():
		if AnimRetarget.norm(skel.get_bone_name(i)) == n:
			return i
	return -1


func _attach(file: String, node: String, side: String) -> Node3D:
	var hb := _bone(side + "Hand")
	if hb < 0:
		return null
	var ps: PackedScene = load("res://assets/models/%s.glb" % file)
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate()
	var w: Node3D = inst
	if node != "":
		var found := _find_named(inst, node)
		if found == null:
			inst.queue_free()
			return null
		found.owner = null
		for c in found.get_children():
			c.owner = null
		found.get_parent().remove_child(found)
		inst.queue_free()
		w = found
		# Igual que natGeo de la web: se respeta la posicion del nodo en el
		# archivo, porque el origen del archivo es el punto de agarre.
		w.transform = found.transform
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(hb)
	skel.add_child(ba)
	var holder := Node3D.new()
	ba.add_child(holder)
	holder.add_child(w)
	holder.transform = _grip_xf(hb, side)
	return w


## Escudo del bando en el antebrazo izquierdo (troopDress y dressSync de la web)
var shield_n: Node3D
var shield_blk := false


func set_shield(luc: bool) -> void:
	var m := wpk_mesh("armas", "escudo_orco" if luc else "escudo_luz")
	if m == null:
		return
	shield_n = Node3D.new()
	# La geometria del paquete viene normalizada a 2 m de alto: queda de unos 0.9 m
	m.scale = Vector3.ONE * 0.8 * 0.55
	shield_n.add_child(m)
	add_child(shield_n)
	_shield_sync()


func _shield_sync() -> void:
	if shield_n == null or skel == null:
		return
	var fa := _bone("LeftForeArm")
	var hb := _bone("LeftHand")
	if fa < 0 or hb < 0:
		return
	var gx := skel.global_transform
	var p := (gx * skel.get_bone_global_pose(fa).origin).lerp(gx * skel.get_bone_global_pose(hb).origin, 0.45)
	var gb := global_basis
	var sc := gb.get_scale().x
	var eF := gb.z.normalized()
	var eR := -gb.x.normalized()
	var blk := shield_blk or cur == "block"
	p += eF * (0.22 if blk else 0.1) * sc - eR * 0.06 * sc
	var d := (eF + eR * (0.05 if blk else -0.55)).normalized()
	shield_n.global_transform = Transform3D(Basis.looking_at(-d, Vector3.UP).scaled(Vector3.ONE * sc), p)


## Arco de la raza en la mano izquierda y carcaj a la espalda (bowSwap, quiverAttach)
func set_bow(race: String, quiver: bool) -> void:
	if skel == null:
		return
	var m := wpk_mesh("armas3", "arco_" + race)
	if m:
		# Mismo montaje que el arco de makeWeapon en la web (holder rot x 90, arco rot y -90)
		var holder := Node3D.new()
		holder.rotation.x = PI / 2.0
		var bow := Node3D.new()
		bow.rotation.y = -PI / 2.0
		holder.add_child(bow)
		bow.add_child(m)
		weapon_l = _attach_node(holder, "Left")
	if not quiver:
		return
	var q := wpk_mesh("armas3", "carcaj_horda" if race == "horda" else "carcaj_ranger")
	var sp := _bone("Spine2")
	if sp < 0:
		sp = _bone("Spine1")
	var hd := _bone("Head")
	var hp := _bone("Hips")
	if q == null or sp < 0 or hd < 0 or hp < 0:
		return
	var rel := SiegeCrowd._rel(skel, self)
	var hy := (rel * skel.get_bone_global_rest(hd).origin).y - (rel * skel.get_bone_global_rest(hp).origin).y
	var ba := BoneAttachment3D.new()
	ba.bone_name = skel.get_bone_name(sp)
	skel.add_child(ba)
	# Ejes del modelo (adelante +Z): carcaj inclinado sobre el hombro derecho
	var eF := Vector3(0, 0, 1)
	var eR := Vector3(-1, 0, 0)
	var a := (Vector3.UP * 0.9 + eR * 0.38).normalized()
	var X := (eF - a * eF.dot(a)).normalized()
	var Z := X.cross(a).normalized()
	var sc := 1.05 * hy
	var spr := skel.get_bone_global_rest(sp)
	var c := rel * spr.origin - eF * 0.3 * hy + Vector3.UP * 0.1 * hy
	var M := rel.affine_inverse() * Transform3D(Basis(X * sc, a * sc, Z * sc), c)
	var holder := Node3D.new()
	ba.add_child(holder)
	holder.transform = spr.affine_inverse() * M
	holder.add_child(q)


## Calcula como queda el arma en la mano a partir de los huesos de los dedos.
func _grip_frame(hb: int, side: String) -> Transform3D:
	# El mango cruza la palma y la hoja sale por el lado del pulgar.
	var hand := skel.get_bone_global_rest(hb)
	var idx := _bone(side + "HandIndex1")
	var thb := _bone(side + "HandThumb1")
	if idx < 0 or thb < 0:
		return Transform3D.IDENTITY
	var inv := hand.affine_inverse()
	var pi := inv * skel.get_bone_global_rest(idx).origin
	var pt := inv * skel.get_bone_global_rest(thb).origin
	var fing := pi.normalized()
	var z := (pt - fing * pt.dot(fing)).normalized()
	var x := fing.cross(z).normalized()
	var y := z.cross(x).normalized()
	var b := Basis(x, y, z).orthonormalized()
	var pos := pi * 0.55
	return Transform3D(b.scaled(Vector3.ONE / maxf(0.0001, hand.basis.get_scale().x)), pos)


func _find_named(n: Node, key: String) -> Node3D:
	if n is Node3D and key in str(n.name) and not str(n.name).ends_with("_lo") and not "_lo_" in str(n.name):
		return n
	for c in n.get_children():
		var f := _find_named(c, key)
		if f:
			return f
	return null


func _setup_grip() -> void:
	_grip_bones.clear()
	for side in ["Right", "Left"]:
		if side == "Left" and weapon_l == null:
			continue
		var gs := _grip_solve(side)
		if not gs.is_empty():
			var d: Dictionary = gs["d"]
			for bi in d:
				_grip_bones[bi] = d[bi]
			continue
		for k in GRIP:
			if not k.begins_with(side):
				continue
			var bi := _bone(k)
			if bi >= 0:
				var q: Array = GRIP[k]
				_grip_bones[bi] = Quaternion(q[0], q[1], q[2], q[3]).normalized()


## Manos con solo indice (y pulgar): igual que handCal de la web, el indice
## usa la curva del dedo medio, el eje del arma sale del eje X del indice y el
## agarre queda en el centro del indice cerrado.
func _grip_simple(sd: String, h: int, res: Dictionary) -> Dictionary:
	var i1 := _bone(sd + "HandIndex1")
	if i1 < 0:
		return res
	var t1 := _bone(sd + "HandThumb1")
	var bones := []
	var d := {}
	for k in [1, 2, 3]:
		var b := _bone(sd + "HandIndex" + str(k))
		if b >= 0:
			bones.append(b)
			var q: Array = GRIP.get(sd + "HandMiddle" + str(k), [])
			if not q.is_empty():
				d[b] = Quaternion(q[0], q[1], q[2], q[3]).normalized()
		var tb := _bone(sd + "HandThumb" + str(k))
		if tb >= 0:
			bones.append(tb)
			var q2: Array = GRIP.get(sd + "HandThumb" + str(k), [])
			if not q2.is_empty():
				d[tb] = Quaternion(q2[0], q2[1], q2[2], q2[3]).normalized()
	var L1 := skel.get_bone_rest(i1)
	var yl := L1.origin.normalized()
	var tl := (L1.basis.get_rotation_quaternion() * Vector3(1, 0, 0))
	tl = (tl - yl * tl.dot(yl)).normalized()
	if t1 >= 0 and skel.get_bone_rest(t1).origin.dot(tl) < 0.0:
		tl = -tl
	# Posicion del indice ya cerrado, en el espacio de la mano
	var T := {h: Transform3D.IDENTITY}
	var G := Vector3.ZERO
	var n := 0
	for b in bones:
		var par := skel.get_bone_parent(b)
		var L := skel.get_bone_rest(b)
		var q: Quaternion = d.get(b, Quaternion.IDENTITY)
		T[b] = (T.get(par, Transform3D.IDENTITY) as Transform3D) * Transform3D(L.basis * Basis(q), L.origin)
		if b != t1 and not str(skel.get_bone_name(b)).contains("Thumb"):
			G += (T[b] as Transform3D).origin
			n += 1
	G = (G / maxf(1.0, n)).lerp(Vector3.ZERO, 0.15)
	res["d"] = d
	res["gp"] = G
	res["tl"] = tl
	res["yl"] = yl
	return res


## Agarre calculado para cada modelo (gripSolve de la web): los dedos se
## cierran alrededor de un mango imaginario hasta tocarlo, el pulgar se apoya
## encima, y el arma va en el centro de ese mango.
static var _gsolve := {}


func _grip_xf(hb: int, side: String) -> Transform3D:
	var gs := _grip_solve(side)
	if gs.is_empty():
		return _grip_frame(hb, side)
	var z: Vector3 = gs["tl"]
	var y: Vector3 = gs["yl"]
	y = (y - z * y.dot(z)).normalized()
	var x := y.cross(z).normalized()
	var b := Basis(x, y, z).orthonormalized()
	var hs := skel.get_bone_global_rest(hb).basis.get_scale().x
	return Transform3D(b.scaled(Vector3.ONE / maxf(0.0001, hs)), gs["gp"])


func _grip_solve(sd: String) -> Dictionary:
	var ck := kind + sd
	if _gsolve.has(ck):
		return _gsolve[ck]
	var res := {}
	_gsolve[ck] = res
	var h := _bone(sd + "Hand")
	if h < 0:
		return res
	if _bone(sd + "HandMiddle1") < 0:
		return _grip_simple(sd, h, res)
	var F := ["Index", "Middle", "Ring", "Pinky"]
	var ch := {}
	for f in F:
		var c := []
		for i in [1, 2, 3, 4]:
			c.append(_bone(sd + "Hand" + f + str(i)))
		if c[0] < 0 or c[1] < 0 or c[2] < 0:
			return res
		ch[f] = c
	var th := []
	for i in [1, 2, 3, 4]:
		th.append(_bone(sd + "HandThumb" + str(i)))
	if th[0] < 0 or th[1] < 0 or th[2] < 0:
		return res
	var all := []
	for f in F:
		all.append_array((ch[f] as Array).slice(0, 3))
	all.append_array(th.slice(0, 3))
	# Cinematica directa en el espacio de la mano, desde la pose de reposo
	var D := {}
	for b in all:
		D[b] = Quaternion.IDENTITY
	var T := {}
	var fk := func() -> void:
		T.clear()
		T[h] = Transform3D.IDENTITY
		var order := []
		for f in F:
			order.append_array((ch[f] as Array).filter(func(v): return v >= 0))
		order.append_array(th.filter(func(v): return v >= 0))
		for b in order:
			var par := skel.get_bone_parent(b)
			var L := skel.get_bone_rest(b)
			var q: Quaternion = D.get(b, Quaternion.IDENTITY)
			var pt: Transform3D = T.get(par, Transform3D.IDENTITY)
			T[b] = pt * Transform3D(L.basis * Basis(q), L.origin)
	var W := func(b: int) -> Vector3:
		return (T[b] as Transform3D).origin
	var tip := func(c: Array) -> Vector3:
		if c.size() > 3 and c[3] >= 0:
			return W.call(c[3])
		var p2: Vector3 = W.call(c[2])
		return p2 + (p2 - W.call(c[1])) * 0.8
	fk.call()
	var mcp := []
	var M := Vector3.ZERO
	for f in F:
		var p: Vector3 = W.call(ch[f][0])
		mcp.append(p)
		M += p
	M /= 4.0
	var fd: Vector3 = (tip.call(ch["Middle"]) - W.call(ch["Middle"][0])).normalized()
	var hl := M.length()
	var a: Vector3 = mcp[0] - mcp[3]
	a = (a - fd * a.dot(fd)).normalized()
	var n := fd.cross(a).normalized()
	var dm: Array = GRIP.get(sd + "HandMiddle1", [])
	if not dm.is_empty():
		var t0: Vector3 = tip.call(ch["Middle"])
		D[ch["Middle"][0]] = Quaternion(dm[0], dm[1], dm[2], dm[3]).normalized()
		fk.call()
		var t1: Vector3 = tip.call(ch["Middle"])
		D[ch["Middle"][0]] = Quaternion.IDENTITY
		fk.call()
		if (t1 - t0).dot(n) < 0.0:
			n = -n
	var R := 0.165 * hl
	var TH := 0.11 * hl
	var c := M - fd * 0.2 * hl + n * (R + 0.2 * hl)
	var dl := func(p: Vector3) -> float:
		var v := p - c
		return (v - a * v.dot(a)).length()
	var segD := func(p: Vector3, q: Vector3) -> float:
		var m := 1e9
		for k in 7:
			m = minf(m, dl.call(p.lerp(q, k / 6.0)))
		return m
	var axL := {}
	for b in all:
		axL[b] = ((T[b] as Transform3D).basis.orthonormalized().inverse() * a).normalized()
	var setA := func(b: int, ang: float) -> void:
		D[b] = Quaternion(axL[b], ang)
	var m1: int = ch["Middle"][0]
	var t0b: Vector3 = tip.call(ch["Middle"])
	setA.call(m1, 0.5)
	fk.call()
	var sg := 1.0 if (tip.call(ch["Middle"]) - t0b).dot(n) > 0.0 else -1.0
	setA.call(m1, 0.0)
	fk.call()
	var MX := [1.66, 1.92, 1.48]
	var RT := [1.6, 1.0, 0.7]
	for f in F:
		var c3: Array = ch[f]
		var ang := [0.0, 0.0, 0.0]
		var fr := 0
		for it in 140:
			if fr >= 3:
				break
			var mv := false
			for j in range(fr, 3):
				if ang[j] < MX[j]:
					ang[j] = minf(MX[j], ang[j] + RT[j] * 0.0175)
					setA.call(c3[j], sg * ang[j])
					mv = true
			fk.call()
			var P := [W.call(c3[0]), W.call(c3[1]), W.call(c3[2]), tip.call(c3)]
			for j in 3:
				if segD.call(P[j], P[j + 1]) <= R + TH:
					fr = maxi(fr, j + 1)
			if not mv:
				break
	var outp := func(p: Vector3) -> Vector3:
		var v := p - c
		v -= a * v.dot(a)
		return p + v.normalized() * TH * 1.1
	var mid := func(c3: Array) -> Vector3:
		return (W.call(c3[1]) + W.call(c3[2])) * 0.5
	var pI: Vector3 = outp.call(mid.call(ch["Index"]))
	var pM: Vector3 = outp.call(mid.call(ch["Middle"]))
	var tt1: Vector3 = W.call(th[0])
	var tg := [tt1.lerp(pI, 0.5) + (pI - c).normalized() * TH * 0.5, pI, pI.lerp(pM, 0.8)]
	for i in 3:
		var o: int = th[i]
		var hp: Vector3 = W.call(o)
		var cp: Vector3 = W.call(th[i + 1]) if (i < 2 or th[3] >= 0) else tip.call(th)
		if i == 2 and th[3] < 0:
			cp = W.call(th[2]) + (W.call(th[2]) - W.call(th[1])) * 0.8
		var cur := (cp - hp).normalized()
		var want := ((tg[i] as Vector3) - hp).normalized()
		if cur.length() < 0.5 or want.length() < 0.5:
			continue
		var dq := Quaternion(cur, want) if cur.dot(want) > -0.999 else Quaternion.IDENTITY
		var wq := (T[o] as Transform3D).basis.get_rotation_quaternion()
		var par := skel.get_bone_parent(o)
		var pq := (T.get(par, Transform3D.IDENTITY) as Transform3D).basis.get_rotation_quaternion()
		var lq := pq.inverse() * dq * wq
		D[o] = skel.get_bone_rest(o).basis.get_rotation_quaternion().inverse() * lq
		fk.call()
	var d := {}
	for b in all:
		d[b] = (D[b] as Quaternion).normalized()
	# El meñique y el anular reales tambien (Pinky usa su propio calculo)
	var m1p: Vector3 = skel.get_bone_rest(m1).origin
	res["d"] = d
	res["gp"] = c
	res["tl"] = a
	res["yl"] = m1p.normalized()
	return res


var _foot0 := -999.0
var _fh_t := 0.0
var _fb := Vector3i(-2, -1, -1)  # cadera, pie izq, pie der


## Pies en el suelo durante los ataques (fhOverlay de la web): si el clip sube
## los pies, se baja la cadera esa misma distancia (hasta 0.45).
func _foot_plant(dt: float) -> void:
	# El caballero de aire trae los pies y la altura de sus saltos desde Blender
	if skel == null or kind == "aireg":
		return
	if _fb.x == -2:
		_fb = Vector3i(_bone("Hips"), _bone("LeftFoot"), _bone("RightFoot"))
	if _fb.x < 0 or _fb.y < 0 or _fb.z < 0:
		return
	var gt := skel.global_transform
	var y0 := global_position.y
	var fy := minf((gt * skel.get_bone_global_pose(_fb.y).origin).y, (gt * skel.get_bone_global_pose(_fb.z).origin).y) - y0
	_fh_t -= dt
	if _fh_t <= 0.0:
		_foot0 = fy if _foot0 < -900.0 else _foot0 + (fy - _foot0) * 0.1
		return
	if _foot0 < -900.0:
		return
	var drop := clampf(fy - _foot0, 0.0, 0.45)
	if drop > 0.005:
		var local := gt.basis.inverse() * Vector3(0, -drop, 0)
		skel.set_bone_pose_position(_fb.x, skel.get_bone_pose_position(_fb.x) + local)


## Cabeza oculta en primera persona (asedio): se ven brazos y escudo
var hide_head := false
var _head_b := -2


## Escudo de luz en la mano izquierda (sgShieldMesh)
func shield_node() -> Node3D:
	var ps: PackedScene = load("res://assets/models/armas.glb")
	if ps == null:
		return null
	var inst: Node3D = ps.instantiate()
	var f := _find_named(inst, "escudo_luz")
	if f == null:
		inst.queue_free()
		return null
	f.get_parent().remove_child(f)
	f.owner = null
	inst.queue_free()
	var g := Node3D.new()
	g.add_child(f)
	f.transform = Transform3D.IDENTITY
	f.scale = Vector3.ONE * 0.8
	return g


## Posicion de la cabeza en el mundo (la camara en primera persona va ahi)
func head_world() -> Vector3:
	if skel == null:
		return global_position + Vector3(0, 1.62, 0)
	if _head_b == -2:
		_head_b = _bone("Head")
	if _head_b < 0:
		return global_position + Vector3(0, 1.62, 0)
	return skel.global_transform * skel.get_bone_global_pose(_head_b).origin


func left_hand_xf() -> Transform3D:
	var hb := _bone("LeftHand")
	if skel == null or hb < 0:
		return global_transform
	return skel.global_transform * skel.get_bone_global_pose(hb)


## Objetivos de manos y pies en la escalera (climbPose de la web)
var climb_ik := {}
var _ikb := {}


func _bw(i: int) -> Vector3:
	return skel.global_transform * skel.get_bone_global_pose(i).origin


func _aim(b: int, from: Vector3, to: Vector3) -> void:
	var inv := skel.global_transform.affine_inverse()
	var p := skel.get_bone_global_pose(b)
	var cur := (inv * from - p.origin).normalized()
	var want := (inv * to - p.origin).normalized()
	if cur.dot(want) > 0.99999:
		return
	var q := Quaternion(cur, want)
	var par := skel.get_bone_parent(b)
	var pb := skel.get_bone_global_pose(par).basis.orthonormalized() if par >= 0 else Basis()
	var nb := Basis(q) * p.basis.orthonormalized()
	skel.set_bone_pose_rotation(b, (pb.inverse() * nb).get_rotation_quaternion())


func _limb_ik(u: int, l: int, f: int, T: Vector3) -> void:
	if u < 0 or l < 0 or f < 0:
		return
	var a := _bw(u)
	var k := _bw(l)
	var fp := _bw(f)
	var l1 := a.distance_to(k)
	var l2 := k.distance_to(fp)
	var d := clampf(a.distance_to(T), absf(l1 - l2) + 0.002, l1 + l2 - 0.002)
	var dir := (T - a).normalized()
	var pole := k - a
	pole -= dir * pole.dot(dir)
	if pole.length_squared() < 1e-6:
		pole = Vector3(0, 0, 1)
	pole = pole.normalized()
	var ca := (l1 * l1 + d * d - l2 * l2) / (2.0 * l1 * d)
	var sa := sqrt(maxf(0.0, 1.0 - ca * ca))
	var knee := a + dir * l1 * ca + pole * l1 * sa
	_aim(u, k, knee)
	_aim(l, _bw(f), a + dir * d)


func _climb_pose() -> void:
	if _ikb.is_empty():
		for n in ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand"]:
			_ikb[n] = _bone(n)
	var hb: int = _ikb["Hips"]
	if hb < 0:
		return
	var H := _bw(hb)
	var want: Vector3 = climb_ik["hip"]
	var dl := skel.global_transform.basis.inverse() * Vector3(want.x - H.x, 0, want.z - H.z)
	var par := skel.get_bone_parent(hb)
	if par >= 0:
		dl = skel.get_bone_global_pose(par).basis.inverse() * dl
	skel.set_bone_pose_position(hb, skel.get_bone_pose_position(hb) + dl)
	_limb_ik(_ikb["LeftUpLeg"], _ikb["LeftLeg"], _ikb["LeftFoot"], climb_ik["lf"])
	_limb_ik(_ikb["RightUpLeg"], _ikb["RightLeg"], _ikb["RightFoot"], climb_ik["rf"])
	_limb_ik(_ikb["LeftArm"], _ikb["LeftForeArm"], _ikb["LeftHand"], climb_ik["lh"])
	_limb_ik(_ikb["RightArm"], _ikb["RightForeArm"], _ikb["RightHand"], climb_ik["rh"])


func _process(_dt: float) -> void:
	_shield_sync()
	if skel and _head_b == -2:
		_head_b = _bone("Head")
	if skel and _head_b >= 0:
		skel.set_bone_pose_scale(_head_b, Vector3.ONE * (0.001 if hide_head else 1.0))
	for w in [weapon_r, weapon_l]:
		if w and is_instance_valid(w):
			w.visible = climb_ik.is_empty()
	if skel and not climb_ik.is_empty():
		_climb_pose()
		return
	_foot_plant(_dt)
	if skel == null or _grip_bones.is_empty() or not _grip_on:
		return
	for bi in _grip_bones:
		skel.set_bone_pose_rotation(bi, skel.get_bone_rest(bi).basis.get_rotation_quaternion() * (_grip_bones[bi] as Quaternion))


## Los clips de ataque no traen cadera (igual que en la web, donde la cadera
## la pone la animacion base). Aqui se copia la cadera de "idle" para que el
## cuerpo quede derecho.
func _hips_from_idle(lib: AnimationLibrary, sp: String) -> void:
	if not lib.has_animation("idle"):
		return
	var idle := lib.get_animation("idle")
	var hb := _bone("Hips")
	if hb < 0:
		return
	var hp := NodePath(sp + ":" + skel.get_bone_name(hb))
	var pt := idle.find_track(hp, Animation.TYPE_POSITION_3D)
	var pp := idle.position_track_interpolate(pt, 0.0) if pt >= 0 else skel.get_bone_rest(hb).origin
	# Cadera y piernas: pose de pie tomada de "idle"
	var keep := {}
	for i in skel.get_bone_count():
		var n := AnimRetarget.norm(skel.get_bone_name(i))
		if n == "Hips" or "UpLeg" in n or n.ends_with("Leg") or "Foot" in n or "Toe" in n:
			var path := NodePath(sp + ":" + skel.get_bone_name(i))
			var rt := idle.find_track(path, Animation.TYPE_ROTATION_3D)
			if rt >= 0:
				keep[path] = idle.rotation_track_interpolate(rt, 0.0)
	var names := []
	for c in CLIPS:
		if c[0] == SRC_FH:
			names.append(c[2])
			names.append(str(c[2]) + "U")
	for nm in names:
		if not lib.has_animation(nm):
			continue
		var a := lib.get_animation(nm)
		for path in keep:
			if a.find_track(path, Animation.TYPE_ROTATION_3D) >= 0:
				continue
			var t1 := a.add_track(Animation.TYPE_ROTATION_3D)
			a.track_set_path(t1, path)
			a.rotation_track_insert_key(t1, 0.0, keep[path])
		if a.find_track(hp, Animation.TYPE_POSITION_3D) < 0:
			var t2 := a.add_track(Animation.TYPE_POSITION_3D)
			a.track_set_path(t2, hp)
			a.position_track_insert_key(t2, 0.0, pp)


func hit_time(clip: String) -> float:
	if HIT_T_AIRE.has(clip):
		return HIT_T_AIRE[clip]
	if rayo_set() and HIT_T_RAYO.has(clip):
		return HIT_T_RAYO[clip]
	return HIT_T.get(clip, 0.4)


## Lleva un clip de ataque a un momento exacto (como fhDrive en la web).
func drive(n: String, t: float) -> void:
	if player == null or not player.has_animation(n):
		return
	_fh_t = 0.15
	if cur != n:
		cur = n
		player.play(n, 0.08)
	player.speed_scale = 1.0
	var ln := player.get_animation(n).length
	player.seek(clampf(t, 0.0, ln - 0.01), true)
	_rm_step(n, clampf(t, 0.0, ln - 0.01))


func has_anim(n: String) -> bool:
	return player != null and player.has_animation(n)


func play(n: String, blend := 0.2, speed := 1.0) -> void:
	if player == null or not player.has_animation(n):
		return
	if cur == n:
		player.speed_scale = speed
		if not player.is_playing():
			player.play(n, blend)
		return
	cur = n
	player.play(n, blend)
	player.speed_scale = speed


## Si no hay modelo, una capsula simple para no romper el juego.
func _fallback() -> void:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.height = 1.8
	cm.radius = 0.35
	mi.mesh = cm
	mi.position.y = 0.9
	add_child(mi)
	model = mi
