class_name Net
extends Node
## Juego EN LINEA (NET de la web). Usa el mismo servidor de salas que la
## version web, asi que un jugador de Windows puede retar a uno del navegador.
## Cada jugador manda su estado (posicion, vida, bloqueo) y sus eventos
## (ataque, habilidad, dano causado). El dano lo calcula quien golpea.

const SERVER := "wss://elemental-front-salas.insighters-creative.workers.dev"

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
var go_n := 0
var go_seen := -1
var in_game := false
var rnd := 0
var ready_next := false
var _pub_t := 0.0
var _dirty := false
var _retry := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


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
	go_seen = -1
	state = "joining"
	err = ""
	_open()
	changed.emit()


func _open() -> void:
	ws = WebSocketPeer.new()
	var e := ws.connect_to_url("%s/sala/%s?peer=%s&cap=2" % [SERVER, code, me])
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


func opp() -> Dictionary:
	return others.get(opp_id, {})


func has_opp() -> bool:
	return opp_id != "" and others.has(opp_id)


## Evento para el rival (netEv).
func ev(o: Dictionary) -> void:
	if not connected() or not in_game:
		return
	out_id += 1
	o["id"] = out_id
	out.append(o)
	if out.size() > 16:
		out.pop_front()
	_dirty = true


func start_duel() -> void:
	if not host or not has_opp():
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
			err = "SERVIDOR NO DISPONIBLE"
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
		state = "error"
		err = "SALA LLENA"
		leave()
		state = "error"
		changed.emit()
		return
	var pid := str(m.get("peer", ""))
	if pid == "" or pid == me:
		return
	if m.get("gone", false):
		others.erase(pid)
		if pid == opp_id:
			opp_id = ""
		changed.emit()
		return
	var p = m.get("p", {})
	if not (p is Dictionary):
		return
	var was := has_opp()
	others[pid] = p
	if opp_id == "" or not others.has(opp_id):
		opp_id = pid
		last_in = -1
	if not was:
		changed.emit()
	if pid == opp_id:
		_apply(p)


func _apply(P: Dictionary) -> void:
	# El invitado arranca cuando el anfitrion pulsa comenzar
	if not host and P.get("go") is Dictionary:
		var go: Dictionary = P["go"]
		var n := int(go.get("n", 0))
		if n > 0 and n != go_seen:
			go_seen = n
			if game and game.has_method("net_start"):
				game.net_start(str(go.get("map", Game.sel_map)))
	if not in_game:
		return
	for e in P.get("ev", []):
		if e is Dictionary and int(e.get("id", -1)) > last_in:
			last_in = int(e["id"])
			if game and game.has_method("net_event"):
				game.net_event(e)


func _publish() -> void:
	_dirty = false
	_pub_t = 0.04
	var pl = game.player if game else null
	var o := {
		"v": 1, "ts": Time.get_ticks_msec() % 10000000, "ec": {}, "bv": "godot",
		"h": 1 if host else 0,
		"el": pl.el if pl and in_game else Game.sel_el,
		"wp": pl.weapon if pl and in_game else Game.sel_wp,
		"g": 1 if in_game else 0, "r": rnd, "nr": rnd + 1 if ready_next else rnd,
		"sw": "el", "ab": AbKit.deck_ab(Game.sel_el), "ev": out,
	}
	if host:
		o["go"] = {"boss": "general", "n": go_n, "win": 0, "ult": 1, "mode": "duelo", "map": Game.sel_map}
	if pl and in_game:
		var p: Vector3 = pl.global_position
		o["x"] = snappedf(p.x, 0.01)
		o["y"] = snappedf(p.y, 0.01)
		o["z"] = snappedf(p.z, 0.01)
		o["yaw"] = snappedf(pl.yaw, 0.001)
		o["hp"] = int(round(pl.hp))
		o["dead"] = 1 if pl.dead else 0
		o["blk"] = 1 if pl.blocking else 0
		o["imb"] = 1 if pl.imbue_t > 0.0 else 0
		o["ab"] = AbKit.deck_ab(pl.el)
	ws.send_text(JSON.stringify({"p": o}))
