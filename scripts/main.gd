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
var menu: WebMenu
var hud: HUD
var music: AudioStreamPlayer
var _mus_ok := false
var _mus_k := 1.0
var abil: Abilities
var abk: AbKit
var cust: Customize
var sett: Settings
var net: Net
var netp: NetPanel
var nickp: NickPanel
var pause: PauseMenu
var over: OverScreen
var shop: Shop
var powers: Powers
var joust: Joust
var c2: Combate2
var adapta: Adapta
var _adapta_txt := ""
var siege: Siege
var _t := 0.0
var menu_map_hook := false
const MAP_SCRIPTS := {"asedio": "res://scripts/maps/map_asedio.gd", "liza": "res://scripts/maps/map_liza.gd", "santuario": "res://scripts/maps/map_santuario.gd", "elfo": "res://scripts/maps/map_elfo.gd", "camelot": "res://scripts/maps/map_camelot.gd", "bastion": "res://scripts/maps/map_bastion.gd"}
var enemies: Array = []
const RG_BLKV_T := [0.0, 0.4, 0.8, 1.2]
## Turnos de ataque contra el jugador (sgTokOK de la web): pocos atacan a la
## vez, con pausas entre oleadas de golpes.
var tok := {"busy": false, "start": -9.0, "end": -9.0}
var last_wind := -9.0


func clock() -> float:
	return Time.get_ticks_msec() / 1000.0


func tok_ok(f) -> bool:
	var now := clock()
	if f and now < float(f._tok_by):
		return true
	var md := Game.sel_mode
	var ol := md == "oleadas" or md == "jefes"
	var N := 1 if md == "asedio" else (3 if ol else (1 if wave < 4 else (2 if wave < 9 else 3)))
	var n := 0
	for e in enemies:
		if e == f or not is_instance_valid(e) or not e.alive or not ("atk" in e):
			continue
		if ol and Player.WP.get(e.weapon, {}).get("mode", "melee") == "ranged":
			continue
		if not e.atk.is_empty() and not e.atk.get("done", false):
			n += 1
	if ol:
		if n > 0:
			if not tok["busy"]:
				tok["busy"] = true
				tok["start"] = now
			if now - float(tok["start"]) > 0.5:
				return false
		else:
			if tok["busy"]:
				tok["busy"] = false
				tok["end"] = now
			if now - float(tok["end"]) < 1.2:
				return false
	if n >= N:
		return false
	if f and ol and now - float(f._tok_t) < 2.6:
		for o in enemies:
			if o == f or not is_instance_valid(o) or not o.alive or not ("atk" in o) or not o.atk.is_empty():
				continue
			if Player.WP.get(o.weapon, {}).get("mode", "melee") == "ranged":
				continue
			if now - float(o._tok_t) >= 2.6 and o.global_position.distance_to(player.global_position) < 10.0:
				return false
	if f:
		f._tok_t = now
	return true
var projs: Array[Projectile] = []
var wave := 0
var wave_state := "idle"
var wave_timer := 0.0
var spawn_q: Array = []
var spawn_t := 0.0
var spawn_cap := 6
var score := 0
var kills := 0
var dead_t := 0.0
var duel_round := 0
var duel_load_b: Array = []  # equipo de cada rival, se mantiene entre rondas
var duel_lock_b: Array = []
var duel_load_a: Array = []  # equipo de tus aliados (o del equipo azul al observar)
var duel_allies: Array = []
var duel_spect := false  # modo observar: dos equipos de bots
var duel_size := 1
var duel_intro := 0.0
var duel_a := 0
var duel_b := 0
var duel_t := 0.0
const PORTALS := [Vector3(0, 0, 26.5), Vector3(26.5, 0, 0), Vector3(0, 0, -26.5), Vector3(-26.5, 0, 0)]
var _test_t := 0.0
var _test_step := 0
var _atk_list: Array = []
var _atk_el := ""
var _atk_n := 0
var _map_list: Array = []
## Cooperativo en linea (COOP de la web)
var coop_on := false
var coop_guest := false
var mates := {}  # peer -> Player remoto
var coop_uid := 0
var coop_dead_t := 0.0
var shop_done := {}
var shop_wait_t := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	world_env = WorldEnvironment.new()
	add_child(world_env)
	sun = DirectionalLight3D.new()
	add_child(sun)

	_load_map(Game.sel_map)

	player = Player.new()
	player.name = "Player"
	add_child(player)
	player.global_position = Vector3(0, 0.1, 6)

	cam = CameraRig.new()
	add_child(cam)
	cam.target = player
	cam.colliders = map.get("colliders")
	menu_map_hook = true
	cam.make_current()
	player.cam = cam
	player.game = self
	abil = Abilities.new()
	abil.game = self
	add_child(abil)
	abk = AbKit.new()
	abk.game = self
	add_child(abk)
	net = Net.new()
	net.game = self
	add_child(net)
	if "--nettest" in OS.get_cmdline_user_args():
		add_child(load("res://scripts/net_probe.gd").new())
		return

	ui = CanvasLayer.new()
	add_child(ui)
	menu = WebMenu.new()
	ui.add_child(menu)
	cust = Customize.new()
	cust.visible = false
	ui.add_child(cust)
	menu.customize_pressed.connect(func():
		menu.visible = false
		cust.open(Game.sel_el))
	netp = NetPanel.new()
	netp.game = self
	netp.visible = false
	ui.add_child(netp)
	menu.online_pressed.connect(func(): netp.open())
	netp.closed.connect(func(): menu.visible = true)
	net.changed.connect(_net_ui)
	nickp = NickPanel.new()
	ui.add_child(nickp)
	nickp.visible = false
	nickp.done.connect(func():
		net._dirty = true
		if netp.visible:
			netp._build())
	sett = Settings.new()
	sett.visible = false
	ui.add_child(sett)
	menu.settings_pressed.connect(func():
		menu.visible = false
		sett.open())
	sett.closed.connect(func(): menu.visible = true)
	cust.closed.connect(func():
		menu.visible = true
		if hud:
			hud.set_player(player))
	menu.play_pressed.connect(start_game)
	menu.element_changed.connect(_on_element)
	menu.map_changed.connect(_on_map)
	hud = HUD.new()
	ui.add_child(hud)
	hud.visible = false
	powers = Powers.new()
	powers.game = self
	add_child(powers)
	shop = Shop.new()
	shop.game = self
	ui.add_child(shop)
	shop.visible = false
	shop.closed.connect(func():
		if state == "play" and not Game.autotest:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		if coop_on and coop_guest:
			net.ev({"k": "sdone"})
			return
		if coop_on and not _mates_done():
			if hud:
				hud.banner("ESPERANDO A TU COMPAÑERO", "")
			wave_state = "shop_wait"
			shop_wait_t = 25.0
			return
		next_wave())
	over = OverScreen.new()
	ui.add_child(over)
	over.retry.connect(func(): start_game())
	over.to_menu.connect(func(): show_menu())
	pause = PauseMenu.new()
	ui.add_child(pause)
	pause.visible = false
	pause.resume.connect(_resume)
	pause.settings.connect(func():
		pause.visible = false
		menu.open_cfg_overlay())
	menu.overlay_closed.connect(func(): pause.visible = true)
	pause.quit_to_menu.connect(func():
		_resume()
		show_menu())
	sun.add_to_group("sun")
	Game.apply_graphics()
	# Volumen guardado (el control de SONIDO solo lo aplicaba al moverlo)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, float(Game.cfg.get("vol", 1.0)))))

	music = AudioStreamPlayer.new()
	var ms: AudioStream = load("res://assets/music/tema2.mp3")
	if ms is AudioStreamMP3:
		(ms as AudioStreamMP3).loop = true
	music.stream = ms
	music.volume_db = -10.0
	add_child(music)
	if not Game.autotest and Game.shots_dir == "":
		# Primero el video de INSIGHTERS; la musica entra cuando termina
		var intro := IntroVideo.new()
		add_child(intro)
		intro.finished.connect(func():
			_mus_ok = true
			music.play()
			if str(Game.cfg.get("nick", "")) == "":
				open_nick())
	elif "--intro" in OS.get_cmdline_user_args():
		add_child(IntroVideo.new())

	show_menu()
	if Game.autotest:
		print("AUTOTEST inicio")


func _load_map(k: String) -> void:
	if map:
		map.queue_free()
		remove_child(map)
	var scr: Script = load(MAP_SCRIPTS.get(k, MAP_SCRIPTS["santuario"]))
	map = scr.new()
	map.name = "Map"
	add_child(map)
	map.call("build", world_env, sun)
	var ar = map.get("arena_r")
	Game.arena_r = float(ar) if ar != null else 29.5
	if cam:
		cam.colliders = map.get("colliders")
		cam.arena_r = Game.arena_r


func _on_map(k: String) -> void:
	_load_map(k)


func _on_element(el: String) -> void:
	player.set_element(el)


func show_menu() -> void:
	if over:
		over.visible = false
	if net and net.in_game:
		net.in_game = false
		net.ready_next = false
	coop_stop()
	_clear_enemies()
	if joust:
		joust.cleanup()
		joust = null
	_c2_stop()
	_end_siege()
	# Al volver al menu no debe quedar abierta la tienda de oleadas
	if shop:
		shop.visible = false
	if pause:
		pause.visible = false
	player.visible = true
	if map.get_script().resource_path != MAP_SCRIPTS.get(Game.sel_map, ""):
		_load_map(Game.sel_map)
	player.global_position = Vector3(0, 0.1, 6)
	state = "menu"
	menu.visible = true
	menu.show_home()
	hud.visible = false
	cam.active = false
	player.input_enabled = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func start_game() -> void:
	if cam:
		cam.spect_fn = Callable()
	if hud:
		hud.set_spect(false)
	if over:
		over.visible = false
	coop_stop()
	var net_go: bool = net.connected() and net.others.size() > 0 and Game.sel_mode in ["duelo", "oleadas", "jefes", "asedio"]
	if net_go:
		if net.host:
			net.start_go()
		net.in_game = true
		net.rnd = 0
		net.ready_next = false
		net.out = []
		net.last_in = -1
		net.last_in_m = {}
	var guest_now: bool = net_go and not net.host and Game.sel_mode != "duelo"
	state = "play"
	menu.visible = false
	hud.visible = true
	if player.el != Game.sel_el:
		player.set_element(Game.sel_el)
	player.equip_weapon(Game.sel_wp)
	player.hp = player.max_hp
	player.dead = false
	player.mana = player.max_mana
	player.stam = 100.0
	player.ult = 0.0
	player.cds = {"q": 0.0, "e": 0.0}
	player.imbue_t = 0.0
	player.imb_cd = 0.0
	player.guard = 100.0
	player.guard_broken_t = 0.0
	player.sx = {}
	player.stun_t = 0.0
	player.root_t = 0.0
	player.burn = 0.0
	player.poison = 0.0
	_clear_enemies()
	corpses_clear()
	score = 0
	kills = 0
	wave = 0
	dead_t = 0.0
	wave_state = "idle"
	player.max_hp = Fighter.DUEL_HP
	shop.reset()
	shop.visible = false
	powers.reset()
	player.hp = player.max_hp
	duel_round = 0
	BotStyle.brain_init()
	# Equipos del duelo (startDuel de la web)
	var DO: Dictionary = menu.opts if menu else {}
	var offline_duel: bool = Game.sel_mode == "duelo" and not net.in_game
	duel_size = clampi(int(DO.get("size", 1)), 1, 4) if offline_duel else 1
	duel_spect = offline_duel and int(DO.get("view", 0)) == 1
	duel_load_b = []
	duel_lock_b = []
	duel_load_a = []
	var RS: Array = DO.get("riv_sel", [])
	var BS: Array = DO.get("blue_sel", [])
	for i in duel_size:
		var R: Array = RS[i] if i < RS.size() else [null, null]
		duel_load_b.append(_sel_loadout(R))
		duel_lock_b.append(R[0] != null or R[1] != null)
		if duel_spect:
			duel_load_a.append(_sel_loadout(BS[i] if i < BS.size() else [null, null]))
		elif i < duel_size - 1:
			duel_load_a.append(_rand_loadout())
	if offline_duel and not duel_spect:
		BotStyle.algo_opening(Game.sel_wp, duel_load_b, duel_lock_b, BotStyle.max_r(_wins_needed()))
	duel_a = 0
	duel_b = 0
	if joust:
		joust.cleanup()
		joust = null
	_c2_stop()
	_end_siege()
	player.visible = true
	if Game.sel_mode == "asedio":
		_load_map("asedio")
		cam.arena_r = 900.0
		cam.far = 1700.0
		if net_go:
			coop_start()
		siege = Siege.new()
		add_child(siege)
		siege.start(self)
		wave_state = "asedio"
		cam.yaw = PI
		cam.pitch = 0.28
		cam.pivot = player.global_position + Vector3(0, 1.48, 0)
		cam.active = true
		player.input_enabled = false
		hud.set_player(player)
		hud.set_wave("ASEDIO", "PRIMERA GRAN GUERRA")
		if not Game.autotest:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		return
	if Game.sel_mode == "justa":
		_load_map("liza")
		player.visible = false
		player.input_enabled = false
		cam.active = false
		hud.visible = false
		joust = Joust.new()
		add_child(joust)
		joust.start(self)
		wave_state = "justa"
		return
	if Game.sel_mode == "oleadas":
		var fm: String = Factions.FAC_MAP.get(Game.sel_fac, "santuario")
		if map.get_script().resource_path != MAP_SCRIPTS.get(fm, ""):
			_load_map(fm)
	elif map.get_script().resource_path != MAP_SCRIPTS.get(Game.sel_map, ""):
		_load_map(Game.sel_map)
	if Game.sel_mode in ["duelo", "entreno"] and not net.in_game:
		_c2_start(duel_load_b[0][0] if duel_load_b.size() > 0 else _rand_loadout()[0])
		return
	if Game.sel_mode == "duelo" and net.in_game:
		_c2_red_duelo()
		return
	if Game.sel_mode in ["duelo", "entreno"]:
		_next_duel()
	elif guest_now:
		# El invitado no crea enemigos: los manda el anfitrion
		wave = 1
		wave_state = "coop"
	elif Game.sel_mode == "jefes":
		_start_jefes()
	else:
		next_wave()
	var sp = map.get("spawn")
	if Game.sel_mode in ["duelo", "entreno"]:
		pass
	else:
		player.global_position = sp if sp is Vector3 else Vector3(0, 0.1, 6)
		player.yaw = PI
		cam.yaw = PI
	cam.pitch = 0.28
	cam.pivot = player.global_position + Vector3(0, 1.48, 0)
	cam.active = true
	player.input_enabled = true
	hud.set_player(player)
	if Game.sel_mode in ["oleadas", "jefes"]:
		_c2_puente()
	if net_go and Game.sel_mode != "duelo":
		coop_start()
		if c2 != null:
			c2.red = C2Red.new(c2, net)
	if duel_spect and Game.sel_mode == "duelo":
		player.input_enabled = false
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif not Game.autotest:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(e: InputEvent) -> void:
	if state != "play":
		return
	if joust:
		joust.input(e)
	if c2 and not e.is_action_pressed("ui_pause") and not (shop and shop.visible) and (c2.ext == null or c2.ext.activo()):
		c2.input(e)
	if e.is_action_pressed("ui_pause"):
		_pause()
	elif e is InputEventMouseButton and e.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not (duel_spect and Game.sel_mode == "duelo"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _pause() -> void:
	pause.refresh()
	pause.visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _resume() -> void:
	pause.visible = false
	get_tree().paused = false
	if state == "play" and not Game.autotest:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Musica solo en el menu (mvTick de la web): se apaga suave al jugar y vuelve al menu
func _music_tick(dt: float) -> void:
	if music == null or not _mus_ok:
		return
	var tv := 1.0 if state == "menu" else 0.0
	_mus_k += (tv - _mus_k) * minf(1.0, dt * 1.2)
	if absf(_mus_k - tv) < 0.005:
		_mus_k = tv
	music.volume_db = -10.0 + linear_to_db(maxf(0.0001, _mus_k))
	if _mus_k <= 0.0 and state != "menu" and music.playing:
		music.stream_paused = true
	if state == "menu" and music.stream_paused:
		music.stream_paused = false


func _process(dt: float) -> void:
	_music_tick(dt)
	_t += dt
	if net and menu:
		net.nav = menu._mode if state == "menu" and menu._mode in ["duelos", "oleadas", "jefes", "asedio"] else ""
	if is_instance_valid(map) and map.has_method("tick"):
		map.call("tick", dt)
	if state == "menu":
		_menu_camera()
	else:
		_tick_play(dt)
		# Observar: acelerar o terminar la ronda simulando mas pasos
		if hud and duel_spect and Game.sel_mode == "duelo" and state != "menu" and wave_state in ["duel", "duel_end"]:
			if hud.sim_skip:
				var t0 := Time.get_ticks_msec()
				while wave_state == "duel" and Time.get_ticks_msec() - t0 < 28:
					_tick_play(1.0 / 60.0)
				if wave_state != "duel":
					hud.sim_skip = false
			else:
				for i in range(1, hud.sim_speed):
					_tick_play(dt)
	if duel_spect and Game.sel_mode == "duelo" and state != "menu" and wave_state == "c2" and Game.adapta_dir == "":
		_cam_lateral(dt)
	if Game.autotest:
		_autotest(dt)
	elif Game.shots_dir != "":
		_shots(dt)
	elif Game.adapta_dir != "":
		_adapta_demo(dt)


var _ad_t := 0.0
var _vg := {}
var _vg_t := 0.0
## Prueba: avisa de enemigos vivos que llevan mucho rato sin moverse
func _vigila(dt: float) -> void:
	_vg_t += dt
	if _vg_t < 1.0:
		return
	_vg_t = 0.0
	var pt = c2.ext if c2 else null
	for e in enemies:
		if not is_instance_valid(e) or not e.alive:
			continue
		var p: Vector3 = e.global_position
		var d: Array = _vg.get(e, [p, 0])
		if (d[0] as Vector3).distance_to(p) < 0.05 and player.global_position.distance_to(p) > 2.5:
			d[1] += 1
		else:
			d = [p, 0]
		_vg[e] = d
		if d[1] == 4:
			var x = pt.gem.get(e) if pt else null
			print("QUIETO ", e.unit_name, " ", e.get("uk"), " pos=", p, " stun=", e.stun, " anim=", e.model.cur if e.model else "", " playing=", e.model.player.is_playing() if e.model and e.model.player else false, " activo=", e.model.player.active if e.model and e.model.player else false, " gem_st=", x.st if x else "-", " gem_y=", x.position.y if x else 0.0, " manda=", pt._manda(x) if x else false, " dist=", player.global_position.distance_to(p), " perch=", e.get("perch"))
var _ad_f := 0
var _ad_st := 0
var _pd_g := 0.0
var _pd_atk := 0
var _pd_n := 0
var _pd_cam := Vector3.ZERO
## Prueba: bloquea justo antes de cada golpe enemigo (parada perfecta) y contraataca
func _parry_demo(dt: float) -> void:
	var C = c2
	var mejor = null
	var bd := 99.0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var dd: float = e.global_position.distance_to(player.global_position)
			if dd < bd:
				bd = dd
				mejor = e
	if mejor == null:
		_pd_n += 1
		if _pd_n % 60 == 0 and spawn_q.is_empty():
			next_wave()
			for i in 1:
				if spawn_q.is_empty():
					break
				var k: String = spawn_q.pop_front()
				spawn_enemy(k, player.global_position + Vector3(sin(C.cam_yaw), 0, cos(C.cam_yaw)) * 4.0)
			spawn_q = []
		return
	var v: Vector3 = mejor.global_position - C.P.position
	C.cam_yaw = lerp_angle(C.cam_yaw, atan2(v.x, v.z), minf(1.0, dt * 8.0))
	# camara de lado, para ver el choque de armas
	var mid: Vector3 = (C.P.position + mejor.global_position) * 0.5 + Vector3(0, 1.1, 0)
	var lado := Vector3(-v.z, 0, v.x).normalized()
	var cp: Vector3 = mid + lado * 4.6 + Vector3(0, 0.7, 0)
	_pd_cam = cp if _pd_cam == Vector3.ZERO else _pd_cam.lerp(cp, minf(1.0, dt * 3.0))
	C.demo_vista = [_pd_cam, mid]
	# acercarse si se aleja
	if v.length() > 2.6 and C.P.atk == null and not C.P.guard:
		C.P.position += v.normalized() * dt * 3.0
	if _pd_g > 0.0:
		_pd_g -= dt
		if _pd_g <= 0.0:
			C.red_act("g", [false])
			_pd_atk = 2
		return
	if _pd_atk > 0 and C.P.atk == null:
		C.lmb_q = 0.3
		_pd_atk -= 1
	for e in enemies:
		if not is_instance_valid(e) or not e.alive or e.atk.is_empty():
			continue
		var h := float(e.atk["step"].get("hit", 0.15))
		var tti := float(e.atk["w"]) + h if float(e.atk.get("w", 0.0)) > 0.0 else h - float(e.atk["t"])
		if tti > 0.0 and tti < 0.13 and e.global_position.distance_to(player.global_position) < 4.0:
			C.red_act("g", [true])
			_pd_atk = 0
			_pd_g = 0.22
			return
## Prueba grabada: oleada 12 de la Horda contra rayo, con el aviso, el equipo y los portadores
func _adapta_demo(dt: float) -> void:
	_ad_t += dt
	if OS.get_environment("BOTS") != "":
		_bots_demo(dt)
		return
	if OS.get_environment("ULTIS") != "":
		_ultis_demo(dt)
		return
	if _ad_st == 0 and _ad_t > 7.0:
		Game.sel_mode = "oleadas"
		Game.sel_fac = "horda"
		Game.sel_el = "rayo"
		Game.sel_wp = "espada"
		if nickp:
			nickp.visible = false
		start_game()
		_ad_st = 1
		_ad_t = 0.0
		return
	if _ad_st == 1 and _ad_t > 0.5:
		_clear_enemies()
		spawn_q = []
		wave = 11
		next_wave()
		wave_state = "active"
		var fw := Vector3(sin(cam.yaw), 0, cos(cam.yaw)) if "yaw" in cam else Vector3(0, 0, -1)
		var npar := 1 if OS.get_environment("PARRY") != "" else 6
		for i in npar:
			if spawn_q.is_empty():
				break
			var k: String = spawn_q.pop_front()
			var off := Vector3((i - 2.5) * 1.8, 0, 0)
			if npar == 2:
				off = Vector3((i - 0.5) * 2.5, 0, 0)
			spawn_enemy(k, player.global_position + fw * ((4.0 if npar == 2 else 9.0) + (i % 2) * 2.0) + off)
		if npar == 1:
			spawn_q = []
		_ad_st = 2
		_ad_t = 0.0
		return
	if _ad_st == 2:
		player.hp = player.max_hp
		if _ad_t > 2.0 and _ad_t - dt <= 2.0 and hud and _adapta_txt != "":
			hud.banner("HORDA SE ADAPTA A TU RAYO", _adapta_txt, 4.5)
		if nickp:
			nickp.visible = false
		if _ad_f == 120:
			var ne := 0
			var eq := 0
			var po := 0
			for e in enemies:
				if is_instance_valid(e):
					ne += 1
					eq += 1 if e.has_meta("eq_el") else 0
					po += 1 if e.has_meta("porta") else 0
			print("ADAPTA enemigos=", ne, " equipados=", eq, " portadores=", po, " txt=", _adapta_txt)
		_ad_f += 1
		if OS.get_environment("PARRY") != "" and c2:
			_parry_demo(dt)
		_vigila(dt)
		if _ad_t > float(OS.get_environment("AD_T") if OS.get_environment("AD_T") != "" else "18"):
			get_tree().quit()


## Prueba grabada: las 4 definitivas de un elemento en un duelo real (arena, camara del juego e interfaz)
var _ul_j := 0
var _ul_t := 0.0
func _ultis_demo(dt: float) -> void:
	if _ad_st == 0 and _ad_t > 5.0:
		Game.sel_mode = "duelo"
		Game.sel_wp = "espada"
		Game.sel_el = OS.get_environment("ULTIS")
		if menu:
			menu.opts["view"] = 0
			menu.opts["size"] = 1
			menu.opts["blue_sel"] = [[Game.sel_el, "espada"]]
			menu.opts["riv_sel"] = [["fuego", "espada"]]
		if nickp:
			nickp.visible = false
		start_game()
		_ad_st = 1
		_ad_t = 0.0
		return
	if nickp:
		nickp.visible = false
	if _ad_st != 1 or c2 == null or c2.P == null or c2.EN.is_empty():
		return
	var R = c2.EN[0]
	R.pasivo = true
	R.bot = false
	c2.P.bot = false
	if c2.cuenta > 0.0:
		return
	if c2.ultis.activo() or c2.P.st == "cast" or c2.habs.U != null:
		_ul_t = 0.0
		return
	_ul_t += dt
	if _ul_t > 2.5:
		if _ul_j >= 4:
			get_tree().quit()
			return
		c2.P.hp = c2.P.hp_max
		R.hp = R.hp_max
		R.st = "idle"
		R.vel = Vector3.ZERO
		var d: Vector3 = R.position - c2.P.position
		d.y = 0.0
		if d.length() > 6.0 or d.length() < 3.0:
			R.position = c2.P.position + (d.normalized() if d.length() > 0.1 else Vector3(0, 0, -1)) * 4.5
		c2.lock = R
		c2.fijo = true
		c2.cerca = true
		print("ULTI ", _ul_j, " ", c2.ultis.nombre(Game.sel_el, "g:2:%d" % _ul_j))
		# como en el juego: la tecla R con esa definitiva equipada
		c2.P.kit["R"] = "g:2:%d" % _ul_j
		c2.P.cds["R"] = 0.0
		c2.P.st = "idle"
		c2.P.atk = null
		c2.ultis.ulti(c2.P)
		_ul_j += 1
		_ul_t = 0.0


## Observar: camara de lado, cerca de los dos luchadores
func _cam_lateral(dt: float) -> void:
	if c2 == null or c2.P == null or c2.EN.is_empty():
		return
	if c2.forc != null:
		c2.demo_vista = c2.cam_forcejeo(c2.forc["p"][0])
		return
	if OS.get_environment("DASHD") != "":
		# prueba de dashes: camara cerca, siguiendo al jugador con retraso
		var Pv: Vector3 = c2.P.position
		_dash_cam = _dash_cam.lerp(Vector3(Pv.x, 0, Pv.z), minf(1.0, dt * 3.5))
		c2.demo_vista = [_dash_vista(Pv), _dash_cam + Vector3(0, 0.95, 0)]
		return
	var R = null
	var bd := 1e9
	for e in c2.EN:
		if not e.dead and e.position.distance_to(c2.P.position) < bd:
			bd = e.position.distance_to(c2.P.position)
			R = e
	if R == null:
		R = c2.EN[0]
	var v: Vector3 = R.position - c2.P.position
	v.y = 0.0
	var mid: Vector3 = (c2.P.position + R.position) * 0.5 + Vector3(0, 1.0, 0)
	var lado := Vector3(-v.z, 0, v.x).normalized() if v.length() > 0.1 else Vector3.RIGHT
	if _pd_cam != Vector3.ZERO and lado.dot((_pd_cam - mid).normalized()) < 0.0:
		lado = -lado
	var dist := clampf(3.4 + v.length() * 0.75, 4.2, 11.0)
	var cp: Vector3 = mid + lado * dist + Vector3(0, 0.9, 0)
	# si de este lado hay un muro, la camara se pasa al otro lado; si los dos estan tapados, sube
	if c2.linea_tapada(mid, cp):
		var otro: Vector3 = mid - lado * dist + Vector3(0, 0.9, 0)
		if not c2.linea_tapada(mid, otro):
			cp = otro
		else:
			cp = mid + lado * dist * 0.6 + Vector3(0, 5.5, 0)
	_pd_cam = cp if _pd_cam == Vector3.ZERO else _pd_cam.lerp(cp, minf(1.0, dt * 2.5))
	c2.demo_vista = [_pd_cam, mid]


## Prueba grabada: duelo de dos bots con espada, camara cerca
var _choq_t := 0.0
var _dash_t := 0.0
var _dash_i := 0
var _dash_fw := Vector3(0, 0, 1)
var _dash_cam := Vector3.ZERO
var _dash_home := Vector3.ZERO

## camara de la prueba de dashes: de costado y atras, nunca encima del personaje
func _dash_vista(Pv: Vector3) -> Vector3:
	var cpos := _dash_cam + Vector3(3.2, 1.6, -3.2)
	var dh := Vector3(cpos.x - Pv.x, 0, cpos.z - Pv.z)
	if dh.length() < 3.2:
		cpos = Vector3(Pv.x, cpos.y, Pv.z) + dh.normalized() * 3.2
	return cpos
func _bots_demo(dt: float) -> void:
	if _ad_st == 0 and _ad_t > 5.0:
		Game.sel_mode = "duelo"
		Game.sel_wp = "espada"
		var els := OS.get_environment("BOTS").split(",")
		if menu:
			menu.opts["view"] = 1
			menu.opts["size"] = 1
			menu.opts["blue_sel"] = [[els[0], "espada"]]
			menu.opts["riv_sel"] = [[els[1] if els.size() > 1 else els[0], "espada"]]
		if nickp:
			nickp.visible = false
		start_game()
		_ad_st = 1
		_ad_t = 0.0
		return
	if _ad_st == 1:
		if OS.get_environment("NOHAB") != "" and c2 and c2.P and not c2.EN.is_empty():
			# prueba: pelea solo con espada, sin habilidades
			c2.P.set_meta("sin_hab", true)
			c2.EN[0].set_meta("sin_hab", true)
		if OS.get_environment("DASHD") != "" and c2 and c2.P and not c2.EN.is_empty():
			# prueba: el jugador hace dashes en las cuatro direcciones desde un punto fijo; el rival no ataca
			_dash_t += dt
			c2.EN[0].set_meta("demo_quieto", true)
			c2.P.set_meta("demo_quieto", true)
			c2.P.t_combate = c2.t_now
			if OS.get_environment("SLOW") != "":
				# camara lenta (con --fixed-fps cada cuadro avanza menos tiempo de juego)
				Engine.time_scale = float(OS.get_environment("SLOW"))
			var Pp = c2.P
			Pp.yaw = atan2(_dash_fw.x, _dash_fw.z)
			c2.EN[0].position = _dash_home + _dash_fw * 9.0
			if _dash_t > 1.5 and Pp.dash == null and Pp.atk == null:
				_dash_t = 0.0
				var fw: Vector3 = _dash_fw
				var rt := Vector3(-fw.z, 0, fw.x)
				var dirs := [fw, -rt, -fw, rt]
				var dd: Vector3 = dirs[_dash_i % 4]
				var D: Dictionary = c2.DASH[Pp.el]
				# cada dash empieza de un punto fijo para que quede centrado en la camara
				Pp.position = _dash_home - dd * float(D["d"]) * 0.5
				Pp.position.y = 0.0
				_dash_cam = _dash_home
				# la camara se ubica ya mismo (si no, por un cuadro queda pegada al personaje recien movido)
				var cp := _dash_vista(Pp.position)
				c2.demo_vista = [cp, _dash_cam + Vector3(0, 0.95, 0)]
				c2.cam.global_position = cp
				c2.cam.look_at(_dash_cam + Vector3(0, 0.95, 0))
				Pp.est = 1.0
				c2.dashear(Pp, dd)
				_dash_i += 1
		if OS.get_environment("CHOQ") != "" and c2 and c2.P and not c2.EN.is_empty():
			# prueba: fuerza un choque de espadas cada cierto tiempo
			_choq_t += dt
			var R = c2.EN[0]
			if _choq_t > 6.5 and c2.forc == null and not c2.P.dead and not R.dead:
				_choq_t = 0.0
				c2.choque(c2.P, R)
		if OS.get_environment("CAMJ") != "":
			if c2 and c2.P and not c2.EN.is_empty():
				c2.demo_vista = null
				c2.lock = c2.EN[0]
				c2.fijo = true
				c2.cerca = true
		else:
			_cam_lateral(dt)
		if c2 and c2.hud:
			c2.hud.visible = false
		if hud:
			hud.visible = false
		if nickp:
			nickp.visible = false
		if _ad_t > float(OS.get_environment("AD_T") if OS.get_environment("AD_T") != "" else "60"):
			get_tree().quit()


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
					var n := player.model.player.get_animation_list().size() if player.model.player else 0
					print("AUTOTEST modelo ", e, " animaciones ", n, " altura ", player.model.height)
				print("AUTOTEST modelos cargados")
				player.set_element("luz")
				_test_step = 10
				_test_t = 0.0
				return
				print("AUTOTEST retarget ", AnimRetarget.debug)
				var m := player.model
				if m.player:
					print("AUTOTEST anim actual=", m.player.current_animation, " reproduciendo=", m.player.is_playing(), " root=", m.player.root_node, " pista0=", m.player.get_animation("idle").track_get_path(0))
					print("AUTOTEST nodo pista ok=", m.player.get_node_or_null(m.player.root_node) != null)
				_test_step = 1
		10:
			if _test_t > 0.8:
				var sk := player.model.skel
				var y := player.model.rotation.y
				var rv := Vector3(-cos(y), 0, sin(y))
				var fv := Vector3(sin(y), 0, cos(y))
				for hn in ["RightHand", "LeftHand", "Head", "RightFoot"]:
					var hb := player.model._bone(hn)
					var hp := sk.global_transform * sk.get_bone_global_pose(hb).origin - player.global_position
					print("AUTOTEST reposo ", hn, " derecha=%.2f adelante=%.2f altura=%.2f anim=%s" % [hp.dot(rv), hp.dot(fv), hp.y, player.model.cur])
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
			_face_nearest()
			if int(_test_t * 4.0) % 2 == 0:
				player._attack(cam.yaw)
			if _test_t > 6.0 and _test_t < 6.05:
				for el in Game.EL_ORDER:
					player.el = el
					player.ult = 100.0
					player.cds = {"q": 0.0, "e": 0.0}
					abil.try_ability("q")
					abil.try_ability("e")
					abil.try_ability("r")
				print("AUTOTEST habilidades lanzadas")
			if _test_t > 7.0 and _test_t < 7.05:
				for D in Powers.DEF:
					powers.learn(D["id"], 3)
				print("AUTOTEST poderes aprendidos ", powers.L.size())
			if _test_t > 12.0:
				Game.sel_mode = "duelo"
				start_game()
				for i in 200:
					_tick_play(1.0 / 60.0)
					player._attack(cam.yaw)
				print("AUTOTEST duelo vida_rival=", enemies[0].hp if enemies.size() > 0 else -1.0, " vida=", player.hp)
				Game.sel_mode = "justa"
				start_game()
				for i in 900:
					_tick_play(1.0 / 60.0)
				print("AUTOTEST justa fase=", joust.ph if joust else "?", " pasada=", joust.pass_n if joust else -1)
				show_menu()
				Game.sel_mode = "oleadas"
				print("AUTOTEST enemigos=", enemies.size(), " muertes=", kills, " vida=", player.hp, " oleada=", wave, " proyectiles=", projs.size())
				player.sim_move = Vector2.ZERO
				print("AUTOTEST jugador en ", player.global_position)
				var wr := player.model.weapon_r
				if wr:
					var pb := player.global_basis
					var wz := wr.global_basis.z.normalized()
					print("AUTOTEST arma eje=", wz, " adelante=%.2f derecha=%.2f arriba=%.2f" % [wz.dot(player.fwd_of(player.yaw)), wz.dot(Vector3(-cos(player.yaw), 0, sin(player.yaw))), wz.y], " pos_rel=", wr.global_position - player.global_position, " anim=", player.model.cur)
				var sk := player.model.skel
				if sk:
					var rv := Vector3(-cos(player.yaw), 0, sin(player.yaw))
					var fv := player.fwd_of(player.yaw)
					for hn in ["RightHand", "LeftHand"]:
						var hb := player.model._bone(hn)
						var hp := sk.global_transform * sk.get_bone_global_pose(hb).origin - player.global_position
						print("AUTOTEST mano ", hn, " derecha=%.2f adelante=%.2f altura=%.2f" % [hp.dot(rv), hp.dot(fv), hp.y])
					var wp := player.model.weapon_r.global_position - player.global_position if player.model.weapon_r else Vector3.ZERO
					print("AUTOTEST arma pos derecha=%.2f adelante=%.2f altura=%.2f modelo_rot=%.2f yaw=%.2f" % [wp.dot(rv), wp.dot(fv), wp.y, player.model.rotation.y, player.yaw])
					var b := sk.find_bone("mixamorig_LeftArm")
					if b < 0:
						b = 5
					print("AUTOTEST hueso ", sk.get_bone_name(b), " pose=", sk.get_bone_pose_rotation(b), " reposo=", sk.get_bone_rest(b).basis.get_rotation_quaternion())
				if not is_finite(player.global_position.y) or player.global_position.y < -5.0:
					print("AUTOTEST FALLO: el jugador cayo del mapa")
				show_menu()
				Game.sel_mode = "asedio"
				start_game()
				_test_t = 0.0
				_test_step = 60
		60:
			if siege and siege.loaded:
				var t0 := Time.get_ticks_msec()
				for i in 600:
					_tick_play(1.0 / 30.0)
				var ms := (Time.get_ticks_msec() - t0) / 600.0
				print("AUTOTEST asedio agentes=", siege.A.size(), " luz=", siege.alive_n[0], " lucifer=", siege.alive_n[1], " fase=", siege.phase, " visuales=", siege.visuals.size(), " ms_por_cuadro=%.1f carga=%.1f" % [ms, _test_t])
				show_menu()
				Game.sel_mode = "duelo"
				start_game()
				var n_ok := 0
				for e in Game.EL_ORDER:
					player.set_element(e)
					player.el = e
					for i in 3:
						for j in 4:
							var foe = enemies[0] if enemies.size() > 0 else null
							if foe == null:
								continue
							foe.global_position = player.global_position + Vector3(0, 0, 3)
							foe.hp = foe.max_hp
							foe.alive = true
							player.hp = player.max_hp
							player.dead = false
							abk.cast(player, e, i, j, foe)
							foe.el = e
							abk.cast(foe, e, i, j, player)
							for f in 20:
								abil._process(1.0 / 20.0)
								_tick_play(1.0 / 20.0)
							n_ok += 1
				print("AUTOTEST habilidades probadas=", n_ok)
				show_menu()
				Game.sel_mode = "oleadas"
				_test_step = 4
			elif _test_t > 200.0:
				print("AUTOTEST FALLO: el asedio no cargo")
				_test_step = 4
		4:
			print("AUTOTEST OK")
			get_tree().quit()
			_test_step = 5


## Modo capturas: GitHub saca fotos del juego para revisar como se ve.
func _shot(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	img.save_png(Game.shots_dir.path_join(name + ".png"))
	print("CAPTURA ", name)


func _face_nearest() -> void:
	var best = null
	var bd := 1e9
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			var d: float = e.global_position.distance_to(player.global_position)
			if d < bd:
				bd = d
				best = e
	if best:
		var v: Vector3 = best.global_position - player.global_position
		cam.yaw = atan2(v.x, v.z)
		player.yaw = cam.yaw


const _MSHOTS := ["online", "duelos", "asedio", "justa", "entreno", "oleadas", "horda_bg", "jefes", "cust", "cust_w", "cust_d", "cust_ed", "cust_pk", "cfg", "cfg_c", "cfg_s"]
var _ms_i := 0


func _menu_shots() -> void:
	if _test_t < 1.5:
		return
	_test_t = 0.0
	if _ms_i > 0:
		_shot("m%02d_%s" % [_ms_i, _MSHOTS[_ms_i - 1]])
	if _ms_i >= _MSHOTS.size():
		get_tree().quit()
		return
	var k: String = _MSHOTS[_ms_i]
	match k:
		"online":
			netp.open()
		"cust_w":
			menu._cu_tab = "w"
			menu._build_panel()
		"cust_d":
			menu._cu_tab = "d"
			menu._build_panel()
		"cust_ed":
			menu._dk_ed = 0
			menu._build_panel()
		"cust_pk":
			menu._open_picker(0)
		"cfg_c":
			menu._close_picker()
			menu._cfg_tab = "c"
			menu._build_panel()
		"cfg_s":
			menu._cfg_tab = "s"
			menu._build_panel()
		"horda_bg":
			menu._bgv_set(true)
		_:
			netp.visible = false
			menu._close_picker()
			menu.open_mode(k)
	_ms_i += 1


func _shots(dt: float) -> void:
	if _test_step == 80 or _test_step == 81:
		_test_t += dt
		if _test_step == 80 and _test_t > (4.0 if _atk_n == 0 else 0.15):
			if _atk_n == 0:
				_shot("ga_0")
			player._attack(cam.yaw)
			_test_t = 0.0
			_test_step = 81
		elif _test_step == 81:
			for k in [0.06, 0.14, 0.22, 0.32]:
				if _test_t >= k and _test_t - dt < k:
					_shot("ga_%d_%d" % [_atk_n + 1, int(k * 100)])
			if _test_t > 0.34:
				_atk_n += 1
				_test_t = 0.0
				_test_step = 80
				if _atk_n >= 3:
					get_tree().quit()
		return
	if _test_step == 151:
		_test_t += dt
		var T := [_test_t - dt, _test_t]
		var at := func(x: float) -> bool: return T[0] < x and T[1] >= x
		var P: Player = player
		var aim := func() -> void:
			pass
		wave_state = "solo"
		for e in enemies:
			if is_instance_valid(e):
				e.el = P.el
				e.visible = false
				e.process_mode = Node.PROCESS_MODE_DISABLED
				e.hp = e.max_hp
				if P.has_meta("H"):
					var hh: float = P.get_meta("H")
					e.global_position = P.global_position + P.fwd_of(hh) * 4.0
		if not P.has_meta("H") and _test_t < 1.0:
			return
		if not P.has_meta("H"):
			P.set_meta("H", P.yaw)
			if "--negro" in OS.get_cmdline_user_args():
				Engine.set_meta("no_num", true)
				var c3 := Camera3D.new()
				c3.name = "CamSolo"
				add_child(c3)
				var wf0 := P.fwd_of(P.yaw)
				var wr0 := Vector3(-wf0.z, 0, wf0.x)
				var mid := P.global_position + wf0 * 2.0
				c3.fov = 50.0
				c3.global_position = mid + wr0 * 8.5 + wf0 * 1.0 + Vector3(0, 2.4, 0)
				c3.look_at(mid + Vector3(0, 1.0, 0))
				c3.current = true
				hud.visible = false
				var stack: Array = [map]
				while stack.size() > 0:
					var nd: Node = stack.pop_back()
					if nd is GeometryInstance3D or nd is GPUParticles3D or nd is CPUParticles3D:
						(nd as Node3D).visible = false
					for ch in nd.get_children():
						stack.append(ch)
				var ev := Environment.new()
				ev.background_mode = Environment.BG_COLOR
				ev.background_color = Color(0.02, 0.02, 0.025)
				ev.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
				ev.ambient_light_color = Color(0.55, 0.55, 0.6)
				ev.ambient_light_energy = 0.9
				ev.tonemap_mode = Environment.TONE_MAPPER_FILMIC
				ev.glow_enabled = true
				ev.glow_intensity = 0.9
				ev.glow_bloom = 0.15
				world_env.environment = ev
		var H: float = P.get_meta("H")
		var cs := get_node_or_null("CamSolo") as Camera3D
		if cs:
			var hf := P.fwd_of(H)
			var hr := Vector3(-hf.z, 0, hf.x)
			var tg: Vector3 = Vector3(P.global_position.x, 0, P.global_position.z) + hf * (2.0 if _test_t > 15.5 else 0.0)
			var dd := 6.0 if _test_t > 15.5 else 4.6
			var cp: Vector3 = tg + hr * dd + Vector3(0, 1.7, 0)
			if not cs.has_meta("ok"):
				cs.set_meta("ok", true)
				cs.global_position = cp
			cs.global_position = cs.global_position.lerp(cp, minf(1.0, dt * 2.5))
			cs.look_at(Vector3(cs.global_position.x, 1.05, cs.global_position.z) - hr * dd)
		var front := _test_t < 15.0
		var tc: float = H + PI - 0.75 if front else H + PI * 0.5
		cam.yaw = lerp_angle(cam.yaw, tc, minf(1.0, dt * (2.0 if front else 4.0)))
		cam.zoom_t = 0.62 if front else 0.45
		var wf := P.fwd_of(H)
		var wr := Vector3(-wf.z, 0, wf.x)
		var w := Vector3.ZERO
		if _test_t > 2.0 and _test_t < 4.5:
			w = wf
		elif _test_t > 4.5 and _test_t < 5.4:
			w = wr
		elif _test_t > 5.4 and _test_t < 6.3:
			w = -wr
		elif _test_t > 6.9 and _test_t < 7.4:
			w = wf
		var cf := P.fwd_of(cam.yaw)
		var cr := Vector3(-cf.z, 0, cf.x)
		P.sim_move = Vector2(w.dot(cr), w.dot(cf))
		if _test_t > 9.0 and P.atk.is_empty() and P.dash.is_empty():
			P.yaw = lerp_angle(P.yaw, H, minf(1.0, dt * 6.0))
		if at.call(7.0):
			Input.action_press("k_dash")
		if at.call(7.2):
			Input.action_release("k_dash")
		if at.call(8.5):
			P.sim_jump = true
		for x in [10.0, 10.45, 10.9, 11.35]:
			if at.call(x):
				aim.call()
				P._attack(H)
		P.sim_block = _test_t > 12.6 and _test_t < 14.0
		if at.call(14.6):
			P._imbue()
		if at.call(16.0):
			aim.call()
			P.cds["q"] = 0.0
			var cyq: float = cam.yaw
			cam.yaw = H
			P.yaw = H
			abil.try_ability("q")
			cam.yaw = cyq
		if at.call(19.5):
			aim.call()
			P.cds["e"] = 0.0
			var cye: float = cam.yaw
			cam.yaw = H
			P.yaw = H
			abil.try_ability("e")
			cam.yaw = cye
		if at.call(23.0):
			aim.call()
			P.ult = 100.0
			var cyr: float = cam.yaw
			cam.yaw = H
			P.yaw = H
			abil.try_ability("r")
			cam.yaw = cyr
		P.hp = P.max_hp
		P.stam = 100.0
		for x in [1.5, 3.0, 5.0, 7.0, 9.0, 12.0, 17.0]:
			if at.call(x):
				print("SOLO t=", x, " pos=", P.global_position, " yaw=", P.yaw, " H=", P.get_meta("H"), " cam=", get_viewport().get_camera_3d().name, " ", get_viewport().get_camera_3d().global_position)
		if _test_t > 28.0:
			get_tree().quit()
		return
	if _test_step == 150:
		_test_t += dt
		var T := [_test_t - dt, _test_t]
		var at := func(x: float) -> bool: return T[0] < x and T[1] >= x
		var foe = null
		for e in enemies:
			if e is Fighter and is_instance_valid(e) and e.alive:
				foe = e
		if foe:
			var d: Vector3 = foe.global_position - player.global_position
			d.y = 0
			var yw := atan2(d.x, d.z)
			if player.atk.is_empty():
				player.yaw = yw
			cam.yaw = lerp_angle(cam.yaw, yw, minf(1.0, dt * 3.0))
			if at.call(1.6) or at.call(12.0):
				player.global_position = foe.global_position - d.normalized() * 2.4
		for x in [2.0, 2.45, 2.9, 3.35, 3.8, 12.5, 12.95, 13.4, 13.85]:
			if at.call(x):
				player._attack(player.yaw)
		if at.call(5.0):
			player.cds["q"] = 0.0
			abil.try_ability("q")
		if at.call(7.5):
			player.cds["e"] = 0.0
			abil.try_ability("e")
		if at.call(10.0):
			player.ult = 100.0
			abil.try_ability("r")
		if foe and foe.hp < foe.max_hp * 0.3:
			foe.hp = foe.max_hp * 0.6
		if player.hp < 40.0:
			player.hp = 80.0
		if _test_t > 16.0:
			get_tree().quit()
		return
	if _test_step == 143:
		_test_t += dt
		var T := [_test_t - dt, _test_t]
		var at := func(x: float) -> bool: return T[0] < x and T[1] >= x
		for e in enemies:
			if e is Fighter and is_instance_valid(e):
				e.global_position = Vector3(0, 0, 40)
		var seq := [[1.0, Vector2(0, 1), "adelante"], [2.5, Vector2(0, -1), "atras"], [4.0, Vector2(1, 0), "derecha"], [5.5, Vector2(-1, 0), "izquierda"], [7.0, Vector2(0, -1), "atras_guardia"]]
		for q in seq:
			if T[1] >= float(q[0]) and T[1] < float(q[0]) + 1.5:
				player.sim_move = q[1]
				player.sim_block = str(q[2]).ends_with("guardia")
			if at.call(float(q[0]) + 0.9):
				_shot("gow_" + str(q[2]))
		if at.call(8.6):
			player.sim_move = Vector2.ZERO
			player.sim_block = false
			player._start_dash(-Vector3(sin(cam.yaw), 0, cos(cam.yaw)))
		if at.call(8.75):
			_shot("gow_esquive_atras")
		if _test_t > 9.2:
			get_tree().quit()
		return
	if _test_step == 142:
		_test_t += dt
		var T := [_test_t - dt, _test_t]
		var at := func(x: float) -> bool: return T[0] < x and T[1] >= x
		for e in enemies:
			if e is Fighter and is_instance_valid(e):
				e.global_position = player.global_position + Vector3(0, 0, 30.0)
		# Camara de costado mirando al jugador
		cam.yaw = PI * 0.5
		player.yaw = 0.0
		var M: CharacterModel = player.model
		if at.call(1.0):
			print("ANIM modelo=", M.kind, " clips=", M.player.get_animation_list())
		# Combo de 3 golpes con ataques reales
		for x in [2.0, 2.4, 2.8]:
			if at.call(x):
				player._attack(player.yaw)
		var tA: float = _test_t - 2.0
		if tA > 0.0 and tA < 3.0 and int((tA - dt) / 0.12) != int(tA / 0.12):
			_shot("anim_%s_atk_%02d" % [M.kind, int(tA / 0.12)])
		for g in 4:
			if T[1] > 9.0 + g and T[1] < 10.0 + g:
				M._gk = g
				M._g_lb = 99.0
				M.drive("guardias", float(RG_BLKV_T[g]))
			if at.call(9.6 + g):
				_shot("anim_%s_guardia_%d" % [M.kind, g])
		if _test_t > 13.5:
			get_tree().quit()
		return
	if _test_step == 141:
		_test_t += dt
		var T := [_test_t - dt, _test_t]
		var at := func(x: float) -> bool: return T[0] < x and T[1] >= x
		if at.call(1.2):
			for i in 3:
				spawn_enemy("grunt", player.global_position + Vector3(-3.0 + i * 3.0, 0, 9.0 + (i % 2) * 1.5))
		for e in enemies:
			if e is Fighter and is_instance_valid(e):
				e.global_position = player.global_position + Vector3(1.5, 0, 7.0)
		cam.yaw = 0.0
		player.yaw = 0.0
		if at.call(1.5):
			player._imbue()
		for x in [2.2, 2.8]:
			if at.call(x):
				_shot("vff_arma_%d" % int(x * 10))
		if at.call(3.0):
			abil._fuego_q()
		for x in [3.15, 3.3, 3.6, 4.0]:
			if at.call(x):
				_shot("vff_q_%d" % int(x * 100))
		if at.call(5.0):
			abil._fuego_e()
		for x in [5.2, 5.5, 6.2]:
			if at.call(x):
				_shot("vff_e_%d" % int(x * 100))
		if at.call(7.0):
			abil._fuego_r()
		for x in [7.5, 7.95, 8.3, 9.0]:
			if at.call(x):
				_shot("vff_r_%d" % int(x * 100))
		if at.call(10.0):
			abk.call("_fuego_0_3", player, null)
		for x in [10.5, 11.0]:
			if at.call(x):
				_shot("vff_ll_%d" % int(x * 100))
		if at.call(12.0):
			player._start_dash(Vector3(1, 0, 0))
		for x in [12.15, 12.5]:
			if at.call(x):
				_shot("vff_d_%d" % int(x * 100))
		if _test_t > 13.0:
			get_tree().quit()
		return
	if _test_step == 140:
		_test_t += dt
		var T := [_test_t - dt, _test_t]
		var at := func(x: float) -> bool: return T[0] < x and T[1] >= x
		if at.call(1.2):
			for i in 3:
				spawn_enemy("grunt", player.global_position + Vector3(-3.0 + i * 3.0, 0, 7.0 + (i % 2) * 1.5))
			print("VFX enemigos ", enemies.size())
		for e in enemies:
			if e is Fighter and is_instance_valid(e):
				e.global_position = player.global_position + Vector3(1.5, 0, 5.0)
		cam.yaw = 0.0
		player.yaw = 0.0
		if at.call(1.5):
			player._imbue()
		for x in [1.7, 1.9, 2.6, 2.9]:
			if at.call(x):
				_shot("vfx_carga_%d" % int(x * 10))
		if at.call(3.0):
			abil._rayo_q()
		for x in [3.03, 3.1, 3.2]:
			if at.call(x):
				_shot("vfx_q_%d" % int(x * 100))
		if at.call(4.0):
			VfxRayo.get_for(self).shock(player.global_position, 4.0)
		for x in [4.15, 4.4]:
			if at.call(x):
				_shot("vfx_onda_%d" % int(x * 100))
		if at.call(5.0):
			abil._rayo_r()
		for x in [5.25, 5.4, 5.9]:
			if at.call(x):
				_shot("vfx_r_%d" % int(x * 100))
		if at.call(8.0):
			abil._rayo_e()
		for x in [8.05, 8.2]:
			if at.call(x):
				_shot("vfx_e_%d" % int(x * 100))
		if at.call(8.6):
			_shot("vfx_cuerpo")
		if _test_t > 9.0:
			get_tree().quit()
		return
	if _test_step >= 120 and _test_step < 130:
		_test_t += dt
		if _test_step == 120:
			if _atk_el == "host" and net.connected() and net.others.size() > 0 and _test_t > 2.0:
				start_game()
				_test_t = 0.0
				_test_step = 121
			elif _atk_el != "host" and state == "play":
				_test_t = 0.0
				_test_step = 121
			elif _test_t > 40.0:
				print("COOPTEST sin conexion ", net.state, " ", net.err, " otros=", net.others.size())
				get_tree().quit()
		elif _test_step == 121 and c2 != null and c2.red != null:
			_c2_red_prueba(dt)
		elif _test_step == 121:
			# Pelea sola: mira al enemigo mas cercano y ataca
			var tg = _near_enemy(player.global_position)
			if tg and not player.dead:
				var d: Vector3 = tg.global_position - player.global_position
				d.y = 0
				cam.yaw = atan2(d.x, d.z)
				player.sim_move = Vector2(0, 1) if d.length() > 2.2 else Vector2.ZERO
				if d.length() < 3.0 and int(_test_t * 3.0) != int((_test_t - dt) * 3.0):
					player._attack(cam.yaw)
			else:
				player.sim_move = Vector2.ZERO
			for k in [6.0, 14.0, 24.0]:
				if _test_t >= k and _test_t - dt < k:
					_shot("coop_%s_%d" % [_atk_el, int(k)])
					var ne := 0
					for e in enemies:
						if is_instance_valid(e) and e.alive:
							ne += 1
					print("COOPTEST ", _atk_el, " t=", int(k), " oleada=", wave, " estado=", wave_state, " enemigos=", ne, " companeros=", mates.size(), " vida=", int(player.hp), " puntos=", score)
					if siege:
						var na := 0
						for a in siege.A:
							if a.has_n:
								na += 1
						print("COOPTEST asedio ", _atk_el, " cargado=", siege.loaded, " invitado=", siege.guest, " t=", snappedf(siege.t, 0.1), " fase=", siege.phase, " sincronizados=", na, "/", siege.A.size(), " luz=", siege.alive_n[0], " lucifer=", siege.alive_n[1])
			if siege and siege.loaded and _test_t > 8.0 and _test_t - dt <= 8.0 and "--fin" in OS.get_cmdline_user_args():
				if not siege.cin.is_empty():
					siege._cine_end()
				siege.cin0 = true
				siege.intro_done = true
				if siege.intro_set:
					siege.intro_set = false
					siege._shield_mesh(false)
					cam.fp_body = false
					cam.zoom_t = CameraRig.CAM_DEF
				# Prueba del circulo compartido: los dos junto a un orco con la batalla ya abierta
				for a in siege.A:
					if a.team == 1 and a.alive and a.type == "o_gue":
						player.global_position = Vector3(a.x + (2.0 if _atk_el == "guest" else 0.0), 0.1, a.z + 4.0)
						break
				if _atk_el == "host":
					siege.cin0 = true
					siege.intro_done = true
					siege.phase = 2
					siege.hold_done = true
					siege.endgame = true
					siege.eg_t0 = siege.t
			if siege and _test_t > 40.0 and _test_t - dt <= 40.0:
				print("COOPTEST duelo ", _atk_el, " rival=", siege.duel_real != null, " circulo=", not siege.ring.is_empty(), " compartido=", siege._share, " reales=", enemies.size())
				_shot("coop_duelo_" + _atk_el)
			if siege and _atk_el == "guest" and int(_test_t * 2.0) != int((_test_t - dt) * 2.0):
				for o in siege.each(player.global_position.x, player.global_position.z - 1.0, 4.0):
					if o.team == 1 and o.alive:
						siege.damage(o, 30.0, true)
						break
			if _test_t > (44.0 if "--fin" in OS.get_cmdline_user_args() else 26.0):
				get_tree().quit()
		return
	if _test_step >= 110 and _test_step < 120:
		_test_t += dt
		if _test_step == 110 and _test_t > 2.0:
			for e in enemies:
				if is_instance_valid(e):
					e.queue_free()
			enemies.clear()
			var ks := ["horda.goblin", "horda.orco", "horda.ogro", "camelot.arquero", "horda.chaman", "elfos_sol.arquero", "enanos.guerrero", "camelot.soldado", "horda.arquero", "demonios.demonio"]
			var pp := player.global_position
			for i in ks.size():
				var f := Fighter.new()
				add_child(f)
				f.setup_troop(self, ks[i], 7, pp + Vector3(-11.0 + i * 2.4, 0, -9.0))
				f.passive = true
				f.yaw = 0.0
				enemies.append(f)
			cam.yaw = PI
			_test_t = 0.0
			_test_step = 111
		elif _test_step == 111 and _test_t > 2.5:
			_shot("razas")
			for e in enemies:
				if is_instance_valid(e) and e.alive:
					e.hp = 1.0
					e._die_now()
			_test_t = 0.0
			_test_step = 112
		elif _test_step == 112 and _test_t > 4.0:
			_shot("razas_cuerpos")
			get_tree().quit()
		elif _test_step == 112 and _test_t > 2.2 and _test_t - dt <= 2.2:
			var nmx := 0
			for e in enemies:
				if is_instance_valid(e) and e.mx_d > 0.0:
					nmx += 1
			print("RAZAS muertes mixamo=", nmx)
			_shot("razas_muertes")

		return
	if _test_step >= 100 and _test_step < 110:
		_test_t += dt
		var tw: Dictionary = map.towers[1]
		if _test_step == 100 and _test_t > 5.0:
			_shot("cl_0")
			var b: Vector3 = map.tor_world(tw, 0, 3.7)
			player.global_position = Vector3(b.x, 0.05, b.z)
			cam.yaw = atan2(tw["x"] - b.x, tw["z"] - b.z)
			player.sim_move = Vector2(0, 1)
			_test_t = 0.0
			_test_step = 101
		elif _test_step == 101:
			for k in [0.8, 1.6, 2.6]:
				if _test_t >= k and _test_t - dt < k:
					_shot("cl_up%d" % int(k * 10))
			if player.climb.is_empty() and player.global_position.y > float(tw["top"]) - 0.5 and _test_t > 0.5:
				player.sim_move = Vector2.ZERO
				_test_t = 0.0
				_test_step = 102
			elif _test_t > 8.0:
				_shot("cl_fail")
				get_tree().quit()
		elif _test_step == 102 and _test_t > 0.8:
			_shot("cl_top")
			var o: Vector3 = map.tor_world(tw, 0, 5) - Vector3(tw["x"], 0, tw["z"])
			cam.yaw = atan2(o.x, o.z)
			player.sim_move = Vector2(0, 1)
			_test_t = 0.0
			_test_step = 103
		elif _test_step == 103 and _test_t > 1.2:
			_shot("cl_down")
			get_tree().quit()
		return
	if _test_step == 90:
		_test_t += dt
		_menu_shots()
		return
	if _test_step >= 70 and _test_step <= 72:
		_test_t += dt
		if _test_step == 70 and _test_t > 3.0:
			_shot("p0_juego")
			process_mode = Node.PROCESS_MODE_ALWAYS
			_pause()
			_test_t = 0.0
			_test_step = 71
		elif _test_step == 71 and _test_t > 0.6:
			_shot("p1_pausa")
			_resume()
			process_mode = Node.PROCESS_MODE_INHERIT
			duel_a = 3
			_game_over(true)
			_test_t = 0.0
			_test_step = 72
		elif _test_step == 72 and _test_t > 0.6:
			_shot("p2_fin")
			get_tree().quit()
		return
	_test_t += dt
	match _test_step:
		0:
			if _test_t > 2.0 and "--pause" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 70
				return
			if _test_t > 1.0 and "--cooptest" in OS.get_cmdline_user_args():
				var A := OS.get_cmdline_user_args()
				var i := A.find("--cooptest")
				var role: String = A[i + 1]
				var mode: String = A[i + 3] if A.size() > i + 3 else "oleadas"
				Game.sel_mode = mode
				Game.sel_fac = A[i + 4] if A.size() > i + 4 else "camelot"
				Game.cfg["nick"] = "HOST" if role == "host" else "INVITADO"
				if OS.get_environment("EL_" + role) != "":
					Game.sel_el = OS.get_environment("EL_" + role)
				net.join(A[i + 2], role == "host")
				_atk_el = role
				_test_t = 0.0
				_test_step = 120
				return
			if _test_t > 2.0 and "--razas" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_map = "santuario"
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 110
				return
			if _test_t > 2.0 and "--fp" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_el = "rayo"
				Game.sel_wp = "martillo"
				start_game()
				_test_t = 0.0
				_test_step = 135
				return
			if _test_t > 2.0 and "--gow" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_el = "aire"
				Game.sel_wp = "espada"
				Game.sel_map = "santuario"
				start_game()
				_test_t = 0.0
				_test_step = 143
				return
			if _test_t > 2.0 and "--video" in OS.get_cmdline_user_args():
				var A := OS.get_cmdline_user_args()
				Game.sel_mode = "entreno"
				Game.sel_el = A[A.find("--video") + 1]
				Game.sel_wp = "espada"
				Game.sel_map = "santuario"
				start_game()
				_test_t = 0.0
				_test_step = 151 if "--solo" in A else 150
				return
			if _test_t > 2.0 and "--anim" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_el = "rayo" if "--rayo" in OS.get_cmdline_user_args() else "fuego"
				Game.sel_wp = "espada"
				Game.sel_map = "santuario"
				start_game()
				_test_t = 0.0
				_test_step = 142
				return
			if _test_t > 2.0 and "--vfxf" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_el = "fuego"
				Game.sel_wp = "espada"
				Game.sel_map = "santuario"
				start_game()
				_test_t = 0.0
				_test_step = 141
				return
			if _test_t > 2.0 and "--vfx" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_el = "rayo"
				Game.sel_wp = "espada"
				Game.sel_map = "santuario"
				start_game()
				_test_t = 0.0
				_test_step = 140
				return
			if _test_t > 2.0 and "--centro" in OS.get_cmdline_user_args():
				_test_t = 0.0
				_test_step = 137
				return
			if _test_t > 2.0 and "--publico" in OS.get_cmdline_user_args():
				_test_t = 0.0
				_test_step = 134
				return
			if _test_t > 2.0 and "--choque" in OS.get_cmdline_user_args():
				Game.sel_mode = "asedio"
				Game.sel_el = "rayo"
				Game.sel_wp = "espada"
				Game.cfg["tr"] = 0
				start_game()
				_test_t = 0.0
				_test_step = 136
				return
			if _test_t > 2.0 and "--caidos" in OS.get_cmdline_user_args():
				Game.sel_mode = "asedio"
				Game.cfg["tr"] = 0
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 133
				return
			if _test_t > 2.0 and "--duelo" in OS.get_cmdline_user_args():
				Game.sel_mode = "asedio"
				Game.cfg["tr"] = 0
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 132
				return
			if _test_t > 2.0 and "--etapas" in OS.get_cmdline_user_args():
				Game.sel_mode = "asedio"
				Game.cfg["tr"] = 0
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 131
				return
			if _test_t > 2.0 and "--asedio" in OS.get_cmdline_user_args():
				Game.sel_mode = "asedio"
				Game.cfg["tr"] = 0
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 130
				return
			if _test_t > 2.0 and "--justa" in OS.get_cmdline_user_args():
				Game.sel_mode = "justa"
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 42
				return
			if _test_t > 2.0 and "--climb" in OS.get_cmdline_user_args():
				Game.sel_mode = "oleadas"
				Game.sel_fac = "horda"
				Game.sel_map = "bastion"
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 100
				return
			if _test_t > 2.0 and "--ia" in OS.get_cmdline_user_args() and not has_meta("ia0"):
				set_meta("ia0", true)
				var A := OS.get_cmdline_user_args()
				Game.sel_mode = "duelo"
				for a in A:
					if a in ["duelo", "oleadas", "jefes"]:
						Game.sel_mode = a
				Game.sel_el = "luz"
				Game.sel_wp = "espada"
				Game.sel_fac = "horda"
				for a in A:
					if a.begins_with("fac="):
						Game.sel_fac = a.substr(4)
				for a in A:
					if a.begins_with("size="):
						menu.opts["size"] = int(a.substr(5))
					if a == "obs":
						menu.opts["view"] = 1
					if a.begins_with("map="):
						Game.sel_map = a.substr(4)
					if a.begins_with("el="):
						Game.sel_el = a.substr(3)
				start_game()
				_test_t = 0.0
				_test_step = 999
				player.input_enabled = false
				player.max_hp = 999999.0
				player.hp = 999999.0
				Fighter.STAT.clear()
				set_meta("ia_t", 0.0)
			if _test_t > 2.0 and "--atk" in OS.get_cmdline_user_args():
				Game.sel_mode = "entreno"
				Game.sel_el = "rayo"
				Game.sel_wp = "espada"
				for a in OS.get_cmdline_user_args():
					if a in Game.WP_ORDER:
						Game.sel_wp = a
					if a in Game.EL_ORDER:
						Game.sel_el = a
				Game.sel_map = "santuario"
				for a in OS.get_cmdline_user_args():
					if a in ["santuario", "elfo", "camelot"]:
						Game.sel_map = a
					if a == "oleadas":
						Game.sel_mode = "oleadas"
					if Factions.FAC_MAP.has(a):
						Game.sel_fac = a
				for a in OS.get_cmdline_user_args():
					if a in ["sl", "cl", "el"]:
						Game.cust_of(Game.sel_el)["sw"] = a
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_atk_n = 0
				_test_t = 0.0
				_test_step = 80
				return
			if _test_t > 4.0 and "--menus" in OS.get_cmdline_user_args():
				_shot("m0_home")
				_test_t = 0.0
				_test_step = 90
				return
			if _test_t > 4.0 and Game.shots_siege:
				Game.sel_mode = "asedio"
				start_game()
				_test_t = 0.0
				_test_step = 43
				return
			if _test_t > 4.0 and Game.shots_part2:
				cust.open("fuego")
				_test_t = 0.0
				_test_step = 44
				return
			if _test_t > 4.0:
				_shot("01_menu")
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 1
		1:
			if _test_t > 1.2:
				_shot("02_juego")
				_test_t = 0.0
				_test_step = 2
		2:
			_face_nearest()
			if _test_t > 7.5:
				_shot("03_enemigos")
				_test_t = 0.0
				_test_step = 3
		3:
			_face_nearest()
			player.sim_move = Vector2(0, 1)
			if _test_t > 1.0:
				player.sim_move = Vector2.ZERO
				player._attack(cam.yaw)
				_test_t = 0.0
				_test_step = 4
		4:
			if _test_t > 0.18:
				_shot("04_ataque")
				cam.zoom_t = 1.0
				cam.pitch = 0.45
				player.ult = 100.0
				abil.try_ability("r")
				_test_t = 0.0
				_test_step = 5
		5:
			if _test_t > 1.2:
				_shot("05_vista_lejana")
				abil.try_ability("q")
				cam.yaw += PI * 0.5
				cam.zoom_t = 0.36
				cam.pitch = 0.1
				_test_t = 0.0
				_test_step = 6
		6:
			if _test_t > 0.8:
				_shot("06_lateral")
				cam.yaw += PI * 0.5
				_test_t = 0.0
				_test_step = 7
		7:
			if _test_t > 0.6:
				_shot("07_frente")
				_clear_enemies()
				wave_state = "idle"
				cam.zoom_t = 0.55
				cam.zoom = 0.55
				cam.pitch = 0.15
				_atk_list = ["luz", "rayo"]
				_test_t = 0.0
				_test_step = 20
		20:
			if _atk_list.is_empty():
				player.lock_yaw = false
				_map_list = ["elfo", "camelot"]
				_test_step = 30
				return
			var el: String = _atk_list.pop_front()
			player.set_element(el)
			player.model.set_weapon("espada", el)
			player.yaw = cam.yaw + PI * 0.5
			player.lock_yaw = true
			_atk_el = el
			_atk_n = 0
			_test_t = 0.0
			_test_step = 21
		21:
			if _test_t > 0.6:
				player.atk = {}
				player.combo_t = 0.0 if _atk_n == 0 else 1.0
				var y0 := player.yaw
				player._attack(y0)
				player.yaw = y0
				_test_t = 0.0
				_test_step = 22
		30:
			if _map_list.is_empty():
				_test_step = 40
				_test_t = 0.0
				shop.orbs = 60
				wave = 3
				shop.open()
				return
			var mk: String = _map_list.pop_front()
			_load_map(mk)
			_atk_el = mk
			_test_t = 0.0
			_test_step = 31
		31:
			if _test_t > 1.5:
				_shot("m_%s_1" % _atk_el)
				cam.zoom_t = 1.0
				cam.zoom = 1.0
				cam.pitch = 0.35
				cam.yaw += PI
				_test_t = 0.0
				_test_step = 32
		32:
			if _test_t > 1.0:
				_shot("m_%s_2" % _atk_el)
				_test_step = 30
		40:
			if _test_t > 0.6:
				_shot("s_tienda")
				shop.visible = false
				pause.visible = true
				_test_t = 0.0
				_test_step = 41
		41:
			if _test_t > 0.5:
				_shot("s_pausa")
				get_tree().quit()
				_test_step = 99
		44:
			if _test_t > 0.8:
				_shot("s_personalizar")
				cust.visible = false
				Game.sel_mode = "justa"
				start_game()
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				_test_t = 0.0
				_test_step = 42
		42:
			if joust and joust.ph == "charge":
				joust.P["imp"] = maxf(float(joust.P["imp"]), 85.0)
			if joust:
				if _test_t > 4.5 and _test_t - get_process_delta_time() <= 4.5:
					_shot("j_1_listos")
				if _test_t > 7.0 and _test_t - get_process_delta_time() <= 7.0:
					_shot("j_2_carga")
				if joust.ph == "ready" and _atk_el != "ready" and joust.t > 1.0:
					_atk_el = "ready"
					joust._choose(0)
					joust._choose(2)
					_shot("j_3_postura")
				if joust.ph == "inst":
					joust.lmb = true
				if joust.ph == "imp" and _atk_el != "imp":
					_atk_el = "imp"
					_shot("j_4_impacto")
				if joust.ph == "after" and _atk_el == "imp" and joust.after > 1.5:
					_atk_el = "after"
					_shot("j_5_despues")
				if joust.ph == "ready" and joust.pass_n == 2 and _atk_el == "after":
					_atk_el = "p2"
					_shot("j_6_pasada2")
			if _test_t > 30.0 and "--justa" in OS.get_cmdline_user_args():
				get_tree().quit()
			if _test_t > 24.0 and Game.shots_part2:
				Game.sel_mode = "oleadas"
				get_tree().quit()
				_test_step = 99
			elif _test_t > 24.0:
				Game.sel_mode = "asedio"
				start_game()
				_test_t = 0.0
				_test_step = 43
		134:
			_pub_test()
		137:
			var ms := ["bastion", "liza", "camelot", "elfo", "santuario"]
			var i := int(_test_t / 4.0)
			if i >= ms.size():
				get_tree().quit()
			elif int((_test_t - get_process_delta_time()) / 4.0) != i or _test_t < get_process_delta_time() * 1.5:
				Game.sel_map = ms[i]
				_load_map(ms[i])
				menu.visible = false
				hud.visible = false
				var c: Camera3D = get_node_or_null("PubCam")
				if c == null:
					c = Camera3D.new()
					c.name = "PubCam"
					add_child(c)
				c.make_current()
				c.global_position = Vector3(0, 4.5, 7)
				c.look_at(Vector3(0, 0.3, 0))
			elif fmod(_test_t, 4.0) > 3.0 and fmod(_test_t - get_process_delta_time(), 4.0) <= 3.0:
				_shot("centro_" + ms[i])
		136:
			if siege and siege.loaded and _sgk == 0:
				_sgk = 1
				siege.cin0 = true
				siege.intro_done = false
				siege.phase = 2
				siege.hold = 25.0
				player.max_hp = 99999
				player.hp = 99999
				var pp := player.global_position
				var k := 0
				for a in siege.A:
					if a.team == 1 and a.alive and not a.big and a.role != "arch" and k < 6:
						a.x = pp.x - 3.0 + k
						a.z = pp.z - 4.0
						k += 1
				for i in 90:
					siege.tick(1.0 / 30.0)
				var C = siege.clash_e
				print("CHOQUE arma=", player.weapon, " modelo=", player.model.kind, " clash=", C != null, " real=", C != null and C.real != null, " lock=", siege.lock_move())
				if C and C.real:
					print("CHOQUE dist=", snappedf(C.real.global_position.distance_to(player.global_position), 0.01), " anim=", C.real.model.cur)
			if _sgk == 1 and siege.clash_e and siege.clash_e.real and int(_test_t) != int(_test_t - get_process_delta_time()):
				var F = siege.clash_e.real
				print("CHOQUE t=", int(_test_t), " anim=", F.model.cur, " atk=", not F.atk.is_empty(), " hp_pl=", int(player.hp), " fps=", Engine.get_frames_per_second())
			if _sgk == 1 and _test_t > 14.0:
				_sgk = 2
				var C2 = siege.clash_e
				if C2 and C2.real:
					print("CHOQUE luego anim=", C2.real.model.cur, " atk=", not C2.real.atk.is_empty())
				_shot("ch1")
				get_tree().quit()
		135:
			var at := func(k: float) -> bool: return _test_t >= k and _test_t - get_process_delta_time() < k
			if _test_t > 2.0:
				cam.zoom_t = 0.0
				cam.zoom = 0.0
				cam.pitch = 0.35
			if at.call(4.0):
				_shot("f1_martillo")
				player.equip_weapon("lanza")
			if at.call(6.0):
				_shot("f2_lanza")
				player.equip_weapon("espada")
			if at.call(8.0):
				_shot("f3_espada")
			if at.call(9.0):
				_shot("f4_espada_b")
				get_tree().quit()
		133:
			if siege and siege.loaded:
				_sg_caidos(dt)
			elif _test_t > 300.0:
				get_tree().quit()
		132:
			if siege and siege.loaded:
				_sg_test3(dt)
			elif _test_t > 300.0:
				get_tree().quit()
		131:
			if siege and siege.loaded:
				_sg_test2(dt)
			elif _test_t > 300.0:
				get_tree().quit()
		130:
			if siege and siege.loaded:
				_sg_test(dt)
			elif _test_t > 300.0:
				get_tree().quit()
		43:
			if siege and siege.loaded:
				if _atk_el != "sg":
					_atk_el = "sg"
					_test_t = 0.0
					_shot("a_1_inicio")
				if _test_t > 0.2 and _test_t - get_process_delta_time() <= 0.2:
					cam.yaw = PI * 0.75
					cam.pitch = 0.35
				if _test_t > 1.0 and _test_t - get_process_delta_time() <= 1.0:
					_shot("a_2_ejercito")
				if _test_t > 1.2 and _test_t - get_process_delta_time() <= 1.2:
					for i in 900:
						siege.tick(1.0 / 30.0)
					cam.yaw = PI
					cam.pitch = 0.2
				if _test_t > 2.5 and _test_t - get_process_delta_time() <= 2.5:
					_shot("a_3_choque")
				if _test_t > 3.5:
					Game.sel_mode = "oleadas"
					get_tree().quit()
					_test_step = 99
			elif _test_t > 300.0:
				get_tree().quit()
				_test_step = 99
		22:
			for k in [0.08, 0.16, 0.3]:
				if _test_t >= k and _test_t - get_process_delta_time() < k:
					_shot("g_%s_golpe%d_%d" % [_atk_el, _atk_n + 1, int(k * 100)])
			if _test_t > 0.45:
				_atk_n += 1
				_test_t = 0.0
				_test_step = 21 if _atk_n < 3 else 20


# ------------------------------------------------------------------
# Combate y oleadas (updateWaves, nextWave, planWave de la web)
# ------------------------------------------------------------------

var _sgk := 0


var _sur_t := 0.0
var corpses: Node3D
static var _blood_tex: Texture2D


## Mancha de sangre (bloodTex de la web)
static func blood_tex() -> Texture2D:
	if _blood_tex:
		return _blood_tex
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var dx := x - 64.0
			var dy := y - 64.0
			var d := sqrt(dx * dx + dy * dy)
			var a := atan2(dy, dx)
			var r := 40.0 + sin(a * 3.0 + 1.0) * 7.0 + cos(a * 5.0) * 4.0
			var k := clampf((r + 3.0 - d) / 6.0, 0.0, 1.0)
			var g := clampf(1.0 - d / 60.0, 0.0, 1.0)
			var al := k * lerpf(0.0, 0.97, minf(1.0, g * 1.6))
			img.set_pixel(x, y, Color(0.21, 0.012, 0.016, al))
	for i in 7:
		var a := randf() * TAU
		var rr := 46.0 + randf() * 10.0
		var cx := 64.0 + cos(a) * rr
		var cy := 64.0 + sin(a) * rr
		var rad := 2.0 + randf() * 3.5
		for y in range(int(cy - rad - 1), int(cy + rad + 2)):
			for x in range(int(cx - rad - 1), int(cx + rad + 2)):
				if x >= 0 and y >= 0 and x < 128 and y < 128 and Vector2(x - cx, y - cy).length() <= rad:
					img.set_pixel(x, y, Color(0.19, 0.01, 0.012, 0.9))
	_blood_tex = ImageTexture.create_from_image(img)
	return _blood_tex


## El cuerpo se queda en el suelo con su charco (corpseKeep de la web)
func corpse_keep(f) -> void:
	if f.model == null or not is_instance_valid(f.model):
		return
	if corpses == null or not is_instance_valid(corpses):
		corpses = Node3D.new()
		add_child(corpses)
	var m: CharacterModel = f.model
	var xf := m.global_transform
	m.get_parent().remove_child(m)
	corpses.add_child(m)
	m.global_transform = xf
	f.model = null
	var hb := m._bone("Hips") if m.skel else -1
	var hp: Vector3 = (m.skel.global_transform * m.skel.get_bone_global_pose(hb)).origin if hb >= 0 else xf.origin
	var mk := str(m.kind)
	var sz := (1.3 + randf() * 0.6) * (1.5 if mk.begins_with("race_ogro") else (0.8 if mk.begins_with("race_duende") else 1.0)) * maxf(0.6, m.scale.x)
	var bl := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(sz, sz)
	bl.mesh = pm
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = blood_tex()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.roughness = 0.28
	mat.metallic = 0.05
	mat.render_priority = 1
	bl.material_override = mat
	bl.rotation.y = randf() * TAU
	corpses.add_child(bl)
	bl.global_position = Vector3(hp.x, xf.origin.y + 0.03, hp.z)


func corpses_clear() -> void:
	if corpses and is_instance_valid(corpses):
		corpses.queue_free()
	corpses = null


## Puestos alrededor del jugador para los que pelean cuerpo a cuerpo (surSlots)
func _sur_slots() -> void:
	var L := []
	var pp := player.global_position
	for e in enemies:
		if not is_instance_valid(e) or not (e is Fighter):
			continue
		e.slot_a = NAN
		if not e.alive or e.is_boss or e.get("rem") or e.weapon == "arco":
			continue
		var d := Vector2(e.position.x - pp.x, e.position.z - pp.z)
		if d.length() > 18.0:
			continue
		L.append([atan2(d.x, d.y), e])
	if L.is_empty():
		return
	L.sort_custom(func(a, b): return a[0] < b[0])
	var st := TAU / L.size()
	var sx := 0.0
	var sz := 0.0
	for i in L.size():
		sx += sin(float(L[i][0]) - i * st)
		sz += cos(float(L[i][0]) - i * st)
	var b := atan2(sx, sz)
	for i in L.size():
		L[i][1].slot_a = b + i * st


func _sg_test(_dt: float) -> void:
	var at := func(k: float) -> bool: return _test_t >= k and _test_t - get_process_delta_time() < k
	if _sgk == 0:
		_sgk = 1
		_test_t = 0.0
	if at.call(2.0):
		_shot("s1_intro_cine")
	if at.call(6.0):
		_shot("s2_intro_arqueros")
	if at.call(9.0):
		_shot("s3_primera_persona")
	if at.call(9.5):
		while siege.phase < 1:
			siege.tick(1.0 / 30.0)
		player.blocking = true
		player.sim_block = true
	if at.call(10.5):
		_shot("s4_escudos_arriba")
	if at.call(11.0):
		var n := 0
		while siege.phase < 2 and n < 6000:
			siege.tick(1.0 / 30.0)
			n += 1
		print("SGTEST fase=", siege.phase, " hold=", siege.hold, " ticks=", n)
	if at.call(13.0):
		_shot("s5_choque_cine")
	if at.call(17.5):
		print("SGTEST qte=", siege.qte.size(), " clash=", siege.clash_e != null, " hold=", siege.hold)
		_shot("s6_qte")
	if at.call(18.0):
		player.sim_block = false
		player.blocking = false
		var n := 0
		while siege.hold > 0.0 and n < 3000:
			siege.tick(1.0 / 30.0)
			n += 1
		print("SGTEST fin carga endgame=", siege.endgame, " intro_set=", siege.intro_set)
	if at.call(20.0):
		_shot("s7_formacion_rota")
	if at.call(23.0):
		print("SGTEST duelo=", siege.duel_real != null, " reales=", siege.reals.size(), " ayuda=", siege.duel_help != null)
		_shot("s8_duelo")
	if at.call(23.5):
		var d0 := 0
		for a in siege.A:
			if not a.alive:
				d0 += 1
		var n2 := 0
		while n2 < 600:
			siege.tick(1.0 / 30.0)
			n2 += 1
		var d1 := 0
		for a in siege.A:
			if not a.alive:
				d1 += 1
		print("SGTEST caidos antes=", d0, " despues=", d1, " sin_dano_bots=", siege.no_bot_dmg(), " vivo=", not player.dead)
	if at.call(25.0):
		_shot("s9_caidos")
		get_tree().quit()


func _pub_test() -> void:
	var at := func(k: float) -> bool: return _test_t >= k and _test_t - get_process_delta_time() < k
	var see := func(p: Vector3, l: Vector3) -> void:
		menu.visible = false
		hud.visible = false
		var c: Camera3D = get_node_or_null("PubCam")
		if c == null:
			c = Camera3D.new()
			c.name = "PubCam"
			c.fov = 55.0
			add_child(c)
		c.make_current()
		c.global_position = p
		c.look_at(l)
	if at.call(0.5):
		Game.sel_map = "bastion"
		_load_map("bastion")
	if at.call(3.0):
		see.call(Vector3(8, 9, 50), Vector3(-6, 4, 63))
	if at.call(5.0):
		_shot("p1_bastion")
		for ca in map.find_children("*", "CrowdAnim", true, false):
			ca.wave = 0.6
			ca._tick(0.016)
		CrowdAnim.hype = 1.0
	if at.call(7.0):
		_shot("p2_bastion_ola")
		CrowdAnim.hype = 0.0
		Game.sel_map = "liza"
		_load_map("liza")
	if at.call(10.0):
		see.call(Vector3(-14, 4, 4), Vector3(-25, 3, 18))
	if at.call(12.0):
		_shot("p3_justa")
	if at.call(14.0):
		_shot("p4_justa_luego")
		get_tree().quit()


func _sg_caidos(_dt: float) -> void:
	if _sgk == 0:
		_sgk = 1
		_test_t = 0.0
		siege.cin0 = true
		siege.intro_done = true
		siege.phase = 2
		siege.hold_done = true
		siege.endgame = true
		siege.eg_t0 = siege.t
		player.max_hp = 99999
		player.hp = 99999
		var dead := func() -> Array:
			var c := [0, 0]
			for a in siege.A:
				if not a.alive and a.real == null:
					c[a.team] += 1
			return c
		var d0: Array = dead.call()
		for i in 3000:
			siege.tick(1.0 / 30.0)
			if i % 600 == 0:
				var en := [0, 0]
				for a in siege.A:
					if a.alive and a.eng:
						en[a.team] += 1
				print("SGCAIDOS i=", i, " enganchados=", en, " dead=", dead.call(), " att_t=", snappedf(siege.att_t, 0.1))
		var d1: Array = dead.call()
		print("SGCAIDOS sin_dano_bots=", siege.no_bot_dmg(), " luz ", d0[0], "->", d1[0], " lucifer ", d0[1], "->", d1[1])
		# Camara sobre el caido mas reciente
		var best = null
		for a in siege.A:
			if not a.alive and a.real == null and (best == null or a.dead_t < best.dead_t) and a.dead_t > 1.5:
				best = a
		if best:
			player.global_position = Vector3(best.x, 0.1, best.z + 3.5)
			cam.yaw = PI
			cam.pitch = 0.45
			print("SGCAIDOS dk=", best.dk, " t=", snappedf(best.dead_t, 0.1))
	if _test_t > 4.0 and _sgk == 1:
		_sgk = 2
		_shot("c1_caidos")
		get_tree().quit()


func _sg_test3(_dt: float) -> void:
	var at := func(k: float) -> bool: return _test_t >= k and _test_t - get_process_delta_time() < k
	if _sgk == 0:
		_sgk = 1
		_test_t = 0.0
		siege.cin0 = true
		siege.intro_done = true
		siege.phase = 2
		siege.hold_done = true
		siege.endgame = true
		siege.eg_t0 = siege.t
		# Lleva al jugador junto a un orco de la horda
		for a in siege.A:
			if a.team == 1 and a.alive and a.type == "o_gue":
				player.global_position = Vector3(a.x, 0.1, a.z + 4.0)
				break
		cam.yaw = PI
		cam.pitch = 0.3
	if at.call(3.0):
		print("SGTEST3 reales=", siege.reals.size(), " duelo=", siege.duel_real != null, " ring=", not siege.ring.is_empty(), " parejas=", siege.pairs.size())
		_shot("d1_duelo")
		player.hurt_n = 0
		player.max_hp = 99999
		player.hp = 99999
	if at.call(13.0):
		print("SGTEST3 duelo 10 s: golpes al jugador=", player.hurt_n)
	if at.call(13.5):
		if siege.duel_real:
			siege.duel_real.hp = 0.0
			siege.duel_real._die_now()
		# Ahora contra un ogro: debe entrar un aliado (2 vs 1)
		for a in siege.A:
			if a.team == 1 and a.alive and a.big and a.real == null:
				player.global_position = Vector3(a.x, 0.1, a.z + 5.0)
				siege.duel_real = siege._make_real(a, 0.0)
				siege.ring = {}
				break
		# Un soldado de la Luz cerca para que pueda ayudar
		for a in siege.A:
			if a.team == 0 and a.alive and a.role != "arch":
				a.x = player.global_position.x + 3.0
				a.z = player.global_position.z + 3.0
				break
	if at.call(18.0):
		print("SGTEST3 parejas=", siege.pairs.size())
	if at.call(19.0):
		# Esperar a que los ejercitos choquen y pararse cerca de una pelea
		var n := 0
		var eng := 0
		while n < 2400:
			siege.tick(1.0 / 30.0)
			n += 1
			if n % 150 == 0:
				eng = 0
				for a in siege.A:
					if a.team == 0 and a.alive and a.tgt != null:
						eng += 1
				if eng > 40:
					break
		for a in siege.A:
			if a.team == 0 and a.alive and a.tgt != null and a.role != "arch":
				player.global_position = Vector3(a.x + 12.0, 0.1, a.z + 6.0)
				break
		print("SGTEST3 trabados=", eng, " ticks=", n)
		player.hurt_n = 0
		player.max_hp = 99999
		player.hp = 99999
	if at.call(23.0):
		print("SGTEST3 parejas tras choque=", siege.pairs.size())
		print("SGTEST3 golpes al jugador en 4 s=", player.hurt_n)
		var pp := player.global_position
		var c0 := 0
		var c1 := 0
		var c2 := 0
		for o in siege.each(pp.x, pp.z, 30.0):
			if o.team != 0 or not o.alive:
				continue
			c0 += 1
			if o.tgt != null:
				c1 += 1
				if Vector2(o.tgt.x - o.x, o.tgt.z - o.z).length() <= 3.5:
					c2 += 1
		print("SGTEST3 cerca luz=", c0, " con objetivo=", c1, " pegados=", c2, " endgame=", siege.endgame, " jugador=", pp)
		_shot("d3_parejas")
		cam.pitch = 0.75
		cam.zoom_t = 1.0
		print("SGTEST3 ogro duelo=", siege.duel_real.sg_type if siege.duel_real else "ninguno", " ayuda=", siege.duel_help != null, " reales=", siege.reals.size())
		_shot("d2_ogro")
		for n in AnimRetarget._all_nodes(self):
			if n is GeometryInstance3D and n.is_visible_in_tree() and (n as Node3D).global_position.distance_to(player.global_position) < 12.0:
				var ab: AABB = (n as VisualInstance3D).get_aabb()
				var sz: Vector3 = ab.size * (n as Node3D).global_basis.get_scale()
				if sz.x > 4.0 and sz.z > 4.0:
					print("SGTEST3 grande ", n.get_path(), " ", n.get_class(), " ", sz)
	if at.call(23.5):
		get_tree().quit()


func _sg_test2(_dt: float) -> void:
	var at := func(k: float) -> bool: return _test_t >= k and _test_t - get_process_delta_time() < k
	if _sgk == 0:
		_sgk = 1
		_test_t = 0.0
		siege.cin0 = true
		siege.intro_done = true
		siege.phase = 2
		siege.hold_done = true
		siege.endgame = true
		siege.eg_t0 = siege.t
		siege.cav.start()
		print("SGTEST2 caballeria")
	if at.call(0.8):
		_shot("c1_muerte")
	if at.call(5.5):
		_shot("c2_cine_arqueros")
	if at.call(8.5):
		_shot("c3_cine_carga")
	if at.call(12.5):
		print("SGTEST2 fase=", siege.cav.ph, " jinetes=", siege.cav.M.size())
		_shot("c4_galope")
	if at.call(14.0):
		siege.cav._swing()
	if at.call(14.15):
		_shot("c5_tajo")
	if at.call(16.0):
		var ok: bool = siege.sky_start()
		print("SGTEST2 cielo=", ok)
	if at.call(17.5):
		_shot("k1_cine_cielo")
	if at.call(21.0):
		print("SGTEST2 cielo fase=", siege.sky.ph, " enemigos=", siege.sky.E.size(), " aliados=", siege.sky.AL.size())
		_shot("k2_combate")
	if at.call(21.5):
		siege.sky._lances()
	if at.call(22.0):
		_shot("k3_lanzas")
	if at.call(23.0):
		siege.sky.kills = 14
		for e in siege.sky.E:
			e["hp"] = 0.0
	if at.call(26.0):
		print("SGTEST2 jefe=", not siege.sky.boss.is_empty(), " fase=", siege.sky.ph)
		_shot("k4_jefe")
	if at.call(26.5):
		if not siege.sky.boss.is_empty():
			siege.sky._hurt_e(siege.sky.boss, 99999.0, true)
	if at.call(30.0):
		print("SGTEST2 tras jefe fase=", siege.sky.ph)
		_shot("k5_picada")
	if at.call(30.5):
		siege.sky._impact()
	if at.call(33.0):
		_shot("k6_victoria")
	if at.call(40.0):
		print("SGTEST2 fin over=", siege.over)
		_shot("k7_final")
	if at.call(46.0):
		_shot("k8_resultado")
		get_tree().quit()


func _clear_enemies() -> void:
	if abil:
		abil.clear()
	for a in duel_allies:
		if is_instance_valid(a):
			a.queue_free()
	duel_allies.clear()
	for e in enemies:
		if is_instance_valid(e):
			e.queue_free()
	enemies.clear()
	for p in projs:
		if is_instance_valid(p):
			p.queue_free()
	projs.clear()
	if hud:
		hud.set_wave("", "")


func plan_wave(n: int) -> Dictionary:
	var i := (n - 1) % 10
	var cnt := mini(20, 2 + n + n / 2)
	var q: Array = []
	if Game.sel_mode == "jefes" or i == 9:
		q.append("boss")
		for k in mini(8, 2 + n / 5):
			q.append("grunt" if k % 3 != 2 else "caster")
		return {"t": "JEFE", "s": "COLOSO", "q": q, "cap": 7}
	for k in cnt:
		var r := randf()
		if n >= 3 and r < 0.12 + n * 0.01:
			q.append("brute")
		elif n >= 2 and r < 0.38:
			q.append("caster")
		else:
			q.append("grunt")
	if i == 4 or i == 8:
		for k in 3:
			q.append("grunt")
		return {"t": "OLEADA %d" % n, "s": "ASALTO", "q": q, "cap": 8}
	return {"t": "OLEADA %d" % n, "s": "LA HORDA", "q": q, "cap": 6}


func next_wave() -> void:
	wave += 1
	var P := Factions.plan(Game.sel_fac, wave) if Game.sel_mode == "oleadas" else plan_wave(wave)
	if adapta == null:
		adapta = Adapta.new(self)
	_adapta_txt = adapta.nueva(wave, Game.sel_el)
	spawn_q = P["q"]
	spawn_cap = P["cap"]
	wave_state = "inter"
	wave_timer = 3.4
	Sfx.play("wave")
	if Game.sel_mode == "oleadas" and Game.sel_fac == "horda":
		Sfx.play("orco_guerra", -3.0)
	if coop_on and not coop_guest:
		net.ev({"k": "wv", "n": wave, "t": P["t"], "s": P["s"]})
	if hud:
		hud.banner(P["t"], P["s"])


func spawn_enemy(kind: String, at = null) -> Node3D:
	var p: Vector3
	var sp_l = map.get("spawn_pts") if is_instance_valid(map) else null
	if at == null and sp_l is Array and not sp_l.is_empty():
		p = sp_l[randi() % sp_l.size()]
		p.x += randf_range(-2.0, 2.0)
		p.z += randf_range(-2.0, 2.0)
	elif at == null:
		var ps := PORTALS.duplicate()
		var pp := player.global_position
		ps.sort_custom(func(a, b): return Vector2(b.x - pp.x, b.z - pp.z).length() < Vector2(a.x - pp.x, a.z - pp.z).length())
		p = ps[randi() % 2]
		p.x += randf_range(-1.5, 1.5)
		p.z += randf_range(-1.5, 1.5)
	else:
		p = at
	if "." in kind:
		var f := Fighter.new()
		add_child(f)
		f.setup_troop(self, kind, maxi(1, wave), p)
		if adapta:
			adapta.equipar(f)
		if is_instance_valid(map) and map.has_method("perch_try"):
			map.perch_try(f, player)
		if shop.bl.has("deb"):
			f.hp *= 0.85
			f.max_hp = f.hp
		enemies.append(f)
		if f.is_boss and hud:
			hud.banner(f.unit_name, "JEFE")
		return f
	var e := Enemy.new()
	add_child(e)
	e.setup(kind, maxi(1, wave), self, p)
	enemies.append(e)
	return e


func _start_jefes() -> void:
	_clear_enemies()
	player.global_position = Vector3(0, 0.1, 11)
	var f := Fighter.new()
	add_child(f)
	f.setup_general(self, Vector3(0, 0, -11))
	enemies.append(f)
	wave = 1
	wave_state = "boss"
	if hud:
		hud.banner("EL GENERAL DEL NORTE", "SENOR DEL NORTE")


## Ronda del duelo por equipos (updateDuel de la web)
func _duel_team_tick(dt: float, b_alive: int) -> void:
	if duel_intro > 0.0:
		duel_intro -= dt
		for f in enemies + duel_allies:
			if is_instance_valid(f):
				f.abil_cd = maxf(f.abil_cd, 1.0)
		if not duel_spect:
			player.global_position.x = minf(player.global_position.x, -12.0)
		if duel_intro <= 0.0 and hud:
			hud.banner("PELEA", "")
			Sfx.play("chime")
		return
	var a_alive := 0 if (player.dead or duel_spect) else 1
	for a in duel_allies:
		if is_instance_valid(a) and a.alive:
			a_alive += 1
	if a_alive > 0 and b_alive > 0:
		return
	var win := b_alive == 0
	if win:
		duel_a += 1
	else:
		duel_b += 1
	if hud:
		hud.banner(("GANA AZUL" if win else "GANA ROJO") if duel_spect else ("RONDA GANADA" if win else "RONDA PERDIDA"), "")
	Sfx.play("wave")
	if not duel_spect:
		BotStyle.commit()
		_algo_end(win)
	wave_state = "duel_end"
	duel_t = 2.2


## Equipo elegido en el menu, con azar donde no se eligio (selLoadout)
func _sel_loadout(R: Array) -> Array:
	var el = R[0] if R.size() > 0 else null
	var wp = R[1] if R.size() > 1 else null
	if Game.sel_mode in ["duelo", "oleadas", "jefes"]:
		wp = "espada"
	var els: Array = Game.EL_ORDER.filter(func(k): return k != "magia")
	if el == null:
		el = els[randi() % els.size()]
	if wp == "baculo" and el != "magia":
		wp = null
	if wp == null:
		var ws: Array = Game.WP_ORDER.filter(func(k): return k != "baculo" or el == "magia")
		wp = ws[randi() % ws.size()]
	return [el, wp]


## Elemento y arma al azar para un rival (randLoadout de la web, sin magia)
func _rand_loadout() -> Array:
	var els: Array = Game.EL_ORDER.filter(func(k): return k != "magia")
	var el: String = els[randi() % els.size()]
	var ws: Array = Game.WP_ORDER.filter(func(k): return k != "baculo" or el == "magia")
	return [el, ws[randi() % ws.size()]]


## Fin de ronda del duelo: el algoritmo ajusta a los rivales
func _algo_end(won: bool) -> void:
	if Game.sel_mode != "duelo" or net.in_game:
		return
	var hl := 0.0
	for e in enemies:
		if is_instance_valid(e) and e.alive:
			hl += e.hp
	BotStyle.algo_adapt(won, {"M": BotStyle.max_r(_wins_needed()), "round": duel_round, "a": duel_a, "b": duel_b, "duel_hp": player.max_hp, "pl_hp": player.hp, "hp_left": hl}, duel_load_b, duel_lock_b)


func _wins_needed() -> int:
	var r := int(menu.opts.get("rounds", 3)) if menu else 3
	return r if r > 0 else 1 << 30


func _revive_player() -> void:
	player.hp = player.max_hp
	player.dead = false
	player.stam = 100.0
	player.guard = 100.0
	player.guard_broken_t = 0.0
	player.cds = {"q": 0.0, "e": 0.0}
	player.sx = {}
	if player.model:
		player.model.cur = ""
		player.model.play("idle", 0.1)
	dead_t = 0.0


## Fin de partida (gameOver y duelOver de la web)
func _game_over(win: bool) -> void:
	if Game.sel_mode == "duelo":
		BotStyle.commit()
	wave_state = "over"
	player.input_enabled = false
	var lab := "OLEADA"
	var val := str(maxi(1, wave))
	if Game.sel_mode in ["duelo", "entreno"]:
		lab = "RONDAS"
		val = "%d : %d" % [duel_a, duel_b]
	elif Game.sel_mode == "jefes":
		lab = "FASE"
		val = "1"
	var ttl := ("GANA AZUL" if win else "GANA ROJO") if (Game.sel_mode == "duelo" and duel_spect) else ("VICTORIA" if win else "DERROTA")
	over.show_result(ttl, win, lab, val, kills, score)


func _net_round_wait() -> void:
	wave_state = "net_wait"
	net.ready_next = true
	duel_t = 0.0
	if hud:
		hud.banner("ESPERANDO AL RIVAL", "RONDA %d" % (duel_round + 1))


## El anfitrion pulso comenzar: el invitado entra al mismo modo y mapa.
func net_start(go: Dictionary) -> void:
	var m := str(go.get("mode", "duelo"))
	if not m in ["duelo", "oleadas", "jefes", "asedio"]:
		m = "duelo"
	Game.sel_mode = m
	var mk := str(go.get("map", Game.sel_map))
	if Game.MAPS.has(mk):
		Game.sel_map = mk
	var fk := str(go.get("fac", ""))
	if Factions.FAC.has(fk):
		Game.sel_fac = fk
	if go.has("dif"):
		Game.cfg["dif"] = int(go["dif"])
	menu.visible = false
	if netp:
		netp.visible = false
	start_game()


## El invitado sigue la pestana del menu del anfitrion (navFollow)
## Estado de la sala en el menu (netUI y lobBtn de la web)
func _net_ui() -> void:
	var gw: bool = net.connected() and not net.host
	if menu.guest_wait != gw:
		menu.guest_wait = gw
		menu.refresh_panel()
	if net.connected():
		menu.set_online_text("SALA %s · %d/%d" % [net.code.to_upper(), 1 + net.others.size(), net.cap()])
	else:
		menu.set_online_text("EN LÍNEA")


## TU NOMBRE (nickOpen de la web)
func open_nick() -> void:
	nickp.open()


func net_nav(nv: String) -> void:
	if state != "menu" or not menu.visible:
		return
	var m: String = {"duelos": "duelos", "oleadas": "oleadas", "jefes": "jefes", "asedio": "asedio"}.get(nv, "")
	if m != "" and menu._mode != m:
		menu.open_mode(m)


## Eventos del rival (netApply de la web).
func net_event(e: Dictionary) -> void:
	if e.has("c2"):
		if c2 != null and c2.red != null:
			c2.red.ev(net.opp_id, e)
		return
	var g = _ghost()
	var k := str(e.get("k", ""))
	if k == "d":
		var o := {"dot": int(e.get("dot", 0)) == 1, "cat": "ability" if int(e.get("dot", 0)) == 1 else "melee"}
		if float(e.get("s", 0)) > 0.0:
			o["stun"] = float(e["s"])
		if float(e.get("l", 0)) > 0.0:
			o["lift"] = float(e["l"])
		player.hurt_ab(float(e.get("d", 0)), g, o)
	elif k == "rt":
		player.root_t = maxf(player.root_t, float(e.get("t", 1.5)))
	elif k == "pr":
		player.stun_t = maxf(player.stun_t, 0.75)
		player.atk = {}
		if g:
			Fx.number(self, g.global_position + Vector3(0, 2.3, 0), "BLOQUEO PERFECTO", Color8(0xbf, 0xe6, 0xff))
	elif g == null or not g.alive:
		return
	elif k == "a":
		g.ghost_attack(e.get("s", 0))
	elif k == "ab":
		var a := str(e.get("a", "q"))
		var i: int = {"q": 0, "e": 1, "r": 2}.get(a, 0)
		var ab: Array = net.opp().get("ab", [0, 0, 0])
		abk.cast(g, g.el, i, int(ab[i]) if ab.size() > i else 0, player)
	elif k == "sh":
		if g.model:
			g.model.play("slash", 0.06, 2.0)
		Sfx.play("bow")


func _ghost():
	for e in enemies:
		if is_instance_valid(e) and e is Fighter and e.net_ghost:
			return e
	return null


func _next_duel() -> void:
	duel_round += 1
	_clear_enemies()
	if net.in_game:
		var P := net.opp()
		var gel := str(P.get("el", "luz"))
		var gwp := str(P.get("wp", "espada"))
		if not Game.EL.has(gel):
			gel = "luz"
		if not Player.WP.has(gwp):
			gwp = "espada"
		var g := Fighter.new()
		add_child(g)
		g.net_ghost = true
		var sd := -1.0 if net.host else 1.0
		g.setup(self, gel, gwp, Vector3(-sd * 13.0, 0, 0))
		player.global_position = Vector3(sd * 13.0, 0.1, 0)
		player.yaw = PI * 0.5 if sd < 0.0 else -PI * 0.5
		cam.yaw = player.yaw
		enemies.append(g)
		wave_state = "duel"
		dead_t = 0.0
		if hud:
			hud.banner("RONDA %d" % duel_round, "EN LÍNEA")
		return
	if duel_load_b.is_empty():
		duel_load_b = [_rand_loadout()]
	for a in OS.get_cmdline_user_args():
		if a.begins_with("wp="):
			duel_load_b[0][1] = a.substr(3)
	# Como la web: tu en (-13, 0, 0) mirando a los rivales en (13, z)
	player.global_position = Vector3(-13, 0.1, 0)
	player.yaw = PI * 0.5
	cam.yaw = PI * 0.5
	var n := duel_load_b.size()
	var nA := n if duel_spect else duel_load_a.size()
	for i in nA:
		var z: float = (i - (n - 1) / 2.0) * 2.6 if duel_spect else (floor(i / 2.0) + 1.0) * 2.6 * (-1.0 if i % 2 == 1 else 1.0)
		var al := Fighter.new()
		add_child(al)
		al.team = "A"
		al.is_ally = true
		al.setup(self, duel_load_a[i][0], duel_load_a[i][1], Vector3(-13, 0, z))
		al.yaw = PI * 0.5
		duel_allies.append(al)
	var f: Fighter = null
	for i in n:
		var z2 := (i - (n - 1) / 2.0) * 2.6
		f = Fighter.new()
		add_child(f)
		f.setup(self, duel_load_b[i][0], duel_load_b[i][1], Vector3(13, 0, z2))
		f.yaw = -PI * 0.5
		var tro: Dictionary = menu.opts if menu else {}
		f.passive = Game.sel_mode == "entreno" and not bool(tro.get("tr_atk", true))
		f.train_blk = Game.sel_mode == "entreno" and not f.passive and bool(tro.get("tr_blk", false))
		if f.train_blk:
			f.no_ab = true
		if Game.sel_mode == "entreno":
			f.hp = 100000.0
			f.max_hp = 100000.0
		enemies.append(f)
	if duel_spect:
		player.dead = true
		player.hp = 0.0
		player.global_position = Vector3(0, -50, 0)
		player.visible = false
	duel_intro = 2.2
	if hud:
		hud.set_spect(duel_spect)
	if duel_spect:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		cam.spect_fn = func() -> Array:
			var L := []
			for fq in enemies + duel_allies:
				if is_instance_valid(fq) and fq.alive:
					L.append(fq.global_position)
			return L
	else:
		cam.spect_fn = Callable()
	wave_state = "duel"
	if hud:
		var wn := _wins_needed()
		hud.banner("RONDA FINAL" if wn < (1 << 29) and duel_a == wn - 1 and duel_b == wn - 1 else "RONDA %d" % duel_round, "")


func enemy_shoot(from: Vector3, dir: Vector3, speed: float, dmg: float, c: Color, r: float, net_echo := true) -> void:
	if net_echo and coop_on and not coop_guest:
		var v := dir.normalized() * speed
		net.ev({"k": "esh", "x": snappedf(from.x, 0.01), "y": snappedf(from.y, 0.01), "z": snappedf(from.z, 0.01), "dx": snappedf(v.x, 0.01), "dy": snappedf(v.y, 0.01), "dz": snappedf(v.z, 0.01), "dm": int(round(dmg)), "c": c.to_rgba32() >> 8, "r": r})
	var pr := Projectile.new()
	add_child(pr)
	pr.setup(self, from, dir, speed, dmg, c, r, true)
	Sfx.play("shoot", -6.0)
	projs.append(pr)


func player_shoot(from: Vector3, dir: Vector3, speed: float, dmg: float, c: Color) -> void:
	var pr := Projectile.new()
	add_child(pr)
	pr.setup(self, from, dir, speed, dmg, c, 0.22, false)
	projs.append(pr)


## Multiplicador de dano del jugador con las mejoras de la tienda.
func dmg_k(o: Dictionary) -> float:
	if o.get("dot", false) or o.get("from_enemy", false):
		return 1.0
	var k := 1.0
	var mm: Dictionary = shop.m
	if o.get("src", "") == "melee":
		k *= 1.0 + 0.02 * Game.card_lv(player, "filo")
	else:
		k *= 1.0 + 0.03 * Game.card_lv(player, "imp")
	if Game.sel_mode != "oleadas":
		return k
	if o.get("src", "") == "melee":
		k *= 1.0 + float(mm["dmg"])
	else:
		k *= 1.0 + float(mm["ab"])
	if shop.bl.has("fur"):
		k *= 1.25
	if player.hp < player.max_hp * 0.4:
		k *= 1.0 + float(mm["low"])
	return k


func power_k(e, o: Dictionary) -> float:
	if Game.sel_mode != "oleadas" or o.get("from_enemy", false):
		return 1.0
	return powers.out_k(e, o)


func shake(v: float) -> void:
	cam.shake = maxf(cam.shake, v)


func on_enemy_killed(e) -> void:
	kills += 1
	CrowdAnim.hype = minf(1.0, CrowdAnim.hype + 0.35)
	var ov := maxi(1, int(round(int(e.def["score"]) / 5.0 * powers.orb_k())))
	shop.orbs += ov
	if coop_on and not coop_guest and Game.sel_mode == "oleadas":
		net.ev({"k": "orb", "v": ov, "x": snappedf(e.global_position.x, 0.1), "z": snappedf(e.global_position.z, 0.1)})
	if Game.sel_mode == "oleadas":
		powers.on_kill(e)
	score += int(e.def["score"])
	Fx.burst(self, e.center(), e.def["glow"], 24, 6.0, 0.6)


func on_player_dead() -> void:
	dead_t = 0.0
	if shop.rev > 0 and Game.sel_mode == "oleadas":
		shop.rev -= 1
		player.dead = false
		player.hp = player.max_hp * 0.35
		player.inv = 2.0
		Fx.pillar(self, player.global_position, Color8(0xff, 0xe2, 0x7a), 1.4, 10.0, 0.8)
		if hud:
			hud.banner("SEGUNDA OPORTUNIDAD", "")
		return
	if Game.sel_mode == "duelo" and not net.in_game:
		return
	if Game.sel_mode in ["duelo", "entreno"]:
		duel_b += 1
		_algo_end(false)
	if hud:
		if Game.sel_mode == "duelo":
			hud.banner("DERROTA", "RONDA %d" % duel_round)
		else:
			hud.banner("HAS CAIDO", "OLEADA %d   PUNTOS %d" % [wave, score])


func _end_siege() -> void:
	if siege:
		siege.cleanup()
		siege = null
	if cam:
		cam.arena_r = Game.arena_r
		cam.far = 600.0


## Fin de la justa (jsFinish): VICTORIA o DERROTA con pasadas y puntos
func joust_over(win: bool, lab: String, val: String, how: String, pts: String) -> void:
	wave_state = "over"
	over.show_result("VICTORIA" if win else "DERROTA", win, lab, val, 0, 0, [[val, lab], [how, "VICTORIA POR"], [pts, "PUNTOS"]])


## Combate nuevo (el del prototipo): cuerpo sin skin, espada y su sistema de duelo
func _c2_start(riv: String) -> void:
	player.visible = false
	player.input_enabled = false
	cam.active = false
	var difs := ["facil", "normal", "dificil"]
	c2 = Combate2.new()
	add_child(c2)
	var md := "practica" if Game.sel_mode == "entreno" else "duelo"
	var mi_el: String = Game.sel_el
	if duel_spect and duel_load_a.size() > 0:
		mi_el = str(duel_load_a[0][0])
	if not mi_el in Combate2.ELEMS:
		mi_el = "aire"
	if not riv in Combate2.ELEMS:
		riv = Combate2.ELEMS[randi() % Combate2.ELEMS.size()]
	# duelo por equipos: rivales y aliados del combate nuevo
	var rivs := []
	var alis := []
	if md == "duelo" and duel_size > 1:
		for L in duel_load_b:
			rivs.append(str(L[0]))
		for i in duel_load_a.size():
			if duel_spect and i == 0:
				continue
			alis.append(str(duel_load_a[i][0]))
	c2.start(self, mi_el, riv, md, difs[clampi(int(Game.cfg.get("dif", 1)), 0, 2)], rivs, alis)
	if md == "practica" and menu:
		c2.aplicar_entreno(menu.opts)
	if duel_spect and md == "duelo":
		c2.P.bot = true
	wave_state = "c2"
	if not Game.autotest:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Oleadas y jefes: tu luchador del combate nuevo con los enemigos de siempre
func _c2_puente() -> void:
	var difs := ["facil", "normal", "dificil"]
	c2 = Combate2.new()
	add_child(c2)
	var mi_el: String = Game.sel_el if Game.sel_el in Combate2.ELEMS else "aire"
	c2.start(self, mi_el, "fuego", "puente", difs[clampi(int(Game.cfg.get("dif", 1)), 0, 2)])


## Prueba en linea del combate nuevo: cada uno pelea solo y se anota lo que ve del otro
func _c2_red_prueba(dt: float) -> void:
	var C = c2
	var P = C.P
	var otro = null
	for pid in C.red.mun:
		otro = C.red.de(pid)
	var obj = otro
	if C.ext != null:
		obj = null
		var bd := 1e9
		for e in C.EN:
			if not e.dead and e.position.distance_to(P.position) < bd:
				bd = e.position.distance_to(P.position)
				obj = e
	if obj != null and not P.dead:
		var d: Vector3 = obj.position - P.position
		d.y = 0
		if _test_t < 6.0 and d.length() > 2.0:
			P.position += d.normalized() * minf(d.length() - 1.8, dt * 6.0)
		P.yaw = atan2(d.x, d.z)
		C.cam_yaw = P.yaw
		var paso := int(_test_t * 3.0) != int((_test_t - dt) * 3.0)
		if paso and _test_t > 4.0:
			var r := randf()
			if r < 0.55:
				C.lmb_q = 0.3
			elif r < 0.7:
				C.red_act("hab", [["Q", "E", "F"][randi() % 3]])
			elif r < 0.8:
				C.red_act("dash", [-d.normalized().x, -d.normalized().z, false])
			elif r < 0.86:
				C.red_act("g", [true])
			elif r < 0.92:
				C.red_act("g", [false])
			elif r < 0.96:
				P.cds["R"] = 0.0
				if C.red_act("ult"):
					print("C2NETULT ", _atk_el, " lanzo ulti t=", int(_test_t))
			else:
				P.cds["C"] = 0.0
				C.red_act("c")
	for k in [12.0, 18.0, 24.0]:
		if _test_t >= k and _test_t - dt < k:
			_shot("c2net_%s_%d" % [_atk_el, int(k)])
	if int(_test_t * 4.0) != int((_test_t - dt) * 4.0):
		var S: Dictionary = {}
		for pid in net.others:
			var q = (net.others[pid] as Dictionary).get("c2")
			if q is Dictionary:
				S = q
		var ps := "-"
		if not S.is_empty():
			ps = "%s hp=%d anim=%s" % [str(S.get("p")), int(float(S.get("hp", 0))), str((S.get("an", [""]) as Array)[0])]
		var os := "-"
		if otro != null:
			os = "(%.2f,%.2f,%.2f) hp=%d anim=%s dead=%s" % [otro.position.x, otro.position.y, otro.position.z, int(otro.hp), otro.m.cur, otro.dead]
		var vida_en := 0
		var n_en := 0
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				vida_en += int(e.hp)
				n_en += 1
		print("C2NETEN ", _atk_el, " t=", int(_test_t), " enemigos=", n_en, " vida total=", vida_en, " oleada=", wave)
		print("C2NET ", _atk_el, " ms=", Time.get_ticks_msec() + int(Time.get_unix_time_from_system() * 1000.0) % 100000000 - Time.get_ticks_msec(), " t=", int(_test_t), " yo=(%.2f,%.2f) hp=%d anim=%s | otro aqui=%s | otro dice=%s | fin=%s" % [P.position.x, P.position.z, int(P.hp), P.m.cur, os, ps, C.fin])
	if _test_t > float(OS.get_environment("C2T")) if OS.get_environment("C2T") != "" else 30.0:
		get_tree().quit()


## Duelo en linea con el combate nuevo: tu rival es el luchador del otro jugador
func _c2_red_duelo() -> void:
	var P := net.opp()
	var riv := str(P.get("el", "fuego"))
	_c2_start(riv if riv in Combate2.ELEMS else "fuego")
	var e = c2.EN[0]
	c2.red = C2Red.new(c2, net)
	c2.red.registrar(net.opp_id, e)
	# el anfitrion empieza de un lado y el invitado del otro
	if not net.host:
		var pa: Vector3 = c2.P.position
		c2.P.position = e.position
		e.position = pa
		c2.P.yaw = 0.0
		e.yaw = PI
		c2.cam_yaw = 0.0


## Companeros del cooperativo con el combate nuevo: su luchador se ve en lugar del de siempre
func _c2_companeros() -> void:
	if c2 == null or c2.red == null:
		return
	for pid in net.peers():
		var P: Dictionary = net.others[pid]
		if int(P.get("g", 0)) != 1:
			continue
		var S = P.get("c2")
		if c2.red.de(pid) == null and S is Dictionary and S.has("el"):
			var el := str(S["el"])
			var f = c2._nuevo(el if el in Combate2.ELEMS else "fuego", false, false)
			f.eq = 0
			f.hp_max = float(S.get("hm", f.hp_max))
			f.hp = float(S.get("hp", f.hp))
			var pp = S.get("p")
			if pp is Array and pp.size() == 3:
				f.position = Vector3(float(pp[0]), float(pp[1]), float(pp[2]))
			c2.AL.append(f)
			c2.red.registrar(pid, f)
		var m = mates.get(pid)
		if m != null and is_instance_valid(m) and m.get("model") != null and is_instance_valid(m.model) and c2.red.de(pid) != null:
			m.model.visible = false
	for pid in c2.red.mun.keys():
		if not net.others.has(pid):
			var f = c2.red.de(pid)
			if f != null:
				c2.AL.erase(f)
				f.queue_free()
			c2.red.mun.erase(pid)


func _c2_stop() -> void:
	if hud and hud.c2f != null:
		hud.set_c2(null, null)
	if c2:
		c2.cleanup()
		c2 = null
	if cam:
		cam.current = true


func c2_fin(win: bool) -> void:
	if win:
		duel_a += 1
	else:
		duel_b += 1
	# Rondas del duelo: se sigue hasta llegar a las rondas elegidas
	if Game.sel_mode == "duelo" and duel_a < _wins_needed() and duel_b < _wins_needed():
		var riv: String = c2.EN[0].el if c2 and not c2.EN.is_empty() else ""
		_c2_stop()
		if net.in_game:
			_c2_red_duelo()
		else:
			_c2_start(riv)
		var wn := _wins_needed()
		var fin_r: bool = wn < (1 << 29) and duel_a == wn - 1 and duel_b == wn - 1
		if hud:
			hud.banner("RONDA FINAL" if fin_r else "RONDA %d" % (duel_a + duel_b + 1), "TÚ %d : %d RIVAL" % [duel_a, duel_b])
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_game_over(duel_a > duel_b if Game.sel_mode == "duelo" else win)


func end_joust() -> void:
	if joust:
		joust.cleanup()
		joust = null
	player.visible = true
	show_menu()


func _tick_play(dt: float) -> void:
	if joust:
		joust.tick(dt)
		return
	if c2 and c2.ext == null:
		c2.tick(dt)
		return
	if c2 and c2.ext != null:
		c2.ext.paso(dt)
	if coop_on:
		coop_tick(dt)
		_c2_companeros()
	if siege:
		siege.tick(dt)
	if adapta and Game.sel_mode == "oleadas":
		adapta.tick(dt)
	if Game.sel_mode in ["oleadas", "jefes"]:
		_sur_t -= dt
		if _sur_t <= 0.0:
			_sur_t = 0.25
			_sur_slots()
	var alive_n := 0
	if has_meta("ia_t"):
		set_meta("ia_t", float(get_meta("ia_t")) + dt)
		if not duel_spect:
			player.hp = 999999.0
		if float(get_meta("ia_t")) > 6.0 and not has_meta("ia_s1"):
			set_meta("ia_s1", true)
			_shot("ia_6s")
		if float(get_meta("ia_t")) > 28.0 and not has_meta("ia_s2"):
			set_meta("ia_s2", true)
			# Que hay en el centro de la arena
			for n in get_tree().root.find_children("*", "Node3D", true, false):
				var n3 := n as Node3D
				if not n3.is_visible_in_tree():
					continue
				var gp := n3.global_position
				if Vector2(gp.x, gp.z).length() < 1.2 and gp.y < 3.0 and (n3 is Light3D or n3 is GPUParticles3D or n3 is CPUParticles3D or n3 is Sprite3D or n3 is MeshInstance3D):
					var extra := ""
					if n3 is MeshInstance3D and n3.get_parent() == self:
						var mi := n3 as MeshInstance3D
						var mt = mi.material_override if mi.material_override else (mi.mesh.surface_get_material(0) if mi.mesh else null)
						extra = " mesh=%s aabb=%s mat=%s emis=%s meta=%s" % [mi.mesh, mi.global_transform * mi.get_aabb(), mt, (mt.emission if mt is StandardMaterial3D else ""), mi.get_meta_list()]
					print("CENTRO ", n3.get_class(), " ", n3.get_path(), " pos=", gp, extra)
			menu.visible = false
			var c := Camera3D.new()
			add_child(c)
			c.make_current()
			c.global_position = Vector3(0, 3.5, 4.5)
			c.look_at(Vector3.ZERO)
		if float(get_meta("ia_t")) > 29.0 and not has_meta("ia_s3"):
			set_meta("ia_s3", true)
			_shot("ia_centro")
		if float(get_meta("ia_t")) > 30.0 and not has_meta("ia_done"):
			set_meta("ia_done", true)
			var ne := 0
			for e in enemies:
				if is_instance_valid(e) and e.alive:
					ne += 1
			print("IATEST modo=", Game.sel_mode, " enemigos=", ne, " golpes_al_jugador=", player.hurt_n, " stats=", Fighter.STAT)
			get_tree().quit()
	if Game.sel_mode == "duelo" and not net.in_game and not player.dead:
		BotStyle.rec_tick(dt, player, enemies)
		var md := 1e9
		for e in enemies:
			if is_instance_valid(e) and e.alive:
				md = minf(md, e.position.distance_to(player.global_position))
		BotStyle.brain_tick(dt, player, md)
	for i in range(enemies.size() - 1, -1, -1):
		var e = enemies[i]
		if not is_instance_valid(e):
			enemies.remove_at(i)
			continue
		if e.done:
			enemies.remove_at(i)
			e.queue_free()
			continue
		var tdu: bool = Game.sel_mode == "duelo" and not net.in_game and e is Fighter
		e.tick(dt, e.pick_target(dt) if tdu else (coop_pick(e) if coop_on and not coop_guest else player), enemies)
		if is_instance_valid(e) and e.alive:
			alive_n += 1
	# Aliados del duelo por equipos
	for i in range(duel_allies.size() - 1, -1, -1):
		var a = duel_allies[i]
		if not is_instance_valid(a):
			duel_allies.remove_at(i)
			continue
		a.tick(dt, a.pick_target(dt), duel_allies)
	if Game.sel_mode == "oleadas":
		powers.tick(dt)
	for i in range(projs.size() - 1, -1, -1):
		var p := projs[i]
		if not is_instance_valid(p) or not p.tick(dt):
			if is_instance_valid(p):
				p.queue_free()
			projs.remove_at(i)
	if wave_state == "boss":
		if alive_n == 0 and not player.dead:
			wave_state = "boss_won"
			duel_t = 4.0
			if hud:
				hud.banner("VICTORIA", "EL GENERAL HA CAIDO")
	elif wave_state == "boss_won":
		duel_t -= dt
		if duel_t <= 0.0:
			_game_over(true)
	elif wave_state == "duel" and Game.sel_mode == "duelo" and not net.in_game:
		_duel_team_tick(dt, alive_n)
	elif wave_state == "duel_end":
		duel_t -= dt
		if duel_t <= 0.0:
			if duel_a >= _wins_needed() or duel_b >= _wins_needed():
				_game_over(duel_a > duel_b)
			else:
				_revive_player()
				_next_duel()
	elif wave_state == "duel":
		if alive_n == 0 and not player.dead:
			wave_state = "duel_won"
			duel_a += 1
			_algo_end(true)
			duel_t = 3.0
			if hud:
				hud.banner("VICTORIA", "RONDA %d" % duel_round)
	elif wave_state == "duel_won":
		duel_t -= dt
		if duel_t <= 0.0:
			if net.in_game:
				_net_round_wait()
			elif duel_a >= _wins_needed():
				_game_over(true)
			else:
				_revive_player()
				_next_duel()
	elif wave_state == "net_wait":
		var P := net.opp()
		if not net.has_opp():
			duel_t -= dt
			if duel_t <= -8.0:
				if hud:
					hud.banner("RIVAL DESCONECTADO", "")
				show_menu()
		elif int(P.get("nr", 0)) >= net.rnd + 1:
			net.rnd += 1
			net.ready_next = false
			player.hp = player.max_hp
			player.dead = false
			_next_duel()
	elif wave_state == "inter":
		wave_timer -= dt
		if wave_timer <= 0.0:
			wave_state = "active"
			spawn_t = 0.0
			if _adapta_txt != "" and hud:
				hud.banner(str(Factions.SHORT.get(Game.sel_fac, "EL ENEMIGO")).to_upper() + " SE ADAPTA A TU " + str(Game.sel_el).to_upper(), _adapta_txt, 4.5)
	elif wave_state == "active":
		spawn_t -= dt
		if spawn_q.size() > 0 and spawn_t <= 0.0 and alive_n < spawn_cap:
			var k: String = spawn_q.pop_front()
			spawn_enemy(k)
			spawn_t = 1.5 if k == "boss" or k.ends_with("jefe") or k.ends_with("jefe2") else 0.7
		if spawn_q.is_empty() and alive_n == 0:
			wave_state = "clear"
			wave_timer = 2.5
			var wb := 5 + int(round(wave * 1.6))
			shop.orbs += wb
			if coop_on:
				shop_done = {}
				net.ev({"k": "clr", "rk": 0, "ns": "", "nq": []})
				coop_revive()
			if hud:
				hud.banner("OLEADA SUPERADA", "+%d ORBES" % wb)
	elif wave_state == "shop_wait":
		shop_wait_t -= dt
		if _mates_done() or shop_wait_t <= 0.0:
			next_wave()
	elif wave_state == "clear":
		wave_timer -= dt
		if wave_timer <= 0.0:
			if Game.sel_mode == "oleadas" and not Game.autotest and Game.shots_dir == "":
				wave_state = "shop"
				shop.open()
			else:
				next_wave()
	if hud:
		var bn := ""
		var bf := 0.0
		for e in enemies:
			if is_instance_valid(e) and e is Fighter and e.is_boss and e.alive:
				bn = e.unit_name
				bf = e.hp / e.max_hp
		hud.set_boss(bn, bf)
		hud.set_score(score)
		hud.set_orbs(shop.orbs if Game.sel_mode == "oleadas" else -1)
		if Game.sel_mode in ["duelo", "entreno"]:
			hud.set_wave("RONDA %d" % maxi(1, duel_round), ("AZUL %d : %d ROJO" if duel_spect else "TÚ %d : %d RIVAL") % [duel_a, duel_b])
		elif Game.sel_mode == "jefes":
			hud.set_wave("JEFE", "")
		elif Game.sel_mode == "asedio":
			hud.set_wave("PRIMERA GRAN GUERRA", "ASEDIO")
		else:
			var ne := 0
			for e in enemies:
				if is_instance_valid(e) and e.alive:
					ne += 1
			hud.set_wave("OLEADA %d" % maxi(1, wave), "%d ENEMIGOS" % (ne + spawn_q.size()))
	if c2 and c2.ext != null:
		c2.ext.tras()
	if player.dead and coop_on:
		dead_t += dt
	elif player.dead:
		dead_t += dt
		if net.in_game and wave_state == "duel" and dead_t > 3.0:
			_net_round_wait()
		elif not net.in_game and Game.sel_mode == "duelo":
			pass
		elif not net.in_game and Game.sel_mode in ["duelo", "entreno"] and wave_state != "over":
			# Como la web: se pierde la ronda y sigue la siguiente hasta llegar a las rondas elegidas
			if dead_t > 2.2:
				if duel_b >= _wins_needed():
					_game_over(false)
				else:
					_revive_player()
					_next_duel()
		elif dead_t > 2.2 and not net.in_game and wave_state != "over" and siege == null:
			_game_over(false)


# ------------------------------------------------------------------
# Cooperativo en linea (coopStart, coopTick, coopSnap de la web)
# ------------------------------------------------------------------

const EST := ["spawn", "chase", "windup", "recover", "charge"]
const WP_NET := ["espada", "lanza", "martillo", "dagas", "arco", "baculo"]


func coop_start() -> void:
	coop_on = true
	coop_guest = not net.host
	coop_dead_t = 0.0
	shop_done = {}
	var k := 0
	for pid in net.peers():
		_coop_mate(pid, net.others[pid], k)
		k += 1
	if coop_guest:
		var acc: Array = net.opp().get("acc", [])
		var ix := maxi(0, acc.find(net.me))
		player.global_position.x += 2.2 * (ix + 1)


func coop_stop() -> void:
	coop_on = false
	coop_guest = false
	for m in mates.values():
		if is_instance_valid(m):
			m.queue_free()
	mates.clear()


func _coop_mate(pid: String, P: Dictionary, k: int) -> Player:
	var m := Player.new()
	m.remote_pid = pid
	var pe := str(P.get("el", "fuego"))
	m.remote_el = pe if Game.EL.has(pe) else "fuego"
	var pw := str(P.get("wp", "espada"))
	m.weapon = pw if Player.WP.has(pw) else "espada"
	m.remote_sw = str(P.get("sw", "el"))
	m.game = self
	m.name = "Mate_" + pid
	add_child(m)
	var sp: Vector3 = player.global_position + Vector3(2.2 * (k + 1), 0, 0)
	if P.has("x"):
		sp = Vector3(float(P["x"]), float(P.get("y", 0.0)), float(P["z"]))
	m.global_position = sp
	mates[pid] = m
	return m


func _mates_done() -> bool:
	for pid in mates:
		if is_instance_valid(mates[pid]) and not shop_done.has(pid):
			return false
	return true


func _mate_alive() -> bool:
	for m in mates.values():
		if is_instance_valid(m) and not m.dead:
			return true
	return false


## A quien persigue cada enemigo en el anfitrion (coopPick)
func coop_pick(e) -> Player:
	if not _mate_alive():
		return player
	var ep: Vector3 = e.global_position
	var best: Player = null if player.dead else player
	var bd := 1e9 if player.dead else Vector2(ep.x - player.global_position.x, ep.z - player.global_position.z).length()
	for m in mates.values():
		if not is_instance_valid(m) or m.dead:
			continue
		var d := Vector2(ep.x - m.global_position.x, ep.z - m.global_position.z).length()
		if d < bd:
			bd = d
			best = m
	var cur = e.get_meta("tg") if e.has_meta("tg") else null
	if cur != null and is_instance_valid(cur) and not cur.dead and cur != best:
		var cd := Vector2(ep.x - cur.global_position.x, ep.z - cur.global_position.z).length()
		if bd > cd * 0.7:
			best = cur
	if best == null:
		best = player
	e.set_meta("tg", best)
	return best


func coop_revive() -> void:
	if not player.dead:
		return
	player.dead = false
	player.hp = player.max_hp * 0.4
	player.inv = 1.5
	player.visible = true
	if player.model:
		player.model.cur = ""
		player.model.play("idle", 0.1)
	dead_t = 0.0
	if hud:
		hud.banner("REVIVISTE", "")


func coop_tick(dt: float) -> void:
	# Companeros que entran o salen de la sala
	var k := 0
	for pid in net.peers():
		var P: Dictionary = net.others[pid]
		if not mates.has(pid) and int(P.get("g", 0)) == 1:
			_coop_mate(pid, P, k)
		k += 1
	for pid in mates.keys():
		if not net.others.has(pid):
			if is_instance_valid(mates[pid]):
				mates[pid].queue_free()
			mates.erase(pid)
	for row in net.coop_events():
		coop_event(str(row[0]), bool(row[1]), row[2])
	if coop_guest:
		var H := net.opp()
		if H.get("en") is Array:
			coop_apply_snap(H["en"])
		if H.has("sc"):
			score = int(H["sc"])
	# Todos caidos: fin de la partida
	var all_dead: bool = player.dead and not _mate_alive() and siege == null
	if all_dead and wave_state != "over":
		coop_dead_t += dt
		if coop_dead_t > 2.0:
			coop_dead_t = -99.0
			_game_over(false)
	elif not all_dead:
		coop_dead_t = 0.0


## Foto de los enemigos que manda el anfitrion (coopSnap)
func coop_snap() -> Array:
	var L := []
	for e in enemies:
		if not is_instance_valid(e) or not e.alive or e.get("net_ghost"):
			continue
		if int(e.uid) == 0:
			coop_uid += 1
			e.uid = coop_uid
		var t := ""
		var st := 1
		var tx = 0
		if e is Fighter:
			if e.sg_type != "":
				t = "S:" + e.sg_type
			elif e.gen:
				t = "G:"
			else:
				var wi := WP_NET.find(e.wp_model if e.wp_model != "" else e.weapon)
				t = "T:%s:%d:%s" % [e.uk, maxi(0, wi), e.el]
			var pose := ""
			if not e.atk.is_empty():
				pose = str((e.atk["step"] as Dictionary).get("pose", ""))
			tx = [pose, 1 if e.guard_t > 0.0 else 0, 0 if e.visible else 1, 1 if e.is_boss else 0, 0, e.net_hits, snappedf(e.net_hd, 0.1), e.net_hc.to_html(false), e.net_gr]
		else:
			t = e.type
			st = maxi(0, EST.find(e.state))
		var p: Vector3 = e.global_position
		L.append([e.uid, t, snappedf(p.x, 0.01), snappedf(p.y, 0.01), snappedf(p.z, 0.01), snappedf(e.yaw, 0.01), int(round(e.hp)), int(round(e.max_hp)), st, 0, tx])
	return L


## El invitado crea, mueve y quita los enemigos segun la foto (coopApplySnap)
func coop_apply_snap(L: Array) -> void:
	var seen := {}
	var by_uid := {}
	for e in enemies:
		if is_instance_valid(e) and e.get("rem") and int(e.uid) != 0:
			by_uid[int(e.uid)] = e
	for s in L:
		if not (s is Array) or s.size() < 9:
			continue
		var id := int(s[0])
		seen[id] = true
		var e = by_uid.get(id)
		var pos := Vector3(float(s[2]), float(s[3]), float(s[4]))
		if e == null:
			var t := str(s[1])
			if t.begins_with("G:"):
				var f := Fighter.new()
				add_child(f)
				f.setup_general(self, pos)
				e = f
			elif t.begins_with("S:"):
				var fs := Fighter.new()
				add_child(fs)
				fs.setup_siege(self, t.substr(2), pos, float(s[5]), maxf(1.0, float(s[7])), 0.7)
				e = fs
			elif t.begins_with("T:"):
				var q := t.split(":")
				var f2 := Fighter.new()
				add_child(f2)
				var wi := int(q[2]) if q.size() > 2 else 0
				f2.setup_troop(self, q[1], maxi(1, wave), pos, {"wp": WP_NET[clampi(wi, 0, WP_NET.size() - 1)], "el": q[3] if q.size() > 3 else ""})
				e = f2
			else:
				var en := Enemy.new()
				add_child(en)
				en.setup(t if Enemy.EDEF.has(t) else "grunt", maxi(1, wave), self, pos)
				e = en
			e.rem = true
			e.uid = id
			e.position = pos
			enemies.append(e)
		e.net_tp = pos
		e.net_tyaw = float(s[5])
		e.hp = float(s[6])
		e.max_hp = maxf(1.0, float(s[7]))
		if e is Enemy:
			e.net_state(EST[clampi(int(s[8]), 0, EST.size() - 1)])
		elif s.size() > 10:
			e.net_apply(s[10])
	for e in enemies:
		if is_instance_valid(e) and e.get("rem") and e.alive and not seen.has(int(e.uid)):
			if e is Fighter:
				e._die_now()
				if e.gen and Game.sel_mode == "jefes" and wave_state == "coop":
					wave_state = "boss_won"
					duel_t = 4.0
					if hud:
						hud.banner("VICTORIA", "EL GENERAL HA CAIDO")
			else:
				e._die()


func coop_extra(o: Dictionary) -> void:
	if siege:
		if net.host:
			siege.net_host(o)
		else:
			siege.net_guest(o)


## Eventos del cooperativo (coopHandle y netApply de la web)
func coop_event(pid: String, from_host: bool, e: Dictionary) -> void:
	if e.has("c2"):
		if c2 != null and c2.red != null:
			c2.red.ev(pid, e)
		return
	var k := str(e.get("k", ""))
	if k in ["ed", "es", "sdone"] and not net.host:
		return
	if k in ["wv", "clr", "hit", "esh", "orb", "tv", "ord"] and not from_host:
		return
	var m = mates.get(pid)
	match k:
		"ed":
			var i := int(e.get("i", 0))
			for x in enemies:
				if is_instance_valid(x) and x.alive and int(x.uid) == i:
					x.net_damage(float(e.get("d", 0)), float(e.get("s", 0)), float(e.get("sl", 0)), float(e.get("l", 0)))
					break
		"sdone":
			shop_done[pid] = true
		"wv":
			wave = int(e.get("n", wave))
			Sfx.play("wave")
			if hud:
				var t := str(e.get("t", ""))
				hud.banner(t if t != "" else ("JEFE" if wave % 5 == 0 else "OLEADA %d" % wave), str(e.get("s", "")))
		"clr":
			if hud:
				hud.banner("OLEADA SUPERADA", "")
			player.mana = player.max_mana
			Sfx.play("chime")
			coop_revive()
			if Game.sel_mode == "oleadas" and not Game.autotest and Game.shots_dir == "":
				get_tree().create_timer(1.6).timeout.connect(func():
					if state == "play" and coop_on:
						shop.open())
		"hit":
			if not player.dead:
				player.hurt(float(e.get("d", 0)), Vector3(float(e.get("x", 0)), 0, float(e.get("z", 0))), null, {"heavy": int(e.get("h", 0)) == 1})
		"esh":
			var c := Color.hex((int(e.get("c", 0xff4466)) << 8) | 0xff)
			enemy_shoot(Vector3(float(e.get("x", 0)), float(e.get("y", 1)), float(e.get("z", 0))), Vector3(float(e.get("dx", 0)), float(e.get("dy", 0)), float(e.get("dz", 1))), Vector3(float(e.get("dx", 0)), float(e.get("dy", 0)), float(e.get("dz", 1))).length(), float(e.get("dm", 10)), c, float(e.get("r", 0.35)), false)
		"orb":
			shop.orbs += int(e.get("v", 1))
		"a":
			if m != null and is_instance_valid(m):
				m.remote_attack(e.get("s", 0))
		"ab":
			if m != null and is_instance_valid(m) and not m.dead:
				var a := str(e.get("a", "q"))
				var i2: int = {"q": 0, "e": 1, "r": 2}.get(a, 0)
				var ab: Array = (net.others.get(pid, {}) as Dictionary).get("ab", [0, 0, 0])
				var tg = _near_enemy(m.global_position)
				abk.cast(m, m.el, i2, int(ab[i2]) if ab.size() > i2 else 0, tg)
		"sh":
			if m != null and is_instance_valid(m) and not m.dead:
				if m.model:
					m.model.play("slash", 0.06, 2.0)
				Sfx.play("bow", -6.0)
				var from: Vector3 = m.global_position + Vector3(0, 1.45, 0) + m.fwd_of(m.yaw) * 0.6
				player_shoot(from, m.fwd_of(m.yaw), float(Player.WP["arco"]["speed"]), 0.0, Game.el_color(m.el))
		_:
			if siege and siege.has_method("net_event"):
				siege.net_event(pid, from_host, e)


func _near_enemy(p: Vector3):
	var best = null
	var bd := 1e9
	for x in enemies:
		if is_instance_valid(x) and x.alive:
			var d: float = p.distance_to(x.global_position)
			if d < bd:
				bd = d
				best = x
	return best
