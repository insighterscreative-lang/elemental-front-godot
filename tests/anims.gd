extends Node
func _ready():
	var keys := {}
	for k in Siege.VIS:
		keys[str(Siege.VIS[k][0])] = true
	for m in keys:
		var cm = CharacterModel.new()
		add_child(cm)
		cm.setup(m)
		var L = []
		if cm.player:
			L = cm.player.get_animation_list()
		print("AN ", m, " block=", cm.has_anim("block"), " n=", L.size(), " ", Array(L).filter(func(x): return not str(x).begins_with("mx_")))
		cm.queue_free()
	get_tree().quit()
