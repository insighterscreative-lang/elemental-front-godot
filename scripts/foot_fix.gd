class_name FootFix
extends SkeletonModifier3D
## Endereza los pies despues de cada animacion: si la punta del pie mira
## hacia afuera, gira el pie sobre el eje vertical para que apunte adelante.
## Los giros grandes (pivotes a proposito en un ataque) se respetan.

## Nodo cuyo +Z es el frente del personaje
var front: Node3D
## Angulo hacia afuera que se deja (grados): casi recto
var keep_out := 3.0
var _feet := []  # [hueso pie, hueso punta, lado (+1 izquierda, -1 derecha)]


func setup(sk: Skeleton3D, fr: Node3D) -> void:
	front = fr
	_feet.clear()
	for sd in [["Left", 1.0], ["Right", -1.0]]:
		var f := -1
		var t := -1
		for i in sk.get_bone_count():
			var n := AnimRetarget.norm(sk.get_bone_name(i))
			if n == str(sd[0]) + "Foot":
				f = i
			elif n == str(sd[0]) + "ToeBase":
				t = i
		if f >= 0 and t >= 0:
			_feet.append([f, t, sd[1]])


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null or front == null or not is_instance_valid(front) or _feet.is_empty():
		return
	# Frente y arriba del personaje en el espacio del esqueleto
	var to_sk := sk.global_transform.affine_inverse() * front.global_transform
	var fw := (to_sk.basis * Vector3.BACK).normalized()
	var up := (to_sk.basis * Vector3.UP).normalized()
	for ft in _feet:
		var fi: int = ft[0]
		var ti: int = ft[1]
		var side: float = ft[2]
		var pf := sk.get_bone_global_pose(fi)
		var pt := sk.get_bone_global_pose(ti)
		var d := pt.origin - pf.origin
		var flat := d - up * d.dot(up)
		var fl := flat.length()
		if fl < 1e-5:
			continue
		# Pie levantado en punta (corriendo): casi no se corrige
		var w := clampf(fl / maxf(d.length(), 1e-5), 0.0, 1.0)
		w = smoothstep(0.25, 0.5, w)
		flat /= fl
		var ang := atan2(fw.cross(flat).dot(up), fw.dot(flat))
		# Hacia afuera es positivo para el pie izquierdo y negativo para el derecho
		var out := ang * side
		var deg := rad_to_deg(out)
		if deg <= keep_out or deg > 50.0:
			continue
		# Entre 35 y 50 grados se va soltando (pivote a proposito)
		var k := 1.0 - smoothstep(35.0, 50.0, deg)
		var corr := -deg_to_rad(deg - keep_out) * side * w * k
		if absf(corr) < 1e-4:
			continue
		var q := Basis(up, corr)
		pf.basis = q * pf.basis
		sk.set_bone_global_pose(fi, pf)
