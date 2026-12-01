extends Node3D
## Escena principal: mundo, mapa, jugador, camara, menu y HUD.
## Estados: "menu" y "play" (como la variable state de la web).

var state := "menu"
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var map: Node3D
var player: Player
var cam: CameraRig
var ui: CanvasLayer
var menu: MainMenu
var hud: HUD
var music: AudioStreamPlayer
var _t := 0.0
var _test_t := 0.0
var _test_step := 0


func _ready() -> void:
	world_env = WorldEnvironment.new()
	add_child(world_env)
	sun = DirectionalLight3D.new()
	add_child(sun)

	map = preload("res://scripts/maps/map_santuario.gd").new()
	map.name = "Map"
	add_child(map)
	map.call("build", world_env, sun)

	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.global_position = Vector3(0, 0.1, 6)

	cam = CameraRig.new()
	add_child(cam)
	cam.target = player
	cam.colliders = map.get("colliders")
	cam.make_current()
	player.cam = cam

	ui = CanvasLayer.new()
	add_child(ui)
	menu = MainMenu.new()
	ui.add_child(menu)
	menu.play_pressed.connect(start_game)
	menu.element_changed.connect(_on_element)
	hud = HUD.new()
	ui.add_child(hud)
	hud.visible = false

	music = AudioStreamPlayer.new()
	var ms: AudioStream = load("res://assets/music/tema2.mp3")
	if ms is AudioStreamMP3:
		(ms as AudioStreamMP3).loop = true
	music.stream = ms
	music.volume_db = -10.0
	add_child(music)
	if not Game.autotest:
		music.play()

	show_menu()
	if Game.autotest:
		print("AUTOTEST inicio")


func _on_element(el: String) -> void:
	player.set_element(el)


func show_menu() -> void:
	state = "menu"
	menu.visible = true
	hud.visible = false
	cam.active = false
	player.input_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func start_game() -> void:
	state = "play"
	menu.visible = false
	hud.visible = true
	if player.el != Game.sel_el:
		player.set_element(Game.sel_el)
	player.weapon = Game.sel_wp
	player.hp = player.max_hp
	player.global_position = Vector3(0, 0.1, 6)
	player.yaw = PI
	cam.yaw = PI
	cam.pitch = 0.28
	cam.pivot = player.global_position + Vector3(0, 1.48, 0)
	cam.active = true
	player.input_enabled = true
	hud.set_player(player)
	if not Game.autotest:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(e: InputEvent) -> void:
	if state != "play":
		return
	if e.is_action_pressed("ui_pause"):
		show_menu()
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(dt: float) -> void:
	_t += dt
	if map.has_method("tick"):
		map.call("tick", dt)
	if state == "menu":
		_menu_camera()
	if Game.autotest:
		_autotest(dt)


## Camara del menu: encuadra al personaje a la derecha de la pantalla.
func _menu_camera() -> void:
	var p := player.global_position
	var t := _t * 0.1
	player.yaw = PI * 0.0
	if player.model:
		player.model.rotation.y = 0.0
	var ox := -1.25
	cam.fov = 52.0
	cam.global_position = Vector3(p.x + ox + sin(t) * 0.1, p.y + 0.62 + 0.4, p.z + 3.15)
	cam.look_at(Vector3(p.x + ox, p.y + 1.32, p.z), Vector3.UP)


## Prueba automatica usada por GitHub para detectar errores antes de crear el .exe.
func _autotest(dt: float) -> void:
	_test_t += dt
	match _test_step:
		0:
			if _test_t > 1.0:
				for e in Game.EL_ORDER:
					player.set_element(e)
				print("AUTOTEST modelos cargados")
				_test_step = 1
		1:
			start_game()
			player.sim_move = Vector2(0.3, 1.0)
			_test_t = 0.0
			_test_step = 2
		2:
			if _test_t > 0.5:
				player.sim_jump = true
				player._attack(cam.yaw)
				_test_step = 3
		3:
			if _test_t > 3.0:
				player.sim_move = Vector2.ZERO
				print("AUTOTEST jugador en ", player.global_position)
				if not is_finite(player.global_position.y) or player.global_position.y < -5.0:
					print("AUTOTEST FALLO: el jugador cayo del mapa")
				show_menu()
				_test_step = 4
		4:
			print("AUTOTEST OK")
			get_tree().quit()
			_test_step = 5
