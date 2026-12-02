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


func start(g) -> void:
	game = g
	P = _rider(1, game.player.el, Color8(0x1d, 0x3a, 0x86), false)
	B = _rider(-1, "luz", Color8(0x8e, 0x1c, 0x1a), true)
	B["skill"] = randf_range(0.62, 0.8)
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
	m.setup("race_soldado" if rival else ("rayog" if el == "rayo" else el))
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
func _sit(m: CharacterModel) -> void:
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


func _aim(sk: Skeleton3D, b: int, child: int, dir: Vector3) -> void:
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
	X["spd"] = 0.0
	X["imp"] = 15.0
	X["lower"] = 0.0
	X["au"] = 0.0
	X["av"] = -0.05
	X["jolt"] = 0.0
	X["ch"] = -1
	X["fallen"] = false
	(X["lance_front"] as Node3D).visible = true
	if not first:
		X["eq"] = minf(100.0, float(X["eq"]) + 30.0)
	X["q"] = 0.6 if X == P else float(X.get("skill", 0.7))


func _pass(first: bool) -> void:
	pass_n += 1
	_reset(P, first)
	_reset(B, first)
	if first:
		P["eq"] = 100.0
		B["eq"] = 100.0
		P["pts"] = 0
		B["pts"] = 0
	ph = "ready"
	t = 0.0
	slow = 1.0
	cdk = -1
	nb = -1
	scored = {}
	ch_t = 0.0
	after = 0.0
	_lbl_pass.text = ("PASADA %d DE 3" % pass_n) if pass_n <= 3 else "DESEMPATE"
	_msg("PASADA %d" % pass_n if pass_n <= 3 else "PASADA DE DESEMPATE", "W al ritmo   Mouse apunta   1 2 3 postura", 2.4)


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
	if e is InputEventKey and e.pressed and not e.echo:
		var k := (e as InputEventKey).physical_keycode
		if ph == "charge" and (k == Game.key_for("up") or k == KEY_UP):
			_beat_press()
		if ph == "inst" and int(P["ch"]) < 0:
			var idx := [KEY_1, KEY_2, KEY_3].find(k)
			if idx < 0:
				idx = [KEY_KP_1, KEY_KP_2, KEY_KP_3].find(k)
			if idx >= 0:
				_choose(idx)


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
	P["ch"] = i
	(P["hist"] as Array).append(i)
	for c in _choices.get_child_count():
		(_choices.get_child(c) as Control).modulate = Color(1, 1, 1, 1.0 if c == i else 0.4)
	Sfx.play("pick")


func _ai_choose() -> void:
	var h: Array = P["hist"]
	var i := randi() % 3
	if h.size() > 0 and randf() < 0.45:
		var c := [0, 0, 0]
		for x in h:
			c[x] += 1
		var fav := c.find(c.max())
		i = [1, 2, 0][fav]
	B["ch"] = i


# ------------------------------------------------------------------
# Cada cuadro
# ------------------------------------------------------------------

func tick(rdt: float) -> void:
	if finished:
		return
	t += rdt
	_msg_t -= rdt
	_rate_t -= rdt
	_lbl_msg.modulate.a = clampf(_msg_t / 0.4, 0.0, 1.0)
	_lbl_sub.modulate.a = _lbl_msg.modulate.a
	_lbl_rate.modulate.a = clampf(_rate_t / 0.3, 0.0, 1.0)
	var dt := rdt * slow
	if ph == "ready":
		var k := int(floor((t - 1.4) / 0.75))
		if t > 1.4 and k != cdk and k < 3:
			cdk = k
			_msg(str(3 - k), "", 0.7)
			Sfx.play("pick")
		if t > 1.4 + 2.25:
			ph = "charge"
			t0 = t
			_msg("CARGA", "", 1.1, Color("ffd34d"))
			Sfx.play("wave")
	if ph in ["charge", "inst", "imp", "after"]:
		if ph == "charge":
			var tb := t - t0
			var n := int(floor(tb / JS_BEAT))
			if n != nb:
				nb = n
				if n >= 2 and not scored.has(n - 1):
					P["imp"] = maxf(0.0, float(P["imp"]) - 4.0)
					P["q"] = float(P["q"]) * 0.9
				if randf() < float(B["skill"]):
					B["imp"] = minf(100.0, float(B["imp"]) + randf_range(7, 13))
				else:
					B["imp"] = maxf(0.0, float(B["imp"]) - 4.0)
			_beat_ph = fmod(tb, JS_BEAT) / JS_BEAT
			P["imp"] = maxf(0.0, float(P["imp"]) - rdt * 1.5)
			B["imp"] = maxf(0.0, float(B["imp"]) - rdt * 1.2)
		for X in [P, B]:
			var tgt: float
			if X["fallen"]:
				tgt = maxf(0.0, float(X["spd"]) - 3.0)
			elif ph == "after":
				tgt = maxf(2.0, float(X["spd"]) - 4.0 * dt)
			else:
				tgt = 2.5 + 10.5 * float(X["imp"]) / 100.0
			if ph == "after":
				X["spd"] = maxf(1.5, float(X["spd"]) - dt * 5.0)
			else:
				X["spd"] = float(X["spd"]) + (tgt - float(X["spd"])) * minf(1.0, dt * 1.1)
			X["x"] = float(X["x"]) - int(X["side"]) * float(X["spd"]) * dt
		var gap := float(P["x"]) - float(B["x"])
		bt += dt
		var amp := func(X): return 0.05 + 0.24 * (1.0 - float(X["q"])) + 0.035 * float(X["spd"]) / 13.0
		P["bob"] = Vector2(sin(bt * 2.9 + 1) * amp.call(P) + sin(bt * 11.0) * amp.call(P) * 0.25, sin(bt * 3.7) * amp.call(P) * 0.8)
		B["bob"] = Vector2(sin(bt * 3.1 + 2) * amp.call(B), sin(bt * 4.1 + 1) * amp.call(B) * 0.8)
		if gap < 40.0 and ph != "after":
			var s := 0.0024 * float(Game.cfg.get("sens", 1.0)) * 0.5
			P["au"] = clampf(float(P["au"]) + _look.x * s, -1.0, 1.0)
			P["av"] = clampf(float(P["av"]) - _look.y * s, -0.9, 0.9)
			_ai_aim()
		if ph == "charge" and gap < 6.8:
			ph = "inst"
			ch_t = 0.0
			slow = 0.16
			_ai_choose()
			for c in _choices.get_child_count():
				(_choices.get_child(c) as Control).modulate = Color(1, 1, 1, 1)
		if ph == "inst":
			ch_t += rdt
			_ch_bar.size.x = 360.0 * maxf(0.0, 1.0 - ch_t / 1.5)
			if ch_t > 1.5 and slow > 0.4:
				slow = 0.4
		if ph == "inst" and gap <= 2.35:
			_impact()
		if ph == "imp":
			after += rdt
			slow = minf(1.0, 0.25 + after * 0.6)
			if after > 1.2:
				ph = "after"
				after = 0.0
		if ph == "after":
			after += rdt
			slow = 1.0
			if after > 2.3:
				_next()
	_look = Vector2.ZERO
	for X in [P, B]:
		_place(X, dt)
	_camera(rdt)
	_ui()


func _ai_aim() -> void:
	var go_helm := randf() < 0.3 + (int(P["pts"]) - int(B["pts"])) * 0.1
	var tgt := Vector2(0.0, 0.55) if go_helm else Vector2(-0.38 * int(P["side"]), 0.1)
	var er := (1.0 - float(B["skill"])) * 0.5
	B["au"] = float(B["au"]) + (tgt.x + randf_range(-er, er) - float(B["au"])) * 0.08
	B["av"] = float(B["av"]) + (tgt.y + randf_range(-er, er) - float(B["av"])) * 0.08


## Donde pega la lanza (jsResolve): yelmo, escudo, costado o fallo.
func _resolve(A: Dictionary, T: Dictionary) -> String:
	var x := float(A["au"]) + (A["bob"] as Vector2).x
	var y := float(A["av"]) + (A["bob"] as Vector2).y
	var hu := 0.0
	var hv := 0.55
	var su := -0.38 * int(T["side"]) * (1 if A == P else -1)
	var sv := 0.1
	if (x - hu) * (x - hu) + (y - hv) * (y - hv) < 0.16 * 0.16:
		return "yelmo"
	if pow((x - su) / 0.3, 2) + pow((y - sv) / 0.36, 2) < 1.0:
		return "escudo"
	if absf(x) < 0.3 and y > -0.55 and y < 0.32:
		return "costado"
	return "fallo"


func _impact() -> void:
	ph = "imp"
	after = 0.0
	slow = 0.25
	if int(B["ch"]) < 0:
		_ai_choose()
	var pc := int(P["ch"])
	var bc := int(B["ch"])
	var rP := _resolve(P, B)
	var rB := _resolve(B, P)
	var a := _res(P, rP, pc, bc)
	var b := _res(B, rB, bc, pc)
	if a.get("defl", false):
		P["eq"] = float(P["eq"]) - 15.0
	if b.get("defl", false):
		B["eq"] = float(B["eq"]) - 15.0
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
			Fx.burst(game, (X["root"] as Node3D).global_position + Vector3(0, 2.4, 0), Color8(0xd9, 0xc2, 0x9a), 34, 9.0, 0.9, 0.2)
	var big := int(a["pts"]) + int(b["pts"]) >= 2 or float(P["eq"]) <= 0.0 or float(B["eq"]) <= 0.0
	Sfx.play("hit_lanza_h" if big else "hit_lanza")
	game.shake(0.5 if big else 0.3)
	var chs := "  %s contra %s" % [CH[pc] if pc >= 0 else "SIN POSTURA", CH[bc]]
	_msg(str(a["txt"]) + (" +%d" % int(a["pts"]) if int(a["pts"]) > 0 else ""), "RIVAL: " + str(b["txt"]) + (" +%d" % int(b["pts"]) if int(b["pts"]) > 0 else "") + chs, 2.4, Color("ffd34d") if int(a["pts"]) > 0 else Color("e8e2d0"))
	if float(P["eq"]) <= 0.0:
		P["fallen"] = true
	if float(B["eq"]) <= 0.0:
		B["fallen"] = true


func _res(A: Dictionary, r: String, ac: int, tc: int) -> Dictionary:
	if tc == 2 and ac == 1 and r != "fallo":
		return {"pts": 0, "dmg": 0.0, "txt": "DESVIADA", "defl": true}
	var pts := 0
	var dmg := 0.0
	var txt := "FALLO"
	if r == "yelmo":
		pts = 2
		dmg = 42.0
		txt = "YELMO"
	elif r == "escudo":
		pts = 1
		dmg = 26.0
		txt = "ESCUDO"
	elif r == "costado":
		pts = 1
		dmg = 22.0
		txt = "COSTADO"
	var strike := 0.85 if ac == 0 else (1.3 if ac == 1 else ((1.0 if tc == 1 else 0.7) if ac == 2 else 1.0))
	var recv := 0.62 if tc == 0 else (1.25 if tc == 1 else 1.0)
	dmg *= (0.55 + 0.8 * float(A["imp"]) / 100.0) * strike * recv
	if _win(ac, tc):
		dmg *= 1.25
	if _win(tc, ac):
		dmg *= 0.75
	return {"pts": pts, "dmg": dmg, "txt": txt}


func _win(a: int, b: int) -> bool:
	return a >= 0 and b >= 0 and ((a == 1 and b == 0) or (a == 2 and b == 1) or (a == 0 and b == 2))


func _next() -> void:
	if P["fallen"] or B["fallen"]:
		_finish(not P["fallen"] or (P["fallen"] and B["fallen"] and int(P["pts"]) >= int(B["pts"])), "DERRIBO")
		return
	if pass_n >= 3 and int(P["pts"]) != int(B["pts"]):
		_finish(int(P["pts"]) > int(B["pts"]), "PUNTOS")
		return
	if pass_n >= 5:
		_finish(float(P["eq"]) >= float(B["eq"]), "EQUILIBRIO")
		return
	# Cambian de lado como en la web
	P["side"] = -int(P["side"])
	B["side"] = -int(B["side"])
	P["yaw"] = -PI / 2 if int(P["side"]) == 1 else PI / 2
	B["yaw"] = -PI / 2 if int(B["side"]) == 1 else PI / 2
	_pass(false)


func _finish(win: bool, how: String) -> void:
	finished = true
	_msg("VICTORIA" if win else "DERROTA", "%s   %d : %d" % [how, int(P["pts"]), int(B["pts"])], 4.0, Color("ffd34d") if win else Color("ff7b6b"))
	Sfx.play("wave" if win else "die")
	var tw := create_tween()
	tw.tween_interval(4.0)
	tw.tween_callback(func(): game.end_joust())


func _place(X: Dictionary, dt: float) -> void:
	var root: Node3D = X["root"]
	root.position = Vector3(float(X["x"]), 0, float(X["z"]))
	root.rotation.y = float(X["yaw"])
	var ap: AnimationPlayer = X["hap"]
	if ap:
		var s := float(X["spd"])
		var want := "c_Sprint" if s > 9.0 else ("c_Canter" if s > 2.0 else "c_Walk")
		if ap.has_animation(want) and ap.current_animation != want:
			ap.play(want, 0.3)
		ap.speed_scale = clampf(s / 8.0, 0.4, 1.4) * slow
	X["jolt"] = float(X["jolt"]) * exp(-dt * 4.0)
	var m: CharacterModel = X["model"]
	if X["fallen"]:
		X["fall_t"] = float(X["fall_t"]) + dt
		var k := minf(1.0, float(X["fall_t"]) * 1.6)
		m.rotation.x = -k * 1.4
		m.position.y = lerpf(float(X["saddle_y"]) - 0.95, -0.6, k)
		(X["lance"] as Node3D).visible = false
	else:
		m.rotation.x = -float(X["jolt"]) * 0.6
		var l: Node3D = X["lance"]
		var lw: float = float(X["lower"])
		var gap := float(P["x"]) - float(B["x"])
		X["lower"] = lw + ((clampf((55.0 - gap) / 22.0, 0.0, 1.0) if gap < 55.0 and ph != "after" else 0.0) - lw) * minf(1.0, dt * 3.0)
		var bob: Vector2 = X["bob"]
		l.rotation = Vector3(-0.9 * (1.0 - float(X["lower"])) - (float(X["av"]) + bob.y) * 0.25 * float(X["lower"]), -(float(X["au"]) + bob.x) * 0.25 * float(X["lower"]) + 0.12 * int(X["side"]), 0)


func _camera(_dt: float) -> void:
	var c: Camera3D = game.cam
	var root: Node3D = P["root"]
	var f := Vector3(sin(float(P["yaw"])), 0, cos(float(P["yaw"])))
	var r := Vector3(-f.z, 0, f.x)
	var pos := root.global_position - f * 5.5 + Vector3(0, 3.6, 0) + r * 1.2
	c.global_position = c.global_position.lerp(pos, 0.25)
	var target := root.global_position + f * 18.0 + Vector3(0, 1.8, 0)
	c.look_at(target, Vector3.UP)
	c.fov = 60.0
	# Retícula: hacia donde apunta la lanza
	var bro: Node3D = B["root"]
	var center := bro.global_position + Vector3(0, float(B["saddle_y"]) + 0.5, 0)
	var dl := (center - root.global_position)
	dl.y = 0
	dl = dl.normalized()
	var L := Vector3(-dl.z, 0, dl.x)
	var bob: Vector2 = P["bob"]
	var aim := center + L * (float(P["au"]) + bob.x) + Vector3.UP * (float(P["av"]) + bob.y)
	_show_ret = ph in ["charge", "inst"] and float(P["x"]) - float(B["x"]) < 40.0 and not c.is_position_behind(aim)
	if _show_ret:
		_ret_pos = c.unproject_position(aim)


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
		_ret.draw_arc(Vector2.ZERO, 14, 0, TAU, 32, Color(1, 0.9, 0.5, 0.9), 2.0)
		_ret.draw_circle(Vector2.ZERO, 2.5, Color(1, 0.9, 0.5)))
	hud.add_child(_ret)
	_choices = HBoxContainer.new()
	_choices.add_theme_constant_override("separation", 10)
	for i in 3:
		var b := UIStyle.tile("%d  %s" % [i + 1, CH[i]], UIStyle.GOLD, Vector2(180, 48), 13)
		b.toggle_mode = false
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_choices.add_child(b)
	hud.add_child(_choices)
	_ch_bar = ColorRect.new()
	_ch_bar.color = Color("ffd34d")
	hud.add_child(_ch_bar)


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
	_choices.visible = ph == "inst"
	_choices.reset_size()
	_choices.position = Vector2((vs.x - _choices.size.x) * 0.5, vs.y - 120 - _choices.size.y)
	_ch_bar.visible = ph == "inst"
	_ch_bar.size.y = 4
	_ch_bar.position = Vector2((vs.x - 360) * 0.5, vs.y - 92)


func cleanup() -> void:
	if hud:
		hud.queue_free()
	queue_free()
