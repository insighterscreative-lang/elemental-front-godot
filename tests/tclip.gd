extends Node3D
## Una animacion del jugador vista desde 4 angulos (frente, lado, atras, diagonal)
var m: C2Modelo
var c: Camera3D
var fi := 0
var clip := ""
var L := 1.0
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.17, 0.19, 0.23); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(14, 14); fl.mesh = pm
	var fmt := StandardMaterial3D.new(); fmt.albedo_color = Color(0.3, 0.32, 0.3); fl.material_override = fmt; add_child(fl)
	m = C2Modelo.new(); add_child(m); m.setup("rayo")
	clip = OS.get_environment("CLIP")
	m.play(clip, 0.0, 1.0, true)
	L = m.largo()
	c = Camera3D.new(); add_child(c); c.current = true; c.fov = 32.0
func _process(_dt):
	var por := int(maxf(2.0, L * 2.0) * 30.0)
	var vista := fi / por
	if vista >= 4:
		get_tree().quit(); return
	var ang: float = [0.0, 90.0, 180.0, 40.0][vista]
	c.position = Vector3(sin(deg_to_rad(ang)), 0, cos(deg_to_rad(ang))) * 4.8 + Vector3(0, 1.5, 0)
	c.look_at(Vector3(0, 0.95, 0))
	m.avanzar(1.0 / 30.0)
	m.position = Vector3.ZERO
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/vid/f_%05d.jpg" % fi, 0.85)
	fi += 1
