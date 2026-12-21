extends Node3D
func _ready():
	var E := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad"]
	var gana := {}
	for a in E:
		for b in E:
			if a == b:
				continue
			var C := Combate2.new()
			add_child(C)
			C.start(null, a, b, "duelo", "normal")
			C.P.bot = true
			C.cuenta = 0.0
			for i in 9000:
				C.tick(1.0 / 30.0)
				if C.fin:
					break
			var w: String = a if C.EN[0].hp <= 0 else b if C.P.hp <= 0 else (a if C.P.hp > C.EN[0].hp else b)
			gana[w] = gana.get(w, 0) + 1
			print("SIM ", a, " vs ", b, " hp=", int(C.P.hp), "/", int(C.EN[0].hp), " t=", int(C.t_now), " gana=", w)
			C.cleanup()
			remove_child(C)
	print("TOTAL ", gana)
	get_tree().quit()
