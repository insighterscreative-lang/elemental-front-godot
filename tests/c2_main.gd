extends Node
var M
var tt := 0.0
var n := 0
var T := [6.0, 9.0, 12.0, 15.0]
func _ready():
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(2.0).timeout
	Game.sel_mode = "duelo"
	Game.sel_el = "rayo"
	Game.sel_map = "camelot" if Game.MAPS.has("camelot") else Game.sel_map
	printerr("start ", Time.get_ticks_msec())
	M.start_game()
	printerr("started ", Time.get_ticks_msec())
	M.c2.P.bot = true
	if M.menu: M.menu.visible = false
	for c in M.get_children():
		if c is CanvasLayer and c != M.c2.hud and c.name.to_lower().contains("nick"): c.visible = false
func _process(dt):
	if Time.get_ticks_msec() > 120000: get_tree().quit()
	if M == null or M.c2 == null:
		return
	tt += dt
	if n < T.size() and tt > T[n]:
		_shot(n); n += 1
	if tt > 16.0:
		print("FIN ", M.c2.P.hp, " ", M.c2.EN[0].hp, " map=", Game.sel_map)
		get_tree().quit()
func _shot(k):
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/c2m_%d.png" % k)
