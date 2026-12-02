class_name Fighter
extends Node3D
## Luchador controlado por la IA (duelos y entrenamiento).
## Basado en spawnFighter y humanAI de la web: se acerca, rodea, ataca en
## combo, bloquea cuando el rival ataca, esquiva con dash y usa habilidades.

const DUEL_HP := 1600.0

var game
var el := "fuego"
var weapon := "espada"
var def := {"hp": DUEL_HP, "speed": 6.4, "radius": 0.45, "height": 1.8, "kind": "fighter", "score": 40, "glow": Color.WHITE}
var hp := DUEL_HP
var max_hp := DUEL_HP
var alive := true
var done := false
var passive := false  # entrenamiento: no ataca
var dmg_k := 1.0
var wp_model := ""
var unit_name := ""
var is_boss := false
var yaw := 0.0
var vel := Vector3.ZERO
var kb := Vector3.ZERO
var vy := 0.0
var air := false
var stun := 0.0
var slow := 0.0
var mark := 0.0
var burn := 0.0
var burn_dps := 0.0
var burn_tick := 0.5
var guard_t := 0.0
var atk := {}
var combo := 0
var combo_t := 0.0
var think := 0.0
var strafe := 1.0
var strafe_t := 1.5
var dash := {}
var dash_cd := 2.0
var abil_cd := 4.0
var death_t := 0.0
var flash := 0.0
var model: CharacterModel
var _bar: MeshInstance3D
var _bar_bg: MeshInstance3D


func setup(g, element: String, wp: String, at: Vector3) -> void:
	game = g
	el = element
	weapon = wp
	def["glow"] = Game.el_color(el)
	position = at
	model = CharacterModel.new()
	add_child(model)
	model.setup("rayog" if el == "rayo" else el)
	model.set_weapon(weapon, el)
	_finish_setup()


## Tropa de una faccion (spawnTroop de la web).
func setup_troop(g, key: String, wave: int, at: Vector3) -> void:
	game = g
	var u := Factions.unit(key)
	var els: Array = u["els"]
	el = str(els[randi() % els.size()]) if els.size() > 0 else str(u["el"])
	if el == "magia":
		el = "luz"
	var wps: Array = u["wp"]
	var w := str(wps[randi() % wps.size()])
	wp_model = w
	weapon = {"hacha": "espada", "baculo": "arco"}.get(w, w)
	var r: String = u["r"]
	is_boss = r == "jefe"
	unit_name = str(u["n"])
	hp = float(u["hp"]) * (1.0 + (wave - 1) * 0.08)
	max_hp = hp
	dmg_k = {"tropa": 0.45, "arquero": 0.5, "apoyo": 0.5, "elite": 0.7, "jefe": 0.9}.get(r, 0.5)
	def["speed"] = 5.2 if r != "elite" else 4.6
	def["score"] = {"tropa": 10, "arquero": 12, "apoyo": 15, "elite": 35, "jefe": 300}.get(r, 10)
	def["glow"] = Game.el_color(el)
	position = at
	model = CharacterModel.new()
	add_child(model)
	model.setup("race_" + str(u["mk"]))
	model.scale = Vector3.ONE * float(u["sc"])
	if weapon != "arco":
		model.set_weapon({"hacha": "hacha", "espada": "hacha", "martillo": "martillo_ena", "lanza": "lanza_orco", "dagas": "dagas"}.get(w, "hacha"), el)
	_finish_setup()


## Jefe: El General del Norte (startJefes de la web), 4 fases.
const GEN_HP := 5200.0
const GEN_DK := [0.85, 0.95, 1.05, 1.15]
const GEN_SP := [1.0, 1.04, 1.12, 1.2]
var phase := -1


func setup_general(g, at: Vector3) -> void:
	game = g
	el = "rayo"
	weapon = "espada"
	is_boss = true
	unit_name = "EL GENERAL DEL NORTE"
	hp = GEN_HP
	max_hp = GEN_HP
	def["score"] = 1500
	def["glow"] = Color8(0x6f, 0xc7, 0xff)
	position = at
	yaw = 0.0
	model = CharacterModel.new()
	add_child(model)
	model.setup("general")
	model.set_weapon("espada", "rayo")
	_finish_setup()
	abil_cd = 3.0
	_phase_check()


func _phase_check() -> void:
	if not is_boss or unit_name != "EL GENERAL DEL NORTE":
		return
	var ph := clampi(int((1.0 - hp / max_hp) * 4.0), 0, 3)
	if ph != phase:
		phase = ph
		dmg_k = GEN_DK[ph]
		def["speed"] = 6.4 * float(GEN_SP[ph])
		if ph > 0 and game and game.hud:
			game.hud.banner("FASE %d" % (ph + 1), unit_name)
			Fx.ring(game, global_position, Color8(0x6f, 0xc7, 0xff), 1.0, 9.0, 0.6)


func _finish_setup() -> void:
	strafe = 1.0 if randf() < 0.5 else -1.0
	abil_cd = randf_range(2.5, 5.0) * (1.0 if game.player.max_hp > 1000.0 or is_boss else 2.5)
	dash_cd = randf_range(1.0, 3.0)
	var h := 2.3
	_bar_bg = _quad(Color(0, 0, 0, 0.6), Vector2(0.07, 0.007))
	_bar_bg.position.y = h
	add_child(_bar_bg)
	_bar = _quad(Game.el_color(el), Vector2(0.068, 0.005))
	_bar.position.y = h
	add_child(_bar)


func _quad(c: Color, s: Vector2) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = s
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.fixed_size = true
	m.render_priority = 2
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


func fwd() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))


func center() -> Vector3:
	return global_position + Vector3(0, 1.0, 0)


func damage(amount: float, knock := Vector3.ZERO, col := Color.WHITE) -> float:
	return hit(amount, {"knock": knock, "color": col})


func hit(amount: float, o: Dictionary) -> float:
	if not alive:
		return 0.0
	var d := amount * (1.3 if mark > 0.0 else 1.0)
	if game and game.has_method("dmg_k"):
		d *= game.dmg_k(o) * game.power_k(self, o)
	var col: Color = o.get("color", Color.WHITE)
	# Bloqueo de frente: reduce el dano como en la web
	if guard_t > 0.0 and not o.get("dot", false) and game and game.player:
		var v: Vector3 = game.player.global_position - global_position
		v.y = 0
		if v.normalized().dot(fwd()) > 0.3:
			d *= 0.25
			Sfx.play("block")
			Fx.burst(game, center() + fwd() * 0.5, Color(1, 0.9, 0.6), 10, 4.0, 0.25)
			col = Color(0.8, 0.85, 0.9)
	hp -= d
	_phase_check()
	if o.has("knock"):
		kb += (o["knock"] as Vector3) * (0.15 if is_boss else 0.6)
	if o.has("stun"):
		stun = maxf(stun, float(o["stun"]))
		atk = {}
	if o.has("burn"):
		burn = maxf(burn, float(o["burn"]))
		burn_dps = maxf(burn_dps, float(o.get("burnDps", 8.0)))
	if o.has("slow"):
		slow = maxf(slow, float(o["slow"]))
	if o.has("mark"):
		mark = maxf(mark, float(o["mark"]))
	if o.has("lift"):
		vy = maxf(vy, float(o["lift"]) * 0.7)
		air = true
	if o.has("drain") and game and game.player:
		game.player.heal(d * float(o["drain"]))
	flash = 0.15
	Fx.number(game, global_position + Vector3(0, 2.4, 0), str(int(round(d))), col)
	if not o.get("dot", false) and game and game.player:
		game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + float(game.shop.m["ult"])))
	if hp <= 0.0:
		hp = 0.0
		alive = false
		Sfx.play("die")
		death_t = 0.0
		_bar.visible = false
		_bar_bg.visible = false
		if model and model.has_anim("death"):
			model.play("death", 0.1)
		if game.has_method("on_enemy_killed"):
			game.on_enemy_killed(self)
	return d


func tick(dt: float, target: Player, _others: Array) -> void:
	if not alive:
		death_t += dt
		if not (model and model.has_anim("death")):
			rotation.x = -minf(1.5, death_t * 3.0)
		if death_t > 3.0:
			done = true
		return
	_bar.scale.x = maxf(0.001, hp / max_hp)
	for k in ["guard_t", "combo_t", "think", "strafe_t", "dash_cd", "abil_cd", "stun", "slow", "mark"]:
		set(k, float(get(k)) - dt)
	if burn > 0.0:
		burn -= dt
		burn_tick -= dt
		if burn_tick <= 0.0:
			burn_tick = 0.5
			hit(burn_dps * 0.5, {"dot": true, "color": Color8(0xff, 0x9a, 0x4a)})
			if not alive:
				return
	position += kb * dt
	kb *= exp(-5.0 * dt)
	if air or position.y > 0.0:
		vy -= 22.0 * dt
		position.y += vy * dt
		if position.y <= 0.0:
			position.y = 0.0
			vy = 0.0
			air = false
	var tp := target.global_position
	var to_t := Vector3(tp.x - position.x, 0, tp.z - position.z)
	var d := to_t.length()
	var dir := to_t / d if d > 0.0 else Vector3(0, 0, 1)
	if stun > 0.0 or air or target.dead:
		vel *= 0.85
		atk = {}
		_sync(dt)
		return

	# Dash en curso
	if not dash.is_empty():
		position += (dash["dir"] as Vector3) * float(dash["v"]) * dt
		dash["t"] = float(dash["t"]) - dt
		if float(dash["t"]) <= 0.0:
			dash = {}
		_keep_in_arena()
		_sync(dt)
		return

	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var ranged: bool = W["mode"] == "ranged"
	var rng: float = 14.0 if ranged else float(W["combo"][0]["range"])

	# Reaccion al ataque del rival: bloquear o esquivar
	var t_atk := not target.atk.is_empty()
	if t_atk and d < 4.5 and not passive and atk.is_empty() and think <= 0.0:
		think = 0.35
		var r := randf()
		if r < 0.45:
			guard_t = 0.55
		elif r < 0.6 and dash_cd <= 0.0:
			var side := Vector3(-dir.z, 0, dir.x) * strafe
			_start_dash(side * 0.7 - dir * 0.3)

	# Ataque en curso
	if not atk.is_empty():
		_tick_attack(dt, target)
	elif passive:
		vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 6.0))
	elif guard_t > 0.0:
		vel = vel.lerp(-dir * 1.2, minf(1.0, dt * 6.0))
	else:
		var want := Vector3.ZERO
		var spd := float(def["speed"]) * (0.5 if slow > 0.0 else 1.0)
		if strafe_t <= 0.0:
			strafe_t = randf_range(1.0, 3.0)
			strafe *= -1.0
		if ranged:
			if d > 16.0:
				want = dir
			elif d < 8.0:
				want = -dir * 0.8 + Vector3(-dir.z, 0, dir.x) * strafe * 0.5
			else:
				want = Vector3(-dir.z, 0, dir.x) * strafe * 0.7
			if combo_t <= 0.0 and d < 22.0:
				_shoot(target)
		else:
			if d > rng + 0.4:
				want = dir
				if d > 9.0:
					spd *= 1.35
			else:
				want = Vector3(-dir.z, 0, dir.x) * strafe * 0.45
				if combo_t <= 0.0 or combo > 0:
					_attack()
		# Habilidad del elemento
		if abil_cd <= 0.0 and d < 14.0:
			abil_cd = randf_range(4.0, 7.0)
			_ability(target, d, dir)
		# Acercarse rapido con dash
		if d > 8.0 and dash_cd <= 0.0 and randf() < 0.02:
			_start_dash(dir)
		vel = vel.lerp(want * spd, minf(1.0, dt * 6.0))
	position += vel * dt
	if atk.is_empty() or float(atk["t"]) < float(atk["step"]["hit"]):
		yaw = lerp_angle(yaw, atan2(dir.x, dir.z), minf(1.0, dt * 10.0))
	_keep_in_arena()
	_sync(dt)


func _start_dash(d: Vector3) -> void:
	var p: Array = Player.DASH.get(el, Player.DASH["luz"])
	dash = {"dir": d.normalized(), "v": float(p[0]) / float(p[1]), "t": float(p[1])}
	dash_cd = float(p[2]) + randf_range(0.5, 2.0)


func _attack() -> void:
	var W: Dictionary = Player.WP.get(weapon, Player.WP["espada"])
	var steps: Array = W["combo"]
	if combo_t <= 0.0:
		combo = 0
	var st: Dictionary = steps[combo % steps.size()]
	combo = (combo + 1) % steps.size()
	# Pausa entre combos como un luchador real
	combo_t = float(st["t"]) + (randf_range(0.6, 1.4) if combo == 0 else 0.15)
	atk = {"step": st, "t": 0.0, "done": false}
	Sfx.swing(st.get("heavy", false), weapon)
	_drive()


func _drive() -> void:
	if model == null or atk.is_empty():
		return
	var st: Dictionary = atk["step"]
	var pk: String = st.get("pose", "fhA")
	var pm: Dictionary = Player.POSE_RAYO if model.kind == "rayog" and Player.POSE_RAYO.has(pk) else Player.POSE
	var e: Array = pm.get(pk, Player.POSE["fhA"])
	var clip: String = e[0]
	var ts: float = e[1]
	model.drive(clip, maxf(0.0, model.hit_time(clip) - float(st["hit"]) * ts) + float(atk["t"]) * ts)


func _tick_attack(dt: float, target: Player) -> void:
	var st: Dictionary = atk["step"]
	atk["t"] = float(atk["t"]) + dt
	_drive()
	vel = vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
	if not atk["done"] and float(atk["t"]) >= float(st["hit"]):
		atk["done"] = true
		var c := Game.el_color(el)
		var rng: float = st["range"]
		Fx.arc(game, global_position + Vector3(0, 1.15, 0) + fwd() * 0.2, yaw, rng, st["arc"], c, 0.22)
		var v := Vector3(target.global_position.x - position.x, 0, target.global_position.z - position.z)
		var dd := v.length() - 0.45
		if dd <= rng and absf(target.global_position.y - position.y) < 2.6:
			if dd <= 0.5 or acos(clampf(v.normalized().dot(fwd()), -1.0, 1.0)) <= float(st["arc"]) / 2.0:
				var heavy: bool = st.get("heavy", false)
				target.hurt(float(st["dmg"]) * dmg_k, global_position)
				target.velocity += v.normalized() * (7.0 if heavy else 3.0)
	if float(atk["t"]) >= float(st["t"]) + 0.08:
		atk = {}
		if model:
			model.cur = ""


func _shoot(target: Player) -> void:
	var W: Dictionary = Player.WP["arco"]
	combo_t = float(W["cd"]) * randf_range(1.0, 1.6)
	var from := global_position + Vector3(0, 1.45, 0) + fwd() * 0.6
	var tg := target.global_position + Vector3(0, 1.1, 0) + target.velocity * 0.2
	game.enemy_shoot(from, tg - from, float(W["speed"]), float(W["dmg"]) * dmg_k, Game.el_color(el), 0.22)
	if model:
		model.play("slash", 0.06, 2.0)


## Habilidad simple de cada elemento contra el jugador.
func _ability(target: Player, d: float, dir: Vector3) -> void:
	var c := Game.el_color(el)
	var tp := target.global_position
	var from := global_position + Vector3(0, 1.35, 0) + fwd() * 0.6
	match el:
		"rayo":
			if d < 18.0:
				Fx.bolt(game, from, tp + Vector3(0, 1.1, 0), c, 0.15, 0.3)
				target.hurt(34.0, global_position)
		"fuego":
			game.enemy_shoot(from, tp + Vector3(0, 1.0, 0) - from, 26.0, 44.0, c, 0.45)
		"tierra":
			for i in 6:
				var p := global_position + dir * (2.0 + i * 1.7)
				Fx.spike(game, p, 1.0, c)
				if Vector2(tp.x - p.x, tp.z - p.z).length() < 1.5:
					target.hurt(36.0, p)
					break
		"aire":
			game.enemy_shoot(from, tp + Vector3(0, 1.0, 0) - from, 34.0, 32.0, c, 0.9)
		"luz":
			Fx.bolt(game, from, from + (tp + Vector3(0, 1.1, 0) - from).normalized() * 26.0, c, 0.2, 0.35)
			if d < 26.0:
				target.hurt(50.0, global_position)
		"oscuridad":
			Fx.sphere(game, global_position + Vector3(0, 1, 0), c, 0.4, 2.0, 0.3, 0.6)
			var back := tp - target.fwd_of(target.yaw) * 1.6
			position = Vector3(back.x, 0, back.z)
			Fx.sphere(game, global_position + Vector3(0, 1, 0), c, 0.4, 2.0, 0.3, 0.6)
			if not passive:
				_attack()


func _keep_in_arena() -> void:
	var r := Vector2(position.x, position.z).length()
	if r > 29.0:
		position.x *= 29.0 / r
		position.z *= 29.0 / r


func _sync(_dt: float) -> void:
	if model == null:
		return
	model.rotation.y = yaw
	if not atk.is_empty():
		return
	if guard_t > 0.0:
		model.play("block", 0.12)
	elif vel.length() > 0.5:
		model.play("run", 0.18, clampf(vel.length() / 6.4, 0.6, 1.4))
	else:
		model.play("idle", 0.25)
