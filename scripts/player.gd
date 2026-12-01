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

var el := "luz"
var weapon := "espada"
var yaw := PI
var vy := 0.0
var on_ground := true
var jumps := 0
var max_jumps := 1
var hp := 200.0
var max_hp := 200.0
var mana := 100.0
var max_mana := 100.0
var stam := 100.0
var stam_delay := 0.0
var dash_cd := 0.0
var dash_max := 1.0
var dash := {}  # {dir, v, t}
var blocking := false
var sprint := false
var dead := false
var atk := {}  # ataque en curso {clip, t, len}
var combo := 0
var combo_t := 0.0

var cam: CameraRig
var model: CharacterModel
var input_enabled := true
## Entrada simulada (para la prueba automatica)
var sim_move := Vector2.ZERO
var sim_jump := false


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
	set_element(Game.sel_el)


func set_element(e: String) -> void:
	el = e
	if model:
		model.queue_free()
	model = CharacterModel.new()
	add_child(model)
	model.setup(e)
	model.rotation.y = yaw


func fwd_of(a: float) -> Vector3:
	return Vector3(sin(a), 0, cos(a))


func _physics_process(dt: float) -> void:
	dash_cd -= dt
	combo_t -= dt
	stam_delay -= dt
	mana = minf(max_mana, mana + 9.0 * dt)
	if stam_delay <= 0.0:
		stam = minf(100.0, stam + (16.0 if on_ground else 5.0) * dt)

	var cam_yaw := cam.yaw if cam else yaw
	var f := fwd_of(cam_yaw)
	var r := Vector3(-f.z, 0, f.x)
	var mx := 0.0
	var mz := 0.0
	var want_jump := false
	var want_dash := false
	var held_dash := false
	if input_enabled and not dead:
		mx = Input.get_action_strength("k_right") - Input.get_action_strength("k_left") + sim_move.x
		mz = Input.get_action_strength("k_up") - Input.get_action_strength("k_down") + sim_move.y
		want_jump = Input.is_action_just_pressed("k_jump") or sim_jump
		want_dash = Input.is_action_just_pressed("k_dash")
		held_dash = Input.is_action_pressed("k_dash")
		blocking = Input.is_action_pressed("m_blk") and atk.is_empty()
		if Input.is_action_just_pressed("m_atk"):
			_attack(cam_yaw)
	sim_jump = false
	var move := f * mz + r * mx
	if move.length_squared() > 1.0:
		move = move.normalized()

	# Sprint mientras se mantiene el dash (como en la web)
	sprint = held_dash and move.length_squared() > 0.01 and stam > 5.0 and on_ground
	if sprint:
		stam -= 14.0 * dt
		stam_delay = 0.6

	if want_dash:
		_start_dash(move if move.length_squared() > 0.0 else f)

	if want_jump and dash.is_empty() and (on_ground or jumps < max_jumps):
		vy = JUMP_V
		on_ground = false
		jumps += 1
		if model:
			model.play("jump", 0.1)

	var speed := SPRINT if sprint else SPEED
	if blocking:
		speed *= 0.45
	if not atk.is_empty():
		speed *= 0.28 if weapon == "martillo" else 0.65

	var hv := Vector3(velocity.x, 0, velocity.z)
	if not dash.is_empty():
		var d: Vector3 = dash["dir"]
		hv = d * float(dash["v"])
		dash["t"] = float(dash["t"]) - dt
		if float(dash["t"]) <= 0.0:
			dash = {}
	else:
		var tv := move * speed
		var k := 1.0 - exp(-dt * (14.0 if on_ground else 4.0))
		hv.x += (tv.x - hv.x) * k
		hv.z += (tv.z - hv.z) * k

	vy -= GRAVITY * dt
	velocity = Vector3(hv.x, vy, hv.z)
	move_and_slide()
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

	# Giro del cuerpo: hacia donde se mueve, o hacia la camara al atacar/bloquear
	var aiming := blocking or not atk.is_empty()
	var ty := yaw
	if aiming:
		ty = cam_yaw
	elif move.length_squared() > 0.01:
		ty = atan2(move.x, move.z)
	yaw = lerp_angle(yaw, ty, 1.0 - exp(-dt * (25.0 if aiming else 12.0)))
	if model:
		model.rotation.y = yaw
	_tick_attack(dt)
	_animate(move, hv)


func _start_dash(d: Vector3) -> void:
	if dash_cd > 0.0 or not dash.is_empty():
		return
	var p: Array = DASH.get(el, DASH["luz"])
	var dist: float = p[0]
	var dur: float = p[1]
	dash = {"dir": d.normalized(), "v": dist / dur, "t": dur}
	dash_cd = p[2]
	dash_max = p[2]


func _attack(cam_yaw: float) -> void:
	if not atk.is_empty() or not dash.is_empty() or model == null:
		if not atk.is_empty():
			atk["queued"] = true
		return
	if combo_t <= 0.0:
		combo = 0
	var clips := ["slash", "slash3", "slash5"]
	var c: String = clips[combo % clips.size()]
	combo = (combo + 1) % clips.size()
	combo_t = 1.2
	yaw = cam_yaw
	var ln := 0.9
	if model.player and model.player.has_animation(c):
		ln = model.player.get_animation(c).length * 0.7
	atk = {"clip": c, "t": 0.0, "len": ln, "queued": false}
	model.play(c, 0.08, 1.4)


func _tick_attack(dt: float) -> void:
	if atk.is_empty():
		return
	atk["t"] = float(atk["t"]) + dt
	if float(atk["t"]) >= float(atk["len"]) / 1.4:
		var q: bool = atk.get("queued", false)
		atk = {}
		if q:
			_attack(cam.yaw if cam else yaw)


func _animate(move: Vector3, hv: Vector3) -> void:
	if model == null or not atk.is_empty():
		return
	if not on_ground:
		return
	if blocking:
		model.play("block", 0.12)
		return
	var sp := Vector2(hv.x, hv.z).length()
	if sp < 0.4:
		model.play("idle", 0.2)
	elif sp < 9.0:
		model.play("run", 0.18, clampf(sp / SPEED, 0.6, 1.3))
	else:
		model.play("run", 0.18, clampf(sp / 11.0, 1.0, 1.6))
