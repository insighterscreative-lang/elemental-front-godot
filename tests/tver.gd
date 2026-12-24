extends Node3D
var m: CharacterModel
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.9, 0.9, 0.9); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var a := OS.get_cmdline_user_args()
	m = CharacterModel.new(); add_child(m); m.setup(a[0]); m.set_weapon(a[1], "fuego")
	if a[2] != "": m.bloqueo_propio(a[2])
	var h := clampf(m.height, 1.0, 3.5)
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 35.0
	var zf := float(OS.get_environment("ZF")) if OS.get_environment("ZF") != "" else 1.0
	c.position = Vector3(3.4, 1.1, 2.2) * h * zf; c.look_at(Vector3(0, h * 0.55, 0))
	await get_tree().process_frame
	for modo: String in a[3].split(","):
		for i in 4:
			if modo.begins_with("g_"):
				var mv: Vector3 = {"g_quieto": Vector3.ZERO, "g_atras": Vector3(0, 0, -2), "g_izq": Vector3(2, 0, 0), "g_der": Vector3(-2, 0, 0)}[modo]
				for k in 12 + i * 6:
					m.guard_pose(null, -10.0, mv, 3.0); await get_tree().process_frame
			else:
				var L: float = m.player.get_animation(modo).length
				m.drive(modo, L * (0.1 + 0.8 * i / 3.0))
				for k in 2: await get_tree().process_frame
			await get_tree().process_frame; await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png("/tmp/ver2/%s_%d.png" % [modo, i])
		m.guard_off()
	get_tree().quit()
