class_name SiegeSky
extends Node3D
## Batalla en el cielo del asedio (skyStart, skyTick, skyAI de la web).
## Vuelas como un angel de la Luz contra los angeles corruptos, derribas a
## El Caido y caes en picada sobre el ejercito de Lucifer que huye.

const C_L := Color8(0xff, 0xf0, 0xb0)
const C_D := Color8(0xc0, 0x10, 0x40)
const C_Q := Color8(0xff, 0xe6, 0x80)
const C_A := Color8(0xd8, 0xed, 0xff)

var sg: Siege
var game
var on := false
var ph := ""
var t := 0.0
var A := {}
var E: Array = []
var AL: Array = []
var boss := {}
var pj: Array = []
var fxs: Array = []
var amb: Array = []
var swarm: Array = []
var kills := 0
var need := 14
var dives := 0
var en := 100.0
var ult := 0.0
var shield := 0.0
var fire_t := 0.0
var q_t := 0.0
var e_t := 0.0
var c_t := 0.0
var dg_t := 0.0
var dead := 0.0
var b_t := 0.0
var b_cd := 0.0
var b_tgt = null
var b_acc := 0.0
var beam := false
var win_on := false
var side := 1
var cam_yaw := PI
var cam_pitch := 0.0
var _cam := {}
var _hud: Control
var _hp: ColorRect
var _bhp: ColorRect
var _brow: Control
var _beam_m: Node3D
var _sh_m: MeshInstance3D
var _ring: MeshInstance3D
var _sph: SphereMesh
var _spear: CylinderMesh
var _mats := {}


func setup(s: Siege) -> void:
	sg = s
	game = s.game
	_sph = SphereMesh.new()
	_sph.radius = 0.35
	_sph.height = 0.7
	_sph.radial_segments = 10
	_sph.rings = 8
	_spear = CylinderMesh.new()
	_spear.top_radius = 0.12
	_spear.bottom_radius = 0.12
	_spear.height = 4.2
	_spear.radial_segments = 6
	_hud = VBoxContainer.new()
	_hud.alignment = BoxContainer.ALIGNMENT_CENTER
	_hud.add_theme_constant_override("separation", 10)
	_hud.anchor_left = 0.5
	_hud.anchor_right = 0.5
	_hud.offset_left = -240
	_hud.offset_right = 240
	_hud.offset_top = 84
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var r1 := _bar_row("TU ÁNGEL", 280, Color("c9a24a"), Color("fff0b8"))
	_hp = r1[1]
	_hud.add_child(r1[0])
	var r2 := _bar_row("EL CAÍDO", 420, Color("5a0a1a"), Color("c01040"))
	_bhp = r2[1]
	_brow = r2[0]
	_brow.visible = false
	_hud.add_child(_brow)
	_hud.visible = false
	sg.hud.add_child(_hud)


func _bar_row(txt: String, w: int, c0: Color, c1: Color) -> Array:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var l := WUI.lbl(txt, 11, Color("f3e8cc"), WUI.cinzel(true), 3)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	l.add_theme_constant_override("shadow_outline_size", 6)
	v.add_child(l)
	var bg := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.border_color = Color(0.953, 0.91, 0.8, 0.35)
	sb.set_border_width_all(1)
	bg.add_theme_stylebox_override("panel", sb)
	bg.custom_minimum_size = Vector2(w, 7)
	bg.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var f := ColorRect.new()
	f.color = c0.lerp(c1, 0.55)
	f.size = Vector2(w, 7)
	f.set_meta("w", w)
	bg.add_child(f)
	v.add_child(bg)
	return [v, f]


func _mat(c: Color, a := -1.0) -> StandardMaterial3D:
	var key := "%s_%s" % [c.to_html(), a]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = c
	if a >= 0.0:
		m.albedo_color.a = a
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[key] = m
	return m


static func fwd(y: float, p: float) -> Vector3:
	return Vector3(sin(y) * cos(p), sin(p), cos(y) * cos(p))


# ------------------------------------------------------------------
# Angeles (skyAngel, makeWings, skyPose)
# ------------------------------------------------------------------

func _wings(sc: float, dark: bool) -> Node3D:
	var g := Node3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = Color8(0x14, 0x06, 0x0a) if dark else Color8(0xef, 0xe6, 0xd2)
	m.roughness = 0.9
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	if dark:
		m.emission_enabled = true
		m.emission = Color8(0x1a, 0x00, 0x03)
	for sd in [-1.0, 1.0]:
		var w := Node3D.new()
		for i in 4:
			var f := MeshInstance3D.new()
			var pm := PlaneMesh.new()
			pm.size = Vector2(0.34, 1.1 - i * 0.18)
			pm.orientation = PlaneMesh.FACE_Z
			f.mesh = pm
			f.material_override = m
			f.position = Vector3(sd * (0.2 + i * 0.16), 0.25 - i * 0.12, 0)
			f.rotation.z = sd * (0.35 + i * 0.12)
			w.add_child(f)
		w.rotation.y = sd * 0.5
		w.set_meta("sd", sd)
		g.add_child(w)
	g.scale = Vector3.ONE * sc
	return g


func _angel(kind: String, dark: bool, sc: float) -> Dictionary:
	var root := Node3D.new()
	add_child(root)
	var body := Node3D.new()
	root.add_child(body)
	var m := CharacterModel.new()
	body.add_child(m)
	m.setup(kind)
	FlyClip.apply(m)
	if m.player and m.player.has_animation("fly"):
		m.play("fly", 0.0)
		m.player.seek(randf() * FlyClip.DUR, true)
		m.player.speed_scale = 0.6
	m.set_weapon("espada", "oscuridad" if dark else "luz")
	var w := _wings(1.3, dark)
	w.position = Vector3(0, 1.45, -0.18)
	body.add_child(w)
	root.scale = Vector3.ONE * sc
	return {"root": root, "body": body, "m": m, "w": w, "ph": randf_range(0, 6), "pos": Vector3.ZERO, "yaw": 0.0,
		"pitch": 0.0, "spd": 16.0, "hp": 100.0, "mhp": 100.0, "roll": 0.0, "sw": 0.0, "swS": 1, "fall": -1.0,
		"tgt": null, "mode": "chase", "mT": 0.0, "shT": 1.0, "mlT": 0.0, "novaT": 0.0, "nova": 0.0, "stun": 0.0,
		"lost": 0.0, "lostP": Vector3.ZERO, "rush": 0.0, "kb": Vector3.ZERO, "dodge": {}, "dg": {}, "inv": 0.0,
		"boss": false, "ally": false, "gone": false, "jk": Vector3.RIGHT}


func _free(o: Dictionary) -> void:
	if not o.is_empty() and is_instance_valid(o["root"]):
		(o["root"] as Node3D).queue_free()


func _pose(o: Dictionary, dt: float, lean: float, roll: float) -> void:
	(o["body"] as Node3D).rotation = Vector3(lean, 0, roll)
	var f := sin(sg.t * 10.0 + float(o["ph"])) * 0.5
	for c in (o["w"] as Node3D).get_children():
		c.rotation.y = float(c.get_meta("sd")) * (0.45 + f)
	var m: CharacterModel = o["m"]
	if m.weapon_r and is_instance_valid(m.weapon_r):
		var hold: Node3D = m.weapon_r.get_parent()
		if float(o["sw"]) > 0.0:
			o["sw"] = float(o["sw"]) - dt
			hold.rotation.z = float(o["swS"]) * (1.0 - float(o["sw"]) / 0.35) * 2.4
		else:
			hold.rotation.z *= 0.8


func _place(o: Dictionary) -> void:
	var r: Node3D = o["root"]
	r.position = o["pos"]
	r.rotation = Vector3(0, float(o["yaw"]), 0)


# ------------------------------------------------------------------
# Inicio y fin (skyStart, skyAlly, skyEnd)
# ------------------------------------------------------------------

func start() -> bool:
	if on:
		return false
	on = true
	ph = "cine"
	t = 0.0
	kills = 0
	dives = 0
	boss = {}
	E.clear()
	AL.clear()
	pj.clear()
	fxs.clear()
	swarm.clear()
	en = 100.0
	ult = 0.0
	shield = 0.0
	q_t = 0.0
	e_t = 0.0
	c_t = 0.0
	dg_t = 0.0
	dead = 0.0
	win_on = false
	if sg.cav and sg.cav.on:
		sg.cav.end()
	if sg.ring_m:
		sg.ring_m.visible = false
	sg.duel_e = null
	var pl = game.player
	var x: float = pl.global_position.x * 0.5
	var z: float = sg.FRONT + 40.0
	A = _angel("luz", false, 1.5)
	A["pos"] = Vector3(x, 34, z)
	A["yaw"] = PI
	A["spd"] = 16.0
	A["hp"] = 400.0
	A["mhp"] = 400.0
	cam_yaw = PI
	cam_pitch = 0.0
	for i in 8:
		_ally(true)
	for i in 12:
		var a := _angel("luz", false, 1.5)
		var b := _angel("oscuridad", true, 1.5)
		amb.append({"a": a, "b": b, "cx": x + randf_range(-170, 170), "cz": sg.FRONT - 40.0 + randf_range(-170, 140),
			"r": randf_range(9, 18), "y": randf_range(30, 80), "ph": randf_range(0, 6), "sp": randf_range(0.4, 0.6), "dv": randf_range(1, 5)})
	pl.set_physics_process(false)
	pl.input_enabled = false
	if pl.model:
		pl.model.visible = false
	game.cam.active = false
	game.cam.fp_body = false
	if game.hud:
		game.hud.set_sky(self)
	sg.box_hold = true
	sg._cap.text = "LA BATALLA EN EL CIELO"
	_hud.visible = true
	Sfx.play("magic")
	if game.coop_on and not game.coop_guest:
		game.net.ev({"k": "sky"})
	return true


func _ally(init: bool) -> Dictionary:
	var a := _angel("luz", false, 1.5)
	var ang := randf_range(0, TAU)
	var d := randf_range(15, 40) if init else randf_range(80, 120)
	var ap: Vector3 = A["pos"]
	a["pos"] = Vector3(ap.x + sin(ang) * d, ap.y + randf_range(-8, 12), ap.z + cos(ang) * d)
	a["yaw"] = A["yaw"]
	a["spd"] = 18.0
	a["hp"] = 220.0
	a["mhp"] = 220.0
	a["shT"] = randf_range(0.5, 1.5)
	a["ally"] = true
	AL.append(a)
	return a


func end() -> void:
	for e in E + AL + swarm:
		_free(e)
	for p in amb:
		_free(p["a"])
		_free(p["b"])
	amb.clear()
	E.clear()
	AL.clear()
	swarm.clear()
	_free(A)
	A = {}
	_free(boss)
	boss = {}
	for p in pj:
		(p["m"] as Node3D).queue_free()
	pj.clear()
	for f in fxs:
		(f["m"] as Node3D).queue_free()
	fxs.clear()
	for n in [_beam_m, _sh_m, _ring]:
		if n and is_instance_valid(n):
			n.queue_free()
	_beam_m = null
	_sh_m = null
	_ring = null
	on = false
	_hud.visible = false
	if game.hud:
		game.hud.set_sky(null)
	var pl = game.player
	if pl.model:
		pl.model.visible = true
	game.cam.active = true
	sg.box_hold = false


# ------------------------------------------------------------------
# Enemigos y disparos (skySpawn, skySteer, skyShoot, skyAim)
# ------------------------------------------------------------------

func _spawn(is_boss: bool) -> Dictionary:
	var F := fwd(float(A["yaw"]), 0.0)
	var a := randf_range(-1, 1)
	var d := 140.0 if is_boss else randf_range(90, 150)
	var ap: Vector3 = A["pos"]
	var x := ap.x + (F.x * cos(a) - F.z * sin(a)) * d
	var z := ap.z + (F.z * cos(a) + F.x * sin(a)) * d
	var e := _angel("oscuridad", true, 2.6 if is_boss else 1.5)
	e["pos"] = Vector3(clampf(x, -sg.X, sg.X), ap.y + randf_range(-6, 12), clampf(z, sg.FRONT - 500.0, sg.FRONT + 160.0))
	var ep: Vector3 = e["pos"]
	e["yaw"] = atan2(ap.x - ep.x, ap.z - ep.z)
	e["spd"] = 16.0 if is_boss else 18.0
	e["hp"] = 1400.0 if is_boss else 130.0
	e["mhp"] = e["hp"]
	e["boss"] = is_boss
	e["shT"] = randf_range(1, 2)
	e["novaT"] = 6.0 if is_boss else 0.0
	e["tgt"] = A if randf() < 0.55 else null
	if is_boss:
		boss = e
		_brow.visible = true
	else:
		E.append(e)
	return e


func _steer(o: Dictionary, tgt: Vector3, rate: float, dt: float) -> float:
	var d: Vector3 = tgt - (o["pos"] as Vector3)
	var ty := atan2(d.x, d.z)
	var tp := atan2(d.y, Vector2(d.x, d.z).length())
	var dy := atan2(sin(ty - float(o["yaw"])), cos(ty - float(o["yaw"])))
	o["yaw"] = float(o["yaw"]) + clampf(dy, -rate * dt, rate * dt)
	o["pitch"] = float(o["pitch"]) + clampf(clampf(tp, -0.8, 0.8) - float(o["pitch"]), -rate * dt, rate * dt)
	return dy


func _shoot(from: Vector3, dir: Vector3, o: Dictionary) -> Dictionary:
	var m := MeshInstance3D.new()
	m.mesh = _spear if o.get("spear", false) else _sph
	m.material_override = _mat(o["col"])
	m.scale = Vector3.ONE * float(o.get("sc", 1.0))
	add_child(m)
	m.global_position = from
	var p := {"m": m, "p": from, "v": dir.normalized() * float(o["spd"]), "life": float(o.get("life", 1.8)), "dg": false,
		"dmg": float(o["dmg"]), "home": float(o.get("home", 0.0)), "tgt": o.get("tgt"), "mine": o.get("mine", false),
		"ally": o.get("ally", false), "big": o.get("big", false), "spear": o.get("spear", false)}
	pj.append(p)
	return p


func _foes() -> Array:
	var L: Array = []
	for e in E:
		if float(e["hp"]) > 0.0:
			L.append(e)
	if not boss.is_empty() and float(boss["hp"]) > 0.0:
		L.append(boss)
	return L


func _aim(o: Dictionary, cone: float, ex := []):
	var F := fwd(float(o["yaw"]), float(o["pitch"]))
	var b = null
	var bs := -1.0
	for e in _foes():
		if ex.has(e):
			continue
		var d: Vector3 = (e["pos"] as Vector3) - (o["pos"] as Vector3)
		var L := d.length()
		if L > 150.0:
			continue
		var c := d.normalized().dot(F)
		if c < cos(cone):
			continue
		var sc := c - L / 400.0
		if sc > bs:
			bs = sc
			b = e
	return b


func _hurt_a(d: float) -> void:
	if A.is_empty() or float(A["inv"]) > 0.0 or dead > 0.0:
		return
	if shield > 0.0:
		Fx.burst(game, (A["pos"] as Vector3) + Vector3(0, 2, 0), C_L, 6, 4.0, 0.3, 0.3)
		return
	A["hp"] = float(A["hp"]) - d
	game.shake(0.22)
	Sfx.play("hurt", -4.0)
	if float(A["hp"]) <= 0.0:
		A["hp"] = 0.0
		dead = 2.5
		sg.note("¡TU ÁNGEL CAE!", "Otro ángel de la Luz toma su lugar")


func _hurt_e(e: Dictionary, d: float, mine: bool) -> void:
	if float(e["hp"]) <= 0.0:
		return
	e["hp"] = float(e["hp"]) - d
	if mine:
		Fx.number(game, (e["pos"] as Vector3) + Vector3(0, 3, 0), str(int(round(d))), Color("fff0b8"))
		ult = minf(100.0, ult + d * 0.12)
	if float(e["hp"]) <= 0.0:
		e["hp"] = 0.0
		e["fall"] = 0.0
		Fx.burst(game, (e["pos"] as Vector3) + Vector3(0, 2, 0), Color8(0xa0, 0x10, 0x30), 40, 8.0, 0.8, 0.5)
		if e["boss"]:
			_boss_down()
		else:
			kills += 1
			if mine and kills % 3 == 0:
				sg.note("ÁNGELES CORRUPTOS DERRIBADOS", "%d de %d" % [kills, need])


func _fx(m: Node3D, life: float, up: int) -> void:
	add_child(m)
	var mat: StandardMaterial3D = (m as MeshInstance3D).material_override
	fxs.append({"m": m, "life": life, "t": 0.0, "up": up, "a0": mat.albedo_color.a if mat else 1.0, "s0": m.scale})


# ------------------------------------------------------------------
# Habilidades (skyLances, skyPillar, skyShield, skyUlt, skyDodge, skyClick, skyBeam)
# ------------------------------------------------------------------

func _lances() -> void:
	if q_t > 0.0 or A.is_empty():
		return
	q_t = 5.0
	var used: Array = []
	var F := fwd(float(A["yaw"]), float(A["pitch"]))
	var R := Vector3(-F.z, 0, F.x)
	for i in 6:
		var T = _aim(A, 1.2, used)
		if T == null:
			T = _aim(A, 1.2)
		if T != null:
			used.append(T)
		var off := (i - 2.5) * 1.1
		var p := _shoot((A["pos"] as Vector3) + Vector3(0, 2.6 + absf(off) * 0.3, 0) + R * off, F + Vector3(0, 0.25, 0),
			{"col": C_Q, "spear": true, "spd": 58.0, "dmg": 45.0, "home": 4.2, "tgt": T, "mine": true, "life": 2.6, "big": true})
		(p["m"] as Node3D).basis = Basis(Quaternion(Vector3.UP, F.normalized()))
	Fx.burst(game, (A["pos"] as Vector3) + Vector3(0, 3, 0), C_L, 12, 4.0, 0.3, 0.3)
	Sfx.play("magic", -4.0)


func _pillar() -> void:
	if e_t > 0.0 or A.is_empty():
		return
	e_t = 9.0
	var T = _aim(A, 0.5)
	var F := fwd(float(A["yaw"]), float(A["pitch"]))
	var c: Vector3 = (T["pos"] as Vector3) if T != null else (A["pos"] as Vector3) + F * 32.0
	var mk := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.8
	tm.outer_radius = 1.0
	tm.rings = 48
	tm.ring_segments = 3
	mk.mesh = tm
	mk.material_override = _mat(C_Q, 0.8).duplicate()
	mk.scale = Vector3(10, 0.2, 10)
	mk.position = c
	_fx(mk, 0.7, 0)
	get_tree().create_timer(0.6).timeout.connect(func():
		if not on:
			return
		for s in [[10.0, Color8(0xff, 0xf4, 0xc8), 0.55, 0.9], [4.0, Color.WHITE, 0.8, 0.6]]:
			var col := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = 1.0
			cm.bottom_radius = 1.0
			cm.height = 1.0
			cm.radial_segments = 14
			cm.cap_top = false
			cm.cap_bottom = false
			col.mesh = cm
			col.material_override = _mat(s[1], s[2]).duplicate()
			col.scale = Vector3(s[0], 240, s[0])
			col.position = c + Vector3(0, 60, 0)
			_fx(col, s[3], 1)
		Fx.burst(game, c, C_L, 90, 16.0, 0.8, 0.6)
		game.shake(0.4)
		Sfx.play("magic")
		for e in _foes():
			var ep: Vector3 = e["pos"]
			if Vector2(ep.x - c.x, ep.z - c.z).length() < 12.0 and absf(ep.y - c.y) < 40.0:
				_hurt_e(e, 120.0 if e["boss"] else 150.0, true))


func _shield() -> void:
	if c_t > 0.0 or A.is_empty():
		return
	c_t = 12.0
	shield = 3.0
	if _sh_m == null:
		_sh_m = MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		_sh_m.mesh = sm
		_sh_m.material_override = _mat(Color8(0xff, 0xea, 0xa8), 0.28)
		add_child(_sh_m)
	_sh_m.visible = true
	Sfx.play("magic", -4.0)


func _ult() -> void:
	if ult < 100.0 or A.is_empty():
		return
	ult = 0.0
	var c: Vector3 = (A["pos"] as Vector3) + Vector3(0, 2, 0)
	for i in 3:
		var r := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 1.0
		sm.height = 2.0
		r.mesh = sm
		r.material_override = _mat(Color.WHITE if i == 0 else Color8(0xff, 0xf4, 0xc8), 0.45 - i * 0.1).duplicate()
		r.position = c
		_fx(r, 1.1 + i * 0.2, 2 + i)
	Fx.burst(game, c, C_L, 200, 30.0, 1.2, 0.8)
	game.shake(0.9)
	Sfx.play("magic")
	if game.hud:
		game.hud.banner("¡IRA DEL CIELO!", "")
	for e in _foes():
		if (e["pos"] as Vector3).distance_to(A["pos"]) < 48.0:
			_hurt_e(e, 260.0 if e["boss"] else 999.0, true)
	for p in pj:
		if not p["mine"]:
			p["life"] = 0.0


func _dodge() -> void:
	if dg_t > 0.0 or A.is_empty():
		return
	dg_t = 0.75
	var F := fwd(float(A["yaw"]), float(A["pitch"]))
	var R := Vector3(-F.z, 0, F.x).normalized()
	var s := 1 if Input.is_action_pressed("k_left") else (-1 if Input.is_action_pressed("k_right") else 0)
	var v: Vector3 = F * 48.0 if s == 0 else R * (-s * 42.0) + F * 14.0
	A["dg"] = {"v": v, "t": 0.5, "s": s}
	A["inv"] = 0.6
	A["spd"] = maxf(float(A["spd"]), 26.0)
	for p in pj:
		if not p["mine"] and not p["ally"] and p["tgt"] == A:
			p["tgt"] = null
			p["home"] = 0.0
	var old: Vector3 = A["pos"]
	for e in _foes():
		if e["tgt"] == A and (e["pos"] as Vector3).distance_to(old) < 60.0:
			e["lost"] = 1.4
			e["lostP"] = old
			e["rush"] = 0.0
	Fx.burst(game, old + Vector3(0, 2, 0), C_L, 24, 6.0, 0.4, 0.35)
	Sfx.play("dash", -4.0)


func _click() -> void:
	if A.is_empty() or dead > 0.0:
		return
	var F := fwd(float(A["yaw"]), float(A["pitch"]))
	var near = null
	var nd := 9.0
	for e in _foes():
		var d: Vector3 = (e["pos"] as Vector3) - (A["pos"] as Vector3)
		var L := d.length()
		if L < nd and d.normalized().dot(F) > 0.2:
			nd = L
			near = e
	if near != null:
		if fire_t > 0.0:
			return
		fire_t = 0.42
		A["sw"] = 0.35
		A["swS"] = -int(A["swS"])
		Sfx.play("swing_espada", -4.0)
		var e: Dictionary = near
		get_tree().create_timer(0.12).timeout.connect(func():
			if not on or float(e["hp"]) <= 0.0 or A.is_empty():
				return
			if (e["pos"] as Vector3).distance_to(A["pos"]) < 10.0:
				_hurt_e(e, 38.0 if e["boss"] else 55.0, true)
				Fx.burst(game, (e["pos"] as Vector3) + Vector3(0, 2.2, 0), C_L, 16, 7.0, 0.35, 0.35)
				Sfx.play("block", -4.0)
				e["kb"] = ((e["pos"] as Vector3) - (A["pos"] as Vector3)).normalized() * 14.0)
		return
	if fire_t > 0.0:
		return
	fire_t = 0.38
	var T = _aim(A, 0.45)
	var R := Vector3(-F.z, 0, F.x).normalized()
	side = -side
	_shoot((A["pos"] as Vector3) + F * 2.0 + R * side * 0.7 + Vector3(0, 1.6, 0), F,
		{"col": C_L, "spd": 85.0, "dmg": 34.0, "home": 3.0, "tgt": T, "mine": true, "life": 1.8, "sc": 1.25})
	Sfx.play("zap", -6.0)


func _beam(dt: float) -> void:
	b_cd = maxf(0.0, b_cd - dt)
	if Input.is_action_just_pressed("m_blk") and b_cd <= 0.0 and dead <= 0.0 and ph != "cine" and b_t <= 0.0:
		b_t = 1.1
		b_cd = 5.0
		b_tgt = _aim(A, 0.35)
		Sfx.play("magic", -4.0)
	var bon := b_t > 0.0 and dead <= 0.0
	if not bon:
		beam = false
		b_t = 0.0
		en = 100.0 - b_cd * 20.0
		if _beam_m:
			_beam_m.visible = false
		return
	b_t -= dt
	beam = true
	en = b_t / 1.1 * 100.0
	var F := fwd(float(A["yaw"]), float(A["pitch"]))
	var o: Vector3 = (A["pos"] as Vector3) + Vector3(0, 2, 0) + F * 1.5
	if b_tgt != null and float(b_tgt["hp"]) > 0.0:
		var d: Vector3 = ((b_tgt["pos"] as Vector3) + Vector3(0, 1.8, 0) - o).normalized()
		if d.dot(F) > cos(0.5):
			F = d
	var L := 140.0
	var hit = null
	for e in _foes():
		var c: Vector3 = (e["pos"] as Vector3) + Vector3(0, 1.8, 0) - o
		var tt := c.dot(F)
		if tt < 0.0 or tt > L:
			continue
		if (c - F * tt).length() < (4.2 if e["boss"] else 3.2):
			L = tt
			hit = e
	if _beam_m == null:
		_beam_m = Node3D.new()
		for s in [[0.9, C_L, 0.5], [0.32, Color.WHITE, 0.9]]:
			var mi := MeshInstance3D.new()
			var cm := CylinderMesh.new()
			cm.top_radius = s[0]
			cm.bottom_radius = s[0]
			cm.height = 1.0
			cm.radial_segments = 14
			mi.mesh = cm
			mi.material_override = _mat(s[1], s[2])
			_beam_m.add_child(mi)
		add_child(_beam_m)
	_beam_m.visible = true
	var w := 1.0 + sin(sg.t * 40.0) * 0.12
	_beam_m.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, F)).scaled(Vector3(w, L, w)), o + F * L * 0.5)
	if hit != null:
		b_acc += (140.0 if hit["boss"] else 160.0) * dt
		if b_acc >= 20.0 or float(hit["hp"]) <= b_acc:
			_hurt_e(hit, b_acc, true)
			b_acc = 0.0
		if randf() < 0.5:
			Fx.burst(game, o + F * L, C_L, 3, 6.0, 0.25, 0.35)
	for p in pj:
		if p["mine"]:
			continue
		var c: Vector3 = (p["p"] as Vector3) - o
		var tt := c.dot(F)
		if tt > 0.0 and tt < L and (c - F * tt).length() < 1.6:
			p["life"] = 0.0


# ------------------------------------------------------------------
# Final: El Caido, picada e impacto (skyBossDown, skyImpact, skyWin)
# ------------------------------------------------------------------

func _boss_down() -> void:
	ph = "flee"
	t = 0.0
	_brow.visible = false
	if game.hud:
		game.hud.banner("EL CAÍDO HA SIDO DERRIBADO", "El ejército de Lucifer huye")
	for e in E:
		if float(e["hp"]) > 0.0:
			e["hp"] = 0.0
			e["fall"] = 0.0
	for a in sg.A:
		if a.team == 1 and a.alive:
			a.wp = [Vector2(a.x + randf_range(-20, 20), a.z - randf_range(120, 220))]
			a.role = "flank"
			a.spk = 1.6


func _dive_target() -> Vector3:
	var x := 0.0
	var z := 0.0
	var n := 0
	for a in sg.A:
		if a.team == 1 and a.alive:
			x += a.x
			z += a.z
			n += 1
	return Vector3(x / n, n, z / n) if n > 0 else Vector3.INF


func _impact() -> void:
	var c: Vector3 = A["pos"]
	c.y = 0.0
	var k := 0
	for a in sg.A:
		if a.team == 1 and a.alive and Vector2(a.x - c.x, a.z - c.z).length() < 40.0:
			sg.damage(a, a.hp + 9999.0, true)
			k += 1
	Fx.ring(game, c, C_L, 1.0, 42.0, 0.8)
	Fx.burst(game, c + Vector3(0, 1, 0), C_L, 160, 22.0, 1.1, 0.7)
	game.shake(1.0)
	Sfx.play("magic")
	dives += 1
	A["pos"] = Vector3(c.x, 6, c.z)
	A["pitch"] = 0.9
	A["spd"] = 26.0
	sg.note("¡IMPACTO DE LUZ!", "%d enemigos caen" % k)
	if ph == "dive":
		ph = "win"
		t = 0.0


func _win(dt: float) -> void:
	var T := _dive_target()
	if T == Vector3.INF:
		T = Vector3(0, 0, sg.FRONT - 400.0)
	if t > 1.2 and not win_on:
		win_on = true
		sg.box_hold = true
		sg._cap.text = "EL EJÉRCITO DE LUCIFER HUYE"
		var src: Array = AL.filter(func(a): return float(a["hp"]) > 0.0)
		while src.size() < 14:
			var a := _angel("luz", false, 1.5)
			a["hp"] = 220.0
			a["mhp"] = 220.0
			a["ally"] = true
			AL.append(a)
			src.append(a)
		for a in src:
			a["pos"] = Vector3(T.x + randf_range(-70, 70), randf_range(35, 60), T.z + randf_range(25, 70))
			a["yaw"] = PI
			a["pitch"] = -0.4
			a["sw2"] = {"tg": null, "cd": randf_range(0, 1.2), "up": 0.0}
		swarm = src
		for e in _foes():
			e["hp"] = 0.0
			e["fall"] = 0.0
	if win_on:
		for a in swarm:
			if not a.has("sw2"):
				continue
			var S: Dictionary = a["sw2"]
			S["cd"] = float(S["cd"]) - dt
			if float(S["up"]) > 0.0:
				S["up"] = float(S["up"]) - dt
				_steer(a, (a["pos"] as Vector3) + Vector3(randf_range(-5, 5), 30, -20), 2.2, dt)
				a["spd"] = 26.0
			elif float(S["cd"]) <= 0.0:
				var tg = S["tg"]
				if tg == null or not (tg as Siege.Agent).alive:
					var bd := 1e9
					tg = null
					var ap: Vector3 = a["pos"]
					for g in sg.A:
						if g.team != 1 or not g.alive:
							continue
						var d := (g.x - ap.x) * (g.x - ap.x) + (g.z - ap.z) * (g.z - ap.z)
						if d < bd and randf() < 0.4:
							bd = d
							tg = g
					S["tg"] = tg
				if tg != null:
					var gp := Vector3(tg.x, 1, tg.z)
					_steer(a, gp, 3.2, dt)
					a["spd"] = 34.0
					if (a["pos"] as Vector3).distance_to(gp) < 4.0:
						for g in sg.each(gp.x, gp.z, 13.0):
							if g.team == 1 and g.alive:
								sg.damage(g, g.hp + 9999.0, false)
						Fx.ring(game, gp, C_L, 0.4, 13.0, 0.4)
						Fx.burst(game, gp + Vector3(0, 1, 0), C_L, 30, 9.0, 0.6, 0.45)
						S["tg"] = null
						S["up"] = randf_range(0.8, 1.3)
						S["cd"] = randf_range(0.2, 0.6)
			a["pos"] = (a["pos"] as Vector3) + fwd(float(a["yaw"]), float(a["pitch"])) * float(a["spd"]) * dt
			if (a["pos"] as Vector3).y < 1.5:
				a["pos"].y = 1.5
			_place(a)
			_pose(a, dt, 1.1, 0.0)
		if t > 4.2:
			sg._cap.text = "LOS ÁNGELES ARRASAN A LOS QUE HUYEN"
	if t > 11.0 and not sg.over:
		sg.box_hold = false
		sg._cap.text = ""
		sg._end(true)


# ------------------------------------------------------------------
# Angeles de fondo y comportamiento (skyAmb, skyAI)
# ------------------------------------------------------------------

func _amb(dt: float) -> void:
	for P in amb:
		P["ph"] = float(P["ph"]) + dt * float(P["sp"])
		P["dv"] = float(P["dv"]) - dt
		var phv: float = P["ph"]
		var k := maxf(0.0, 1.0 + float(P["dv"]) / 1.2) if float(P["dv"]) < 0.0 else 0.0
		var r: float = P["r"]
		var ap := Vector3(float(P["cx"]) + cos(phv) * r * (1 - k * 0.9), float(P["y"]) + sin(phv * 2) * 3, float(P["cz"]) + sin(phv * 1.3) * r * 0.6)
		var bp := Vector3(float(P["cx"]) + cos(phv + PI) * r * (1 - k * 0.9), float(P["y"]) + cos(phv * 2) * 3, float(P["cz"]) + sin(phv * 1.3 + PI) * r * 0.6)
		for pair in [[P["a"], ap, bp], [P["b"], bp, ap]]:
			var Q: Dictionary = pair[0]
			var rt: Node3D = Q["root"]
			rt.position = pair[1]
			var d: Vector3 = pair[2] - pair[1]
			if d.length() > 0.01:
				rt.basis = Basis.looking_at(-d.normalized(), Vector3.UP).scaled(Vector3.ONE * 1.5) * Basis(Vector3.RIGHT, 0.5)
			var f := sin(sg.t * 9.0 + float(Q["ph"])) * 0.45
			for c in (Q["w"] as Node3D).get_children():
				c.rotation.y = float(c.get_meta("sd")) * (0.5 + f)
		if float(P["dv"]) < -1.2:
			P["dv"] = randf_range(3, 7)
			var m := (ap + bp) * 0.5
			if not A.is_empty() and m.distance_to(A["pos"]) < 160.0:
				Fx.burst(game, m, C_L, 18, 7.0, 0.5, 0.45)
				Fx.burst(game, m, Color8(0xa0, 0x10, 0x30), 10, 5.0, 0.5, 0.4)


func _near(p: Vector3, L: Array):
	var b = null
	var bd := 1e9
	for e in L:
		if float(e["hp"]) <= 0.0:
			continue
		var d := p.distance_squared_to(e["pos"])
		if d < bd:
			bd = d
			b = e
	return b


func _enemy_tgt(e: Dictionary):
	var hunters := 0
	for o in _foes():
		if o != e and o["tgt"] == A and not o["boss"]:
			hunters += 1
	if e["tgt"] == A and (e["boss"] or hunters < 2):
		return A
	if e["tgt"] != null and e["tgt"] != A and float(e["tgt"]["hp"]) > 0.0 and AL.has(e["tgt"]) and not (hunters < 2 and randf() < 0.004):
		return e["tgt"]
	if (e["boss"] or hunters < 2) and dead <= 0.0 and randf() < 0.7:
		e["tgt"] = A
		return A
	var n = _near(e["pos"], AL)
	if n == null and (hunters < 2 or e["boss"]):
		n = A
	e["tgt"] = n
	return n


func _ai(e: Dictionary, dt: float) -> void:
	var foe: bool = e["ally"]
	var tg
	if foe:
		if e["tgt"] != null and float(e["tgt"]["hp"]) > 0.0:
			tg = e["tgt"]
		else:
			tg = _near(e["pos"], _foes())
			e["tgt"] = tg
	else:
		tg = _enemy_tgt(e)
	var ep: Vector3 = e["pos"]
	if tg == null:
		_steer(e, ep + fwd(float(e["yaw"]), 0) * 30.0 + Vector3(0, randf_range(-2, 2), 0), 1.0, dt)
		e["pos"] = ep + fwd(float(e["yaw"]), float(e["pitch"])) * float(e["spd"]) * dt
		return
	if tg == A and float(e["lost"]) > 0.0:
		e["lost"] = float(e["lost"]) - dt
		_steer(e, e["lostP"], 1.2, dt)
		e["pos"] = ep + fwd(float(e["yaw"]), float(e["pitch"])) * float(e["spd"]) * dt
		return
	var tp: Vector3 = tg["pos"]
	var toT := tp - ep
	var dist := toT.length()
	var Fe := fwd(float(e["yaw"]), float(e["pitch"]))
	var fA := Fe.dot(toT.normalized())
	e["mT"] = float(e["mT"]) - dt
	if not foe and tg == A:
		var behind := fwd(float(A["yaw"]), float(A["pitch"])).dot(-toT.normalized()) > 0.85
		if e["mode"] != "evade" and behind and dist < 70.0 and randf() < dt * 0.9:
			e["mode"] = "evade"
			e["mT"] = randf_range(1.2, 2)
			e["jk"] = Vector3(randf_range(-1, 1), randf_range(-0.4, 0.6), randf_range(-1, 1)).normalized()
	if e["mode"] == "evade":
		_steer(e, ep + (e["jk"] as Vector3) * 40.0 + Fe * 20.0, 2.6, dt)
		e["spd"] = float(e["spd"]) + (25.0 - float(e["spd"])) * dt
		if float(e["mT"]) <= 0.0:
			e["mode"] = "chase"
	else:
		if float(e["rush"]) <= 0.0 and dist < 24.0 and randf() < dt * 0.6:
			e["rush"] = 2.0
		var rush := float(e["rush"]) > 0.0
		if rush:
			e["rush"] = maxf(0.0, float(e["rush"]) - dt)
		var tgt := tp if rush else tp + fwd(float(tg.get("yaw", 0.0)), float(tg.get("pitch", 0.0))) * (-14.0 if dist > 40.0 else 4.0)
		_steer(e, tgt, 3.0 if rush else (1.4 if e["boss"] else 1.9), dt)
		var ws := 28.0 if rush else (24.0 if dist > 50.0 else (13.0 if dist < 15.0 else 18.0))
		e["spd"] = float(e["spd"]) + (ws - float(e["spd"])) * dt * (3.0 if rush else 1.0)
		e["shT"] = float(e["shT"]) - dt
		if float(e["shT"]) <= 0.0 and dist < 80.0 and fA > 0.9 and not (tg == A and dead > 0.0):
			e["shT"] = 2.0 if e["boss"] else (randf_range(0.9, 1.4) if foe else randf_range(1.1, 1.7))
			var n := 5 if e["boss"] else 1
			for i in n:
				var sp := (i - 2) * 0.09 if e["boss"] else 0.0
				var d := (toT.normalized() + Vector3(randf_range(-0.06, 0.06) + sp, randf_range(-0.05, 0.05), randf_range(-0.06, 0.06))).normalized()
				_shoot(ep + Vector3(0, 1.8, 0) + d * 2.0, d, {"col": C_A if foe else C_D, "spd": 50.0,
					"dmg": 8.0 if foe else (12.0 if e["boss"] else 9.0), "home": 0.5, "tgt": tg, "mine": false, "ally": foe,
					"life": 2.2, "sc": 1.4 if e["boss"] else 1.0})
		e["mlT"] = float(e["mlT"]) - dt
		if dist < 5.5 and float(e["mlT"]) <= 0.0:
			e["mlT"] = 1.2
			e["sw"] = 0.35
			e["swS"] = -int(e["swS"])
			var tgd: Dictionary = tg
			get_tree().create_timer(0.12).timeout.connect(func():
				if not on or float(e["hp"]) <= 0.0 or float(tgd["hp"]) <= 0.0:
					return
				if (e["pos"] as Vector3).distance_to(tgd["pos"]) < 7.5:
					if tgd == A:
						_hurt_a(24.0 if e["boss"] else 14.0)
					elif foe:
						_hurt_e(tgd, 24.0, false)
					else:
						tgd["hp"] = float(tgd["hp"]) - 20.0
					Fx.burst(game, (tgd["pos"] as Vector3) + Vector3(0, 2.2, 0), C_L if foe else C_D, 10, 5.0, 0.3, 0.3))
		if e["boss"]:
			e["novaT"] = float(e["novaT"]) - dt
			if float(e["novaT"]) <= 0.0 and dist < 20.0 and float(e["nova"]) <= 0.0 and tg == A:
				e["nova"] = 0.9
				sg.note("¡NOVA OSCURA!", "Aléjate")
			if float(e["nova"]) > 0.0:
				e["nova"] = float(e["nova"]) - dt
				if randf() < 0.6:
					Fx.burst(game, ep + Vector3(0, 3, 0), Color8(0x8a, 0x00, 0x28), 2, 6.0, 0.3, 0.5)
				if float(e["nova"]) <= 0.0:
					e["nova"] = 0.0
					e["novaT"] = randf_range(7, 10)
					Fx.ring(game, ep + Vector3(0, 3, 0), C_D, 1.0, 18.0, 0.5)
					Fx.burst(game, ep + Vector3(0, 3, 0), Color8(0xa0, 0x10, 0x30), 70, 16.0, 0.6, 0.6)
					if (A["pos"] as Vector3).distance_to(ep) < 16.0:
						_hurt_a(40.0)
	ep = e["pos"]
	var dd: Dictionary = e["dodge"]
	if not dd.is_empty():
		ep += (dd["v"] as Vector3) * dt
		dd["t"] = float(dd["t"]) - dt
		if float(dd["t"]) <= 0.0:
			e["dodge"] = {}
	var kb: Vector3 = e["kb"]
	if kb.length_squared() > 1.0:
		ep += kb * dt
		e["kb"] = kb * exp(-dt * 2.5)
	if float(e["stun"]) <= 0.0:
		ep += fwd(float(e["yaw"]), float(e["pitch"])) * float(e["spd"]) * dt
	else:
		e["stun"] = float(e["stun"]) - dt
	ep.y = clampf(ep.y, 5.0, 130.0)
	e["pos"] = ep


# ------------------------------------------------------------------
# Cada cuadro (skyTick)
# ------------------------------------------------------------------

func look(rel: Vector2) -> void:
	if not on or ph == "cine" or dead > 0.0 or ph == "win":
		return
	var s := CameraRig.SENS * float(Game.cfg.get("sens", 1.0))
	cam_yaw -= rel.x * s
	var inv := -1.0 if int(Game.cfg.get("inv", 0)) == 1 else 1.0
	cam_pitch = clampf(cam_pitch - rel.y * s * inv, -1.0, 1.0)


func tick(dt: float) -> void:
	if not on or A.is_empty():
		return
	t += dt
	for k in ["fire_t", "q_t", "e_t", "c_t", "dg_t"]:
		if float(get(k)) > 0.0:
			set(k, float(get(k)) - dt)
	if float(A["inv"]) > 0.0:
		A["inv"] = float(A["inv"]) - dt
	if shield > 0.0:
		shield -= dt
		if _sh_m:
			_sh_m.global_position = (A["pos"] as Vector3) + Vector3(0, 2, 0)
			_sh_m.scale = Vector3.ONE * (3.4 + sin(sg.t * 8.0) * 0.15)
			if shield <= 0.0:
				_sh_m.visible = false
	_hp.size.x = float(_hp.get_meta("w")) * float(A["hp"]) / float(A["mhp"])
	if not boss.is_empty():
		_bhp.size.x = float(_bhp.get_meta("w")) * maxf(0.0, float(boss["hp"])) / float(boss["mhp"])
	if ph == "cine" and t > 3.2:
		ph = "fight"
		sg.box_hold = false
		sg._cap.text = ""
		cam_yaw = A["yaw"]
		cam_pitch = 0.0
		sg.note("¡DERRIBA A LOS ÁNGELES CORRUPTOS!", "Mouse dirige, W acelera, S frena, clic golpea o dispara, clic derecho rayo divino")
	if ph == "win":
		_win(dt)
	var body: Node3D = A["body"]
	if dead > 0.0:
		dead -= dt
		A["pos"] = (A["pos"] as Vector3) - Vector3(0, dt * 14.0, 0)
		body.rotation.z += dt * 3.0
		if dead <= 0.0:
			A["hp"] = A["mhp"]
			A["inv"] = 2.0
			A["pos"].y = maxf((A["pos"] as Vector3).y, 30.0)
	var lock_in := ph == "cine" or dead > 0.0 or ph == "win"
	if not lock_in:
		if Input.is_action_just_pressed("k_dash"):
			_dodge()
		if Input.is_action_just_pressed("k_e"):
			_lances()
		if Input.is_action_just_pressed("k_f"):
			_pillar()
		if Input.is_action_just_pressed("k_c"):
			_shield()
		if Input.is_action_just_pressed("k_r"):
			_ult()
		var want := 27.0 if Input.is_action_pressed("k_up") else (9.0 if Input.is_action_pressed("k_down") else 17.0)
		A["spd"] = float(A["spd"]) + (want - float(A["spd"])) * (1.0 - exp(-dt * 1.6))
		var dy := atan2(sin(cam_yaw - float(A["yaw"])), cos(cam_yaw - float(A["yaw"])))
		A["yaw"] = float(A["yaw"]) + clampf(dy, -2.4 * dt, 2.4 * dt)
		A["pitch"] = float(A["pitch"]) + clampf(cam_pitch - float(A["pitch"]), -1.8 * dt, 1.8 * dt)
		A["roll"] = float(A["roll"]) + (clampf(-dy * 1.2, -0.9, 0.9) - float(A["roll"])) * minf(1.0, dt * 4.0)
		if Input.is_action_just_pressed("m_atk") and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			_click()
	_beam(dt)
	if dead <= 0.0:
		var F := fwd(float(A["yaw"]), float(A["pitch"]))
		A["pos"] = (A["pos"] as Vector3) + F * float(A["spd"]) * dt * (0.6 if beam else 1.0)
		var dg: Dictionary = A["dg"]
		if not dg.is_empty():
			A["pos"] = (A["pos"] as Vector3) + (dg["v"] as Vector3) * dt
			A["roll"] = float(A["roll"]) + float(dg["s"]) * dt * 18.0
			dg["t"] = float(dg["t"]) - dt
			if float(dg["t"]) <= 0.0:
				A["dg"] = {}
	var ap: Vector3 = A["pos"]
	var min_y := 1.2 if ph == "dive" else 4.0
	if ap.y < min_y:
		ap.y = min_y
		if float(A["pitch"]) < 0.0:
			A["pitch"] = float(A["pitch"]) * 0.5
	ap.y = minf(ap.y, 140.0)
	ap.x = clampf(ap.x, -sg.X - 120.0, sg.X + 120.0)
	ap.z = clampf(ap.z, sg.FRONT - 700.0, sg.FRONT + 300.0)
	A["pos"] = ap
	_place(A)
	_pose(A, dt, clampf(1.15 - float(A["pitch"]) * 0.9, 0.2, 1.6) * (1.0 if float(A["spd"]) > 8.0 else 0.3), float(A["roll"]))
	if dead > 0.0:
		body.rotation.z = body.rotation.z
	if ph == "fight":
		var alive := 0
		for e in E:
			if float(e["hp"]) > 0.0:
				alive += 1
		var cap := 6 if kills >= 6 else 5
		if alive < cap and kills + alive < need:
			_spawn(false)
		if kills >= need and boss.is_empty() and alive == 0:
			ph = "boss"
			_spawn(true)
			for i in 4:
				_spawn(false)["hp"] = 90.0
			if game.hud:
				game.hud.banner("EL CAÍDO", "Comandante de los ángeles corruptos")
			Sfx.play("wave")
	if ph == "fight" or ph == "boss":
		var na := 0
		for a in AL:
			if float(a["hp"]) > 0.0:
				na += 1
		if na < 8 and randf() < dt * 0.4:
			_ally(false)
	for L in [E, AL, [boss] if not boss.is_empty() else []]:
		for e in L:
			if float(e["hp"]) <= 0.0:
				e["fall"] = maxf(0.0, float(e["fall"])) + dt
				e["pos"] = (e["pos"] as Vector3) - Vector3(0, dt * (10.0 + float(e["fall"]) * 12.0), 0)
				(e["body"] as Node3D).rotation.z += dt * 4.0
				_place(e)
				if (e["pos"] as Vector3).y < -2.0 or float(e["fall"]) > 4.0:
					_free(e)
					e["gone"] = true
				continue
			if ph != "cine" and not (win_on and e.has("sw2")):
				_ai(e, dt)
			if not (win_on and e.has("sw2")):
				_place(e)
				_pose(e, dt, 1.1, 0.0)
	E = E.filter(func(e): return not e["gone"])
	AL = AL.filter(func(e): return not e["gone"])
	if not boss.is_empty() and boss["gone"]:
		boss = {}
	_amb(dt)
	_proj(dt)
	_fx_tick(dt)
	if ph == "flee" and t > 2.0:
		ph = "dive"
		sg.note("¡EN PICADA SOBRE EL EJÉRCITO QUE HUYE!", "Lánzate hacia el círculo dorado")
	if ph == "dive":
		var T := _dive_target()
		if T != Vector3.INF:
			if _ring == null:
				_ring = MeshInstance3D.new()
				var tm := TorusMesh.new()
				tm.inner_radius = 0.9
				tm.outer_radius = 1.0
				tm.rings = 64
				tm.ring_segments = 3
				_ring.mesh = tm
				_ring.material_override = _mat(Color8(0xff, 0xd8, 0x5a), 0.8)
				_ring.scale = Vector3(30, 0.3, 30)
				add_child(_ring)
			_ring.global_position = Vector3(T.x, 0.3, T.z)
			var p2: Vector3 = A["pos"]
			if p2.y < 3.5 and Vector2(p2.x - T.x, p2.z - T.z).length() < 32.0 and float(A["pitch"]) < -0.15:
				_impact()
	if ph == "win" and _ring:
		_ring.queue_free()
		_ring = null
	_camera(dt)
	var pl = game.player
	pl.global_position = Vector3((A["pos"] as Vector3).x, 0, (A["pos"] as Vector3).z)
	pl.dead = false
	pl.hp = maxf(pl.hp, 1.0)


func _proj(dt: float) -> void:
	var foes := _foes()
	for i in range(pj.size() - 1, -1, -1):
		var p: Dictionary = pj[i]
		p["life"] = float(p["life"]) - dt
		var tg = p["tgt"]
		if float(p["home"]) > 0.0 and tg != null and float(tg["hp"]) > 0.0:
			var tp: Vector3 = ((tg["pos"] as Vector3) + Vector3(0, 1.8, 0) - (p["p"] as Vector3)).normalized()
			var v: Vector3 = (p["v"] as Vector3).normalized()
			v = v.lerp(tp, minf(1.0, float(p["home"]) * dt)).normalized()
			p["v"] = v * (p["v"] as Vector3).length()
			if p["spear"]:
				(p["m"] as Node3D).basis = Basis(Quaternion(Vector3.UP, v))
		p["p"] = (p["p"] as Vector3) + (p["v"] as Vector3) * dt
		(p["m"] as Node3D).global_position = p["p"]
		var hit := false
		var pp: Vector3 = p["p"]
		if p["mine"] or p["ally"]:
			for e in foes:
				var d := pp.distance_to((e["pos"] as Vector3) + Vector3(0, 1.8, 0))
				if p["mine"] and not p["dg"] and d < 12.0 and not e["boss"] and not p["big"]:
					p["dg"] = true
					if randf() < 0.3 and (e["dodge"] as Dictionary).is_empty():
						var s := -1.0 if randf() < 0.5 else 1.0
						var Fe := fwd(float(e["yaw"]), 0)
						e["dodge"] = {"v": Vector3(-Fe.z * s, randf_range(-0.3, 0.5), Fe.x * s) * 20.0, "t": 0.4}
				if d < (3.4 if e["boss"] else 2.2) * (1.4 if p["big"] else 1.0):
					_hurt_e(e, float(p["dmg"]), p["mine"])
					hit = true
					break
		else:
			if shield > 0.0 and pp.distance_to((A["pos"] as Vector3) + Vector3(0, 2, 0)) < 4.0:
				p["mine"] = true
				p["v"] = -(p["v"] as Vector3)
				p["tgt"] = _near(pp, foes)
				p["home"] = 2.0
				(p["m"] as MeshInstance3D).material_override = _mat(C_L)
				p["life"] = 2.0
				continue
			if dead <= 0.0 and pp.distance_to((A["pos"] as Vector3) + Vector3(0, 1.8, 0)) < 1.9:
				_hurt_a(float(p["dmg"]))
				hit = true
			else:
				for a in AL:
					if float(a["hp"]) > 0.0 and pp.distance_to((a["pos"] as Vector3) + Vector3(0, 1.8, 0)) < 2.0:
						a["hp"] = float(a["hp"]) - float(p["dmg"])
						if float(a["hp"]) <= 0.0:
							a["hp"] = 0.0
							a["fall"] = 0.0
						hit = true
						break
		if hit:
			Fx.burst(game, pp, C_L if (p["mine"] or p["ally"]) else C_D, 10, 5.0, 0.3, 0.3)
		if hit or float(p["life"]) <= 0.0:
			(p["m"] as Node3D).queue_free()
			pj.remove_at(i)


func _fx_tick(dt: float) -> void:
	for i in range(fxs.size() - 1, -1, -1):
		var f: Dictionary = fxs[i]
		f["t"] = float(f["t"]) + dt
		var k := float(f["t"]) / float(f["life"])
		var m: MeshInstance3D = f["m"]
		var up: int = f["up"]
		if up >= 2:
			m.scale = Vector3.ONE * (1.0 + k * 48.0 * (up - 1) / 2.0)
		var mat: StandardMaterial3D = m.material_override
		if mat:
			mat.albedo_color.a = maxf(0.0, float(f["a0"]) * (1.0 - k))
		if k >= 1.0:
			m.queue_free()
			fxs.remove_at(i)


func _camera(dt: float) -> void:
	var p: Vector3
	var l: Vector3
	var F := fwd(float(A["yaw"]), float(A["pitch"]))
	var ap: Vector3 = A["pos"]
	if ph == "win" and win_on:
		var T := _dive_target()
		if T == Vector3.INF:
			T = Vector3(0, 0, sg.FRONT - 400.0)
		var k := sg._ease((t - 1.2) / 9.8)
		var ang := -0.6 + k * 1.2
		p = Vector3(T.x + sin(ang) * 85, 42 - k * 14, T.z + cos(ang) * 85)
		l = Vector3(T.x, 4, T.z)
	elif ph == "cine":
		var k := sg._ease(t / 3.2)
		var g := Vector3(ap.x, 2, ap.z + 30)
		p = g.lerp(ap - F * 11.0 + Vector3(0, 3, 0), k)
		l = ap + Vector3(0, 2, 0) + F * 10.0 * k
	else:
		var fc := fwd(cam_yaw, cam_pitch)
		p = ap - fc * 11.0 + Vector3(0, 3.2, 0)
		l = ap + Vector3(0, 2, 0) + fc * 25.0
	if _cam.is_empty():
		_cam = {"p": p, "l": l}
	_cam["p"] = (_cam["p"] as Vector3).lerp(p, minf(1.0, dt * 6.0))
	_cam["l"] = (_cam["l"] as Vector3).lerp(l, minf(1.0, dt * 8.0))
	var cam: Camera3D = game.cam
	cam.fov = 62.0
	cam.global_position = _cam["p"]
	var dir: Vector3 = (_cam["l"] as Vector3) - (_cam["p"] as Vector3)
	if dir.length() > 0.01:
		cam.look_at(_cam["l"], Vector3.UP)
	if game.cam.shake > 0.0:
		cam.global_position += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * game.cam.shake
		game.cam.shake = maxf(0.0, game.cam.shake - dt * 1.4)
