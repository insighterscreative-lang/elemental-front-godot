class_name Joust
extends Node3D
## JUSTA DE CABALLEROS (jsStart, jsTick, jsImpact de la web).
## Tres pasadas a caballo: llevas el ritmo con W para ganar impetu, apuntas
## la lanza con el mouse y eliges postura (1 afirmarse, 2 inclinarse,
## 3 cruzar lanza). Gana quien suma mas puntos o derriba al rival.

const JS_Z := 1.75
const JS_X0 := 40.0
const JS_BEAT := 0.52
const CH := ["AFIRMARSE", "INCLINARSE", "CRUZAR LANZA"]
## Opciones antes de cada pasada (JS_OPT): blanco 1 2 y escudo 3 4
const OPT := [["YELMO", "difícil · 2 puntos"], ["ESCUDO", "seguro · 1 punto"], ["ESCUDO ALTO", "cubre el yelmo · apuntas peor"], ["ESCUDO BAJO", "cubre el costado · apuntas mejor"]]
## Los 4 rivales (JS_RIV): uno nuevo por cada victoria
const RIV := [
	{"n": "SIR BALDRIC EL CERTERO", "sk": 0.72, "helm": 0.8, "shH": 0.35, "par": 0.18, "lo": [16, 24], "sw": 0.6, "imp": [7, 12]},
	{"n": "DAME ISOLDA LA MURALLA", "sk": 0.7, "helm": 0.25, "shH": 0.75, "par": 0.4, "lo": [14, 20], "sw": 0.4, "imp": [6, 11]},
	{"n": "SIR KAEL EL RAYO", "sk": 0.62, "helm": 0.45, "shH": 0.4, "par": 0.15, "lo": [20, 30], "sw": 1.0, "imp": [10, 15]},
	{"n": "EL CAMPEÓN NEGRO", "sk": 0.85, "helm": 0.5, "shH": 0.5, "par": 0.35, "lo": [15, 23], "sw": 0.8, "imp": [8, 13], "read": 1},
]

var game
var P := {}
var B := {}
var ph := "ready"
var t := 0.0
var t0 := 0.0
var slow := 1.0
var pass_n := 0
var cdk := -1
var nb := -1
var scored := {}
var ch_t := 0.0
var after := 0.0
var bt := 0.0
var finished := false
var hud: Control
var _lbl_sc: Label
var _lbl_pass: Label
var _lbl_msg: Label
var _lbl_sub: Label
var _lbl_rate: Label
var _eq_a: Control
var _eq_b: Control
var _imp: Control
var _ring: Control
var _ret: Control
var _choices: HBoxContainer
var _ch_bar: ColorRect
var _msg_t := 0.0
var _rate_t := 0.0
var _beat_ph := 0.0
var _show_ret := false
var _ret_pos := Vector2.ZERO
var _look := Vector2.ZERO
var lmb := false
var sh_t := -9.0
var fade := 0.0
var _fade_cb := Callable()
var gr := {}
var cam_p := Vector3.ZERO
var cam_l := Vector3.ZERO
var _tip: Label
var _tip_t := 0.0
var _ch_cards: Array = []
var _grbox: Control
var _gr_z: ColorRect
var _gr_c: ColorRect
var _gr_p: TextureRect
var _gr_a: Label
var _gr_b: Label
var _fade_rect: ColorRect
var _ret_lo := false
var _ret_fat := false


func start(g) -> void:
	game = g
	P = _rider(1, game.player.el, Color8(0x1d, 0x3a, 0x86), false)
	# Rival: un caballero de otro elemento (jsRival)
	var rel := "oscuridad"
	for k in ["oscuridad", "fuego", "tierra", "luz", "aire", "rayo"]:
		if k != game.player.el:
			rel = k
			break
	B = _rider(-1, rel, Color8(0x8e, 0x1c, 0x1a), true)
	var R: Dictionary = RIV[int(Game.cfg.get("jsW", 0)) % RIV.size()]
	B["pers"] = R
	B["skill"] = float(R["sk"])
	B["ph"] = randf() * 6.0
	cam_p = Vector3(JS_X0 + 8, 4, -JS_Z - 6)
	cam_l = Vector3(0, 1.5, 0)
	_build_hud()
	_pass(true)


func _rider(side: int, el: String, col: Color, rival: bool) -> Dictionary:
	var X := {"side": side, "yaw": -PI / 2 if side == 1 else PI / 2, "x": side * JS_X0, "z": -side * JS_Z,
		"spd": 0.0, "imp": 15.0, "eq": 100.0, "pts": 0, "lower": 0.0, "au": 0.0, "av": -0.05,
		"bob": Vector2.ZERO, "q": 0.6, "jolt": 0.0, "fallen": false, "fall_t": 0.0, "ch": -1, "hist": []}
	var root := Node3D.new()
	add_child(root)
	X["root"] = root
	# Caballo
	var hs: PackedScene = load("res://assets/models/caballo.glb")
	var horse: Node3D = hs.instantiate()
	root.add_child(horse)
	var ap := AnimRetarget.find_player(horse)
	if ap and ap.has_animation("c_Canter"):
		ap.play("c_Canter")
	X["hap"] = ap
	# Igual que la web: escala 1.12, altura de reposo 1.012 y mirando de lado
	horse.scale = Vector3.ONE * 1.12
	horse.rotation.y = PI * 0.5
	horse.position.y = 1.012 * 1.12
	X["horse"] = horse
	var hsk: Skeleton3D = horse.find_child("Skeleton3D", true, false)
	X["hsk"] = hsk
	X["hsp"] = hsk.find_bone("spine_03") if hsk else -1
	if hsk and int(X["hsp"]) < 0:
		for bi in hsk.get_bone_count():
			if hsk.get_bone_name(bi).to_lower().replace("_", "").begins_with("spine03"):
				X["hsp"] = bi
	X["saddle_y"] = (1.012 + 0.415) * 1.12
	_tint(horse, col)
	# Jinete
	var m := CharacterModel.new()
	root.add_child(m)
	m.setup(CharacterModel.kind_for(el, "espada"))
	m.position = Vector3(0, float(X["saddle_y"]) - 0.98, 0.0)
	m.play("idle", 0.0)
	_sit(m)
	X["model"] = m
	# Lanza y escudo
	var lance := Node3D.new()
	root.add_child(lance)
	var lm := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.03
	cm.bottom_radius = 0.09
	cm.height = 4.2
	lm.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col.lightened(0.15)
	lm.material_override = mat
	lm.rotation.x = PI * 0.5
	lm.position.z = 1.6
	lance.add_child(lm)
	var tip := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 0.0
	tm.bottom_radius = 0.06
	tm.height = 0.35
	tip.mesh = tm
	tip.rotation.x = PI * 0.5
	tip.position.z = 3.85
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.85, 0.85, 0.9)
	tmat.metallic = 0.8
	tip.material_override = tmat
	lance.add_child(tip)
	lance.position = Vector3(-0.32, float(X["saddle_y"]) + 0.15, 0.1)
	X["lance"] = lance
	X["lance_front"] = lm
	var sh := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.08, 0.75, 0.55)
	sh.mesh = bm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = col
	sh.material_override = smat
	sh.position = Vector3(0.38, float(X["saddle_y"]) + 0.35, 0.1)
	root.add_child(sh)
	X["shield"] = sh
	return X


## Postura de jinete (jsSeat): muslos hacia adelante y piernas colgando.
static func _sit(m: CharacterModel) -> void:
	if m.player == null or m.skel == null:
		return
	m.player.play("idle", 0.0)
	m.player.seek(0.0, true)
	m.player.pause()
	var sk := m.skel
	var to_sk := SiegeCrowd._rel(sk, m).basis.inverse()
	var F := to_sk * Vector3(0, 0, 1)
	var U := to_sk * Vector3(0, 1, 0)
	var Rt := to_sk * Vector3(-1, 0, 0)
	for s in [-1.0, 1.0]:
		var side := "Left" if s < 0 else "Right"
		var a := m._bone(side + "UpLeg")
		var b := m._bone(side + "Leg")
		var c := m._bone(side + "Foot")
		if a < 0 or b < 0 or c < 0:
			continue
		_aim(sk, a, b, F * 0.36 + Rt * s * 0.2 - U * 0.1)
		_aim(sk, b, c, -U * 0.62 + F * 0.05 + Rt * s * 0.08)
	for s in [-1.0, 1.0]:
		var side := "Left" if s < 0 else "Right"
		var a := m._bone(side + "Arm")
		var b := m._bone(side + "ForeArm")
		var c := m._bone(side + "Hand")
		if a < 0 or b < 0 or c < 0:
			continue
		_aim(sk, a, b, -U * 0.8 + F * 0.35 + Rt * s * 0.25)
		_aim(sk, b, c, F * 0.8 - U * 0.2)


static func _aim(sk: Skeleton3D, b: int, child: int, dir: Vector3) -> void:
	var gp := sk.get_bone_global_pose(b)
	var cp := sk.get_bone_global_pose(child).origin
	var cur := (cp - gp.origin).normalized()
	var want := dir.normalized()
	if cur.length_squared() < 0.5 or cur.dot(want) > 0.9999:
		return
	var q := Quaternion(cur, want)
	var ng := Transform3D(Basis(q) * gp.basis, gp.origin)
	var par := sk.get_bone_parent(b)
	var pg := sk.get_bone_global_pose(par) if par >= 0 else Transform3D.IDENTITY
	var loc := pg.affine_inverse() * ng
	sk.set_bone_pose_rotation(b, loc.basis.get_rotation_quaternion())


func _aabb(n: Node) -> AABB:
	var out := AABB()
	var first := true
	for c in AnimRetarget._all_nodes(n):
		if c is MeshInstance3D:
			var mi := c as MeshInstance3D
			var b := mi.get_aabb()
			var tr := Transform3D.IDENTITY
			var p: Node = mi
			while p and p != n:
				if p is Node3D:
					tr = (p as Node3D).transform * tr
				p = p.get_parent()
			b = tr * b
			out = b if first else out.merge(b)
			first = false
	return out


func _tint(n: Node, col: Color) -> void:
	for c in AnimRetarget._all_nodes(n):
		if c is MeshInstance3D and str(c.name).to_lower().contains("manta"):
			var m := StandardMaterial3D.new()
			m.albedo_color = col
			(c as MeshInstance3D).material_override = m


# ------------------------------------------------------------------
# Pasadas
# ------------------------------------------------------------------

func _reset(X: Dictionary, first: bool) -> void:
	X["x"] = int(X["side"]) * JS_X0
	X["z"] = -int(X["side"]) * JS_Z
	X["yaw"] = -int(X["side"]) * PI / 2
	X["turn"] = {}
	X["spd"] = 0.0
	X["imp"] = 15.0
	X["lower"] = 0.0
	var me := X == P
	X["au"] = ((-1.0 if randf() < 0.5 else 1.0) * randf_range(0.35, 0.6)) if me else 0.0
	X["av"] = randf_range(-0.4, 0.25) if me else 0.0
	X["jolt"] = 0.0
	X["ch"] = -1
	X["tgt"] = -1
	X["shH"] = null
	X["fat"] = 0.0
	X["fatM"] = 1.0
	X["parry"] = false
	X["block"] = false
	X["erT"] = null
	X["lance_dir"] = null
	X["fallen"] = false
	X["fall_t"] = 0.0
	X["fall"] = {}
	(X["lance_front"] as Node3D).visible = true
	(X["lance"] as Node3D).visible = true
	if not first:
		X["eq"] = minf(100.0, float(X["eq"]) + 30.0)
	X["q"] = 0.6 if me else float(X.get("skill", 0.7))


func _pass(first: bool) -> void:
	pass_n += 1
	_reset(P, first)
	_reset(B, first)
	if first:
		P["eq"] = 100.0
		B["eq"] = 100.0
		P["pts"] = 0
		B["pts"] = 0
	if not first and B.has("pers"):
		B["skill"] = minf(0.95, float(B["skill"]) + 0.04)
	sh_t = -9.0
	lmb = false
	_ai_choose()
	for c in _ch_cards:
		_card_on(c, false)
	ph = "ready"
	t = 0.0
	slow = 1.0
	cdk = -1
	nb = -1
	scored = {}
	ch_t = 0.0
	after = 0.0
	_lbl_pass.text = ("PASADA %d DE 3" % pass_n) if pass_n <= 3 else "DESEMPATE"
	_msg("PASADA %d" % pass_n if pass_n <= 3 else "PASADA DE DESEMPATE", "", 1.6)
	if first:
		_tip_t = 9.0
		_msg(str((B["pers"] as Dictionary)["n"]) if B.has("pers") else "", "ELIGE BLANCO (1 2) Y ESCUDO (3 4)", 2.6, Color("e8e2d0"))


func _msg(a: String, b := "", dur := 1.5, col := Color("e8e2d0")) -> void:
	_lbl_msg.text = a
	_lbl_msg.add_theme_color_override("font_color", col)
	_lbl_sub.text = b
	_msg_t = dur


func _rate(s: String, c: Color) -> void:
	_lbl_rate.text = s
	_lbl_rate.add_theme_color_override("font_color", c)
	_rate_t = 0.7


func input(e: InputEvent) -> void:
	if finished:
		return
	if e is InputEventMouseMotion:
		_look += (e as InputEventMouseMotion).relative
	if e is InputEventMouseButton:
		var mb := e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			lmb = mb.pressed
			if mb.pressed and ph == "gr":
				_grab()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_shield_press()
	if e is InputEventKey and e.pressed and not e.echo:
		var k := (e as InputEventKey).physical_keycode
		if ph == "ready":
			var idx := [KEY_1, KEY_2, KEY_3, KEY_4].find(k)
			if idx < 0:
				idx = [KEY_KP_1, KEY_KP_2, KEY_KP_3, KEY_KP_4].find(k)
			if idx >= 0:
				_choose(idx)
		if ph == "charge" and (k == Game.key_for("up") or k == KEY_UP):
			_beat_press()
		if ph == "gr" and (k == KEY_SPACE or k == Game.key_for("jump")):
			_grab()


## Escudo al choque (clic derecho, jsShieldPress)
func _shield_press() -> void:
	if ph == "charge" or ph == "inst":
		if t - sh_t > 1.4:
			sh_t = t
			Sfx.play("block", -6.0)


func _beat_press() -> void:
	var tb := t - t0
	var n := int(round(tb / JS_BEAT))
	var e := tb - n * JS_BEAT
	if n < 1 or scored.has(n) or absf(e) > 0.2:
		P["imp"] = maxf(0.0, float(P["imp"]) - 7.0)
		P["q"] = float(P["q"]) * 0.8
		_rate("FUERA DE RITMO", Color("ff7b6b"))
		return
	scored[n] = true
	var a := absf(e)
	if a < 0.065:
		P["imp"] = minf(100.0, float(P["imp"]) + 13.0)
		P["q"] = float(P["q"]) * 0.75 + 0.25
		_rate("PERFECTO", Color("ffd34d"))
	elif a < 0.13:
		P["imp"] = minf(100.0, float(P["imp"]) + 8.0)
		P["q"] = float(P["q"]) * 0.75 + 0.25 * 0.7
		_rate("BIEN", Color("cfe6ff"))
	else:
		P["imp"] = minf(100.0, float(P["imp"]) + 2.0)
		P["q"] = float(P["q"]) * 0.75 + 0.25 * 0.3
		_rate("TARDE", Color("ffb36b"))
	Sfx.play("dash", -8.0)


func _choose(i: int) -> void:
	if ph != "ready":
		return
	if i < 2:
		P["tgt"] = i
		(P["hist"] as Array).append("t%d" % i)
	else:
		P["shH"] = i == 2
		(P["hist"] as Array).append("s%d" % i)
	for c in _ch_cards:
		var k: int = c.get_meta("i")
		_card_on(c, (k == int(P["tgt"])) if k < 2 else (P["shH"] != null and (k == 2) == bool(P["shH"])))
	Sfx.play("pick")


## El rival decide blanco, escudo y cuando bajar la lanza (jsAiChoose)
func _ai_choose() -> void:
	var R: Dictionary = B.get("pers", RIV[0])
	var h: Array = P["hist"]
	var helm := float(R["helm"])
	var shh := float(R["shH"])
	if R.has("read") and h.size() > 0:
		var c := func(k: String) -> int: return h.count(k)
		if c.call("t0") > c.call("t1"):
			shh = 0.85
		elif c.call("t1") > c.call("t0"):
			shh = 0.2
		if c.call("s3") > c.call("s2"):
			helm = 0.85
		elif c.call("s2") > c.call("s3"):
			helm = 0.2
	B["tgt"] = 0 if randf() < helm else 1
	B["shH"] = randf() < shh
	B["lowAt"] = randf_range(float(R["lo"][0]), float(R["lo"][1]))
	B["ch"] = 0


# ------------------------------------------------------------------
# Cada cuadro
# ------------------------------------------------------------------

func tick(rdt: float) -> void:
	if finished and ph != "end":
		return
	t += rdt
	_msg_t -= rdt
	_rate_t -= rdt
	_tip_t -= rdt
	_lbl_msg.modulate.a = clampf(_msg_t / 0.4, 0.0, 1.0)
	_lbl_sub.modulate.a = _lbl_msg.modulate.a
	_lbl_rate.modulate.a = clampf(_rate_t / 0.3, 0.0, 1.0)
	_tip.modulate.a = clampf(_tip_t / 0.5, 0.0, 0.9)
	if fade > 0.0:
		fade -= rdt
		if fade <= 0.35 and _fade_cb.is_valid():
			var cb := _fade_cb
			_fade_cb = Callable()
			cb.call()
		_fade_rect.modulate.a = clampf(1.0 - absf(fade - 0.4) / 0.4, 0.0, 1.0)
	else:
		_fade_rect.modulate.a = 0.0
	var lx := _look.x
	var ly := _look.y
	_look = Vector2.ZERO
	if ph == "gr" or ph == "grEnd":
		_gr_tick(rdt)
		_camera(rdt)
		_ui()
		return
	var dt := rdt * slow
	if ph == "ready":
		var T0 := 3.6 if pass_n == 1 else 2.6
		_ch_bar.size.x = 360.0 * maxf(0.0, 1.0 - t / (T0 + 2.25))
		var k := int(floor((t - T0) / 0.75))
		if t > T0 and k != cdk and k < 3:
			cdk = k
			_msg(str(3 - k), "", 0.7)
			Sfx.play("pick")
		if t > T0 + 2.25:
			ph = "charge"
			t0 = t
			cdk = -1
			var sub := ""
			if int(P["tgt"]) < 0 or P["shH"] == null:
				sub = "SIN DECIDIR: " + ("pegarás más suave" if int(P["tgt"]) < 0 else "recibirás más daño")
			_msg("¡CARGA!", sub, 1.1, Color("ffd34d"))
			Sfx.play("wave")
	if ph in ["charge", "inst", "imp", "after"]:
		if ph == "charge":
			var tb := t - t0
			var n := int(floor(tb / JS_BEAT))
			if n != nb:
				nb = n
				if n > 0:
					Sfx.play("dash", -14.0)
				if n >= 2 and not scored.has(n - 1):
					P["imp"] = maxf(0.0, float(P["imp"]) - 4.0)
					P["q"] = float(P["q"]) * 0.9
				var R: Dictionary = B.get("pers", {"imp": [7, 13]})
				if randf() < float(B["skill"]):
					B["imp"] = minf(100.0, float(B["imp"]) + randf_range(float(R["imp"][0]), float(R["imp"][1])))
				else:
					B["imp"] = maxf(0.0, float(B["imp"]) - 4.0)
			_beat_ph = fmod(tb, JS_BEAT) / JS_BEAT
			P["imp"] = maxf(0.0, float(P["imp"]) - rdt * 1.5)
			B["imp"] = maxf(0.0, float(B["imp"]) - rdt * 1.2)
		var any_f: bool = P["fallen"] or B["fallen"]
		for X in [P, B]:
			if not (X["turn"] as Dictionary).is_empty():
				continue
			var tg: float
			if X["fallen"]:
				tg = maxf(0.0, float(X["spd"]) - 3.0)
			else:
				tg = 2.5 + 10.5 * float(X["imp"]) / 100.0
			if ph == "after":
				if any_f:
					X["spd"] = maxf(1.5, float(X["spd"]) - dt * 5.0)
				else:
					X["spd"] = float(X["spd"]) + (9.0 - float(X["spd"])) * minf(1.0, dt * 1.2)
			else:
				X["spd"] = float(X["spd"]) + (tg - float(X["spd"])) * minf(1.0, dt * 1.1)
			X["x"] = float(X["x"]) - int(X["side"]) * float(X["spd"]) * dt
			if ph == "after" and not any_f and ((float(X["x"]) <= -JS_X0) if int(X["side"]) > 0 else (float(X["x"]) >= JS_X0)):
				X["x"] = -int(X["side"]) * JS_X0
				X["turn"] = {"t": 0.0, "x0": float(X["x"]), "z0": float(X["z"]), "dir": -int(X["side"]), "done": false}
		var gap := (float(P["x"]) - float(B["x"])) * int(P["side"])
		var okp := ph == "charge" or ph == "inst"
		for X in [P, B]:
			var w := 0.0
			if okp:
				w = (1.0 if lmb else 0.0) if X == P else (1.0 if gap < float(B.get("lowAt", 20.0)) else 0.0)
			X["lower"] = float(X["lower"]) + (w - float(X["lower"])) * minf(1.0, dt * (3.2 if w > 0.0 else 5.0))
			if float(X["lower"]) > 0.9 and okp:
				X["fat"] = float(X["fat"]) + dt
			else:
				X["fat"] = maxf(0.0, float(X["fat"]) - dt * 2.0)
			X["fatM"] = 1.0 + clampf(float(X["fat"]) - 1.3, 0.0, 1.5) * 1.4
		if not B["fallen"] and okp:
			var R2: Dictionary = B.get("pers", {"sw": 0.6})
			B["swo"] = sin(bt * 1.6 + float(B.get("ph", 0.0))) * 0.2 * float(R2["sw"]) + sin(bt * 0.7) * 0.08 * float(R2["sw"])
		else:
			B["swo"] = float(B.get("swo", 0.0)) * 0.9
		bt += dt
		var ap := _amp(P)
		var ab := _amp(B)
		P["bob"] = Vector2(sin(bt * 2.9 + 1) * ap + sin(bt * 11.0) * ap * 0.25, sin(bt * 3.7) * ap * 0.8)
		B["bob"] = Vector2(sin(bt * 3.1 + 2) * ab, sin(bt * 4.1 + 1) * ab * 0.8)
		if gap < 70.0 and ph != "after":
			var sv := 0.0024 * float(Game.cfg.get("sens", 1.0)) * 0.5
			P["au"] = clampf(float(P["au"]) + lx * sv, -1.0, 1.0)
			P["av"] = clampf(float(P["av"]) - ly * sv, -0.9, 0.9)
			_ai_aim()
		if ph == "charge" and gap < 6.8:
			ph = "inst"
			ch_t = 0.0
			slow = 0.16
			Sfx.play("pick")
		if ph == "inst":
			ch_t += rdt
			if ch_t > 1.5 and slow > 0.4:
				slow = 0.4
		if ph == "inst" and gap <= 2.35:
			_impact()
		if ph == "imp":
			after += rdt
			slow = 0.07 if after < 1.5 else minf(1.0, 0.07 + (after - 1.5) * 1.3)
			if after > 2.2:
				ph = "after"
				after = 0.0
		if ph == "after":
			after += rdt
			if P["fallen"] or B["fallen"]:
				slow = 1.0
				if after > 2.3 and fade <= 0.0 and not _fade_cb.is_valid():
					_fade(_next)
			else:
				slow = 1.6 if after > 0.8 else 1.0
				for X in [P, B]:
					var T: Dictionary = X["turn"]
					if T.is_empty():
						continue
					T["t"] = float(T["t"]) + dt
					var k2 := minf(1.0, float(T["t"]) / 2.6)
					var e := k2 * k2 * (3.0 - 2.0 * k2)
					var th := PI * e
					X["x"] = float(T["x0"]) + int(T["dir"]) * 4.5 * sin(th)
					X["z"] = float(T["z0"]) * cos(th)
					var ddx := int(T["dir"]) * 4.5 * cos(th)
					var ddz := -float(T["z0"]) * sin(th) + 1e-4
					X["yaw"] = atan2(ddx, ddz)
					X["spd"] = 4.0 + 3.0 * sin(PI * k2)
					T["done"] = k2 >= 1.0
				var pt: Dictionary = P["turn"]
				var btn: Dictionary = B["turn"]
				if not pt.is_empty() and not btn.is_empty() and pt["done"] and btn["done"]:
					for X in [P, B]:
						X["side"] = -int(X["side"])
						X["turn"] = {}
					slow = 1.0
					_next()
				elif after > 14.0 and fade <= 0.0 and not _fade_cb.is_valid():
					_fade(_next)
	for X in [P, B]:
		_place(X, dt)
	_camera(rdt)
	_ui()


func _amp(X: Dictionary) -> float:
	var shh = X["shH"]
	var k := 1.3 if (shh != null and bool(shh)) else 1.0
	if X == P and shh != null and not bool(shh):
		k *= 0.85
	return (0.05 + 0.24 * (1.0 - float(X["q"])) + 0.035 * float(X["spd"]) / 13.0) * float(X["fatM"]) * k


func _fade(cb: Callable) -> void:
	fade = 0.8
	_fade_cb = cb


## Posiciones del rival que mira el que ataca (jsTargets)
func _bone_pos(X: Dictionary, n: String) -> Vector3:
	var m: CharacterModel = X["model"]
	if m and m.skel:
		var bi := m._bone(n)
		if bi >= 0:
			return m.skel.global_transform * m.skel.get_bone_global_pose(bi).origin
	return (X["root"] as Node3D).global_position + Vector3(0, float(X["saddle_y"]) + 0.5, 0)


func _chest(X: Dictionary) -> Vector3:
	var m: CharacterModel = X["model"]
	for n in ["Spine2", "Spine1", "Hips"]:
		if m and m.skel and m._bone(n) >= 0:
			return _bone_pos(X, n)
	return _bone_pos(X, "Hips")


func _head(X: Dictionary) -> Vector3:
	return _bone_pos(X, "Head") + Vector3(0, 0.08, 0)


func _targets(T: Dictionary, from: Vector3) -> Dictionary:
	var c := _chest(T)
	var d := c - from
	d.y = 0
	d = d.normalized()
	var L := Vector3(-d.z, 0, d.x)
	var sh := (T["shield"] as Node3D).global_position
	var hd := _head(T)
	return {"c": c, "L": L, "s": Vector2((sh - c).dot(L), sh.y - c.y), "h": Vector2((hd - c).dot(L), hd.y - c.y)}


func _ai_aim() -> void:
	var tg := _targets(P, _head(B))
	var tgt: Vector2 = tg["h"] if int(B["tgt"]) == 0 else tg["s"]
	var er := (1.0 - float(B["skill"])) * 0.45
	if B["erT"] == null or randf() < 0.02:
		B["erT"] = Vector2(randf_range(-er, er), randf_range(-er, er))
	var e: Vector2 = B["erT"]
	B["au"] = float(B["au"]) + (tgt.x + e.x - float(B["au"])) * 0.07
	B["av"] = float(B["av"]) + (tgt.y + e.y - float(B["av"])) * 0.07


## Donde pega la lanza (jsResolve): yelmo, escudo, costado o fallo.
func _resolve(A: Dictionary, T: Dictionary, from: Vector3) -> String:
	var tg := _targets(T, from)
	var bob: Vector2 = A["bob"]
	var x := float(A["au"]) + bob.x
	var y := float(A["av"]) + bob.y
	var h: Vector2 = tg["h"]
	var sp: Vector2 = tg["s"]
	if pow(x - h.x, 2) + pow(y - h.y, 2) < 0.15 * 0.15:
		return "yelmo"
	if pow((x - sp.x) / 0.28, 2) + pow((y - sp.y) / 0.34, 2) < 1.0:
		return "escudo"
	if absf(x) < 0.26 and y > -0.5 and y < 0.28:
		return "costado"
	return "fallo"


func _impact() -> void:
	ph = "imp"
	after = 0.0
	slow = 0.25
	_show_ret = false
	var sd := t - sh_t
	P["parry"] = sd >= 0.0 and sd <= 0.38
	P["block"] = not P["parry"] and sd > 0.38 and sd <= 1.2
	var R: Dictionary = B.get("pers", {"par": 0.2})
	var rr := randf()
	B["parry"] = rr < float(R["par"]) * float(B["skill"])
	B["block"] = not B["parry"] and rr < float(R["par"]) * float(B["skill"]) + 0.3
	var rP := _resolve(P, B, game.cam.global_position)
	var rB := _resolve(B, P, _head(B))
	var a := _res(P, B, rP)
	var b := _res(B, P, rB)
	if a.get("defl", false):
		P["eq"] = float(P["eq"]) - 14.0
		(P["lance_front"] as Node3D).visible = false
	if b.get("defl", false):
		B["eq"] = float(B["eq"]) - 14.0
		(B["lance_front"] as Node3D).visible = false
	P["pts"] = int(P["pts"]) + int(a["pts"])
	B["pts"] = int(B["pts"]) + int(b["pts"])
	B["eq"] = float(B["eq"]) - float(a["dmg"])
	P["eq"] = float(P["eq"]) - float(b["dmg"])
	B["jolt"] = minf(0.9, float(a["dmg"]) / 40.0)
	P["jolt"] = minf(0.9, float(b["dmg"]) / 40.0)
	for pair in [[P, a], [B, b]]:
		var X: Dictionary = pair[0]
		var r: Dictionary = pair[1]
		if int(r["pts"]) > 0 and float(r["dmg"]) > 20.0:
			(X["lance_front"] as Node3D).visible = false
			var tip: Vector3 = (X["lance"] as Node3D).global_transform * Vector3(0, 0, 2.4)
			Fx.burst(game, tip, Color8(0xd9, 0xc2, 0x9a), 34, 9.0, 0.9, 0.22)
			Fx.burst(game, tip, Color.WHITE, 10, 5.0, 0.3, 0.5)
		if X["lance_dir"] == null and X.has("aimW") and int(r["pts"]) == 0:
			var gp := (X["lance"] as Node3D).global_position
			var fw := Vector3(sin(float(X["yaw"])), 0, cos(float(X["yaw"])))
			X["lance_dir"] = ((X["aimW"] as Vector3) - gp).normalized() + fw * 0.6
			X["lance_dir"] = (X["lance_dir"] as Vector3).normalized()
	var big := int(a["pts"]) + int(b["pts"]) >= 2 or float(P["eq"]) <= 0.0 or float(B["eq"]) <= 0.0
	Sfx.play("hit_lanza_h" if big else "hit_lanza")
	game.shake(0.5 if big else 0.3)
	var chs := "  ·  ¡DESVÍO PERFECTO!" if P["parry"] else ("  ·  TE CUBRISTE" if P["block"] else "")
	_msg(str(a["txt"]) + (" +%d" % int(a["pts"]) if int(a["pts"]) > 0 else ""), "RIVAL: " + str(b["txt"]) + (" +%d" % int(b["pts"]) if int(b["pts"]) > 0 else "") + chs, 2.4, Color("ffd34d") if int(a["pts"]) > 0 else Color("e8e2d0"))
	var fp := float(P["eq"]) <= 0.0
	var fb := float(B["eq"]) <= 0.0
	for pair in [[P, fp], [B, fb]]:
		if pair[1]:
			var X: Dictionary = pair[0]
			X["fallen"] = true
			var F := Vector3(sin(float(X["yaw"])), 0, cos(float(X["yaw"])))
			var Rt := Vector3(-F.z, 0, F.x)
			X["fall"] = {"t": 0.0, "side": 1.0 if Rt.z * float(X["z"]) > 0.0 else -1.0, "fw": float(X["spd"]) * 0.25, "p0": (X["model"] as Node3D).global_position}
	if fp or fb:
		get_tree().create_timer(0.7).timeout.connect(func():
			if finished:
				return
			_msg("¡AMBOS AL SUELO!" if fp and fb else ("¡RIVAL DERRIBADO!" if fb else "¡DERRIBADO!"), "", 2.2, Color("ffd34d") if fb and not fp else Color("ff7b6b")))
	_ch_bar.size.x = 0.0


func _res(A: Dictionary, T: Dictionary, r: String) -> Dictionary:
	if r == "fallo":
		return {"pts": 0, "dmg": 0.0, "txt": "FALLO"}
	if float(A["lower"]) < 0.6:
		return {"pts": 0, "dmg": 5.0, "txt": "LANZA ALTA"}
	if T["parry"]:
		return {"pts": 0, "dmg": 0.0, "txt": "¡DESVIADA!", "defl": true}
	var z := r
	var tsh = T["shH"]
	if z == "yelmo" and tsh != null and bool(tsh) and randf() < 0.55:
		z = "escudo"
	if z == "costado" and tsh != null and not bool(tsh):
		z = "escudo"
	if z == "costado" and float(A["spd"]) < 8.5:
		return {"pts": 0, "dmg": 7.0, "txt": "ROCE"}
	var pts := 1
	var dmg := 24.0
	var txt := "COSTADO"
	if z == "yelmo":
		pts = 2
		dmg = 44.0
		txt = "¡YELMO!"
	elif z == "escudo":
		dmg = 27.0
		txt = "ESCUDO"
	var tg := int(A["tgt"])
	if (tg == 0 and z == "yelmo") or (tg == 1 and z == "escudo"):
		dmg *= 1.25
	if tg < 0:
		dmg *= 0.6
	if tsh == null:
		dmg *= 1.4
	dmg *= 0.3 + 0.95 * minf(1.1, pow(float(A["spd"]) / 13.0, 2))
	if T["block"]:
		dmg *= 0.6
	return {"pts": pts, "dmg": dmg, "txt": txt + "  ·  BLOQUEADO" if T["block"] else txt}


func _next() -> void:
	if ph in ["gr", "grEnd", "end"]:
		return
	if P["fallen"] and B["fallen"]:
		_gr_start()
		return
	if B["fallen"]:
		_finish(true, "DERRIBO")
		return
	if P["fallen"]:
		_finish(false, "DERRIBO")
		return
	if pass_n >= 3 and int(P["pts"]) != int(B["pts"]):
		_finish(int(P["pts"]) > int(B["pts"]), "PUNTOS")
		return
	_pass(false)


func _finish(win: bool, how: String) -> void:
	if finished:
		return
	finished = true
	ph = "end"
	if win:
		Game.cfg["jsW"] = int(Game.cfg.get("jsW", 0)) + 1
		Game.save_cfg()
	Sfx.play("wave" if win else "die")
	var tw := create_tween()
	tw.tween_interval(1.4)
	tw.tween_callback(func():
		var lab := "DERRIBOS" if how == "CAIDOS" else "PASADAS"
		var val := ("%d : %d" % [int(gr.get("a", 0)), int(gr.get("b", 0))]) if how == "CAIDOS" else str(mini(pass_n, 9))
		game.joust_over(win, lab, val, how, "%d : %d" % [int(P["pts"]), int(B["pts"])]))


# ------------------------------------------------------------------
# Los caidos: forcejeo en el suelo si ambos caen (jsGrStart)
# ------------------------------------------------------------------

func _gr_start() -> void:
	ph = "gr"
	slow = 1.0
	gr = {"cx": 0.0, "cz": 6.5, "bar": 0.0, "cur": 0.0, "dir": 1.0, "zc": randf_range(0.25, 0.75), "zw": 0.2, "spd": 0.9, "a": 0, "b": 0, "st": "lock", "t": 0.0, "fallT": 0.0, "loser": null}
	for X in [P, B]:
		X["fall"] = {}
		X["fallen"] = false
		(X["lance"] as Node3D).visible = false
		(X["shield"] as Node3D).visible = false
		(X["horse"] as Node3D).visible = false
		var m: CharacterModel = X["model"]
		m.rotation = Vector3.ZERO
		if m.player:
			m.player.play("idle", 0.2)
	P["yaw"] = -PI / 2
	B["yaw"] = PI / 2
	_lbl_pass.text = "LOS CAÍDOS"
	_msg("LOS CAÍDOS", "Tres derribos y el otro se rinde", 2.6, Color("ffd34d"))
	Sfx.play("wave")
	_gr_zone()


func _gr_zone() -> void:
	gr["zc"] = randf_range(0.15 + float(gr["zw"]) / 2.0, 0.85 - float(gr["zw"]) / 2.0)


func _grab() -> void:
	if gr.is_empty() or str(gr["st"]) != "lock" or float(gr["t"]) < 0.4:
		return
	var inz := absf(float(gr["cur"]) - float(gr["zc"])) < float(gr["zw"]) / 2.0
	if inz:
		gr["bar"] = float(gr["bar"]) + 24.0
		Sfx.play("hit", -6.0)
		_gr_z.color = Color(1, 0.83, 0.3, 0.9)
		_gr_zone()
	else:
		gr["bar"] = float(gr["bar"]) - 10.0
		_gr_z.color = Color(1, 0.35, 0.35, 0.8)
	gr["bar"] = clampf(float(gr["bar"]), -100.0, 100.0)
	get_tree().create_timer(0.16).timeout.connect(func(): _gr_z.color = Color(0.47, 0.78, 0.47, 0.75))


func _gr_tick(dt: float) -> void:
	var G := gr
	G["t"] = float(G["t"]) + dt
	if str(G["st"]) == "lock":
		G["cur"] = float(G["cur"]) + float(G["dir"]) * float(G["spd"]) * dt
		if float(G["cur"]) > 1.0:
			G["cur"] = 1.0
			G["dir"] = -1.0
		if float(G["cur"]) < 0.0:
			G["cur"] = 0.0
			G["dir"] = 1.0
		if float(G["t"]) > 0.4:
			var ai := (10.0 + int(G["b"]) * 3 + int(G["a"]) * 4) * (6.0 if randf() < 0.04 else 1.0) * (float(B["skill"]) + 0.3)
			G["bar"] = float(G["bar"]) - ai * dt
		if float(G["bar"]) >= 100.0 or float(G["bar"]) <= -100.0:
			var pw := float(G["bar"]) > 0.0
			G["st"] = "down"
			G["fallT"] = 0.0
			G["loser"] = B if pw else P
			if pw:
				G["a"] = int(G["a"]) + 1
			else:
				G["b"] = int(G["b"]) + 1
			Sfx.play("hit_lanza")
			game.shake(0.35)
			_msg("¡DERRIBO!" if pw else "¡TE DERRIBAN!", "%d : %d" % [int(G["a"]), int(G["b"])], 1.6, Color("ffd34d") if pw else Color("ff7b6b"))
	elif str(G["st"]) == "down":
		G["fallT"] = float(G["fallT"]) + dt
		if float(G["fallT"]) > 1.8:
			if int(G["a"]) >= 3 or int(G["b"]) >= 3:
				G["st"] = "end"
				ph = "grEnd"
				var w := int(G["a"]) >= 3
				_msg("¡EL RIVAL SE RINDE!" if w else "TE RINDES", "%d : %d" % [int(G["a"]), int(G["b"])], 2.4, Color("ffd34d") if w else Color("ff7b6b"))
				get_tree().create_timer(1.8).timeout.connect(func(): _finish(w, "CAIDOS"))
			else:
				G["st"] = "lock"
				G["t"] = 0.0
				G["bar"] = 0.0
				G["spd"] = float(G["spd"]) + 0.25
				G["zw"] = maxf(0.11, float(G["zw"]) - 0.025)
				G["loser"] = null
				_gr_zone()
	var ofs := -float(G["bar"]) * 0.0035
	for X in [P, B]:
		var m: CharacterModel = X["model"]
		var x0: float = float(G["cx"]) + (0.42 if X == P else -0.42) + ofs
		var root: Node3D = X["root"]
		root.global_position = Vector3(0, 0, 0)
		root.rotation = Vector3.ZERO
		var down: bool = G["loser"] != null and is_same(G["loser"], X)
		m.global_position = Vector3(x0, 0, float(G["cz"]))
		m.rotation = Vector3(-minf(1.0, float(G["fallT"]) / 0.8) * PI * 0.5 if down else 0.0, float(X["yaw"]), 0)
		if m.player and m.player.current_animation != "idle":
			m.player.play("idle", 0.2)
	if _grbox:
		_gr_c.position.x = float(G["cur"]) * 420.0 - 2.0
		_gr_z.position.x = (float(G["zc"]) - float(G["zw"]) / 2.0) * 420.0
		_gr_z.size.x = float(G["zw"]) * 420.0
		_gr_p.size.x = (float(G["bar"]) + 100.0) / 200.0 * 420.0
		_gr_a.text = str(int(G["a"]))
		_gr_b.text = str(int(G["b"]))


# ------------------------------------------------------------------
# Caballos, jinetes, lanza y escudo en cada cuadro
# ------------------------------------------------------------------

func _place(X: Dictionary, dt: float) -> void:
	var root: Node3D = X["root"]
	root.position = Vector3(float(X["x"]), 0, float(X["z"]))
	root.rotation.y = float(X["yaw"])
	var ap: AnimationPlayer = X["hap"]
	if ap:
		var s := float(X["spd"])
		var want := "c_Sprint" if s > 9.0 else ("c_Canter" if s > 2.0 else "c_Walk")
		var T: Dictionary = X["turn"]
		if not T.is_empty() and float(T["t"]) < 2.4:
			var dy := float(T["dir"]) * float(X["side"])
			var tn := "c_Turn_Left" if dy > 0.0 else "c_Turn_Right"
			if ap.has_animation(tn):
				want = tn
		if ap.has_animation(want) and ap.current_animation != want:
			ap.play(want, 0.3)
		ap.speed_scale = clampf(s / 8.0, 0.4, 1.4) * slow
	X["jolt"] = float(X["jolt"]) * exp(-dt * 4.0)
	var m: CharacterModel = X["model"]
	var F := Vector3(sin(float(X["yaw"])), 0, cos(float(X["yaw"])))
	var Rt := Vector3(-F.z, 0, F.x)
	if X["fallen"] and not (X["fall"] as Dictionary).is_empty():
		var f: Dictionary = X["fall"]
		f["t"] = float(f["t"]) + dt
		var k := minf(1.0, float(f["t"]) / 0.95)
		var p0: Vector3 = f["p0"]
		var pos := p0 + F * float(f["fw"]) * k + Rt * float(f["side"]) * 1.1 * k
		pos.y = lerpf(p0.y, 0.0, k * k)
		m.global_position = pos
		m.rotation.x = -minf(1.0, float(f["t"]) / 0.8) * PI * 0.5
		(X["lance"] as Node3D).visible = false
		(X["shield"] as Node3D).visible = false
		return
	m.rotation.x = -float(X["jolt"]) * 0.6
	m.position = Vector3(0, float(X["saddle_y"]) - 0.98, 0.0)
	if X == B:
		var swo := float(B.get("swo", 0.0))
		m.position.x += swo
	# Lanza en la mano derecha, de arriba hacia el blanco al bajarla (jsGear)
	var gp := _bone_pos(X, "RightHand")
	var O := P if X == B else B
	var from: Vector3 = game.cam.global_position if X == P else _head(X)
	var tg := _targets(O, from)
	var bob: Vector2 = X["bob"]
	var aimw: Vector3 = (tg["c"] as Vector3) + (tg["L"] as Vector3) * (float(X["au"]) + bob.x) + Vector3.UP * (float(X["av"]) + bob.y)
	X["aimW"] = aimw
	var dir: Vector3
	if X["lance_dir"] != null:
		dir = X["lance_dir"]
	else:
		var up := (F * 0.45 + Vector3.UP * 0.9 - Rt * 0.08).normalized()
		var aim := (aimw - gp).normalized()
		dir = up.lerp(aim, float(X["lower"])).normalized()
	var l: Node3D = X["lance"]
	l.visible = true
	l.global_transform = Transform3D(Basis.looking_at(-dir, Vector3.UP), gp)
	# Escudo en el antebrazo izquierdo
	var la := _bone_pos(X, "LeftForeArm").lerp(_bone_pos(X, "LeftHand"), 0.45)
	var sp := la - Rt * 0.11 + Vector3.UP * 0.04
	var sh: Node3D = X["shield"]
	sh.visible = true
	sh.global_position = sp
	sh.look_at(sp - Rt + F * 0.35, Vector3.UP)


## Camara (jsCam): acercamiento la primera vez, detras del jinete,
## giro alrededor del choque y vista lateral al pasar.
func _camera(dt: float) -> void:
	var c: Camera3D = game.cam
	var F := Vector3(sin(float(P["yaw"])), 0, cos(float(P["yaw"])))
	var Rt := Vector3(-F.z, 0, F.x)
	var U := Vector3.UP
	var p: Vector3
	var l: Vector3
	var S := (P["root"] as Node3D).global_position + Vector3(0, float(P["saddle_y"]) + 0.2, 0)
	if ph == "gr" or ph == "grEnd":
		p = Vector3(float(gr["cx"]), 2.1, float(gr["cz"]) + 4.5)
		l = Vector3(float(gr["cx"]), 1.05, float(gr["cz"]))
	elif ph == "ready" and pass_n == 1 and t < 1.6:
		var k := t / 1.6
		p = Vector3(JS_X0 - 6 - k * 4, 2.4 + k * 0.4, -JS_Z - 7 + k * 2)
		l = Vector3(JS_X0 - 1, 1.7, -JS_Z)
	else:
		var gap := (float(P["x"]) - float(B["x"])) * int(P["side"])
		var near := 0.0 if ph == "after" or P["fallen"] else clampf((42.0 - gap) / 30.0, 0.0, 1.0)
		if ph == "imp":
			var cb := _chest(B).lerp(S + Vector3(0, 0.5, 0), 0.5)
			var sd := signf(float(P["z"])) if float(P["z"]) != 0.0 else -1.0
			var a := -0.5 + after * 0.5
			p = cb + Vector3(sin(a) * 3.4, 0.35 + after * 0.15, -cos(a) * 3.4 * sd)
			l = cb
		elif ph == "after" and after < 0.9:
			var mid := Vector3((float(P["x"]) + float(B["x"])) / 2.0, 1.7, 0)
			p = mid + Vector3(0, 1.3, -8.0 * (signf(float(P["z"])) if float(P["z"]) != 0.0 else -1.0))
			l = mid
		else:
			p = S + F * (-5.4 + near * 1.6) + U * (1.35 - near * 0.15) + Rt * (1.3 - near * 0.2)
			var ahead := S + F * 22.0 - Rt * 2.2 - U * 0.6
			l = ahead.lerp(_chest(B), near * 0.85) if near > 0.0 else ahead
	var k2 := 1.0 - exp(-dt * (10.0 if ph == "imp" else (3.5 if ph == "after" else 6.0)))
	cam_p = cam_p.lerp(p, k2)
	cam_l = cam_l.lerp(l, k2)
	if ph == "ready" and t < 0.05:
		cam_p = p
		cam_l = l
	c.global_position = cam_p
	if cam_p.distance_to(cam_l) > 0.01:
		c.look_at(cam_l, Vector3.UP)
	c.fov = 60.0
	# Reticula: donde apunta tu lanza (jsRet), verde con la lanza baja
	var aim: Vector3 = P.get("aimW", Vector3.ZERO)
	_show_ret = ph in ["charge", "inst"] and (float(P["x"]) - float(B["x"])) * int(P["side"]) < 40.0 and P.has("aimW") and not c.is_position_behind(aim)
	if _show_ret:
		_ret_pos = c.unproject_position(aim)
	_ret_lo = float(P["lower"]) > 0.6
	_ret_fat = float(P["fatM"]) > 1.3


# ------------------------------------------------------------------
# Interfaz
# ------------------------------------------------------------------

func _build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.ui.add_child(hud)
	# Como #jsHud de la web: marcador arriba y tres barras abajo
	_lbl_pass = _jlbl(13, 5, false, 0.85)
	hud.add_child(_lbl_pass)
	_lbl_sc = _jlbl(30, 6, true, 1.0)
	hud.add_child(_lbl_sc)
	_eq_a = _bar("EQUILIBRIO", Color("1d3a86"), Color("6f9cff"), 240.0, HORIZONTAL_ALIGNMENT_LEFT)
	_eq_b = _bar("RIVAL", Color("8e1c1a"), Color("e0574f"), 240.0, HORIZONTAL_ALIGNMENT_RIGHT)
	_imp = _bar("ÍMPETU", Color("c9a24a"), Color("ffe08a"), 300.0, HORIZONTAL_ALIGNMENT_CENTER)
	_lbl_msg = UIStyle.label("", 54, UIStyle.TEXT, UIStyle.title_font())
	_lbl_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_lbl_msg.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	_lbl_msg.add_theme_constant_override("outline_size", 10)
	hud.add_child(_lbl_msg)
	_lbl_sub = UIStyle.label("", 17, UIStyle.GOLD, UIStyle.head_font())
	_lbl_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(_lbl_sub)
	_lbl_rate = UIStyle.label("", 26, UIStyle.TEXT, UIStyle.title_font())
	_lbl_rate.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(_lbl_rate)
	_ring = Control.new()
	_ring.draw.connect(func():
		var a := 0.35 + _beat_ph * 0.65
		_ring.draw_arc(Vector2.ZERO, 30.0 * (1.0 + (1.0 - _beat_ph) * 1.6), 0, TAU, 48, Color(1, 0.83, 0.3, a), 3.0)
		_ring.draw_arc(Vector2.ZERO, 30.0, 0, TAU, 48, Color(1, 1, 1, 0.8), 2.0))
	hud.add_child(_ring)
	_ret = Control.new()
	_ret.draw.connect(func():
		var rc := Color("8dffa8") if _ret_lo else Color("ffe08a")
		if _ret_fat:
			rc = Color("ff7b6b")
		_ret.draw_arc(Vector2.ZERO, 16, 0, TAU, 40, Color(rc.r, rc.g, rc.b, 0.35), 6.0)
		_ret.draw_arc(Vector2.ZERO, 16, 0, TAU, 40, rc, 2.0)
		_ret.draw_circle(Vector2.ZERO, 2.5, Color.WHITE))
	hud.add_child(_ret)
	# Opciones de la pasada (#jsCh): dos grupos, blanco y escudo
	_choices = HBoxContainer.new()
	_choices.add_theme_constant_override("separation", 14)
	_ch_cards = []
	for g in [[0, 1], [2, 3]]:
		var grp := HBoxContainer.new()
		grp.add_theme_constant_override("separation", 10)
		for i in g:
			var c := _card(i)
			grp.add_child(c)
			_ch_cards.append(c)
		if g[0] == 2:
			var sep := ColorRect.new()
			sep.color = Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, 0.25)
			sep.custom_minimum_size = Vector2(1, 0)
			_choices.add_child(sep)
		_choices.add_child(grp)
	hud.add_child(_choices)
	_ch_bar = ColorRect.new()
	_ch_bar.color = Color("ffe08a")
	hud.add_child(_ch_bar)
	_tip = WUI.lbl("1 2 BLANCO   ·   3 4 ESCUDO   ·   W AL RITMO   ·   MOUSE APUNTA   ·   MANTÉN CLIC: BAJAR LANZA   ·   CLIC DERECHO: ESCUDO AL CHOQUE", 12, JS_TXT, WUI.inter(false), 2)
	_tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	_tip.add_theme_constant_override("shadow_outline_size", 4)
	hud.add_child(_tip)
	# Forcejeo (#jsGr)
	_grbox = Control.new()
	_grbox.size = Vector2(420, 120)
	_grbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gb := Panel.new()
	var gsb := StyleBoxFlat.new()
	gsb.bg_color = Color(0, 0, 0, 0.6)
	gsb.border_color = Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, 0.4)
	gsb.set_border_width_all(1)
	gsb.set_corner_radius_all(11)
	gb.add_theme_stylebox_override("panel", gsb)
	gb.size = Vector2(420, 22)
	_grbox.add_child(gb)
	_gr_z = ColorRect.new()
	_gr_z.color = Color(0.47, 0.78, 0.47, 0.75)
	_gr_z.position = Vector2(0, 2)
	_gr_z.size = Vector2(80, 18)
	gb.add_child(_gr_z)
	_gr_c = ColorRect.new()
	_gr_c.color = Color.WHITE
	_gr_c.position = Vector2(0, -5)
	_gr_c.size = Vector2(4, 32)
	gb.add_child(_gr_c)
	var gpb := _bar_fill(Color("8e1c1a"), Color("e0574f"), 420.0)
	gpb.position = Vector2(0, 32)
	_grbox.add_child(gpb)
	_gr_p = _bar_fill(Color("1d3a86"), Color("6f9cff"), 420.0)
	_gr_p.position = Vector2(0, 32)
	_grbox.add_child(_gr_p)
	var gk := WUI.lbl("ESPACIO", 12, Color("ffe08a"), WUI.inter(true), 3)
	gk.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gk.position = Vector2(0, 50)
	gk.size = Vector2(420, 16)
	_grbox.add_child(gk)
	_gr_a = WUI.lbl("0", 28, Color("6f9cff"), WUI.cinzel(true), 0)
	_gr_a.position = Vector2(150, 72)
	_grbox.add_child(_gr_a)
	_gr_b = WUI.lbl("0", 28, Color("e0574f"), WUI.cinzel(true), 0)
	_gr_b.position = Vector2(250, 72)
	_grbox.add_child(_gr_b)
	hud.add_child(_grbox)
	_fade_rect = ColorRect.new()
	_fade_rect.color = Color.BLACK
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_rect.modulate.a = 0.0
	hud.add_child(_fade_rect)


func _bar_fill(c0: Color, c1: Color, w: float) -> TextureRect:
	var g := Gradient.new()
	g.set_color(0, c0)
	g.set_color(1, c1)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 4
	var f := TextureRect.new()
	f.texture = gt
	f.stretch_mode = TextureRect.STRETCH_SCALE
	f.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	f.size = Vector2(w, 10)
	return f


## Tarjeta de opcion (.jc): numero, nombre y detalle
func _card(i: int) -> Control:
	var p := Panel.new()
	p.custom_minimum_size = Vector2(150, 92)
	p.set_meta("i", i)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.03, 0.024, 0.72)
	sb.border_color = Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	p.add_theme_stylebox_override("panel", sb)
	p.set_meta("sb", sb)
	var v := VBoxContainer.new()
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4)
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	p.add_child(v)
	for row in [[str(i + 1), 20, Color("ffe08a"), WUI.inter(true), 0], [OPT[i][0], 12, JS_TXT, WUI.cinzel(false), 2], [OPT[i][1], 9, Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, 0.7), WUI.inter(false), 1]]:
		var l := WUI.lbl(row[0], row[1], row[2], row[3], row[4])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(134, 0)
		v.add_child(l)
	p.pivot_offset = Vector2(75, 46)
	return p


func _card_on(c: Control, on: bool) -> void:
	var sb: StyleBoxFlat = c.get_meta("sb")
	sb.border_color = Color("ffe08a") if on else Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, 0.35)
	sb.bg_color = Color(0.35, 0.26, 0.08, 0.8) if on else Color(0.04, 0.03, 0.024, 0.72)
	c.scale = Vector2.ONE * (1.08 if on else 1.0)


const JS_TXT := Color("f3e6c4")


func _jlbl(sz: int, sp: int, bold: bool, a: float) -> Label:
	var l := WUI.lbl("", sz, Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, a), WUI.cinzel(bold), sp)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.add_theme_constant_override("shadow_outline_size", 3)
	return l


## Barra .jeq / #jsImp de la web: titulo de 11 px y barra de 8 px redondeada
func _bar(title: String, c0: Color, c1: Color, w: float, al: int) -> Control:
	var box := Control.new()
	box.size = Vector2(w, 34)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(box)
	var t := WUI.lbl(title, 11, JS_TXT, WUI.cinzel(false), 4)
	t.horizontal_alignment = al
	t.size = Vector2(w, 16)
	t.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	t.add_theme_constant_override("shadow_outline_size", 3)
	box.add_child(t)
	var bg := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.border_color = Color(JS_TXT.r, JS_TXT.g, JS_TXT.b, 0.35)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	bg.add_theme_stylebox_override("panel", sb)
	bg.position = Vector2(0, 22)
	bg.size = Vector2(w, 10)
	bg.clip_contents = true
	box.add_child(bg)
	var g := Gradient.new()
	g.set_color(0, c0)
	g.set_color(1, c1)
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.width = 64
	gt.height = 4
	var fill := TextureRect.new()
	fill.texture = gt
	fill.stretch_mode = TextureRect.STRETCH_SCALE
	fill.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fill.position = Vector2(1, 1)
	fill.size = Vector2(w - 2, 8)
	fill.set_meta("w", w - 2)
	bg.add_child(fill)
	box.set_meta("fill", fill)
	return box


func _set_bar(b: Control, k: float) -> void:
	var f: TextureRect = b.get_meta("fill")
	f.size.x = float(f.get_meta("w")) * clampf(k, 0.0, 1.0)


func _ui() -> void:
	var vs := hud.get_viewport_rect().size
	_lbl_sc.text = "%d : %d" % [int(P["pts"]), int(B["pts"])]
	_lbl_pass.size = Vector2(400, 18)
	_lbl_pass.position = Vector2((vs.x - 400) * 0.5, 34)
	_lbl_sc.size = Vector2(400, 40)
	_lbl_sc.position = Vector2((vs.x - 400) * 0.5, 52)
	_eq_a.position = Vector2(34, vs.y - 34 - 32)
	_set_bar(_eq_a, float(P["eq"]) / 100.0)
	_eq_b.position = Vector2(vs.x - 34 - 240, vs.y - 34 - 32)
	_set_bar(_eq_b, float(B["eq"]) / 100.0)
	_imp.position = Vector2((vs.x - 300) * 0.5, vs.y - 34 - 32)
	_set_bar(_imp, float(P["imp"]) / 100.0)
	_lbl_msg.size = Vector2(vs.x, 70)
	_lbl_msg.position = Vector2(0, vs.y * 0.24)
	_lbl_sub.size = Vector2(vs.x, 24)
	_lbl_sub.position = Vector2(0, vs.y * 0.24 + 74)
	_lbl_rate.size = Vector2(vs.x, 30)
	_lbl_rate.position = Vector2(0, vs.y - 120)
	_ring.visible = ph == "charge"
	_ring.position = Vector2(vs.x * 0.5, vs.y - 152)
	_ring.queue_redraw()
	_ret.visible = _show_ret
	_ret.position = _ret_pos
	_ret.queue_redraw()
	_choices.visible = ph == "ready"
	_choices.reset_size()
	_choices.position = Vector2((vs.x - _choices.size.x) * 0.5, vs.y - 120 - _choices.size.y)
	_ch_bar.visible = ph == "ready"
	_ch_bar.size.y = 4
	_ch_bar.position = Vector2(_choices.position.x, vs.y - 120 + 8)
	_ch_bar.size.x = minf(_ch_bar.size.x, _choices.size.x)
	_tip.size = Vector2(vs.x, 20)
	_tip.position = Vector2(0, 96)
	_imp.visible = ph in ["charge", "ready"]
	_grbox.visible = ph == "gr"
	_grbox.position = Vector2((vs.x - 420) * 0.5, vs.y - 60 - 110)
	for b in [_eq_a, _eq_b]:
		b.visible = not ph in ["gr", "grEnd"]


func cleanup() -> void:
	if hud:
		hud.queue_free()
	queue_free()
