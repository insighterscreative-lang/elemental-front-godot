extends "res://tests/prop_dash_luz.gd"
## Dash mantenido de luz: patines de luz que imprimen un riel de cristal, anclas al frenar y peldanos en el aire.
var patines: Array = []  # [izq, der]
var activo := false
var dir_mov := Vector3(0, 0, 1)
var riel_t := 0.0


func _ready():
	super._ready()
	P.m.crear_patinaje()
	carpeta = "/tmp/pt"
	demos = [
		["PATINES DE LUZ", 2.4, _deslizar],
		["PATINES DE LUZ  cambio de dirección", 2.6, _cambio],
		["PATINES DE LUZ  zancada en el aire", 2.4, _aire],
		["PATINES DE LUZ  de cerca", 2.4, _cerca],
	]
	_prep()


# ---------------- piezas ----------------
func crear_patines() -> void:
	quitar_patines()
	for i in 2:
		var b := solida(g_rombo(0.55, 0.075, 0.02, 0.55), 1.0)
		brillo(b, 0.9, 1.8)
		patines.append(b)
		aparecer(b, 0.08)
	activo = true


func quitar_patines() -> void:
	for b in patines:
		H.quitar(b)
	patines.clear()
	activo = false


func pie(i: int) -> Vector3:
	return H.hueso(P, "LeftFoot" if i == 0 else "RightFoot")


## los patines siguen las botas y van imprimiendo el riel delante de los pies
func _tick_patines(dt: float) -> void:
	if not activo:
		return
	riel_t += dt
	for i in patines.size():
		var b: MeshInstance3D = patines[i]
		if not is_instance_valid(b):
			continue
		var fp := pie(i)
		var q := Vector3(fp.x, maxf(fp.y - 0.085, 0.015), fp.z) + dir_mov * 0.05
		b.global_position = q
		b.look_at(q + dir_mov, Vector3.UP, true)
		if riel_t > 0.016 and q.y < 0.2:
			var r := solida(caja(Vector3(0.045, 0.008, 0.16)), 0.95)
			var rp := q + dir_mov * 0.32
			r.global_position = Vector3(rp.x, 0.006, rp.z)
			r.look_at(r.global_position + dir_mov, Vector3.UP)
			H.fx_t(0.55, func(u, _dt):
				H.op(r, 0.8 * (1.0 - u)), func(): H.quitar(r))
	if riel_t > 0.016:
		riel_t = 0.0


## las hojas se clavan como anclas y se astillan con un chasquido
func anclar() -> void:
	for b in patines:
		if not is_instance_valid(b):
			continue
		var p: Vector3 = b.global_position
		H.fx_t(0.08, func(u, _dt):
			if is_instance_valid(b):
				b.global_position = p + Vector3(0, -0.06 * u, 0)
				b.rotation.x = lerpf(b.rotation.x, 0.7, u), func():
			H.spr(Vector3(p.x, 0.05, p.z), 0xfff4d0, 0.4, {"T": 0.18, "s1": 0.8})
			romper(b, 9, 0.04))
	patines.clear()
	activo = false


func deslizar(t0: float, dir: Vector3, dist: float, T: float) -> void:
	H.later(t0, func():
		dir_mov = dir.normalized()
		P.yaw = atan2(dir_mov.x, dir_mov.z)
		if P.m.cur != "Patin_Luz":
			P.play("Patin_Luz", 0.12, 1.0, true)
		var a: Vector3 = P.position
		H.fx_t(T, func(u, _dt):
			var k := 1.0 - pow(1.0 - u, 1.6)
			P.position = a + dir_mov * dist * k))


func cam_sigue() -> void:
	E.position = Vector3(-15, 0, 0)
	cam_fn = func(_tt: float):
		var c: Vector3 = P.position
		C.cam.global_position = Vector3(c.x + 3.4, 1.35, c.z + 0.3)
		C.cam.look_at(Vector3(c.x, 0.8, c.z + 0.4), Vector3.UP)


func _process(dt):
	_tick_patines(paso)
	super._process(dt)


# ---------------- demos ----------------
func _deslizar() -> void:
	cam_sigue()
	crear_patines()
	deslizar(0.15, Vector3(0, 0, 1), 8.0, 1.3)
	H.later(1.45, anclar)
	H.later(1.55, func(): P.play("Aire_M_Guardia", 0.15))


func _cambio() -> void:
	E.position = Vector3(-15, 0, 0)
	cam_fn = func(_tt: float):
		C.cam.global_position = Vector3(4.6, 2.6, 1.8)
		C.cam.look_at(Vector3(0, 0.6, 2.0), Vector3.UP)
	crear_patines()
	deslizar(0.12, Vector3(0, 0, 1), 4.0, 0.55)
	H.later(0.68, func():
		anclar()
		crear_patines())
	deslizar(0.78, Vector3(-0.8, 0, -0.5), 3.2, 0.5)
	H.later(1.3, func():
		anclar()
		crear_patines())
	deslizar(1.4, Vector3(0.2, 0, 1), 3.0, 0.45)
	H.later(1.88, anclar)
	H.later(1.95, func(): P.play("Aire_M_Guardia", 0.15))


func _aire() -> void:
	cam_sigue()
	crear_patines()
	dir_mov = Vector3(0, 0, 1)
	P.play("Aire_M_SaltoInicio", 0.05, 1.2, true)
	var a: Vector3 = P.position
	var tt := {"t": 0.0, "paso": 0}
	H.fx_t(1.3, func(_u, dt):
		tt["t"] += dt
		var t: float = tt["t"]
		var y := 0.0
		if t < 0.3:
			y = 0.0
		elif t < 0.6:
			y = lerpf(0.0, 0.8, (t - 0.3) / 0.3)
		elif t < 0.9:
			y = lerpf(0.8, 1.5, (t - 0.6) / 0.3)
		else:
			y = lerpf(1.5, 0.0, pow((t - 0.9) / 0.4, 1.6))
		P.position = a + Vector3(0, y, 5.5 * clampf(t / 1.3, 0.0, 1.0))
		# en cada zancada en el vacio los patines se moldean en un peldano inclinado
		for j in 2:
			var tj := 0.3 + j * 0.3
			if tt["paso"] == j and t >= tj:
				tt["paso"] = j + 1
				P.play("Aire_M_Aereo1" if j == 0 else "Aire_M_Aereo2", 0.05, 1.3, true)
				var fp := pie(j % 2)
				var st := solida(g_hex(0.2, 0.03), 0.9)
				st.global_position = fp + Vector3(0, -0.1, 0.05)
				st.rotation.x = -0.35
				brillo(st, 0.8, 2.0)
				aparecer(st, 0.05)
				H.spr(fp, 0xfff4d0, 0.5, {"T": 0.2, "s1": 0.9})
				H.later(0.3, func(): romper(st, 8, 0.05))
		, func():
		P.position = a + Vector3(0, 0, 5.5))
	H.later(1.25, func():
		P.play("Patin_Luz", 0.08, 1.0, true)
		anclar())
	H.later(1.5, func(): P.play("Aire_M_Guardia", 0.15))


func _cerca() -> void:
	E.position = Vector3(-15, 0, 0)
	cam_fn = func(_tt: float):
		var c: Vector3 = P.position
		C.cam.global_position = c + Vector3(1.5, 0.9, 2.1)
		C.cam.look_at(c + Vector3(0, 0.55, 0.2), Vector3.UP)
	crear_patines()
	deslizar(0.2, Vector3(0, 0, 1), 6.0, 1.4)
	H.later(1.6, anclar)
	H.later(1.7, func(): P.play("Aire_M_Guardia", 0.15))
