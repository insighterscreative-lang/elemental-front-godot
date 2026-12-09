class_name SiegeCav
extends Node3D
## Etapa de caballeria del asedio (cavStart, cavSetup, cavCine, cavTick de la web).
## Las flechas te derriban, despiertas sobre un caballo y cargas con la caballeria
## de la Luz contra los arqueros de Lucifer.

const ELS := ["fuego", "tierra", "aire", "luz", "oscuridad", "rayo"]
const MARK_COL := Color(1.0, 0.165, 0.102)

var sg: Siege
var game
var on := false
var ph := ""
var t := 0.0
var d_t := 0.0
var P := {}
var M: Array = []
var mk: Array = []
var sh: Array = []
var side := 1
var ac := Vector2.ZERO
var fcs := {}
var a0 := 1
var ride_t := 0.0
var fl_done := false
var ret := false
var close_on := false
var rain_t := 0.0
var mr_t := 0.0
var sh_t := 0.0
var v_t := 0.0
var sky_t := 0.0
var z0 := -560.0
var z1 := -213.0
var _hud: Control
var _bar: ColorRect
var _fade: ColorRect
var _cam := {}


func setup(s: Siege) -> void:
	sg = s
	game = s.game
	_hud = Control.new()
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sg.hud.add_child(_hud)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 5)
	box.anchor_left = 0.5
	box.anchor_right = 0.5
	box.anchor_top = 1.0
	box.anchor_bottom = 1.0
	box.offset_left = -130
	box.offset_right = 130
	box.offset_top = -118 - 24
	box.offset_bottom = -118
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := WUI.lbl("CABALLO", 11, Color("e9dcc0"), WUI.cinzel(true), 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	l.add_theme_constant_override("shadow_outline_size", 6)
	box.add_child(l)
	var bg := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.border_color = Color(0.913, 0.862, 0.753, 0.35)
	sb.set_border_width_all(1)
	bg.add_theme_stylebox_override("panel", sb)
	bg.custom_minimum_size = Vector2(240, 7)
	bg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bar = ColorRect.new()
	_bar.color = Color("b0703a")
	_bar.size = Vector2(240, 7)
	bg.add_child(_bar)
	box.add_child(bg)
	_hud.add_child(box)
	_hud.visible = false
	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	sg.hud.add_child(_fade)


func start() -> void:
	if on:
		return
	if sg.intro_set:
		sg.intro_set = false
		sg.intro_done = true
		sg._shield_mesh(false)
		game.cam.fp_body = false
		game.cam.zoom_t = CameraRig.CAM_DEF
	on = true
	ph = "death"
	t = 0.0
	d_t = 0.0
	if game.coop_on and not game.coop_guest:
		game.net.ev({"k": "cav"})


func busy() -> bool:
	return on and (ph == "death" or ph == "cine")


func mounted() -> bool:
	return on and not P.is_empty() and not P["down"] and ph != "cine"


func _fade_to(a: float) -> void:
	var tw := _fade.create_tween()
	tw.tween_property(_fade, "modulate:a", a, 0.7)


func _archers() -> Array:
	var L: Array = []
	for a in sg.A:
		if a.team == 1 and a.alive and a.role == "arch":
			L.append(a)
	return L


# ------------------------------------------------------------------
# Muerte por flechas (cavDeath)
# ------------------------------------------------------------------

func _death(dt: float) -> void:
	var pl = game.player
	var pp: Vector3 = pl.global_position
	var c := sg._arch_c()
	d_t -= dt
	if t < 1.3 and d_t <= 0.0:
		d_t = 0.07
		for i in 4:
			var x1 := pp.x + randf_range(-3.5, 3.5)
			var zz1 := pp.z + randf_range(-3.5, 3.5)
			var x0 := c.x + randf_range(-60, 60)
			var zz0 := c.y + randf_range(-20, 20)
			sg.arrows.append({"x0": x0, "z0": zz0, "x1": x1, "z1": zz1, "t": -randf_range(0, 0.2), "T": randf_range(0.8, 1.1),
				"h": maxf(30.0, Vector2(x1 - x0, zz1 - zz0).length() * 0.25), "team": 1, "rock": false, "cav": true})
	if t >= 1.05 and not pl.dead:
		pl.hp = 0.0
		pl.dead = true
		pl.atk = {}
		game.shake(0.3)
		Sfx.play("die")
		Fx.burst(game, pp + Vector3(0, 1.2, 0), Color8(0x6a, 0x0a, 0x0a), 18, 3.0, 0.6, 0.3)
	if t >= 2.8 and _fade.modulate.a < 0.01:
		_fade_to(1.0)
	if t >= 3.5:
		ph = "cine"
		t = 0.0


# ------------------------------------------------------------------
# Preparacion (cavSetup)
# ------------------------------------------------------------------

func _horse(col: Color) -> Dictionary:
	var root := Node3D.new()
	add_child(root)
	var hs: PackedScene = load("res://assets/models/caballo.glb")
	var horse: Node3D = hs.instantiate()
	root.add_child(horse)
	horse.scale = Vector3.ONE * 1.12
	horse.rotation.y = PI * 0.5
	horse.position.y = 1.012 * 1.12
	var ap := AnimRetarget.find_player(horse)
	if ap and ap.has_animation("c_Canter"):
		ap.play("c_Walk" if ap.has_animation("c_Walk") else "c_Canter")
	for c in AnimRetarget._all_nodes(horse):
		if c is MeshInstance3D and str(c.name).to_lower().contains("manta"):
			var m := StandardMaterial3D.new()
			m.albedo_color = col
			(c as MeshInstance3D).material_override = m
	return {"root": root, "horse": horse, "ap": ap, "sy": (1.012 + 0.415) * 1.12}


func _lance(col: Color) -> Node3D:
	var lance := Node3D.new()
	var lm := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.03
	cm.bottom_radius = 0.07
	cm.height = 3.6
	lm.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	lm.material_override = mat
	lm.rotation.x = PI * 0.5
	lm.position.z = 1.2
	lance.add_child(lm)
	var tip := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.0
	tm.bottom_radius = 0.05
	tm.height = 0.3
	tip.mesh = tm
	tip.rotation.x = PI * 0.5
	tip.position.z = 3.15
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.85, 0.85, 0.9)
	tmat.metallic = 0.8
	tip.material_override = tmat
	lance.add_child(tip)
	add_child(lance)
	return lance


func _setup() -> void:
	var pl = game.player
	sg.reals_clear()
	sg.clash_e = null
	sg.ring = {}
	if sg.ring_m:
		sg.ring_m.visible = false
	side = -1 if pl.global_position.x <= 0.0 else 1
	var back: float = sg.FRONT
	for a in sg.A:
		if a.team == 1 and a.alive and a.role != "arch" and a.z < back:
			back = a.z
	var zS: float = sg.FRONT + 100.0
	z1 = zS + 12.0
	z0 = maxf(-600.0, minf(back - 25.0, zS - 430.0))
	var AR := _archers()
	var c0 := sg._arch_c()
	var nF := mini(48, int(round(AR.size() * 0.2)))
	var used := {}
	for sd in [-1, 1]:
		var L: Array = []
		for a in AR:
			if not used.has(a):
				L.append(a)
		L.sort_custom(func(p, q): return sd * (q.x - p.x) < 0.0)
		for i in mini(nF, L.size()):
			var a: Siege.Agent = L[i]
			used[a] = true
			a.cav_fix = Vector2(sd * (sg.X + 4.0) + randf_range(-16, 16), sg.FRONT - 22.0 + randf_range(-14, 14))
			a.cav_fl = sd
			a.cav_has = true
	for a in AR:
		if not used.has(a):
			a.cav_fix = Vector2(a.x, z0 + (a.z - c0.y) * 0.6)
			a.cav_fl = 0
			a.cav_has = true
		a.x = a.cav_fix.x
		a.z = a.cav_fix.y
		a.yaw = 0.0
		a.wp = []
		a.tgt = null
	ac = _cen(AR, 0, Vector2(0, z0))
	fcs = {-1: _cen(AR, -1, Vector2.INF), 1: _cen(AR, 1, Vector2.INF)}
	a0 = maxi(1, AR.size())
	ride_t = 0.0
	fl_done = false
	var zO: float = (sg.FRONT - 22.0 + z0) / 2.0
	for sd in [-1, 1]:
		var px: float = sd * (sg.X + 4.0)
		var L: Array = []
		for a in sg.A:
			if a.team != 1 or not a.alive or a.role == "arch" or a.big or a.cav_has:
				continue
			L.append([Vector2(a.x - px, a.z - zO).length(), a])
		L.sort_custom(func(p, q): return p[0] < q[0])
		for i in mini(16, L.size()):
			var a: Siege.Agent = L[i][1]
			a.wp = [Vector2(px + randf_range(-11, 11), zO + randf_range(-12, 12))]
			a.role = "flank"
			a.spk = 1.35
	var x0: float = side * (sg.X + 4.0)
	var pz: float = z1 - 12.0
	var H := _horse(Color("e9dcc0"))
	P = {"H": H, "x": x0, "z": pz, "yaw": PI, "spd": 0.0, "hp": 320.0, "mhp": 320.0, "down": false,
		"fall": {}, "sw": 0.0, "swS": 1, "swHit": false, "jolt": 0.0, "inv": 0.0, "z1": pz}
	pl.set_physics_process(false)
	pl.velocity = Vector3.ZERO
	pl.atk = {}
	pl.yaw = PI
	game.cam.yaw = PI
	game.cam.pitch = 0.18
	game.cam.zoom_t = 1.0
	game.cam.zoom = 1.0
	if pl.model:
		Joust._sit(pl.model)
	M.clear()
	var n := 32
	for i in n:
		var el: String = ELS[randi() % ELS.size()]
		var col: Color = Game.EL[el]["c"]
		var h := _horse(col.darkened(0.3))
		var r := CharacterModel.new()
		(h["root"] as Node3D).add_child(r)
		r.setup(CharacterModel.kind_for(el, "espada"))
		r.position = Vector3(0, float(h["sy"]) - 0.98, 0)
		r.play("idle", 0.0)
		Joust._sit(r)
		var ln := _lance(col.lightened(0.2))
		M.append({"H": h, "R": r, "L": ln, "x": x0 + (i % 6 - 2.5) * 4.2 + randf_range(-1, 1),
			"z": pz + 6.0 + floorf(i / 6.0) * 5.0 + randf_range(-1, 1), "yaw": PI, "spd": 0.0, "hp": 100.0,
			"tgt": null, "cd": 0.0, "sT": 0.0, "fall": {}, "dead": false, "slot": i})
	rain_t = 0.0
	ret = false
	close_on = false
	sh.clear()


func _cen(AR: Array, f: int, def: Vector2) -> Vector2:
	var x := 0.0
	var z := 0.0
	var n := 0
	for a in AR:
		if a.cav_fl == f:
			x += a.x
			z += a.z
			n += 1
	return Vector2(x / n, z / n) if n > 0 else def


func end() -> void:
	for m in M:
		if is_instance_valid(m["H"]["root"]):
			(m["H"]["root"] as Node3D).queue_free()
		if is_instance_valid(m["L"]):
			(m["L"] as Node3D).queue_free()
	M.clear()
	if not P.is_empty() and is_instance_valid(P["H"]["root"]):
		(P["H"]["root"] as Node3D).queue_free()
	if not P.is_empty() and not P["down"]:
		_unseat()
	P = {}
	for k in mk:
		(k["g"] as Node3D).queue_free()
	mk.clear()
	on = false
	ph = ""
	_hud.visible = false
	_fade.modulate.a = 0.0
	sg.box_hold = false
	_cam = {}


func _unseat() -> void:
	var pl = game.player
	pl.set_physics_process(true)
	pl.input_enabled = true
	if pl.model:
		pl.model.cur = ""
		if pl.model.player:
			pl.model.player.play("idle", 0.1)


# ------------------------------------------------------------------
# Caballos (jsHorseTick)
# ------------------------------------------------------------------

func _horse_tick(H: Dictionary, x: float, z: float, yaw: float, spd: float) -> void:
	var root: Node3D = H["root"]
	root.position = Vector3(x, 0, z)
	root.rotation.y = yaw
	var ap: AnimationPlayer = H["ap"]
	if ap:
		var want := "c_Sprint" if spd > 9.0 else ("c_Canter" if spd > 2.0 else ("c_Walk" if spd > 0.3 else "c_Idle"))
		if not ap.has_animation(want):
			want = "c_Walk"
		if ap.has_animation(want) and ap.current_animation != want:
			ap.play(want, 0.3)
		ap.speed_scale = clampf(spd / 8.0, 0.4, 1.4) if spd > 0.3 else 1.0


func _seat_pl(dt: float) -> void:
	var pl = game.player
	var H: Dictionary = P["H"]
	var y := float(H["sy"]) - 0.98
	pl.global_position = Vector3(float(P["x"]), y + float(P["jolt"]), float(P["z"]))
	pl.yaw = float(P["yaw"])
	if pl.model:
		pl.model.rotation.y = pl.yaw
		pl.model.visible = true
	if float(P["sw"]) > 0.0 and pl.model and pl.model.skel:
		_swing_pose(pl.model)


func _swing_pose(m: CharacterModel) -> void:
	Joust._sit(m)
	var u := 1.0 - float(P["sw"]) / 0.42
	var F := Vector3(sin(float(P["yaw"])), 0, cos(float(P["yaw"])))
	var Rt := Vector3(-F.z, 0, F.x)
	var s := float(P["swS"])
	var sk := m.skel
	var ch := m.global_position + Vector3(0, 1.3, 0)
	var tg := ch + Rt * s * (0.45 + 0.15 * sin(u * PI)) + F * (-0.35 + u) + Vector3.UP * (0.35 - u * 0.55)
	var a := m._bone("RightArm")
	var b := m._bone("RightForeArm")
	var c := m._bone("RightHand")
	if a < 0 or b < 0 or c < 0:
		return
	var sh_w: Vector3 = (sk.global_transform * sk.get_bone_global_pose(a)).origin
	var to_sk := sk.global_basis.inverse()
	var d := to_sk * (tg - sh_w)
	Joust._aim(sk, a, b, d)
	Joust._aim(sk, b, c, d)


# ------------------------------------------------------------------
# Lluvia de flechas marcada (cavMark, cavRain, cavMateFire, cavMarksTick)
# ------------------------------------------------------------------

func _mark(x: float, z: float, r: float, T: float) -> void:
	var g := Node3D.new()
	var m1 := StandardMaterial3D.new()
	m1.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m1.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m1.albedo_color = Color(MARK_COL.r, MARK_COL.g, MARK_COL.b, 0.85)
	m1.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ring := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.92
	tm.outer_radius = 1.0
	tm.rings = 56
	tm.ring_segments = 3
	ring.mesh = tm
	ring.scale = Vector3(1, 0.02, 1)
	ring.material_override = m1
	g.add_child(ring)
	var m2 := StandardMaterial3D.new()
	m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m2.albedo_color = Color(MARK_COL.r, MARK_COL.g, MARK_COL.b, 0.18)
	m2.cull_mode = BaseMaterial3D.CULL_DISABLED
	var fill := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.0
	cm.bottom_radius = 1.0
	cm.height = 0.01
	cm.radial_segments = 40
	fill.mesh = cm
	fill.material_override = m2
	fill.scale = Vector3(0.05, 1, 0.05)
	g.add_child(fill)
	g.scale = Vector3(r, 1, r)
	g.position = Vector3(x, 0.08, z)
	add_child(g)
	var src := ac
	var fl := false
	var sd := -1 if x < 0.0 else 1
	var fc: Vector2 = fcs.get(sd, Vector2.INF)
	if fc != Vector2.INF and _flank_alive(sd) > 0 and Vector2(x - fc.x, z - fc.y).length() < Vector2(x - ac.x, z - ac.y).length():
		src = fc
		fl = true
	for i in 18:
		var ang := randf() * TAU
		var rr := sqrt(randf()) * r
		var x1 := x + cos(ang) * rr
		var zz1 := z + sin(ang) * rr
		var x0 := src.x + (randf_range(-14, 14) if fl else randf_range(-45, 45))
		var zz0 := src.y - (randf_range(4, 18) if fl else randf_range(25, 60))
		var d := randf_range(0, 0.35)
		sg.arrows.append({"x0": x0, "z0": zz0, "x1": x1, "z1": zz1, "t": -d, "T": T - d,
			"h": maxf(22.0, Vector2(x1 - x0, zz1 - zz0).length() * 0.28), "team": 1, "rock": false, "cav": true})
	mk.append({"g": g, "fill": fill, "m2": m2, "x": x, "z": z, "r": r, "t": 0.0, "T": T})


func _flank_alive(sd: int) -> int:
	var n := 0
	for a in sg.A:
		if a.cav_has and a.cav_fl == sd and a.alive:
			n += 1
	return n


func _near(x: float, z: float) -> Array:
	var bd := 1e9
	var b = null
	for a in _archers():
		var d := Vector2(a.x - x, a.z - z).length()
		if d < bd:
			bd = d
			b = a
	return [bd, b]


func _rain(dt: float) -> void:
	if ret:
		return
	var mo: bool = not P.is_empty() and not P["down"]
	var pp: Vector3 = game.player.global_position
	var px: float = float(P["x"]) if mo else pp.x
	var pz: float = float(P["z"]) if mo else pp.z
	var dd: float = _near(px, pz)[0]
	if ride_t < 6.0 or dd < 50.0 or dd > 300.0:
		return
	rain_t -= dt
	if rain_t > 0.0:
		return
	rain_t = randf_range(0.85, 1.15) if Vector2(px - ac.x, pz - ac.y).length() < 320.0 else randf_range(1.1, 1.45)
	var T := 1.5
	var yaw: float = float(P["yaw"]) if mo else game.player.yaw
	var F := Vector3(sin(yaw), 0, cos(yaw))
	var sp: float = float(P["spd"]) if mo else 3.0
	var cx := px + F.x * sp * T * 0.85 + randf_range(-1.5, 1.5)
	var cz := pz + F.z * sp * T * 0.85 + randf_range(-1.5, 1.5)
	_mark(cx, cz, randf_range(3.6, 4.4), T)
	var Rt := Vector3(-F.z, 0, F.x)
	var sgn := -1.0 if randf() < 0.5 else 1.0
	var n2 := 1 + (1 if randf() < 0.7 else 0)
	for q in n2:
		var lat := sgn * randf_range(8, 11)
		var fw := randf_range(6, 10) if q > 0 else randf_range(-4, 2)
		_mark(cx + Rt.x * lat + F.x * fw, cz + Rt.z * lat + F.z * fw, randf_range(3.4, 4.2), T + randf_range(0, 0.2))
	if randf() < 0.45:
		var L: Array = M.filter(func(m): return not m["dead"] and (m["fall"] as Dictionary).is_empty())
		if not L.is_empty():
			var m: Dictionary = L[randi() % L.size()]
			var G := Vector3(sin(float(m["yaw"])), 0, cos(float(m["yaw"])))
			_mark(float(m["x"]) + G.x * float(m["spd"]) * T * 0.8 + randf_range(-3, 3), float(m["z"]) + G.z * float(m["spd"]) * T * 0.8 + randf_range(-3, 3), randf_range(4, 5), T)


func _mate_fire(dt: float) -> void:
	if ret:
		return
	mr_t -= dt
	if mr_t > 0.0:
		return
	mr_t = randf_range(0.7, 1.1)
	var L: Array = M.filter(func(m): return not m["dead"] and (m["fall"] as Dictionary).is_empty() and Vector2(float(m["x"]) - ac.x, float(m["z"]) - ac.y).length() < 300.0)
	if L.is_empty():
		return
	var m: Dictionary = L[randi() % L.size()]
	var G := Vector3(sin(float(m["yaw"])), 0, cos(float(m["yaw"])))
	var T := 1.5
	_mark(float(m["x"]) + G.x * float(m["spd"]) * T * 0.8 + randf_range(-2, 2), float(m["z"]) + G.z * float(m["spd"]) * T * 0.8 + randf_range(-2, 2), randf_range(3.8, 4.6), T)
	for q in M:
		if q["dead"] or not (q["fall"] as Dictionary).is_empty():
			continue
		var nr: Array = _near(float(q["x"]), float(q["z"]))
		if float(nr[0]) >= 55.0 or randf() >= 0.25 or nr[1] == null:
			continue
		var a: Siege.Agent = nr[1]
		sg.arrows.append({"x0": a.x, "z0": a.z, "x1": float(q["x"]), "z1": float(q["z"]), "t": 0.0, "T": 0.6, "h": 1.4, "team": 1, "rock": false, "cav": true})
		var dmg := 30.0 if a.rock else 9.0
		get_tree().create_timer(0.6).timeout.connect(func():
			if on and not q["dead"] and (q["fall"] as Dictionary).is_empty():
				_horse_hit(q, dmg))


func _marks_tick(dt: float) -> void:
	var pl = game.player
	for i in range(mk.size() - 1, -1, -1):
		var k: Dictionary = mk[i]
		k["t"] = float(k["t"]) + dt
		var u := minf(1.0, float(k["t"]) / float(k["T"]))
		var s := 0.05 + 0.95 * u
		(k["fill"] as Node3D).scale = Vector3(s, 1, s)
		var m2: StandardMaterial3D = k["m2"]
		m2.albedo_color.a = 0.15 + 0.25 * u
		if float(k["t"]) >= float(k["T"]):
			var kx: float = k["x"]
			var kz: float = k["z"]
			var kr: float = float(k["r"]) + 0.4
			if not P.is_empty() and not P["down"]:
				if Vector2(float(P["x"]) - kx, float(P["z"]) - kz).length() < kr:
					_horse_hit(P, 34.0)
			elif not pl.dead and Vector2(pl.global_position.x - kx, pl.global_position.z - kz).length() < kr:
				sg.hurt_pl(22.0, Vector3(kx, 1, kz - 20), null, true)
			for m in M:
				if not m["dead"] and (m["fall"] as Dictionary).is_empty() and Vector2(float(m["x"]) - kx, float(m["z"]) - kz).length() < kr:
					_horse_hit(m, 34.0)
			(k["g"] as Node3D).queue_free()
			mk.remove_at(i)


# ------------------------------------------------------------------
# Arqueros cercanos disparan directo (cavClose, cavShotsTick)
# ------------------------------------------------------------------

func _close(dt: float) -> void:
	var pl = game.player
	if P.is_empty() or pl.dead:
		return
	var mo: bool = not P["down"]
	var pp: Vector3 = pl.global_position
	var px: float = float(P["x"]) if mo else pp.x
	var pz: float = float(P["z"]) if mo else pp.z
	var nr: Array = _near(px, pz)
	if float(nr[0]) > 60.0:
		return
	if not close_on and nr[1] != null and (nr[1] as Siege.Agent).cav_fl == 0:
		close_on = true
		sg.note("¡CHOCAN CONTRA SUS ARQUEROS!", "Los arqueros caen de un tajo; cuidado con las rocas de los ogros")
	sh_t -= dt
	if sh_t > 0.0:
		return
	sh_t = randf_range(0.45, 0.75) if mo else randf_range(0.9, 1.4)
	var L: Array = []
	for a in _archers():
		var dd := Vector2(a.x - px, a.z - pz).length()
		if dd < 60.0 and dd > 4.0:
			L.append(a)
		if L.size() > 60:
			break
	if L.is_empty():
		return
	var a: Siege.Agent = L[randi() % L.size()]
	var yaw: float = float(P["yaw"]) if mo else pl.yaw
	var F := Vector3(sin(yaw), 0, cos(yaw))
	var spd: float = float(P["spd"]) if mo else 0.0
	var lead: float = minf(1.2, Vector2(a.x - px, a.z - pz).length() / 40.0) if mo else 0.0
	var tx := px + F.x * spd * lead * randf_range(0.4, 1.3) + randf_range(-3.5, 3.5)
	var tz := pz + F.z * spd * lead * randf_range(0.4, 1.3) + randf_range(-3.5, 3.5)
	var dist := Vector2(tx - a.x, tz - a.z).length()
	a.yaw = atan2(tx - a.x, tz - a.z)
	a.sw = 1.0
	if a.rock:
		var T := clampf(dist / 26.0, 0.9, 2.2)
		sg.arrows.append({"x0": a.x, "z0": a.z, "x1": tx, "z1": tz, "t": 0.0, "T": T, "h": maxf(5.0, dist * 0.22), "team": 1, "rock": true, "cav": true})
		sh.append({"x": tx, "z": tz, "t": 0.0, "T": T, "r": 2.0, "dmg": 30.0})
	else:
		var T := clampf(dist / 48.0, 0.35, 1.3)
		sg.arrows.append({"x0": a.x, "z0": a.z, "x1": tx, "z1": tz, "t": 0.0, "T": T, "h": maxf(1.2, dist * 0.05), "team": 1, "rock": false, "cav": true})
		sh.append({"x": tx, "z": tz, "t": 0.0, "T": T, "r": 1.2, "dmg": 8.0})


func _shots_tick(dt: float) -> void:
	var pl = game.player
	for i in range(sh.size() - 1, -1, -1):
		var q: Dictionary = sh[i]
		q["t"] = float(q["t"]) + dt
		if float(q["t"]) < float(q["T"]):
			continue
		sh.remove_at(i)
		if not P.is_empty() and not P["down"]:
			if Vector2(float(P["x"]) - float(q["x"]), float(P["z"]) - float(q["z"])).length() < float(q["r"]):
				_horse_hit(P, float(q["dmg"]))
		elif not pl.dead and Vector2(pl.global_position.x - float(q["x"]), pl.global_position.z - float(q["z"])).length() < float(q["r"]):
			sg.hurt_pl(float(q["dmg"]) + 6.0, Vector3(float(q["x"]), 1, float(q["z"]) - 10), null, true)


# ------------------------------------------------------------------
# Golpes de caballo (cavHorseHit, cavDismount, cavFallTick, cavHit1, cavSwing)
# ------------------------------------------------------------------

func _horse_hit(m: Dictionary, d: float) -> void:
	if d <= 0.0 or not (m["fall"] as Dictionary).is_empty():
		return
	if m != P:
		Fx.burst(game, Vector3(float(m["x"]), 1.6, float(m["z"])), Color8(0xc8, 0xb8, 0xa0), 4, 2.0, 0.25, 0.2)
		var nd := 0
		for q in M:
			if q["dead"]:
				nd += 1
		if nd >= int(M.size() * 0.4):
			return
	m["hp"] = float(m["hp"]) - d
	Sfx.play("hurt", -6.0)
	if m == P:
		_bar.size.x = 240.0 * maxf(0.0, float(m["hp"]) / float(m["mhp"]))
		game.shake(0.25)
	if float(m["hp"]) <= 0.0:
		m["fall"] = {"t": 0.0}
		if m == P:
			_dismount()
		else:
			m["dead"] = true


func _dismount() -> void:
	var pl = game.player
	P["down"] = true
	var F := Vector3(sin(float(P["yaw"])), 0, cos(float(P["yaw"])))
	var Rt := Vector3(-F.z, 0, F.x)
	_unseat()
	pl.global_position = Vector3(float(P["x"]) + Rt.x * 1.4, 0.1, float(P["z"]) + Rt.z * 1.4)
	pl.velocity = Vector3.ZERO
	pl.inv = maxf(pl.inv, 1.2)
	pl.yaw = float(P["yaw"])
	_hud.visible = false
	sg.note("¡TU CABALLO CAYÓ!", "Sigue a pie contra los arqueros")


func _fall_tick(m: Dictionary, dt: float) -> void:
	var f: Dictionary = m["fall"]
	f["t"] = float(f["t"]) + dt
	var k := minf(1.0, float(f["t"]) / 0.9)
	var yaw := float(m["yaw"])
	var F := Vector3(sin(yaw), 0, cos(yaw))
	var H: Dictionary = m["H"]
	var ap: AnimationPlayer = H["ap"]
	if ap:
		ap.speed_scale = maxf(0.0, 1.0 - k * 2.0)
	var root: Node3D = H["root"]
	root.basis = Basis(F, k * k * PI * 0.5) * Basis(Vector3.UP, yaw)
	root.position = Vector3(float(m["x"]) + F.x * k * 1.5, -float(H["sy"]) * 0.35 * k, float(m["z"]) + F.z * k * 1.5)
	if m.has("R") and is_instance_valid(m["R"]):
		(m["R"] as Node3D).visible = k < 0.5
	if m.has("L") and is_instance_valid(m["L"]):
		(m["L"] as Node3D).visible = k < 0.5


func _hit1(x: float, z: float, reach: float, by_pl: bool, sd: int, yaw: float) -> int:
	var F := Vector3(sin(yaw), 0, cos(yaw))
	var Rt := Vector3(-F.z, 0, F.x)
	var b: Siege.Agent = null
	var bd := reach
	for o in sg.each(x, z, reach):
		if o.team != 1 or not o.alive:
			continue
		var dx: float = o.x - x
		var dz: float = o.z - z
		if sd != 0 and (dx * Rt.x + dz * Rt.z) * sd < -0.6:
			continue
		var d := sqrt(dx * dx + dz * dz)
		if d < bd:
			bd = d
			b = o
	if b == null:
		return 0
	if b.big:
		sg.damage(b, ceilf(b.mhp / 3.0) + 1.0, by_pl)
	else:
		sg.damage(b, b.hp + 999.0, by_pl)
	Fx.burst(game, Vector3(b.x, 1.2, b.z), Color8(0xff, 0x40, 0x40), 5, 2.5, 0.3)
	return 1


func _swing() -> void:
	if P.is_empty() or P["down"] or float(P["sw"]) > 0.0:
		return
	var s := 1
	var F := Vector3(sin(float(P["yaw"])), 0, cos(float(P["yaw"])))
	var Rt := Vector3(-F.z, 0, F.x)
	var bd := 9.0
	var best: Siege.Agent = null
	for o in sg.each(float(P["x"]), float(P["z"]), 5.0):
		if o.team != 1 or not o.alive:
			continue
		var d := Vector2(o.x - float(P["x"]), o.z - float(P["z"])).length()
		if d < bd:
			bd = d
			best = o
	if best:
		s = 1 if (best.x - float(P["x"])) * Rt.x + (best.z - float(P["z"])) * Rt.z >= 0.0 else -1
	P["sw"] = 0.42
	P["swS"] = s
	P["swHit"] = false
	Sfx.play("swing_espada", -4.0)


# ------------------------------------------------------------------
# Jinete del jugador y companeros (cavPlayer, cavMates)
# ------------------------------------------------------------------

func _player(dt: float) -> void:
	var cam = game.cam
	if Input.is_action_pressed("k_left"):
		cam.yaw += 1.6 * dt
	if Input.is_action_pressed("k_right"):
		cam.yaw -= 1.6 * dt
	if Input.is_action_just_pressed("m_atk") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_swing()
	var want := 10.0 if Input.is_action_pressed("k_up") else (1.5 if Input.is_action_pressed("k_down") else 6.0)
	var spd: float = P["spd"]
	spd += (want - spd) * (1.0 - exp(-dt * (1.2 if want > spd else 2.2)))
	P["spd"] = spd
	var yaw: float = P["yaw"]
	var dy := atan2(sin(cam.yaw - yaw), cos(cam.yaw - yaw))
	var mr := (2.6 - spd * 0.07) * dt
	yaw += clampf(dy, -mr, mr)
	P["yaw"] = yaw
	var F := Vector3(sin(yaw), 0, cos(yaw))
	P["x"] = clampf(float(P["x"]) + F.x * spd * dt, -sg.X - 20.0, sg.X + 20.0)
	P["z"] = clampf(float(P["z"]) + F.z * spd * dt, z0 - 15.0, z1 + 5.0)
	if float(P["sw"]) > 0.0:
		P["sw"] = float(P["sw"]) - dt
		if not P["swHit"] and float(P["sw"]) < 0.24:
			P["swHit"] = true
			if _hit1(float(P["x"]), float(P["z"]), 3.6, true, int(P["swS"]), yaw) > 0:
				Sfx.play("hit_lanza", -2.0)
				game.shake(0.15)
		if float(P["sw"]) <= 0.0 and game.player.model:
			Joust._sit(game.player.model)
	_horse_tick(P["H"], float(P["x"]), float(P["z"]), yaw, spd)
	P["jolt"] = sin(sg.t * spd * 1.3) * 0.02 * minf(1.0, spd / 8.0)
	_seat_pl(dt)


func _mates(dt: float) -> void:
	var pl = game.player
	var onH: bool = not P.is_empty() and not P["down"]
	var AL: Array = [] if onH else _archers()
	var pp: Vector3 = pl.global_position
	var lx: float = float(P["x"]) if onH else pp.x
	var lz: float = float(P["z"]) if onH else pp.z
	var ly: float = float(P["yaw"]) if onH else pl.yaw
	var ls: float = absf(float(P["spd"])) if onH else 3.0
	var LF := Vector3(sin(ly), 0, cos(ly))
	var LR := Vector3(-LF.z, 0, LF.x)
	for m in M:
		if not (m["fall"] as Dictionary).is_empty():
			_fall_tick(m, dt)
			continue
		var slot: int = m["slot"]
		var row := floorf(slot / 6.0) + 1.0
		var col := slot % 6 - 2.5
		var back := row * 5.0 + absf(col) * 1.2
		var sx := lx + LR.x * col * 4.2 - LF.x * back
		var sz := lz + LR.z * col * 4.2 - LF.z * back
		var tg = m["tgt"]
		if tg != null and (not (tg as Siege.Agent).alive or (onH and Vector2(tg.x - lx, tg.z - lz).length() > 38.0)):
			tg = null
		m["sT"] = float(m["sT"]) - dt
		if tg == null and float(m["sT"]) <= 0.0:
			m["sT"] = 0.4
			var bd := 16.0
			for o in sg.each(float(m["x"]), float(m["z"]), 16.0):
				if o.team != 1 or not o.alive:
					continue
				var d := Vector2(o.x - float(m["x"]), o.z - float(m["z"])).length()
				if d < bd and Vector2(o.x - lx, o.z - lz).length() < 38.0:
					bd = d
					tg = o
		if not onH and (tg == null or (tg as Siege.Agent).role != "arch"):
			var bd2 := 1e18
			tg = null
			for a in AL:
				var d2: float = (a.x - float(m["x"])) * (a.x - float(m["x"])) + (a.z - float(m["z"])) * (a.z - float(m["z"]))
				if d2 < bd2:
					bd2 = d2
					tg = a
		m["tgt"] = tg
		var tx: float
		var tz: float
		var want: float
		if tg != null:
			tx = tg.x
			tz = tg.z
			want = 9.0 if onH else 11.0
		else:
			tx = sx
			tz = sz
			var d := Vector2(sx - float(m["x"]), sz - float(m["z"])).length()
			want = ls if d < 2.0 else minf(15.0, ls + d * 0.9)
		var dd := Vector2(tx - float(m["x"]), tz - float(m["z"])).length()
		var ty := ly if (dd < 1.5 and tg == null) else atan2(tx - float(m["x"]), tz - float(m["z"]))
		var dy := atan2(sin(ty - float(m["yaw"])), cos(ty - float(m["yaw"])))
		m["yaw"] = float(m["yaw"]) + clampf(dy, -2.2 * dt, 2.2 * dt)
		if absf(dy) > 1.3:
			want = minf(want, 4.0)
		m["spd"] = float(m["spd"]) + (want - float(m["spd"])) * (1.0 - exp(-dt * 1.6))
		var F := Vector3(sin(float(m["yaw"])), 0, cos(float(m["yaw"])))
		m["x"] = clampf(float(m["x"]) + F.x * float(m["spd"]) * dt, -sg.X - 20.0, sg.X + 20.0)
		m["z"] = clampf(float(m["z"]) + F.z * float(m["spd"]) * dt, z0 - 15.0, z1 + 5.0)
		m["cd"] = float(m["cd"]) - dt
		if float(m["cd"]) <= 0.0:
			var n := _hit1(float(m["x"]), float(m["z"]), 2.8, false, 0, float(m["yaw"]))
			m["cd"] = randf_range(1.1, 1.8) if n > 0 else 0.3
		_place_mate(m, 0.06)


func _place_mate(m: Dictionary, tilt: float) -> void:
	_horse_tick(m["H"], float(m["x"]), float(m["z"]), float(m["yaw"]), float(m["spd"]))
	var H: Dictionary = m["H"]
	var yaw: float = m["yaw"]
	var Fm := Vector3(sin(yaw), 0, cos(yaw))
	var Rt := Vector3(-Fm.z, 0, Fm.x)
	var S := Vector3(float(m["x"]), float(H["sy"]), float(m["z"]))
	var ln: Node3D = m["L"]
	ln.global_position = S + Rt * 0.4 - Fm * 0.2 + Vector3(0, 0.55, 0)
	ln.global_basis = Basis.from_euler(Vector3(tilt, yaw, 0), EULER_ORDER_YXZ)


func _retreat() -> void:
	ret = true
	var c := sg._arch_c()
	var H: Array = []
	for a in sg.A:
		if a.team == 1 and a.role != "arch" and a.alive:
			H.append(a)
	H.sort_custom(func(p, q): return Vector2(p.x - c.x, p.z - c.y).length() < Vector2(q.x - c.x, q.z - c.y).length())
	var k := int(round(H.size() * 0.3))
	for i in k:
		var a: Siege.Agent = H[i]
		a.wp = [Vector2(c.x + randf_range(-40, 40), c.y + randf_range(10, 26))]
		a.role = "flank"
		a.spk = 1.3
	if game.hud:
		game.hud.banner("¡EL ENEMIGO RETROCEDE PARA ENFRENTARTE!", "")
	ph = "ret"
	sky_t = 2.5


# ------------------------------------------------------------------
# Cinematica de la carga (cavCine)
# ------------------------------------------------------------------

func _cine(dt: float) -> void:
	var pl = game.player
	if P.is_empty():
		_setup()
		pl.dead = false
		pl.hp = pl.max_hp
		pl.inv = 2.0
		pl.input_enabled = false
		_fade_to(0.0)
		sg.box_hold = true
		sg._cap.text = "SUS ARQUEROS NO DEJAN DE DISPARAR"
		for m in [P] + M:
			m["z1"] = m["z"]
			m["z"] = float(m["z"]) + 48.0
		v_t = 0.0
		Sfx.play("wave")
		game.cam.active = false
	var u := t
	var run := u > 3.0 and u < 6.6
	var mv := func(m: Dictionary) -> float:
		if run:
			m["z"] = maxf(float(m["z1"]), float(m["z"]) - 13.0 * dt)
		return 12.0 if run and float(m["z"]) > float(m["z1"]) + 0.5 else 0.0
	var sp: float = mv.call(P)
	_horse_tick(P["H"], float(P["x"]), float(P["z"]), float(P["yaw"]), sp)
	_seat_pl(dt)
	for m in M:
		m["spd"] = mv.call(m)
		_place_mate(m, 0.06 if float(m["spd"]) > 0.0 else -0.5)
	if u < 3.0:
		v_t -= dt
		if v_t <= 0.0:
			v_t = 0.55
			sg.cav_volley(ac)
	var yaw: float = P["yaw"]
	var F := Vector3(sin(yaw), 0, cos(yaw))
	var px: float = P["x"]
	var pz: float = P["z"]
	var eye := Vector3(px - F.x * 6.5, 3.4, pz - F.z * 6.5)
	var look := Vector3(px + F.x * 20, 1.6, pz + F.z * 20)
	var p: Vector3
	var l: Vector3
	var pz1: float = P["z1"]
	if u < 3.0:
		var k := sg._ease(u / 3.0)
		p = Vector3(ac.x + side * (18 - 6 * k), 4.5 + k * 2, ac.y + 26 - 6 * k)
		l = Vector3(ac.x, 2.5 + k * 6, ac.y - 4 + k * 20)
	elif u < 6.6:
		var k := sg._ease((u - 3.0) / 3.6)
		var cx := px - side * 16.0
		var cz := pz1 - 22.0
		p = Vector3(cx, 3 + k * 1.5, cz + k * 6)
		l = Vector3(px, 1.8, pz1 + 30 - k * 24)
		if u > 3.2:
			sg._cap.text = "¡LA CABALLERÍA DE LA LUZ!"
	else:
		var k := sg._ease((u - 6.6) / 1.4)
		var cx := px - side * 16.0
		var cz := pz1 - 16.0
		p = Vector3(cx, 4.5, cz).lerp(eye, k)
		l = Vector3(px, 1.8, pz1 + 6).lerp(look, k)
		sg._cap.text = ""
	var cam: Camera3D = game.cam
	cam.fov = 62.0
	cam.global_position = p
	cam.look_at(l, Vector3.UP)
	if u >= 8.0:
		sg.box_hold = false
		ph = "ride"
		game.cam.active = true
		game.cam.yaw = yaw
		_hud.visible = true
		_bar.size.x = 240.0
		sg.note("¡A LOS ARQUEROS DEL FLANCO!", "W galopa, S frena, el mouse dirige, clic ataca")


func tick(dt: float) -> void:
	if not on:
		return
	t += dt
	for a in sg.A:
		if a.cav_has and a.alive:
			a.x = a.cav_fix.x
			a.z = a.cav_fix.y
			a.mv = 0.0
	if ph == "death":
		_death(dt)
		return
	if ph == "cine":
		_cine(dt)
		return
	if ph == "ride":
		ride_t += dt
	if not P.is_empty():
		if not (P["fall"] as Dictionary).is_empty():
			_fall_tick(P, dt)
		elif not P["down"]:
			_player(dt)
	if not fl_done and ph == "ride" and _flank_alive(side) == 0:
		fl_done = true
		sg.note("¡FLANCO LIMPIO!", "Sigue hacia su línea principal de arqueros")
	if sky_t > 0.0:
		sky_t -= dt
		if sky_t <= 0.0 and not game.coop_guest:
			if not sg.sky_start():
				sky_t = 1.0
			return
	_mates(dt)
	_rain(dt)
	_mate_fire(dt)
	_marks_tick(dt)
	_close(dt)
	_shots_tick(dt)
	if not ret and not game.coop_guest:
		if _archers().size() <= a0 * 0.3:
			_retreat()
