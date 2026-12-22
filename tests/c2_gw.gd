extends Node3D
# camina en guardia en 4 direcciones y saca capturas laterales
var C: Combate2
var tt := 0.0
var n := 0
var cam: Camera3D
var ep: Vector3
const DIRS := [KEY_W, KEY_S, KEY_A, KEY_D]
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.6, 0.6, 0.7); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(200, 200); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.42, 0.36, 0.3); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	C.start(null, "fuego", "aire", "duelo", "normal")
	C.cuenta = 0.0
	ep = C.P.position + Vector3(0, 0, 8)
	C.EN[0].pasivo = true
	C.fijo = true
	C.EN[0].position = ep
	cam = Camera3D.new(); add_child(cam)
func _set(k, on):
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = on
	Input.parse_input_event(e)
func _process(dt):
	tt += dt
	C.tick(1.0 / 30.0)
	C.EN[0].mov = null
	C.EN[0].position = ep
	C.EN[0].atk = null
	C.EN[0].hp = C.EN[0].hp_max
	C.poner_guardia(C.P, not ("sin" in OS.get_cmdline_user_args()))
	var seg := int(tt / 2.4)
	for i in DIRS.size():
		_set(DIRS[i], i == seg)
	var fw: Vector3 = C.P.fwd()
	var rt := Vector3(-fw.z, 0, fw.x)
	cam.global_position = C.P.position + rt * 3.2 + fw * 0.6 + Vector3(0, 1.1, 0)
	if seg >= 2:
		cam.global_position = C.P.position + fw * 3.2 + Vector3(0, 1.1, 0)
	cam.look_at(C.P.position + Vector3(0, 0.9, 0))
	cam.current = true
	var tl := fmod(tt, 2.4)
	if seg < 4 and tl > 1.2 and n < seg * 4 + 4 and tl > 1.2 + (n - seg * 4) * 0.15:
		_shot(n); n += 1
	if tt > 9.6:
		print("FIN anim=", C.P.m.cur, " guard=", C.P.guard)
		get_tree().quit()
func _shot(k):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gw/g_%02d.png" % k)
	print("SHOT ", k, " ", C.P.m.cur)
