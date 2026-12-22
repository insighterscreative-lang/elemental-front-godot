extends Node3D
# esquivas en guardia: derecha, izquierda, atrás, con capturas
var C: Combate2
var tt := 0.0
var n := 0
var cam: Camera3D
var ep: Vector3
var paso := -1
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.6, 0.6, 0.7); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-50, 30, 0); add_child(l)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(200, 200); fl.mesh = pm; var mt := StandardMaterial3D.new(); mt.albedo_color = Color(0.42, 0.36, 0.3); fl.material_override = mt; add_child(fl)
	C = Combate2.new(); add_child(C)
	C.start(null, "aire", "fuego", "duelo", "normal")
	C.cuenta = 0.0
	C.P.bot = true
	ep = C.P.position + Vector3(0, 0, 9)
	C.EN[0].pasivo = true
	cam = Camera3D.new(); add_child(cam); cam.current = true
func _process(dt):
	tt += dt
	C.P.bot = false
	C.tick(1.0 / 30.0)
	C.EN[0].position = ep
	var fw: Vector3 = C.P.fwd()
	var rt := Vector3(-fw.z, 0, fw.x)
	var k := int(tt / 1.6)
	if k != paso and k < 3:
		paso = k
		C.P.yaw = atan2(ep.x - C.P.position.x, ep.z - C.P.position.z)
		fw = C.P.fwd(); rt = Vector3(-fw.z, 0, fw.x)
		C.cds_reset() if C.has_method("cds_reset") else null
		C.P.cds["dash"] = 0.0 if C.P.cds.has("dash") else 0.0
		C.P.est = 1.0
		C.dashear(C.P, [rt, -rt, -fw][k], false)
		print("DASH ", k, " clip=", C.P.m.cur)
	var tl := tt - k * 1.6
	cam.global_position = C.P.position + fw * 4.0 + rt * 1.0 + Vector3(0, 1.2, 0)
	cam.look_at(C.P.position + Vector3(0, 0.9, 0))
	if k < 3 and n < k * 4 + 4 and tl > 0.03 + (n - k * 4) * 0.09:
		_shot(n); n += 1
	if tt > 4.8:
		get_tree().quit()
func _shot(i):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/gw/d_%02d.png" % i)
	print("SHOT ", i, " ", C.P.m.cur)
