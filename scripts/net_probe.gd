extends Node
## Prueba del juego en linea: dos clientes en la misma sala del servidor.
var a: Net
var b: Net
var t := 0.0
var got := false
var sent := false
var player = null


func _ready() -> void:
	var code := "t" + str(randi() % 100000)
	a = Net.new()
	b = Net.new()
	add_child(a)
	add_child(b)
	b.game = self
	a.join(code, true)
	b.join(code, false)
	print("NETTEST iniciado ", code)


func net_event(e: Dictionary) -> void:
	print("NETTEST evento recibido ", e)
	got = true


func net_start(_m: String) -> void:
	print("NETTEST inicio recibido")
	b.in_game = true


func _process(dt: float) -> void:
	if int(t) != int(t + dt):
		print("NETTEST t=", int(t), " a=", a.state, " b=", b.state)
	t += dt
	if not sent and a.has_opp() and b.has_opp():
		print("NETTEST conectados a=", a.state, " b=", b.state)
		a.start_duel()
		a.in_game = true
		a.ev({"k": "d", "d": 12.5, "dot": 0, "s": 0, "l": 0})
		sent = true
	if got or t > 20.0:
		print("NETTEST ", "OK" if got else "FALLO", " estado a=", a.state, " ", a.err, " b=", b.state, " ", b.err)
		get_tree().quit()
