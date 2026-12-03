extends Node3D
## Prueba visual: primer plano de la mano con cada arma.
var cm: CharacterModel
var cam: Camera3D
var t := 0.0
var i := 0
var jobs := []
var out := "/tmp/mano"
var anim := ""
var wpn_ok := true

func _ready() -> void:
	var A := OS.get_cmdline_user_args()
	var models := ["rayog", "fuego", "tierra", "aire", "luz", "oscuridad"]
	var wps := ["espada", "lanza", "martillo", "hacha", "dagas", "baculo"]
	for a in A:
		if a.begins_with("m="):
			models = a.substr(2).split(",")
		if a.begins_with("w="):
			wps = a.substr(2).split(",")
		if a.begins_with("a="):
			anim = a.substr(2)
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
	if j[1] != "-":
		cm.set_weapon(j[1], "luz" if j[0] == "rayog" else j[0])
	cm.play(anim if anim != "" else "idle", 0.0)
	t = 0.0

func _process(dt: float) -> void:
	t += dt
	if cm == null or cm.skel == null:
		return
	if anim != "":
		var c0 := cm.global_position + Vector3(0, 1.0, 0)
		var vv := [Vector3(0.0, 0.3, 3.2), Vector3(2.6, 0.3, 1.8), Vector3(0.6, 0.3, 3.0)]
		var kk := int((t - 0.3) / 0.35)
		if kk >= 0 and kk < vv.size():
			cam.global_position = c0 + vv[kk]
			cam.look_at(c0, Vector3.UP)
			if t - 0.3 - kk * 0.35 > 0.25 and get_meta("s%d" % kk, -1) != i:
				set_meta("s%d" % kk, i)
				_shot(str(kk))
		if t > 0.3 + vv.size() * 0.35:
			i += 1
			_next()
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
