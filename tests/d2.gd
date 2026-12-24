extends Node
func _ready():
	for nm in ["orco_guerrero","orco_domador","ogro_guerrero"]:
		var m := CharacterModel.new(); add_child(m); m.setup("race_" + nm)
		for sd in ["Right","Left"]:
			var mk: Dictionary = m._marco_mano(sd)
			if mk.has("puno"): print("N ", nm, " ", sd, " n=", (mk["B"] as Basis).z, " f=", (mk["B"] as Basis).x)
	get_tree().quit()
