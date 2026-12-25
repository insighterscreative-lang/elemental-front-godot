extends Node3D
var m: CharacterModel
var clips := []
var ci := 0
var fi := 0
var nf := 0
var lab: Label
var t := 0.0
const NOM := {"idle": "Reposo", "walk": "Caminar", "walkB": "Caminar atras", "run": "Correr", "runB": "Correr atras", "strL": "De lado izquierda", "strR": "De lado derecha", "jump": "Salto", "g_quieto": "Bloqueo quieto", "g_atras": "Bloqueo caminando atras", "g_izq": "Bloqueo de lado izquierda", "g_der": "Bloqueo de lado derecha"}
const GMV := {"g_quieto": Vector3.ZERO, "g_atras": Vector3(0, 0, -2), "g_izq": Vector3(2, 0, 0), "g_der": Vector3(-2, 0, 0)}
func _ready():
	var env := WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.17, 0.19, 0.23); env.environment.ambient_light_color = Color(0.75, 0.75, 0.8); env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-50, 35, 0); sun.light_energy = 1.3; add_child(sun)
	var fl := MeshInstance3D.new(); var pm := PlaneMesh.new(); pm.size = Vector2(12, 12); fl.mesh = pm
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.3, 0.32, 0.3); fl.material_override = fm; add_child(fl)
	var a := OS.get_cmdline_user_args()
	m = CharacterModel.new(); add_child(m); m.setup(a[0])
	m.set_weapon(a[1], "fuego")
	m.bloqueo_propio({"lanza": "lanza", "lanza_orco": "lanza", "arco": "arco", "punos": "punos"}.get(a[1], "hacha"))
	var h := clampf(m.height, 1.0, 3.5)
	for n in ["idle", "walk", "walkB", "run", "runB", "strL", "strR", "jump"]:
		if m.has_anim(n): clips.append(n)
	clips.append_array(["g_quieto", "g_atras", "g_izq", "g_der"])
	for n in m.player.get_animation_list():
		var s := str(n)
		if not s.begins_with("mx_") or s in ["mx_walkB", "mx_runB", "mx_strL", "mx_strR"]: continue
		if m.una_mano and s in CharacterModel.DOS_MANOS: continue
		clips.append(s)
	var c := Camera3D.new(); add_child(c); c.current = true
	c.fov = 30.0; c.position = Vector3(3.0, 1.9, 4.6) * (h / 1.8); c.look_at(Vector3(0, h * 0.62, 0))
	var cl := CanvasLayer.new(); add_child(cl)
	lab = Label.new(); lab.position = Vector2(24, 18); lab.add_theme_font_size_override("font_size", 28); cl.add_child(lab)
	var t2 := Label.new(); t2.position = Vector2(24, 54); t2.add_theme_font_size_override("font_size", 20); t2.text = a[2]; cl.add_child(t2)
func _process(_dt):
	if ci >= clips.size():
		get_tree().quit(); return
	var cl: String = clips[ci]
	lab.text = NOM.get(cl, cl.trim_prefix("mx_"))
	if GMV.has(cl):
		if nf == 0: nf = 75
		m.guard_pose(null, -10.0, GMV[cl], 3.0)
	else:
		if not m.has_anim(cl):
			ci += 1; return
		var L: float = m.player.get_animation(cl).length
		if nf == 0:
			nf = int(maxf(3.0, L * 2.0) * 30.0) if not cl.begins_with("mx_") else int(L * 30.0 / 1.4) + 10
		m.drive(cl, minf(L, t * 1.4) if cl.begins_with("mx_") else fmod(t, L))
	t += 1.0 / 30.0
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_jpg("/tmp/vid/f_%05d.jpg" % fi, 0.85)
	fi += 1
	nf -= 1
	if nf <= 0:
		if GMV.has(cl): m.guard_off()
		ci += 1; t = 0.0
