extends Node3D
## Esqueleto de una raza en reposo: modelo transparente y huesos encima, de frente y de lado
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.15, 0.16, 0.2); env.environment.ambient_light_color = Color(1, 1, 1); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var a := OS.get_cmdline_user_args()
	var m := CharacterModel.new(); add_child(m); m.setup(a[0])
	m.player.stop(); m.skel.reset_bone_poses()
	for mi in m.find_children("*", "MeshInstance3D", true, false):
		var mat := StandardMaterial3D.new(); mat.albedo_color = Color(0.75, 0.7, 0.62, 0.28); mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		(mi as MeshInstance3D).material_override = mat
	await get_tree().process_frame
	var lm := StandardMaterial3D.new(); lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; lm.no_depth_test = true; lm.vertex_color_use_as_albedo = true; lm.render_priority = 10
	var im := ImmediateMesh.new(); var mi2 := MeshInstance3D.new(); mi2.mesh = im; add_child(mi2)
	im.surface_begin(Mesh.PRIMITIVE_LINES, lm)
	var sk := m.skel
	for b in sk.get_bone_count():
		var p := sk.get_bone_parent(b)
		if p < 0: continue
		var n := AnimRetarget.norm(sk.get_bone_name(b))
		var col := Color(1, 0.85, 0.2)
		if n.begins_with("Left"): col = Color(0.3, 0.6, 1)
		elif n.begins_with("Right"): col = Color(1, 0.3, 0.3)
		if "Hand" in n and n.length() > 9 and not n.ends_with("Hand"): col = col.lightened(0.45)
		var A := m._bw(p); var B := m._bw(b)
		for e in 3:
			var o := Vector3(0.004 * e, 0, 0)
			im.surface_set_color(col); im.surface_add_vertex(A + o)
			im.surface_set_color(col); im.surface_add_vertex(B + o)
	im.surface_end()
	var pm := StandardMaterial3D.new(); pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; pm.no_depth_test = true; pm.albedo_color = Color(1, 1, 1); pm.render_priority = 11
	var h := clampf(m.height, 0.8, 4.0)
	for b in sk.get_bone_count():
		var s := MeshInstance3D.new(); var sm := SphereMesh.new(); sm.radius = 0.006 * h; sm.height = 0.012 * h; s.mesh = sm; s.material_override = pm; add_child(s); s.global_position = m._bw(b)
	var c := Camera3D.new(); add_child(c); c.current = true; c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.size = h * 1.12
	var fw := m.global_transform.basis.z
	for i in 2:
		var d := -fw if i == 0 else m.global_transform.basis.x
		c.position = Vector3(0, h * 0.5, 0) + d * 6.0
		c.look_at(Vector3(0, h * 0.5, 0))
		for k in 3: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_jpg("/tmp/rig/%s_%d.jpg" % [a[0], i], 0.9)
	print("RIG ", a[0], " huesos=", sk.get_bone_count())
	get_tree().quit()
