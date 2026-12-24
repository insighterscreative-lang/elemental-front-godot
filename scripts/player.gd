class_name Player
extends CharacterBody3D
## Jugador en tercera persona. Movimiento portado de updatePlayer() de la web:
## mismas velocidades, salto, gravedad, aceleracion y giro.

const JUMP_V := 5.6
const GRAVITY := 24.0
const SPEED := 7.2
const SPRINT := 16.0

## Dash por elemento: [distancia, duracion, enfriamiento]
const DASH := {
	"rayo": [6.5, 0.14, 1.8],
	"fuego": [5.6, 0.2, 1.2],
	"luz": [3.8, 0.15, 0.55],
	"oscuridad": [7.0, 0.2, 1.2],
	"aire": [6.0, 0.18, 1.2],
	"tierra": [5.0, 0.2, 1.6],
}

## Combos de cada arma (WP de la web): t=duracion, hit=momento del golpe.
## Combos de cada arma (WP de la web): t=duracion, hit=momento del golpe, pose=clip a usar.
const WP := {
	"espada": {"mode": "falloff", "combo": [
		{"t": 0.36, "hit": 0.14, "dmg": 24.0, "range": 2.75, "arc": 2.4, "pose": "fhA"},
		{"t": 0.36, "hit": 0.14, "dmg": 24.0, "range": 2.75, "arc": 2.4, "pose": "fhB"},
		{"t": 0.6, "hit": 0.28, "dmg": 44.0, "range": 3.0, "arc": 1.7, "pose": "fhC", "heavy": true}]},
	"lanza": {"mode": "single", "combo": [
		{"t": 0.26, "hit": 0.09, "dmg": 24.0, "range": 5.0, "arc": 0.55, "pose": "t1"},
		{"t": 0.26, "hit": 0.09, "dmg": 24.0, "range": 5.0, "arc": 0.55, "pose": "t2"},
		{"t": 0.42, "hit": 0.17, "dmg": 48.0, "range": 5.6, "arc": 0.6, "pose": "t3", "heavy": true}]},
	"martillo": {"mode": "aoe", "combo": [
		{"t": 0.7, "hit": 0.36, "dmg": 34.0, "range": 3.0, "arc": 1.7, "pose": "mA"},
		{"t": 0.66, "hit": 0.32, "dmg": 30.0, "range": 2.9, "arc": 2.2, "pose": "mB"}]},
	"dagas": {"mode": "single", "combo": [
		{"t": 0.16, "hit": 0.06, "dmg": 9.0, "range": 1.85, "arc": 1.2, "pose": "d1"},
		{"t": 0.16, "hit": 0.06, "dmg": 9.0, "range": 1.85, "arc": 1.2, "pose": "d2"},
		{"t": 0.16, "hit": 0.06, "dmg": 9.0, "range": 1.85, "arc": 1.2, "pose": "d3"},
		{"t": 0.28, "hit": 0.12, "dmg": 18.0, "range": 1.95, "arc": 1.4, "pose": "d4", "heavy": true}]},
	"arco": {"mode": "ranged", "cd": 0.9, "dmg": 24.7, "speed": 55.0},
	"punos": {"mode": "single", "combo": [
		{"t": 0.8, "hit": 0.43, "dmg": 30.0, "range": 2.9, "arc": 1.3, "pose": "pu1"},
		{"t": 0.8, "hit": 0.43, "dmg": 30.0, "range": 2.9, "arc": 1.3, "pose": "pu2"},
		{"t": 1.2, "hit": 0.6, "dmg": 48.0, "range": 3.0, "arc": 1.8, "pose": "pu3", "heavy": true}]},
}
## Pose -> [clip, escala de tiempo] (XB_FH.map de la web)
const POSE := {
	"fhA": ["slash", 1.45], "fhB": ["slash5", 1.45], "fhC": ["slash3", 1.25],
	"t1": ["thrust", 1.5], "t2": ["thrust", 1.6], "t3": ["thrust", 1.15],
	"mA": ["slash3", 1.05], "mB": ["spin", 1.0], "m3": ["slam", 1.3],
	"d1": ["slash5", 2.3], "d2": ["slash", 2.3], "d3": ["slash5", 2.5], "d4": ["slash3", 1.75],
	"a1v1": ["a1v1", 1.0], "a1v2": ["a1v2", 1.0], "a1v3": ["a1v3", 1.0], "a1v4": ["a1v4", 1.0], "a1v5": ["a1v5", 1.0],
	"a2v1": ["a2v1", 1.0], "a2v2": ["a2v2", 1.0], "a2v3": ["a2v3", 1.0], "a2v4": ["a2v4", 1.0], "a2v5": ["a2v5", 1.0],
	"a3v1": ["a3v1", 1.0], "a3v2": ["a3v2", 1.0], "a3v3": ["a3v3", 1.0], "a3v4": ["a3v4", 1.0], "a3v5": ["a3v5", 1.0],
	"a4v1": ["a4v1", 1.0], "a4v2": ["a4v2", 1.0], "a4v3": ["a4v3", 1.0], "a4v4": ["a4v4", 1.0],
}
## Rayo usa sus propios ataques de Blender en el mismo orden que la web
const POSE_RAYO := {"fhA": ["slash", 1.45], "fhB": ["slash5", 1.45], "fhC": ["slash3", 1.25]}
## Caballero de aire con espada: ataques propios hechos en Blender (rig nuevo).
## Clic 1 = ataque 1, clic 2 = ataque 2, clic 3 = ataque 3, clic 4 = ataque 4;
## cada clic usa una de sus versiones al azar.
## hits = momentos de cada impacto dentro del clip (s)
const AIRE := [
	[
		{"t": 0.733, "hit": 0.46, "hits": [0.46], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a1v1"},
		{"t": 0.733, "hit": 0.25, "hits": [0.25], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a1v2"},
		{"t": 0.6, "hit": 0.333, "hits": [0.333], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a1v3"},
		{"t": 0.733, "hit": 0.333, "hits": [0.333, 0.6], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a1v4"},
		{"t": 0.6, "hit": 0.267, "hits": [0.267], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a1v5"}],
	[
		{"t": 1.067, "hit": 0.267, "hits": [0.267, 0.6, 0.967], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a2v1"},
		{"t": 1.067, "hit": 0.23, "hits": [0.23, 0.633], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a2v2"},
		{"t": 0.6, "hit": 0.3, "hits": [0.3, 0.5], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a2v3"},
		{"t": 1.067, "hit": 0.333, "hits": [0.333, 0.667], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a2v4"},
		{"t": 1.433, "hit": 0.667, "hits": [0.667, 1.167], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a2v5"}],
	[
		{"t": 1.133, "hit": 0.375, "hits": [0.375], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a3v1"},
		{"t": 1.667, "hit": 1.567, "hits": [1.567], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a3v2"},
		{"t": 1.2, "hit": 0.792, "hits": [0.792], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a3v3"},
		{"t": 1.333, "hit": 0.5, "hits": [0.5, 0.9], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a3v4"},
		{"t": 1.333, "hit": 0.7, "hits": [0.7], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a3v5"}],
	[
		{"t": 1.733, "hit": 0.9, "hits": [0.9], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a4v1"},
		{"t": 1.6, "hit": 1.0, "hits": [1.0], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a4v2"},
		{"t": 1.467, "hit": 0.767, "hits": [0.767], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a4v3"},
		{"t": 1.533, "hit": 0.467, "hits": [0.467, 0.667, 1.133], "dmg": 26.0, "range": 2.9, "arc": 2.4, "pose": "a4v4"}],
]


## El caballero de aire con espada y su modelo nuevo usa los ataques de AIRE
static func air_set(e: String, wp: String, mdl) -> bool:
	return e == "aire" and wp == "espada" and mdl != null and mdl.has_anim("a1v1")


## Pasos del combo del aire: una version de cada ataque
static func air_steps() -> Array:
	var r := []
	for v in AIRE:
		r.append(v[randi() % v.size()])
	return r


## Version del ataque i sin repetir: salen todas antes de volver a empezar,
## y al empezar de nuevo no sale primero la ultima que se uso
static func air_pick(i: int, bags: Dictionary) -> Dictionary:
	var vs: Array = AIRE[i]
	var bag: Array = bags.get(i, [])
	if bag.is_empty():
		bag = range(vs.size())
		bag.shuffle()
		var last := int(bags.get("last%d" % i, -1))
		if bag.size() > 1 and bag[bag.size() - 1] == last:
			bag.reverse()
	var j: int = bag.pop_back()
	bags[i] = bag
	bags["last%d" % i] = j
	return vs[j]


## Codigo de red de un paso del aire (100 + ataque*10 + version)
static func air_code(st: Dictionary) -> int:
	for i in AIRE.size():
		var j: int = AIRE[i].find(st)
		if j >= 0:
			return 100 + i * 10 + j
	return 0


## Proximo impacto del golpe (los ataques del aire tienen varios)
static func next_hit(atk: Dictionary) -> float:
	var st: Dictionary = atk["step"]
	var hs: Array = st.get("hits", [])
	var i := int(atk.get("hi", 0))
	if hs.is_empty() or i >= hs.size():
		return float(st["hit"])
	return float(hs[i])


## Marca un impacto hecho; devuelve true cuando ya no quedan
static func adv_hit(atk: Dictionary) -> bool:
	var hs: Array = (atk["step"] as Dictionary).get("hits", [])
	atk["hi"] = int(atk.get("hi", 0)) + 1
	return hs.is_empty() or int(atk["hi"]) >= hs.size()

var el := "luz"
var air_bags := {}
var weapon := "espada"
var yaw := PI
var vy := 0.0
var on_ground := true
var jumps := 0
var max_jumps := 1
var hp := 200.0
var ult := 0.0
var cds := {"q": 0.0, "e": 0.0}
var armor_t := 0.0
var cast_t := 0.0
var max_hp := 200.0
var mana := 100.0
var max_mana := 100.0
var stam := 100.0
var stam_delay := 0.0
var dash_cd := 0.0
var dash_max := 1.0
var dash := {}  # {dir, v, t}
var blocking := false
var block_at := -9.0
var block_rel := -9.0  # cuando solto el bloqueo (el perfecto exige medio segundo sin bloquear)
var sprint := false
var fly := false
var fly_armed := false
var d_ht := 0.0
var fly_snd := 0.0
var dead := false
## Escalera de una torre del Bastion (pl.climb de la web)
var climb := {}
var atk := {}  # ataque en curso {step, t, done, queued}
var blk_hit_t := -9.0  # ultimo golpe recibido en la guardia
var ranged_cd := 0.0
var inv := 0.0
var hurt_t := 0.0
var sx := {}
var stun_t := 0.0
var root_t := 0.0
var launch_v := Vector3.ZERO
var launch_t := 0.0
var burn := 0.0
var burn_dps := 0.0
var burn_tick := 0.5
var poison := 0.0
var shock := 0.0  # electrificado: 3 de dano cada medio segundo
var shock_tick := 0.5
var poison_tick := 0.5
var imbue_t := 0.0
var imb_cd := 0.0
var guard := 100.0
var _chg_hits := 0
var guard_delay := 0.0
var guard_broken_t := 0.0
var d_mode := false
var knives := 6
var knife_t := 0.0
var game
var combo := 0
var combo_t := 0.0

var cam: CameraRig
var model: CharacterModel
var input_enabled := true
var lock_yaw := false  # solo para capturas de prueba
## Companero en linea (cooperativo): lo mueve la red, no el teclado
var remote_pid := ""
var remote_el := "luz"
var remote_sw := "el"
var nick := ""
var _tag: Label3D
## Entrada simulada (para la prueba automatica)
var sim_move := Vector2.ZERO
var sim_jump := false
var sim_block := false


func _ready() -> void:
	var cs := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.38
	sh.height = 1.8
	cs.shape = sh
	cs.position.y = 0.9
	add_child(cs)
	floor_snap_length = 0.45
	floor_max_angle = deg_to_rad(50)
	if remote_pid != "":
		collision_layer = 0
		collision_mask = 1
		input_enabled = false
		set_element(remote_el, remote_sw)
		_tag = Label3D.new()
		_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_tag.no_depth_test = true
		_tag.fixed_size = true
		_tag.pixel_size = 0.0011
		_tag.font = WUI.inter(true)
		_tag.font_size = 22
		_tag.outline_size = 6
		_tag.modulate = Color("e9c46a")
		_tag.position.y = 2.25
		add_child(_tag)
	else:
		set_element(Game.sel_el)


func set_element(e: String, sw := "") -> void:
	el = e
	if model:
		model.queue_free()
	model = CharacterModel.new()
	add_child(model)
	model.setup(CharacterModel.kind_for(e, weapon))
	model.rotation.y = yaw
	model.set_weapon(weapon, e, sw if sw != "" else str(Game.cust_of(e).get("sw", "el")))


## Cambia de arma; si el modelo debe ser otro (rayo con o sin espada) lo rehace
func equip_weapon(w: String) -> void:
	weapon = w
	if model == null or model.kind != CharacterModel.kind_for(el, w):
		set_element(el)
	else:
		model.set_weapon(w, el, str(Game.cust_of(el).get("sw", "el")))


## Companero remoto (coopMateTick de la web): sigue la presencia de la red
func _remote_tick(dt: float) -> void:
	var P: Dictionary = game.net.others.get(remote_pid, {}) if game and game.net else {}
	var pe := str(P.get("el", el))
	var pw := str(P.get("wp", weapon))
	if Game.EL.has(pe) and (pe != el or (WP.has(pw) and pw != weapon)):
		weapon = pw if WP.has(pw) else weapon
		set_element(pe, str(P.get("sw", "el")))
	nick = str(P.get("nk", ""))
	if _tag:
		_tag.text = nick.to_upper() if nick != "" else "COMPAÑERO"
		_tag.visible = not dead
	var old := global_position
	if P.has("x"):
		var k := minf(1.0, dt * 14.0)
		var tp := Vector3(float(P["x"]), float(P.get("y", 0.0)), float(P["z"]))
		if global_position.distance_to(tp) > 12.0:
			global_position = tp
		else:
			global_position += (tp - global_position) * k
		yaw = lerp_angle(yaw, float(P.get("yaw", 0.0)), k)
	velocity = (global_position - old) / maxf(dt, 0.001)
	velocity.y = 0.0
	on_ground = float(P.get("y", 0.0)) < 0.35 or absf(velocity.y) < 0.1
	hp = float(P.get("hp", hp))
	blocking = int(P.get("blk", 0)) == 1
	imbue_t = 1.0 if int(P.get("imb", 0)) == 1 else 0.0
	var pdead := int(P.get("dead", 0)) == 1
	if pdead and not dead:
		dead = true
		atk = {}
		if model and model.has_anim("death"):
			model.play("death", 0.1)
		else:
			visible = false
	elif not pdead and dead:
		dead = false
		visible = true
		if model:
			model.cur = ""
	if dead:
		return
	if not atk.is_empty():
		atk["t"] = float(atk["t"]) + dt
		_drive_attack()
		if float(atk["t"]) >= float((atk["step"] as Dictionary)["t"]):
			atk = {}
			if model:
				model.cur = ""
	if model:
		model.rotation.y = yaw
	_animate(Vector3.ZERO, velocity)


## Ataque del companero (evento "a"): solo la animacion
func remote_attack(s) -> void:
	var W: Dictionary = WP.get(weapon, WP["espada"])
	var steps: Array = W.get("combo", [])
	if steps.is_empty() or dead:
		return
	var i := int(s) if (s is float or s is int) else 0
	atk = {"step": steps[clampi(i, 0, steps.size() - 1)], "t": 0.0, "done": true}
	Sfx.swing((atk["step"] as Dictionary).get("heavy", false), weapon)
	_drive_attack()


func fwd_of(a: float) -> Vector3:
	return Vector3(sin(a), 0, cos(a))


func _physics_process(dt: float) -> void:
	if remote_pid != "":
		_remote_tick(dt)
		return
	dash_cd -= dt
	combo_t -= dt
	inv -= dt
	hurt_t -= dt
	armor_t -= dt
	cast_t -= dt
	cds["q"] = float(cds["q"]) - dt
	cds["e"] = float(cds["e"]) - dt
	stam_delay -= dt
	stun_t -= dt
	root_t -= dt
	imb_cd -= dt
	if game and game.abk:
		game.abk.guard_regen(self, dt, blocking)
	if knives < 6:
		knife_t -= dt
		if knife_t <= 0.0:
			knives += 1
			knife_t = 1.2
	if imbue_t > 0.0:
		imbue_t -= dt
		if el == "rayo" and game:
			var vr := VfxRayo.get_for(game)
			if vr:
				vr.blade_on(self)
		elif el == "fuego" and game and VfxFuego.get_for(game):
			VfxFuego.get_for(game).blade_on(self)
		elif randf() < 0.5 and game and model:
			var wp := model.weapon_r.global_position if model.weapon_r else global_position + Vector3(0, 1.3, 0)
			Fx.burst(game, wp + Vector3(randf_range(-0.2, 0.2), randf_range(-0.1, 0.6), randf_range(-0.2, 0.2)), Game.el_color(el), 1, 1.0, 0.3, 0.15)
	launch_t -= dt
	if game and game.abk:
		game.abk.tick_status(self, dt)
	_dots(dt)
	mana = minf(max_mana, mana + 9.0 * dt)
	var regen_ok: bool = float(sx.get("noRegen", 0.0)) <= 0.0
	if stam_delay <= 0.0 and regen_ok:
		stam = minf(100.0, stam + (16.0 if on_ground else 5.0) * (1.0 + 0.08 * Game.card_lv(self, "alie")) * dt)

	var cam_yaw := cam.yaw if cam else yaw
	var f := fwd_of(cam_yaw)
	var r := Vector3(-f.z, 0, f.x)
	var mx := 0.0
	var mz := 0.0
	var want_jump := false
	var want_dash := false
	var held_dash := false
	var stunned := stun_t > 0.0
	var no_atk: bool = stunned or float(sx.get("noAtk", 0.0)) > 0.0 or float(sx.get("fear", 0.0)) > 0.0
	if input_enabled and not dead:
		mx = Input.get_action_strength("k_right") - Input.get_action_strength("k_left") + sim_move.x
		mz = Input.get_action_strength("k_up") - Input.get_action_strength("k_down") + sim_move.y
		want_jump = (Input.is_action_just_pressed("k_jump") or sim_jump) and not stunned and root_t <= 0.0 and float(sx.get("noJump", 0.0)) <= 0.0
		var dash_ok: bool = not stunned and root_t <= 0.0 and float(sx.get("noDash", 0.0)) <= 0.0
		want_dash = Input.is_action_just_pressed("k_dash") and dash_ok
		held_dash = Input.is_action_pressed("k_dash") and dash_ok
		var was := blocking
		var blk_down: bool = Input.is_action_pressed("m_blk") or sim_block
		var now_b := Time.get_ticks_msec() / 1000.0
		# Como la web: bloquear corta la recuperacion del golpe propio
		if blk_down and not atk.is_empty() and dash.is_empty() and not stunned:
			var hs := float((atk["step"] as Dictionary).get("hit", 0.0))
			if float(atk["t"]) >= hs + 0.03:
				atk = {}
		blocking = blk_down and atk.is_empty() and dash.is_empty() and not stunned and float(sx.get("noBlk", 0.0)) <= 0.0 and guard_broken_t <= 0.0
		if blocking and not was:
			block_at = now_b if now_b - block_rel > 0.5 else -9.0
		elif was and not blocking:
			block_rel = now_b
		if Input.is_action_just_pressed("m_atk") and not no_atk:
			_attack(cam_yaw)
		if Input.is_action_just_pressed("k_q") and weapon == "dagas":
			d_mode = not d_mode
			Fx.number(game, global_position + Vector3(0, 2.3, 0), "LANZAR" if d_mode else "CORTAR", Color.WHITE)
		if Input.is_action_just_pressed("k_c") and not stunned:
			_imbue()
		if game and game.abil and not stunned:
			if Input.is_action_just_pressed("k_e"):
				game.abil.try_ability("q")
			elif Input.is_action_just_pressed("k_f"):
				game.abil.try_ability("e")
			elif Input.is_action_just_pressed("k_r"):
				game.abil.try_ability("r")
	sim_jump = false
	var move := f * mz + r * mx
	if move.length_squared() > 1.0:
		move = move.normalized()
	if float(sx.get("fear", 0.0)) > 0.0 and sx.has("_ff"):
		var q: Vector3 = sx["_ff"]
		move = Vector3(global_position.x - q.x, 0, global_position.z - q.z).normalized()
	if float(sx.get("tether", 0.0)) > 0.0 and sx.has("_tt") and is_instance_valid(sx["_tt"]):
		var q2: Vector3 = (sx["_tt"] as Node3D).global_position
		var tv := Vector3(global_position.x - q2.x, 0, global_position.z - q2.z)
		if tv.length() > 6.0 and move.dot(tv) > 0.0:
			var tn := tv.normalized()
			move -= tn * move.dot(tn)
	if stunned or root_t > 0.0:
		move = Vector3.ZERO
	if game and game.get("siege") and is_instance_valid(game.siege) and game.siege.lock_move():
		move = Vector3.ZERO
	if game and is_instance_valid(game.map) and game.map.has_method("tower_tick"):
		var tc: int = game.map.tower_tick(self, move, dt, want_jump)
		if model:
			model.climb_ik = game.map.climb_targets(self) if tc == 1 else {}
		if tc == 1:
			if model:
				model.rotation.y = yaw
				model.play("walk", 0.15, 1.3 * float(climb.get("v", 0.0)))
			return
		if tc == 2:
			want_jump = false

	# Mantener el dash un segundo: el rayo corre y el fuego vuela (pl.dHT de la web)
	if want_dash and el in ["rayo", "fuego"]:
		fly_armed = true
	if not held_dash:
		fly_armed = false
		d_ht = 0.0
	else:
		d_ht += dt
	fly = el == "fuego" and held_dash and fly_armed and d_ht >= 1.0 and dash.is_empty() and stam > 0.0
	sprint = el == "rayo" and held_dash and fly_armed and d_ht >= 1.0 and dash.is_empty() and stam > 0.0
	if sprint:
		stam = maxf(0.0, stam - 48.0 * dt)
		stam_delay = 1.3
	if el == "rayo" and (sprint or not dash.is_empty()) and game:
		var vr := VfxRayo.get_for(game)
		if vr:
			vr.run(self)
	if fly:
		stam = maxf(0.0, stam - 30.0 * dt)
		stam_delay = 1.3

	if want_dash:
		_start_dash(move if move.length_squared() > 0.0 else f)

	if want_jump and dash.is_empty() and (on_ground or jumps < max_jumps):
		vy = JUMP_V
		on_ground = false
		Sfx.play("jump")
		jumps += 1
		BotStyle.rec("jumps")
		if model:
			model.play("jump", 0.1)

	var speed: float = (SPRINT if sprint else SPEED) * (game.abk.slow_k(self) if game and game.abk else 1.0)
	if blocking:
		speed *= 0.45
	if not atk.is_empty():
		speed = 0.0

	var hv := Vector3(velocity.x, 0, velocity.z)
	if launch_t > 0.0:
		hv = launch_v
	elif not dash.is_empty():
		var d: Vector3 = dash["dir"]
		hv = d * float(dash["v"])
		dash["t"] = float(dash["t"]) - dt
		# Estela de fuego en el suelo al esquivar
		if el == "fuego" and game:
			var vf := VfxFuego.get_for(game)
			if vf:
				vf.run(self)
		if float(dash["t"]) <= 0.0:
			dash = {}
	elif not atk.is_empty() and model and model.has_rm(str((atk["step"] as Dictionary).get("pose", ""))):
		# Ataques con avance propio (caballero de aire): el personaje avanza lo que avanza el clip
		var rd: Vector3 = model.take_rm()
		if root_t > 0.0:
			rd = Vector3.ZERO
		hv.x = rd.x / maxf(dt, 0.0001)
		hv.z = rd.z / maxf(dt, 0.0001)
	elif not atk.is_empty() and float(atk["t"]) < float((atk["step"] as Dictionary).get("hit", 0.0)) and root_t <= 0.0:
		# Paso hacia adelante con cada golpe (la web avanza pl.pos hasta el momento del golpe)
		var st: Dictionary = atk["step"]
		var adv := 3.0 if st.get("heavy", false) else (1.4 if weapon == "martillo" else 2.4)
		var fw := fwd_of(yaw)
		hv.x = fw.x * adv
		hv.z = fw.z * adv
	else:
		var tv: Vector3 = move * speed
		var k := 1.0 - exp(-dt * (14.0 if on_ground else 4.0))
		hv.x += (tv.x - hv.x) * k
		hv.z += (tv.z - hv.z) * k

	if fly:
		# Vuelo de fuego: sube hasta unos 6.5 m y avanza con los chorros
		on_ground = false
		var tvy := 4.2 if global_position.y < 6.5 else 0.0
		vy += (tvy - vy) * (1.0 - exp(-dt * 5.0))
		var fd: Vector3 = move if move.length_squared() > 0.0 else f
		var kf := 1.0 - exp(-dt * 5.0)
		hv.x += (fd.x * 10.5 - hv.x) * kf
		hv.z += (fd.z * 10.5 - hv.z) * kf
		fly_snd -= dt
		if fly_snd <= 0.0:
			fly_snd = 0.3
			Sfx.play("fire", -8.0)
		var vf := VfxFuego.get_for(game) if game else null
		if vf:
			vf.run(self)
		elif game and randf() < 0.5:
			Fx.burst(game, global_position + Vector3(0, 0.6, 0), Game.el_color("fuego"), 3, 2.0, 0.3, 0.2)
	else:
		vy -= GRAVITY * dt
	velocity = Vector3(hv.x, vy, hv.z)
	move_and_slide()
	# Dentro del escenario (resolveCircle de la web)
	var hr := Vector2(global_position.x, global_position.z).length()
	if hr > Game.arena_r and not (game and game.siege):
		global_position.x *= Game.arena_r / hr
		global_position.z *= Game.arena_r / hr
	if is_on_floor():
		if not on_ground and vy < -2.0 and model:
			model.play("idle", 0.15)
		on_ground = true
		jumps = 0
		vy = 0.0
	else:
		on_ground = false
		if vy < 0.0:
			vy = velocity.y

	# Giro del cuerpo como en God of War: siempre mira hacia adelante (hacia
	# donde mira la camara), tambien al esquivar o caminar hacia atras. Solo al
	# correr a toda velocidad gira hacia donde corre.
	var aiming := blocking or not atk.is_empty()
	var ty := cam_yaw
	if sprint and not aiming and dash.is_empty() and move.length_squared() > 0.01:
		ty = atan2(move.x, move.z)
	if not lock_yaw:
		yaw = lerp_angle(yaw, ty, 1.0 - exp(-dt * (25.0 if aiming else 12.0)))
	if model:
		model.rotation.y = yaw
	_tick_attack(dt)
	_animate(move, hv)


func _start_dash(d: Vector3) -> void:
	if dash_cd > 0.0 or not dash.is_empty():
		return
	BotStyle.rec("dash")
	var p: Array = DASH.get(el, DASH["luz"])
	var dist: float = p[0]
	var dur: float = p[1]
	dash = {"dir": d.normalized(), "v": dist / dur, "t": dur}
	dash_cd = p[2] * (1.0 - 0.08 * Game.card_lv(self, "prop")) * (game.powers.dash_k() if game and game.powers and Game.sel_mode == "oleadas" else 1.0)
	dash_max = dash_cd
	Sfx.play("dash")
	if game and game.abk:
		game.abk.sparks_hit(self)


func _attack(cam_yaw: float) -> void:
	if dead or model == null:
		return
	var W: Dictionary = WP.get(weapon, WP["espada"])
	if float(sx.get("rock", 0.0)) > 0.0 and sx.has("_rk") and game and game.abk:
		yaw = cam_yaw
		game.abk.rock_throw(self)
		return
	if W["mode"] == "ranged":
		_shoot(cam_yaw)
		return
	if weapon == "dagas" and d_mode:
		_throw_knife(cam_yaw)
		return
	if not atk.is_empty():
		atk["queued"] = true
		return
	if not dash.is_empty():
		return
	if combo_t <= 0.0:
		combo = 0
	var air := air_set(el, weapon, model)
	var steps: Array = AIRE if air else W["combo"]
	var st: Dictionary = air_pick(combo % steps.size(), air_bags) if air else steps[combo % steps.size()]
	if game and game.net and game.net.in_game:
		game.net.ev({"k": "a", "s": air_code(st) if st.has("hits") else combo % steps.size()})
	combo = (combo + 1) % steps.size()
	combo_t = float(st["t"]) + 0.6
	yaw = cam_yaw
	atk = {"step": st, "t": 0.0, "done": false, "queued": false}
	Sfx.swing(st.get("heavy", false), weapon)
	_drive_attack()


## Dagas en modo LANZAR (throwKnife de la web): 6 cuchillos que se recuperan.
func _throw_knife(cam_yaw: float) -> void:
	if knives <= 0 or ranged_cd > 0.0 or game == null:
		return
	knives -= 1
	knife_t = 1.2
	ranged_cd = 0.25
	yaw = cam_yaw
	var from := global_position + Vector3(0, 1.5, 0) + fwd_of(yaw) * 0.5
	var dir: Vector3 = game.abil.aim_dir(from)
	var im := imbue_t > 0.0
	var c := Game.el_color(el) if im else Color(0.85, 0.85, 0.9)
	game.abil.shoot({"pos": from, "dir": dir, "speed": 34.0, "r": 0.18, "life": 1.2, "color": c,
		"on_hit": func(x):
			x.hit(15.1 * (1.25 if im else 1.0), {"color": c})
			imbue_hit(x)})
	Sfx.swing(false, "dagas")
	if model:
		model.play("slash", 0.06, 2.0)


func _shoot(cam_yaw: float) -> void:
	if ranged_cd > 0.0 or game == null:
		return
	var W: Dictionary = WP["arco"]
	ranged_cd = float(W["cd"])
	if game.net and game.net.in_game:
		game.net.ev({"k": "sh", "c": null})
	yaw = cam_yaw
	var from := global_position + Vector3(0, 1.45, 0) + fwd_of(yaw) * 0.6
	var dir := Vector3(sin(cam.yaw) * cos(cam.pitch), -sin(cam.pitch) + 0.08, cos(cam.yaw) * cos(cam.pitch)) if cam else fwd_of(yaw)
	game.player_shoot(from, dir, float(W["speed"]), float(W["dmg"]), Game.el_color(el))
	Sfx.play("bow")
	if model:
		model.play("slash", 0.06, 2.0)


func _tick_attack(dt: float) -> void:
	ranged_cd -= dt
	if atk.is_empty():
		return
	var st: Dictionary = atk["step"]
	var asp := 1.0 + (float(game.shop.m["as"]) if game and game.shop else 0.0)
	atk["t"] = float(atk["t"]) + dt * asp
	_drive_attack()
	if not atk["done"] and float(atk["t"]) >= next_hit(atk):
		atk["done"] = adv_hit(atk)
		_melee_hit(st)
	if float(atk["t"]) >= float(st["t"]) + 0.08:
		var q: bool = atk.get("queued", false)
		atk = {}
		if model:
			model.cur = ""
		if q:
			_attack(cam.yaw if cam else yaw)


## Mueve el clip del ataque para que su impacto coincida con el golpe (fhDrive).
func _drive_attack() -> void:
	if model == null or atk.is_empty():
		return
	var st: Dictionary = atk["step"]
	var pk: String = st.get("pose", "fhA")
	var pm: Dictionary = POSE_RAYO if model.rayo_set() and POSE_RAYO.has(pk) else POSE
	var e: Array = pm.get(pk, POSE["fhA"])
	var clip: String = e[0]
	var ts: float = e[1]
	if not on_ground and model.has_anim("jatk"):
		clip = "jatk"
	var hc := model.hit_time(clip)
	var tt := maxf(0.0, hc - float(st["hit"]) * ts) + float(atk["t"]) * ts
	# Caminando: solo la parte de arriba (clip "U" de la web)
	if Vector2(velocity.x, velocity.z).length() > 0.6 and model.has_anim(clip + "U"):
		clip += "U"
	model.drive(clip, tt)


## Golpe cuerpo a cuerpo: misma logica que meleeHit() (rango, angulo y modo).
func _melee_hit(st: Dictionary) -> void:
	if game == null:
		return
	var f := fwd_of(yaw)
	var c := Game.el_color(el)
	var rng: float = st["range"]
	var arc: float = st["arc"]
	Fx.arc(game, global_position + Vector3(0, 1.15, 0) + f * 0.2, yaw, rng, arc, c, 0.22)
	var cands := []
	for e in game.enemies:
		if not e.alive:
			continue
		var v := Vector3(e.global_position.x - global_position.x, 0, e.global_position.z - global_position.z)
		var d: float = v.length() - float(e.def["radius"])
		if d > rng:
			continue
		if absf(e.global_position.y - global_position.y) > 2.6:
			continue
		if d > 0.5 and acos(clampf(v.normalized().dot(f), -1.0, 1.0)) > arc / 2.0:
			continue
		cands.append({"e": e, "d": d, "v": v.normalized()})
	if game.siege:
		var nh: int = game.siege.player_melee(global_position, f, rng, arc, float(st["dmg"]) * (1.3 if imbue_t > 0.0 else 1.0), st.get("heavy", false))
		if nh > 0:
			Sfx.hit(st.get("heavy", false), weapon)
	if cands.is_empty():
		return
	BotStyle.rec("hit")
	cands.sort_custom(func(a, b): return a["d"] < b["d"])
	var mode: String = WP[weapon]["mode"]
	var tg := []
	if mode == "single":
		tg = [cands[0]]
		tg[0]["m"] = 1.0
	elif mode == "falloff":
		var n: float = cands[0]["d"]
		for x in cands:
			x["m"] = 1.0 if absf(float(x["d"]) - n) < 0.08 else 0.55
			tg.append(x)
	else:
		for x in cands:
			x["m"] = 1.0
			tg.append(x)
	var heavy: bool = st.get("heavy", false)
	if imbue_t > 0.0 and el == "aire" and (weapon == "espada" or weapon == "dagas"):
		var from := global_position + Vector3(0, 1.3, 0)
		var dir: Vector3 = game.abil.aim_dir(from)
		dir.y *= 0.3
		game.abil.shoot({"pos": from, "dir": dir.normalized(), "speed": 30.0, "r": 0.5 if weapon == "espada" else 0.3, "life": 0.8, "pierce": true, "color": Game.el_color("aire"),
			"on_hit": func(x): x.hit(float(st["dmg"]) * 0.6, {"knock": Vector3(dir.x, 0, dir.z).normalized() * 4.0, "color": Game.el_color("aire")})})
	if imbue_t > 0.0 and el == "aire" and weapon == "lanza" and heavy:
		Fx.ring(game, global_position, Game.el_color("aire"), 0.5, 4.5, 0.4)
		for x in game.abil.in_radius(global_position, 4.5):
			x.hit(12.0, {"knock": game.abil.out_dir(global_position, x.global_position) * 11.0, "color": Game.el_color("aire")})
	for t in tg:
		var e = t["e"]
		if weapon == "martillo":
			e.slow = maxf(e.slow, 0.8)
		var dd: float = e.hit(float(st["dmg"]) * float(t["m"]) * imbue_mul(), {"knock": (t["v"] as Vector3) * (7.0 if heavy else 3.0), "color": c, "src": "melee", "heavy": heavy})
		if game.powers and Game.sel_mode == "oleadas":
			game.powers.on_hit(e, dd)
		Sfx.hit(heavy, weapon)
		imbue_hit(e)
		Fx.burst(game, e.center(), c, 10, 5.0, 0.3)
	if heavy:
		game.shake(0.08)


func heal(n: float) -> void:
	if n <= 0.0 or dead:
		return
	hp = minf(max_hp, hp + n)


## Carga del arma (rightPress de la web): 6 s de golpes elementales, recarga 12 s.
func _imbue() -> void:
	if dead or imb_cd > 0.0 or imbue_t > 0.0:
		Sfx.play("block", -8.0)
		return
	imb_cd = 12.0
	BotStyle.rec("imbue")
	if el == "luz" and (weapon == "lanza" or weapon == "martillo"):
		var p := global_position
		var c := Game.el_color("luz")
		Fx.ring(game, p, c, 0.5, 4.5, 0.5)
		if weapon == "martillo":
			Fx.sphere(game, p + Vector3(0, 1.2, 0), c, 0.5, 5.0, 0.3, 0.5)
			for e in game.abil.in_radius(p, 4.5):
				e.stun = maxf(e.stun, 1.6)
		game.abil.add_area({"dur": 4.0, "tick": 0.5, "on_update": func(_a, _dt):
			if randf() < 0.6:
				Fx.burst(game, p + Vector3(randf_range(-4, 4), 0.2, randf_range(-4, 4)), c, 1, 1.0, 0.6, 0.2), "on_tick": func(_a):
			if Vector2(global_position.x - p.x, global_position.z - p.z).length() < 4.5:
				heal(max_hp * 0.02)})
		Sfx.play("light")
		return
	imbue_t = 6.0 + 0.5 * Game.card_lv(self, "clarga")
	_chg_hits = 0
	if el == "rayo":
		var vr := VfxRayo.get_for(game)
		if vr:
			vr.charge(self)
			vr.blade_on(self)
	elif el == "fuego":
		var vf := VfxFuego.get_for(game)
		if vf:
			vf.blade_on(self)
	var ch := Game.card_lv(self, "chisp")
	if ch > 0:
		for e in game.abil.in_radius(global_position, 4.0):
			e.hit(8.0 * ch, {"color": Game.el_color("rayo")})
			Fx.bolt(game, global_position + Vector3(0, 1.2, 0), e.center(), Game.el_color("rayo"), 0.1, 0.2)
	Fx.flash(game, global_position + Vector3(0, 1.3, 0), Game.el_color(el), 3.0, 8.0, 0.25)
	Sfx.play({"rayo": "zap", "fuego": "fire", "aire": "wind", "luz": "chime", "oscuridad": "dark", "tierra": "rock"}.get(el, "magic"))


## Multiplicador de dano y efectos del golpe con el arma cargada.
func imbue_mul() -> float:
	if imbue_t <= 0.0:
		return 1.0
	var card := 1.0 + 0.03 * Game.card_lv(self, "dens") + 0.03 * Game.card_lv(self, "lint")
	return card * _imbue_base()


func _imbue_base() -> float:
	match el:
		"rayo":
			return 1.6 if weapon == "lanza" else (1.0 if weapon == "martillo" else 1.4)
		"fuego", "luz":
			return 1.35
		"aire":
			return 1.5 if weapon == "lanza" else (1.15 if weapon == "martillo" else 1.0)
		"tierra":
			return 1.3
	return 1.0


func imbue_hit(e) -> void:
	if imbue_t <= 0.0 or not is_instance_valid(e):
		return
	_chg_hits += 1
	var L := func(id: String) -> int: return Game.card_lv(self, id)
	if L.call("elec") > 0:
		e.stun = maxf(e.stun, 0.06 * L.call("elec"))
	if L.call("tercer") > 0 and _chg_hits % 3 == 0:
		Fx.sphere(game, e.center(), Game.el_color("fuego"), 0.3, 2.5, 0.3, 0.6)
		for x in game.abil.in_radius(e.global_position, 2.5):
			x.hit(6.0 * L.call("tercer"), {"color": Game.el_color("fuego")})
	if L.call("esq") > 0:
		for x in game.abil.in_radius(e.global_position, 2.5):
			if x != e:
				x.hit(4.0 * L.call("esq"), {"color": Game.el_color("tierra")})
	if L.call("cost") > 0:
		game.abk.sx_set(self, "crust", 2.0)
	if L.call("desl") > 0:
		game.abk.sx_set(e, "blind", 0.2 * L.call("desl"))
	if L.call("lastre") > 0:
		e.slow = maxf(e.slow, 0.4 * L.call("lastre"))
	if L.call("doble") > 0:
		var ee = e
		game.abil.later(0.15, func():
			if is_instance_valid(ee) and ee.alive:
				ee.hit(8.0 * 0.1 * L.call("doble") * 3.0, {"color": Game.el_color("aire")}))
	match el:
		"rayo":
			e.slow = maxf(e.slow, 2.0 if weapon == "martillo" else 3.0)
			if weapon == "martillo":
				e.stun = maxf(e.stun, 0.5)
			var vr := VfxRayo.get_for(game)
			if vr:
				vr.body(e, 0.6)
		"fuego":
			e.burn = maxf(e.burn, 5.0 + 0.5 * Game.card_lv(self, "brasa"))
			e.burn_dps = maxf(e.burn_dps, 9.0)
		"oscuridad":
			e.poison = maxf(e.poison, 5.0 + 0.5 * Game.card_lv(self, "vlento"))


func _dots(dt: float) -> void:
	if dead:
		return
	if shock > 0.0:
		shock -= dt
		shock_tick -= dt
		if game:
			var vr := VfxRayo.get_for(game)
			if vr:
				vr.body(self, shock)
		if shock_tick <= 0.0:
			shock_tick = 0.5
			hurt_ab(3.0, null, {"dot": true, "cat": "dot"})
	if burn > 0.0:
		burn -= dt
		burn_tick -= dt
		var vf := VfxFuego.get_for(game) if game else null
		if vf:
			vf.burning(self, burn)
		elif randf() < 0.3 and game:
			Fx.burst(game, global_position + Vector3(randf_range(-0.3, 0.3), randf_range(0.3, 1.7), randf_range(-0.3, 0.3)), Color8(0xff, 0x7a, 0x2a), 1, 0.6, 0.5, 0.25)
		if burn_tick <= 0.0:
			burn_tick = 0.5
			hurt_ab(burn_dps * 0.5, null, {"dot": true, "cat": "dot"})
	if poison > 0.0:
		poison -= dt
		poison_tick -= dt
		if randf() < 0.3 and game:
			Fx.burst(game, global_position + Vector3(randf_range(-0.3, 0.3), randf_range(0.3, 1.7), randf_range(-0.3, 0.3)), Color8(0x7a, 0x2f, 0xd9), 1, 0.6, 0.6, 0.3)
		if poison_tick <= 0.0:
			poison_tick = 0.5
			hurt_ab(2.55, null, {"dot": true, "cat": "dot"})


func hurt_from(src, amount: float, from: Vector3) -> void:
	hurt(amount, from, src)


## Dano de habilidad: aplica estados (aturdir, empujar, levantar, quemar).
func hurt_ab(d: float, src, o: Dictionary) -> void:
	var from := global_position
	if src != null and is_instance_valid(src):
		from = (src as Node3D).global_position
	var h0 := hp
	hurt(d, from, src, o)
	if hp >= h0 or dead:
		return
	if o.has("stun"):
		stun_t = maxf(stun_t, float(o["stun"]) * (1.0 - 0.06 * Game.card_lv(self, "ten")))
		atk = {}
		if VfxRayo.is_volt(o.get("color", Color.WHITE)):
			var vr := VfxRayo.get_for(game)
			if vr:
				vr.body(self, maxf(stun_t, 0.5))
	if o.has("knock") and float(sx.get("steady", 0.0)) <= 0.0:
		launch_v = o["knock"]
		launch_t = maxf(launch_t, 0.35)
	if o.has("lift") and float(sx.get("steady", 0.0)) <= 0.0:
		vy = maxf(vy, float(o["lift"]))
		on_ground = false
	if o.has("burn"):
		burn = maxf(burn, float(o["burn"]))
		burn_dps = maxf(burn_dps, float(o.get("burnDps", 8.0)))


## Recibir dano (TG.hit en la web).
var hurt_n := 0  # golpes recibidos (pruebas)


func hurt(amount: float, from: Vector3, src = null, o := {}) -> void:
	if remote_pid != "":
		# Al companero lo dana su propio juego: el anfitrion le avisa (hit)
		if not dead and game and game.coop_on and not game.coop_guest and not (src is Player):
			game.net.ev({"k": "hit", "to": remote_pid, "d": int(round(amount)), "x": snappedf(from.x, 0.01), "z": snappedf(from.z, 0.01), "h": 1 if o.get("heavy", false) else 0})
		return
	if remote_pid == "" and game and game.get("c2") != null and is_instance_valid(game.c2) and game.c2.ext != null and game.c2.ext.activo():
		hurt_n += 1
		game.c2.ext.recibir(amount, from, src, o)
		return
	if dead or inv > 0.0:
		return
	hurt_n += 1
	o = o.duplicate()
	var d := amount
	if game and game.abk:
		if not o.has("cat"):
			o["cat"] = "melee"
		d = game.abk.pre_hit(src, self, d, o)
		if d < 0.0:
			return
	var dot: bool = o.get("dot", false)
	var blk_on := blocking
	if float(sx.get("noBlk", 0.0)) > 0.0:
		blk_on = false
	# Ventana de bloqueo perfecto como la web: contra la horda 0.25 s (la mitad
	# si el golpe es cargado), en duelo segun el arma, y las flechas de la
	# horda no se pueden bloquear perfecto
	var pve: bool = Game.sel_mode in ["oleadas", "jefes", "asedio"]
	var chg: bool = o.get("unb", false) or o.get("charged", false)
	var pw0 := 0.22 if weapon == "espada" else 0.18
	pw0 *= 1.0 + 0.1 * Game.card_lv(self, "refl")
	if float(sx.get("react", 0.0)) > 0.0:
		pw0 = maxf(0.32, pw0 * 2.6)
	var pwin := 0.25 * (0.5 if chg else 1.0) if pve else (pw0 if (Game.sel_mode == "duelo" or weapon == "arco") else 0.18)
	var t_now := Time.get_ticks_msec() / 1000.0
	var ranged_pve: bool = pve and (str(o.get("cat", "")) == "ranged" or (src != null and is_instance_valid(src) and src.get("weapon") == "arco"))
	# Golpe cargado contra la guardia sin bloqueo perfecto: rompe la guardia
	if blocking and not dot and pve and chg and src != null and src != self and not (t_now - block_at < 0.25 * 0.5):
		blocking = false
		blk_on = false
		guard_broken_t = 2.0
		stun_t = maxf(stun_t, 0.6)
		d *= 0.9 if str(src.get("weapon")) == "martillo" else 0.7
		Fx.number(game, global_position + Vector3(0, 2.3, 0), "GUARDIA ROTA", Color8(0xff, 0x6a, 0x5a))
		if game:
			game.shake(0.35)
	if blk_on and not dot:
		var v := Vector3(from.x - global_position.x, 0, from.z - global_position.z).normalized()
		if v.dot(fwd_of(yaw)) > 0.25 and not ranged_pve and t_now - block_at < pwin:
			# Bloqueo perfecto: no recibes dano
			Sfx.play("block")
			blk_hit_t = Time.get_ticks_msec() / 1000.0
			Fx.flash(game, global_position + Vector3(0, 1.4, 0) + fwd_of(yaw) * 0.5, Color(1, 0.95, 0.7), 4.0, 6.0, 0.2)
			Fx.number(game, global_position + Vector3(0, 2.3, 0), "PERFECTO", Color8(0xff, 0xd3, 0x4d))
			BotStyle.brain_cnt("parry")
			if game and game.powers and Game.sel_mode == "oleadas":
				game.powers.on_parry()
			if float(sx.get("spasm", 0.0)) > 0.0 and src != null and game.abk:
				game.abk.spasm_pop(self, src)
			if src != null and is_instance_valid(src) and src.get("net_ghost"):
				game.net.ev({"k": "pr"})
			return
		if v.dot(fwd_of(yaw)) > 0.25:
			var aw: String = str(src.get("weapon")) if src != null and is_instance_valid(src) and src.get("weapon") != null else "espada"
			d = game.abk.guard_hit(self, d, aw, o.get("heavy", false), src) if game and game.abk else d * 0.25
			BotStyle.brain_cnt("block")
			Sfx.play("block")
			blk_hit_t = Time.get_ticks_msec() / 1000.0
			Fx.burst(game, global_position + Vector3(0, 1.3, 0) + fwd_of(yaw) * 0.5, Color(1, 0.9, 0.6), 10, 4.0, 0.25)
			if float(sx.get("spasm", 0.0)) > 0.0 and src != null and game.abk:
				game.abk.spasm_pop(self, src)
	if game and game.powers and Game.sel_mode == "oleadas":
		d = game.powers.on_hurt(d, from)
		if d <= 0.0:
			return
	if armor_t > 0.0:
		d *= 0.5
	if game and game.shop:
		d *= maxf(0.2, 1.0 - float(game.shop.m["def"]))
		if game.shop.bl.has("muro"):
			d *= 0.8
	hp -= d
	if src is Fighter and is_instance_valid(src):
		src.add_ult(d)
	hurt_t = 0.3
	Sfx.play("hurt", -3.0)
	if game:
		game.shake(0.1)
		Fx.number(game, global_position + Vector3(0, 2.2, 0), str(int(round(d))), Color8(0xff, 0x5a, 0x4a))
	if hp <= 0.0:
		hp = 0.0
		dead = true
		atk = {}
		if game and game.has_method("on_player_dead"):
			game.on_player_dead()


## Rival cercano que esta atacando (para elegir la guardia)
func _guard_att():
	if game == null:
		return null
	var best = null
	var bd := 4.5
	for e in game.enemies:
		if not is_instance_valid(e):
			continue
		var at = e.get("atk")
		if not (at is Dictionary) or (at as Dictionary).is_empty():
			continue
		var d := (e as Node3D).global_position.distance_to(global_position)
		if d < bd:
			bd = d
			best = e
	return best


func _animate(_move: Vector3, hv: Vector3) -> void:
	if model and not blocking:
		model.guard_off()
	if model == null or not atk.is_empty():
		return
	if not on_ground:
		return
	if blocking:
		model.guard_pose(_guard_att(), blk_hit_t, hv, SPEED * 0.45)
		return
	var sp := Vector2(hv.x, hv.z).length()
	if sp < 0.4:
		model.play("idle", 0.2)
	elif sp < 9.0:
		model.play(model.step_clip(hv), 0.18, clampf(sp / SPEED, 0.6, 1.3))
	else:
		model.play(model.step_clip(hv), 0.18, clampf(sp / 11.0, 1.0, 1.6))
