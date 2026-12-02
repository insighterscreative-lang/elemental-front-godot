extends Node3D
## Prueba visual: primer plano de la mano con cada arma.
var cm: CharacterModel
var cam: Camera3D
var t := 0.0
var i := 0
var jobs := []
var out := "/tmp/mano"

func _ready() -> void:
	var A := OS.get_cmdline_user_args()
	var models := ["rayog", "fuego", "tierra", "aire", "luz", "oscuridad"]
	var wps := ["espada", "lanza", "martillo", "hacha", "dagas", "baculo"]
	for a in A:
		if a.begins_with("m="):
			models = a.substr(2).split(",")
		if a.begins_with("w="):
			wps = a.substr(2).split(",")
		if a.begins_with("o="):
			out = a.substr(2)
	for m in models:
		for w in wps:
			jobs.append([m, w])
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.25, 0.27, 0.3)
	env.environment.ambient_light_color = Color(0.8, 0.8, 0.8)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	add_child(env)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-40, 30, 0)
	add_child(l)
	cam = Camera3D.new()
	cam.fov = 30
	add_child(cam)
	cam.current = true
	_next()

func _next() -> void:
	if cm:
		cm.queue_free()
	if i >= jobs.size():
		get_tree().quit()
		return
	var j: Array = jobs[i]
	cm = CharacterModel.new()
	add_child(cm)
	cm.setup(j[0])
	cm.set_weapon(j[1], "luz" if j[0] == "rayog" else j[0])
	cm.play("idle", 0.0)
	t = 0.0

func _process(dt: float) -> void:
	t += dt
	if cm == null or cm.skel == null:
		return
	var hb := cm._bone("RightHand")
	var hp := cm.skel.global_transform * cm.skel.get_bone_global_pose(hb).origin
	var hips := cm.skel.global_transform * cm.skel.get_bone_global_pose(cm._bone("Hips")).origin
	var outd := Vector3(hp.x - hips.x, 0.0, hp.z - hips.z).normalized()
	var fwd := (cm.global_transform.basis.z).normalized()
	var views := [outd * 0.9 + fwd * 0.5 + Vector3(0, 0.15, 0), fwd * 0.9 + outd * 0.3 + Vector3(0, 0.1, 0)]
	var k := int((t - 0.5) / 0.3)
	if k >= 0 and k < views.size():
		cam.global_position = hp + views[k]
		cam.look_at(hp, Vector3.UP)
		if t - 0.5 - k * 0.3 > 0.2 and get_meta("s%d" % k, -1) != i:
			set_meta("s%d" % k, i)
			_shot(str(k))
	if t > 0.5 + views.size() * 0.3:
		i += 1
		_next()

func _shot(s: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png("%s/%s_%s_%s.png" % [out, jobs[i][0], jobs[i][1], s])
