extends Node3D
var tt := 0.0
var m: CharacterModel
var clips := ["mx_gsSlash", "mx_mHoriz", "mx_gsSpin"]
var shots := []
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.9, 0.9, 0.9); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var k: String = OS.get_cmdline_user_args()[0]
	m = CharacterModel.new(); add_child(m); m.setup(k)
	m.set_weapon(OS.get_cmdline_user_args()[1], "fuego")
	m.bloqueo_propio("hacha")
	if OS.get_environment("MARK") != "":
		for hn in [["RightHand", Color(1, 0.2, 0.2)], ["LeftHand", Color(0.2, 0.6, 1)]]:
			var ba := BoneAttachment3D.new(); ba.bone_idx = m._bone(hn[0]); m.skel.add_child(ba)
			var mi := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.06; sm.height = 0.12; mi.mesh = sm
			var mt := StandardMaterial3D.new(); mt.albedo_color = hn[1]; mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; mt.no_depth_test = true; mi.material_override = mt
			ba.add_child(mi)
	var c := Camera3D.new(); add_child(c); c.current = true
	c.fov = 35.0; c.position = Vector3(2.4, 1.5, 2.4); c.look_at(m.global_position + Vector3(0, 1.0, 0))
	if OS.get_environment("CAM") != "":
		var v := OS.get_environment("CAM").split(",")
		c.fov = float(v[3]); c.position = Vector3(float(v[0]), float(v[1]), float(v[2])); c.look_at(m.global_position + Vector3(0, float(v[4]), 0))
	if OS.get_cmdline_user_args().size() > 2:
		clips = Array(OS.get_cmdline_user_args()[2].split(","))
	print("CLIPS ", Array(m.player.get_animation_list()).filter(func(n): return str(n).begins_with("mx_")))
var ci := 0
var fi := 0
func _process(dt):
	tt += dt
	if tt < 0.3: return
	if ci >= clips.size():
		get_tree().quit(); return
	var cl: String = clips[ci]
	if not m.has_anim(cl):
		ci += 1; return
	var L: float = m.player.get_animation(cl).length
	if cl in CharacterModel.DOS_MANOS or cl in CharacterModel.LOCO_MOV: m._lz_w = 1.0
	if cl in CharacterModel.LANZA_GIRO: m._lg_w = 1.0
	m.drive(cl, L * fi / 4.0)
	await RenderingServer.frame_post_draw
	var cam := get_viewport().get_camera_3d()
	for hn in ["RightHand", "LeftHand"]:
		var bi := m._bone(hn)
		var hp: Vector3 = m.skel.global_transform * m.skel.get_bone_global_pose(bi).origin
		print("MANO ", cl, " ", fi, " ", hn, " ", cam.unproject_position(hp))
	get_viewport().get_texture().get_image().save_png("/tmp/rig/at_%s_%d.png" % [cl, fi])
	fi += 1
	if fi > 4:
		fi = 0; ci += 1
