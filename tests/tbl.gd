extends Node3D
var tt := 0.0
var mods := []
const L := [["ogro_lanzador", "punos"], ["chaman_horda", "baculo"], ["orco_guerrero", "hacha_luc"], ["general", "espada"], ["orco_hachero", "hacha_luc"], ["duende_lancero", "lanza_orco"], ["ogro_guerrero", "martillo_luc"], ["orco_rompe", "martillo_luc"], ["duende_hostigador", "dagas_luc"], ["orco_pesado", "martillo_luc"]]
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.2, 0.22, 0.27); env.environment.ambient_light_color = Color(0.8, 0.8, 0.85); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var l := DirectionalLight3D.new(); l.rotation_degrees = Vector3(-40, 30, 0); add_child(l)
	for i in L.size():
		var k: String = L[i][0] if L[i][0] == "general" else "race_" + L[i][0]
		var m := CharacterModel.new(); add_child(m); m.setup(k)
		m.position = Vector3((i % 5) * 1.8, 0, -(i / 5) * 2.6); m.rotation.y = 0.5
		m.set_weapon(L[i][1], "rayo" if L[i][0] == "general" else "fuego")
		m.bloqueo_propio("diagonal" if L[i][0] == "general" else "hacha")
		var ms = m._marca()
		print("T ", k, " grip ", m._grip_bones.size(), " izq ", m._grip_izq.size(), " marca ", ms.get("arma", ""), "/", ms.get("lado", ""), " arma ", m.weapon_r != null, " ownblock ", m._own_block)
		mods.append(m)
	var c := Camera3D.new(); add_child(c); c.current = true
	c.position = Vector3(3.6, 2.2, 6.5); c.look_at(Vector3(3.6, 0.9, -1.3))
	if "cerca" in OS.get_cmdline_user_args():
		c.fov = 22.0
		c.position = Vector3(0.6, 1.5, 3.6); c.look_at(Vector3(2.6, 0.9, 0))
func _process(dt):
	tt += dt
	var a := OS.get_cmdline_user_args()
	for m in mods:
		if "blk" in a: m.drive("block", 0.06)
		elif "atk" in a and m.has_anim("mx_pJab"): m.drive("mx_pJab", 0.43)
		elif "atk" in a and m.has_anim("mx_cast"): m.drive("mx_cast", 0.53)
		elif "atk" in a and m.has_anim("mx_gsSlash"): m.drive("mx_gsSlash", 0.7)
		elif "atk" in a and m.has_anim("mx_ssSlash"): m.drive("mx_ssSlash", 0.5)
	if tt > 0.6:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/rig/tbl_%s.png" % (("blk" if "blk" in a else ("atk" if "atk" in a else "idle")) + ("_c" if "cerca" in a else "")))
		get_tree().quit()
