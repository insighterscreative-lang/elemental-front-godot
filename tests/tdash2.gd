extends Node3D
## Video del dash nuevo: tocar = voltereta (todos), mantener = dash del elemento y su modo; luz mantenido = patines
var C: Combate2
var pasos: Array = []
var k := -1
var t := 0.0
var fi := 0
var el := ""


func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.42, 0.48, 0.56); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(120, 120); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.5, 0.46, 0.4); fl.material_override = mt; add_child(fl)
	pasos = [["luz", "TOCAR: VOLTERETA", "toca"], ["fuego", "TOCAR: VOLTERETA", "toca"], ["fuego", "MANTENER: DASH DE FUEGO Y VUELO", "mant"],
		["luz", "MANTENER: PATINES DE LUZ", "mant"], ["rayo", "MANTENER: DASH DE RAYO Y CARRERA", "mant"]]
	DirAccess.make_dir_recursive_absolute("/tmp/td")
	FileAccess.open("/tmp/td/seg.txt", FileAccess.WRITE).close()
	_sig()


func _sig() -> void:
	k += 1
	if k >= pasos.size():
		get_tree().quit()
		return
	if C != null:
		C.queue_free()
	var p: Array = pasos[k]
	C = Combate2.new(); add_child(C)
	C.start(null, p[0], "fuego", "practica", "normal")
	C.cuenta = 0.0
	C.EN[0].bot = false
	C.EN[0].pasivo = true
	C.EN[0].position = Vector3(-20, 0, 0)
	C.P.position = Vector3.ZERO
	C.P.yaw = 0.0
	var fo := FileAccess.open("/tmp/td/seg.txt", FileAccess.READ_WRITE)
	fo.seek_end()
	fo.store_line("%d|%s|%s" % [fi, p[0].to_upper(), p[1]])
	fo.close()
	t = -0.5


func _process(_dt):
	if C == null or C.P == null or k >= pasos.size():
		return
	var dt := 1.0 / 60.0
	var p: Array = pasos[k]
	var P = C.P
	var t0 := t
	t += dt
	if t0 < 0.0 and t >= 0.0:
		P.yaw = 0.0
		if p[2] == "toca":
			C.dashear(P, Vector3(0, 0, 1), false, true)
		else:
			if P.el != "luz":
				C.dashear(P, Vector3(0, 0, 1), false, false)
			P.shift_t = 0.0
	if p[2] == "mant" and P.manten == null and t > 0.0 and t < 1.4 and P.dash == null and not P.has_meta("solto"):
		C.habs.iniciar_manten(P)
	if p[2] == "mant" and P.manten != null and t >= 1.6:
		C.habs.soltar_manten(P, true)
		P.set_meta("solto", true)
	C.tick(dt)
	if C.hud:
		C.hud.visible = false
	var c: Vector3 = P.position
	C.cam.global_position = Vector3(c.x + 3.6, 1.5, c.z + 0.6)
	C.cam.look_at(Vector3(c.x, 0.9, c.z + 0.6), Vector3.UP)
	if t > 0.0 or t0 > -0.2:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_jpg("/tmp/td/f_%05d.jpg" % fi, 0.85)
		fi += 1
	if t > (1.2 if p[2] == "toca" else 2.3):
		_sig()
