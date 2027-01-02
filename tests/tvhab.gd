extends Node3D
## Video de todas las habilidades de un elemento (Q, E, F, especial C y definitivas R)
var C: Combate2
var lista: Array = []
var k := -1
var t := 0.0
var dur := 0.0
var fi := 0
var es_ult := false
var el := "tierra"


func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.42, 0.48, 0.56); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(80, 80); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.5, 0.46, 0.4); fl.material_override = mt; add_child(fl)
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		el = a[0]
	C = Combate2.new(); add_child(C)
	C.start(null, el, "fuego", "practica", "normal")
	C.cuenta = 0.0
	C.EN[0].bot = false
	C.EN[0].pasivo = true
	for key in ["Q", "E", "F"]:
		for id in C2Habs.TECLAS[el][key]:
			lista.append(["H", key, id])
	lista.append(["C", "C", "C"])
	for j in 4:
		lista.append(["R", "R", j])
	DirAccess.make_dir_recursive_absolute("/tmp/th")
	FileAccess.open("/tmp/th/seg.txt", FileAccess.WRITE).close()


func _sig() -> void:
	k += 1
	if k >= lista.size():
		get_tree().quit()
		return
	var P = C.P
	var E = C.EN[0]
	P.position = Vector3.ZERO; P.yaw = 0.0; P.vel = Vector3.ZERO; P.vy = 0.0; P.st = "idle"; P.st_t = 0.0; P.atk = null; P.dash = null
	P.hp = P.hp_max; P.en = 100.0
	E.position = Vector3(0, 0, 5.0); E.hp = E.hp_max; E.st = "idle"; E.vel = Vector3.ZERO; E.vy = 0.0; E.yaw = PI
	for kk in ["Q", "E", "F", "C"]:
		if P.cds.has(kk):
			P.cds[kk] = 0.0
	var it: Array = lista[k]
	if OS.get_environment("SOLO") != "" and not (str(k) in OS.get_environment("SOLO").split(",")):
		_sig()
		return
	var nombre := ""
	es_ult = false
	dur = 3.6
	match it[0]:
		"H":
			P.kit[it[1]] = it[2]
			nombre = C.habs.nombre(el, str(it[2]))
			C.habs.habilidad(P, it[1])
		"C":
			nombre = "Especial (C)"
			C.habs.activar_c(P)
			dur = 4.5
		"R":
			es_ult = true
			nombre = C.ultis.nombre(el, "g:2:%d" % int(it[2]))
			P.kit["R"] = "g:2:%d" % int(it[2])
			P.cds["R"] = 0.0
			C.ultis.ulti(P)
			dur = 14.0
	var fo := FileAccess.open("/tmp/th/seg.txt", FileAccess.READ_WRITE)
	fo.seek_end()
	fo.store_line("%d|%s|%s" % [fi, it[1], nombre])
	fo.close()
	t = 0.0


func _process(_dt):
	var dt := 1.0 / 30.0
	if k < 0:
		t += dt
		C.tick(dt)
		if t > 0.6:
			_sig()
		return
	C.tick(dt)
	t += dt
	if C.hud:
		C.hud.visible = false
	if not (es_ult and C.ultis.activo()):
		if OS.get_environment("CERCA") != "":
			C.cam.global_position = Vector3(1.3, 1.4, 2.0)
			C.cam.look_at(Vector3(0, 1.0, 0), Vector3.UP)
		else:
			C.cam.global_position = Vector3(4.6, 2.5, -1.6)
			C.cam.look_at(Vector3(0, 0.9, 2.2), Vector3.UP)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/th/f_%05d.jpg" % fi, 0.85)
	fi += 1
	var fin := t >= dur
	if es_ult:
		fin = (not C.ultis.activo() and t > 3.0) or t > 16.0
	if fin:
		for i in 20:
			C.tick(dt)
		_sig()
