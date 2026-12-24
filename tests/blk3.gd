extends Node3D
# primeros planos de las manos en el bloqueo
var tt := 0.0
var mods := []
var k := 0
var cam: Camera3D
var ANIM := "block"
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.85, 0.85, 0.9); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-30, 20, 0); add_child(l)
	var L := [["orco_guerrero", "hacha_luc", "hacha"], ["orco_domador", "hacha_luc", "hacha"], ["ogro_guerrero", "hacha_luc", "hacha"]]
	ANIM = OS.get_environment("ANIM") if OS.has_environment("ANIM") else "block"
	for i in L.size():
		var m := CharacterModel.new(); add_child(m); m.setup(L[i][0] if L[i][0] == "general" else "race_" + L[i][0])
		m.position = Vector3(i * 4.0, 0, 0)
		m.set_weapon(L[i][1], "rayo" if L[i][0] == "general" else "fuego")
		m.bloqueo_propio(L[i][2])
		mods.append(m)
	cam = Camera3D.new(); add_child(cam); cam.current = true; cam.fov = 35
func _process(dt):
	tt += dt
	for m in mods: m.drive(ANIM, 0.06)
	if tt < 0.3: return
	if k >= mods.size(): return
	var m: CharacterModel = mods[k]
	var sk := m.skel
	var h := sk.global_transform * sk.get_bone_global_pose(m._bone("RightHand")).origin
	var h2 := sk.global_transform * sk.get_bone_global_pose(m._bone("LeftHand")).origin
	var c := (h + h2) / 2
	cam.global_position = c + Vector3(0.1, 0.15, 0.45) * (1.7 if k == 2 else 1.0)
	cam.look_at(c)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/rig/mano_%d.png" % k)
	k += 1
	tt = 0.25
	if k >= mods.size(): get_tree().quit(); set_process(false)
