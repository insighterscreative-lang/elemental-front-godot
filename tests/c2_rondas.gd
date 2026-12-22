extends Node
var M
var tt := 0.0
var last = null
func _ready():
	Game.cfg["nick"] = "Prueba"
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(2.0).timeout
	Game.sel_mode = "duelo"
	Game.sel_el = "fuego"
	M.start_game()
	print("rondas necesarias=", M._wins_needed())
func _process(dt):
	if M == null:
		return
	tt += dt
	if M.c2 != null and M.c2 != last:
		last = M.c2
		print("ronda nueva a=", M.duel_a, " b=", M.duel_b)
	if M.c2 != null and M.c2.cuenta <= 0.0 and not M.c2.fin and tt > 1.0:
		var x = M.c2.EN[0]
		x.hp = 0.0
		M.c2.revisar_muerte(x)
	if M.wave_state == "over":
		print("FIN a=", M.duel_a, " b=", M.duel_b)
		get_tree().quit()
	if tt > 60: print("TIEMPO"); get_tree().quit()
