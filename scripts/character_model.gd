class_name CharacterModel
extends Node3D
## Modelo 3D de un personaje (soldado de cada elemento o raza) con sus
## animaciones de Mixamo pasadas a su esqueleto.

const SRC_BASE := "res://assets/models/xb_mx.glb"
const SRC_FH := "res://assets/models/xb_fh.glb"
## Clips que se preparan al cargar: [archivo, clip origen, nombre final, bucle]
const CLIPS := [
	[SRC_BASE, "idle", "idle", true],
	[SRC_BASE, "walk", "walk", true],
	[SRC_BASE, "run", "run", true],
	[SRC_FH, "runB", "runB", true],
	[SRC_FH, "strL", "strL", true],
	[SRC_FH, "strR", "strR", true],
	[SRC_FH, "jump", "jump", false],
	[SRC_FH, "slash", "slash", false],
	[SRC_FH, "slash3", "slash3", false],
	[SRC_FH, "slash5", "slash5", false],
	[SRC_FH, "block", "block", false],
]

static var _anim_cache := {}

var kind := ""
var model: Node3D
var skel: Skeleton3D
var player: AnimationPlayer
var cur := ""
var height := 1.8


func setup(model_name: String) -> void:
	kind = model_name
	var path := "res://assets/models/%s.glb" % model_name
	var ps: PackedScene = load(path)
	if ps == null:
		push_warning("Modelo no encontrado: " + path)
		_fallback()
		return
	model = ps.instantiate()
	add_child(model)
	_strip(model)
	skel = AnimRetarget.find_skeleton(model)
	_measure()
	if skel:
		_build_anims()


## Quita mallas sobrantes (igual que la web quitaba "soldado_blue").
func _strip(n: Node) -> void:
	for c in n.get_children():
		_strip(c)
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for s in (mi.mesh.get_surface_count() if mi.mesh else 0):
			var m: Material = mi.mesh.surface_get_material(s) if mi.mesh else null
			if m and "soldado_blue" in m.resource_name:
				mi.queue_free()
				return


func _measure() -> void:
	var aabb := AABB()
	var first := true
	for mi in _meshes(model):
		var b := mi.get_aabb()
		b = mi.global_transform * b if mi.is_inside_tree() else b
		if first:
			aabb = b
			first = false
		else:
			aabb = aabb.merge(b)
	if not first and aabb.size.y > 0.01:
		height = aabb.size.y
		# Algunos modelos vienen en otra escala: se llevan a 1.8 m
		if height < 0.5 or height > 4.0:
			model.scale *= 1.8 / height
			height = 1.8


func _meshes(n: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if n is MeshInstance3D:
		out.append(n)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out


func _build_anims() -> void:
	# Se reemplaza el AnimationPlayer importado (vacio) por uno propio.
	player = AnimationPlayer.new()
	player.name = "Anim"
	add_child(player)
	player.root_node = player.get_path_to(model)
	var lib: AnimationLibrary
	if _anim_cache.has(kind):
		lib = _anim_cache[kind]
	else:
		lib = AnimationLibrary.new()
		var sp := str(model.get_path_to(skel))
		for c in CLIPS:
			var a := AnimRetarget.retarget(c[0], c[1], skel, sp, c[3])
			if a:
				lib.add_animation(c[2], a)
		_anim_cache[kind] = lib
	player.add_animation_library("", lib)
	play("idle")


func has_anim(n: String) -> bool:
	return player != null and player.has_animation(n)


func play(n: String, blend := 0.2, speed := 1.0) -> void:
	if player == null or not player.has_animation(n):
		return
	if cur == n:
		player.speed_scale = speed
		return
	cur = n
	player.play(n, blend)
	player.speed_scale = speed


## Si no hay modelo, una capsula simple para no romper el juego.
func _fallback() -> void:
	var mi := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.height = 1.8
	cm.radius = 0.35
	mi.mesh = cm
	mi.position.y = 0.9
	add_child(mi)
	model = mi
