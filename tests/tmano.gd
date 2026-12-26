extends Node3D
## Primer plano de la mano izquierda en una animacion del jugador
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.17, 0.19, 0.23); env.environment.ambient_light_color = Color(0.7, 0.7, 0.75); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); add_child(sun)
	var m := C2Modelo.new(); add_child(m); m.setup("rayo")
	var clip := OS.get_environment("CLIP")
	m.play(clip, 0.0, 1.0, true)
	var L := m.largo()
	var c := Camera3D.new(); add_child(c); c.current = true; c.fov = 30.0
	var ih := m.skel.find_bone(m._hueso("LeftHand"))
	for i in 8:
		m.play_at(clip, L * i / 8.0, 0.0)
		m.avanzar(0.0)
		m.skel.force_update_all_bone_transforms()
		var hp: Vector3 = m.skel.global_transform * m.skel.get_bone_global_pose(ih).origin
		var ang: float = [0.0, 90.0, 150.0, 45.0][i % 4]
		c.position = hp + Vector3(sin(deg_to_rad(ang)), 0.5, cos(deg_to_rad(ang))) * 1.9
		c.look_at(hp)
		for k in 3: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg("/tmp/mano_%d.jpg" % i, 0.9)
	get_tree().quit()
