class_name C2UBase
extends C2HC
## Marco de las definitivas cinemáticas del prototipo: ultCine, una, plano, filtros de pantalla, cuadro de impacto

const BASE_F := "brightness(.78) saturate(.85) hue-rotate(-8deg)"
var U = null
var _filtro_capa: CanvasLayer
var _filtro: ColorRect
var _blanco: ColorRect


func _capa() -> void:
	if _filtro_capa != null and is_instance_valid(_filtro_capa):
		return
	_filtro_capa = CanvasLayer.new()
	_filtro_capa.layer = 0
	C.add_child(_filtro_capa)
	_filtro = ColorRect.new()
	_filtro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_filtro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mt := ShaderMaterial.new()
	mt.shader = shader("filtro", SH_FILTRO)
	_filtro.material = mt
	_filtro.visible = false
	_filtro_capa.add_child(_filtro)
	_blanco = ColorRect.new()
	_blanco.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blanco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blanco.color = Color(1, 1, 1, 0)
	_filtro_capa.add_child(_blanco)


## filtro CSS de pantalla: "brightness(.7) saturate(.6) contrast(1.15) sepia(.2) hue-rotate(20deg)"
func filtroC(s: String) -> void:
	_capa()
	var p := {"br": 1.0, "sat": 1.0, "con": 1.0, "sep": 0.0, "gray": 0.0, "inv": 0.0, "hue": 0.0}
	var re := RegEx.new()
	re.compile("([a-z-]+)\\(([-0-9.]+)(deg)?\\)")
	for m in re.search_all(s):
		var v := float(m.get_string(2))
		match m.get_string(1):
			"brightness":
				p["br"] = v
			"saturate":
				p["sat"] = v
			"contrast":
				p["con"] = v
			"sepia":
				p["sep"] = v
			"grayscale":
				p["gray"] = v
			"invert":
				p["inv"] = v
			"hue-rotate":
				p["hue"] = deg_to_rad(v)
	var mt: ShaderMaterial = _filtro.material
	for k in p:
		mt.set_shader_parameter(k, p[k])
	_filtro.visible = s.strip_edges() != ""


func blanco(a: float) -> void:
	_capa()
	_blanco.color = Color(1, 1, 1, a)


func una(u: Dictionary, k: String, t: float, fn: Callable) -> void:
	if u["t"] >= t and not u["hechos"].has(k):
		u["hechos"][k] = true
		fn.call()


func plano(u: Dictionary, f, adelante: float, lado: float, alto: float, mira: Vector3, corte := false) -> void:
	var fw: Vector3 = f.fwd()
	var sd := Vector3(-fw.z, 0, fw.x)
	u["cam"] = {"p": sety(f.position + fw * adelante + sd * lado, f.position.y + alto), "m": mira}
	if corte:
		u["cut"] = true


func cam(u: Dictionary, p: Vector3, m: Vector3, corte := false) -> void:
	u["cam"] = {"p": p, "m": m}
	if corte:
		u["cut"] = true


func cuadroImpacto(u: Dictionary) -> void:
	blanco(1.0)
	u["flash"] = 0.05
	u["inv"] = 0.14


func efectosUlt(u: Dictionary, base := BASE_F) -> void:
	if u.get("flash", 0.0) > 0.0:
		u["flash"] -= u["rdt"]
		if u["flash"] <= 0.0:
			blanco(0.0)
			filtroC("grayscale(1) contrast(4) invert(1)")
	elif u.get("inv", 0.0) > 0.0:
		u["inv"] -= u["rdt"]
		if u["inv"] <= 0.0:
			filtroC(u.get("baseF", base))
	if u.get("hs", 0.0) > 0.0:
		u["hs"] -= u["rdt"]
		u["k"] = 0.04
		if u["hs"] <= 0.0:
			u["k"] = u.get("kb", 1.0)


func golpeUlt(_c, x, d: float, _o := {}) -> void:
	if x == null or x.dead:
		return
	var k: float = C.ultis.BAL_ULT.get(U["id"], 1.0) * (0.7 if U["red"] else 1.0) if U != null else 1.0
	var dd: float = d * KG * 1.6 * Combate2.ULT_DANO * k * (U["C"].k_ab if U != null and U.get("C") != null else 1.0)
	x.hp -= dd * x.k_def
	x.t_combate = C.t_now
	ult_area(U["C"] if U != null else _c, x, dd)
	C.revisar_muerte(x)


func esquivoUlt(x) -> bool:
	return x != null and (x.dash != null or x.inv > 0.0 or x.manten != null or C.t_now - x.ult_esq < 0.6)


func ultCine(f, x, nom: String, dur: float, guion: Callable):
	if x != null and sx_on(x, "ctierra") and f.el in ["aire", "rayo", "tierra"]:
		C.tag(x, "INMUNE", Color("d8c0a0"))
		if x.jug or f.jug:
			C.evento("LA MOLE DE PIEDRA RESISTE LA ULTI", Color("d8c0a0"), 1.2)
		C.shake(0.3)
		return null
	if x != null and (x.inv > 0.0 or x.dash != null) and not x.dead:
		C.tag(x, "ESQUIVÓ LA ULTI")
		if x.jug or f.jug:
			C.evento("¡ESQUIVÓ LA ULTI!", Color.WHITE, 1.0)
		return null
	var red: bool = x != null and x.st in ["stun", "broken", "parried"]
	U = {"C": f, "x": x, "t": 0.0, "dur": dur, "guion": guion, "k": 1.0, "cam": null, "hechos": {}, "sk": 0.0, "red": red, "rdt": 0.016, "extras": [], "id": "%s:%s" % [f.el, f.kit.get("R", "g:2:0")]}
	if f.ult_win != null:
		f.ult_win["hit"] = true
	f.inv = 99.0
	f.atk = null
	f.st = "cast"
	f.st_t = 99.0
	if f.manten != null:
		soltar_manten(f, false)
	if x != null:
		x.inv = 0.0
		x.atk = null
		x.guard = false
		x.st = "stun"
		x.st_t = 99.0
		x.dash = null
		if x.manten != null:
			soltar_manten(x, false)
	C.turno = null
	C.evento(nom, cc(COLS[f.el]), 1.6)
	if C.game != null and C.game.get("hud") != null:
		C.game.hud.visible = false
	return U


func paso_ult(dt: float) -> void:
	var u: Dictionary = U
	u["rdt"] = dt
	dt *= u["k"]
	u["t"] += dt
	u["guion"].call(u, dt)
	if U == null:
		return
	for e in u["extras"]:
		if is_instance_valid(e):
			if e is C2Modelo:
				e.avanzar(dt)
			else:
				e.rotation = Vector3(0, e.yaw, 0)
				e.m.avanzar(dt)
	for f in [u["C"], u["x"]]:
		if f != null and is_instance_valid(f):
			f.rotation = Vector3(0, f.yaw, 0)
			f.m.avanzar(dt)
			if f.paral > C.t_now:
				f.m.position.x = (randf() - 0.5) * 0.025
			elif absf(f.m.rotation.x) < 0.001:
				f.m.position.x = 0.0
	if u.has("post"):
		u["post"].call(u, dt)
	tick(dt)
	tick_sx(u["C"], dt)
	if u["x"] != null:
		tick_sx(u["x"], dt)
	var cm = u["cam"]
	if cm != null:
		var cut: bool = u.get("cut", false)
		C.cam.global_position = C.cam.global_position.lerp(cm["p"], 1.0 if cut else minf(1.0, u["rdt"] * 7))
		if C.cam_mira == null:
			C.cam_mira = cm["m"]
		C.cam_mira = (C.cam_mira as Vector3).lerp(cm["m"], 1.0 if cut else minf(1.0, u["rdt"] * 12))
		u["cut"] = false
		if C.cam.global_position.distance_to(C.cam_mira) > 0.01:
			C.cam.look_at(C.cam_mira, JY)
	u["sk"] = maxf(0.0, u["sk"] - dt * 2)
	if u["sk"] > 0:
		C.cam.global_position += Vector3((randf() - 0.5) * u["sk"] * 0.4, (randf() - 0.5) * u["sk"] * 0.4, 0)
	if u["t"] >= u["dur"]:
		fin_ult()


func fin_ult() -> void:
	var u: Dictionary = U
	U = null
	var f = u["C"]
	var x = u["x"]
	f.inv = 0.4
	f.st = "idle"
	f.st_t = 0.0
	f.position.y = maxf(0.0, f.position.y)
	f.m.visible = true
	f.paral = 0.0
	blanco(0.0)
	if x != null and not x.dead:
		x.inv = 0.0
		if x.st == "stun" and x.st_t > 50:
			x.st = "idle"
			x.st_t = 0.0
		x.m.visible = true
	if u.has("fin"):
		u["fin"].call()
	filtroC("")
	if C.game != null and C.game.get("hud") != null:
		C.game.hud.visible = true


## al lanzar la R, efectos de carga como el prototipo
func carga_ult(f) -> void:
	var el: String = f.el
	if el != "aire":
		nube(manoP(f), COLS[el], 18, {"sp": 2, "T": 0.4, "s": 0.2})
	if el == "aire":
		remolinoHebras(sety(f.position, f.position.y + 0.1), 1.2, {"n": 18, "y0": 0, "alto": 0.4, "sube": 2.6, "arc": 5, "T": 0.6, "w": 0.014, "op": 0.55})
		polvo(sety(f.position, 0.05), 10, {"r": 0.9, "sp": 3, "s": 1, "T": 1, "op": 0.3})
	elif el == "rayo":
		electroCuerpo(f, 14)
		for i in 8:
			var a := i / 8.0 * 6.28
			arcoSuelo(f.position, Vector3(cos(a), 0, sin(a)), 1.6)
	elif el == "tierra":
		escombros(f.position, 12, {"sp": 3, "up": 4})
		polvo(sety(f.position, 0.05), 12, {"r": 0.9, "sp": 3, "s": 1, "T": 1.1, "op": 0.34})
		C.shake(0.2)
	elif el == "oscuridad":
		humoN(sety(f.position, f.position.y + 0.6), 0x12061e, 16, {"r": 0.7, "sp": 1.5, "s": 0.7, "s1": 1.8, "T": 1, "op": 0.6})
	else:
		var col := 0xff8a30 if el == "fuego" else 0xfff3c8
		for i in 14:
			var a := randf() * 6.28
			var r := 0.3 + randf() * 0.5
			hebra(curvaRafaga(f.position + Vector3(cos(a) * r, 0.1, sin(a) * r), Vector3(cos(a) * 0.25, 1, sin(a) * 0.25).normalized(), 1.6 + randf(), {"bend": 0.3}), {"w": 0.016, "T": 0.45, "len": 0.5, "op": 0.8, "col": col})
		if el == "fuego":
			humoN(sety(f.position, 1), 0x2a1a14, 8, {"r": 0.6, "sp": 1.5, "s": 0.6, "s1": 1.6, "T": 1, "op": 0.45})


func dir_sd(f, x) -> Array:
	var dir: Vector3 = sety(x.position - f.position, 0).normalized()
	return [dir, Vector3(-dir.z, 0, dir.x)]


func hc(f, dy := 0.0) -> Vector3:
	var c := ctr(f)
	c.y += dy
	return c
