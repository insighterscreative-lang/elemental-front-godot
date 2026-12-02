class_name CameraRig
extends Camera3D
## Camara en tercera persona sobre el hombro (portada de updateCamera()).
## Rueda del mouse: acerca/aleja; al acercarse del todo pasa a primera persona.

const SENS := 0.0024
const CAM_DEF := 0.36

var yaw := PI
var pitch := 0.28
var zoom := CAM_DEF
var zoom_t := CAM_DEF
var pivot := Vector3.ZERO
var target: Player
var colliders: Array = []
var arena_r := 29.5
var shake := 0.0
var active := false
## Primera persona con el cuerpo a la vista (muro de escudos del asedio)
var fp_body := false


func _ready() -> void:
	fov = 62.0
	near = 0.05
	far = 600.0


func _unhandled_input(e: InputEvent) -> void:
	if not active:
		return
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var m := e as InputEventMouseMotion
		var s := SENS * float(Game.cfg.get("sens", 1.0))
		yaw -= m.relative.x * s
		var inv := -1.0 if int(Game.cfg.get("inv", 0)) == 1 else 1.0
		pitch = clampf(pitch + m.relative.y * s * inv, -0.45, 1.1)
	elif e is InputEventMouseButton and e.pressed:
		var b := e as InputEventMouseButton
		if b.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_t = clampf(zoom_t + 0.11, 0.0, 1.0)
		elif b.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_t = clampf(zoom_t - 0.11, 0.0, 1.0)
			if zoom_t < 0.14:
				zoom_t = 0.0


func _process(dt: float) -> void:
	if not active or target == null:
		return
	zoom += (zoom_t - zoom) * (1.0 - exp(-dt * 10.0))
	if absf(zoom_t - zoom) < 0.002:
		zoom = zoom_t
	var fwd3 := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch))
	var right := Vector3(-cos(yaw), 0, sin(yaw))
	var D := minf(5.2 * zoom * 1.08, 4.6)
	var fp := zoom < 0.12
	var want_fov := 86.0 if fp else 62.0
	fov += (want_fov - fov) * (1.0 - exp(-dt * 10.0))
	var tp := target.global_position + Vector3(0, 1.48, 0)
	if fp:
		target.yaw = yaw
		var e := target.global_position + Vector3(0, 1.62, 0) + Vector3(sin(yaw), 0, cos(yaw)) * 0.12
		global_position = e
		pivot = e
		look_at(e + fwd3 * 30.0, Vector3.UP)
		if target.model:
			target.model.visible = fp_body
			target.model.hide_head = fp_body
		return
	if target.model:
		target.model.visible = true
		target.model.hide_head = false
	pivot = pivot.lerp(tp, 1.0 - exp(-dt * 18.0))
	var off := right * 1.05 * minf(1.0, zoom)
	var des := pivot - fwd3 * D + off
	if des.y < 0.35:
		des.y = 0.35
	for k in 12:
		var hit := false
		for c in colliders:
			if Vector2(des.x - c["x"], des.z - c["z"]).length() < float(c["r"]) + 0.35 and des.y < float(c["h"]) + 0.4:
				hit = true
				break
		if not hit:
			break
		des = des.lerp(pivot, 0.15)
	var hr := Vector2(des.x, des.z).length()
	var cr := arena_r + 2.0
	if hr > cr:
		des.x *= cr / hr
		des.z *= cr / hr
	global_position = des
	if shake > 0.0:
		global_position += Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * shake
	shake = maxf(0.0, shake - dt * 1.4)
	look_at(pivot + fwd3 * 30.0 + off, Vector3.UP)
