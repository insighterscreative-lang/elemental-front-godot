class_name Projectile
extends Node3D
## Proyectil simple (flechas, orbes enemigos). Equivale a eShoot/updateEProjs.

var vel := Vector3.ZERO
var dmg := 10.0
var radius := 0.35
var life := 4.0
var hostile := true  # true: dana al jugador; false: dana enemigos
var color := Color.WHITE
var game
var grav := 0.0
var root := 0.0  # inmoviliza al jugador al acertar (lanza arrojada)
var on_end: Callable  # al terminar, con la posicion final


func setup(g, from: Vector3, dir: Vector3, speed: float, damage: float, c: Color, r: float, is_hostile := true) -> void:
	game = g
	vel = dir.normalized() * speed
	dmg = damage
	color = c
	radius = r
	hostile = is_hostile
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r * 0.7
	sm.height = r * 1.4
	sm.radial_segments = 12
	sm.rings = 6
	mi.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 3.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 1.2
	l.omni_range = 3.0
	add_child(l)
	position = from


func _end() -> bool:
	if on_end.is_valid():
		on_end.call(position)
	return false


func tick(dt: float) -> bool:
	life -= dt
	vel.y -= grav * dt
	position += vel * dt
	if life <= 0.0 or position.y < -0.2 or Vector2(position.x, position.z).length() > 45.0:
		return _end()
	if hostile:
		var p: Player = game.player
		if not p.dead:
			var c := p.global_position + Vector3(0, 1.0, 0)
			if position.distance_to(c) < radius + 0.55:
				p.hurt(dmg, position)
				if root > 0.0:
					p.root_t = maxf(p.root_t, root)
				Fx.burst(game, position, color, 8, 3.0)
				return _end()
	else:
		for e in game.enemies:
			if e.alive and position.distance_to(e.center()) < radius + float(e.def["radius"]):
				if dmg > 0.0:
					e.damage(dmg, vel.normalized() * 3.0, color)
				Fx.burst(game, position, color, 8, 3.0)
				return false
	return true
