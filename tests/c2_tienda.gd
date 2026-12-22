extends Node
var M
var tt := 0.0
var paso := 0
func _ready():
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(2.0).timeout
	Game.sel_mode = "oleadas"
	Game.sel_el = "fuego"
	Game.sel_fac = "camelot"
	M.start_game()
	M.c2.P.bot = true
func _process(dt):
	if M == null or M.c2 == null:
		return
	tt += dt
	var C = M.c2
	if paso == 0 and C.ol.estado == "activo" and C.ol.vivos() > 0 and tt > 6.0:
		for e in C.EN:
			if not e.dead:
				e.hp = 0.0
				C.revisar_muerte(e)
	if paso == 0 and M.shop.visible:
		paso = 1
		print("TIENDA abierta ola=", C.ol.wave, " orbes=", M.shop.orbs, " kills=", M.kills, " score=", M.score, " ofertas=", M.shop.offers.size())
		M.shop.orbs = 200
		for i in M.shop.offers.size():
			M.shop._buy(i)
		M.shop._buy_potion()
		print("compras hp_max=", C.P.hp_max, " k_dmg0=", C.P.get_meta("k_dmg0", 1.0), " m=", M.shop.m, " rev=", M.shop.rev)
		M.shop.close()
	if paso == 1:
		print("tras tienda ola=", C.ol.wave, " est=", C.ol.estado, " k_def=", C.P.k_def, " k_ab=", C.P.k_ab, " wave_state=", M.wave_state)
		paso = 2
	if paso == 2 and C.ol.estado == "activo" and C.ol.vivos() > 0:
		print("OLA 2 activa EN=", C.EN.size())
		C.P.hp = 0.0
		C.revisar_muerte(C.P)
		paso = 3
	if paso == 3 and M.wave_state == "over":
		print("GAME OVER ok ola=", M.wave)
		get_tree().quit()
	if tt > 60.0:
		print("TIEMPO paso=", paso)
		get_tree().quit()
