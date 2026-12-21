extends Node3D
func _ready():
	var E := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad"]
	for a in E:
		for b in E:
			if a >= b:
				continue
			var C := Combate2.new()
			add_child(C)
			C.start(null, a, b, "duelo", "normal")
			C.P.bot = true
			C.cuenta = 0.0
			var usos := 0
			for i in 3600:
				C.tick(1.0 / 30.0)
				if C.fin:
					break
			print("SIM ", a, " vs ", b, " hp=", int(C.P.hp), "/", int(C.EN[0].hp), " t=", int(C.t_now), " fin=", C.fin)
			C.cleanup()
			remove_child(C)
	get_tree().quit()
