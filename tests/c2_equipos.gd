extends Node
var M
var tt := 0.0
var last = null
var n := 3
func _ready():
	Game.cfg["nick"] = "Prueba"
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(2.0).timeout
	var A := OS.get_cmdline_user_args()
	n = int(A[0]) if A.size() > 0 else 3
	Game.sel_mode = "duelo"
	Game.sel_el = "fuego"
	M.menu.opts["size"] = n
	M.menu.opts["view"] = 0
	M.start_game()
	M.c2.P.bot = true
	print("EQUIPOS EN=", M.c2.EN.size(), " AL=", M.c2.AL.size(), " els EN=", M.c2.EN.map(func(e): return e.el), " AL=", M.c2.AL.map(func(e): return e.el))
func _process(dt):
	if M == null or M.c2 == null:
		return
	tt += dt
	var C = M.c2
	if C != last:
		last = C
		C.P.bot = true
		print("ronda a=", M.duel_a, " b=", M.duel_b, " EN=", C.EN.size(), " AL=", C.AL.size())
	if int(tt * 20) % 100 == 0:
		print("t=", snappedf(tt, 0.1), " P=", int(C.P.hp), " AL=", C.AL.map(func(e): return int(e.hp)), " EN=", C.EN.map(func(e): return int(e.hp)))
	if tt > 8.0 and not has_meta("s"):
		set_meta("s", true)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/eq.png")
	if tt > 25.0 and not C.fin:
		for e in C.EN:
			if not e.dead:
				e.hp = 0.0
				C.revisar_muerte(e)
	if M.wave_state == "over":
		print("FIN a=", M.duel_a, " b=", M.duel_b)
		get_tree().quit()
	if tt > 70: print("TIEMPO"); get_tree().quit()
