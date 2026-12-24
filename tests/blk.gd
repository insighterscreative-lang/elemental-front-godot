extends Node3D
var tt := 0.0
var mods := []
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.8, 0.8, 0.85); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); add_child(l)
	var L := [["orco_guerrero", "hacha_luc", "hacha"], ["duende_lancero", "lanza_orco", "lanza"], ["ogro_guerrero", "hacha_luc", "hacha"], ["orco_arquero", "", "arco"], ["orco_rompe", "martillo_luc", "hacha"], ["general", "espada", "espada"]]
	for i in L.size():
		var m := CharacterModel.new(); add_child(m); m.setup(L[i][0] if L[i][0] == "general" else "race_" + L[i][0])
		m.position = Vector3(i * 1.6, 0, 0)
		if L[i][2] == "arco": m.set_bow("horda", false)
		else: m.set_weapon(L[i][1], "rayo" if L[i][0] == "general" else "fuego")
		if not ("viejo" in OS.get_cmdline_user_args()): m.bloqueo_propio(L[i][2])
		m.drive("block", 0.06)
		mods.append(m)
	var c := Camera3D.new(); add_child(c); c.current = true
	c.position = Vector3(4.0, 1.3, 5.2); c.look_at(Vector3(4.0, 1.0, 0))
func _process(dt):
	tt += dt
	for m in mods: m.drive("block", 0.06)
	if tt > 0.5:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/rig/blk_%s.png" % ("viejo" if "viejo" in OS.get_cmdline_user_args() else "nuevo"))
		get_tree().quit()
