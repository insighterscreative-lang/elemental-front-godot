extends Node3D
var C: Combate2
var tt := 0.0
var ids: Array = []
var k := 0
var t0 := 1.0
var shots := [0.35, 0.6, 1.0, 1.6]
var si := 0
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.45, 0.5, 0.58); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(70, 70); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.52, 0.47, 0.4); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	var a := OS.get_cmdline_user_args()
	ids = a.slice(1)
	C.start(null, a[0], "fuego", "practica", "normal")
	C.cuenta = 0.0
	C.EN[0].bot = false
	C.EN[0].pasivo = true
func _process(_dt):
	var dt := 1.0 / 30.0
	if C == null or C.P == null or tt > 90.0:
		get_tree().quit()
		return
	tt += dt
	C.tick(dt)
	var P = C.P
	var E = C.EN[0]
	if k >= ids.size():
		get_tree().quit()
		return
	if tt >= t0 and si == 0 and not has_meta("lanz"):
		set_meta("lanz", true)
		P.position = Vector3(0, 0, 0); P.yaw = 0.0; P.vel = Vector3.ZERO; P.st = "idle"; P.st_t = 0.0
		E.position = Vector3(0, 0, 5.5); E.hp = 450; E.st = "idle"; E.vel = Vector3.ZERO
		P.kit["Q"] = ids[k]; P.cds["Q"] = 0.0; P.en = 100.0
		if ids[k] == "C":
			P.cds["C"] = 0.0
			C.habs.activar_c(P)
		elif ids[k] == "A":
			C.atacar(P)
		else:
			C.habs.habilidad(P, "Q")
		C.cam.global_position = Vector3(5.5, 2.6, -3.5)
	if has_meta("lanz"):
		C.cam.global_position = Vector3(5.5, 2.6, -3.5)
		C.cam.look_at(Vector3(0, 1.0, 2.8), Vector3.UP)
		if si < shots.size() and tt >= t0 + shots[si]:
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png("/tmp/hb_%d_%d.png" % [k, si])
			si += 1
		if si >= shots.size():
			remove_meta("lanz"); si = 0; k += 1; t0 = tt + 1.5
