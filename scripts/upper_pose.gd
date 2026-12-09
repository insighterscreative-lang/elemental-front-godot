class_name UpperPose
extends SkeletonModifier3D
## Pone la parte de arriba del cuerpo (torso, brazos, cabeza) en una pose
## fija despues de la animacion de las piernas: guardia mientras se camina.

## hueso -> rotacion local
var rots := {}
## 0 apagado, 1 encendido (se mezcla suave)
var mix := 0.0
var target := 0.0


func _process_modification() -> void:
	var sk := get_skeleton()
	if sk == null:
		return
	var dt := get_process_delta_time() if is_inside_tree() else 0.016
	mix = move_toward(mix, target, dt / 0.12)
	if mix <= 0.0 or rots.is_empty():
		return
	for bi in rots:
		var q: Quaternion = rots[bi]
		if mix < 1.0:
			q = sk.get_bone_pose_rotation(bi).slerp(q, mix)
		sk.set_bone_pose_rotation(bi, q)
