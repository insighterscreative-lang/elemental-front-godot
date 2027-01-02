class_name Combate2
extends Node3D

const SPD := 1.5
const VIDA := 450.0
const VIDA0 := 300.0
const EN_MAX := 100.0
const EN_REGEN := 5.0
const C_GOLPES := 10
const CCD := 22.0
const ULT_MAX := 100.0
const ULT_CARGA := 0.6     # la ulti carga mas lento (antes 1.0)
const ULT_DANO := 1.6      # la ulti hace 60% mas dano (antes 1.0)
const STUN_POST := 1.1
const ELEMS := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad"]
const NOM := {"rayo": "RAYO", "fuego": "FUEGO", "tierra": "TIERRA", "aire": "AIRE", "luz": "LUZ", "oscuridad": "OSCURIDAD"}
# combo de espada: [clip, golpes (s), area]
const A := [
	[["Aire_K_slash", [0.37]], ["Aire_K_slash_5", [0.33]], ["Aire_K_attack_4", [0.35]], ["Aire_K_slash_3", [0.35]]],
	[["Aire_K_attack_2", [0.38]], ["Aire_K_attack_3", [0.4]], ["Aire_K_slash_4", [0.32, 1.12]]],
	[["Aire_K_slash_2", [0.33, 0.9]], ["Aire_K_GS_high_spin_attack", [0.35, 0.65], true], ["Aire_K_GS_slide_attack", [0.27, 0.83]]],
	[["Aire_K_attack", [0.5], true], ["Aire_K_GS_jump_attack", [0.3, 0.87]]],
]
const RITMO := {"Aire_K_attack": {"w": 1.45, "r": 1.4}, "Aire_K_attack_2": {"r": 1.28}, "Aire_K_slash_4": {"g": 1.75}, "Aire_K_slash_2": {"g": 1.35}, "Aire_K_GS_jump_attack": {"g": 1.35}, "Aire_K_GS_slide_attack": {"g": 1.35}}
const DIF := {
	"facil": {"perf": 0.03, "rep": 0.1, "bloq": 0.28, "esq": 0.14, "hab": [4.5, 6.0], "lead": 0.1},
	"normal": {"perf": 0.08, "rep": 0.17, "bloq": 0.36, "esq": 0.2, "hab": [3.0, 4.0], "lead": 0.0},
	"dificil": {"perf": 0.13, "rep": 0.25, "bloq": 0.42, "esq": 0.24, "hab": [2.0, 3.0], "lead": -0.04},
}
const DASH := {
	"rayo": {"d": 6.0, "t": 0.22, "c": 0.22}, "fuego": {"d": 6.0, "t": 0.45, "c": 0.26}, "tierra": {"d": 6.5, "t": 0.5, "c": 0.3, "h": 1.8},
	"aire": {"d": 5.2, "t": 0.3, "c": 0.22, "h": 0.5}, "luz": {"d": 3.2, "t": 0.42, "c": 0.15}, "oscuridad": {"d": 5.6, "t": 0.42, "c": 0.3, "sombra": true},
}
## tocar el dash: voltereta en el piso, igual para todos los elementos
const DASH_RUEDA := {"d": 3.4, "t": 0.42, "c": 0.15}
const T_TOQUE := 0.16  # mas corto que esto es tocar; mas largo, mantener
const MEL := {"fuego": 1.26, "rayo": 1.32, "tierra": 1.12, "aire": 1.0, "luz": 0.78, "oscuridad": 0.9}
const MANT := {"fuego": 12.5, "rayo": 13.0, "oscuridad": 9.0, "aire": 10.5, "tierra": 7.5, "luz": 0.0}

var game
var modo := "duelo"
var dif := "normal"
var P: C2Luchador
var EN: Array = []
var t_now := 0.0
var hs := 0.0
var lento := 0.0
var sk := 0.0
var cam_punch := 0.0
var cuenta := 0.0
var cuenta_n := 0
var forc = null
var turno = null
var lock = null
var fijo := false
var cerca := false
var cam: Camera3D
var cam_yaw := PI
var demo_vista = null  # prueba grabada: [posicion, punto al que mira] de la camara
var cam_pitch := 0.12
var cam_lado := 1.0
var cam_mira = null
var cam_piv = null
var rmb := false
var lmb_q := 0.0
var rg_q := 0.0
var last_w := -9.0
var sprint := false
var RM := {}
var DUR := {}
var arena_r := 28.0
var obst: Array = []
var fin := false
var fin_t := 0.0
var hud: C2Hud
var habs: C2Habs
var ultis: C2Ultis
var MANT_V := {"fuego": 12.5, "rayo": 13.0, "oscuridad": 9.0, "aire": 10.5, "tierra": 7.5, "luz": 9.5}
var tags: Array = []
var _fx: Array = []
var ext: C2Puente
var AL: Array = []
## En linea (red.gd): red_ext es el luchador de otro jugador cuya accion se esta repitiendo
var red: C2Red = null
var red_ext = null


func start(g, el: String, riv: String, md := "duelo", dificultad := "normal", rivs: Array = [], alis: Array = []) -> void:
	game = g
	modo = md
	dif = dificultad
	var f := FileAccess.open("res://assets/models/c2/meta.json", FileAccess.READ)
	var j = JSON.parse_string(f.get_as_text())
	for c in j["clips"]:
		DUR[c[0]] = float(c[1])
	for k in j["rm"]:
		RM[k] = j["rm"][k]
	arena_r = maxf(8.0, float(Game.arena_r) - 1.3)
	if g and g.map and g.map.get("colliders") != null:
		for c in g.map.colliders:
			obst.append({"p": Vector3(c["x"], 0, c["z"]), "r": float(c["r"]) + 0.35})
	habs = C2UOsc.new(self)
	ultis = C2Ultis.new(self)
	Engine.set_meta("c2", true)
	if modo == "puente" and g and g.get("cam") != null:
		cam = g.cam
		g.cam.active = false
	else:
		cam = Camera3D.new()
		cam.fov = 62
		cam.near = 0.05
		cam.far = 1500.0
		add_child(cam)
	cam.current = true
	hud = C2Hud.new()
	add_child(hud)
	var c0 := Vector3.ZERO
	for i in 40:
		var libre := true
		for o in obst:
			if hd(o["p"], c0) < o["r"] + 4.5:
				libre = false
		if libre:
			break
		c0.z += 1.0
	P = _nuevo(el, true, false)
	P.position = c0 + Vector3(0, 0, 3)
	P.yaw = PI
	cam_yaw = PI
	if modo == "puente":
		var pp: Vector3 = g.player.global_position
		P.position = Vector3(pp.x, 0, pp.z)
		P.yaw = g.player.yaw
		cam_yaw = P.yaw
		hud.setup(self)
		ext = C2Puente.new(self)
		return
	var n := 3 if modo == "multitud" else maxi(1, rivs.size())
	for i in n:
		var re: String = str(rivs[i]) if i < rivs.size() and str(rivs[i]) in ELEMS else riv
		var e := _nuevo(re, false, re == el)
		var a := 0.0 if n == 1 else (i - (n - 1) * 0.5) * 1.1
		e.position = c0 + Vector3(sin(a) * 3.6, 0, 3.0 - cos(a) * 3.6 - 3.0)
		if not alis.is_empty() and n > 1:
			e.position = c0 + Vector3((i - (n - 1) * 0.5) * 2.4, 0, -3.0)
		e.yaw = 0.0
		if modo == "practica":
			e.pasivo = true
			e.inmortal = true
		EN.append(e)
	# aliados de tu equipo (duelo por equipos)
	for i in alis.size():
		var ae: String = str(alis[i]) if str(alis[i]) in ELEMS else ELEMS[randi() % ELEMS.size()]
		var a2 := _nuevo(ae, false, false)
		a2.eq = 0
		a2.bot = true
		a2.position = c0 + Vector3((i + 1) * 2.4 * (1.0 if i % 2 == 0 else -1.0) * (1.0 + i / 2), 0, 3.0)
		a2.yaw = PI
		AL.append(a2)
	if not AL.is_empty():
		P.position = c0 + Vector3(0, 0, 3.0)
	lock = EN[0] if n == 1 else null
	hud.setup(self)
	evento("DUELO" if modo == "duelo" else "PRÁCTICA" if modo == "practica" else "MULTITUD", Color("9ff3df"))
	if modo != "practica":
		empezar_cuenta()
	cam.global_position = c0 + Vector3(0, 3, 8)


func _nuevo(el: String, jug: bool, tinte: bool) -> C2Luchador:
	var x := C2Luchador.new()
	add_child(x)
	x.setup(el, jug, tinte)
	x.eq = 0 if jug else 1
	x.hp = VIDA
	x.ai = {"t": randf() * 2.0, "strafe": 1.0 if randf() < 0.5 else -1.0, "next_atk": 1.5 + randf() * 2.0}
	x.play("Aire_M_Guardia")
	x.kit = habs.kit_de(el) if jug else habs.kit_azar(el)
	return x


func cleanup() -> void:
	if Engine.has_meta("c2"):
		Engine.remove_meta("c2")
	if ext != null:
		ext.soltar()
	cleanup_tap()
	queue_free()


# ---------------- en linea ----------------
## Luchador de otro jugador: aqui no se le cambia nada de juego (lo decide su dueno)
func ajeno(x) -> bool:
	return red != null and x != null and is_instance_valid(x) and x.red != ""


## Golpe que aqui no cuenta: al luchador de otro, o de otro jugador a un enemigo
## (ese golpe ya lo conto el que lo dio)
func ajeno_par(f, x) -> bool:
	if ajeno(x):
		return true
	return red != null and f != null and is_instance_valid(f) and f.red != "" and x != P


## Tu accion: se hace aqui y se manda igual (con la misma semilla de azar) a los demas
func red_act(n: String, a := []) -> bool:
	var s := randi()
	seed(s)
	var ok := _hacer(P, n, a)
	randomize()
	if ok and red != null:
		red.accion(P, n, a, s)
	return ok


func _hacer(f, n: String, a: Array) -> bool:
	match n:
		"atq":
			return atacar(f, bool(a[0]) if a.size() > 0 else false)
		"pat":
			return patada(f)
		"sal":
			saltar(f)
		"dash":
			dashear(f, Vector3(float(a[0]), 0, float(a[1])), bool(a[2]), bool(a[3]) if a.size() > 3 else false)
		"g":
			poner_guardia(f, bool(a[0]))
		"rc":
			return romper_combo(f)
		"hab":
			return habs.habilidad(f, str(a[0]))
		"c":
			return habs.activar_c(f)
		"ult":
			return ultis.ulti(f)
		"man":
			habs.iniciar_manten(f)
		"sman":
			habs.soltar_manten(f, true)
		"datk":
			if f.dash == null:
				return false
			f.dash["atk"] = true
		"forc":
			if forc == null or not f in forc["p"]:
				return false
			forc["n"][forc["p"].find(f)] += 1
		_:
			return false
	return true


## Murio en su juego: aqui se ve morir
func red_muerte(o) -> void:
	o.inmortal = false
	o.set_meta("red_muere", true)
	revisar_muerte(o)
	o.remove_meta("red_muere")


# ---------------- utilidades ----------------
func hd(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0, v.z)


func lerp_ang(a: float, b: float, t: float) -> float:
	return a + wrapf(b - a, -PI, PI) * t


## La guardia cubre lo que llega de frente. Tu guardia apunta a donde miras con la camara
## (o al enemigo fijado) y cubre 90 grados; la de los enemigos va hacia donde miran.
func cubre(o: C2Luchador, desde: Vector3) -> bool:
	var v := flat(desde - o.position)
	if v.length() < 0.01:
		return true
	if o == P:
		var yw: float = yaw_a(P, lock.position) if LK() != null else cam_yaw
		return v.normalized().dot(Vector3(sin(yw), 0, cos(yw))) > 0.707
	return v.normalized().dot(o.fwd()) > 0.15


func yaw_a(f: C2Luchador, p: Vector3) -> float:
	return atan2(p.x - f.position.x, p.z - f.position.z)


func alive(x) -> bool:
	return x != null and is_instance_valid(x) and not x.dead


func LK():
	return lock if fijo and cerca and alive(lock) else null


func ocupado(f: C2Luchador) -> bool:
	return f.dead or f.st in ["aire", "stun", "parried", "broken", "hit", "down", "cast"]


func rivales(f: C2Luchador) -> Array:
	if f.eq == 0:
		return EN.filter(func(e): return not e.dead)
	var L: Array = [] if P.dead else [P]
	for a in AL:
		if not a.dead:
			L.append(a)
	return L


func todos() -> Array:
	var L: Array = [P]
	L.append_array(AL)
	L.append_array(EN)
	return L


## Rival mas cercano (para bots y habilidades de los que no son el jugador)
func objetivo_de(f: C2Luchador):
	var b = null
	var bd := 1e9
	for o in rivales(f):
		var d: float = o.position.distance_to(f.position)
		if d < bd:
			bd = d
			b = o
	return b


func en_combate(f: C2Luchador) -> bool:
	if f.atk != null or f.guard or t_now - f.t_combate < 2.5:
		return true
	if f.jug:
		if LK() != null:
			return true
		for e in EN:
			if not e.dead and e.position.distance_to(f.position) < 10.0:
				return true
		return false
	for o in rivales(f):
		if o.position.distance_to(f.position) < 7.5:
			return true
	return false


func cercano_r(f: C2Luchador, r: float):
	var b = null
	var bd := r
	for e in rivales(f):
		var d: float = e.position.distance_to(f.position)
		if d < bd:
			bd = d
			b = e
	return b


## Cada bot se queda con su rival hasta que caiga o otro este mucho mas cerca
func _obj_ia(f: C2Luchador):
	var t = f.ai.get("T")
	var c = objetivo_de(f)
	if t == null or not is_instance_valid(t) or t.dead or not t in rivales(f):
		f.ai["T"] = c
		return c
	if c != null and c != t and c.position.distance_to(f.position) + 4.0 < t.position.distance_to(f.position):
		f.ai["T"] = c
		return c
	return t


func dif_de() -> Dictionary:
	return DIF["normal"] if P.bot else DIF.get(dif, DIF["normal"])


func shake(a: float) -> void:
	sk = maxf(sk, a)


func parar(t: float) -> void:
	hs = maxf(hs, t)


## Los textos de evento y los carteles sobre los personajes ya no se muestran (pedido: nada de textos en pantalla)
const TEXTOS := false


func evento(txt: String, c: Color, dur := 0.9) -> void:
	if not TEXTOS:
		return
	if hud:
		hud.evento(txt, c, dur)


func tag(x: C2Luchador, txt: String, c := Color.WHITE) -> void:
	if not TEXTOS:
		return
	var l := Label3D.new()
	l.text = txt
	l.modulate = c
	l.outline_modulate = Color(0, 0, 0, 0.8)
	l.font_size = 40
	l.outline_size = 8
	l.pixel_size = 0.006
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	add_child(l)
	l.global_position = x.position + Vector3(0, 2.4, 0)
	tags.append({"n": l, "t": 1.1, "o": x})


func ganar_en(f: C2Luchador, v: float) -> void:
	if f and not f.dead:
		f.en = minf(EN_MAX, f.en + v)


## Opciones del modo Entrenamiento (las del menu): recarga, definitiva, rival, habilidades y guardia
var tr := {"ult": true, "tr_atk": false, "tr_blk": false, "tr_ab": true, "tr_cd": true, "tr_gd": false}


func aplicar_entreno(o: Dictionary) -> void:
	for k in tr:
		if o.has(k):
			tr[k] = o[k]
	for e in EN:
		e.pasivo = not bool(tr["tr_atk"])
		e.inmortal = true
		e.set_meta("sin_hab", bool(tr["tr_blk"]))


func _tick_entreno() -> void:
	if not bool(tr["tr_cd"]):
		for k in P.cds:
			if k != "R":
				P.cds[k] = 0.0
		P.c_hits = C_GOLPES
		if P.ult_c < ULT_MAX and not ultis.activo() and habs.U == null:
			fijar_ult(P, ULT_MAX)
	if not bool(tr["ult"]):
		P.cds["R"] = 99.0
	if not bool(tr["tr_ab"]):
		for k in ["Q", "E", "F", "C"]:
			if P.cds.has(k):
				P.cds[k] = 99.0
	if bool(tr["tr_gd"]):
		P.post = 0.0


func sumar_c(f: C2Luchador) -> void:
	if f == null or f.dead or f.modo_c != "":
		return
	f.c_hits = mini(C_GOLPES, f.c_hits + 1)
	f.cds["C"] = 0.0 if f.c_hits >= C_GOLPES else CCD * (1.0 - float(f.c_hits) / C_GOLPES) + 0.01


func fijar_ult(f: C2Luchador, v: float) -> void:
	f.ult_c = clampf(v, 0.0, ULT_MAX)
	f.cds["R"] = 0.0 if f.ult_c >= ULT_MAX else 35.0 * (1.0 - f.ult_c / ULT_MAX) + 0.01


func carga_impacto(C: C2Luchador, x: C2Luchador, d: float) -> void:
	if d <= 0.0 or ultis.activo():
		return
	if C and C != x and not C.dead:
		fijar_ult(C, C.ult_c + (d * 0.27 + 0.7) * C.k_ult * ULT_CARGA)
	if x and not x.dead:
		fijar_ult(x, x.ult_c + d * 0.15 * ULT_CARGA)


func empujar(x: C2Luchador, v: Vector3, up := 0.0) -> void:
	if ajeno(x) or (red_ext != null and x != P):
		return
	x.vel += flat(v)
	if up > 0.0:
		x.vy = maxf(x.vy, up)
		x.on_ground = false


# ---------------- efectos ----------------
func chispa(p: Vector3, c: Color, s := 1.0) -> void:
	var g := Node3D.new()
	add_child(g)
	g.global_position = p
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.albedo_color = Color(1, 1, 1).lerp(c, 0.4)
	mt.no_depth_test = false
	for i in 9:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var L := (0.25 + randf() * 0.35) * s
		bm.size = Vector3(0.018 * s, 0.018 * s, L)
		mi.mesh = bm
		mi.material_override = mt
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var d := Vector3(randf() - 0.5, randf() - 0.35, randf() - 0.5).normalized()
		g.add_child(mi)
		mi.position = d * L * 0.6
		mi.look_at_from_position(mi.position, mi.position + d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT)
	_fx.append({"n": g, "t": 0.0, "T": 0.28, "k": "chispa", "mt": mt})
	if s > 0.8:
		var l := OmniLight3D.new()
		l.light_color = c
		l.light_energy = 2.0 * s
		l.omni_range = 4.0
		g.add_child(l)


## Chispas de metal contra metal: destello en estrella, chorro de chispas que caen con gravedad y brasas.
var _mt_chis: StandardMaterial3D
var _mt_flash: StandardMaterial3D
var _rampa_chis: Gradient

func _prep_chispas() -> void:
	if _mt_chis != null:
		return
	_mt_chis = StandardMaterial3D.new()
	_mt_chis.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mt_chis.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mt_chis.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mt_chis.vertex_color_use_as_albedo = true
	_rampa_chis = Gradient.new()
	_rampa_chis.offsets = PackedFloat32Array([0.0, 0.18, 0.5, 1.0])
	_rampa_chis.colors = PackedColorArray([Color(1, 1, 0.92, 1), Color(1, 0.86, 0.45, 1), Color(1, 0.45, 0.08, 0.85), Color(0.55, 0.08, 0.0, 0.0)])
	var n := 128
	var im := Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var u := (x - n * 0.5 + 0.5) / (n * 0.5)
			var v := (y - n * 0.5 + 0.5) / (n * 0.5)
			var r := sqrt(u * u + v * v)
			var a := exp(-r * 7.0) * 1.3 + exp(-r * 2.6) * 0.25
			a += exp(-absf(v) * 70.0) * maxf(0.0, 1.0 - absf(u)) * 0.9
			a += exp(-absf(u) * 70.0) * maxf(0.0, 1.0 - absf(v)) * 0.55
			var dg := absf(u - v) * 0.7071
			var dg2 := absf(u + v) * 0.7071
			a += (exp(-dg * 90.0) + exp(-dg2 * 90.0)) * maxf(0.0, 1.0 - r * 1.3) * 0.35
			im.set_pixel(x, y, Color(1, 1, 1, clampf(a, 0.0, 1.0)))
	_mt_flash = StandardMaterial3D.new()
	_mt_flash.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mt_flash.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mt_flash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mt_flash.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_mt_flash.albedo_texture = ImageTexture.create_from_image(im)


func _chorro(g: Node3D, dir: Vector3, n: int, vmin: float, vmax: float, vida: float, largo: float, ancho: float, abre: float, grav: float) -> void:
	var pt := CPUParticles3D.new()
	pt.one_shot = true
	pt.explosiveness = 0.92
	pt.amount = maxi(2, n)
	pt.lifetime = vida
	pt.randomness = 0.6
	pt.lifetime_randomness = 0.5
	pt.local_coords = false
	var bm := BoxMesh.new()
	bm.size = Vector3(ancho, largo, ancho)
	pt.mesh = bm
	pt.material_override = _mt_chis
	pt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pt.particle_flag_align_y = true
	pt.direction = dir
	pt.spread = abre
	pt.initial_velocity_min = vmin
	pt.initial_velocity_max = vmax
	pt.gravity = Vector3(0, -grav, 0)
	pt.damping_min = 1.0
	pt.damping_max = 3.0
	pt.color_ramp = _rampa_chis
	var cv := Curve.new()
	cv.add_point(Vector2(0, 1))
	cv.add_point(Vector2(1, 0.25))
	pt.scale_amount_curve = cv
	g.add_child(pt)
	pt.emitting = true


func chispas_metal(p: Vector3, dir: Vector3, s := 1.0) -> void:
	_prep_chispas()
	var g := Node3D.new()
	add_child(g)
	g.global_position = p
	var d := dir.normalized() if dir.length() > 0.01 else Vector3.UP
	_chorro(g, d, int(34.0 * s), 3.0 * s, 9.0 * s, 0.5, 0.15 * minf(1.4, s), 0.012, 70.0, 9.8)
	_chorro(g, -d + Vector3.UP * 0.4, int(14.0 * s), 2.0 * s, 6.0 * s, 0.4, 0.11, 0.01, 60.0, 9.8)
	_chorro(g, Vector3.UP, int(8.0 * s) + 2, 0.8, 2.6, 1.1, 0.03, 0.022, 180.0, 5.0)
	var fl := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2.ONE * 1.1 * s
	fl.mesh = qm
	var mf: StandardMaterial3D = _mt_flash.duplicate()
	mf.albedo_color = Color(1, 0.93, 0.75, 1)
	fl.material_override = mf
	fl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fl.rotation.z = randf() * TAU
	g.add_child(fl)
	var l := OmniLight3D.new()
	l.light_color = Color(1, 0.8, 0.5)
	l.light_energy = 2.6 * s
	l.omni_range = 4.5
	g.add_child(l)
	_fx.append({"n": g, "t": 0.0, "T": 1.2, "k": "metal", "fl": fl, "mt": mf, "l": l, "s": s})


## Donde se cruzan las dos espadas (el punto mas cercano entre las dos hojas)
func cruce(a: C2Luchador, b: C2Luchador) -> Vector3:
	if a.m == null or b.m == null or a.m.hold == null or b.m.hold == null:
		return (a.position + b.position) * 0.5 + Vector3(0, 1.3, 0)
	var p1: Vector3 = a.m.hold.global_position
	var q1: Vector3 = habs.tip(a)
	var p2: Vector3 = b.m.hold.global_position
	var q2: Vector3 = habs.tip(b)
	var d1 := q1 - p1
	var d2 := q2 - p2
	var r := p1 - p2
	var A := d1.dot(d1)
	var E := d2.dot(d2)
	var F := d2.dot(r)
	var C := d1.dot(r)
	var B := d1.dot(d2)
	var den := A * E - B * B
	var sa := clampf((B * F - C * E) / den, 0.0, 1.0) if absf(den) > 1e-6 else 0.5
	var tb := clampf((B * sa + F) / E, 0.0, 1.0) if E > 1e-6 else 0.5
	sa = clampf((B * tb - C) / A, 0.0, 1.0) if A > 1e-6 else 0.5
	return ((p1 + d1 * sa) + (p2 + d2 * tb)) * 0.5


## Camara del forcejeo: primero un plano cerrado y bajo de las espadas cruzadas,
## luego gira despacio alrededor de los dos y se acerca cuando uno va ganando.
func cam_forcejeo(quien) -> Array:
	var Fc: Dictionary = forc
	var d: Vector3 = Fc["d"]
	var t: float = Fc["t"]
	var cx: Vector3 = Fc.get("cruce", Fc["c"] + Vector3(0, 1.3, 0))
	var mm: Vector3 = Fc["c"] + d * (Fc["vis"] * 0.75)
	mm.y = 1.15
	var lado := Vector3(-d.z, 0, d.x) * float(Fc.get("lado", 1.0))
	var sg := -1.0 if quien == Fc["p"][1] else 1.0
	var p: Vector3
	var mira: Vector3
	if t < 0.5:
		var u := t / 0.5
		p = cx + lado * (1.05 + 0.35 * u) - d * sg * 0.3 + Vector3(0, -0.32 + 0.1 * u, 0)
		mira = cx
	else:
		var u := smoothstep(0.0, 1.0, (t - 0.5) / 1.7)
		var ang := lerpf(0.25, 0.95, u)
		var dist := 2.5 - absf(Fc["vis"]) * 0.45
		var dc := lado * cos(ang) - d * sg * sin(ang)
		p = mm + dc * dist + Vector3(0, 0.35 - 0.15 * u, 0)
		mira = cx.lerp(mm, 0.45)
	# si un muro o bloque tapa, la camara se pasa al otro lado; si los dos lados estan tapados, sube
	if linea_tapada(mira, p):
		var lp := p - mira
		var ln := lado.normalized()
		var otro := mira + lp - ln * 2.0 * lp.dot(ln)
		if not linea_tapada(mira, otro):
			Fc["lado"] = -float(Fc.get("lado", 1.0))
			p = otro
		else:
			p = mira + (p - mira) * 0.7 + Vector3(0, 2.6, 0)
	return [p, mira]


func _tick_fx(dt: float) -> void:
	for i in range(_fx.size() - 1, -1, -1):
		var x: Dictionary = _fx[i]
		x["t"] += dt
		var u: float = x["t"] / x["T"]
		if u >= 1.0 or not is_instance_valid(x["n"]):
			if is_instance_valid(x["n"]):
				x["n"].queue_free()
			_fx.remove_at(i)
			continue
		if x["k"] == "metal":
			var tt: float = x["t"]
			var fl: MeshInstance3D = x["fl"]
			fl.scale = Vector3.ONE * (0.35 + minf(1.0, tt / 0.05) * 0.9 + tt * 1.5)
			(x["mt"] as StandardMaterial3D).albedo_color.a = clampf(1.0 - (tt - 0.04) / 0.16, 0.0, 1.0)
			(x["l"] as OmniLight3D).light_energy = 2.6 * float(x["s"]) * exp(-tt * 14.0)
		if x["k"] == "chispa":
			(x["n"] as Node3D).scale = Vector3.ONE * (0.6 + u * 0.9)
			(x["mt"] as StandardMaterial3D).albedo_color.a = 1.0 - u
	for i in range(tags.size() - 1, -1, -1):
		var T: Dictionary = tags[i]
		T["t"] -= dt
		var l: Label3D = T["n"]
		if T["t"] <= 0.0:
			l.queue_free()
			tags.remove_at(i)
			continue
		if is_instance_valid(T["o"]):
			l.global_position = T["o"].position + Vector3(0, 2.4 + (1.1 - T["t"]) * 0.5, 0)
		l.modulate.a = minf(1.0, T["t"] * 3.0)


# ---------------- acciones ----------------
func poner_guardia(f: C2Luchador, on: bool) -> void:
	# bloquear corta el ataque propio en cualquier momento (no hay que esperar a que termine)
	if on and f.atk != null and not ocupado(f) and f.dash == null and not habs.sx_on(f, "noBlk"):
		f.atk = null
		f.lunge = null
		if turno == f:
			turno = null
		f.play("Aire_M_Guardia", 0.06)
	if on and (f.atk != null or ocupado(f) or f.dash != null or habs.sx_on(f, "noBlk")):
		return
	if on and not f.guard:
		f.g_set_t = t_now - (9.0 if t_now - f.g_prev < 0.45 else 0.0)
		f.g_prev = t_now
	if on:
		f.t_combate = t_now
	f.guard = on


func esquive_perfecto(o: C2Luchador, f: C2Luchador, a: Dictionary) -> void:
	a["esqP"] = true
	o.counter = 1.0
	ganar_en(o, 15)
	if o.jug or f.jug:
		lento = maxf(lento, 0.35)
	chispa(o.ctr(), Color.WHITE, 2.2)
	if o.jug:
		evento("ESQUIVE PERFECTO · CONTRAATACA", Color("9ff3df"), 0.8)


func puede_cancelar(f: C2Luchador) -> bool:
	var a = f.atk
	return a != null and (a["hits"] as Array).is_empty() and a["t"] > a["ultimo"] + 0.08


func atacar(f: C2Luchador, dash_atk := false) -> bool:
	if cuenta > 0.0:
		return false
	if f.atk == null:
		f.atk_ts = f.atk_ts.filter(func(t): return t_now - t < 4.0)
		f.atk_ts.append(t_now)
	if f.dash != null:
		f.dash["atk"] = true
		return false
	if puede_cancelar(f):
		f.atk = null
		f.lunge = null
	if f.dead or f.atk != null or ocupado(f):
		return false
	if habs.sx_on(f, "noAtk") or habs.sx_on(f, "fear"):
		return false
	if f.rk != null and habs.sx_on(f, "rock"):
		habs.roca_lanzar(f)
		return true
	if f.modo_c != "" and f.on_ground and habs.ataque_dist_c(f):
		return true
	var tgt = (LK() if LK() != null else objetivo_atq(f)) if f.jug else P
	if f.persigue != null and t_now < f.persigue["t"] and alive(f.persigue["o"]) and f.on_ground and not dash_atk:
		var o: C2Luchador = f.persigue["o"]
		f.persigue = null
		if o.position.distance_to(f.position) > 2.4:
			perseguir(f, o)
			return true
	var name := ""
	var hits: Array = []
	var aereo := false
	var remate := false
	var area := false
	var rt = null
	if not f.on_ground:
		var k := f.aire_n
		if k > 2:
			return false
		name = ["Aire_M_Aereo1", "Aire_M_Aereo2", "Aire_M_RemateAbajo"][k]
		hits = [[0.167], [0.167], [0.244]][k].duplicate()
		f.aire_n = k + 1
		aereo = true
		remate = k == 2
	else:
		if t_now > f.combo_t:
			f.combo = 0
		var i := f.combo % A.size()
		if f.counter > 0.0:
			var v: Array = A[2][1]
			name = v[0]
			hits = [v[1][0]]
		else:
			var v := f.pick(i, A)
			name = v[0]
			hits = (v[1] as Array).duplicate()
			area = v.size() > 2 and v[2]
			rt = RITMO.get(name, null)
		f.combo += 1
	if tgt != null and f.dash == null:
		f.yaw = yaw_a(f, tgt.position)
	f.guard = false
	var crit: bool = tgt != null and tgt.st == "stun" and tgt.post >= 100.0
	var cont := f.counter > 0.0
	f.atk = {"name": name, "fin": false, "lanza": false, "aereo": aereo, "remate": remate, "hits": hits, "ultimo": hits[hits.size() - 1], "area": area, "t": 0.0,
		"wu": 0.0 if aereo or dash_atk else maxf(0.0, hits[0] - 0.13), "wk": 1.0 if f.jug else 0.7, "h0": hits[0], "gl": false, "dur": DUR.get(name, 1.0),
		"dashAtk": dash_atk, "crit": crit, "cont": cont, "red": false, "tgt": tgt, "rt": rt, "aviso": 0}
	f.play(name, 0.06, SPD, true)
	Sfx.swing(remate or hits.size() > 1, "espada")
	f.combo_t = t_now + f.atk["dur"] / SPD + 0.7
	f.t_combate = t_now
	f.counter = 0.0
	if alive(tgt):
		var d: Vector3 = tgt.position - f.position
		var dy := d.y
		d.y = 0
		var dl := d.length()
		if dl > 1.5 and dl < 5.5 and absf(dy) < 2.0:
			f.lunge = {"dir": d.normalized(), "rest": dl - 1.35, "t": 0.0, "dur": maxf(0.1, minf(0.24, hits[0] / SPD * 0.85))}
	if f.lunge == null and not aereo and (not alive(tgt) or tgt.position.distance_to(f.position) > 1.25):
		f.lunge = {"dir": f.fwd(), "rest": 0.8, "t": 0.0, "dur": 0.18}
	if not f.jug and (dash_atk or f.combo % A.size() == 0):
		f.atk["aviso"] = 1
	if f.jug and dash_atk:
		evento("GOLPE DE ACERCAMIENTO", C2Modelo.COL[f.el])
	return true


func patada(f: C2Luchador) -> bool:
	if cuenta > 0.0:
		return false
	if puede_cancelar(f):
		f.atk = null
		f.lunge = null
	if f.dead or f.atk != null or f.dash != null or ocupado(f) or not f.on_ground or habs.sx_on(f, "noAtk"):
		return false
	var name := "Aire_K_kick"
	var tgt = (LK() if LK() != null else objetivo_atq(f)) if f.jug else P
	if tgt != null:
		f.yaw = yaw_a(f, tgt.position)
	f.guard = false
	f.atk = {"name": name, "fin": true, "lanza": false, "aereo": false, "remate": false, "hits": [0.53], "ultimo": 0.53, "area": false, "t": 0.0, "wu": 0.0, "wk": 1.0, "h0": 0.53, "gl": false,
		"dur": DUR.get(name, 1.17), "dashAtk": false, "crit": false, "cont": false, "red": false, "tgt": tgt, "rt": null, "patada": true, "aviso": 0}
	f.play(name, 0.06, SPD, true)
	f.combo_t = 0.0
	f.combo = 0
	f.t_combate = t_now
	if alive(tgt):
		var d: Vector3 = flat(tgt.position - f.position)
		var dl := d.length()
		if dl > 1.4 and dl < 4.0:
			f.lunge = {"dir": d.normalized(), "rest": dl - 1.2, "t": 0.0, "dur": 0.25}
	return true


func forc_pose(x: C2Luchador, b: float, ini := false) -> void:
	var w := [1.0 - absf(b), maxf(0.0, b), maxf(0.0, -b)]
	x.m.pose_mix(["TR_forc_n", "TR_forc_g", "TR_forc_p"], w)


func tick_forc(dt: float) -> void:
	var F = forc
	if F == null:
		return
	F["t"] += dt
	var a: C2Luchador = F["p"][0]
	var b: C2Luchador = F["p"][1]
	if a.dead or b.dead:
		forc = null
		a.m.play("Aire_M_Guardia")
		b.m.play("Aire_M_Guardia")
		hud.forc(false, 0.0)
		return
	for k in 2:
		var x: C2Luchador = F["p"][k]
		if not x.jug or x.bot:
			if randf() < dt * float(x.ai.get("forc_rate", 6.0)):
				F["n"][k] += 1
	var mpt: Vector3 = (a.position + b.position) * 0.5 + Vector3(0, 1.3, 0)
	var d: Vector3 = F["d"]
	a.yaw = atan2(d.x, d.z)
	b.yaw = atan2(-d.x, -d.z)
	a.st_t = maxf(a.st_t, 0.1)
	b.st_t = maxf(b.st_t, 0.1)
	var tot: float = F["n"][0] + F["n"][1]
	var obj := clampf((F["n"][0] - F["n"][1]) / maxf(5.0, tot * 0.6), -1.0, 1.0)
	F["vis"] += (obj - F["vis"]) * minf(1.0, dt * 5.0)
	var sh: float = F["vis"] * 0.75
	# al chocar rebotan un poco hacia atras y vuelven a cargar contra la otra espada
	var tc: float = F["t"]
	var reb := 0.22 * sin(minf(1.0, tc / 0.4) * PI) * (1.0 if tc < 0.4 else 0.0)
	# tiemblan por la fuerza, mas cuanto mas parejo esta
	var fuerza := 1.0 - absf(F["vis"]) * 0.5
	var tre := sin(tc * 41.0) * 0.012 * fuerza + sin(tc * 2.7) * 0.03
	a.position = F["c"] + d * (-0.6 + sh - reb + tre)
	b.position = F["c"] + d * (0.6 + sh + reb + tre)
	forc_pose(a, F["vis"])
	forc_pose(b, -F["vis"])
	mpt = cruce(a, b)
	F["cruce"] = mpt
	if tc > 0.35 and randf() < dt * (5.0 + absf(F["vis"]) * 8.0):
		var lt := Vector3(-d.z, 0, d.x) * (1.0 if randf() < 0.5 else -1.0)
		chispas_metal(mpt, lt + Vector3.UP * 0.5, 0.35 + absf(F["vis"]) * 0.3)
	var ji := 0 if a == P else 1 if b == P else -1
	if ji >= 0:
		hud.forc(true, F["vis"] if ji == 0 else -F["vis"])
	if F["t"] < 2.2 and absi(F["n"][0] - F["n"][1]) < 9:
		return
	forc = null
	hud.forc(false, 0.0)
	var na: int = F["n"][0]
	var nb: int = F["n"][1]
	var dir := flat(b.position - a.position).normalized()
	a.m.play("Aire_M_Guardia", 0.1)
	b.m.play("Aire_M_Guardia", 0.1)
	if absi(na - nb) <= 1:
		a.vel += dir * -7.0
		b.vel += dir * 7.0
		a.st = "idle"
		b.st = "idle"
		a.st_t = 0.0
		b.st_t = 0.0
		if a.jug or b.jug:
			evento("EMPATE", Color.WHITE, 0.5)
		return
	var g: C2Luchador = a if na > nb else b
	var l: C2Luchador = b if g == a else a
	g.st = "idle"
	g.st_t = 0.0
	g.counter = 1.0
	l.st = "broken"
	l.st_t = 0.9
	l.guard = false
	l.play("Aire_M_Aturdido", 0.1, 1.3)
	l.vel += flat(l.position - g.position).normalized() * 6.0
	parar(0.12)
	shake(0.3)
	chispas_metal(mpt, flat(l.position - g.position).normalized() + Vector3.UP * 0.6, 1.5)
	if g.jug or l.jug:
		evento("¡GANAS EL FORCEJEO! · CONTRAATACA" if g.jug else "PIERDES EL FORCEJEO", Color("9ff3df") if g.jug else Color("f2453a"), 0.9)


func romper_combo(o: C2Luchador) -> bool:
	if o.dead or o.st != "hit" or o.racha < 4 or o.g_hp < 40.0 or t_now - o.racha_t > 1.2:
		return false
	o.g_hp -= 40.0
	o.racha = 0
	o.st = "idle"
	o.st_t = 0.0
	o.inv = 0.35
	o.hit_fl = 0.0
	for f in rivales(o):
		if alive(f) and hd(f.position, o.position) < 3.5:
			f.atk = null
			f.lunge = null
			f.st = "parried"
			f.st_t = 0.5
			f.play("Aire_M_Choque", 0.05, 1.0, true)
			empujar(f, flat(f.position - o.position).normalized() * 10.0)
	chispa(o.ctr(), C2Modelo.COL[o.el], 1.6)
	shake(0.25)
	o.play("Aire_M_Guardia", 0.1)
	if o.jug or o == lock:
		evento("COMBO ROTO", Color("bfe9ff"), 0.7)
	return true


func perseguir(f: C2Luchador, o: C2Luchador) -> void:
	var d := flat(o.position - f.position)
	var dl := d.length()
	f.guard = false
	f.atk = null
	f.dash = {"dir": d.normalized(), "t": 0.0, "D": {"d": dl - 1.4, "t": minf(0.3, 0.1 + dl * 0.025), "c": 0.0}, "from": f.position, "atk": true, "clip": "Arrancada", "pers": true}
	f.yaw = atan2(f.dash["dir"].x, f.dash["dir"].z)
	f.play("Aire_M_Arrancada", 0.04, 1.8, true)
	f.inv = 0.2
	shake(0.1)
	if f.jug:
		evento("PERSECUCIÓN", C2Modelo.COL[f.el], 0.5)


func choque(f: C2Luchador, o: C2Luchador) -> void:
	for x in [f, o]:
		x.atk = null
		x.lunge = null
		x.dash = null
		x.guard = false
		x.st = "parried"
		x.st_t = 2.4
		x.vel = Vector3.ZERO
		if x.has_meta("trail"):
			(x.get_meta("trail")["pts"] as Array).clear()
		forc_pose(x, 0.0, true)
	var d := flat(o.position - f.position).normalized()
	var mid := flat((f.position + o.position) * 0.5)
	f.position = mid - d * 0.6
	o.position = mid + d * 0.6
	forc = {"p": [f, o], "n": [0, 0], "t": 0.0, "c": mid, "d": d, "vis": 0.0, "lado": 1.0 if randf() < 0.5 else -1.0}
	var mpt := cruce(f, o)
	chispas_metal(mpt, Vector3.UP * 0.7 + Vector3(-d.z, 0, d.x) * (randf() - 0.5), 1.8)
	# al chocar: un instante en camara lenta
	parar(0.1)
	lento = maxf(lento, 0.3)
	shake(0.35)
	cam_punch = -7.0
	Sfx.play("block")
	if f.jug or o.jug:
		evento("¡FORCEJEO! · PULSA ATAQUE", Color.WHITE, 1.0)


## A quien ataca el jugador: el que tiene en la mira. Se queda con el mismo
## rival mientras sigue peleando con el, y solo cambia si apunta claramente a otro.
var obj_jug = null
var obj_jug_t := -9.0


func objetivo_atq(f: C2Luchador):
	var vivos := EN.filter(func(e): return not e.dead and e.position.distance_to(f.position) < 7.0)
	if vivos.is_empty():
		obj_jug = null
		return null
	var w: Vector3
	if _mueve_teclas():
		w = dir_input()
	else:
		w = -cam.global_transform.basis.z
		w.y = 0
		w = w.normalized()
	var alin := func(e) -> float:
		var d := flat(e.position - f.position)
		return d.normalized().dot(w) if d.length() > 0.01 else 1.0
	# el mejor apuntado: dentro del cono de la mira, el mas alineado (y luego el mas cerca)
	var b = null
	var bs := 1e9
	for e in vivos:
		var al: float = alin.call(e)
		if al < 0.5:
			continue
		var sc: float = (1.0 - al) * 6.0 + flat(e.position - f.position).length() * 0.25
		if sc < bs:
			bs = sc
			b = e
	var act = obj_jug
	var sigue: bool = alive(act) and act in vivos and t_now - obj_jug_t < 3.0
	if sigue:
		# solo cambia si apunta claramente a otro y ya no al actual
		if b != null and b != act and alin.call(act) < 0.35 and alin.call(b) > 0.8:
			act = b
	else:
		act = b if b != null else (vivos[0] if vivos.size() == 1 else cercano_r(f, 6.0))
	obj_jug = act
	obj_jug_t = t_now
	return act


func saltar(f: C2Luchador) -> void:
	if f.atk != null and not puede_cancelar(f):
		f.buf_salto = t_now + 0.4
		return
	f.buf_salto = 0.0
	if puede_cancelar(f):
		f.atk = null
	if not f.on_ground or ocupado(f) or f.atk != null or f.dash != null or habs.sx_on(f, "noJump") or habs.sx_on(f, "root"):
		return
	f.vy = 10.5 if f.el == "aire" else 9.0
	if f.lanz_o != null and t_now - f.lanz_t < 1.3 and alive(f.lanz_o):
		var o: C2Luchador = f.lanz_o
		var d := flat(o.position - f.position)
		f.vel = d * 1.7
		f.vy = 12.5
		f.yaw = atan2(d.x, d.z)
		f.lanz_o = null
		if f.jug:
			evento("¡TRAS ÉL!", Color("9ff3df"), 0.5)
	f.salto_v = not (f.mov != null and Vector2(f.mov.x, f.mov.z).length() > 0.5) and Vector2(f.vel.x, f.vel.z).length() < 1.5
	f.on_ground = false
	f.aire = 0.0
	f.rec = 0.2
	f.play("Aire_M_SaltoInicio", 0.05, 1.6, true)
	Sfx.play("jump")


func dashear(f: C2Luchador, dir: Vector3, agacha := false, rueda := false) -> void:
	if cuenta > 0.0:
		return
	if puede_cancelar(f):
		f.atk = null
		f.lunge = null
	if f.atk != null and not f.atk["aereo"]:
		f.atk = null
		f.lunge = null
	if f.dash != null or f.manten != null or ocupado(f) or f.atk != null or habs.sx_on(f, "noDash") or habs.sx_on(f, "root"):
		return
	if not f.on_ground and not f.el in ["oscuridad", "fuego", "aire"]:
		return
	if agacha and f.on_ground:
		if f.est < 0.15:
			return
		f.est -= 0.15
		f.guard = false
		f.dash = {"dir": Vector3.ZERO, "t": 0.0, "D": {"t": 0.42, "d": 0.0, "c": 0.15}, "from": f.position, "atk": false, "clip": "agachado"}
		f.ult_esq = t_now
		f.inv = 0.32
		f.play("TR_agachado", 0.05, 1.0, true)
		return
	var D: Dictionary = DASH_RUEDA if rueda else DASH[f.el]
	var pies: bool = habs.sx_on(f, "piesR") or habs.sx_on(f, "ctierra")
	if not pies and f.est < D["c"]:
		return
	if not pies:
		f.est -= D["c"]
	if habs.sx_on(f, "sparks"):
		habs.herir(f.get_meta("chispas_de") if f.has_meta("chispas_de") else null, f, 6.0, {"dot": true})
	f.guard = false
	f.dash = {"dir": dir, "t": 0.0, "D": D, "from": f.position, "atk": false}
	f.ult_esq = t_now
	var fw := f.fwd()
	var rt := Vector3(-fw.z, 0, fw.x)
	var a := dir.dot(fw)
	var b := dir.dot(rt)
	var c := ("Arrancada" if a >= 0.0 else "SaltoAtras") if absf(a) >= absf(b) else ("EsquiveDer" if b > 0.0 else "EsquiveIzq")
	if rueda:
		# voltereta comun: rueda pegada al piso hacia donde apunta
		f.dash["clip"] = c
		f.dash["rueda"] = true
		var dr: String = {"Arrancada": "DashL_Ade", "SaltoAtras": "DashL_Atr", "EsquiveDer": "DashL_Der", "EsquiveIzq": "DashL_Izq"}[c]
		if f.m.has(dr):
			f.play(dr, 0.05, clampf(0.5 / (D["t"] + 0.2), 0.9, 2.2), true)
		else:
			f.play("Aire_M_" + c, 0.04, 1.2, true)
		var p0 := Vector3(f.position.x, 0.05, f.position.z)
		habs.polvo(p0, 5, {"r": 0.3, "dir": -dir, "sp": 1.8, "s": 0.6, "T": 0.6, "op": 0.26, "up": 0.25})
		shake(0.04)
		f.inv = 0.3
		Sfx.play("dash")
		return
	if f.el == "fuego" and not f.m.has("DashF_Ade"):
		f.dash["clip"] = "Arrancada"
		f.yaw = atan2(dir.x, dir.z)
		f.play("L_Impulso", 0.05, 1.0, true)
	else:
		f.dash["clip"] = c
		# esquivas propias en guardia (atrás y a los lados)
		var gd: String = {"SaltoAtras": "gw/GD_Atras", "EsquiveDer": "gw/GD_Der", "EsquiveIzq": "gw/GD_Izq"}.get(c, "")
		# dash propio de cada elemento: rayo pasos veloces, fuego puños de fuego, aire empujon, tierra salto de la piedra
		var dn: String = {"Arrancada": "Dash_Ade", "SaltoAtras": "Dash_Atr", "EsquiveDer": "Dash_Der", "EsquiveIzq": "Dash_Izq"}[c]
		var pre_el: String = {"rayo": "DashR_", "fuego": "DashF_", "aire": "DashA_", "tierra": "DashS_", "luz": "DashL_"}.get(f.el, "Dash_")
		if float(D.get("h", 0.0)) >= 1.0 and pre_el == "Dash_":
			pre_el = "DashS_"
		dn = dn.replace("Dash_", pre_el)
		if f.m.has(dn):
			f.play(dn, 0.05, clampf(0.5 / (D["t"] + 0.2), 0.9, 2.2), true)
			f.dash["mano"] = _mano_empuje(f, dir)
			dash_fx_ini(f, dir, D)
		elif gd != "" and f.m.has(gd):
			f.play(gd, 0.04, clampf(0.42 / (D["t"] + 0.08), 0.8, 2.2), true)
		else:
			f.play("Aire_M_" + c, 0.04, clampf((0.36 if c == "Arrancada" else 0.37) / (D["t"] + 0.06), 0.8, 2.2), true)
	shake(0.06)
	f.inv = D["t"] + 0.05 if D.get("sombra", false) or pies else 0.25
	if f.el == "rayo" or pies:
		habs.v_electro(f, D["t"] + 0.2)
	Sfx.play("dash")


## ---- Efectos del dash de cada elemento ----
## mano(s) que empujan hacia atras del dash (las mismas que eligen las animaciones de fuego y aire)
func _mano_empuje(f: C2Luchador, dir: Vector3) -> Array:
	var fw := f.fwd()
	var izq := Vector3(fw.z, 0, -fw.x)
	var x := (-dir).dot(izq)
	if f.el == "fuego":
		return ["LeftHand"] if x > 0.3 else (["RightHand"] if x < -0.3 else ["LeftHand", "RightHand"])
	return ["RightHand"] if x < -0.3 else ["LeftHand"]


## silueta del cuerpo congelada en la pose actual, transparente, que se desvanece
var _mt_sil: ShaderMaterial
func _silueta(f: C2Luchador, col: Color, T: float) -> void:
	if _mt_sil == null:
		var sh := Shader.new()
		sh.code = """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, shadows_disabled;
uniform vec4 col : source_color = vec4(0.8, 0.95, 1.0, 1.0);
uniform float op = 0.5;
void fragment() {
	// borde brillante (fresnel) y centro casi transparente
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = col.rgb;
	ALPHA = op * (0.12 + 0.88 * fr);
}"""
		_mt_sil = ShaderMaterial.new()
		_mt_sil.shader = sh
	for mi in f.m.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		if m3.skin == null or not m3.visible:
			continue
		var am := m3.bake_mesh_from_current_skeleton_pose()
		if am == null:
			continue
		var g := MeshInstance3D.new()
		g.mesh = am
		var mt: ShaderMaterial = _mt_sil.duplicate()
		mt.set_shader_parameter("col", col)
		g.material_override = mt
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(g)
		g.global_transform = m3.global_transform
		habs.fx_t(T, func(u, _dt):
			if is_instance_valid(g):
				mt.set_shader_parameter("op", 0.55 * (1.0 - u)),
			func():
				if is_instance_valid(g):
					g.queue_free())


## onda de aire: un anillo transparente que sale de la palma y se abre
func _onda_aire(p: Vector3, dir: Vector3) -> void:
	for i in 3:
		var m := habs.malla(habs.g_torus(0.16, 0.025, 6, 32), 0xe6fbff, {"op": 0})
		m.global_position = p
		m.quaternion = Quaternion(Vector3.UP, dir.normalized())
		var d0 := 0.06 * i
		habs.fx_t(0.42 + d0, func(uu, _dt):
			if not is_instance_valid(m):
				return
			var k := clampf((uu * (0.42 + d0) - d0) / 0.42, 0.0, 1.0)
			m.global_position = p + dir.normalized() * (0.2 + 1.6 * k)
			m.scale = Vector3.ONE * (1.0 + 4.0 * k)
			habs.op(m, 0.45 * (1.0 - k) * minf(1.0, k * 8.0)),
			func(): habs.quitar(m))


## aro de viento a ras del piso que se abre
func _aro_suelo(p: Vector3, r0: float, r1: float, T: float) -> void:
	# el tubo se hace mas fino a medida que el aro crece (la escala tambien lo engorda)
	var m := habs.malla(habs.g_torus(1.0, 0.008, 6, 48), 0xeefaff, {"op": 0})
	m.global_position = Vector3(p.x, 0.08, p.z)
	habs.fx_t(T, func(uu, _dt):
		if not is_instance_valid(m):
			return
		var r := lerpf(r0, r1, 1.0 - (1.0 - uu) * (1.0 - uu))
		m.scale = Vector3(r, 1.0, r)
		habs.op(m, 0.22 * (1.0 - uu)),
		func(): habs.quitar(m))


func dash_fx_ini(f: C2Luchador, dir: Vector3, D: Dictionary) -> void:
	var p0 := Vector3(f.position.x, 0.05, f.position.z)
	var fin := p0 + dir * float(D["d"])
	match f.el:
		"rayo":
			# un relampago une la salida con la llegada y deja chispas por el piso
			habs.rayo(p0 + Vector3(0, 1.0, 0), fin + Vector3(0, 1.0, 0), habs.COLS["rayo"], 0.25, 0.022, 2)
			habs.arcoSuelo(p0, dir, float(D["d"]))
		"fuego":
			habs.fuego(p0 + Vector3(0, 0.15, 0), 12, {"r": 0.25, "v": Vector3(0, 1.2, 0) - dir * 2.0, "sp": 1.0, "s": 0.35, "T": 0.35, "up": 1.2})
		"tierra":
			# un bloque grueso de piedra sube de golpe bajo sus pies, inclinado hacia donde lo lanza, y luego se hunde
			var col := habs.piedra_m(habs.g_bloque(0.7, 1.0, 0.7, 0.12, 2))
			col.global_position = p0 - dir * 0.15 + Vector3(0, -0.6, 0)
			col.quaternion = Quaternion(Vector3.UP, (Vector3.UP + dir * 0.35).normalized())
			var y0 := -0.6
			habs.fx_t(1.1, func(uu, _dt):
				if not is_instance_valid(col):
					return
				var k := minf(1.0, uu / 0.1) * (1.0 - smoothstep(0.55, 1.0, uu))
				col.global_position.y = y0 + 0.68 * k,
				func():
					if is_instance_valid(col):
						col.queue_free())
			habs.trozos(p0, 7, 4.5, 0.12, 1.2)
			habs.grietas_suelo(p0, 1.3, 1.8, 6)
		"aire":
			var mano: Array = f.dash.get("mano", ["LeftHand"])
			var hp := habs.wp(f, mano[0])
			var sd := Vector3.UP.cross(dir).normalized()
			var pecho := p0 + Vector3(0, 1.0, 0)
			# 1) empujon de la palma: rafagas que salen hacia atras y terminan en rizos
			habs.distorsion(hp - dir * 0.2, 0.1, 0.8, 0.28, 1.0)
			for i in 7:
				var d := (-dir).rotated(Vector3.UP, (randf() - 0.5) * 0.9)
				d.y += (randf() - 0.5) * 0.35
				var nor := Vector3.UP if i % 2 == 0 else sd
				var L := 1.5 + randf() * 0.9
				habs.cinta(habs.curvaRizo(hp - dir * 0.1 + Vector3(0, (randf() - 0.5) * 0.25, 0), d, L, nor, {"r": L * (0.12 + randf() * 0.06)}),
					{"w": 0.09 + randf() * 0.06, "T": 0.34 + randf() * 0.12, "del": randf() * 0.05, "len": 0.65, "op": 0.7 + randf() * 0.2})
			# 2) envoltura: corrientes que pasan por los costados del cuerpo hacia atras, en espiral suave
			for i in 4:
				var lado := 1.0 if i % 2 == 0 else -1.0
				var pts := []
				var y0 := 0.35 + 0.42 * i
				var ph := randf() * TAU
				for k in 24:
					var t := k / 23.0
					var rr := 0.45 + 0.25 * t
					var an := ph + lado * t * 2.6
					pts.append(pecho + Vector3(0, y0 - 1.0, 0) + dir * (1.2 - 2.8 * t) + sd * cos(an) * rr * lado + Vector3.UP * sin(an) * rr * 0.35)
				habs.cinta(pts, {"w": 0.075, "T": float(D["t"]) + 0.15, "del": 0.03 * i, "len": 0.55, "op": 0.6})
			# 3) remolino a los pies que levanta el polvo
			for i in 4:
				var pts2 := []
				var a0 := randf() * TAU
				for k in 20:
					var t := k / 19.0
					var an2 := a0 + t * 3.6
					var rr2 := 0.35 + 0.55 * t
					pts2.append(p0 + Vector3(cos(an2) * rr2, 0.08 + 0.18 * t + 0.05 * i, sin(an2) * rr2))
				habs.cinta(pts2, {"w": 0.06, "T": 0.4, "del": 0.04 * i, "len": 0.55, "op": 0.55})
			habs.polvo(p0, 9, {"r": 0.5, "dir": -dir, "sp": 3.2, "s": 0.75, "T": 0.6, "op": 0.24, "up": 0.2})
		"luz":
			habs.destello(p0 + Vector3(0, 0.8, 0), habs.COLS["luz"], 2.0, 0.3)
			habs.luz(p0 + Vector3(0, 0.8, 0), habs.COLS["luz"], 3.0, 0.3)
		"oscuridad":
			habs.humoN(p0 + Vector3(0, 0.9, 0), 0x0a0612, 16, {"r": 0.45, "ry": 0.7, "s": 1.0, "T": 0.55, "op": 0.75})
		_:
			habs.polvo(p0, 4, {"r": 0.2, "dir": -dir, "sp": 1.6, "s": 0.55, "T": 0.6, "op": 0.28, "up": 0.3})


func dash_fx_tick(f: C2Luchador, ds: Dictionary, u: float, dt: float) -> void:
	var dir: Vector3 = ds["dir"]
	if dir == Vector3.ZERO:
		return
	if ds.get("rueda", false):
		_rueda_tick(f, dir, u)
		if u > 0.15 and u < 0.85 and randf() < 0.5:
			habs.polvo(Vector3(f.position.x, 0.05, f.position.z), 1, {"r": 0.15, "sp": 0.8, "s": 0.4, "T": 0.4, "op": 0.2, "up": 0.2})
		return
	match f.el:
		"fuego":
			# fuego que sale de los puños hacia atras: es lo que lo empuja
			if u > 0.04 and u < 0.62:
				for m in ds.get("mano", []):
					var hp := habs.wp(f, m)
					# se reparte entre la posicion anterior y la actual de la mano para que el chorro sea continuo
					var prev: Vector3 = ds.get("prev_" + m, hp)
					var n := 6
					for i in n:
						habs.fuego(prev.lerp(hp, float(i) / n), 1, {"r": 0.03, "v": -dir * 4.0 + Vector3(0, 0.2, 0), "sp": 0.4, "s": 0.2, "s1": 0.9, "T": 0.24, "up": 0.5, "dr": 2.0})
					ds["prev_" + m] = hp
				# los pies rozan el piso al deslizarse
				if randf() < 0.7:
					habs.fuego(Vector3(f.position.x, 0.06, f.position.z), 1, {"r": 0.15, "v": -dir * 1.5 + Vector3(0, 0.6, 0), "sp": 0.5, "s": 0.16, "T": 0.22})
		"rayo":
			if randf() < dt * 40.0:
				habs.spr(f.position + Vector3((randf() - 0.5) * 0.4, 0.3 + randf() * 1.4, (randf() - 0.5) * 0.4), habs.COLS["rayo"], 0.35, {"T": 0.18, "s1": 0.05})
		"aire":
			# pequenos rizos que se desprenden del cuerpo mientras avanza
			var ult: float = ds.get("riz_t", -1.0)
			if ds["t"] - ult >= 0.07:
				ds["riz_t"] = ds["t"]
				var q := f.position + Vector3((randf() - 0.5) * 0.3, 0.4 + randf() * 1.2, (randf() - 0.5) * 0.3)
				var nr := Vector3.UP if randf() < 0.5 else Vector3.UP.cross(dir).normalized()
				habs.cinta(habs.curvaRizo(q, -dir, 0.9 + randf() * 0.4, nr, {"r": 0.13}), {"w": 0.06, "T": 0.3, "len": 0.6, "op": 0.6})
		"luz":
			_rueda_tick(f, dir, u)
			for i in 3:
				habs.spr(habs.wp(f, "Spine2") + Vector3((randf() - 0.5) * 0.5, (randf() - 0.5) * 0.6, (randf() - 0.5) * 0.5), habs.COLS["luz"], 0.3, {"T": 0.5, "s1": 0.04, "op": 0.9})
		"oscuridad":
			# nube negra continua: se reparte entre la posicion anterior y la actual, sin huecos
			var pa: Vector3 = ds.get("prev_pos", f.position)
			var nn := maxi(2, int(pa.distance_to(f.position) / 0.12))
			for i in nn:
				var q := pa.lerp(f.position, float(i) / nn)
				habs.humoN(Vector3(q.x, 0.3 + randf() * 1.3, q.z), 0x0a0612, 1, {"r": 0.35, "s": 1.0, "T": 0.5, "op": 0.8, "sp": 0.3})
			ds["prev_pos"] = f.position


## voltereta en el piso: el cuerpo hecho bolita rueda hacia donde va
func _rueda_tick(f: C2Luchador, dir: Vector3, u: float) -> void:
	var dl := (f.global_transform.basis.inverse() * dir)
	dl = Vector3(dl.x, 0, dl.z).normalized()
	var eje := Vector3.UP.cross(dl).normalized()
	# el giro va al ritmo del avance; en el medio el cuerpo baja para rodar pegado al piso
	var ug := clampf((u - 0.1) / 0.78, 0.0, 1.0)
	var ang := TAU * (ug * ug * (3.0 - 2.0 * ug))
	var piv := Vector3(0, 0.42, 0)
	var R := Basis(eje, ang)
	var bajo := -0.12 * sin(ug * PI)
	f.m.transform = Transform3D(R, piv - R * piv + Vector3(0, bajo, 0))


func dash_fx_fin(f: C2Luchador, ds: Dictionary) -> void:
	var p1 := Vector3(f.position.x, 0.05, f.position.z)
	var dir: Vector3 = ds["dir"]
	if f.el == "luz" or ds.get("rueda", false):
		f.m.transform = Transform3D.IDENTITY
	if ds.get("rueda", false):
		habs.polvo(p1, 4, {"r": 0.3, "sp": 1.5, "s": 0.6, "T": 0.6, "op": 0.24})
		return
	match f.el:
		"tierra":
			habs.polvo(p1, 8, {"r": 0.5, "sp": 2.5, "s": 0.8, "T": 0.8, "op": 0.32})
			habs.trozos(p1, 4, 3.0, 0.08, 1.0)
		"fuego":
			habs.fuego(p1 + Vector3(0, 0.1, 0), 6, {"r": 0.25, "v": Vector3(0, 0.8, 0), "sp": 0.8, "s": 0.25, "T": 0.3})
		"luz":
			habs.destello(p1 + Vector3(0, 1.1, 0), habs.COLS["luz"], 1.3, 0.22)
		"oscuridad":
			habs.humoN(p1 + Vector3(0, 0.9, 0), 0x0a0612, 14, {"r": 0.45, "ry": 0.7, "s": 1.0, "T": 0.55, "op": 0.75})
		"rayo":
			if dir != Vector3.ZERO:
				habs.spr(p1 + Vector3(0, 1.0, 0), habs.COLS["rayo"], 1.2, {"T": 0.15, "s1": 0.2})


func romper_si_hace(o: C2Luchador) -> void:
	if ajeno(o):
		return
	if o.g_hp <= 0.0:
		o.g_hp = 0.0
		o.guard = false
		o.st = "broken"
		o.st_t = 1.2
		o.play("Aire_M_Aturdido", 0.1, 1.3)
		shake(0.15)
		if o == lock or o.jug:
			evento("GUARDIA ROTA", Color("f2453a"))


func revisar_postura(o: C2Luchador) -> void:
	if ajeno(o):
		return
	if o.post >= 100.0 and o.st != "stun" and not o.dead:
		o.post = 100.0
		o.st = "stun"
		o.st_t = STUN_POST
		o.atk = null
		o.guard = false
		o.play("Aire_M_Aturdido", 0.1)
		evento("TU POSTURA SE ROMPIÓ" if o.jug else "POSTURA ROTA", Color("ffd24a"))


func revisar_muerte(o: C2Luchador) -> void:
	if ajeno(o) and not o.has_meta("red_muere"):
		return
	if o.inmortal and o.hp <= 0.0:
		o.hp = o.hp_max
		return
	if o.hp <= 0.0 and not o.dead:
		o.hp = 0.0
		o.dead = true
		o.st = "down"
		o.atk = null
		o.guard = false
		o.play("Aire_M_Muerte" if randf() < 0.5 else "Aire_M_Muerte2", 0.08, 1.0, true)
		Sfx.play("die")
		if lock == o:
			lock = null
		if ext != null:
			# oleadas y jefes: el modo decide cuándo se acaba, no el combate
			if o.jug:
				ext.jug_muere()
		elif o.eq == 0 and AL.any(func(a): return not a.dead) or (o.eq == 0 and not o.jug and not P.dead):
			if o.jug:
				evento("HAS CAÍDO · TU EQUIPO SIGUE", Color("f2453a"))
		elif o.eq == 0:
			evento("DERROTA", Color("f2453a"))
			envainar(EN.filter(func(e): return not e.dead).front() if EN.any(func(e): return not e.dead) else null)
			_terminar(false)
		elif EN.all(func(e): return e.dead):
			evento("VICTORIA", Color("9ff3df"))
			envainar(P)
			_terminar(true)


func _terminar(gano: bool) -> void:
	if fin:
		return
	fin = true
	fin_t = 3.2
	set_meta("gano", gano)


func envainar(f) -> void:
	if not alive(f):
		return
	await get_tree().create_timer(0.9).timeout
	if not alive(f):
		return
	f.atk = null
	f.lunge = null
	f.guard = false
	f.mov = null
	f.st = "cast"
	f.st_t = 99.0
	f.play("TR_envaina1", 0.25, 1.0, true)
	await get_tree().create_timer(0.65).timeout
	if alive(f):
		f.play("TR_envaina2", 0.35, 1.0, true)


func golpeado(o: C2Luchador, de: C2Luchador, fuerte: bool, a: Dictionary) -> void:
	if o.dead:
		return
	if ajeno_par(de, o):
		# el golpe se siente aqui (pausa y temblor) pero lo que le pasa lo decide su dueno
		if o.jug or de.jug:
			cam_punch = minf(cam_punch, -4.0)
		parar(0.11 if fuerte else 0.05)
		shake(0.45 if fuerte else 0.12)
		return
	if o.armadura > t_now:
		o.hit_fl = 0.12
		o.t_combate = t_now
		return
	var dir := flat(o.position - de.position).normalized()
	o.hit_fl = 0.15
	o.atk = null
	o.lunge = null
	o.guard = false
	o.dash = null
	o.m.visible = true
	o.t_combate = t_now
	o.racha = o.racha + 1 if t_now - o.racha_t < 1.2 else 1
	o.racha_t = t_now
	if o.jug or de.jug:
		cam_punch = minf(cam_punch, -4.0)
	if a.get("lanza", false):
		o.st = "aire"
		o.st_t = 3.0
		o.vy = 9.5
		o.on_ground = false
		o.vel = dir * 1.2
		o.yaw = atan2(-dir.x, -dir.z)
		o.play("Aire_M_Elevado", 0.04, 1.0, true)
		de.lanz_o = o
		de.lanz_t = t_now
		parar(0.1)
		shake(0.35)
		cam_punch = 8.0
		return
	if a.get("remate", false):
		o.st = "aire"
		o.st_t = 3.0
		o.vy = -17.0
		o.on_ground = false
		de.vy = -12.0
		parar(0.12)
		shake(0.4)
		return
	if not o.on_ground or o.st == "aire":
		o.st = "aire"
		o.st_t = 3.0
		o.vy = minf(o.vy, 0.0) - 1.0
		o.vel = dir * 0.8
		o.play("Aire_M_Elevado", 0.04, 1.0, true)
		parar(0.06)
		shake(0.15)
		return
	if fuerte:
		o.st = "hit"
		o.st_t = 0.95
		o.vel += dir * 11.0
		o.vy = maxf(o.vy, 3.2)
		o.on_ground = false
		o.yaw = atan2(-dir.x, -dir.z)
		o.play("Aire_M_Empujado", 0.04, 1.35, true)
		o.rec = 0.0
		parar(0.11)
		shake(0.45)
	else:
		if o.st != "stun":
			o.st = "hit"
			o.st_t = 0.34
			o.play("Aire_M_Golpe" if randf() < 0.5 else "Aire_M_Golpe2", 0.04, 1.1, true)
		o.vel += dir * 3.4
		parar(0.05)
		shake(0.12)
	o.flinch = {"t": 0.0, "k": 1.35 if fuerte else 1.0, "lado": signf(de.fwd().cross(Vector3.UP).dot(dir))}


func resolver_golpe(f: C2Luchador) -> void:
	var prev = red_ext
	if red != null and f.red != "":
		red_ext = f
	_resolver_golpe(f)
	red_ext = prev


func _resolver_golpe(f: C2Luchador) -> void:
	var a: Dictionary = f.atk
	if ext != null and f.jug:
		ext.golpe_jug(f, a)
	var objetivos: Array = []
	for o in rivales(f):
		var d: Vector3 = o.position - f.position
		if absf(d.y) > 1.9:
			continue
		d.y = 0
		var dist := d.length()
		var rango := 2.6 if a["area"] else 2.5
		if dist > rango + 0.3:
			continue
		if not a["area"] and d.normalized().dot(f.fwd()) < 0.2:
			continue
		objetivos.append(o)
	if not a["area"] and objetivos.size() > 1:
		# golpe a uno solo: el que se esta atacando, no el que quede mas cerca
		if a.get("tgt") != null and a["tgt"] in objetivos:
			objetivos = [a["tgt"]]
		else:
			objetivos.sort_custom(func(x, y): return x.position.distance_to(f.position) < y.position.distance_to(f.position))
			objetivos = [objetivos[0]]
	for o in objetivos:
		if o.inv > 0.0:
			if o.dash != null and t_now - o.ult_esq < 0.25 and not a.get("esqP", false):
				esquive_perfecto(o, f, a)
			continue
		var M = habs.bloquea_muro(f.position, o.position)
		if M != null:
			habs._muro_golpe(M)
			continue
		if habs.esquivo(o, false):
			continue
		if habs.sx_on(f, "blind") and randf() < 0.5:
			tag(o, "FALLO", Color("dddddd"))
			continue
		if o.atk != null and not (o.atk["hits"] as Array).is_empty() and not a["area"] and not o.atk["area"] and not a["aereo"] and absf(o.atk["hits"][0] - o.atk["t"]) < 0.13 and o.fwd().dot(f.fwd()) < -0.3:
			choque(f, o)
			return
		var pc: Vector3 = o.position + Vector3(0, 1.25, 0)
		var de_frente := cubre(o, f.position)
		if a.get("patada", false):
			var dk := flat(o.position - f.position).normalized()
			empujar(o, dk * (8.0 if o.guard and de_frente else 11.0))
			shake(0.15)
			if o.guard and de_frente:
				tag(o, "APARTADO")
				continue
		if o.guard and de_frente and not a["red"] and not a["crit"] and not a["cont"]:
			if habs.sx_on(o, "guardiaC"):
				habs.guardia_conductora(o, f, t_now - o.g_set_t <= 0.2)
			if t_now - o.g_set_t <= 0.2:
				f.atk = null
				f.st = "parried"
				f.st_t = 0.7
				f.post = minf(100.0, f.post + 32.0)
				f.play("Aire_M_Choque", 0.05, 1.0, true)
				f.vel += flat(f.position - o.position).normalized() * 6.0
				parar(0.12)
				shake(0.25)
				o.counter = 1.0
				ganar_en(o, 15)
				chispas_metal(pc + Vector3(0, 0.15, 0), flat(f.position - o.position).normalized() + Vector3.UP * 0.6, 1.4)
				Sfx.play("block")
				evento("PARADA · CONTRAATACA" if EN.size() > 1 and o.jug else "PARADA PERFECTA", Color("9ff3df"))
				revisar_postura(f)
				return
			var k := (2.4 if f.charge > 0.0 else 1.0) * (1.6 if a["dashAtk"] else 1.0)
			var gk := 14.0 * k
			if habs.sx_on(f, "stoneW"):
				gk = 999.0
			if habs.sx_on(o, "coraza"):
				gk *= 0.6
			if habs.sx_on(o, "firm"):
				gk = minf(gk, maxf(0.0, o.g_hp - 1.0))
			if habs.sx_on(o, "embers"):
				habs.quemar(f, 3.0, 8.0)
			o.g_hp -= gk
			o.post = minf(100.0, o.post + 7.0 * k)
			chispas_metal(pc + Vector3(0, 0.15, 0), flat(f.position - o.position).normalized() + Vector3.UP * 0.5, 0.8)
			Sfx.play("block")
			o.vel += flat(o.position - f.position).normalized() * 2.6 * k
			parar(0.04)
			shake(0.08)
			if o.jug or o == lock:
				evento("BLOQUEADO", Color.WHITE, 0.4)
			romper_si_hace(o)
			revisar_postura(o)
		elif ajeno_par(f, o):
			# se ve y se oye el golpe; la vida y lo que le pasa los decide su dueno
			# golpe al cuerpo: suena a corte; con la coraza de piedra suena a roca (el metal queda para el choque de espadas)
			if habs.sx_on(o, "coraza"):
				Sfx.play("rock")
			else:
				Sfx.hit(a["crit"] or a["cont"], "corte")
			chispa(pc, C2Modelo.COL[f.el] if f.charge > 0.0 else Color("ffd9a0"), 2.0 if a["crit"] else 1.2)
			golpeado(o, f, f.charge > 0.0 or a["dashAtk"] or a["crit"] or a["cont"] or a["fin"], a)
			if not ajeno(f):
				ganar_en(f, 4)
				sumar_c(f)
		else:
			var dmg := 8.0 * (1.4 if f.charge > 0.0 else 1.0)
			var ps := 18.0 + (14.0 if f.charge > 0.0 else 0.0) + (30.0 if a["dashAtk"] else 0.0)
			if a["crit"]:
				dmg = 34.0
				ps = 0.0
				evento("GOLPE CRÍTICO", Color("ffd24a"))
				o.post = 0.0
				o.st = "idle"
			if a["cont"]:
				dmg = 40.0 if EN.size() > 1 else 14.0
				evento("CONTRAATAQUE", Color("9ff3df"))
				parar(0.16)
			if a.get("patada", false):
				dmg = 6.0
			dmg *= MEL.get(f.el, 1.0) * habs.k_in(o, f) * (1.3 if habs.sx_on(f, "stoneW") else 1.0)
			if habs.sx_on(o, "embers"):
				habs.quemar(f, 3.0, 8.0)
			if habs.sx_on(f, "espada2"):
				# la segunda espada de luz acompana cada golpe
				dmg *= 1.35
				habs.spr(o.ctr(), 0xffe8a8, 0.5, {"T": 0.2, "s1": 0.9, "op": 0.8})
			if habs.sx_on(f, "cluz"):
				dmg *= 1.0 + 0.06 * f.luz_stack
				f.luz_stack = mini(6, f.luz_stack + 1)
			if habs.sx_on(f, "armaduraR"):
				habs.aturdir(o, 0.3)
				habs.v_bolt(habs.punta(f), habs.punto_cuerpo(o))
			if habs.sx_on(f, "cfuego"):
				habs.lento(o, 1.6, 0.55)
				habs.quemar(o, 3.0, 8.0)
			if habs.sx_on(o, "crayo") and f != o:
				f.hp -= 5.0 * f.k_def
				habs.v_bolt(o.ctr(), f.ctr())
				empujar(f, flat(f.position - o.position).normalized() * 7.0)
				habs.aturdir(f, 0.3)
				revisar_muerte(f)
			dmg *= f.k_dmg * o.k_def
			o.hp -= dmg
			o.post = minf(100.0, o.post + ps)
			carga_impacto(f, o, dmg)
			ganar_en(f, 4)
			sumar_c(f)
			# golpe al cuerpo: suena a corte; con la coraza de piedra suena a roca (el metal queda para el choque de espadas)
			if habs.sx_on(o, "coraza"):
				Sfx.play("rock")
			else:
				Sfx.hit(a["crit"] or a["cont"], "corte")
			chispa(pc, C2Modelo.COL[f.el] if f.charge > 0.0 else Color("ffd9a0"), 2.0 if a["crit"] else 1.2)
			var fuerte: bool = f.charge > 0.0 or a["dashAtk"] or a["crit"] or a["cont"] or a["fin"]
			golpeado(o, f, fuerte, a)
			if (f.charge > 0.0 or a["crit"] or a["cont"] or a["fin"]) and not a["dashAtk"] and not a["lanza"] and not a["aereo"]:
				f.persigue = {"o": o, "t": t_now + 1.0}
			revisar_postura(o)
			revisar_muerte(o)


# ---------------- cuenta ----------------
func empezar_cuenta(extra := 1.0) -> void:
	cuenta = 3.0 + extra
	cuenta_n = 4
	Sfx.play("desenvainar", -4.0)


func tick_cuenta(dt: float) -> void:
	if cuenta <= 0.0:
		return
	cuenta -= dt
	var n := ceili(cuenta)
	if n != cuenta_n:
		cuenta_n = n
		if n > 0:
			evento(str(n), Color.WHITE, 1.1)
		else:
			evento("¡PELEA!", Color("9ff3df"), 0.8)


# ---------------- entrada ----------------
func _k(code: Key) -> bool:
	return Input.is_physical_key_pressed(code)


func _mueve_teclas() -> bool:
	return _k(KEY_W) or _k(KEY_A) or _k(KEY_S) or _k(KEY_D)


func dir_input() -> Vector3:
	var v := Vector3((1.0 if _k(KEY_D) else 0.0) - (1.0 if _k(KEY_A) else 0.0), 0, (1.0 if _k(KEY_W) else 0.0) - (1.0 if _k(KEY_S) else 0.0))
	if v.length_squared() == 0.0:
		v = Vector3(0, 0, -1)
	var yw: float = yaw_a(P, lock.position) if LK() != null else cam_yaw
	return Vector3(v.x * -cos(yw) + v.z * sin(yw), 0, v.x * sin(yw) + v.z * cos(yw)).normalized()


func input(e: InputEvent) -> void:
	if fin or P == null or P.bot:
		return
	if e is InputEventKey and e.pressed and not e.echo:
		var k: Key = e.physical_keycode
		if k == KEY_W:
			if t_now - last_w < 0.3:
				sprint = true
			last_w = t_now
		elif k == KEY_SPACE:
			red_act("sal")
		elif k == KEY_SHIFT:
			# tocar = voltereta (al soltar); mantener = dash del elemento y despues su modo mantenido
			P.shift_t = t_now
			P.shift_fase = 0
		elif k == KEY_R:
			red_act("ult")
		elif k == KEY_C:
			red_act("c")
		elif k in [KEY_Q, KEY_E, KEY_F]:
			red_act("hab", [OS.get_keycode_string(k)])
		elif k == KEY_TAB:
			fijar()
			fijo = lock != null
		elif k == KEY_V:
			fijo = not fijo
			if fijo and not alive(lock):
				lock = cercano_r(P, 40.0)
			evento("RIVAL FIJADO" if fijo else "MOVIMIENTO LIBRE", Color("9ff3df"))
	elif e is InputEventKey and not e.pressed:
		if e.physical_keycode == KEY_W:
			sprint = false
		if e.physical_keycode == KEY_SHIFT:
			if P.shift_t > 0.0 and P.shift_fase == 0 and t_now - P.shift_t <= T_TOQUE:
				var dd := dir_input()
				var quieto := not _mueve_teclas()
				red_act("dash", [snappedf(dd.x, 0.0001), snappedf(dd.z, 0.0001), quieto, not quieto])
			P.shift_t = 0.0
			P.shift_fase = 0
			if P.manten != null:
				red_act("sman")
	elif e is InputEventMouseButton:
		if e.pressed:
			if e.button_index == MOUSE_BUTTON_LEFT:
				if forc != null and P in forc["p"]:
					red_act("forc")
				elif rmb:
					rg_q = 0.3
				else:
					lmb_q = 0.3
			elif e.button_index == MOUSE_BUTTON_RIGHT:
				if red_act("rc"):
					rmb = true
					return
				rmb = true
				red_act("g", [true])
			elif e.button_index == MOUSE_BUTTON_MIDDLE:
				fijar()
		elif e.button_index == MOUSE_BUTTON_RIGHT:
			rmb = false
			red_act("g", [false])
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens: float = float(Game.get("sens")) if Game.get("sens") != null else 1.0
		cam_yaw -= e.relative.x * 0.0028 * sens
		cam_pitch = clampf(cam_pitch + e.relative.y * 0.0024 * sens, -0.7, 0.85)


func fijar() -> void:
	if lock != null:
		lock = null
		return
	var best = null
	var bd := 1e9
	var fv := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	for e in EN:
		if e.dead:
			continue
		var d: Vector3 = e.position - P.position
		var s: float = d.length() - d.normalized().dot(fv) * 4.0
		if s < bd:
			bd = s
			best = e
	lock = best


func control_jugador(dt: float) -> void:
	if P.dead:
		return
	if habs.sx_on(P, "fear") and P.fear_from != null:
		var dfe := flat(P.position - P.fear_from)
		if dfe.length_squared() < 0.01:
			dfe = Vector3(0, 0, 1)
		P.mov = dfe.normalized() * 4.5
		P.yaw = atan2(dfe.x, dfe.z)
		P.guard = false
		return
	var mv := Vector3((1.0 if _k(KEY_D) else 0.0) - (1.0 if _k(KEY_A) else 0.0), 0, (1.0 if _k(KEY_W) else 0.0) - (1.0 if _k(KEY_S) else 0.0))
	if habs.sx_on(P, "invertido"):
		mv = -mv
	P.moving = mv.length_squared() > 0.0
	if alive(lock):
		var dl: float = lock.position.distance_to(P.position)
		cerca = dl < 7.5 if cerca else dl < 6.0
	else:
		cerca = false
	var yaw_ref: float = yaw_a(P, lock.position) if LK() != null else cam_yaw
	var foco = LK()
	if foco == null and not sprint and fijo:
		foco = cercano_r(P, 10.0)
	if P.moving:
		mv = mv.normalized()
		var w := Vector3(mv.x * -cos(yaw_ref) + mv.z * sin(yaw_ref), 0, mv.x * sin(yaw_ref) + mv.z * cos(yaw_ref))
		var velo := 1.9 if P.guard else (8.2 if sprint and P.est > 0.05 else 2.7 if foco != null else 4.4)
		P.mov = w * velo
		if foco == null and P.atk == null and not (P.guard and cercano_r(P, 12.0) != null):
			P.yaw = lerp_ang(P.yaw, atan2(P.mov.x, P.mov.z), minf(1.0, dt * 12.0))
		P.huye = (foco != null or P.guard) and mv.z < 0.0
	else:
		P.mov = null
		P.huye = false
	var reciente = obj_jug if (alive(obj_jug) and t_now - obj_jug_t < 3.0 and obj_jug.position.distance_to(P.position) < 12.0) else null
	var cara = foco if foco != null else ((reciente if reciente != null else cercano_r(P, 12.0)) if (not P.moving or P.guard) else null)
	if cara != null and P.atk == null and P.dash == null:
		P.yaw = lerp_ang(P.yaw, yaw_a(P, cara.position), minf(1.0, dt * (12.0 if P.moving else 7.0)))
	if rg_q > 0.0:
		rg_q -= dt
		if red_act("pat"):
			rg_q = 0.0
	if lmb_q > 0.0:
		lmb_q -= dt
		if P.dash != null:
			red_act("datk")
			lmb_q = 0.0
		elif P.atk == null and not ocupado(P):
			if red_act("atq", [false]):
				lmb_q = 0.0
	if rmb and not P.guard and not ocupado(P) and P.dash == null:
		red_act("g", [true])
	if P.shift_t > 0.0 and P.shift_fase == 0 and t_now - P.shift_t > T_TOQUE and _k(KEY_SHIFT):
		P.shift_fase = 1
		# luz no tiene dash de arranque: empieza a patinar de una
		if P.el != "luz":
			var dd := dir_input()
			if not _mueve_teclas():
				dd = P.fwd()
			red_act("dash", [snappedf(dd.x, 0.0001), snappedf(dd.z, 0.0001), false, false])
	if P.shift_t > 0.0 and P.shift_fase == 1 and P.dash == null and P.manten == null and _k(KEY_SHIFT):
		P.shift_t = 0.0
		P.shift_fase = 2
		red_act("man")
	if P.manten != null:
		P.guard = false
		if true:
			var dm: Vector3 = flat(P.mov).normalized() if P.moving and P.mov != null else P.fwd()
			P.mov = dm * MANT_V[P.el]
			P.yaw = lerp_ang(P.yaw, atan2(dm.x, dm.z), minf(1.0, dt * (18.0 if P.el == "aire" else 10.0)))


# ---------------- IA (mismas capacidades que el jugador) ----------------
## Hay algo (muro, bloque, pared de tierra) en la linea entre a y b
func linea_tapada(a: Vector3, b: Vector3) -> bool:
	var a2 := Vector2(a.x, a.z)
	var ab := Vector2(b.x, b.z) - a2
	var L2 := ab.length_squared()
	if L2 < 0.0001:
		return false
	var lista: Array = []
	for o in obst:
		lista.append([Vector2(o["p"].x, o["p"].z), float(o["r"]) + 0.25, float(o.get("h", 2.7))])
	var cols: Array = game.map.colliders if game and game.get("map") != null and game.map.get("colliders") != null else []
	for c in cols:
		lista.append([Vector2(float(c["x"]), float(c["z"])), float(c["r"]) + 0.45, float(c.get("h", 99.0))])
	for it in lista:
		var f: Vector2 = a2 - it[0]
		var r: float = it[1]
		if f.length() < r:
			continue
		var bq := 2.0 * f.dot(ab)
		var disc := bq * bq - 4.0 * L2 * (f.dot(f) - r * r)
		if disc < 0.0:
			continue
		var t := (-bq - sqrt(disc)) / (2.0 * L2)
		if t >= 0.0 and t <= 1.0 and lerpf(a.y, b.y, t) < float(it[2]) + 0.25:
			return true
	if Vector2(b.x, b.z).length() > arena_r + 1.6:
		return true
	return false


## El bot no esquiva todo el tiempo, y sus esquives van casi a ras del suelo (sin saltos altos que flotan)
func _ia_dash(e: C2Luchador, dir: Vector3, agacha := false) -> void:
	if t_now - float(e.ai.get("ult_dash", -9.0)) < 1.3 + randf() * 0.9:
		return
	dashear(e, dir, agacha)
	if e.dash != null:
		e.ai["ult_dash"] = t_now
		e.dash["bajo"] = true


func ia(e: C2Luchador, dt: float, T: C2Luchador) -> void:
	if e.has_meta("demo_quieto"):
		e.yaw = lerp_ang(e.yaw, atan2(T.position.x - e.position.x, T.position.z - e.position.z), 0.1)
		return
	if e.dead or T.dead or e.pasivo:
		return
	if habs.sx_on(e, "fear"):
		var dfe := flat(e.position - (e.fear_from if e.fear_from != null else T.position)).normalized()
		e.mov = dfe * 4.5
		e.yaw = atan2(dfe.x, dfe.z)
		e.guard = false
		return
	var ai := e.ai
	ai["t"] = ai.get("t", 0.0) + dt
	ai["calma"] = ai.get("calma", 0.0) + dt
	ai["pien"] = ai.get("pien", 0.0) - dt
	var d := flat(T.position - e.position)
	var dist := d.length()
	var dir_p := d.normalized()
	var lat := Vector3(-dir_p.z, 0, dir_p.x) * float(ai.get("strafe", 1.0))
	var multitud: bool = e.eq == 1 and AL.is_empty() and EN.filter(func(x): return not x.dead).size() >= 2
	if T.atk != null or e.atk != null or T.st == "hit" or e.st == "hit":
		ai["calma"] = 0.0
	if e.manten != null:
		ai["mant_t"] = ai.get("mant_t", 0.0) - dt
		var vm: Vector3
		if ai.get("mant_plan", "") == "acercar":
			vm = dir_p + lat * (0.35 if dist > 6.0 else 0.0)
		elif ai.get("mant_plan", "") == "huir":
			vm = -dir_p + lat * 0.6
		else:
			vm = lat + dir_p * (0.5 if dist > 5.0 else -0.4 if dist < 3.0 else 0.0)
		vm = vm.normalized()
		e.yaw = lerp_ang(e.yaw, atan2(vm.x, vm.z), minf(1.0, dt * 10.0))
		e.mov = vm * MANT_V[e.el]
		if ai["mant_t"] <= 0.0 or (ai.get("mant_plan", "") == "acercar" and dist < 2.4):
			habs.soltar_manten(e, true)
			ai["calma"] = 0.0
			if ai.get("mant_plan", "") == "acercar" and dist < 3.5:
				ai["golpe"] = 0.05
		return
	if e.atk == null and e.dash == null and not ocupado(e):
		e.yaw = lerp_ang(e.yaw, atan2(d.x, d.z), minf(1.0, dt * 8.0))
	if e.st == "hit" and e.racha >= 4 and e.g_hp >= 40.0 and randf() < dt * 4.0:
		romper_combo(e)
		return
	if ocupado(e):
		return
	if not ai.has("forc_rate"):
		ai["forc_rate"] = 5.0 + randf() * 3.0
	if ai.get("golpe", null) != null:
		ai["golpe"] -= dt
		if ai["golpe"] <= 0.0:
			ai["golpe"] = null
			if dist < 3.2:
				atacar(e)
	var D: Dictionary = e.ai.get("D", dif_de())
	if T.atk != null and dist < 3.6 and e.atk == null:
		if ai.get("want", null) != T.atk:
			ai["want"] = T.atk
			var r := randf()
			var mm := 0.6 if multitud else 1.0
			var ts: Array = T.atk_ts.slice(-4)
			var iv: Array = []
			for i in range(1, ts.size()):
				iv.append(ts[i] - ts[i - 1])
			var repite: bool = iv.size() >= 2 and (float(iv.max()) - float(iv.min())) < 0.15
			var pf: float = 0.0 if t_now < ai.get("perf_t", 0.0) else (D["perf"] + (D["rep"] if repite else 0.0)) * mm
			ai["plan"] = "perfecta" if r < pf else "bloquea" if r < pf + D["bloq"] * mm else "esquiva" if r < pf + (D["bloq"] + D["esq"]) * mm else "falla"
			if ai["plan"] == "perfecta":
				ai["perf_t"] = t_now + 3.0
			ai["lead"] = 0.05 + randf() * 0.12 if ai["plan"] == "perfecta" else maxf(0.05, 0.25 + randf() * 0.3 - D["lead"])
			if e.guard and ai["plan"] == "perfecta":
				poner_guardia(e, false)
		var falta: float = (T.atk["hits"][0] if not (T.atk["hits"] as Array).is_empty() else 0.0) - T.atk["t"]
		if ai.get("plan", null) != null and ai["plan"] != "falla" and falta <= ai["lead"]:
			if ai["plan"] == "esquiva" and not multitud and e.est > 0.3 and randf() < 0.35:
				_ia_dash(e, dir_p, true)
				ai["plan"] = "hecho"
			elif ai["plan"] == "esquiva" and not multitud and e.est > 0.3:
				_ia_dash(e, (lat - dir_p * 0.3).normalized())
				ai["golpe"] = 0.35
			elif not e.guard:
				poner_guardia(e, true)
			ai["plan"] = null
	elif T.st == "cast" and not ai.get("cast_visto", false) and dist < 15.0 and e.atk == null:
		ai["cast_visto"] = true
		var rr := randf()
		if T.ult_win != null and not T.ult_win["hit"]:
			if rr < 0.45 and e.est > 0.2:
				_luego(0.15 + randf() * 0.3, func(): if alive(e) and not ultis.activo(): _ia_dash(e, lat))
			return
		if rr < 0.35 and e.est > 0.3 and dist < 9.0:
			_ia_dash(e, lat)
		elif rr < 0.6 and dist < 9.0:
			poner_guardia(e, true)
	elif T.atk == null and e.guard and randf() < dt * 2.5:
		poner_guardia(e, false)
	if T.st != "cast":
		ai["cast_visto"] = false
	if e.atk != null or e.dash != null:
		return
	var TA = T.atk
	if TA != null and not TA["aereo"] and (TA["hits"] as Array).is_empty() and TA["t"] > TA["ultimo"] + 0.04 and ai.get("rec_visto", null) != TA and dist < 4.2 and (not multitud or turno == e or turno == null):
		ai["rec_visto"] = TA
		if randf() < (0.35 if multitud else 0.7):
			if e.guard:
				poner_guardia(e, false)
			if dist < 2.9:
				if atacar(e):
					ai["next_atk"] = 0.45
			elif e.est > 0.2:
				_ia_dash(e, dir_p)
				_luego(0.06, func(): if alive(e): atacar(e, true))
				ai["next_atk"] = 0.55
			return
	if e.guard and (T.atk != null or T.st == "cast") and dist < 4.5:
		e.mov = lat * 0.8
		ai["calma"] = 0.0
		return
	var expuesto: bool = T.st in ["parried", "broken", "stun", "down"]
	var puede: bool = not multitud or turno == e or turno == null
	if expuesto and puede:
		if e.guard:
			poner_guardia(e, false)
		if dist < 2.9:
			if atacar(e):
				ai["next_atk"] = 0.5
		elif dist < 9.0 and e.est > 0.25:
			_ia_dash(e, dir_p)
			ai["golpe"] = 0.1
		else:
			e.mov = dir_p * 5.2
		return
	if not multitud and not (ai.get("guardia_t", 0.0) > t_now):
		var recientes := e.atk_ts.filter(func(t): return t_now - t < 3.0).size()
		if ai.get("inter_n", 0) == 0:
			ai["inter_n"] = 2 + randi() % 3
		if recientes >= ai["inter_n"] and dist < 3.5 and T.atk == null and randf() < 0.5:
			ai["guardia_t"] = t_now + 1.5 + randf() * 1.6
			ai["inter_n"] = 0
			e.atk_ts = []
			ai["entrar"] = true
			ai["strafe"] = 1.0 if randf() < 0.5 else -1.0
	var en_guardia: bool = ai.get("guardia_t", 0.0) > t_now
	var presion := 0.0 if en_guardia else minf(1.0, ai["calma"] / 2.2)
	var quiero := 6.0 if en_guardia else ((1.9 if turno == e else 3.6) if multitud else 2.4 - presion * 0.9)
	var mv := Vector3.ZERO
	if dist > quiero + 0.4:
		mv += dir_p
	elif dist < quiero - 0.5:
		mv -= dir_p
	mv += lat * (1.0 if en_guardia else 0.55 * (1.0 - presion * 0.6))
	if randf() < dt * 0.5:
		ai["strafe"] = -float(ai["strafe"])
	e.mov = mv.normalized() * (1.6 if e.guard else 2.6 + presion * 1.2) if mv.length_squared() > 0.0 else null
	if dist > 7.5:
		e.mov = dir_p * 5.2
		if e.guard:
			poner_guardia(e, false)
	ai["next_atk"] = ai.get("next_atk", 1.0) - dt
	if multitud and turno == null and ai["next_atk"] <= 0.0:
		turno = e
		e.warn = {"t": 0.75, "red": randf() < 0.28}
		ai["next_atk"] = 0.75
	if e.warn != null:
		e.warn["t"] -= dt
		if e.warn["t"] > 0.0:
			return
	if ai["pien"] > 0.0:
		return
	ai["pien"] = 0.18 + randf() * 0.22
	var ruido := func() -> float: return (randf() - 0.5) * 0.5
	var pm := 0.35 if multitud else 1.0
	var ops: Array = []
	if puede and ai["next_atk"] <= 0.0 and dist < 2.9 and not en_guardia:
		ops.append(["atacar", 1.1 + presion + ruido.call()])
	if puede and dist < 2.4 and T.guard and T.atk == null and not en_guardia:
		ops.append(["patada", 0.75 + ruido.call()])
	if puede and dist > 3.4 and dist < 10.0 and e.est > 0.35 and not en_guardia:
		ops.append(["dashAtk", (0.45 + presion * 0.8 + (0.9 if ai.get("entrar", false) else 0.0) + ruido.call()) * pm])
	if dist < 3.0 and not e.guard and T.charge > 0.0:
		ops.append(["cubrir", 0.8 + ruido.call()])
	var vida := e.hp / e.hp_max
	if e.cds["R"] <= 0.0 and dist < 7.0 and T.dash == null and T.inv <= 0.0:
		ops.append(["R", (0.95 + (0.2 if T.hp / T.hp_max < 0.55 else 0.0) + (0.3 if T.st == "cast" or (T.atk != null and (T.atk["hits"] as Array).is_empty()) else 0.0) - (0.3 if T.st == "stun" else 0.0) + ruido.call()) * pm])
	if not multitud and e.est > 0.55 and MANT_V.has(e.el):
		if dist > 8.0:
			ops.append(["mantAcercar", 0.9 + ruido.call()])
		if vida < 0.35 and dist < 4.0:
			ops.append(["mantHuir", 0.75 + ruido.call()])
		if dist < 6.0:
			ops.append(["mantRodear", 0.3 + presion * 0.4 + ruido.call()])
	var mi_c: bool = e.modo_c != "" or (e.el == "aire" and e.charge > 0.0)
	if not multitud and e.cds["C"] <= 0.0 and not mi_c:
		var lejos: bool = e.el == "luz" or e.el == "tierra"
		var cs := (0.78 if dist < 14.0 else 0.3) if lejos else (0.82 if dist < 4.5 else 0.3)
		if T.modo_c != "":
			cs += 0.35
		if vida < 0.4:
			cs += 0.15
		ops.append(["cargar", cs + ruido.call() * 0.5])
	if e.modo_c != "" and dist > 4.6 and dist < 20.0 and ((e.modo_c == "tierra" and t_now > e.roca_t) or (e.modo_c == "luz" and e.luz_n > 0) or (e.modo_c == "oscuridad" and t_now > e.sombra_t)):
		ops.append(["distC", 0.95 + ruido.call()])
	for k in ["Q", "E", "F"]:
		if not e.kit.has(k) or e.cds[k] > 0.0 or e.en < habs.costo(e, k):
			continue
		var id: String = e.kit[k]
		var tp = habs.tipo(e.el, id)
		var rg = habs.alcance(e.el, id)
		var sc := -1.0
		if e.el == "tierra" and id == "g:0:1":
			if T.st == "cast" and dist > 4.0 and dist < 14.0:
				sc = 1.1
			elif dist > 1.8 and dist < 3.4 and T.dash == null:
				sc = 0.95
			elif vida < 0.4 and dist > 2.8 and dist < 7.0:
				sc = 0.85
			if sc > 0.0:
				ops.append([k, (sc + ruido.call() * 0.5) * pm])
			continue
		if tp == "DEF":
			if (T.atk != null and dist < 4.0) or (T.st == "cast" and dist < 9.0):
				sc = 1.0
			elif vida < 0.45:
				sc = 0.75
		elif tp == "CUR":
			if vida < 0.55:
				sc = 0.8 + (1.0 - vida) * 0.6
		elif tp == "MEJ":
			if dist < 4.5 and not expuesto:
				sc = 0.72 + presion * 0.3
		elif tp == "MOV":
			if dist > 6.5:
				sc = 0.82
			elif vida < 0.3 and dist < 3.0:
				sc = 0.75
		elif dist <= rg:
			sc = 0.7 + presion * 0.3
			if tp == "CON":
				sc += 0.25 if T.guard else 0.0
			if tp == "ARE":
				sc += 0.3 if T.guard else 0.0
			if tp == "DIR" and dist > 4.0:
				sc += 0.2
		if sc > 0.0 and tp != "DEF":
			if t_now < ai.get("hab_t", 0.0):
				continue
			var TA2 = T.atk
			var mia: bool = habs.sx_on(T, "marca") and T.marca_de == e
			var bueno: bool = (TA2 != null and (TA2["hits"] as Array).is_empty()) or T.st in ["cast", "stun", "parried", "broken", "hit"] or (mia and tp != "CON") or (tp == "CON" and not habs.sx_on(T, "marca") and TA2 == null and randf() < 0.35)
			if not bueno:
				sc -= 0.45
		if sc > 0.0:
			if (tp == "DIR" or tp == "ARE") and habs.sx_on(T, "marca") and T.marca_de == e:
				sc += 0.35
			if tp != "DEF" and e.en - habs.costo(e, k) < 25.0:
				sc -= 0.2
			var r = habs.RANGO_OK.get(tp, null)
			if r != null and (dist < r[0] or dist > r[1]):
				sc -= 0.1
			ops.append([k, (sc + ruido.call()) * pm])
	if ops.is_empty():
		return
	ops.sort_custom(func(x, y): return x[1] > y[1])
	var op: String = ops[0][0]
	if ops[0][1] < 0.62:
		return
	if op == "atacar":
		var red: bool = e.warn != null and e.warn["red"]
		e.warn = null
		if e.guard:
			poner_guardia(e, false)
		if atacar(e):
			if e.atk != null:
				e.atk["red"] = red
			ai["next_atk"] = 2.4 + randf() * 1.5 if multitud else 0.35 + randf() * 0.9
	elif op == "dashAtk":
		ai["entrar"] = false
		if e.guard:
			poner_guardia(e, false)
		_ia_dash(e, (dir_p + lat * 0.25).normalized())
		_luego(0.06, func(): if alive(e): atacar(e, true))
		ai["next_atk"] = 0.6
	elif op == "patada":
		if e.guard:
			poner_guardia(e, false)
		patada(e)
		ai["next_atk"] = 0.5
	elif op == "cubrir":
		poner_guardia(e, true)
	elif op == "R":
		if e.get_meta("sin_hab", false):
			return
		if e.guard:
			poner_guardia(e, false)
		ultis.ulti(e)
		ai["calma"] = 0.0
	elif op.begins_with("mant"):
		if e.get_meta("sin_hab", false):
			return
		if e.guard:
			poner_guardia(e, false)
		habs.iniciar_manten(e)
		if e.manten != null:
			ai["mant_plan"] = {"mantAcercar": "acercar", "mantHuir": "huir", "mantRodear": "rodear"}[op]
			ai["mant_t"] = 0.9 + randf() * 0.9 if ai["mant_plan"] == "rodear" else 1.2 + randf() * 1.4
	elif op == "cargar":
		if e.get_meta("sin_hab", false):
			return
		habs.activar_c(e)
	elif op == "distC":
		if e.guard:
			poner_guardia(e, false)
		atacar(e)
		ai["next_atk"] = 0.4
	elif op in ["Q", "E", "F"]:
		if e.get_meta("sin_hab", false):
			return
		if e.guard:
			poner_guardia(e, false)
		if habs.habilidad(e, op) and habs.tipo(e.el, e.kit[op]) != "DEF":
			var H: Array = e.ai.get("D", dif_de())["hab"]
			ai["hab_t"] = t_now + H[0] + randf() * (H[1] - H[0])
		ai["calma"] = 0.0


func _luego(t: float, fn: Callable) -> void:
	await get_tree().create_timer(t).timeout
	if is_instance_valid(self):
		fn.call()


# ---------------- actualizar luchador ----------------
func rm_off(name: String, t: float):
	var M = RM.get(name, null)
	if M == null:
		return null
	var ts: Array = M["ts"]
	var os: Array = M["os"]
	if t <= ts[0]:
		return Vector3(os[0][0], 0, os[0][1])
	for i in range(1, ts.size()):
		if t <= ts[i]:
			var u: float = (t - ts[i - 1]) / maxf(0.0001, ts[i] - ts[i - 1])
			return Vector3(lerpf(os[i - 1][0], os[i][0], u), 0, lerpf(os[i - 1][1], os[i][1], u))
	return Vector3(os[os.size() - 1][0], 0, os[os.size() - 1][1])


func actualizar(f: C2Luchador, dt: float) -> void:
	var p_ini := f.position
	f.inv = maxf(0.0, f.inv - dt)
	f.rec = maxf(0.0, f.rec - dt)
	if f.buf_salto > 0.0 and t_now < f.buf_salto and puede_cancelar(f):
		saltar(f)
	f.counter = maxf(0.0, f.counter - dt)
	f.hit_fl = maxf(0.0, f.hit_fl - dt)
	for k in ["Q", "E", "F"]:
		f.cds[k] = maxf(0.0, f.cds[k] - dt * f.k_cd)
	f.en = minf(EN_MAX, f.en + dt * EN_REGEN * (1.7 if f.atk == null and not f.guard and f.st != "cast" else 1.0))
	if f.charge > 0.0:
		f.charge -= dt
		f.luz_glow.light_energy = 6.0 + sin(t_now * 12.0) * 2.0
	else:
		f.luz_glow.light_energy = 0.0
	if f.atk == null and f.dash == null:
		if not habs.sx_on(f, "noRegen"):
			f.est = minf(1.0, f.est + dt * (-0.05 if sprint and f.jug and f.moving else 0.16))
	if not f.guard:
		f.g_hp = minf(100.0, f.g_hp + dt * (6.0 if f.huye else 14.0))
	if f.atk == null and f.st == "idle":
		f.post = maxf(0.0, f.post - dt * 6.0)
	if f.st_t > 0.0:
		f.st_t -= dt
		if f.st_t <= 0.0 and not f.dead:
			if f.st == "stun":
				f.post = 40.0
			f.st = "idle"
			f.play("Aire_M_Guardia", 0.2)
	if f.atk != null:
		var a: Dictionary = f.atk
		var R: Dictionary = a["rt"] if a["rt"] != null else {}
		var wk := 1.0
		if a["t"] < a["wu"]:
			wk = a["wk"] * R.get("w", 1.0)
		elif a["t"] > a["h0"] - 0.1 and a["t"] < a["h0"] + 0.03:
			wk = 1.45 * R.get("w", 1.0)
		elif a["t"] > a["ultimo"] + 0.05:
			wk = 0.82 * R.get("r", 1.0)
		elif a["t"] > a["h0"] + 0.03 and a["t"] < a["ultimo"] - 0.1:
			wk = R.get("g", 1.0)
		a["t"] += dt * SPD * wk
		f.m.set_ts(SPD * wk)
		if a.get("aviso", 0) == 1 and a["t"] >= a["h0"] - 0.34:
			a["aviso"] = 2
			_aviso_arma(f)
		if a["aereo"] and alive(a["tgt"]) and not a["tgt"].on_ground and not f.on_ground:
			var T: C2Luchador = a["tgt"]
			var kk := minf(1.0, dt * 9.0)
			var h := flat(T.position - f.position)
			var hl := h.length()
			if hl > 1.3:
				f.position += h.normalized() * (hl - 1.3) * kk
			f.yaw = yaw_a(f, T.position)
		if f.lunge != null:
			var L: Dictionary = f.lunge
			var stp := minf(dt, L["dur"] - L["t"])
			if stp > 0.0:
				f.position += L["dir"] * (L["rest"] / L["dur"] * stp)
				L["t"] += stp
			else:
				f.lunge = null
		var off = rm_off(a["name"], minf(a["t"], a["dur"]))
		if off != null:
			if f.rm_last != null:
				f.position += (off - f.rm_last).rotated(Vector3.UP, f.yaw)
			f.rm_last = off
		while f.atk != null and not (a["hits"] as Array).is_empty() and a["t"] >= a["hits"][0]:
			a["hits"].pop_front()
			if a["lanza"]:
				f.vel += f.fwd() * 1.5
			resolver_golpe(f)
		if f.atk != null and a["t"] >= a["dur"]:
			f.atk = null
			f.play("Aire_M_Guardia", 0.25)
			if turno == f:
				turno = null
			if not f.jug:
				f.ai["next_atk"] = maxf(f.ai.get("next_atk", 0.0), 0.4)
	if f.has_meta("giro"):
		# vuelta completa del dash de luz (dura un poco mas que el dash para que se alcance a ver)
		var gv: Array = f.get_meta("giro")
		var ug := (t_now - float(gv[0])) / 0.45
		if ug >= 1.0:
			f.m.rotation.y = 0.0
			f.remove_meta("giro")
		else:
			f.m.rotation.y = float(gv[1]) * TAU * smoothstep(0.0, 1.0, ug)
			if randf() < 0.6:
				habs.spr(habs.wp(f, "Spine2") + Vector3((randf() - 0.5) * 0.6, (randf() - 0.5) * 1.3, (randf() - 0.5) * 0.6), habs.COLS["luz"], 0.3, {"T": 0.5, "s1": 0.05, "op": 0.9})
	if f.dash != null:
		var ds: Dictionary = f.dash
		var D: Dictionary = ds["D"]
		ds["t"] += dt
		var u := minf(1.0, ds["t"] / D["t"])
		f.position = ds["from"] + ds["dir"] * (D["d"] * (1.0 - (1.0 - u) * (1.0 - u)))
		if D.has("h"):
			f.position.y = ds["from"].y + sin(u * PI) * D["h"] * (0.4 if ds["from"].y > 0.05 else 1.0) * (0.3 if ds.get("bajo", false) else 1.0)
		if LK() == null or not f.jug:
			if ds.get("clip", "") == "Arrancada":
				f.yaw = lerp_ang(f.yaw, atan2(ds["dir"].x, ds["dir"].z), 0.3)
		f.m.visible = not (D.get("sombra", false) and u < 0.95)
		dash_fx_tick(f, ds, u, dt)
		if u >= 1.0:
			dash_fx_fin(f, ds)
			f.dash = null
			f.dash_fin = t_now
			if ds["from"].y > 0.05:
				f.on_ground = false
				f.vy = 0.0
			else:
				f.position.y = 0.0
			f.m.visible = true
			f.rec = 0.2
			if D.has("h") and ds["from"].y <= 0.05:
				shake(0.15)
			if ds["atk"]:
				atacar(f, true)
	if f.dash == null:
		if f.on_ground and f.position.y > 0.01:
			f.on_ground = false
		if not f.on_ground:
			f.aire += dt
			f.vy -= 18.0 * dt
			f.position.y += f.vy * dt
			if f.position.y <= 0.0:
				var vz := f.vy
				f.position.y = 0.0
				f.vy = 0.0
				f.on_ground = true
				aterrizar(f, vz)
		f.position += f.vel * dt
		f.vel *= maxf(0.0, 1.0 - dt * (5.0 if f.on_ground else 1.2))
		if f.mov != null and f.atk == null and not ocupado(f):
			f.position += f.mov * dt * habs.vel_k(f)
	var r := Vector2(f.position.x, f.position.z).length()
	if r > arena_r:
		f.position.x *= arena_r / r
		f.position.z *= arena_r / r
	# barrido: si en este cuadro el movimiento cruza un muro (esquive rapido, empujon), se queda antes de el
	if f.position.y < 2.2:
		var a2 := Vector2(p_ini.x, p_ini.z)
		var ab := Vector2(f.position.x, f.position.z) - a2
		var L2 := ab.length_squared()
		if L2 > 0.0001:
			var t_min := 1.0
			for k in obst:
				var c2v := Vector2(k["p"].x, k["p"].z)
				var rr: float = k["r"]
				var fo := a2 - c2v
				if fo.length() < rr:
					continue
				var bq := 2.0 * fo.dot(ab)
				var disc := bq * bq - 4.0 * L2 * (fo.dot(fo) - rr * rr)
				if disc < 0.0:
					continue
				var tt := (-bq - sqrt(disc)) / (2.0 * L2)
				if tt >= 0.0 and tt < t_min:
					t_min = tt
			if t_min < 1.0:
				if OS.get_environment("MUROSDBG") != "":
					printerr("MURO frenado ", f.el)
				var q := a2 + ab * maxf(0.0, t_min - 0.02)
				f.position.x = q.x
				f.position.z = q.y
				f.vel = Vector3(0, f.vel.y, 0)
	for k in obst:
		var dd := flat(f.position - k["p"])
		var l := dd.length()
		if l < k["r"] and f.position.y < 2.2 and l > 0.0001:
			f.position += dd.normalized() * (k["r"] - l)
	f.rotation = Vector3(0, f.yaw, 0)
	f.m.avanzar(dt)
	_flinch(f, dt)
	_vivo(f, dt)


func _aviso_arma(f: C2Luchador) -> void:
	var ms: Array = []
	for mi in f.m.sw.find_children("*", "MeshInstance3D", true, false):
		var g := mi as MeshInstance3D
		var mt := StandardMaterial3D.new()
		mt.albedo_color = Color("ff2a10")
		mt.emission_enabled = true
		mt.emission = Color("ff2a10")
		mt.emission_energy_multiplier = 2.2
		g.material_overlay = mt
		ms.append(g)
	await get_tree().create_timer(0.42).timeout
	for g in ms:
		if is_instance_valid(g):
			g.material_overlay = null



## Vida procedural encima de la animacion: el torso se inclina al acelerar, frenar y girar,
## y la cabeza mira al enemigo fijado o al mas cercano que tengas delante
func _vivo(f: C2Luchador, dt: float) -> void:
	if not f.jug or f.m == null or f.m.posando or dt <= 0.0:
		return
	var sk: Skeleton3D = f.m.skel
	var V: Dictionary = f.get_meta("vivo", {})
	if V.is_empty():
		for n in ["Spine", "Spine1", "Neck", "Head"]:
			V[n] = sk.find_bone(f.m._hueso(n))
		V["p"] = f.position
		V["v"] = Vector3.ZERO
		V["yaw"] = f.yaw
		V["lf"] = 0.0
		V["ll"] = 0.0
		V["my"] = 0.0
		V["mp"] = 0.0
		f.set_meta("vivo", V)
	var vel: Vector3 = flat(f.position - V["p"]) / dt
	var acc: Vector3 = (vel - V["v"]) / dt
	var giro: float = wrapf(f.yaw - V["yaw"], -PI, PI) / dt
	V["p"] = f.position
	V["v"] = vel
	V["yaw"] = f.yaw
	var libre: bool = f.on_ground and f.dash == null and not f.st in ["aire", "down", "stun", "broken", "cast"] and not f.dead
	var fw := f.fwd()
	var rt := Vector3(-fw.z, 0, fw.x)
	var sp := minf(vel.length(), 8.0)
	# inclinacion: adelante al arrancar, atras al frenar; hacia dentro en las curvas
	var lf := clampf(acc.dot(fw) * 0.012 + sp * 0.012, -0.1, 0.16) if libre else 0.0
	var ll := clampf(-giro * sp * 0.018 + acc.dot(rt) * 0.006, -0.16, 0.16) if libre else 0.0
	V["lf"] = lerpf(V["lf"], lf, minf(1.0, dt * 6.0))
	V["ll"] = lerpf(V["ll"], ll, minf(1.0, dt * 6.0))
	# mirada
	var obj = LK()
	if obj == null:
		var bd := 9.0
		for o in rivales(f):
			var d: Vector3 = o.position - f.position
			var dl := flat(d).length()
			if dl < bd and flat(d).normalized().dot(fw) > 0.2:
				bd = dl
				obj = o
	var my := 0.0
	var mp := 0.0
	if obj != null and libre:
		var d2: Vector3 = (obj.position + Vector3(0, 1.4, 0)) - (f.position + Vector3(0, 1.6, 0))
		var fl := flat(d2)
		my = clampf(atan2(fl.dot(rt), fl.dot(fw)), -1.0, 1.0)
		mp = clampf(atan2(d2.y, maxf(0.5, fl.length())), -0.35, 0.3)
	V["my"] = lerpf(V["my"], my, minf(1.0, dt * 5.0))
	V["mp"] = lerpf(V["mp"], mp, minf(1.0, dt * 5.0))
	var gir := func(bi: int, B: Basis) -> void:
		if bi < 0:
			return
		var g: Transform3D = sk.get_bone_global_pose(bi)
		var par: Basis = sk.get_bone_global_pose(sk.get_bone_parent(bi)).basis.orthonormalized()
		var nb: Basis = B * g.basis.orthonormalized()
		sk.set_bone_pose_rotation(bi, (par.inverse() * nb).get_rotation_quaternion())
		sk.force_update_bone_child_transform(bi)
	# los ejes se toman en el espacio del esqueleto (el modelo ya mira hacia delante)
	var inv: Basis = sk.global_transform.basis.orthonormalized().inverse()
	var eF: Vector3 = (inv * rt).normalized()
	var eL: Vector3 = (inv * fw).normalized()
	var eU: Vector3 = (inv * Vector3.UP).normalized()
	for e in [["Spine", 0.5], ["Spine1", 0.5]]:
		var q := Basis(eF, -float(V["lf"]) * e[1]) * Basis(eL, float(V["ll"]) * e[1])
		gir.call(int(V[e[0]]), q)
	for e in [["Neck", 0.4], ["Head", 0.6]]:
		var q2 := Basis(eU, -float(V["my"]) * e[1]) * Basis(eF, float(V["mp"]) * e[1])
		gir.call(int(V[e[0]]), q2)

func _flinch(f: C2Luchador, dt: float) -> void:
	var F = f.flinch
	if F == null:
		return
	F["t"] += dt
	var u: float = F["t"] / 0.38
	if u >= 1.0:
		f.flinch = null
		return
	var a: float = F["k"] * sin(minf(1.0, u * 5.0) * PI / 2.0) * pow(1.0 - u, 1.6)
	for e in [["Spine", 0.22], ["Spine1", 0.22], ["Spine2", 0.2], ["Neck", 0.25], ["Head", 0.3]]:
		var bi := f.m.skel.find_bone("mixamorig_" + e[0])
		if bi < 0:
			continue
		var q := f.m.skel.get_bone_pose_rotation(bi)
		q = q * Quaternion(Vector3.RIGHT, -a * e[1]) * Quaternion(Vector3.FORWARD, -a * e[1] * 0.5 * F["lado"])
		f.m.skel.set_bone_pose_rotation(bi, q)


func aterrizar(f: C2Luchador, vz: float) -> void:
	if f.losa_caida:
		f.losa_caida = false
		shake(0.4)
		habs.v_polvo(f.position, 12, 1.6)
		for x in rivales(f):
			if alive(x) and hd(x.position, f.position) < 3.5:
				habs.herir(f, x, 20.0, {"stun": 1.0})
				tag(x, "ATURDIDO", habs.TIERRA_C)
	f.aire_n = 0
	if f.dead:
		return
	if f.st == "aire":
		f.st = "hit"
		f.st_t = 0.7
		f.play("Aire_M_Caida", 0.05, 1.2, true)
		shake(0.55 if vz < -10.0 else 0.2)
		if vz < -10.0:
			parar(0.08)
			cam_punch = 6.0
		return
	if f.atk != null and f.atk["remate"]:
		shake(0.5)
		return
	if f.atk != null and f.atk["aereo"]:
		f.atk = null
	if f.st == "hit":
		return
	if vz < -7.0 and f.atk == null:
		f.play("L_Aterrizaje", 0.06, 1.0, true)
		f.rec = 0.42
		if f.jug or f == lock:
			shake(minf(0.5, -vz * 0.04))
	elif f.atk == null:
		f.rec = 0.0


func animar(f: C2Luchador, dt: float) -> void:
	if f.manten != null:
		if f.el in ["rayo", "aire"]:
			f.play("Aire_M_Correr", 0.12)
			f.m.set_ts(1.5)
		elif f.el == "fuego":
			f.play("L_Vuelo", 0.2)
		elif f.el == "tierra":
			f.play("Aire_M_Guardia", 0.2)
		return
	if f.dead or f.atk != null or ocupado(f) or f.dash != null or forc != null and f in forc["p"]:
		return
	if not f.on_ground:
		if f.aire > 0.18 and f.rec <= 0.0:
			var n := "L_SaltoV" if f.salto_v else "Aire_M_SaltoAire"
			var ln: float = DUR.get(n, 1.0)
			f.m.play_at(n, clampf((3.0 - f.vy) / 9.0, 0.0, 1.0) * ln, 0.2)
		return
	var v: Vector3 = flat(f.mov) if f.mov != null else Vector3.ZERO
	var sp := v.length()
	if f.rec > 0.0 and sp < 0.3:
		return
	if sp < 0.3:
		if f.guard:
			f.play_keep("L_Guardia", 0.15)
			f.m.play_up("GU_R")
		else:
			f.play("Aire_M_Guardia" if en_combate(f) else "Aire_M_Reposo", 0.3)
			f.m.set_ts(1.0)
		return
	# velocidades naturales de cada animacion (lo que avanzan los pies), para que no troten
	if not en_combate(f):
		var corre := sp > 2.2
		f.play("Aire_M_Correr" if corre else "Aire_M_Caminar", 0.2)
		f.m.set_ts(clampf(sp / (3.38 if corre else 1.31), 0.75, 1.9 if corre else 1.4))
		return
	var fw := f.fwd()
	var rt := Vector3(-fw.z, 0, fw.x)
	var a := v.dot(fw) / sp
	var b := v.dot(rt) / sp
	var mn := ""
	var base := 1.0
	if sp > 3.5 and a > 0.5:
		mn = "Correr"
		base = 3.38
	elif absf(a) >= absf(b):
		mn = "Adelante" if a > 0.0 else "Atras"
		base = 1.31 if a > 0.0 else 1.59
	else:
		mn = "Der" if b > 0.0 else "Izq"
		base = 0.59
	var clip := "Aire_M_" + mn
	if f.guard:
		if mn != "Correr" and f.m.has("gw/GW_" + mn):
			clip = "gw/GW_" + mn
			base = 1.9
		else:
			clip = "L_" + mn
		f.play_keep(clip, 0.15)
		f.m.play_up("GU_R")
	else:
		# rapido: trote hacia adelante, retroceso y pasos laterales propios
		if sp > 2.0 and mn == "Adelante":
			clip = "Aire_M_Correr"
			base = 3.38
		elif sp > 1.8 and mn != "Correr" and f.m.has("gw/CJ_" + mn):
			clip = "gw/CJ_" + mn
			base = 3.7 if mn == "Atras" else 2.7
		f.play(clip, 0.15)
	f.m.set_ts(clampf(sp / base, 0.75, 2.2 if mn in ["Izq", "Der"] else (1.9 if clip == "Aire_M_Correr" else 1.5)))


func separar() -> void:
	var all := todos().filter(func(x): return not x.dead)
	for i in all.size():
		for j in range(i + 1, all.size()):
			var a: C2Luchador = all[i]
			var b: C2Luchador = all[j]
			var d := flat(b.position - a.position)
			var l := d.length()
			if l < 0.85 and l > 0.0001:
				var p := d * ((0.85 - l) / l / 2.0)
				a.position -= p
				b.position += p


# ---------------- cámara ----------------
func foco_cam():
	if LK() != null:
		return lock
	return cercano_r(P, 25.0)


func camara(dt: float) -> void:
	sk = maxf(0.0, sk - dt * 1.8)
	cam_punch *= maxf(0.0, 1.0 - dt * 5.0)
	var fov_obj := (70.0 if (P.dash != null or (sprint and P.moving and not P.guard)) else 62.0) + cam_punch
	cam.fov += (fov_obj - cam.fov) * minf(1.0, dt * 6.0)
	# Detras del hombro (como la camara de siempre del juego): la manejas tu con el mouse.
	# Solo si fijas a un rival con la tecla de fijar, gira para mirarlo.
	if LK() != null:
		cam_yaw = lerp_ang(cam_yaw, yaw_a(P, lock.position), minf(1.0, dt * 6.0))
	var cp := cos(cam_pitch)
	var dir := Vector3(sin(cam_yaw) * cp, -sin(cam_pitch), cos(cam_yaw) * cp)
	var der := Vector3(-cos(cam_yaw), 0, sin(cam_yaw))
	var piv_obj := P.position + Vector3(0, 1.48, 0)
	if cam_piv == null or (cam_piv as Vector3).distance_to(piv_obj) > 6.0:
		cam_piv = piv_obj
	cam_piv = (cam_piv as Vector3).lerp(piv_obj, 1.0 - exp(-dt * 18.0))
	var piv: Vector3 = cam_piv
	var D := 2.9
	var off := der * 0.45
	var p := piv - dir * D + off
	var mira := piv + dir * 30.0 + off
	if demo_vista != null:
		p = demo_vista[0]
		mira = demo_vista[1]
	if forc != null and P in forc["p"]:
		var vc := cam_forcejeo(P)
		p = vc[0]
		mira = vc[1]
	# no meterse en el piso ni en los objetos del mapa (columnas, casas, arboles)
	if p.y < 0.35:
		p.y = 0.35
	# si hay algo entre el personaje y la camara (muros, bloques, paredes de tierra), la camara se acerca por delante
	if demo_vista == null and not (forc != null and P in forc["p"]):
		var ori: Vector3 = piv
		var t_min := 1.0
		var a2 := Vector2(ori.x, ori.z)
		var b2 := Vector2(p.x, p.z)
		var ab := b2 - a2
		var L2 := ab.length_squared()
		if L2 > 0.0001:
			var lista: Array = []
			for o in obst:
				lista.append([Vector2(o["p"].x, o["p"].z), float(o["r"]) + 0.25, float(o.get("h", 2.7))])
			var cols: Array = game.map.colliders if game and game.get("map") != null and game.map.get("colliders") != null else []
			for c in cols:
				lista.append([Vector2(float(c["x"]), float(c["z"])), float(c["r"]) + 0.45, float(c.get("h", 99.0))])
			for it in lista:
				var c2v: Vector2 = it[0]
				var r: float = it[1]
				if c2v.distance_to(a2) < r:
					continue
				var f := a2 - c2v
				var bq := 2.0 * f.dot(ab)
				var cq := f.dot(f) - r * r
				var disc := bq * bq - 4.0 * L2 * cq
				if disc < 0.0:
					continue
				var t := (-bq - sqrt(disc)) / (2.0 * L2)
				if t < 0.0 or t >= t_min:
					continue
				if lerpf(ori.y, p.y, t) > float(it[2]) + 0.25:
					continue
				t_min = t
			# borde de la arena (murallas)
			var lim := arena_r + 1.6
			if Vector2(p.x, p.z).length() > lim and a2.length() < lim:
				var lo := 0.0
				var hi := 1.0
				for _i in 10:
					var md := (lo + hi) * 0.5
					if (a2 + ab * md).length() > lim:
						hi = md
					else:
						lo = md
				t_min = minf(t_min, lo + 0.05)
			if t_min < 1.0:
				var tt := maxf(0.0, t_min - 0.05)
				p = ori.lerp(p, tt)
				p.y = maxf(p.y, ori.y - 0.1)
	_tapar(dt)
	cam.global_position = p
	cam_mira = mira
	if p.distance_to(mira) > 0.01:
		cam.look_at(mira, Vector3.UP)
	if sk > 0.0:
		cam.global_position += Vector3((randf() - 0.5) * sk * 0.3, (randf() - 0.5) * sk * 0.3, 0)


var _tap: Array = []
var _tap_t := 0.0


## lo que queda entre la cámara y la pelea (copas de árboles, toldos) se oculta mientras estorba
func _tapar(dt: float) -> void:
	_tap_t -= dt
	if _tap_t > 0.0:
		return
	_tap_t = 0.2
	if _tap.is_empty() and game and is_instance_valid(game.map):
		for g in game.map.find_children("*", "GeometryInstance3D", true, false):
			var gi := g as GeometryInstance3D
			var bb := gi.get_aabb()
			if bb.size.length() < 40.0 and bb.size.length() > 0.3:
				var gb := gi.global_transform * bb
				if hd(gb.get_center(), P.position) < 24.0 and gb.end.y > 1.6 and gb.size.x < 14.0 and gb.size.z < 14.0:
					_tap.append({"n": gi, "v": true})
	var cp := cam.global_position
	# solo entre la cámara y el jugador, nunca lo que está delante
	var mid: Vector3 = (cam_piv as Vector3) if cam_piv != null else P.position + Vector3(0, 1.4, 0)
	for x in _tap:
		var gi: GeometryInstance3D = x["n"]
		if not is_instance_valid(gi):
			continue
		var bb := gi.global_transform * gi.get_aabb()
		var tapa: bool = bb.grow(0.4).has_point(cp) or bb.intersects_segment(cp, cp.lerp(mid, 0.85))
		if tapa == x["v"]:
			x["v"] = not tapa
			gi.visible = not tapa


func cleanup_tap() -> void:
	for x in _tap:
		if is_instance_valid(x["n"]):
			x["n"].visible = true


# ---------------- bucle ----------------
var _hp_prev := -1.0
var _herida_t := 0.0
## Cuando te dan: sonido de golpe y sangre que salta de ti
func _herida(d: float) -> void:
	if t_now - _herida_t > 0.15:
		_herida_t = t_now
		Sfx.play("hurt", -4.0)
	var n := clampi(int(d * 0.9), 8, 28)
	habs.nube(P.ctr() + Vector3(0, 0.15, 0), [Color(0.55, 0.02, 0.02), Color(0.38, 0.0, 0.0), Color(0.7, 0.05, 0.04)], n, {"normal": true, "sp": 3.6, "T": 0.6, "s": 0.13, "s1": 0.05, "g": 9.0, "r": 0.18, "up": 1.0})


func tick(dt0: float) -> void:
	if P == null:
		return
	if _hp_prev >= 0.0 and P.hp < _hp_prev - 1.5 and not P.dead:
		_herida(_hp_prev - P.hp)
	_hp_prev = P.hp
	var dt := minf(dt0, 1.0 / 20.0)
	if hs > 0.0:
		hs -= dt
		dt *= 0.06
	if lento > 0.0:
		lento -= dt
		dt *= 0.3
	t_now += dt
	if ultis.activo():
		var nuevo: bool = habs.get("U") != null
		ultis.paso(dt)
		if not nuevo:
			habs.tick(dt)
		_tick_fx(dt)
		hud.tick(dt)
		return
	if red != null:
		red.tick(dt)
	tick_forc(dt)
	tick_cuenta(dt)
	if cuenta > 0.0:
		P.mov = null
	elif P.bot:
		P.mov = null
		var t = cercano_r(P, 80.0)
		if t != null:
			ia(P, dt, t)
	else:
		control_jugador(dt)
	for a in AL:
		if a.red != "":
			continue
		a.mov = null
		if cuenta > 0.0 or a.dead:
			continue
		var ta = _obj_ia(a)
		if ta != null:
			ia(a, dt, ta)
	for e in EN:
		if e.red != "":
			continue
		e.mov = null
		if cuenta > 0.0:
			continue
		if AL.is_empty():
			ia(e, dt, P)
		else:
			var te = _obj_ia(e)
			if te != null:
				ia(e, dt, te)
	if modo == "practica":
		P.en = EN_MAX
		if P.dash == null:
			P.est = 1.0
		_tick_entreno()
	if turno != null and (not alive(turno) or ocupado(turno)):
		turno = null
	habs.tick(dt)
	for f in todos():
		var d2: float = dt * 0.12 if habs.sx_on(f, "tiempo") else dt
		animar(f, d2)
		actualizar(f, d2)
		habs.tick_sx(f, d2)
		habs.tick_c(f, d2)
		habs.tick_manten(f, d2)
	separar()
	_tick_fx(dt)
	camara(dt)
	hud.tick(dt)
	if fin:
		fin_t -= dt0
		if fin_t <= 0.0 and not has_meta("cerrado"):
			set_meta("cerrado", true)
			if game and game.has_method("c2_fin"):
				game.c2_fin(bool(get_meta("gano")))
