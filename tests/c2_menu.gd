extends Node
var M
func _ready():
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(9.0).timeout
	Game.sel_el = "rayo"
	M.menu._mode = "duelos"
	M.menu._build_panel()
	await get_tree().create_timer(1.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("/tmp/c2menu.png")
	get_tree().quit()
