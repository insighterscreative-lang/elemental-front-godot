extends Node3D
var C: Combate2
var tt := 0.0
var n := 0
var T := [6.0, 10.0, 16.0, 24.0, 34.0, 46.0]
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.6, 0.6, 0.7); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(70, 70); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.42, 0.36, 0.3); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	var args := OS.get_cmdline_user_args()
	var ar := OS.get_cmdline_user_args()
	Game.sel_fac = ar[1] if ar.size() > 1 else "horda"
	C.start(null, ar[0] if ar.size() > 0 else "aire", "", ar[2] if ar.size() > 2 else "oleadas", "normal")
	C.P.bot = true
	C.P.hp_max = 4000.0
	C.P.hp = 4000.0
func _process(dt):
	tt += dt
	C.tick(1.0 / 30.0)
	if n < T.size() and tt > T[n]:
		_shot(n); n += 1
	if int(tt * 30) % 150 == 0:
		print("t=", snappedf(tt, 0.1), " ola=", C.ol.wave, " est=", C.ol.estado, " EN=", C.EN.size(), " vivos=", C.ol.vivos(), " cola=", C.ol.cola.size(), " hpP=", int(C.P.hp), " hpE=", C.EN.map(func(e): return int(e.hp)), " st=", C.P.st, " g=", C.P.guard, " atk=", C.P.atk != null)
	if tt > 60.0 or C.fin:
		print("FIN ola=", C.ol.wave, " hpP=", C.P.hp, " fin=", C.fin)
		get_tree().quit()
func _shot(k):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/c2o_%d.png" % k)
