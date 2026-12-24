class_name Enemy
extends Node3D
## Enemigo basico de oleadas (grunt, caster, brute, boss).
## Portado de spawnEnemy, startAttack, strike y updateEnemies de la web.

const EDEF := {
	"grunt": {"hp": 70.0, "speed": 3.9, "dmg": 10.0, "range": 1.9, "windup": 0.45, "cd": 1.2, "radius": 0.55, "height": 1.8, "score": 10, "kind": "melee", "glow": Color8(0xff, 0x34, 0x55), "model": "race_orco_guerrero", "scale": 1.0, "wp": "hacha"},
	"caster": {"hp": 50.0, "speed": 3.2, "dmg": 12.0, "range": 15.0, "windup": 0.7, "cd": 2.4, "radius": 0.5, "height": 1.95, "score": 15, "kind": "ranged", "glow": Color8(0xb0, 0x4e, 0xff), "model": "race_chaman", "scale": 1.0, "wp": ""},
	"brute": {"hp": 240.0, "speed": 2.7, "dmg": 24.0, "range": 2.9, "windup": 0.85, "cd": 2.2, "radius": 1.0, "height": 2.6, "score": 35, "kind": "brute", "glow": Color8(0xff, 0x7a, 0x2a), "model": "race_ogro_rompescudos", "scale": 1.0, "wp": "martillo_ena"},
	"boss": {"hp": 1300.0, "speed": 3.2, "dmg": 30.0, "range": 4.0, "windup": 1.1, "cd": 1.4, "radius": 1.8, "height": 4.6, "score": 300, "kind": "boss", "glow": Color8(0xff, 0x24, 0x44), "model": "race_orco_caudillo", "scale": 2.4, "wp": "hacha_ena"},
}
const WAVE_HPK := {"grunt": 3.0, "caster": 3.0, "brute": 3.0, "boss": 1.6}

var type := "grunt"
var def: Dictionary
var game  # main.gd
var hp := 70.0
var max_hp := 70.0
var dmg := 10.0
var alive := true
var state := "spawn"
var t := 0.6
var cd := 1.0
var yaw := 0.0
var vel := Vector3.ZERO
var kb := Vector3.ZERO
var vy := 0.0
var stun := 0.0
var mark := 0.0
var air := false
var slow := 0.0
var burn := 0.0
var burn_dps := 0.0
var burn_tick := 0.5
var ph := randf() * 6.0
var atk_n := 0
var pattern := ""
var atk_pt := Vector3.ZERO
var charge_dir := Vector3.ZERO
var hit_once := false
var death_t := 0.0
var done := false
var flash := 0.0
var sx := {}
var root_t := 0.0
var launch_v := Vector3.ZERO
var launch_t := 0.0
var poison := 0.0
var poison_tick := 0.5
var stam := 100.0
## Cooperativo: enemigo que mueve el anfitrion
var rem := false
var uid := 0
var net_tp := Vector3.ZERO
var net_tyaw := 0.0

var model: CharacterModel
var _bar: MeshInstance3D
var _bar_bg: MeshInstance3D
var _tele: MeshInstance3D


func setup(kind: String, wave: int, g, at: Vector3) -> void:
	type = kind
	def = EDEF[kind]
	game = g
	var m := 1.0 + (wave - 1) * 0.12
	var dm := 1.0 + (wave - 1) * 0.06
	var hpk: float = WAVE_HPK.get(kind, 3.0)
	hp = float(def["hp"]) * (1.15 + (hpk - 1.15) * minf(1.0, (wave - 1) / 6.0)) * m
	if kind == "boss":
		hp *= 1.0 + (wave / 5.0 - 1.0) * 0.6
	max_hp = hp
	dmg = float(def["dmg"]) * (1.0 + 0.5 * minf(1.0, (wave - 1) / 6.0)) * dm
	cd = randf_range(0.5, 1.5)
	position = Vector3(at.x, -2.0, at.z)
	model = CharacterModel.new()
	add_child(model)
	model.setup(def["model"])
	model.scale = Vector3.ONE * float(def["scale"])
	if str(def["wp"]) != "":
		model.set_weapon(def["wp"], "")
	_make_bar()
	Fx.ring(game, at, def["glow"], 0.5, 2.5, 0.6)
	Fx.burst(game, at + Vector3(0, 0.5, 0), Color8(0xb0, 0x70, 0xff), 20, 3.0)


func _make_bar() -> void:
	var h := float(def["height"]) + 0.5
	_bar_bg = _quad(Color(0, 0, 0, 0.6), Vector2(0.06, 0.0065))
	_bar_bg.position.y = h
	add_child(_bar_bg)
	_bar = _quad(Color8(0xe0, 0x45, 0x3a), Vector2(0.058, 0.0045))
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
	return global_position + Vector3(0, float(def["height"]) * 0.55, 0)


func damage(amount: float, knock := Vector3.ZERO, col := Color.WHITE) -> float:
	return hit(amount, {"knock": knock, "color": col})


## Dano con efectos (damageEnemy de la web): stun, burn, knock, lift, slow, drain.
func hit(amount: float, o: Dictionary) -> float:
	if not alive:
		return 0.0
	if game and game.abk:
		var pd: float = game.abk.pre_hit(o.get("src_node", game.player), self, amount, o)
		if pd < 0.0:
			return 0.0
		amount = pd
	var d := amount * (1.3 if mark > 0.0 else 1.0)
	if game and game.has_method("dmg_k"):
		d *= game.dmg_k(o) * game.power_k(self, o)
	if rem:
		flash = 0.15
		Fx.number(game, global_position + Vector3(0, float(def["height"]) + 0.8, 0), str(int(round(d))), o.get("color", Color.WHITE))
		if not o.get("dot", false) and game and game.player:
			game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + float(game.shop.m["ult"])))
		game.net.ev({"k": "ed", "i": uid, "d": int(round(d)), "s": float(o.get("stun", 0.0)), "sl": float(o.get("slow", 0.0)), "l": float(o.get("lift", 0.0))})
		return d
	hp -= d
	if o.has("knock"):
		var k: Vector3 = o["knock"]
		if str(def["kind"]) == "boss":
			k *= 0.15
		elif str(def["kind"]) == "brute":
			k *= 0.5
		kb += k
	if o.has("stun"):
		stun = maxf(stun, float(o["stun"]) * (0.3 if str(def["kind"]) == "boss" else 1.0))
		# Chispas por el cuerpo mientras dura el aturdimiento electrico
		if VfxRayo.is_volt(o.get("color", Color.WHITE)):
			var vr := VfxRayo.get_for(game)
			if vr:
				vr.body(self, maxf(stun, 0.5))
	if o.has("burn"):
		burn = maxf(burn, float(o["burn"]))
		burn_dps = maxf(burn_dps, float(o.get("burnDps", 8.0)))
	if o.has("slow"):
		slow = maxf(slow, float(o["slow"]))
	if o.has("mark"):
		mark = maxf(mark, float(o["mark"]))
	if o.has("lift") and str(def["kind"]) != "boss":
		vy = maxf(vy, float(o["lift"]) * (0.5 if str(def["kind"]) == "brute" else 1.0))
		air = true
	if o.has("drain") and game and game.player:
		game.player.heal(d * float(o["drain"]))
	flash = 0.15
	var col: Color = o.get("color", Color.WHITE)
	Fx.number(game, global_position + Vector3(0, float(def["height"]) + 0.8, 0), str(int(round(d))), col)
	if not o.get("dot", false) and game and game.player:
		game.player.ult = minf(100.0, game.player.ult + d * 0.05 * (1.0 + 0.06 * Game.card_lv(game.player, "vol")) * (1.0 + float(game.shop.m["ult"])))
	if hp <= 0.0:
		_die()
	return d


## Dano que manda un companero (evento "ed" en el anfitrion)
func net_damage(d: float, st: float, sl: float, lf: float) -> void:
	if not alive:
		return
	hp -= d
	flash = 0.15
	Fx.number(game, global_position + Vector3(0, float(def["height"]) + 0.8, 0), str(int(round(d))), Color("bfe6ff"))
	if st > 0.0:
		stun = maxf(stun, st * (0.25 if str(def["kind"]) == "boss" else 1.0))
	if sl > 0.0:
		slow = maxf(slow, sl)
	if lf > 0.0 and str(def["kind"]) != "boss":
		vy = maxf(vy, lf)
		air = true
	if hp <= 0.0:
		_die()


## Estado que manda el anfitrion (coopApplySnap)
func net_state(ns: String) -> void:
	if ns == "windup" and state != "windup" and model:
		model.play("slash", 0.1, 1.0)
	state = ns


func _die() -> void:
	alive = false
	Sfx.play("die", -4.0)
	death_t = 0.0
	_bar.visible = false
	_bar_bg.visible = false
	if _tele:
		_tele.queue_free()
		_tele = null
	if not rem and game.has_method("on_enemy_killed"):
		game.on_enemy_killed(self)


func tick(dt: float, target: Player, others: Array) -> void:
	if not alive:
		death_t += dt
		var k := death_t / 0.6
		scale = Vector3.ONE * maxf(0.01, 1.0 - k)
		position.y -= dt * 0.8
		if k >= 1.0:
			done = true
		return
	flash -= dt
	_bar.scale.x = maxf(0.001, clampf(hp / max_hp, 0.0, 1.0))
	if rem:
		var k := minf(1.0, dt * 12.0)
		var old := position
		position += (net_tp - position) * k
		yaw = lerp_angle(yaw, net_tyaw, k)
		vel = (position - old) / maxf(dt, 0.001)
		vel.y = 0.0
		_sync(dt)
		return

	if state == "spawn":
		t -= dt
		position.y = minf(0.0, -2.0 * (t / 0.6))
		if t <= 0.0:
			position.y = 0.0
			state = "chase"
		_sync(dt)
		return

	if burn > 0.0:
		burn -= dt
		burn_tick -= dt
		var vf := VfxFuego.get_for(game)
		if vf:
			vf.burning(self, burn)
		if burn_tick <= 0.0:
			burn_tick = 0.5
			damage(burn_dps * 0.5, Vector3.ZERO, Color8(0xff, 0x9a, 0x4a))
			if not alive:
				return
	stun -= dt
	slow -= dt
	mark -= dt
	root_t -= dt
	launch_t -= dt
	if game.abk:
		game.abk.tick_status(self, dt)
	if poison > 0.0:
		poison -= dt
		poison_tick -= dt
		if poison_tick <= 0.0:
			poison_tick = 0.5
			damage(2.55, Vector3.ZERO, Color8(0x7a, 0x2f, 0xd9))
			if not alive:
				return
	if launch_t > 0.0:
		position += launch_v * dt
	position += kb * dt
	kb *= exp(-5.0 * dt)
	if air or position.y > 0.0:
		vy -= 22.0 * dt
		position.y += vy * dt
		if position.y <= 0.0:
			position.y = 0.0
			vy = 0.0
			if air:
				air = false
				Fx.burst(game, position + Vector3(0, 0.2, 0), Color8(0x9a, 0x90, 0xa8), 8, 2.0, 0.35)
	else:
		position.y = 0.0

	var to_p := Vector3(target.global_position.x - position.x, 0, target.global_position.z - position.z)
	var dist := to_p.length()
	var dir_p := to_p / dist if dist > 0.0 else Vector3(0, 0, 1)
	if game and is_instance_valid(game.map) and game.map.has_method("nav"):
		var nt: Vector3 = game.map.nav(position, target.global_position)
		var to_n := Vector3(nt.x - position.x, 0, nt.z - position.z)
		if to_n.length() > 0.01:
			dir_p = to_n.normalized()
	var kind: String = def["kind"]
	if stun > 0.0 or air or launch_t > 0.0 or float(sx.get("hold", 0.0)) > 0.0:
		vel *= 0.85
	elif float(sx.get("fear", 0.0)) > 0.0 and sx.has("_ff"):
		var q: Vector3 = sx["_ff"]
		vel = Vector3(position.x - q.x, 0, position.z - q.z).normalized() * float(def["speed"])
		position += vel * dt
	elif not target.dead:
		cd -= dt
		if state == "chase":
			var want := dir_p
			var spd: float = float(def["speed"]) * (0.5 if slow > 0.0 else 1.0) * (game.abk.slow_k(self) if game.abk else 1.0)
			if kind == "ranged":
				if dist < 8.0:
					want = -dir_p
				elif dist < float(def["range"]) - 1.0:
					want = Vector3(-dir_p.z, 0, dir_p.x) * (1.0 if sin(Time.get_ticks_msec() * 0.0007 + ph) > 0.0 else -1.0)
					spd *= 0.5
			elif dist < float(def["radius"]) + 0.9:
				want = Vector3.ZERO
			for o in others:
				if o == self or not is_instance_valid(o) or not o.alive:
					continue
				var dx: float = position.x - o.position.x
				var dz: float = position.z - o.position.z
				var dd := sqrt(dx * dx + dz * dz)
				var mm := (float(def["radius"]) + float(o.def["radius"])) * 1.1
				if dd < mm and dd > 0.0:
					want.x += dx / dd * (mm - dd) * 1.5
					want.z += dz / dd * (mm - dd) * 1.5
			vel = vel.lerp(want * spd, minf(1.0, dt * 6.0))
			if root_t <= 0.0:
				position += vel * dt
			yaw = lerp_angle(yaw, atan2(dir_p.x, dir_p.z), minf(1.0, dt * 8.0))
			if cd <= 0.0 and dist < float(def["range"]) + (8.0 if kind == "boss" else 0.0) and float(sx.get("noAtk", 0.0)) <= 0.0:
				_start_attack(target)
		elif state == "windup":
			vel *= 0.8
			t -= dt
			if kind != "brute" and pattern != "charge":
				yaw = lerp_angle(yaw, atan2(dir_p.x, dir_p.z), minf(1.0, dt * (3.0 if kind == "boss" else 6.0)))
			if t <= 0.0:
				_strike(target)
		elif state == "recover":
			t -= dt
			vel *= 0.85
			if t <= 0.0:
				state = "chase"
		elif state == "charge":
			t -= dt
			position += charge_dir * 16.0 * dt
			if not hit_once and Vector2(target.global_position.x - position.x, target.global_position.z - position.z).length() < float(def["radius"]) + 0.8:
				hit_once = true
				target.hurt_from(self, dmg * 1.1, position)
			if t <= 0.0:
				state = "recover"
				t = 0.6
	_keep_in_arena()
	_sync(dt)


func _keep_in_arena() -> void:
	var r := Vector2(position.x, position.z).length()
	var lim := Game.arena_r - float(def["radius"])
	if r > lim:
		position.x *= lim / r
		position.z *= lim / r


func _start_attack(target: Player) -> void:
	var kind: String = def["kind"]
	state = "windup"
	var to_p := (target.global_position - position)
	to_p.y = 0
	to_p = to_p.normalized()
	t = float(def["windup"])
	if kind == "brute":
		atk_pt = position + to_p * 1.9
		_telegraph(atk_pt, 2.7, t)
	elif kind == "boss":
		atk_n += 1
		var dist := Vector2(target.global_position.x - position.x, target.global_position.z - position.z).length()
		if atk_n % 5 == 0:
			pattern = "summon"
			t = 0.8
		elif dist < 7.0:
			pattern = "slam"
			t = 1.1
			_telegraph(position, 7.5, 1.1)
		elif randf() < 0.5:
			pattern = "volley"
			t = 0.8
		else:
			pattern = "charge"
			t = 0.7
			charge_dir = to_p
			_telegraph(position + to_p * 5.0, 2.2, 0.7)
	if model and model.has_anim("slash"):
		model.play("slash", 0.1, 0.9)


func _telegraph(p: Vector3, r: float, life: float) -> void:
	Fx.telegraph(game, p, r, Color8(0xff, 0x34, 0x44), life)


func _strike(target: Player) -> void:
	var kind: String = def["kind"]
	var tp := target.global_position
	if kind == "melee":
		var v := Vector3(tp.x - position.x, 0, tp.z - position.z)
		if v.length() < float(def["range"]) + 0.7 and tp.y < 2.0 and v.normalized().dot(fwd()) > 0.2:
			target.hurt_from(self, dmg, position)
		Fx.arc(game, position + Vector3(0, 1, 0) + fwd() * 0.4, yaw, 1.8, 1.8, def["glow"], 0.3)
		state = "recover"
		t = 0.4
		cd = float(def["cd"])
	elif kind == "ranged":
		var from := position + Vector3(0, 1.45, 0) + fwd() * 0.5
		var tgt := tp + Vector3(0, 1.1, 0) + target.velocity * 0.25
		game.enemy_shoot(from, tgt - from, 15.0, dmg, def["glow"], 0.35)
		state = "recover"
		t = 0.4
		cd = float(def["cd"]) * randf_range(0.8, 1.2)
	elif kind == "brute":
		Fx.ring(game, atk_pt, def["glow"], 0.3, 2.9, 0.4)
		Fx.burst(game, atk_pt + Vector3(0, 0.3, 0), def["glow"], 25, 6.0)
		game.shake(0.15)
		if Vector2(tp.x - atk_pt.x, tp.z - atk_pt.z).length() < 2.9 and tp.y < 1.5:
			target.hurt_from(self, dmg, atk_pt)
		state = "recover"
		t = 0.6
		cd = float(def["cd"])
	else:
		if pattern == "slam":
			Fx.ring(game, position, def["glow"], 1.0, 8.0, 0.5)
			Fx.burst(game, position + Vector3(0, 0.4, 0), def["glow"], 60, 12.0)
			game.shake(0.45)
			if Vector2(tp.x - position.x, tp.z - position.z).length() < 7.6 and tp.y < 1.6:
				target.hurt_from(self, dmg * 1.2, position)
			state = "recover"
			t = 0.8
		elif pattern == "volley":
			var from := position + Vector3(0, 3, 0)
			for i in 14:
				var a := TAU * i / 14.0
				game.enemy_shoot(from, Vector3(sin(a), -0.08, cos(a)), 11.0, dmg * 0.5, def["glow"], 0.45)
			var tg := tp + Vector3(0, 1.1, 0) - from
			for i in [-1, 0, 1]:
				game.enemy_shoot(from, tg.rotated(Vector3.UP, i * 0.15), 16.0, dmg * 0.5, Color8(0xff, 0xaa, 0x55), 0.4)
			state = "recover"
			t = 0.6
		elif pattern == "charge":
			state = "charge"
			t = 0.75
			hit_once = false
		else:
			for i in 3:
				var a := randf() * TAU
				game.spawn_enemy("grunt", Vector3(position.x + sin(a) * 4.0, 0, position.z + cos(a) * 4.0))
			state = "recover"
			t = 0.6
		cd = float(def["cd"])


func _sync(_dt: float) -> void:
	if model:
		model.rotation.y = yaw
		if state == "chase" and vel.length() > 0.4:
			model.play("run", 0.2, clampf(vel.length() / 4.0, 0.6, 1.4))
		elif state == "chase" or state == "recover":
			if model.cur != "slash" or state == "chase":
				model.play("idle", 0.25)
