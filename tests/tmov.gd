extends Node3D
## Video de las animaciones de movimiento del jugador (C2)
const CL := [["Aire_M_Reposo", "Reposo"], ["reposo_Aire", "Reposo 2"], ["Aire_M_Caminar", "Caminar"], ["Aire_M_Correr", "Correr"], ["Aire_M_Arrancada", "Arrancada"], ["Aire_M_Adelante", "Guardia adelante"], ["Aire_M_Atras", "Guardia atras"], ["Aire_M_Izq", "Guardia izquierda"], ["Aire_M_Der", "Guardia derecha"], ["Aire_M_Guardia", "Guardia quieto"], ["Aire_M_GuardiaF", "Guardia F"], ["Aire_M_EsquiveIzq", "Esquive izquierda"], ["Aire_M_EsquiveDer", "Esquive derecha"], ["Aire_M_SaltoInicio", "Salto inicio"], ["Aire_M_SaltoAire", "Salto en el aire"], ["Aire_M_SaltoAtras", "Salto atras"], ["Aire_M_Caida", "Caida"], ["Aire_M_Aereo1", "Aereo 1"], ["Aire_M_Aereo2", "Aereo 2"], ["L_reposo", "L reposo"], ["L_Caminar", "L caminar"], ["L_Correr", "L correr"], ["L_Adelante", "L adelante"], ["L_Atras", "L atras"], ["L_Izq", "L izquierda"], ["L_Der", "L derecha"], ["L_Guardia", "L guardia"], ["L_Impulso", "L impulso"], ["L_SaltoV", "L salto vertical"], ["L_Vuelo", "L vuelo"], ["L_Aterrizaje", "L aterrizaje"], ["L_Toque", "L toque"]]
var m: C2Modelo
var ci := 0
var nf := 0
var fi := 0
var lab: Label
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.17, 0.19, 0.23); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); sun.light_energy = 1.3; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(14, 14)
	if OS.get_environment("NOFL") == "": fl.mesh = pm
	var fmt := StandardMaterial3D.new(); fmt.albedo_color = Color(0.3, 0.32, 0.3); fl.material_override = fmt; add_child(fl)
	printerr("A"); m = C2Modelo.new(); add_child(m); printerr("B"); m.setup("rayo"); printerr("C")
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 32.0
	c.position = Vector3(3.2, 2.0, 4.6)
	if OS.get_environment("CAMP") != "":
		var v := OS.get_environment("CAMP").split(",")
		c.position = Vector3(float(v[0]), float(v[1]), float(v[2]))
	c.look_at(Vector3(0, 1.0, 0))
func _process(_dt):
	if ci >= CL.size():
		get_tree().quit(); return
	var n: String = CL[ci][0]
	if nf == 0 and OS.get_environment("SOLO") != "" and not (n in OS.get_environment("SOLO").split(",")):
		ci += 1; return
	if nf == 0:
		if not m.has(n):
			ci += 1; return
		m.play(n, 0.1, 1.0, true)
		var L := m.largo()
		nf = int(maxf(2.5, L * 2.0) * 30.0) if n in C2Modelo.LOOPS else int((L + 0.5) * 30.0)
		var fo := FileAccess.open("/tmp/vid/seg.txt", FileAccess.READ_WRITE if FileAccess.file_exists("/tmp/vid/seg.txt") else FileAccess.WRITE)
		fo.seek_end()
		fo.store_line("%d|%d|%s" % [fi, nf, CL[ci][1]])
		fo.close()
	if fi < 3: printerr("D", fi)
	if OS.get_environment("NOAV") == "": m.avanzar(1.0 / 30.0)
	m.position = Vector3.ZERO
	if fi < 3: printerr("E", fi)
	await RenderingServer.frame_post_draw
	if fi < 3: printerr("F", fi)
	get_viewport().get_texture().get_image().save_jpg("/tmp/vid/f_%05d.jpg" % fi, 0.85)
	fi += 1
	nf -= 1
	if nf <= 0:
		ci += 1
