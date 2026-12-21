extends Node3D
var C: Combate2
var tt := 0.0
var n := 0
var T := [3.0, 4.5, 6.0, 7.5, 9.0, 10.5, 12.0, 13.5]
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.6, 0.6, 0.7); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); l.shadow_enabled = true; add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(70, 70); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.42, 0.36, 0.3); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	var args := OS.get_cmdline_user_args()
	var ar := OS.get_cmdline_user_args()
	C.start(null, ar[0] if ar.size() > 0 else "aire", ar[1] if ar.size() > 1 else "fuego", "duelo", "normal")
	C.P.bot = true
	C.cuenta = 0.5
	for x in [C.P, C.EN[0]]:
		x.cds["C"] = 0.0
		x.cds["R"] = 0.0
		x.ult_c = 100.0
func _process(dt):
	tt += dt
	C.tick(1.0 / 30.0)
	if n < T.size() and tt > T[n]:
		_shot(n); n += 1
	if tt > 30.0:
		print("FIN hpP=", C.P.hp, " hpE=", C.EN[0].hp, " stP=", C.P.st, " stE=", C.EN[0].st, " t=", C.t_now)
		get_tree().quit()
func _shot(k):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/c2d_%d.png" % k)
