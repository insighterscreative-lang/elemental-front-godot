class_name Net
extends Node
## Juego EN LINEA (NET de la web). Usa el mismo servidor de salas que la
## version web, asi que un jugador de Windows juega con uno del navegador.
## Cada jugador manda su estado (posicion, vida, bloqueo) y sus eventos.
## Duelo: 2 jugadores, el dano lo calcula quien golpea.
## Cooperativo (oleadas, jefes, asedio): hasta 3 jugadores; el anfitrion
## mueve a los enemigos y manda una foto de ellos (en) a los demas.

const SERVER := "wss://elemental-front-salas.insighters-creative.workers.dev"
## Misma version que la web (EF_BUILD) para que la sala no marque OTRA VERSION
const BUILD := "20261202003028"

signal changed

var game
var ws: WebSocketPeer
var code := ""
var host := false
var me := ""
var state := "off"  # off, joining, in, error
var err := ""
var others := {}  # peer -> presence
var opp_id := ""
var out: Array = []
var out_id := 0
var last_in := -1
## Cooperativo: ultimo evento leido de cada jugador (ak de la web)
var last_in_m := {}
var go_n := 0
var go_seen := -1
var in_game := false
var rnd := 0
var ready_next := false
## Pestana del menu del anfitrion: los invitados la siguen
var nav := ""
var _pub_t := 0.0
var _pub_n := 0
var _dirty := false
var _retry := 0.0
var _cap := 2


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func cap() -> int:
	return 2 if Game.sel_mode == "duelo" else 3


func join(c: String, as_host: bool) -> void:
	c = c.to_lower()
	var clean := ""
	for ch in c:
		if (ch >= "a" and ch <= "z") or (ch >= "0" and ch <= "9"):
			clean += ch
	if clean == "":
		clean = str(randi() % 1000000).sha1_text().substr(0, 5)
	code = clean.substr(0, 10)
	host = as_host
	me = str(randi()).sha1_text().substr(0, 8)
	others = {}
	opp_id = ""
	out = []
	out_id = 0
	last_in = -1
	last_in_m = {}
	go_seen = -1
	state = "joining"
	err = ""
	_cap = cap()
	_open()
	changed.emit()


func _open() -> void:
	ws = WebSocketPeer.new()
	var srv := OS.get_environment("EF_SERVER") if OS.get_environment("EF_SERVER") != "" else SERVER
	var e := ws.connect_to_url("%s/sala/%s?peer=%s&cap=%d" % [srv, code, me, _cap])
	if e != OK:
		state = "error"
		err = "SIN CONEXIÓN"
		changed.emit()


func leave() -> void:
	if ws:
		ws.close()
	ws = null
	state = "off"
	others = {}
	opp_id = ""
	in_game = false
	changed.emit()


func connected() -> bool:
	return state == "in"


## Id del anfitrion visto desde un invitado
func host_id() -> String:
	for pid in others:
		if int((others[pid] as Dictionary).get("h", 0)) == 1:
			return pid
	return ""


## Presencia del rival (duelo) o del anfitrion (cooperativo)
func opp() -> Dictionary:
	if not host:
		var h := host_id()
		if h != "":
			return others[h]
	return others.get(opp_id, {})


func has_opp() -> bool:
	return opp_id != "" and others.has(opp_id)


func peers() -> Array:
	return others.keys()


## Evento para los demas (netEv). "to" lo manda a un solo jugador.
func ev(o: Dictionary) -> void:
	if not connected() or not in_game:
		return
	out_id += 1
	o["id"] = out_id
	out.append(o)
	var coop: bool = game != null and game.get("coop_on")
	if not coop and out.size() > 16:
		out.pop_front()
	elif out.size() > 120:
		out.pop_front()
	_dirty = true


func start_duel() -> void:
	if not host or not has_opp():
		return
	go_n += 1
	_dirty = true


## El anfitrion arranca la partida del modo elegido para todos
func start_go() -> void:
	if not host:
		return
	go_n += 1
	_dirty = true


func _process(dt: float) -> void:
	if ws == null:
		return
	ws.poll()
	var st := ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN:
		if state != "in":
			state = "in"
			_dirty = true
			changed.emit()
		while ws.get_available_packet_count() > 0:
			_recv(ws.get_packet().get_string_from_utf8())
		_pub_t -= dt
		if _dirty or _pub_t <= 0.0:
			_publish()
	elif st == WebSocketPeer.STATE_CLOSED:
		if state == "joining":
			state = "error"
			err = "SALA LLENA" if ws.get_close_code() == 4001 else "SERVIDOR NO DISPONIBLE"
			ws = null
			changed.emit()
		elif state == "in":
			_retry -= dt
			if _retry <= 0.0:
				_retry = 2.0
				_open()


func _recv(txt: String) -> void:
	var m = JSON.parse_string(txt)
	if not (m is Dictionary):
		return
	if m.get("full", false):
		leave()
		state = "error"
		err = "SALA LLENA"
		changed.emit()
		return
	var pid := str(m.get("peer", ""))
	if pid == "" or pid == me:
		return
	if m.get("gone", false):
		others.erase(pid)
		last_in_m.erase(pid)
		if pid == opp_id:
			opp_id = ""
			for k in others:
				opp_id = k
				break
		changed.emit()
		return
	var p = m.get("p", {})
	if not (p is Dictionary):
		return
	var was_n := others.size()
	var old_nk := str((others.get(pid, {}) as Dictionary).get("nk", ""))
	others[pid] = p
	if opp_id == "" or not others.has(opp_id):
		opp_id = pid
		last_in = -1
	if others.size() != was_n or str(p.get("nk", "")) != old_nk:
		changed.emit()
	_apply(pid, p)


func _apply(pid: String, P: Dictionary) -> void:
	var from_host := int(P.get("h", 0)) == 1
	# El invitado sigue la pestana del anfitrion en el menu
	if not host and from_host and game and game.has_method("net_nav"):
		var nv := str(P.get("nav", ""))
		if nv != "":
			game.net_nav(nv)
	# El invitado arranca cuando el anfitrion pulsa comenzar
	if not host and from_host and P.get("go") is Dictionary:
		var go: Dictionary = P["go"]
		var n := int(go.get("n", 0))
		if n > 0 and n != go_seen:
			go_seen = n
			if game and game.has_method("net_start"):
				game.net_start(go)
	if not in_game:
		return
	var coop: bool = game != null and game.get("coop_on")
	if coop:
		return  # el cooperativo lee los eventos de todos en coop_events()
	if pid != opp_id:
		return
	for e in P.get("ev", []):
		if e is Dictionary and int(e.get("id", -1)) > last_in:
			last_in = int(e["id"])
			if game and game.has_method("net_event"):
				game.net_event(e)


## Cooperativo: entrega los eventos nuevos de cada jugador (netTick de la web)
func coop_events() -> Array:
	var L := []
	for pid in others:
		var Q: Dictionary = others[pid]
		var li := int(last_in_m.get(pid, -1))
		var mx := li
		for e in Q.get("ev", []):
			if not (e is Dictionary):
				continue
			var id := int(e.get("id", -1))
			if id <= li:
				continue
			mx = maxi(mx, id)
			var to := str(e.get("to", ""))
			if to != "" and to != me:
				continue
			L.append([pid, int(Q.get("h", 0)) == 1, e])
		last_in_m[pid] = mx
	return L


func _publish() -> void:
	_dirty = false
	var coop: bool = game != null and game.get("coop_on")
	var siege: bool = coop and Game.sel_mode == "asedio"
	_pub_t = 0.1 if siege else (0.05 if coop else 0.04)
	_pub_n += 1
	# Quita los eventos que todos ya leyeron
	if coop and out.size() > 0:
		var mn := 1 << 30
		var all := true
		for pid in others:
			var a = (others[pid] as Dictionary).get("ak")
			if not (a is Dictionary) or not (a as Dictionary).has(me):
				all = false
				break
			mn = mini(mn, int(a[me]))
		if all and mn < (1 << 30):
			out = out.filter(func(e): return int(e["id"]) > mn)
	var pl = game.player if game else null
	var ig: bool = pl != null and in_game
	var C: Dictionary = Game.cust_of(pl.el if ig else Game.sel_el)
	var sw := str(C.get("sw", "el"))
	var o := {
		"v": 1, "ts": Time.get_ticks_msec() % 10000000, "ec": {}, "bv": BUILD,
		"h": 1 if host else 0,
		"el": pl.el if ig else Game.sel_el,
		"wp": pl.weapon if ig else Game.sel_wp,
		"g": 1 if in_game else 0,
		"r": rnd, "nr": rnd + 1 if ready_next else rnd,
		"sw": sw if sw in ["cl", "sl"] else "el",
		"ab": AbKit.deck_ab(pl.el if ig else Game.sel_el), "ev": out,
	}
	var nk := str(Game.cfg.get("nick", ""))
	if nk != "":
		o["nk"] = nk
	if coop:
		o["ak"] = last_in_m
	if host:
		o["acc"] = others.keys()
		o["go"] = {"dif": int(Game.cfg.get("dif", 1)), "boss": "general", "n": go_n,
			"win": game._wins_needed() if game and game.has_method("_wins_needed") and game._wins_needed() < (1 << 29) else 0,
			"ult": 1, "mode": Game.sel_mode, "map": Game.sel_map, "fac": Game.sel_fac}
		if nav != "" and game and game.get("state") == "menu":
			o["nav"] = nav
	if ig:
		var p: Vector3 = pl.global_position
		o["x"] = snappedf(p.x, 0.01)
		o["y"] = snappedf(p.y, 0.01)
		o["z"] = snappedf(p.z, 0.01)
		o["yaw"] = snappedf(pl.yaw, 0.001)
		o["hp"] = int(round(pl.hp))
		o["dead"] = 1 if pl.dead else 0
		o["blk"] = 1 if pl.blocking else 0
		o["imb"] = 1 if pl.imbue_t > 0.0 else 0
		if coop and host and game.has_method("coop_snap"):
			if siege or _pub_n % 2 == 0:
				o["en"] = game.coop_snap()
			o["sc"] = game.score
		if coop and game.has_method("coop_extra"):
			game.coop_extra(o)
		# combate nuevo: estado de tu luchador
		var c2 = game.get("c2")
		if c2 != null and is_instance_valid(c2) and c2.red != null:
			o["c2"] = c2.red.estado()
	ws.send_text(JSON.stringify({"p": o}))
