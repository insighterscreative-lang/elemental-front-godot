extends Node
## Primera pantalla al abrir el juego: busca actualizaciones y solo despues
## carga el juego completo

func _ready() -> void:
	var u := preload("res://scripts/updater.gd").new()
	u.listo.connect(func() -> void:
		get_tree().change_scene_to_file("res://scenes/main.tscn"))
	add_child(u)
