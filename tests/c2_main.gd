extends Node
var M
var tt := 0.0
var n := 0
var T := [6.0, 9.0, 12.0, 15.0]
func _ready():
	Game.cfg["nick"] = "Prueba"
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(2.0).timeout
	var A := OS.get_cmdline_user_args()
	Game.sel_mode = A[0] if A.size() > 0 else "duelo"
	Game.sel_el = A[1] if A.size() > 1 else "rayo"
	if A.size() > 2:
		Game.sel_fac = A[2]
	Game.sel_map = (A[3] if A.size() > 3 else "camelot")
	printerr("start ", Time.get_ticks_msec())
	M.start_game()
	printerr("started ", Time.get_ticks_msec())
	M.c2.P.bot = true
	if M.get("nickp") != null:
		M.nickp.visible = false
	if M.menu: M.menu.visible = false
	for c in M.get_children():
		if c is CanvasLayer and c != M.c2.hud and c.name.to_lower().contains("nick"): c.visible = false
func _process(dt):
	if Time.get_ticks_msec() > 400000: get_tree().quit()
	if M == null or M.c2 == null:
		return
	tt += dt
	if int(tt*5) != int((tt-dt)*5):
		var h := 0
		for x in M.c2._tap:
			if not x["v"]: h += 1
		if h > 0: printerr("OCULTOS ", h, " t=", snappedf(tt,0.1))
	if n < T.size() and tt > T[n]:
		_shot(n); n += 1
	if tt > 16.0:
		print("FIN ", M.c2.P.hp, " EN=", M.c2.EN.size(), " map=", M.map.get_script().resource_path, " ola=", M.wave, " kills=", M.kills, " score=", M.score)
		get_tree().quit()
func _shot(k):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/c2m_%d.png" % k)
