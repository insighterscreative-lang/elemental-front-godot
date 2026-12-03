extends Node
func _ready():
	BotStyle.brain_init()
	var L := [["fuego", "espada"]]
	var K := [false]
	BotStyle.algo_opening("espada", L, K, 5)
	print("ALGO apertura ", L, " ", BotStyle.BR["reason"])
	BotStyle.BR["stats"]["dmg"]["melee"] = 900.0
	BotStyle.BR["stats"]["time"] = 50.0
	BotStyle.BR["stats"]["cnt"] = {"block": 6}
	BotStyle.algo_adapt(true, {"M": 5, "round": 1, "a": 1, "b": 0, "duel_hp": 1600.0, "pl_hp": 1200.0, "hp_left": 0.0}, L, K)
	print("ALGO ronda ", L, " ", BotStyle.BR["reason"], " | ", BotStyle.BR["taunt"], " ", BotStyle.BR["t"])
	get_tree().quit()
