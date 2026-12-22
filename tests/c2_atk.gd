extends Node3D
# capturas de cerca durante ataques (bot contra bot)
var C: Combate2
var tt := 0.0
var n := 0
var last := -9.0
var cam: Camera3D
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.6, 0.6, 0.7); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(200, 200); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.42, 0.36, 0.3); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	var ar := OS.get_cmdline_user_args()
	C.start(null, ar[0] if ar.size() > 0 else "aire", ar[1] if ar.size() > 1 else "fuego", "duelo", "normal")
	C.P.bot = true
	C.cuenta = 0.3
	cam = Camera3D.new(); add_child(cam)
func _process(dt):
	tt += dt
	C.tick(1.0 / 30.0)
	var f = C.P if int(tt / 6.0) % 2 == 0 else C.EN[0]
	var fw: Vector3 = f.fwd()
	var rt := Vector3(-fw.z, 0, fw.x)
	var ang := tt * 0.6
	cam.global_position = f.position + (fw * cos(ang) + rt * sin(ang)) * 2.6 + Vector3(0, 1.2, 0)
	cam.look_at(f.position + Vector3(0, 1.0, 0))
	cam.current = true
	if f.atk != null and tt - last > 0.22 and n < 24:
		last = tt
		_shot(n, f); n += 1
	if tt > 40.0 or n >= 24:
		get_tree().quit()
func _shot(i, f):
	var nm = f.atk["name"] if f.atk != null else ""
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/atk/a_%02d.png" % i)
	print("SHOT ", i, " ", nm)
