extends Node
## Sonidos del juego. Generados con el mismo sintetizador de la web
## (sfx.swing, sfx.hit, sfx.zap...) y guardados como archivos.

const POOL := 16
var _players: Array[AudioStreamPlayer] = []
var _cache := {}
var _next := 0
var _last := {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_players.append(p)


var _n := {}


## cuántas variantes hay de cada sonido (nombre_0, nombre_1, ...)
func _variantes(name: String) -> int:
	if not _n.has(name):
		var k := 0
		while ResourceLoader.exists("res://assets/sfx/%s_%d.ogg" % [name, k]):
			k += 1
		_n[name] = k
	return _n[name]


func _stream(name: String) -> AudioStream:
	var nv := _variantes(name)
	if nv == 0:
		return null
	var v := randi() % nv
	var key := "%s_%d" % [name, v]
	if not _cache.has(key):
		var path := "res://assets/sfx/%s.ogg" % key
		_cache[key] = load(path) if ResourceLoader.exists(path) else null
	return _cache[key]


func play(name: String, vol_db := 0.0) -> void:
	if Game.autotest:
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(name, 0)) < 40:
		return
	_last[name] = now
	var s := _stream(name)
	if s == null:
		return
	var p := _players[_next]
	_next = (_next + 1) % POOL
	p.stream = s
	p.volume_db = vol_db + linear_to_db(maxf(0.01, float(Game.cfg.get("vol", 1.0))))
	p.pitch_scale = randf_range(0.96, 1.04)
	p.play()


func swing(heavy: bool, weapon: String) -> void:
	play("swing_%s%s" % [weapon, "_h" if heavy else ""])


func hit(heavy: bool, weapon: String) -> void:
	play("hit_%s%s" % [weapon, "_h" if heavy else ""])
