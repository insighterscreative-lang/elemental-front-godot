extends Node
var M
var tt := 0.0
var paso := 0
func _ready():
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(2.0).timeout
	var A := OS.get_cmdline_user_args()
	Game.sel_mode = A[0] if A.size() > 0 else "oleadas"
	Game.sel_el = A[1] if A.size() > 1 else "fuego"
	Game.sel_fac = A[2] if A.size() > 2 else "camelot"
	M.start_game()
	M.c2.P.bot = true
func _process(dt):
	if M == null or M.c2 == null:
		return
	tt += dt
	var C = M.c2
	if int(tt * 15) % 45 == 0:
		var hs := []
		for e in M.enemies:
			if is_instance_valid(e) and e.alive:
				hs.append(int(e.hp))
		print("t=", snappedf(tt, 0.1), " ola=", M.wave, " st=", M.wave_state, " enem=", hs, " gem=", C.ext.gem.size(), " P=", int(C.P.hp), "/", int(C.P.hp_max), " pl=", int(M.player.hp), " kills=", M.kills, " shop=", M.shop.visible)
	if M.shop.visible and paso == 0:
		paso = 1
		M.shop.orbs = 300
		for i in M.shop.offers.size():
			M.shop._buy(i)
		M.shop._buy_potion()
		print("TIENDA compras hp_max=", C.P.hp_max, " pl_max=", M.player.max_hp, " m=", M.shop.m)
		M.shop.close()
	if paso == 1 and M.wave >= 2 and tt > 5:
		paso = 2
		C.P.hp = 0.0
		C.revisar_muerte(C.P)
	if M.wave_state == "over":
		print("GAME OVER ola=", M.wave, " kills=", M.kills)
		get_tree().quit()
	if tt > 150.0:
		print("TIEMPO")
		get_tree().quit()
