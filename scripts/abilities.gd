class_name Abilities
extends Node
## Habilidades de cada elemento: E (q), F (e) y R (definitiva).
## Portadas de ABIL, tryAbility, explodeAt, addArea y shoot() de la web.

const CD := {"q": 8.0, "e": 14.0}
const CDX := {"tierra": {"q": 10.5}, "luz": {"e": 20.0}}
const ARENA_R := 29.5

var game  # main.gd
var _timers: Array = []  # [{t, f}]
var _areas: Array = []  # {dur, t, tick, tt, obj, pos, on_update, on_tick, on_end}
var _shots: Array = []  # proyectiles de habilidades


func pl() -> Player:
	return game.player


func cd_of(el: String, k: String) -> float:
	if CDX.has(el) and CDX[el].has(k):
		return float(CDX[el][k])
	return float(CD.get(k, 10.0))


func try_ability(k: String) -> void:
	var p := pl()
	if p.dead or p.stun_t > 0.0:
		return
	var idx: int = {"q": 0, "e": 1, "r": 2}[k]
	var ab := AbKit.deck_ab(p.el)
	if k == "r":
		if p.ult < 100.0:
			return
		if game.abk.cast(p, p.el, 2, int(ab[2])):
			p.ult = 0.0
			BotStyle.rec("ult")
			game.net.ev({"k": "ab", "a": "r"})
		return
	if float(p.cds[k]) > 0.0:
		return
	if not game.abk.cast(p, p.el, idx, int(ab[idx])):
		return
	game.net.ev({"k": "ab", "a": k})
	BotStyle.rec(k)
	var card := 1.0 - 0.05 * Game.card_lv(p, "rec" if k == "q" else "conc")
	p.cds[k] = cd_of(p.el, k) * card * (1.0 - minf(0.5, float(game.shop.m["cd"])) if Game.sel_mode == "oleadas" else 1.0)


const SND := {
	"rayo": ["zap", "zap", "thunder"], "fuego": ["fire", "fire", "fire"], "tierra": ["rock", "rock", "quake"],
	"aire": ["wind", "wind", "wind"], "luz": ["light", "chime", "light"], "oscuridad": ["dark", "dark", "dark"],
}


func _run(el: String, k: String) -> void:
	var idx: int = {"q": 0, "e": 1, "r": 2}[k]
	if SND.has(el):
		Sfx.play(SND[el][idx])
	var m := "_%s_%s" % [el, k]
	if has_method(m):
		call(m)


# ------------------------------------------------------------------
# Utilidades (aimDir, groundTarget, inRadius, bestTarget...)
# ------------------------------------------------------------------

func later(t: float, f: Callable) -> void:
	_timers.append({"t": t, "f": f})


func elc() -> Color:
	return Game.el_color(pl().el)


func cam_flat() -> Vector3:
	var y: float = game.cam.yaw
	return Vector3(sin(y), 0, cos(y))


func chest() -> Vector3:
	return pl().global_position + Vector3(0, 1.3, 0)


func hand_pos() -> Vector3:
	return pl().global_position + Vector3(0, 1.35, 0) + cam_flat() * 0.6


func aim_point() -> Vector3:
	var c: Camera3D = game.cam
	var from := c.global_position
	var dir := -c.global_basis.z
	# Primer enemigo en la linea de mira
	var best := 60.0
	for e in game.enemies:
		if not e.alive:
			continue
		var cc: Vector3 = e.center()
		var t := (cc - from).dot(dir)
		if t < 0.0 or t > best:
			continue
		var closest := from + dir * t
		if closest.distance_to(cc) < float(e.def["radius"]) + 0.5:
			best = t
	if best < 60.0:
		return from + dir * best
	if dir.y < -0.01:
		var tg := -from.y / dir.y
		if tg < 60.0:
			return from + dir * tg
	return from + dir * 60.0


func aim_dir(from: Vector3) -> Vector3:
	var v := aim_point() - from
	if v.length() < 1.5:
		return cam_flat()
	return v.normalized()


func aim_enemy(range_m: float):
	var c: Camera3D = game.cam
	var from := c.global_position
	var dir := -c.global_basis.z
	var best = null
	var bt := range_m + 10.0
	for e in game.enemies:
		if not e.alive:
			continue
		var cc: Vector3 = e.center()
		var t := (cc - from).dot(dir)
		if t < 0.0 or t > bt:
			continue
		if (from + dir * t).distance_to(cc) < float(e.def["radius"]) + 0.6:
			bt = t
			best = e
	return best


func ground_target(max_r: float) -> Vector3:
	var g := aim_point()
	g.y = 0
	var pp := pl().global_position
	var v := Vector3(g.x - pp.x, 0, g.z - pp.z)
	if v.length() > max_r:
		g = pp + v.normalized() * max_r
	g.y = 0
	var d := Vector2(g.x, g.z).length()
	if d > ARENA_R:
		g.x *= ARENA_R / d
		g.z *= ARENA_R / d
	return g


func hdist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func in_radius(p: Vector3, r: float) -> Array:
	var out := []
	for e in game.enemies:
		if e.alive and hdist(e.global_position, p) < r + float(e.def["radius"]):
			out.append(e)
	return out


func nearest(p: Vector3, r: float, ex: Array = []):
	var b = null
	var bd := r
	for e in game.enemies:
		if not e.alive or e in ex:
			continue
		var d := hdist(e.global_position, p)
		if d < bd:
			bd = d
			b = e
	return b


func best_target(range_m: float, min_dot: float):
	var f := cam_flat()
	var pp := pl().global_position
	var b = null
	var bs := -9.0
	for e in game.enemies:
		if not e.alive:
			continue
		var v := Vector3(e.global_position.x - pp.x, 0, e.global_position.z - pp.z)
		var d := v.length()
		if d > range_m:
			continue
		var dot := v.normalized().dot(f)
		if dot < min_dot:
			continue
		var sc := dot - d * 0.01
		if sc > bs:
			bs = sc
			b = e
	return b


func seg_dist(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(1e-6, ab.length_squared()), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func out_dir(from: Vector3, to: Vector3) -> Vector3:
	var v := Vector3(to.x - from.x, 0, to.z - from.z)
	if v.length_squared() < 1e-4:
		v = Vector3(randf() - 0.5, 0, randf() - 0.5)
	return v.normalized()


func blocked_at(p: Vector3, r: float) -> bool:
	if Vector2(p.x, p.z).length() > ARENA_R - r:
		return true
	for c in game.cam.colliders:
		if Vector2(p.x - float(c["x"]), p.z - float(c["z"])).length() < float(c["r"]) + r:
			return true
	return false


func explode_at(p: Vector3, r: float, dmg: float, c: Color, o := {}) -> void:
	Sfx.play("boom")
	var vf := VfxFuego.get_for(game) if VfxFuego.is_fire(c) else null
	if vf:
		# Explosion simulada (fuego realista)
		vf.explode(p, clampf(r / 4.0, 0.7, 2.0))
	else:
		Fx.sphere(game, p, c, 0.5, r, 0.35, 0.7)
		Fx.sphere(game, p, Color.WHITE, 0.3, r * 0.45, 0.22, 0.6)
		Fx.ring(game, p, c, 0.4, r * 1.05, 0.45)
		Fx.burst(game, p, c, int(o.get("n", 40)), r * 2.2, 0.6, 0.25)
		Fx.flash(game, p + Vector3(0, 1, 0), c, 4.0, r * 4.0, 0.3)
	game.shake(float(o.get("shake", 0.1)))
	if game.siege:
		game.siege.area(p, r, dmg)
	for e in in_radius(p, r):
		var opt := {"knock": out_dir(p, e.global_position) * float(o.get("knock", 6.0)), "color": c}
		var extra: Dictionary = o.get("extra", {})
		opt.merge(extra, true)
		e.hit(dmg, opt)


func set_cast() -> void:
	var p := pl()
	p.yaw = game.cam.yaw
	p.atk = {}
	p.cast_t = 0.38
	if p.model:
		p.model.play("slash3", 0.08, 2.2)


## Zona activa durante un tiempo (addArea).
func add_area(a: Dictionary) -> Dictionary:
	a["t"] = 0.0
	a["tt"] = 0.0
	if a.has("obj"):
		if (a["obj"] as Node).get_parent() == null:
			game.add_child(a["obj"])
		if a.has("pos"):
			(a["obj"] as Node3D).global_position = a["pos"]
	_areas.append(a)
	return a


## Proyectil de habilidad (shoot): homing, pierce, onHit, onEnd.
func shoot(o: Dictionary) -> void:
	var n := Node3D.new()
	game.add_child(n)
	n.global_position = o["pos"]
	var r: float = o.get("r", 0.4)
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	mi.mesh = sm
	var c: Color = o.get("color", elc())
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 4.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 1.6
	l.omni_range = 4.0
	n.add_child(l)
	if r >= 0.3 and VfxFuego.is_fire(c):
		var vf := VfxFuego.get_for(game)
		if vf:
			mi.visible = false
			vf.fireball(n, r / 0.45)
	o["node"] = n
	o["vel"] = (o["dir"] as Vector3).normalized() * float(o["speed"])
	o["hit"] = []
	o["trail_t"] = 0.0
	_shots.append(o)


func _process(dt: float) -> void:
	if game == null or game.state != "play":
		return
	for i in range(_timers.size() - 1, -1, -1):
		var tm: Dictionary = _timers[i]
		tm["t"] = float(tm["t"]) - dt
		if float(tm["t"]) <= 0.0:
			_timers.remove_at(i)
			(tm["f"] as Callable).call()
	for i in range(_areas.size() - 1, -1, -1):
		var a: Dictionary = _areas[i]
		a["t"] = float(a["t"]) + dt
		if a.has("on_update"):
			(a["on_update"] as Callable).call(a, dt)
		if a.has("tick"):
			a["tt"] = float(a["tt"]) - dt
			if float(a["tt"]) <= 0.0:
				a["tt"] = float(a["tick"])
				if a.has("on_tick"):
					(a["on_tick"] as Callable).call(a)
		if float(a["t"]) >= float(a["dur"]):
			_areas.remove_at(i)
			if a.has("on_end"):
				(a["on_end"] as Callable).call(a)
			if a.has("obj") and is_instance_valid(a["obj"]):
				(a["obj"] as Node).queue_free()
	for i in range(_shots.size() - 1, -1, -1):
		var o: Dictionary = _shots[i]
		if not _shot_tick(o, dt):
			_shots.remove_at(i)
			if o.has("on_end"):
				(o["on_end"] as Callable).call((o["node"] as Node3D).global_position)
			(o["node"] as Node).queue_free()


func _shot_tick(o: Dictionary, dt: float) -> bool:
	var n: Node3D = o["node"]
	o["life"] = float(o.get("life", 2.0)) - dt
	var v: Vector3 = o["vel"]
	if o.get("homing", false):
		var tg = o.get("target")
		if tg == null or not is_instance_valid(tg) or not tg.alive:
			tg = nearest(n.global_position, 18.0)
			o["target"] = tg
		if tg:
			var want: Vector3 = (tg.center() - n.global_position).normalized() * v.length()
			v = v.lerp(want, minf(1.0, dt * float(o.get("turn", 4.0))))
			o["vel"] = v
	n.global_position += v * dt
	o["trail_t"] = float(o["trail_t"]) - dt
	if float(o["trail_t"]) <= 0.0:
		o["trail_t"] = 0.05
		Fx.burst(game, n.global_position, o.get("color", elc()), 2, 0.8, 0.35, 0.18)
	if float(o["life"]) <= 0.0 or n.global_position.y < 0.05 or Vector2(n.global_position.x, n.global_position.z).length() > ARENA_R + 3.0:
		return false
	var r: float = o.get("r", 0.4)
	var hit: Array = o["hit"]
	for e in game.enemies:
		if not e.alive or e in hit:
			continue
		if n.global_position.distance_to(e.center()) < r + float(e.def["radius"]) + 0.2:
			hit.append(e)
			if o.has("on_hit"):
				(o["on_hit"] as Callable).call(e)
			if not o.get("pierce", false):
				return false
	return true


func _area_mesh(mesh: Mesh, c: Color, alpha: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi


# ------------------------------------------------------------------
# RAYO
# ------------------------------------------------------------------

func _rayo_q() -> void:
	var c := elc()
	var from := hand_pos()
	set_cast()
	var cur = aim_enemy(24.0)
	if cur == null or hdist(cur.global_position, pl().global_position) > 24.0:
		cur = best_target(22.0, 0.86)
	if cur == null:
		Fx.bolt(game, from, from + aim_dir(from) * 16.0, c, 0.14, 0.25)
		return
	var src := from
	var dmg := 34.0
	var hit := []
	for i in 4:
		if cur == null:
			break
		hit.append(cur)
		var cc: Vector3 = cur.center()
		Fx.bolt(game, src, cc, c, 0.15, 0.3)
		Fx.burst(game, cc, c, 14, 5.0, 0.3)
		cur.hit(dmg, {"stun": 0.35, "color": c})
		src = cc
		dmg *= 0.82
		cur = nearest(cur.global_position, 8.0, hit)


func _rayo_e() -> void:
	var c := elc()
	var dir := cam_flat()
	var p := pl()
	var start := p.global_position
	var dist := 0.0
	while dist < 9.0:
		if blocked_at(start + dir * (dist + 0.5), 0.45):
			break
		dist += 0.5
	var end := start + dir * dist
	p.yaw = game.cam.yaw
	for e in game.enemies:
		if e.alive and seg_dist(Vector3(e.global_position.x, 0, e.global_position.z), Vector3(start.x, 0, start.z), Vector3(end.x, 0, end.z)) < 1.6 + float(e.def["radius"]):
			e.hit(42.0, {"stun": 0.7, "color": c})
	var vr := VfxRayo.get_for(game)
	if vr:
		vr.trail(start + Vector3(0, 1, 0), end + Vector3(0, 1, 0), 0.7)
	else:
		Fx.bolt(game, start + Vector3(0, 1, 0), end + Vector3(0, 1, 0), c, 0.25, 0.35)
	p.global_position = Vector3(end.x, p.global_position.y, end.z)
	var tg = nearest(end, 30.0)
	if tg:
		game.cam.yaw = atan2(tg.global_position.x - end.x, tg.global_position.z - end.z)
		p.yaw = game.cam.yaw
	p.inv = 0.3
	p.velocity = Vector3.ZERO


func _rayo_r() -> void:
	var c := elc()
	set_cast()
	var cloud := _area_mesh(CylinderMesh.new(), Color(0.17, 0.18, 0.29), 0.6)
	(cloud.mesh as CylinderMesh).height = 0.3
	(cloud.mesh as CylinderMesh).top_radius = 14.0
	(cloud.mesh as CylinderMesh).bottom_radius = 14.0
	(cloud.material_override as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	add_area({"dur": 4.2, "tick": 0.2, "obj": cloud,
		"on_update": func(_a, _dt): cloud.global_position = pl().global_position + Vector3(0, 16, 0),
		"on_tick": func(_a):
			var pp := pl().global_position
			var cands := in_radius(pp, 20.0)
			var q: Vector3
			if cands.size() > 0:
				var e = cands[randi() % cands.size()]
				q = Vector3(e.global_position.x, 0, e.global_position.z)
			else:
				q = Vector3(pp.x + randf_range(-12, 12), 0, pp.z + randf_range(-12, 12))
			Fx.bolt(game, Vector3(q.x + randf_range(-2, 2), 16, q.z + randf_range(-2, 2)), Vector3(q.x, 0.1, q.z), c, 0.32, 0.3)
			if VfxRayo.get_for(game) == null:
				Fx.ring(game, q, c, 0.3, 3.0, 0.4)
				Fx.burst(game, q + Vector3(0, 0.3, 0), c, 18, 6.0, 0.4)
			for e in in_radius(q, 2.6):
				e.hit(46.0, {"stun": 0.45, "color": c})
			game.shake(0.08)})


# ------------------------------------------------------------------
# FUEGO
# ------------------------------------------------------------------

func _fuego_q() -> void:
	var c := elc()
	var from := hand_pos()
	set_cast()
	shoot({"pos": from, "dir": aim_dir(from), "speed": 26.0, "r": 0.45, "life": 2.5, "color": c,
		"on_end": func(p: Vector3): explode_at(p, 3.6, 44.0, c, {"extra": {"burn": 3.0, "burnDps": 9.0}})})


func _fuego_e() -> void:
	var c := elc()
	var pp := pl().global_position
	set_cast()
	var vf := VfxFuego.get_for(game)
	if vf:
		vf.ring(pp, 7.0)
	else:
		Fx.ring(game, pp, c, 0.5, 7.0, 0.45)
		Fx.ring(game, pp, Color8(0xff, 0xd2, 0x7a), 0.3, 5.0, 0.35)
		Fx.burst(game, pp + Vector3(0, 0.4, 0), c, 90, 14.0, 0.45, 0.3)
	for e in in_radius(pp, 6.8):
		e.hit(38.0, {"burn": 3.0, "burnDps": 8.0, "knock": out_dir(pp, e.global_position) * 10.0, "color": c})
	Fx.flash(game, chest(), c, 4.0, 14.0, 0.3)


func _fuego_r() -> void:
	var c := elc()
	var t := ground_target(24.0)
	set_cast()
	Fx.telegraph(game, t, 7.0, c, 0.9)
	var start := t + Vector3(-7, 26, -5)
	var met := _area_mesh(SphereMesh.new(), c, 0.95)
	(met.mesh as SphereMesh).radius = 1.6
	(met.mesh as SphereMesh).height = 3.2
	var vf := VfxFuego.get_for(game)
	if vf:
		met.visible = false
	add_area({"dur": 0.9, "obj": met, "pos": start,
		"on_update": func(a, _dt):
			var k: float = float(a["t"]) / 0.9
			met.global_position = start.lerp(t, k * k)
			if vf == null:
				Fx.burst(game, met.global_position, c, 4, 2.0, 0.5, 0.5),
		"on_end": func(_a):
			explode_at(t + Vector3(0, 0.5, 0), 7.5, 170.0, c, {"n": 120, "shake": 0.55, "knock": 12.0, "extra": {"burn": 4.0, "burnDps": 12.0, "lift": 5.0}})
			var scorch := _area_mesh(CylinderMesh.new(), c, 0.35)
			(scorch.mesh as CylinderMesh).height = 0.02
			(scorch.mesh as CylinderMesh).top_radius = 5.0
			(scorch.mesh as CylinderMesh).bottom_radius = 5.0
			if vf:
				scorch.visible = false
				vf.ground_fire(t, 4.0, 3.5)
			add_area({"dur": 3.5, "tick": 0.5, "obj": scorch, "pos": t + Vector3(0, 0.04, 0),
				"on_tick": func(_b):
					if vf == null:
						Fx.burst(game, t + Vector3(randf_range(-4, 4), 0.2, randf_range(-4, 4)), c, 6, 2.5, 0.6)
					for e in in_radius(t, 5.0):
						e.hit(12.0, {"burn": 2.0, "burnDps": 8.0, "dot": true, "color": c})})})
	if vf:
		vf.meteor(met)


# ------------------------------------------------------------------
# TIERRA
# ------------------------------------------------------------------

func _tierra_q() -> void:
	var c := elc()
	var dir := cam_flat()
	var o := pl().global_position
	var hit := []
	set_cast()
	for i in 8:
		later(i * 0.05, func():
			var p := o + dir * (2.0 + i * 1.7)
			if Vector2(p.x, p.z).length() > ARENA_R:
				return
			Fx.spike(game, p, 1.0 + i * 0.06, c)
			for e in in_radius(p, 1.5):
				if not e in hit:
					hit.append(e)
					e.hit(36.0, {"lift": 5.5, "stun": 0.6, "color": c}))


func _tierra_e() -> void:
	var c := elc()
	var p := pl()
	set_cast()
	p.armor_t = 5.0
	var shell := _area_mesh(SphereMesh.new(), c, 0.28)
	(shell.mesh as SphereMesh).radius = 1.3
	(shell.mesh as SphereMesh).height = 2.6
	(shell.material_override as StandardMaterial3D).blend_mode = BaseMaterial3D.BLEND_MODE_MIX
	add_area({"dur": 5.0, "obj": shell,
		"on_update": func(a, _dt):
			shell.global_position = p.global_position + Vector3(0, 1, 0)
			shell.rotation.y += 0.02
			(shell.material_override as StandardMaterial3D).albedo_color.a = (0.28 * (5.0 - float(a["t"])) * 2.0) if float(a["t"]) > 4.5 else 0.28})
	Fx.ring(game, p.global_position, c, 0.5, 4.8, 0.4)
	Fx.burst(game, p.global_position + Vector3(0, 0.3, 0), c, 40, 7.0, 0.5, 0.25)
	for e in in_radius(p.global_position, 4.6):
		e.hit(26.0, {"stun": 0.5, "knock": out_dir(p.global_position, e.global_position) * 8.0, "color": c})
	game.shake(0.15)


func _tierra_r() -> void:
	var c := elc()
	set_cast()
	for i in 3:
		later(i * 0.75, func():
			var pp := pl().global_position
			Fx.ring(game, pp, c, 1.0, 12.0, 0.6)
			Fx.ring(game, pp, Color.WHITE, 1.0, 8.0, 0.4)
			game.shake(0.4)
			for k in 10:
				var a := randf() * TAU
				var r := randf_range(2.5, 11.0)
				var q := Vector3(pp.x + sin(a) * r, 0, pp.z + cos(a) * r)
				if not blocked_at(q, 0.1):
					Fx.spike(game, q, randf_range(0.8, 1.4), c)
			for e in in_radius(pp, 11.5):
				e.hit(55.0, {"stun": 1.0, "lift": 4.0, "color": c}))


# ------------------------------------------------------------------
# AIRE
# ------------------------------------------------------------------

func _aire_q() -> void:
	var c := elc()
	var from := chest()
	var dir := aim_dir(from)
	set_cast()
	var kd := Vector3(dir.x, 0, dir.z).normalized()
	shoot({"pos": from, "dir": dir, "speed": 34.0, "r": 1.2, "life": 0.75, "pierce": true, "color": c,
		"on_hit": func(e): e.hit(32.0, {"knock": kd * 12.0, "lift": 2.0, "color": c})})


func _aire_e() -> void:
	var c := elc()
	var dir := cam_flat()
	set_cast()
	var pos := pl().global_position + dir * 3.0
	var g := Node3D.new()
	for i in 4:
		var cm := CylinderMesh.new()
		cm.top_radius = 0.6 + i * 0.55
		cm.bottom_radius = 0.3 + i * 0.5
		cm.height = 1.2
		cm.cap_top = false
		cm.cap_bottom = false
		var m := _area_mesh(cm, c, 0.22)
		m.position.y = 0.6 + i * 1.1
		g.add_child(m)
	add_area({"dur": 4.5, "tick": 0.2, "obj": g, "pos": pos, "ap": pos,
		"on_update": func(a, dt):
			var nx: Vector3 = a["ap"] + dir * 4.0 * dt
			if not blocked_at(nx, 0.5):
				a["ap"] = nx
			g.global_position = a["ap"]
			for i in g.get_child_count():
				(g.get_child(i) as Node3D).rotation.y += dt * (6.0 + i * 2.0)
			for e in in_radius(a["ap"], 6.0):
				if str(e.def["kind"]) == "boss":
					continue
				var v := Vector3(a["ap"].x - e.global_position.x, 0, a["ap"].z - e.global_position.z)
				if v.length() > 0.5:
					e.position += v.normalized() * dt * 5.0,
		"on_tick": func(a):
			Fx.burst(game, a["ap"] + Vector3(0, randf_range(0.5, 4.0), 0), c, 4, 4.0, 0.4)
			for e in in_radius(a["ap"], 2.2):
				e.hit(10.0, {"lift": 1.6, "color": c})})


func _aire_r() -> void:
	var c := elc()
	set_cast()
	var pp := pl().global_position
	var tg := in_radius(pp, 15.0)
	Fx.ring(game, pp, c, 1.0, 15.0, 0.6)
	Fx.ring(game, pp, Color.WHITE, 1.0, 10.0, 0.5)
	for i in 12:
		var a := randf() * TAU
		var r := randf_range(1, 14)
		Fx.burst(game, Vector3(pp.x + sin(a) * r, 0.3, pp.z + cos(a) * r), c, 6, 12.0, 0.8)
	for e in tg:
		e.hit(50.0, {"lift": 10.0, "color": c})
	later(1.2, func():
		for e in tg:
			if is_instance_valid(e) and e.alive:
				e.hit(70.0, {"stun": 0.8, "color": c})
				Fx.ring(game, e.global_position, c, 0.3, 3.0, 0.4)
		game.shake(0.3))


# ------------------------------------------------------------------
# LUZ
# ------------------------------------------------------------------

func _luz_q() -> void:
	var c := elc()
	var from := chest()
	var dir := aim_dir(from)
	var end := from + dir * 26.0
	set_cast()
	Fx.bolt(game, from, end, Color.WHITE, 0.08, 0.35)
	Fx.bolt(game, from, end, c, 0.25, 0.35)
	for e in game.enemies:
		if e.alive and seg_dist(e.center(), from, end) < 0.9 + float(e.def["radius"]):
			e.hit(50.0, {"stun": 0.3, "color": c})
	Fx.flash(game, from, c, 4.0, 14.0, 0.2)


func _luz_e() -> void:
	var c := elc()
	var p := pl()
	set_cast()
	p.heal(p.max_hp * 0.3)
	Fx.pillar(game, p.global_position, c, 1.2, 9.0, 0.7)
	Fx.sphere(game, chest(), c, 0.5, 8.0, 0.45, 0.4)
	Fx.ring(game, p.global_position, c, 0.5, 8.0, 0.5)
	Fx.burst(game, chest(), c, 40, 6.0, 0.7)
	for e in in_radius(p.global_position, 8.0):
		e.hit(20.0, {"stun": 1.8, "color": c})
	Fx.flash(game, chest(), c, 5.0, 16.0, 0.4)


func _luz_r() -> void:
	var c := elc()
	set_cast()
	var pp := pl().global_position
	var tg := []
	for e in game.enemies:
		if e.alive and hdist(e.global_position, pp) < 24.0:
			tg.append(e)
	tg.sort_custom(func(a, b): return hdist(a.global_position, pp) < hdist(b.global_position, pp))
	var pts := []
	for i in mini(8, tg.size()):
		pts.append(Vector3(tg[i].global_position.x, 0, tg[i].global_position.z))
	while pts.size() < 6:
		var a := randf() * TAU
		var r := randf_range(3, 12)
		pts.append(Vector3(pp.x + sin(a) * r, 0, pp.z + cos(a) * r))
	for i in pts.size():
		var q: Vector3 = pts[i]
		later(i * 0.12, func():
			Fx.telegraph(game, q, 1.8, c, 0.35)
			later(0.35, func():
				Fx.pillar(game, q, c, 1.6, 22.0, 0.55)
				Fx.pillar(game, q, Color.WHITE, 0.55, 22.0, 0.4)
				Fx.ring(game, q, c, 0.4, 3.8, 0.5)
				Fx.burst(game, q + Vector3(0, 0.3, 0), c, 24, 6.0, 0.5)
				for e in in_radius(q, 2.3):
					e.hit(115.0, {"stun": 1.0, "color": c})
				game.shake(0.1)))


# ------------------------------------------------------------------
# OSCURIDAD
# ------------------------------------------------------------------

func _oscuridad_q() -> void:
	var c := elc()
	var from := hand_pos()
	set_cast()
	var tg = aim_enemy(25.0)
	if tg == null:
		tg = best_target(25.0, 0.8)
	shoot({"pos": from, "dir": aim_dir(from), "speed": 15.0, "r": 0.5, "life": 3.0, "color": c, "homing": true, "turn": 4.0, "target": tg,
		"on_hit": func(e): e.hit(44.0, {"drain": 0.5, "slow": 2.5, "color": c}),
		"on_end": func(p: Vector3):
			Fx.sphere(game, p, c, 0.3, 2.4, 0.3, 0.6)
			for e in in_radius(p, 2.2):
				e.hit(16.0, {"color": c})})


func _oscuridad_e() -> void:
	var c := elc()
	var p := pl()
	var t = aim_enemy(18.0)
	if t == null or hdist(t.global_position, p.global_position) > 18.0:
		t = best_target(16.0, 0.7)
	_smoke(p.global_position, c)
	if t:
		var d := out_dir(p.global_position, t.global_position)
		var dest: Vector3 = t.global_position + d * (float(t.def["radius"]) + 1.1)
		dest.y = 0.0
		p.global_position = dest
		game.cam.yaw = atan2(-d.x, -d.z)
		p.yaw = game.cam.yaw
		t.hit(58.0, {"stun": 1.0, "drain": 0.3, "color": c})
	else:
		var dir := cam_flat()
		var dist := 0.0
		while dist < 6.0 and not blocked_at(p.global_position + dir * (dist + 0.5), 0.45):
			dist += 0.5
		p.global_position += dir * dist
	p.inv = 0.3
	p.velocity = Vector3.ZERO
	_smoke(p.global_position, c)
	set_cast()


func _smoke(p: Vector3, c: Color) -> void:
	Fx.burst(game, Vector3(p.x, 1, p.z), c, 40, 4.0, 0.6, 0.3)
	Fx.sphere(game, Vector3(p.x, 1, p.z), c, 0.4, 2.0, 0.3, 0.6)


func _oscuridad_r() -> void:
	var c := elc()
	var t := ground_target(22.0)
	set_cast()
	var g := Node3D.new()
	var core := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.3
	sm.height = 2.6
	core.mesh = sm
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color.BLACK
	cmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	core.material_override = cmat
	g.add_child(core)
	var halo := _area_mesh(SphereMesh.new(), c, 0.25)
	(halo.mesh as SphereMesh).radius = 1.9
	(halo.mesh as SphereMesh).height = 3.8
	g.add_child(halo)
	add_area({"dur": 5.0, "tick": 0.25, "obj": g, "pos": Vector3(t.x, 1.3, t.z),
		"on_update": func(a, dt):
			var s := 1.0 + sin(float(a["t"]) * 8.0) * 0.06
			core.scale = Vector3.ONE * s
			Fx.burst(game, Vector3(t.x, 1.3, t.z) + Vector3(randf_range(-6, 6), randf_range(0, 2), randf_range(-6, 6)), c, 1, 2.0, 0.5)
			for e in in_radius(t, 10.0):
				var v := Vector3(t.x - e.global_position.x, 0, t.z - e.global_position.z)
				var k: String = e.def["kind"]
				if v.length() > 0.8:
					e.position += v.normalized() * dt * (1.0 if k == "boss" else (3.0 if k == "brute" else 6.0)),
		"on_tick": func(_a):
			for e in in_radius(t, 3.5):
				e.hit(9.0, {"drain": 0.2, "dot": true, "color": c}),
		"on_end": func(_a):
			Fx.sphere(game, Vector3(t.x, 1.3, t.z), c, 7.0, 0.2, 0.35, 0.5)
			later(0.3, func(): explode_at(Vector3(t.x, 1, t.z), 6.0, 90.0, c, {"knock": 10.0, "shake": 0.35}))})


func clear() -> void:
	_timers.clear()
	for a in _areas:
		if a.has("obj") and is_instance_valid(a["obj"]):
			(a["obj"] as Node).queue_free()
	_areas.clear()
	for o in _shots:
		if is_instance_valid(o["node"]):
			(o["node"] as Node).queue_free()
	_shots.clear()
