extends Node3D
func _ready():
	for el in ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad"]:
		for j in 4:
			var C := Combate2.new()
			add_child(C)
			C.start(null, el, "aire", "practica", "normal")
			C.cuenta = 0.0
			C.ultis.empezar(C.P, C.EN[0], j)
			var n := 0
			while C.ultis.activo() and n < 600:
				C.tick(1.0 / 30.0)
				n += 1
			for i in 30:
				C.tick(1.0 / 30.0)
			print("ULTOK ", el, " ", j, " frames=", n, " hp=", int(C.EN[0].hp))
			C.cleanup()
			remove_child(C)
	get_tree().quit()
