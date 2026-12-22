extends Node
var M
var fr := 0
var paso := 0
var KS := [KEY_Q, KEY_E, KEY_F, KEY_C]
func _ready():
	M = load("res://scenes/main.tscn").instantiate()
	add_child(M)
	await get_tree().create_timer(10.0).timeout
	Game.sel_mode = "duelo"
	Game.sel_el = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "fuego"
	M.start_game()
	if M.menu: M.menu.visible = false
	for c in M.get_children():
		if c is CanvasLayer and c.name.to_lower().contains("nick"): c.visible = false
	M.c2.cuenta = 0.0
	M.nickp.visible = false
	M.c2.EN[0].bot = false
func _key(k, down):
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.keycode = k
	e.pressed = down
	Input.parse_input_event(e)
func _process(_dt):
	if M == null or M.c2 == null:
		return
	fr += 1
	var P = M.c2.P
	if fr % 90 == 10 and paso < KS.size():
		P.en = 100.0
		P.cds["C"] = 0.0
		_key(KS[paso], true)
	if fr % 90 == 11 and paso < KS.size():
		_key(KS[paso], false)
	if paso < KS.size() and fr % 90 in [18, 30]:
		var k := paso * 2 + (0 if fr % 90 == 18 else 1)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("/tmp/ck_%d.png" % k)
		if fr % 90 == 30:
			paso += 1
	if fr > 380:
		get_tree().quit()
