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
## Agarre hecho en Blender (clip b_agarre): rotacion de cada falange por lado, por tipo de modelo
static var _blg := {}
## Clips de ataque a dos manos: solo en estos la mano izquierda tambien agarra
const DOS_MANOS := ["mx_gsSlash", "mx_gsSlash1", "mx_gsSlash2", "mx_gsSlash3", "mx_gsSpin", "mx_spStab", "mx_pSlam"]
var _grip_izq := {}
var _bl_arma := false
var _own_block := false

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
	_marco_cache.clear()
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
		AnimRetarget.sin_cal_torso = kind.begins_with("race_")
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
			_leer_blender(own, lib, sp)
			own.stop()
		if kind == "rayog":
			_rg_clips(lib)
		elif rayo_set():
			_rg_retarget(lib, sp)
		if own and kind == "aireg":
			_aire_clips(lib, own)
		_mx_clips(lib)
		_loco_clips(lib, sp)
		# Salto de las razas: el salto generico lleva los brazos atras (hecho para un torso agachado);
		# los brazos y el arma se quedan adelante como en reposo
		if kind.begins_with("race_") and lib.has_animation("jump"):
			_brazos_de_siempre(lib.get_animation("jump"), "idle", sp)
		if kind.begins_with("race_") or kind == "general":
			_limitar(lib)
		AnimRetarget.sin_cal_torso = false
		_anim_cache[kind] = lib
	player.add_animation_library("", lib)
	play("idle")


## Movimiento con arma de los paquetes de Mixamo (hacha y Great Sword) para las razas de hacha y martillo
const LOCO_RAZA := {"race_orco_hachero": "axe", "race_orco_pesado": "axe", "race_ogro_guerrero": "gs", "race_ogro_rompescudos": "gs", "race_orco_caudillo": "gs", "race_orco_rompe": "gs"}
const LOCO_CLIP := {
	"axe": {"idle": "lIdle", "walk": "lWalk", "walkB": "lWalkB", "run": "lRun", "runB": "lRunB", "strL": "lWalkL", "strR": "lWalkR"},
	"gs": {"idle": "gIdle", "walk": "gWalk1", "walkB": "gWalk2", "run": "gRun2", "runB": "gRun1", "strL": "gStr1", "strR": "gStr2"},
}
var _loco_dos := false
## orcos y ogros de hacha o martillo: arma a una mano, ataques a una mano
var una_mano: bool:
	get: return LOCO_RAZA.has(kind)
const LOCO_MOV := ["idle", "walk", "walkB", "run", "runB", "strL", "strR"]
## razas con el caminar atras y de lado generico roto (se hacian bola): esos pasos salen del pack de hacha, solo cadera y piernas
const LOCO_LADOS := ["race_orco_guerrero", "race_orco_domador", "race_orco_lancero", "race_orco_arquero", "race_chaman_horda", "race_ogro_lanzador", "race_duende_infanteria", "race_duende_hostigador", "race_duende_lancero", "race_duende_arquero"]
## del pack de hacha solo se toman cadera y piernas (su torso iba muy agachado y girado)
const LOCO_TORSO := ["race_orco_hachero", "race_orco_pesado"]


func _loco_clips(lib: AnimationLibrary, sp: String) -> void:
	var g: String = LOCO_RAZA.get(kind, "")
	if g == "" and kind in LOCO_LADOS:
		var pa := "res://assets/models/mx_loco_axe.glb"
		if not ResourceLoader.exists(pa):
			return
		for nm in ["walkB", "runB", "strL", "strR"]:
			var a3 := AnimRetarget.retarget(pa, LOCO_CLIP["axe"][nm], skel, sp, true, false, true)
			if a3 == null:
				continue
			_loco_limpiar(a3)
			_sin_giro(a3)
			_brazos_de_siempre(a3, nm, sp, true)
			if lib.has_animation(nm):
				lib.remove_animation(nm)
			lib.add_animation(nm, a3)
		return
	if g == "":
		return
	var path := "res://assets/models/mx_loco_%s.glb" % g
	if not ResourceLoader.exists(path):
		return
	var mp: Dictionary = LOCO_CLIP[g]
	# animaciones hechas en Unreal y pasadas por Blender (p_idle, p_walk, p_run, b_walkB...): se usan esas
	if lib.has_animation("mx_walkB") and lib.has_animation("idle"):
		for nm in mp:
			var src: String = ("mx_" + nm) if nm in ["walkB", "runB", "strL", "strR"] else nm
			if not lib.has_animation(src):
				continue
			var a2: Animation = lib.get_animation(src).duplicate(true)
			a2.loop_mode = Animation.LOOP_LINEAR
			_loco_limpiar(a2)
			_brazos_de_siempre(a2, nm, sp)
			if lib.has_animation(nm):
				lib.remove_animation(nm)
			lib.add_animation(nm, a2)
		return
	for nm in mp:
		var a := AnimRetarget.retarget(path, mp[nm], skel, sp, true, false, true)
		if a == null:
			continue
		_loco_limpiar(a)
		_sin_giro(a)
		_brazos_de_siempre(a, nm, sp, kind in LOCO_TORSO)
		if lib.has_animation(nm):
			lib.remove_animation(nm)
		lib.add_animation(nm, a)


const _BRAZO := ["Shoulder", "Arm", "Hand"]


func _es_brazo(tp: String, torso := false) -> bool:
	var bn := AnimRetarget.norm(tp.get_slice(":", 1))
	if torso and (bn.begins_with("Spine") or bn == "Neck" or bn == "Head"):
		return true
	for k in _BRAZO:
		if k in bn:
			return true
	return false


## Los brazos (y el arma) se quedan como antes: solo cuerpo y piernas toman el movimiento nuevo
func _brazos_de_siempre(a: Animation, nm: String, sp: String, torso := false) -> void:
	var base: String = {"walkB": "walk", "runB": "run"}.get(nm, nm)
	if torso and nm in ["strL", "strR"]:
		base = "walk"
	var g: Animation = null
	for c in CLIPS:
		if c[2] == base:
			if c[0] == SRC_FH:
				g = AnimRetarget.retarget_local(c[0], c[1], skel, sp, SRC_BASE, c[3], true)
			else:
				g = AnimRetarget.retarget(c[0], c[1], skel, sp, c[3], false)
	if g == null:
		return
	var pre := ""
	for t in a.get_track_count():
		var tp := str(a.track_get_path(t))
		if ":" in tp:
			pre = tp.get_slice(":", 0)
			break
	for t in range(a.get_track_count() - 1, -1, -1):
		if _es_brazo(str(a.track_get_path(t)), torso):
			a.remove_track(t)
	var k: float = a.length / maxf(0.001, g.length)
	for t in g.get_track_count():
		var tp := str(g.track_get_path(t))
		if not _es_brazo(tp, torso):
			continue
		var ni := a.add_track(g.track_get_type(t))
		a.track_set_path(ni, NodePath((pre if pre != "" else tp.get_slice(":", 0)) + ":" + tp.get_slice(":", 1)))
		for q in g.track_get_key_count(t):
			a.track_insert_key(ni, g.track_get_key_time(t, q) * k, g.track_get_key_value(t, q))


## Los packs de hacha y espadon vienen en postura de combate girada de lado (40 a 85 grados):
## se endereza la cadera para que el cuerpo mire al frente como el resto de animaciones
func _sin_giro(a: Animation) -> void:
	var hb := _bone("Hips")
	if hb < 0:
		return
	var rinv := skel.get_bone_rest(hb).basis.inverse()
	var hn := skel.get_bone_name(hb)
	for t in a.get_track_count():
		if a.track_get_type(t) != Animation.TYPE_ROTATION_3D or str(a.track_get_path(t)).get_slice(":", 1) != hn:
			continue
		var n := a.track_get_key_count(t)
		if n == 0:
			return
		var sx := 0.0
		var sz := 0.0
		for k in n:
			var f: Vector3 = Basis(a.track_get_key_value(t, k) as Quaternion) * (rinv * Vector3(0, 0, 1))
			var ya := atan2(f.x, f.z)
			sx += sin(ya)
			sz += cos(ya)
		var fix := Quaternion(Vector3.UP, -atan2(sx, sz))
		for k in n:
			a.track_set_key_value(t, k, (fix * (a.track_get_key_value(t, k) as Quaternion)).normalized())
		for t2 in a.get_track_count():
			if a.track_get_type(t2) == Animation.TYPE_POSITION_3D and str(a.track_get_path(t2)).get_slice(":", 1) == hn:
				var p0: Vector3 = a.track_get_key_value(t2, 0)
				for k in a.track_get_key_count(t2):
					var v: Vector3 = a.track_get_key_value(t2, k)
					a.track_set_key_value(t2, k, p0 + fix * (v - p0))
		return


func _loco_limpiar(a: Animation) -> void:
		# sin pistas de dedos: el agarre de Blender cierra la mano sobre el arma
		for t in range(a.get_track_count() - 1, -1, -1):
			var bn := AnimRetarget.norm(str(a.track_get_path(t)).get_slice(":", 1))
			if bn.contains("HandIndex") or bn.contains("HandMiddle") or bn.contains("HandRing") or bn.contains("HandPinky") or bn.contains("HandThumb"):
				a.remove_track(t)
		# en el sitio: se quita el avance de la cadera (el juego mueve al personaje)
		for t in a.get_track_count():
			if a.track_get_type(t) != Animation.TYPE_POSITION_3D:
				continue
			var n := a.track_get_key_count(t)
			if n < 2:
				continue
			var p0: Vector3 = a.track_get_key_value(t, 0)
			var p1: Vector3 = a.track_get_key_value(t, n - 1)
			var t1: float = maxf(0.001, a.track_get_key_time(t, n - 1))
			for k in n:
				var u: float = a.track_get_key_time(t, k) / t1
				var v: Vector3 = a.track_get_key_value(t, k)
				v.x -= (p1.x - p0.x) * u
				v.z -= (p1.z - p0.z) * u
				a.track_set_key_value(t, k, v)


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
	# Pose de guardia del torso sacada del clip en ese instante (la misma guardia propia que quieto)
	var a: Animation = player.get_animation("blq/block" if clip == "block" and _blq else clip)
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
	_wkind = kind
	_lz_ax = []
	if sw != "":
		sw_skin = sw
	for w in [weapon_r, weapon_l]:
		if w and is_instance_valid(w):
			w.get_parent().queue_free()
	weapon_r = null
	weapon_l = null
	if skel == null or kind == "arco":
		return
	if kind == "punos":
		_setup_grip()
		return
	var mb := _marca() if self.kind.begins_with("race_") else {}
	if not mb.is_empty():
		var arma: String = mb["arma"]
		var fb := "armas2" if arma == "baculo_runas" else "armas"
		weapon_r = _attach(fb, arma, str(mb["lado"]))
		if weapon_r:
			var holder := weapon_r.get_parent() as Node3D
			holder.transform = (mb["xf"] as Transform3D) * weapon_r.transform.affine_inverse()
			_bl_arma = true
		_setup_grip()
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
	_grip_izq.clear()
	if _blg.has(kind):
		var d: Dictionary = _blg[kind]
		var sin_arma := weapon_r == null and weapon_l == null
		var lado_arma := "Right"
		var mb := _marca()
		if not mb.is_empty():
			lado_arma = str(mb["lado"])
		for sd in ["Right", "Left"]:
			var dd: Dictionary = d.get(sd, {})
			for bi in dd:
				if sin_arma or sd == lado_arma or (sd == "Left" and weapon_l != null):
					_grip_bones[bi] = dd[bi]
				else:
					_grip_izq[bi] = dd[bi]
		return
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


## Durante una ulti el cuerpo de esta raza imita al luchador del combate nuevo
var espejo: Node3D = null
var _esp_cache := {}
var _esp_on := false


func set_espejo(m: Node3D) -> void:
	espejo = m
	if player:
		player.active = m == null
	if m == null and _esp_on:
		_esp_on = false
		rotation.x = 0.0
		rotation.z = 0.0
		position = Vector3.ZERO


func _process(_dt: float) -> void:
	_shield_sync()
	if espejo != null and is_instance_valid(espejo) and skel and espejo.get("skel") != null:
		_esp_on = true
		AnimRetarget.copiar_pose(espejo.skel, skel, _esp_cache)
		rotation.x = espejo.rotation.x
		rotation.z = espejo.rotation.z
		position = espejo.position
		if not _grip_bones.is_empty() and _grip_on:
			for bi in _grip_bones:
				skel.set_bone_pose_rotation(bi, skel.get_bone_rest(bi).basis.get_rotation_quaternion() * (_grip_bones[bi] as Quaternion))
		return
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
	_loco_dos = false
	if not _grip_izq.is_empty() and (cur in DOS_MANOS or (_loco_dos and cur in LOCO_MOV)):
		for bi in _grip_izq:
			skel.set_bone_pose_rotation(bi, skel.get_bone_rest(bi).basis.get_rotation_quaternion() * (_grip_izq[bi] as Quaternion))
	_giro_lanza(_dt)
	_mano_lanza(_dt)


var _wkind := ""
var _lz_ax := []      # [rel hueso mano -> arma, punta a, punta b (locales del arma)]
var _lz_w := 0.0
var _lz_b := []


const LANZA_GIRO := ["mx_spStab", "mx_mStab"]
var _lg_w := 0.0
var _lz_rel := Transform3D.IDENTITY   # hueso mano -> arma, este cuadro
var _lz_base := Transform3D.IDENTITY  # transform local original del arma


## prepara huesos y el eje de la lanza (una vez por arma)
func _lz_prep() -> bool:
	if weapon_r == null or not is_instance_valid(weapon_r) or not weapon_r.is_inside_tree():
		return false
	if _lz_b.is_empty():
		_lz_b = [_bone("RightHand"), _bone("LeftArm"), _bone("LeftForeArm"), _bone("LeftHand")]
		_lz_dedos = []
		if _lz_b[3] >= 0:
			var pila: Array = Array(skel.get_bone_children(_lz_b[3]))
			while not pila.is_empty():
				var bi: int = pila.pop_back()
				if "Thumb" in skel.get_bone_name(bi):
					continue
				_lz_dedos.append(bi)
				pila.append_array(Array(skel.get_bone_children(bi)))
	if -1 in _lz_b:
		return false
	if not _lz_ax.is_empty():
		return true
	var ba: Node3D = weapon_r
	while ba != null and not (ba is BoneAttachment3D):
		ba = ba.get_parent() as Node3D
	if ba == null:
		return false
	var inv := weapon_r.global_transform.affine_inverse()
	var mis: Array = weapon_r.find_children("*", "MeshInstance3D", true, false)
	if weapon_r is MeshInstance3D:
		mis.append(weapon_r)
	var pts := PackedVector3Array()
	for mi in mis:
		var mm: Mesh = (mi as MeshInstance3D).mesh
		if mm == null:
			continue
		var xf: Transform3D = inv * (mi as MeshInstance3D).global_transform
		for si in mm.get_surface_count():
			var vs: PackedVector3Array = mm.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			var step := maxi(1, vs.size() / 3000)
			for k in range(0, vs.size(), step):
				pts.append(xf * vs[k])
	if pts.size() < 4:
		return false
	var bb := AABB(pts[0], Vector3.ZERO)
	for q in pts:
		bb = bb.expand(q)
	var ia := bb.size.max_axis_index()
	var c := bb.get_center()
	var ax := Vector3.ZERO
	ax[ia] = bb.size[ia] * 0.5
	var a := c - ax
	var b := c + ax
	# la punta es el extremo con mas volumen (hoja, penacho); el otro es el regaton
	var ra := 0.0
	var rb := 0.0
	var L := bb.size[ia]
	for q in pts:
		var sq := q[ia] - a[ia]
		var rq := Vector2(q[(ia + 1) % 3] - c[(ia + 1) % 3], q[(ia + 2) % 3] - c[(ia + 2) % 3]).length()
		if sq < L * 0.3:
			ra = maxf(ra, rq)
		elif sq > L * 0.7:
			rb = maxf(rb, rq)
	var punta := b if rb >= ra else a
	var cola := a if rb >= ra else b
	_lz_base = weapon_r.transform
	var hb := ba.global_transform.affine_inverse() * weapon_r.global_transform
	_lz_ax = [hb, cola, punta, ba.global_transform.affine_inverse() * weapon_r.get_parent().global_transform]
	return true


## En las estocadas la lanza gira en la mano para que la punta mire al frente
func _giro_lanza(dt: float) -> void:
	var on: bool = _wkind.begins_with("lanza") and cur in LANZA_GIRO
	_lg_w = move_toward(_lg_w, 1.0 if on else 0.0, dt * 6.0)
	if not _lz_prep():
		return
	var rel0: Transform3D = _lz_ax[0]
	_lz_rel = rel0
	if _lg_w <= 0.0:
		if weapon_r.transform != _lz_base:
			weapon_r.transform = _lz_base
		return
	var hx := skel.global_transform * skel.get_bone_global_pose(_lz_b[0])
	var wx: Transform3D = hx * rel0
	var cola: Vector3 = wx * (_lz_ax[1] as Vector3)
	var punta: Vector3 = wx * (_lz_ax[2] as Vector3)
	var u := (punta - cola).normalized()
	var p := cola + u * (hx.origin - cola).dot(u)
	var fw := global_transform.basis.z.normalized()
	var want := (fw - Vector3.UP * 0.12).normalized()
	var q := Quaternion(u, want)
	q = Quaternion.IDENTITY.slerp(q, _lg_w)
	var R := Transform3D(Basis(q), p - Basis(q) * p)
	_lz_rel = hx.affine_inverse() * R * wx
	weapon_r.transform = (_lz_ax[3] as Transform3D).affine_inverse() * _lz_rel


## En los ataques a dos manos con lanza la mano izquierda va al asta
func _mano_lanza(dt: float) -> void:
	var on: bool = ((_wkind.begins_with("lanza") and cur in DOS_MANOS) or (_loco_dos and (cur in LOCO_MOV or cur in DOS_MANOS))) and weapon_r != null and is_instance_valid(weapon_r)
	_lz_w = move_toward(_lz_w, 1.0 if on else 0.0, dt * 8.0)
	if _lz_w <= 0.0 or not _lz_prep():
		return
	if not _wkind.begins_with("lanza") and _mano_blender():
		return
	var hx := skel.global_transform * skel.get_bone_global_pose(_lz_b[0])
	var wx: Transform3D = hx * _lz_rel
	var a: Vector3 = wx * (_lz_ax[1] as Vector3)
	var b: Vector3 = wx * (_lz_ax[2] as Vector3)
	var rh := hx.origin
	var lh := _bw(_lz_b[3])
	var ab := b - a
	var L := ab.length()
	if L < 0.3:
		return
	var u := ab / L
	var sr := (rh - a).dot(u)
	var sl := (_hueco(lh) - a).dot(u)
	# punto del asta mas cerca de la mano izquierda, separado de la derecha entre 25 y 60 cm
	var dd := sl - sr
	var sg := signf(dd) if absf(dd) > 0.01 else (1.0 if sr < L * 0.5 else -1.0)
	# si de ese lado no queda mango, la mano va del otro lado
	if (L - sr if sg > 0.0 else sr) < 0.22:
		sg = -sg
	var off := clampf(absf(dd), 0.25, 0.6) * sg
	var st := clampf(sr + off, 0.05, L - 0.05)
	var T := a + u * st
	# sin girar la muneca: se mueve la mano para que el asta quede en el hueco de los dedos
	for it in 2:
		var w0 := _bw(_lz_b[3])
		var hq := _hueco(w0) - w0
		_limb_ik(_lz_b[1], _lz_b[2], _lz_b[3], lh.lerp(T - hq, _lz_w))


var _lz_dedos := []
static var _mizq = null


## Mano izquierda donde estaba en Blender respecto a la derecha (el agarre que hicimos), con su giro
func _mano_blender() -> bool:
	if _mizq == null:
		_mizq = {}
		if FileAccess.file_exists("res://assets/models/mano_izq.json"):
			var j = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/mano_izq.json"))
			if j is Dictionary:
				for k in j:
					var a: Array = j[k]["rl"]
					_mizq["race_" + str(k)] = Transform3D(Basis(Vector3(a[0][0], a[1][0], a[2][0]), Vector3(a[0][1], a[1][1], a[2][1]), Vector3(a[0][2], a[1][2], a[2][2])), Vector3(a[0][3], a[1][3], a[2][3]))
	if not _mizq.has(kind):
		return false
	var rel: Transform3D = _mizq[kind]
	var hk := skel.get_bone_global_pose(_lz_b[0])
	var tk := hk * rel
	var lh := _bw(_lz_b[3])
	var T := skel.global_transform * tk.origin
	# si el brazo no llega, la mano se desliza por el mango hasta donde alcanza
	var hom := _bw(_lz_b[1])
	var reach := hom.distance_to(_bw(_lz_b[2])) + _bw(_lz_b[2]).distance_to(lh) - 0.01
	if OS.get_environment("DBG") != "": print("REACH ", hom.distance_to(T), " ", reach)
	if hom.distance_to(T) > reach and not _lz_ax.is_empty():
		var wx: Transform3D = skel.global_transform * hk * _lz_rel
		var u: Vector3 = (wx * (_lz_ax[2] as Vector3) - wx * (_lz_ax[1] as Vector3)).normalized()
		var best := T
		var bd := INF
		for i in range(-30, 31):
			var c := T + u * (i * 0.02)
			var dd := absf(hom.distance_to(c) - reach * 0.97)
			if hom.distance_to(c) <= reach and absf(i) < bd:
				bd = absf(i)
				best = c
		T = best
	_limb_ik(_lz_b[1], _lz_b[2], _lz_b[3], lh.lerp(T, _lz_w))
	var par := skel.get_bone_parent(_lz_b[3])
	var pb := skel.get_bone_global_pose(par).basis.orthonormalized() if par >= 0 else Basis()
	var want := (pb.inverse() * tk.basis.orthonormalized()).get_rotation_quaternion()
	var curq := skel.get_bone_pose_rotation(_lz_b[3])
	skel.set_bone_pose_rotation(_lz_b[3], curq.slerp(want, _lz_w))
	return true


## centro del puno cerrado (donde va el asta)
func _hueco(muneca: Vector3) -> Vector3:
	if _lz_dedos.is_empty():
		return muneca
	var c := Vector3.ZERO
	for bi in _lz_dedos:
		c += _bw(bi)
	return c / float(_lz_dedos.size())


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
	if n == "block" and _blq:
		n = "blq/block"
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
	if n == "block" and _blq:
		n = "blq/block"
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


# ---------------- bloqueo propio de orcos, duendes, ogros y jefes ----------------
# El bloqueo comun viene de un humano y en estos cuerpos cruza los brazos frente a la cara.
# Aqui se calcula uno a la medida de cada cuerpo: el arma se pone de frente para parar
# el golpe (hacha y espada en horizontal, lanza en diagonal, arco vertical delante),
# los codos abajo y afuera, y la cabeza mirando al frente como en reposo.
var _blq := false
static var _blq_cache := {}
var _blq_mano_izq := {}


func bloqueo_propio(tipo: String) -> void:
	if skel == null or player == null or not player.has_animation("idle"):
		return
	# el lanzador traia su propio bloqueo con los puños sobre la cabeza: se reemplaza por la guardia de puños
	if _own_block and tipo != "punos":
		return
	var key := kind + "|" + tipo
	if not _blq_cache.has(key):
		_blq_cache[key] = _hacer_bloqueo(tipo)
	var a: Animation = _blq_cache[key]
	if a == null:
		return
	if player.has_animation_library("blq"):
		player.remove_animation_library("blq")
	var lib := AnimationLibrary.new()
	lib.add_animation("block", a)
	player.add_animation_library("blq", lib)
	_blq = true
	if _bl_arma or _blg.has(kind):
		return
	if tipo != "arco" and not _marco_mano("Right").is_empty() and not _ref_agarre().is_empty():
		_arma_como_humano()
		var dh := _dedos_humanos("Right")
		for bi in dh:
			_grip_bones[bi] = dh[bi]
		return
	# manos donde la tabla de agarre humana no calza (dedos abiertos en garra): se cierran sobre el mango
	for sd in ["Right", "Left"]:
		var hb := _bone(sd + "Hand")
		if hb < 0 or not _grip_solve(sd).is_empty():
			continue
		var w: Node3D = weapon_r if sd == "Right" else weapon_l
		if w == null or not is_instance_valid(w):
			continue
		var dd := _cerrar_dedos(sd, hb, _grip_xf(hb, sd).origin)
		for bi in dd:
			_grip_bones[bi] = dd[bi]


## Agarre de una mano (el mismo que usa el juego para sostener armas, sacado de la mano humana):
## punto de agarre, eje del mango y orientacion en el espacio de la mano, y cierre de dedos.
func _agarre(sd: String) -> Dictionary:
	var hb := _bone(sd + "Hand")
	if hb < 0:
		return {}
	var xf := _grip_xf(hb, sd)
	var d := {}
	var gs := _grip_solve(sd)
	if not gs.is_empty():
		d = (gs["d"] as Dictionary).duplicate()
	else:
		d = _cerrar_dedos(sd, hb, xf.origin)
	return {"gp": xf.origin, "tl": xf.basis.z.normalized(), "yl": xf.basis.y.normalized(), "d": d}


## Dedos cerrados alrededor del mango para manos donde no sirve el calculo fino:
## cada falange gira hacia la palma (hacia el punto de agarre) segun su propio eje.
func _cerrar_dedos(sd: String, hb: int, gp: Vector3, palma_mundo := Vector3.ZERO) -> Dictionary:
	var d := {}
	var gH := skel.get_bone_global_rest(hb)
	var palma := (gH.basis * gp).normalized() if palma_mundo == Vector3.ZERO else palma_mundo.normalized()
	var ang := {1: 0.95, 2: 1.15, 3: 0.85}
	for f in ["Index", "Middle", "Ring", "Pinky", "Thumb"]:
		for i in [1, 2, 3]:
			var b := _bone(sd + "Hand" + f + str(i))
			if b < 0:
				continue
			var g := skel.get_bone_global_rest(b)
			var hijo := _bone(sd + "Hand" + f + str(i + 1))
			var t: Vector3
			if hijo >= 0:
				t = skel.get_bone_global_rest(hijo).origin - g.origin
			else:
				# sin hueso siguiente: el dedo sigue la direccion que trae desde su padre
				t = g.origin - skel.get_bone_global_rest(skel.get_bone_parent(b)).origin
			if t.length() < 1e-6:
				continue
			var k := t.normalized().cross(palma)
			if k.length() < 1e-4:
				continue
			var kl := (g.basis.orthonormalized().inverse() * k.normalized()).normalized()
			var a: float = ang[i] * (0.6 if f == "Thumb" else 1.0)
			# dedo de un solo hueso (toda la mano en uno): se dobla lo que doblarian sus tres falanges
			if i == 1 and hijo < 0:
				a = 2.2
			d[b] = Quaternion(kl, a)
	return d


func _pose_idle() -> Dictionary:
	# poses locales del primer cuadro de idle (o reposo si el hueso no esta animado)
	var idle := player.get_animation("idle")
	var sp := str(player.get_node(player.root_node).get_path_to(skel))
	var L := {}
	for i in skel.get_bone_count():
		var r := skel.get_bone_rest(i)
		var q := r.basis.get_rotation_quaternion()
		var o := r.origin
		var path := NodePath(sp + ":" + skel.get_bone_name(i))
		var tr := idle.find_track(path, Animation.TYPE_ROTATION_3D)
		if tr >= 0 and idle.track_get_key_count(tr) > 0:
			q = idle.track_get_key_value(tr, 0)
		var tp := idle.find_track(path, Animation.TYPE_POSITION_3D)
		if tp >= 0 and idle.track_get_key_count(tp) > 0:
			o = idle.track_get_key_value(tp, 0)
		L[i] = {"q": q, "o": o, "s": r.basis.get_scale()}
	return {"L": L, "sp": sp}


func _glob(L: Dictionary, i: int, memo: Dictionary) -> Transform3D:
	if memo.has(i):
		return memo[i]
	var l: Dictionary = L[i]
	var t := Transform3D(Basis(l["q"]).scaled(l["s"]), l["o"])
	var p := skel.get_bone_parent(i)
	if p >= 0:
		t = _glob(L, p, memo) * t
	memo[i] = t
	return t


## eje largo del arma en el espacio de la mano (de la empuñadura a la punta)
var _mango_pt := Vector3.ZERO


func _eje_arma(w: Node3D, hand_i: int) -> Vector3:
	if w == null or not is_instance_valid(w):
		return Vector3.ZERO
	var ba := w
	while ba and not (ba is BoneAttachment3D):
		ba = ba.get_parent() as Node3D
	if ba == null:
		return Vector3.ZERO
	var pts := []
	var mallas: Array = w.find_children("*", "MeshInstance3D", true, false)
	if w is MeshInstance3D:
		mallas.append(w)
	for mi in mallas:
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var t := SiegeCrowd._rel(m, ba)
		for si in m.mesh.get_surface_count():
			var vs: PackedVector3Array = m.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
			var paso := maxi(1, vs.size() / 400)
			for vi in range(0, vs.size(), paso):
				pts.append(t * vs[vi])
	if pts.size() < 2:
		return Vector3.ZERO
	# eje principal de la nube de puntos (el largo del mango); apunta al extremo mas lejano de la mano
	var c := Vector3.ZERO
	for p in pts:
		c += p
	c /= pts.size()
	var xx := 0.0; var yy := 0.0; var zz := 0.0; var xy := 0.0; var xz := 0.0; var yz := 0.0
	for p in pts:
		var q: Vector3 = p - c
		xx += q.x * q.x; yy += q.y * q.y; zz += q.z * q.z; xy += q.x * q.y; xz += q.x * q.z; yz += q.y * q.z
	var d := Vector3(1, 1, 1).normalized()
	for it in 40:
		d = Vector3(xx * d.x + xy * d.y + xz * d.z, xy * d.x + yy * d.y + yz * d.z, xz * d.x + yz * d.y + zz * d.z).normalized()
	var lo := 0.0
	var hi := 0.0
	for p in pts:
		var s2: float = (p as Vector3).dot(d)
		lo = minf(lo, s2)
		hi = maxf(hi, s2)
	if -lo > hi:
		d = -d
	# punto del mango: centro de la parte del arma mas cercana a la mano (sin la cabeza del arma)
	var mn := INF
	var mx := -INF
	for p in pts:
		mn = minf(mn, (p as Vector3).dot(d))
		mx = maxf(mx, (p as Vector3).dot(d))
	var acc := Vector3.ZERO
	var nn := 0
	for p in pts:
		var s3: float = (p as Vector3).dot(d)
		if s3 >= mn + (mx - mn) * 0.05 and s3 <= mn + (mx - mn) * 0.35:
			acc += p
			nn += 1
	_mango_pt = acc / nn if nn > 0 else c
	# en el espacio local de la mano; se pasa a la base del hueso sin escala
	return d


func _hacer_bloqueo(tipo: String) -> Animation:
	var PI_ := _pose_idle()
	var L: Dictionary = PI_["L"]
	var sp: String = PI_["sp"]
	var memo := {}
	var B := {}
	for k in ["Hips", "Spine2", "Neck", "Head", "LeftShoulder", "LeftArm", "LeftForeArm", "LeftHand", "RightShoulder", "RightArm", "RightForeArm", "RightHand"]:
		B[k] = _bone(k)
		if int(B[k]) < 0:
			return null
	var G := func(i): return _glob(L, i, memo)
	# ejes del modelo en el espacio del esqueleto
	var rel: Transform3D = SiegeCrowd._rel(skel, self).affine_inverse()
	var F := (rel.basis * Vector3(0, 0, 1)).normalized()
	var U := (rel.basis * Vector3(0, 1, 0)).normalized()
	var R := (rel.basis * Vector3(-1, 0, 0)).normalized()
	var gC: Transform3D = G.call(B["Spine2"])
	var C := gC.origin
	var sR: Vector3 = (G.call(B["RightArm"]) as Transform3D).origin
	var sL: Vector3 = (G.call(B["LeftArm"]) as Transform3D).origin
	var sw := sR.distance_to(sL)
	var la := sR.distance_to((G.call(B["RightForeArm"]) as Transform3D).origin) + (G.call(B["RightForeArm"]) as Transform3D).origin.distance_to((G.call(B["RightHand"]) as Transform3D).origin)
	var alto := (G.call(B["Head"]) as Transform3D).origin.distance_to(C)
	# objetivos de las manos y direccion del arma
	var TR: Vector3
	var TL: Vector3
	var D: Vector3
	var mano_arma := "Right"
	if tipo == "punos":
		return _bloqueo_punos(C, F, U, R, sw, la, L, sp, B)
	if tipo == "lanza":
		D = (-R * 0.75 + U * 0.66).normalized()
		TR = C + F * la * 0.75 + R * sw * 0.3 - U * alto * 0.1
		TL = TR + D * sw * 0.95
	elif tipo == "arco":
		mano_arma = "Left"
		D = U
		TL = C + F * la * 0.78 + U * alto * 0.35 - R * sw * 0.12
		TR = TL + R * sw * 0.35 - F * la * 0.18 - U * alto * 0.2
	else:
		D = (-R + U * 0.12).normalized()
		TR = C + F * la * 0.85 + U * alto * 0.5 + R * sw * 0.42
		TL = TR - R * sw * 0.85
	if tipo != "arco":
		var nuevo := _bloqueo_humano(tipo, C, F, U, R, sw, la, alto, L, sp)
		if nuevo != null:
			return nuevo
	var w: Node3D = weapon_r if mano_arma == "Right" else weapon_l
	if tipo == "arco" and not _grip_solve("Left").is_empty():
		pass
	var eje := _eje_arma(w, B[mano_arma + "Hand"])
	var out := {}
	var gsR := _agarre("Right")
	var gsL := _agarre("Left")
	var LB := Basis()
	var usarLB := false
	var dedos := {}
	for lado in ["Right", "Left"]:
		var T: Vector3 = TR if lado == "Right" else TL
		if lado == "Left" and usarLB:
			# la muñeca va donde la palma izquierda quede sobre el mango
			T = _blq_mano_izq["T"]
			LB = _blq_mano_izq["B"]
		var iA: int = B[lado + "Arm"]
		var iF: int = B[lado + "ForeArm"]
		var iH: int = B[lado + "Hand"]
		var gA: Transform3D = G.call(iA)
		var gF: Transform3D = G.call(iF)
		var gH: Transform3D = G.call(iH)
		var gP: Transform3D = G.call(skel.get_bone_parent(iA))
		var S := gA.origin
		var a := S.distance_to(gF.origin)
		var b := gF.origin.distance_to(gH.origin)
		var d := S.distance_to(T)
		if d > (a + b) * 0.97:
			T = S + (T - S).normalized() * (a + b) * 0.97
			d = (a + b) * 0.97
		var fuera := R if lado == "Right" else -R
		var polo := (-U * 0.8 + fuera * 0.7 - F * 0.2).normalized()
		var dd := (T - S) / d
		var n := (polo - dd * polo.dot(dd)).normalized()
		var ca := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
		var E := S + dd * a * ca + n * a * sqrt(1.0 - ca * ca)
		# brazo
		var rA := Quaternion((gF.origin - S).normalized(), (E - S).normalized())
		var bA := Basis(rA) * gA.basis.orthonormalized()
		var gA2 := Transform3D(bA.scaled(gA.basis.get_scale()), S)
		# antebrazo
		var lF: Dictionary = L[iF]
		var gF1 := gA2 * Transform3D(Basis(lF["q"]).scaled(lF["s"]), lF["o"])
		var lH: Dictionary = L[iH]
		var hand_from: Vector3 = (gF1 * (lH["o"] as Vector3)) - gF1.origin
		var rF := Quaternion(hand_from.normalized(), (T - gF1.origin).normalized())
		var bF := Basis(rF) * gF1.basis.orthonormalized()
		var gF2 := Transform3D(bF.scaled(gF1.basis.get_scale()), gF1.origin)
		# mano: el arma apunta hacia D
		var gH1 := gF2 * Transform3D(Basis(lH["q"]).scaled(lH["s"]), lH["o"])
		var bH := gH1.basis.orthonormalized()
		if lado == mano_arma and eje.length() > 0.1:
			var actual := (bH * eje).normalized()
			if actual.dot(D) < -0.8:
				# casi opuesto: primero media vuelta para que el giro no quede indefinido
				bH = Basis(F, PI) * bH
				actual = (bH * eje).normalized()
			bH = Basis(Quaternion(actual, D)) * bH
			# mano izquierda: mismo agarre que la derecha (referencia del humano), mas adelante en el mango
			if lado == "Right" and tipo != "arco" and not gsR.is_empty() and not gsL.is_empty():
				var hs := gH1.basis.get_scale()
				var gR := Transform3D(bH.scaled(hs), gH1.origin)
				var pR: Vector3 = gR * (gsR["gp"] as Vector3)
				var Sx: Vector3 = (bH * (gsR["tl"] as Vector3)).normalized()
				var Yt: Vector3 = bH * (gsR["yl"] as Vector3)
				var dist := sw * 0.85
				if tipo == "lanza":
					# la mano de atras va mas abajo en el asta
					dist = -sw * 0.9
				elif tipo == "espada":
					dist = -alto * 0.07
				var tl: Vector3 = (gsL["tl"] as Vector3).normalized()
				var yl: Vector3 = gsL["yl"]
				yl = (yl - tl * yl.dot(tl)).normalized()
				Yt = (Yt - Sx * Yt.dot(Sx)).normalized()
				var src := Basis(tl, yl, tl.cross(yl))
				var dst := Basis(Sx, Yt, Sx.cross(Yt))
				var lb := dst * src.inverse()
				var iHL: int = B["LeftHand"]
				var hsL := (G.call(iHL) as Transform3D).basis.get_scale()
				# la mano izquierda se acerca por el mango hasta donde el brazo alcanza
				var hombro: Vector3 = (G.call(B["LeftArm"]) as Transform3D).origin
				var alcance: float = hombro.distance_to((G.call(B["LeftForeArm"]) as Transform3D).origin) + (G.call(B["LeftForeArm"]) as Transform3D).origin.distance_to((G.call(iHL) as Transform3D).origin)
				var origen := Vector3.ZERO
				for paso in 12:
					var pL: Vector3 = pR + D * dist * (1.0 - paso / 14.0)
					origen = pL - lb.scaled(hsL) * (gsL["gp"] as Vector3)
					if origen.distance_to(hombro) < alcance * 0.93:
						break
				_blq_mano_izq = {"T": origen, "B": lb}
				usarLB = true
			if lado == "Right" and not gsR.is_empty():
				dedos.merge(gsR["d"])
		elif lado == "Left" and usarLB:
			bH = LB
			dedos.merge(gsL["d"])
		elif lado != mano_arma:
			# la otra mano mira hacia el arma
			var dedo := (bH * Vector3(0, 1, 0)).normalized()
			bH = Basis(Quaternion(dedo, (dedo + F * 0.6).normalized())) * bH
		out[iA] = (gP.basis.orthonormalized().inverse() * bA).get_rotation_quaternion()
		out[iF] = (bA.inverse() * bF).get_rotation_quaternion()
		out[iH] = (bF.inverse() * bH).get_rotation_quaternion()
	return _anim_blq(out, L, sp, B, dedos)


## Guardia a puños (ogro lanzador): antebrazos levantados delante del pecho y la cara, cubriendo el cuerpo.
## Se mide con el ancho de hombros, no con el hueso de la cabeza.
func _bloqueo_punos(C: Vector3, F: Vector3, U: Vector3, R: Vector3, sw: float, la: float, L: Dictionary, sp: String, B: Dictionary) -> Animation:
	var memo := {}
	var out := {}
	var Df := (U * 0.8 + F * 0.3).normalized()
	for lado in ["Right", "Left"]:
		var sg := 1.0 if lado == "Right" else -1.0
		var iF: int = B[lado + "ForeArm"]
		var iH: int = B[lado + "Hand"]
		var gF: Transform3D = _glob(L, iF, memo)
		var gH: Transform3D = _glob(L, iH, memo)
		var od := (gH.origin - gF.origin).normalized()
		var bH := Basis(Quaternion(od, Df)) * gH.basis.orthonormalized()
		var hp: Vector3 = (_glob(L, B["Hips"], memo) as Transform3D).origin
		var T := hp.lerp(C, 0.7) + F * la * 0.55 + R * sg * sw * 0.22
		var r := _ik_brazo(L, memo, lado, T, (-U * 0.7 + R * sg * 0.6 + F * 0.2).normalized(), bH)
		for k in r:
			if k is int:
				out[k] = r[k]
	return _anim_blq(out, L, sp, B, {})


func _anim_blq(out: Dictionary, L: Dictionary, sp: String, B: Dictionary, dedos: Dictionary) -> Animation:
	# animacion: pose de bloqueo sostenida, con un pequeño empuje al recibir el golpe (0.3 a 0.48)
	var an := Animation.new()
	an.length = 0.6
	for i in skel.get_bone_count():
		var path := NodePath(sp + ":" + skel.get_bone_name(i))
		var t := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(t, path)
		var q: Quaternion = out.get(i, L[i]["q"])
		if dedos.has(i) and not out.has(i):
			q = skel.get_bone_rest(i).basis.get_rotation_quaternion() * (dedos[i] as Quaternion)
		var qe := q
		if out.has(i) and (i == B["RightArm"] or i == B["LeftArm"]):
			# al recibir el golpe los brazos ceden un poco hacia el cuerpo
			qe = q.slerp(L[i]["q"], 0.12)
		an.rotation_track_insert_key(t, 0.0, q)
		an.rotation_track_insert_key(t, 0.3, q)
		an.rotation_track_insert_key(t, 0.4, qe)
		an.rotation_track_insert_key(t, 0.6, q)
		if i == B["Hips"]:
			var tp := an.add_track(Animation.TYPE_POSITION_3D)
			an.track_set_path(tp, path)
			an.position_track_insert_key(tp, 0.0, L[i]["o"])
	return an



# ---------------- agarre a dos manos copiado del humano ----------------
static var _ref_ag := {}


static func _ref_agarre() -> Dictionary:
	if _ref_ag.is_empty() and FileAccess.file_exists("res://assets/models/c2/agarre_humano.json"):
		_ref_ag = JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/c2/agarre_humano.json"))
	return _ref_ag


static func _tf(a: Array, s: float) -> Transform3D:
	return Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]) * s)


## Marco anatomico de la mano (dedos, costado del indice al meñique, palma) en reposo
var _marco_cache := {}


func _marco_mano(sd: String) -> Dictionary:
	if _marco_cache.has(sd):
		return _marco_cache[sd]
	var r := _marco_mano_calc(sd)
	_marco_cache[sd] = r
	return r


## vertices de la malla que mueve sobre todo este hueso (en reposo, espacio del esqueleto)
func _verts_hueso(hb: int) -> Array:
	var pts := []
	for mi in find_children("*", "MeshInstance3D", true, false):
		var mm := mi as MeshInstance3D
		if mm.skin == null or mm.mesh == null:
			continue
		var t: Transform3D = SiegeCrowd._rel(mm, skel)
		var mapa := {}
		for bi in mm.skin.get_bind_count():
			var bn := mm.skin.get_bind_name(bi)
			mapa[bi] = skel.find_bone(bn) if bn != "" else mm.skin.get_bind_bone(bi)
		for si in mm.mesh.get_surface_count():
			var a := mm.mesh.surface_get_arrays(si)
			var vs: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			if a[Mesh.ARRAY_BONES] == null or vs.size() == 0:
				continue
			var bs: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var ws: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var nb: int = bs.size() / vs.size()
			for vi in vs.size():
				var best := -1
				var bw := 0.0
				for j in nb:
					if ws[vi * nb + j] > bw:
						bw = ws[vi * nb + j]
						best = bs[vi * nb + j]
				if int(mapa.get(best, -1)) == hb:
					pts.append(t * vs[vi])
	return pts


## manos sin huesos de dedos: el marco sale de la forma de la malla de la mano
func _marco_malla(sd: String, h: int) -> Dictionary:
	var pts := _verts_hueso(h)
	var dedos := []
	for i in [1, 2, 3]:
		var bm := _bone(sd + "HandMiddle" + str(i))
		if bm >= 0:
			dedos.append_array(_verts_hueso(bm))
	pts.append_array(dedos)
	if pts.size() < 10:
		return {}
	var gh := skel.get_bone_global_rest(h)
	var o := gh.origin
	var c := Vector3.ZERO
	for p in pts:
		c += p
	c /= pts.size()
	# dedos: la parte de la malla mas alejada de la muñeca, siguiendo el antebrazo
	var ax := (o - skel.get_bone_global_rest(skel.get_bone_parent(h)).origin).normalized()
	var mxp := 0.0
	for p in pts:
		mxp = maxf(mxp, ((p as Vector3) - o).dot(ax))
	var cd := Vector3.ZERO
	var nd := 0
	for p in pts:
		if ((p as Vector3) - o).dot(ax) > mxp * 0.45:
			cd += p
			nd += 1
	if nd > 0:
		c = cd / nd
	var f := (c - o).normalized()
	var largo := maxf(mxp, 0.02)
	# ancho de la mano: donde estan los nudillos, los cuatro dedos uno al lado del otro
	var lat := Vector3(0, 0, 1)
	lat = (lat - f * lat.dot(f)).normalized()
	var pmx := 0.0
	for p in pts:
		pmx = maxf(pmx, ((p as Vector3) - o).dot(f))
	var nud := []
	for p in pts:
		var q0: float = ((p as Vector3) - o).dot(f) / maxf(pmx, 1e-5)
		if q0 > 0.5 and q0 < 0.75:
			nud.append(p)
	if nud.size() > 10:
		var cn := Vector3.ZERO
		for p in nud:
			cn += p
		cn /= nud.size()
		var v := lat
		for it in 40:
			var acc := Vector3.ZERO
			for p in nud:
				var q: Vector3 = (p as Vector3) - cn
				q -= f * q.dot(f)
				acc += q * q.dot(v)
			v = (acc - f * acc.dot(f)).normalized()
		lat = v
	# en reposo la palma mira hacia abajo (brazos en T) o hacia el cuerpo (brazos caidos)
	var n := f.cross(lat).normalized()
	var adentro := Vector3(-signf(o.x), 0, 0)
	var lado := (Vector3.DOWN + adentro).dot(n)
	# mejor aun: los dedos en reposo ya se curvan un poco hacia la palma
	var pf := []
	for p in pts:
		pf.append(((p as Vector3) - o).dot(f))
	var cmx: float = pf.max()
	var ck := Vector3.ZERO
	var ct := Vector3.ZERO
	var nk := 0
	var nt := 0
	for i in pts.size():
		var q: float = pf[i] / maxf(cmx, 1e-5)
		if q > 0.45 and q < 0.65:
			ck += pts[i]
			nk += 1
		elif q > 0.85:
			ct += pts[i]
			nt += 1
	if nk > 3 and nt > 3:
		var dd: Vector3 = ct / nt - ck / nk
		dd -= f * dd.dot(f)
		if absf(dd.dot(n)) > 0.004:
			lado = dd.dot(n)
	if lado < 0.0:
		n = -n
	lat = n.cross(f).normalized() if sd == "Right" else f.cross(n).normalized()
	var B := Basis(f, lat, n)
	var grosor := 0.0
	for p in pts:
		grosor = maxf(grosor, absf(((p as Vector3) - c).dot(n)))
	var hl := largo * 0.45
	# el mango pasa por la palma, a la altura de la base de los dedos
	var puno := Vector3(largo * 0.5, 0.0, grosor * 0.9)
	return {"K": B.inverse() * gh.basis.orthonormalized(), "B": B, "o": o, "hl": hl, "g": gh, "puno": puno}


func _marco_mano_calc(sd: String) -> Dictionary:
	# las razas tienen 3, 4 o 5 dedos: se usa el primero y el ultimo que existan
	var h := _bone(sd + "Hand")
	var m := _bone(sd + "HandMiddle1")
	if h < 0:
		return {}
	var cadenas := 0
	for f9 in ["Index", "Middle", "Ring", "Pinky"]:
		if _bone(sd + "Hand" + f9 + "2") >= 0:
			cadenas += 1
	if m < 0 or (cadenas < 2 and _bone(sd + "HandThumb2") < 0):
		return _marco_malla(sd, h)
	var i := -1
	for f0 in ["Index", "Middle"]:
		i = _bone(sd + "Hand" + f0 + "1")
		if i >= 0:
			break
	var p := -1
	for f1 in ["Pinky", "Ring"]:
		p = _bone(sd + "Hand" + f1 + "1")
		if p >= 0:
			break
	var gh := skel.get_bone_global_rest(h)
	var f := (skel.get_bone_global_rest(m).origin - gh.origin)
	var hl := f.length()
	f = f.normalized()
	var lat: Vector3
	if i >= 0 and p >= 0 and i != p:
		lat = skel.get_bone_global_rest(i).origin - skel.get_bone_global_rest(p).origin
	else:
		# sin dedos de los costados: el pulgar marca el lado del indice
		var t := _bone(sd + "HandThumb1")
		lat = (skel.get_bone_global_rest(t).origin - gh.origin) if t >= 0 else gh.basis.x
	lat = (lat - f * lat.dot(f)).normalized()
	var n := f.cross(lat) if sd == "Right" else lat.cross(f)
	var B := Basis(f, lat, n)
	# relacion fija entre el marco anatomico y la base del hueso
	return {"K": B.inverse() * gh.basis.orthonormalized(), "B": B, "o": gh.origin, "hl": hl, "g": gh}


## dedos cerrados sobre el mango: cada falange gira hacia la palma segun el eje de su propio hueso
## (la tabla del humano no sirve tal cual en manos con otros ejes, como la del ogro)
func _dedos_humanos(sd: String) -> Dictionary:
	var mk := _marco_mano(sd)
	if mk.is_empty():
		return {}
	# lado de la palma: hacia donde ya se curvan los dedos en reposo y donde esta el pulgar
	var n: Vector3 = (mk["B"] as Basis).z
	var o: Vector3 = mk["o"]
	var vot := 0.0
	for f in ["Index", "Middle", "Ring", "Pinky"]:
		var b1 := _bone(sd + "Hand" + f + "1")
		var b3 := _bone(sd + "Hand" + f + "3")
		if b1 >= 0 and b3 >= 0:
			var fl: Vector3 = (mk["B"] as Basis).x
			var c := skel.get_bone_global_rest(b3).origin - skel.get_bone_global_rest(b1).origin
			vot += (c - fl * c.dot(fl)).dot(n) / maxf(c.length(), 1e-4)
	var t1 := _bone(sd + "HandThumb2")
	if t1 >= 0:
		var tv := skel.get_bone_global_rest(t1).origin - o
		vot += tv.dot(n) / maxf(tv.length(), 1e-4)
	if vot < 0.0:
		n = -n
	return _cerrar_dedos(sd, _bone(sd + "Hand"), Vector3.ZERO, n)


## centro del puño cerrado (donde pasa el mango), en el marco anatomico de la mano
func _puno(sd: String) -> Vector3:
	var mk := _marco_mano(sd)
	if mk.has("puno") and _bone(sd + "HandMiddle2") < 0:
		return mk["puno"]
	var d := _dedos_humanos(sd)
	var hb := _bone(sd + "Hand")
	var G := {hb: skel.get_bone_global_rest(hb)}
	var pts: Array[Vector3] = []
	for f in ["Index", "Middle", "Ring", "Pinky"]:
		for i in [1, 2, 3, 4]:
			var b := _bone(sd + "Hand" + f + str(i))
			if b < 0:
				break
			var par := skel.get_bone_parent(b)
			if not G.has(par):
				break
			var r := skel.get_bone_rest(b)
			if d.has(b):
				r.basis = r.basis * Basis(d[b] as Quaternion)
			G[b] = (G[par] as Transform3D) * r
			pts.append((G[b] as Transform3D).origin)
	if pts.is_empty():
		return Vector3.ZERO
	var c := Vector3.ZERO
	for q in pts:
		c += q
	c /= pts.size()
	return (mk["B"] as Basis).inverse() * (c - (mk["o"] as Vector3))


func _dedos_tabla_humana(sd: String) -> Dictionary:
	var ref := _ref_agarre()
	var d := {}
	if ref.is_empty():
		return d
	for k in ref["dedos"]:
		if not str(k).begins_with(sd):
			continue
		var b := _bone(str(k))
		if b >= 0:
			var q: Array = ref["dedos"][k]
			d[b] = Quaternion(q[0], q[1], q[2], q[3]).normalized()
	return d


## Coloca el arma en la palma derecha como la espada en la mano del humano
func _arma_como_humano() -> void:
	var ref := _ref_agarre()
	var mk := _marco_mano("Right")
	if ref.is_empty() or mk.is_empty() or weapon_r == null or not is_instance_valid(weapon_r):
		return
	var holder := weapon_r.get_parent() as Node3D
	if holder == null:
		return
	var hb := _bone("RightHand")
	var eje := _eje_arma(weapon_r, hb)
	if eje.length() < 0.1:
		return
	var mR := _tf(ref["mR"], mk["hl"])
	mR.origin = _puno("Right")
	var B: Basis = mk["B"]
	var gh: Transform3D = mk["g"]
	# eje y punto de agarre en el espacio del hueso de la mano
	var eje_obj := (gh.basis.inverse() * (B * mR.basis.x)).normalized()
	var punto := gh.affine_inverse() * ((mk["o"] as Vector3) + B * mR.origin)
	# el eje medido es del arma ya colocada: se gira el soporte para alinearlo
	var rot := Basis(Quaternion(eje, eje_obj))
	var gp_actual := holder.transform.origin
	holder.transform = Transform3D(rot * holder.transform.basis, punto + rot * (holder.transform.origin - gp_actual))
	# el eje del mango tiene que pasar por el centro del puño (no la cabeza del arma ni el origen del modelo)
	var pm := punto + rot * (_mango_pt - gp_actual)
	var e := pm - punto
	e -= eje_obj * e.dot(eje_obj)
	holder.transform.origin -= e


## brazo de dos huesos hasta T con el codo hacia "polo"; la mano termina con la base bH (mundo del esqueleto)
func _ik_brazo(L: Dictionary, memo: Dictionary, lado: String, T: Vector3, polo: Vector3, bH: Basis) -> Dictionary:
	var iA := _bone(lado + "Arm")
	var iF := _bone(lado + "ForeArm")
	var iH := _bone(lado + "Hand")
	var gA := _glob(L, iA, memo)
	var gF := _glob(L, iF, memo)
	var gH := _glob(L, iH, memo)
	var gP := _glob(L, skel.get_bone_parent(iA), memo)
	var S := gA.origin
	var a := S.distance_to(gF.origin)
	var b := gF.origin.distance_to(gH.origin)
	var d := S.distance_to(T)
	if d > (a + b) * 0.985:
		T = S + (T - S).normalized() * (a + b) * 0.985
		d = (a + b) * 0.985
	var dd := (T - S) / d
	var n := (polo - dd * polo.dot(dd)).normalized()
	var ca := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
	var E := S + dd * a * ca + n * a * sqrt(1.0 - ca * ca)
	var rA := Quaternion((gF.origin - S).normalized(), (E - S).normalized())
	var bA := Basis(rA) * gA.basis.orthonormalized()
	var gA2 := Transform3D(bA.scaled(gA.basis.get_scale()), S)
	var lF: Dictionary = L[iF]
	var gF1 := gA2 * Transform3D(Basis(lF["q"]).scaled(lF["s"]), lF["o"])
	var lH: Dictionary = L[iH]
	var hf: Vector3 = (gF1 * (lH["o"] as Vector3)) - gF1.origin
	var rF := Quaternion(hf.normalized(), (T - gF1.origin).normalized())
	var bF := Basis(rF) * gF1.basis.orthonormalized()
	return {iA: (gP.basis.orthonormalized().inverse() * bA).get_rotation_quaternion(), iF: (bA.inverse() * bF).get_rotation_quaternion(), iH: (bF.inverse() * bH.orthonormalized()).get_rotation_quaternion(), "alcanza": d < (a + b) * 0.98, "T": T}


## bloqueo con el agarre del humano: el arma queda en la palma derecha como la espada del humano
## y la mano izquierda toma el mango en la misma relacion que en tu guardia a dos manos
func _bloqueo_humano(tipo: String, C: Vector3, F: Vector3, U: Vector3, R: Vector3, sw: float, la: float, alto: float, L: Dictionary, sp: String, kc := 1.0) -> Animation:
	var ref := _ref_agarre()
	var kR := _marco_mano("Right")
	var kL := _marco_mano("Left")
	if ref.is_empty() or kR.is_empty() or kL.is_empty():
		return null
	var D: Vector3
	var g: Vector3
	var extra := 0.0
	if tipo == "lanza":
		D = (-R * 0.75 + U * 0.66).normalized()
		g = C + F * la * 0.75 + R * sw * 0.3 - U * alto * 0.1
		extra = -sw * 0.7
	elif tipo == "espada":
		D = (-R + U * 0.12).normalized()
		g = C + F * la * 0.85 + U * alto * 0.5 + R * sw * 0.15
	elif tipo == "diagonal":
		D = (-R * 0.72 + U * 0.69).normalized()
		g = C + F * la * 0.78 + R * sw * 0.26 - U * alto * 0.04
		extra = sw * 0.6
	else:
		D = (-R + U * 0.12).normalized()
		g = C + F * la * 0.85 + U * alto * 0.5 + R * sw * 0.42
		extra = sw * 0.55
	# brazos cortos: el arma se acerca al pecho hasta que las dos manos llegan al mango
	g = C + (g - C) * kc
	var u := F - D * F.dot(D)
	u = u.normalized()
	var W := Transform3D(Basis(D, u, D.cross(u)), g)
	var mR := _tf(ref["mR"], kR["hl"])
	mR.origin = _puno("Right")
	var mL := _tf(ref["mL"], kR["hl"])
	# la mano izquierda se corre para que su puño quede sobre el eje del mango
	var cL := mL.basis * _puno("Left")
	mL.origin = Vector3(mL.origin.x, -cL.y, -cL.z)
	var HR: Transform3D = W * mR.affine_inverse()
	var HL: Transform3D = W * mL
	var memo := {}
	var out := {}
	var rR := _ik_brazo(L, memo, "Right", HR.origin, (-U * 0.8 + R * 0.7 - F * 0.2).normalized(), HR.basis * (kR["K"] as Basis))
	for k in rR:
		if k is int:
			out[k] = rR[k]
	# mano izquierda: sobre el mango tal como quedo en la mano derecha (no donde se planeo)
	var L2 := {}
	for k in L:
		L2[k] = L[k]
	for k in rR:
		if k is int:
			var e: Dictionary = (L[k] as Dictionary).duplicate()
			e["q"] = rR[k]
			L2[k] = e
	var G := _glob(L2, _bone("RightHand"), {})
	var gh: Transform3D = kR["g"]
	var pR := gh.affine_inverse() * ((kR["o"] as Vector3) + (kR["B"] as Basis) * mR.origin)
	var dR := (gh.basis.inverse() * ((kR["B"] as Basis) * mR.basis.x)).normalized()
	var g2 := G * pR
	var D2 := (G.basis * dR).normalized()
	var u2 := (F - D2 * F.dot(D2)).normalized()
	HL = Transform3D(Basis(D2, u2, D2.cross(u2)), g2) * mL
	D = D2
	var rL := {}
	# se prueba primero con el corrimiento de su tipo y luego cada vez mas cerca del hombro,
	# siempre sobre el mango, hasta que el brazo alcanza
	var cands := [extra]
	for j in range(1, 120):
		cands.append(extra + j * 0.025)
		cands.append(extra - j * 0.025)
	for t in cands:
		var T: Vector3 = HL.origin + D * float(t)
		rL = _ik_brazo(L, memo, "Left", T, (-U * 0.8 - R * 0.7 - F * 0.2).normalized(), HL.basis * (kL["K"] as Basis))
		if rL["alcanza"]:
			break
	if not rL["alcanza"] and kc > 0.45:
		return _bloqueo_humano(tipo, C, F, U, R, sw, la, alto, L, sp, kc - 0.1)
	for k in rL:
		if k is int:
			out[k] = rL[k]
	var dedos := _dedos_humanos("Right")
	dedos.merge(_dedos_humanos("Left"))
	var an := Animation.new()
	an.length = 0.6
	var brazos := [_bone("RightArm"), _bone("LeftArm")]
	for i in skel.get_bone_count():
		var path := NodePath(sp + ":" + skel.get_bone_name(i))
		var t := an.add_track(Animation.TYPE_ROTATION_3D)
		an.track_set_path(t, path)
		var q: Quaternion = out.get(i, L[i]["q"])
		if dedos.has(i):
			q = skel.get_bone_rest(i).basis.get_rotation_quaternion() * (dedos[i] as Quaternion)
		var qe := q.slerp(L[i]["q"], 0.12) if i in brazos else q
		an.rotation_track_insert_key(t, 0.0, q)
		an.rotation_track_insert_key(t, 0.3, q)
		an.rotation_track_insert_key(t, 0.4, qe)
		an.rotation_track_insert_key(t, 0.6, q)
		if i == _bone("Hips"):
			var tp := an.add_track(Animation.TYPE_POSITION_3D)
			an.track_set_path(tp, path)
			an.position_track_insert_key(tp, 0.0, L[i]["o"])
	return an


## Datos hechos en Blender para este modelo: agarre de los dedos y clips propios (b_*)
func _leer_blender(own: AnimationPlayer, lib: AnimationLibrary, sp: String) -> void:
	var base := str(model.get_path_to(own.get_node(own.root_node)))
	var dedo := func(bn: String) -> bool:
		var n := AnimRetarget.norm(bn)
		return n.contains("HandIndex") or n.contains("HandMiddle") or n.contains("HandRing") or n.contains("HandPinky") or n.contains("HandThumb")
	if own.has_animation("b_agarre") and not _blg.has(kind):
		var a: Animation = own.get_animation("b_agarre")
		var d := {"Right": {}, "Left": {}}
		for t in a.get_track_count():
			if a.track_get_type(t) != Animation.TYPE_ROTATION_3D:
				continue
			var bn := str(a.track_get_path(t)).get_slice(":", 1)
			if bn == "" or not dedo.call(bn):
				continue
			var bi := skel.find_bone(bn)
			if bi < 0:
				continue
			var q: Quaternion = a.rotation_track_interpolate(t, 0.0)
			var rq := skel.get_bone_rest(bi).basis.get_rotation_quaternion()
			var sd := "Left" if AnimRetarget.norm(bn).begins_with("Left") else "Right"
			d[sd][bi] = (rq.inverse() * q).normalized()
		_blg[kind] = d
	for nm in own.get_animation_list():
		if not str(nm).begins_with("b_") or nm == "b_agarre":
			continue
		var src: Animation = own.get_animation(nm).duplicate()
		for t in src.get_track_count():
			var tp := str(src.track_get_path(t))
			if base != "." and base != "":
				src.track_set_path(t, NodePath(base + "/" + tp))
		src.loop_mode = Animation.LOOP_NONE
		var key := "mx_" + str(nm).substr(2)
		if lib.has_animation(key):
			lib.remove_animation(key)
		lib.add_animation(key, src)
	if own.has_animation("p_block"):
		_own_block = true


## Marca de Blender donde va el arma: nodo agarre_<lado>__<arma> colgado del hueso de la mano
func _marca() -> Dictionary:
	var f := _buscar_marca(model)
	if f == null:
		return {}
	var nm := str(f.name)
	var partes := nm.trim_prefix("agarre_").split("__")
	if partes.size() < 2:
		return {}
	return {"lado": partes[0], "arma": partes[1], "xf": f.transform}


func _buscar_marca(n: Node) -> Node3D:
	if n is Node3D and str(n.name).begins_with("agarre_"):
		return n
	for c in n.get_children():
		var r := _buscar_marca(c)
		if r:
			return r
	return null
