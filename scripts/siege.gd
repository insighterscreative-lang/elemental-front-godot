class_name Siege
extends Node3D
## ASEDIO: LA PRIMERA GRAN GUERRA (startSiege, sgArmy, sgTick de la web).
## El ejercito de la Luz forma en linea (muro de escudos, lanceros, apoyo,
## arqueros y reserva) y aguanta la carga de la horda de Lucifer: orcos,
## duendes, corruptos, demonios y ogros. Tu peleas en la primera fila.

const FRONT := 80.0
const SP := 4.4
const CELL := 4.0
const TIER := {"k": 0.5, "x": 110.0, "hp": 1.5}

## Tabla de unidades (SU de la web).
const SU := {
	"h_rec": {"t": 0, "hp": 100, "dmg": 13, "w": "sw"},
	"h_lig": {"t": 0, "hp": 110, "dmg": 15, "spd": 3.5, "w": "sw"},
	"h_lin": {"t": 0, "hp": 125, "dmg": 16, "w": "sw", "sh": 1},
	"h_pes": {"t": 0, "hp": 150, "dmg": 17, "spd": 3.1, "w": "sw", "sh": 1, "sc": 1.04},
	"h_lan": {"t": 0, "hp": 110, "dmg": 18, "w": "sp"},
	"h_arq": {"t": 0, "hp": 80, "dmg": 10, "w": "bow", "bow": 1},
	"h_vet": {"t": 0, "hp": 150, "dmg": 21, "w": "ax"},
	"e_gue": {"t": 0, "hp": 110, "dmg": 17, "spd": 3.8, "w": "sw"},
	"e_lan": {"t": 0, "hp": 110, "dmg": 18, "spd": 3.7, "w": "sp"},
	"e_arq": {"t": 0, "hp": 80, "dmg": 12, "w": "bow", "bow": 1},
	"d_gue": {"t": 0, "hp": 150, "dmg": 18, "spd": 3.0, "w": "ax"},
	"d_hac": {"t": 0, "hp": 150, "dmg": 21, "spd": 3.0, "w": "ax"},
	"d_gua": {"t": 0, "hp": 190, "dmg": 18, "spd": 2.9, "w": "ax", "sh": 1},
	"o_gue": {"t": 1, "hp": 150, "dmg": 19, "spd": 3.6, "w": "sw", "sh": 1, "sc": 1.12},
	"o_hac": {"t": 1, "hp": 150, "dmg": 21, "spd": 3.6, "w": "ax", "sc": 1.12},
	"o_lan": {"t": 1, "hp": 140, "dmg": 19, "spd": 3.6, "w": "sp", "sc": 1.12},
	"o_arq": {"t": 1, "hp": 110, "dmg": 12, "spd": 3.5, "w": "bow", "bow": 1, "sc": 1.1},
	"o_rom": {"t": 1, "hp": 260, "dmg": 30, "spd": 3.4, "w": "cl", "breaker": 1, "sc": 1.22},
	"o_pes": {"t": 1, "hp": 240, "dmg": 22, "spd": 3.2, "w": "ax", "sh": 1, "sc": 1.22},
	"g_inf": {"t": 1, "hp": 70, "dmg": 11, "spd": 4.2, "w": "sw", "sh": 1, "sc": 0.7},
	"g_lan": {"t": 1, "hp": 65, "dmg": 12, "spd": 4.2, "w": "sp", "sc": 0.7},
	"g_arq": {"t": 1, "hp": 55, "dmg": 9, "spd": 4.2, "w": "bow", "bow": 1, "sc": 0.7},
	"g_hos": {"t": 1, "hp": 60, "dmg": 12, "spd": 4.8, "w": "sw", "sc": 0.68},
	"g_sab": {"t": 1, "hp": 60, "dmg": 12, "spd": 4.6, "w": "sw", "sc": 0.68},
	"r_gue": {"t": 1, "hp": 330, "dmg": 34, "spd": 2.7, "w": "cl", "big": 1, "sc": 1.85},
	"r_lan": {"t": 1, "hp": 300, "dmg": 30, "spd": 2.7, "w": "cl", "bow": 1, "big": 1, "rock": 1, "sc": 1.85},
	"r_rom": {"t": 1, "hp": 360, "dmg": 38, "spd": 2.6, "w": "cl", "big": 1, "breaker": 1, "sc": 1.9},
	"r_pes": {"t": 1, "hp": 420, "dmg": 34, "spd": 2.4, "w": "cl", "big": 1, "sc": 1.95},
	"c_sol": {"t": 1, "hp": 120, "dmg": 17, "w": "sw"},
	"c_lan": {"t": 1, "hp": 115, "dmg": 18, "w": "sp"},
	"c_arq": {"t": 1, "hp": 85, "dmg": 11, "w": "bow", "bow": 1},
	"c_pes": {"t": 1, "hp": 160, "dmg": 18, "spd": 3.2, "w": "sw", "sh": 1, "sc": 1.04},
	"c_vet": {"t": 1, "hp": 160, "dmg": 22, "w": "ax"},
	"x_dem": {"t": 1, "hp": 210, "dmg": 22, "spd": 3.9, "w": "sw", "sc": 1.1},
	"x_dia": {"t": 1, "hp": 95, "dmg": 13, "spd": 4.5, "w": "sw", "sc": 0.78},
}

## Que modelo y arma usa cada unidad en pantalla.
const VIS := {
	"h_rec": ["race_soldado", "espada", "luz"], "h_lig": ["race_soldado", "espada", "luz"],
	"h_lin": ["race_guardia", "espada", "luz"], "h_pes": ["race_guardia", "espada", "luz"],
	"h_lan": ["race_soldado", "lanza", "luz"], "h_arq": ["race_soldado", "", ""],
	"h_vet": ["race_vanguardia", "hacha", "luz"],
	"e_gue": ["race_elfo_asedio", "espada", "luz"], "e_lan": ["race_elfo_asedio", "lanza", "luz"],
	"e_arq": ["race_elfo_asedio", "", ""],
	"d_gue": ["race_enano_asedio", "hacha_ena", "tierra"], "d_hac": ["race_enano_asedio", "hacha_ena", "tierra"],
	"d_gua": ["race_enano_asedio", "martillo_ena", "tierra"],
	"o_gue": ["race_orco_guerrero", "hacha", "fuego"], "o_hac": ["race_orco_hachero", "hacha_ena", "fuego"],
	"o_lan": ["race_orco_lancero", "lanza_orco", "fuego"], "o_arq": ["race_orco_arquero", "", ""],
	"o_rom": ["race_orco_rompe", "martillo_ena", "fuego"], "o_pes": ["race_orco_pesado", "hacha_ena", "fuego"],
	"g_inf": ["race_duende_infanteria", "hacha", "rayo"], "g_lan": ["race_duende_lancero", "lanza_orco", "rayo"],
	"g_arq": ["race_duende_arquero", "", ""], "g_hos": ["race_duende_hostigador", "dagas", "rayo"],
	"g_sab": ["race_duende_hostigador", "dagas", "rayo"],
	"r_gue": ["race_ogro_guerrero", "martillo_ena", "tierra"], "r_pes": ["race_ogro_guerrero", "martillo_ena", "tierra"],
	"r_rom": ["race_ogro_rompescudos", "martillo_ena", "tierra"], "r_lan": ["race_ogro_lanzador", "", ""],
	"c_sol": ["race_bandido", "hacha", "oscuridad"], "c_pes": ["race_bandido", "hacha", "oscuridad"],
	"c_lan": ["race_bandido", "hacha", "oscuridad"], "c_vet": ["race_bandido", "hacha", "oscuridad"],
	"c_arq": ["race_bandido", "", ""],
	"x_dem": ["race_demonio", "hacha", "oscuridad"], "x_dia": ["race_diablillo", "dagas", "oscuridad"],
}
const VIS_SC := {"race_enano_asedio": 0.82}
const NPOSE := 5
const POSE_SRC := [0, 1, 2, 4, 5]  # idle, paso A, paso B, golpe, escudo


class Agent:
	var type := ""
	var team := 0
	var x := 0.0
	var z := 0.0
	var tx := 0.0
	var tz := 0.0
	var yaw := 0.0
	var hp := 100.0
	var mhp := 100.0
	var alive := true
	var cd := 1.0
	var sw := 0.0
	var role := ""
	var sec := 0
	var tgt: Agent = null
	var tgt_pl := false
	var rt := 0.0
	var mv := 0.0
	var vis := 0
	var sc := 1.0
	var spd := 3.4
	var dmg := 15.0
	var shield := false
	var big := false
	var breaker := false
	var bow := false
	var rock := false
	var wsp := false
	var dead_t := 0.0
	var fall := 0.0
	var fvx := 0.0
	var fvz := 0.0
	var fvy := 0.0
	var fy := 0.0
	var flying := false
	var down := 0.0
	var blk := 0.0
	var stg := 0.0
	var eng := false
	var free := false
	var bob := 0.0
	var col := 0
	var rk := 0
	var sx := 0.0
	var wp: Array = []
	var spk := 1.0
	var shot := 0.0


var game
var A: Array[Agent] = []
var grid := {}
var t := 0.0
var phase := 0
var hold := 0.0
var hold_done := false
var flank_t := -1.0
var endgame := false
var over := false
var luc_anc := -150.0
var luc_rs := 2.6
var luc_f := -150.0
var vol := [3.0, 6.0]
var inbound := -99.0
var arrows: Array = []
var init_n := [1, 1]
var alive_n := [0, 0]
var kills := 0
var loaded := false
var X := 110.0
var visuals: Array = []  # {key, mms:[MultiMeshInstance3D x NPOSE*2], cap}
var arrow_mm: MultiMeshInstance3D
var hud: Control
var _ph: Label
var _cnt: Label
var _bars: Array = []
var _load: Control
var _load_bar: ColorRect
var _end_t := -1.0
var _fr := 0
var _x_off := 0.0
var _z_end := 0.0


func start(g) -> void:
	game = g
	X = TIER["x"]
	_build_hud()
	A = _army()
	init_n = [0, 0]
	for a in A:
		init_n[a.team] += 1
	# El jugador toma el lugar de un escudo de la primera fila
	var best: Agent = null
	var bd := 1e9
	for a in A:
		if a.team == 0 and a.role == "front" and a.shield:
			var d := absf(a.tx)
			if d < bd:
				bd = d
				best = a
	var pp := Vector3(0, 0.1, FRONT)
	if best:
		best.alive = false
		best.hp = 0
		best.dead_t = 999.0
		best.vis = -1
		pp = Vector3(best.tx, 0.1, best.tz)
	game.player.global_position = pp
	game.player.yaw = PI
	await _prepare()
	if not is_inside_tree():
		return
	loaded = true
	game.player.input_enabled = true
	_phase_txt("LOS EJERCITOS AVANZAN")
	if game.hud:
		game.hud.banner("PRIMERA GRAN GUERRA", "AGUANTA LA LINEA")
	Sfx.play("wave")


# ------------------------------------------------------------------
# Ejercitos (sgArmy)
# ------------------------------------------------------------------

func _agent(type: String, x: float, z: float, role: String) -> Agent:
	var U: Dictionary = SU[type]
	var a := Agent.new()
	a.type = type
	a.team = int(U["t"])
	a.x = x
	a.z = z
	a.tx = x
	a.tz = z
	a.yaw = 0.0 if a.team == 1 else PI
	var H := float(U["hp"]) * (1.0 if a.team == 1 else 1.0) * (1.15 if a.team == 1 else 1.0) * float(TIER["hp"]) * 0.5
	a.hp = H
	a.mhp = H
	a.role = role
	a.cd = randf_range(0.3, 1.5)
	a.rt = randf() * 0.6
	a.spd = float(U.get("spd", 3.4))
	a.dmg = float(U["dmg"])
	a.shield = U.has("sh")
	a.big = U.has("big")
	a.breaker = U.has("breaker")
	a.bow = U.has("bow")
	a.rock = U.has("rock")
	a.wsp = str(U["w"]) == "sp"
	a.bob = randf() * 6.0
	a.shot = randf_range(1.0, 4.0)
	var vk: Array = VIS[type]
	a.sc = float(U.get("sc", 1.0)) * float(VIS_SC.get(vk[0], 1.0))
	a.sec = clampi(int(floor((x + X) / (2.0 * X / 5.0))), 0, 4)
	return a


func _army() -> Array[Agent]:
	var out: Array[Agent] = []
	var K: float = Game.tr_k()
	_x_off = 0.0
	_z_end = 0.0
	var add := func(types: Array, n: int, z0: float, spread: float, role: String, dir := 1) -> void:
		var per := maxi(4, int(floor(2.0 * spread / SP)))
		var rows := int(ceil(float(n) / per))
		for r in rows:
			var m := mini(per, n - r * per)
			for i in m:
				var x := -spread + (i + 0.5) * (2.0 * spread / m) + _x_off * (-1 if r % 2 else 1) + randf_range(-0.4, 0.4)
				var z := z0 + dir * r * SP + randf_range(-0.3, 0.3)
				var tp: String = types[(i + r * 3) % types.size()]
				out.append(_agent(tp, x, z, role))
		_z_end = z0 + dir * rows * SP
	var perF := maxi(4, int(floor(2.0 * (X - 5.0) / SP)))
	add.call(["h_pes", "h_lin", "h_pes", "h_pes", "h_lin"], perF, FRONT, X - 5.0, "front")
	_x_off = SP * 0.25
	add.call(["h_lan", "e_lan", "h_lan", "e_lan"], perF, FRONT + 2.7, X - 5.0, "second")
	add.call(["h_lan", "e_lan", "h_lan", "e_lan"], perF, FRONT + 2.7 + SP * 0.75, X - 5.0, "second")
	_x_off = 0.0
	var line3 := _z_end - 1.0
	add.call(["d_hac", "d_gue", "d_hac", "d_gua", "d_hac", "d_gue"], maxi(perF, int(round(940 * K)) - perF * 3), line3, X - 8.0, "sup")
	add.call(["e_arq", "e_arq", "h_arq", "e_arq", "h_arq"], int(round(200 * K)), _z_end + 5.0, X - 15.0, "arch")
	add.call(["h_vet", "e_gue", "h_lig", "e_gue", "h_rec", "h_vet"], int(round(160 * K)), _z_end + 6.0, X - 40.0, "res")
	# La horda de Lucifer, en bloques por raza
	var LL := [
		[["o_gue", "o_hac", "o_lan", "o_pes", "o_gue", "o_hac"], 0.3],
		[["g_inf", "g_lan", "g_hos", "g_sab", "g_inf"], 0.2],
		[["c_sol", "c_pes", "c_lan", "c_vet", "c_sol"], 0.24],
		[["x_dem", "x_dia", "x_dem", "x_dem"], 0.13],
		[["r_gue", "r_pes", "r_rom", "o_rom", "r_gue"], 0.13],
	]
	var NL := int(round(1700 * K))
	var w := 2.0 * X * 0.94
	var cols := maxi(6, int(floor(w / SP)))
	var H: Array[Agent] = []
	for blk in LL:
		var C: Array = blk[0]
		var n := int(round(NL * float(blk[1])))
		for k in n:
			var a := _agent(C[(k % cols + (k / cols) * 2) % C.size()], 0, -150, "horde")
			H.append(a)
	# Orden: escudos y lanzas adelante, luego el resto, ogros atras
	var cls := func(a: Agent) -> int:
		return 4 if (a.big or a.breaker) else (0 if a.shield else (1 if a.wsp else 2))
	var rows: Array[Agent] = []
	for c in [0, 1, 2, 4]:
		for a in H:
			if cls.call(a) == c:
				rows.append(a)
	var back := -150.0
	for k in rows.size():
		var a := rows[k]
		var r := k / cols
		var c := k % cols
		a.col = c
		a.rk = r
		a.sx = -w / 2.0 + (c + 0.5) * (w / cols) + (0.35 if r % 2 else 0.0)
		a.x = a.sx + randf_range(-0.3, 0.3)
		a.z = -150.0 - r * luc_rs + randf_range(-0.3, 0.3)
		a.tx = a.sx
		a.tz = a.z
		a.sec = clampi(int(floor((a.x + X) / (2.0 * X / 5.0))), 0, 4)
		back = minf(back, a.z)
		out.append(a)
	add.call(["c_arq", "o_arq", "c_arq", "g_arq", "c_arq", "o_arq", "r_lan"], int(round(220 * K)), back - 10.0, X - 10.0, "arch", -1)
	for a in out:
		if a.team == 1 and a.role == "arch":
			a.yaw = 0.0
	return out


# ------------------------------------------------------------------
# Horneado de la multitud (con barra de carga)
# ------------------------------------------------------------------

func _prepare() -> void:
	var keys := []
	var kidx := {}
	for a in A:
		if a.vis < 0:
			continue
		var vk: Array = VIS[a.type]
		var key := "%s|%s|%s" % vk
		if not kidx.has(key):
			kidx[key] = keys.size()
			keys.append(vk)
		a.vis = kidx[key]
	var caps := []
	caps.resize(keys.size())
	caps.fill(0)
	for a in A:
		if a.vis >= 0:
			caps[a.vis] += 1
	_load.visible = true
	for i in keys.size():
		var vk: Array = keys[i]
		_load_bar.size.x = 400.0 * float(i) / keys.size()
		await get_tree().process_frame
		if not is_inside_tree():
			return
		var poses: Array = SiegeCrowd.poses_for(self, vk[0], vk[1], vk[2])
		var mms := []
		for lod in 2:
			for p in NPOSE:
				var mesh: Mesh = poses[POSE_SRC[p]]
				if lod == 1:
					mesh = _lod_mesh(mesh)
				var mm := MultiMesh.new()
				mm.transform_format = MultiMesh.TRANSFORM_3D
				mm.mesh = mesh
				mm.instance_count = int(caps[i])
				mm.visible_instance_count = 0
				var mi := MultiMeshInstance3D.new()
				mi.multimesh = mm
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if lod == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				mi.custom_aabb = AABB(Vector3(-400, -10, -500), Vector3(800, 40, 900))
				add_child(mi)
				mms.append(mi)
		visuals.append({"mms": mms, "cap": int(caps[i])})
	_load.visible = false
	# Flechas
	var am := MultiMesh.new()
	am.transform_format = MultiMesh.TRANSFORM_3D
	var bm := BoxMesh.new()
	bm.size = Vector3(0.04, 0.04, 0.9)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color8(0x3a, 0x2c, 0x20)
	bm.material = mat
	am.mesh = bm
	am.instance_count = 1400
	am.visible_instance_count = 0
	arrow_mm = MultiMeshInstance3D.new()
	arrow_mm.multimesh = am
	arrow_mm.custom_aabb = AABB(Vector3(-400, -10, -500), Vector3(800, 120, 900))
	add_child(arrow_mm)


static var _lod_cache := {}


func _lod_mesh(m: Mesh) -> Mesh:
	if _lod_cache.has(m):
		return _lod_cache[m]
	var im := ImporterMesh.new()
	for s in m.get_surface_count():
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(s), [], {}, m.surface_get_material(s))
	im.generate_lods(25.0, 60.0, [])
	var out := ArrayMesh.new()
	for s in im.get_surface_count():
		var arr := im.get_surface_arrays(s)
		var n := im.get_surface_lod_count(s)
		if n > 0:
			var full: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			var pick := n - 1
			for l in n:
				if im.get_surface_lod_indices(s, l).size() <= full.size() * 0.12:
					pick = l
					break
			arr[Mesh.ARRAY_INDEX] = im.get_surface_lod_indices(s, pick)
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		out.surface_set_material(s, im.get_surface_material(s))
	_lod_cache[m] = out
	return out


# ------------------------------------------------------------------
# Rejilla espacial (sgHash, sgEach)
# ------------------------------------------------------------------

func _key(x: float, z: float) -> int:
	return (int(floor(x / CELL)) + 1000) * 4000 + int(floor(z / CELL)) + 1000


func _hash() -> void:
	grid.clear()
	for a in A:
		if not a.alive:
			continue
		var k := _key(a.x, a.z)
		if grid.has(k):
			(grid[k] as Array).append(a)
		else:
			grid[k] = [a]


func each(x: float, z: float, r: float) -> Array:
	var out := []
	var r2 := r * r
	var i0 := int(floor((x - r) / CELL))
	var i1 := int(floor((x + r) / CELL))
	var j0 := int(floor((z - r) / CELL))
	var j1 := int(floor((z + r) / CELL))
	for i in range(i0, i1 + 1):
		for j in range(j0, j1 + 1):
			var k := (i + 1000) * 4000 + j + 1000
			if not grid.has(k):
				continue
			for o in grid[k]:
				var dx: float = o.x - x
				var dz: float = o.z - z
				if dx * dx + dz * dz <= r2:
					out.append(o)
	return out


func _nearest(a: Agent, r: float) -> Agent:
	var b: Agent = null
	var bd := r * r
	var i0 := int(floor((a.x - r) / CELL))
	var i1 := int(floor((a.x + r) / CELL))
	var j0 := int(floor((a.z - r) / CELL))
	var j1 := int(floor((a.z + r) / CELL))
	for i in range(i0, i1 + 1):
		for j in range(j0, j1 + 1):
			var k := (i + 1000) * 4000 + j + 1000
			if not grid.has(k):
				continue
			for o: Agent in grid[k]:
				if o.team == a.team or not o.alive:
					continue
				var dx := o.x - a.x
				var dz := o.z - a.z
				var d := dx * dx + dz * dz
				if d < bd:
					bd = d
					b = o
	return b


# ------------------------------------------------------------------
# Combate
# ------------------------------------------------------------------

func damage(a: Agent, d: float, by_pl := false) -> void:
	if not a.alive:
		return
	a.stg = maxf(a.stg, 0.25)
	if a.team == 0 and (a.role == "front" or a.role == "second") and not endgame:
		d *= 0.72
	if hold > 0.0 and a.team == 0 and a.role == "front":
		d *= 0.4
	if a.shield and a.team == 0 and t > inbound and t < inbound + 4.2:
		d *= 0.3
	a.hp -= d
	if a.hp <= 0.0:
		_kill(a, by_pl)


func _kill(a: Agent, by_pl: bool) -> void:
	a.alive = false
	a.hp = 0.0
	a.dead_t = 0.0
	a.fall = randf_range(-0.4, 0.4)
	a.eng = false
	if a.team == 1:
		kills += 1
		if by_pl:
			game.score += 10
	if randf() < 0.25:
		Sfx.play("hurt", -14.0)


func _fling(b: Agent, dx: float, dz: float, pw: float) -> void:
	var d := maxf(0.01, sqrt(dx * dx + dz * dz))
	b.fvx = dx / d * pw
	b.fvz = dz / d * pw
	b.fvy = pw * 0.9
	b.fy = 0.0
	b.flying = true


func _strike(a: Agent, b: Agent) -> void:
	a.sw = 1.0
	var dx := b.x - a.x
	var dz := b.z - a.z
	var d := maxf(0.01, sqrt(dx * dx + dz * dz))
	if a.shield and not b.big and randf() < 0.15:
		b.x += dx / d * 0.9
		b.z += dz / d * 0.9
		b.stg = 0.5
		return
	var facing := sin(b.yaw) * (-dx / d) + cos(b.yaw) * (-dz / d)
	if b.shield and facing > 0.3 and randf() < (0.12 if a.breaker else 0.5):
		b.blk = 0.3
		return
	if facing > 0.3 and randf() < 0.22:
		b.blk = 0.2
		return
	if randf() > 0.7:
		return
	var k := (1.0 if endgame else (0.75 if a.team == 0 else 5.0)) * 0.12 * (1.8 if endgame else 1.0)
	damage(b, a.dmg * randf_range(0.8, 1.2) * k)
	if a.big:
		var nf := 0
		for o in each(a.x + dx / d * 1.2, a.z + dz / d * 1.2, 2.2):
			if o.team != a.team and o.alive and nf < 3:
				nf += 1
				if o != b:
					damage(o, a.dmg * 0.4 * 0.12)
				_fling(o, o.x - a.x, o.z - a.z, randf_range(5, 8))
	elif a.breaker:
		_fling(b, dx, dz, randf_range(3.5, 5))


## Golpe del jugador (siegeMelee): hasta 2 enemigos dentro del arco.
func player_melee(p: Vector3, f: Vector3, rng: float, arc: float, dmg: float, heavy: bool) -> int:
	var nh := 0
	for o in each(p.x, p.z, rng + 0.6):
		if o.team != 1 or not o.alive or nh >= 2:
			continue
		var dx: float = o.x - p.x
		var dz: float = o.z - p.z
		var d := maxf(0.01, sqrt(dx * dx + dz * dz))
		if d > 0.6 and acos(clampf((dx * f.x + dz * f.z) / d, -1.0, 1.0)) > arc / 2.0:
			continue
		nh += 1
		damage(o, dmg, true)
		if heavy:
			_fling(o, dx, dz, 7.0 if game.player.weapon == "martillo" else 4.5)
		else:
			o.x += dx / d * 0.5
			o.z += dz / d * 0.5
		Fx.burst(game, Vector3(o.x, 1.2, o.z), Color8(0xff, 0x40, 0x40), 4, 2.0, 0.3)
	return nh


## Poderes de area: dano a la horda dentro del radio.
func area(p: Vector3, r: float, dmg: float) -> void:
	for o in each(p.x, p.z, r):
		if o.team != 1 or not o.alive:
			continue
		damage(o, dmg * 0.8, true)
		if o.alive:
			_fling(o, o.x - p.x, o.z - p.z, 5.0)


# ------------------------------------------------------------------
# Flechas (sgVolley, sgArrow)
# ------------------------------------------------------------------

func _volley(team: int) -> bool:
	var shooters: Array[Agent] = []
	for a in A:
		if a.alive and a.team == team and a.role == "arch" and not a.eng:
			shooters.append(a)
	if shooters.is_empty():
		return false
	var foes: Array[Agent] = []
	for a in A:
		if a.alive and a.team != team and not a.flying:
			if team == 0 and a.z > luc_f - 40.0:
				foes.append(a)
			elif team == 1 and (a.role == "front" or a.role == "second" or a.role == "sup" or a.role == "arch"):
				foes.append(a)
	if foes.is_empty():
		return false
	for s in shooters:
		if arrows.size() > 1300:
			break
		var f := foes[randi() % foes.size()]
		var tx := f.x + randf_range(-2, 2)
		var tz := f.z + randf_range(-2, 2)
		if team == 1 and randf() < 0.04:
			var pp: Vector3 = game.player.global_position
			tx = pp.x + randf_range(-1.5, 1.5)
			tz = pp.z + randf_range(-1.5, 1.5)
		var dist := Vector2(tx - s.x, tz - s.z).length()
		var T := clampf(dist / 55.0, 1.0, 4.0)
		arrows.append({"x0": s.x, "z0": s.z, "x1": tx, "z1": tz, "t": -randf_range(0, 0.9), "T": T,
			"h": maxf(10.0, dist * 0.2) if not s.rock else maxf(8.0, dist * 0.25), "team": team, "rock": s.rock})
	if team == 1:
		inbound = t + 1.0
		if phase >= 1 and randf() < 0.5 and game.hud:
			game.hud.banner("ESCUDOS ARRIBA", "")
	Sfx.play("bow", -6.0)
	return true


func _arrows_tick(dt: float) -> void:
	var buf := PackedFloat32Array()
	buf.resize(1400 * 12)
	var n := 0
	var pl = game.player
	var pp: Vector3 = pl.global_position
	for i in range(arrows.size() - 1, -1, -1):
		var r: Dictionary = arrows[i]
		r["t"] = float(r["t"]) + dt
		var tt: float = r["t"]
		if tt < 0.0:
			continue
		var k := tt / float(r["T"])
		if k >= 1.0:
			var rad := 2.2 if r["rock"] else 1.0
			for o in each(float(r["x1"]), float(r["z1"]), rad):
				if o.team != int(r["team"]) and o.alive:
					damage(o, (26.0 if r["rock"] else 7.0) * (0.12 if o.team == 0 else 1.0) * (5.0 if o.team == 0 else 1.0))
					if r["rock"]:
						_fling(o, o.x - float(r["x1"]), o.z - float(r["z1"]), 5.0)
			if int(r["team"]) == 1 and not pl.dead and Vector2(pp.x - float(r["x1"]), pp.z - float(r["z1"])).length() < rad:
				pl.hurt(18.0 if r["rock"] else 6.0, Vector3(float(r["x0"]), 1, float(r["z0"])))
			if r["rock"]:
				Fx.burst(game, Vector3(float(r["x1"]), 0.5, float(r["z1"])), Color8(0x8a, 0x7a, 0x60), 10, 5.0, 0.5)
			arrows.remove_at(i)
			continue
		if n >= 1400:
			continue
		var x := lerpf(float(r["x0"]), float(r["x1"]), k)
		var z := lerpf(float(r["z0"]), float(r["z1"]), k)
		var y := 1.6 + 4.0 * float(r["h"]) * k * (1.0 - k)
		var dx := float(r["x1"]) - float(r["x0"])
		var dz := float(r["z1"]) - float(r["z0"])
		var dy := 4.0 * float(r["h"]) * (1.0 - 2.0 * k) + (-1.6)
		var dir := Vector3(dx, dy, dz).normalized()
		var bs := Basis.looking_at(dir, Vector3.UP) if absf(dir.y) < 0.99 else Basis.IDENTITY
		if r["rock"]:
			bs = bs.scaled(Vector3(10, 10, 0.5))
		var o := n * 12
		buf[o] = bs.x.x; buf[o + 1] = bs.y.x; buf[o + 2] = bs.z.x; buf[o + 3] = x
		buf[o + 4] = bs.x.y; buf[o + 5] = bs.y.y; buf[o + 6] = bs.z.y; buf[o + 7] = y
		buf[o + 8] = bs.x.z; buf[o + 9] = bs.y.z; buf[o + 10] = bs.z.z; buf[o + 11] = z
		n += 1
	if arrow_mm:
		RenderingServer.multimesh_set_buffer(arrow_mm.multimesh.get_rid(), buf)
		arrow_mm.multimesh.visible_instance_count = n


# ------------------------------------------------------------------
# Cada cuadro (sgTick)
# ------------------------------------------------------------------

func tick(dt: float) -> void:
	if not loaded:
		return
	t += dt
	_fr += 1
	var pl = game.player
	var pp: Vector3 = pl.global_position
	if _end_t >= 0.0:
		_end_t -= dt
		if _end_t < 0.0:
			game.show_menu()
			return
	_hash()
	# Frente de la horda
	var lf := -999.0
	for a in A:
		if a.alive and a.team == 1 and a.role == "horde" and not a.eng and a.z > lf:
			lf = a.z
	luc_f = lf
	if not endgame:
		luc_anc = minf(luc_anc + (3.8 if FRONT - luc_anc < 60.0 else 3.2) * dt, FRONT - 1.5)
	var gap := FRONT - lf
	if phase == 0 and gap < 170.0:
		phase = 1
		_phase_txt("LLUVIA DE FLECHAS")
	if phase == 1 and gap < 30.0:
		phase = 2
		hold = 35.0
		_phase_txt("FRENAR LA CARGA")
		if game.hud:
			game.hud.banner("AGUANTEN LA CARGA", "")
		Sfx.play("wave")
	if hold > 0.0:
		hold -= dt
		if hold <= 0.0:
			_hold_end()
	if flank_t > 0.0:
		flank_t -= dt
		if flank_t <= 0.0:
			_flank()
	vol[0] -= dt
	vol[1] -= dt
	if vol[0] <= 0.0:
		vol[0] = 5.0 if (phase >= 1 and _volley(0)) else 1.0
	if vol[1] <= 0.0:
		vol[1] = 5.0 if (t > 6.0 and _volley(1)) else 1.0
	alive_n = [0, 0]
	var secs := [[0, 0], [0, 0], [0, 0], [0, 0], [0, 0]]
	var pl_alive: bool = not pl.dead
	for a in A:
		if not a.alive:
			a.dead_t += dt
			if a.flying:
				_fly(a, dt)
			continue
		alive_n[a.team] += 1
		if absf(a.z - FRONT) < 40.0:
			secs[a.sec][a.team] += 1
		if a.sw > 0.0:
			a.sw = maxf(0.0, a.sw - dt * 2.2)
		if a.blk > 0.0:
			a.blk -= dt
		if a.flying:
			_fly(a, dt)
			if not a.flying:
				a.down = 0.9
			a.mv = 0.0
			a.eng = false
			continue
		if a.down > 0.0:
			a.down -= dt
			a.mv = 0.0
			continue
		if a.stg > 0.0:
			a.stg -= dt
		# Buscar objetivo
		a.rt -= dt
		if a.rt <= 0.0:
			a.rt = randf_range(0.35, 0.6)
			var R := 3.2
			if a.team == 1:
				R = 6.0 if a.role != "arch" else 3.0
			elif a.free or endgame:
				R = 14.0
			elif a.role == "arch" or a.role == "res":
				R = 2.5
			a.tgt = _nearest(a, R)
			a.tgt_pl = false
			if a.team == 1 and pl_alive:
				var dpx := pp.x - a.x
				var dpz := pp.z - a.z
				var dp := dpx * dpx + dpz * dpz
				var dt2 := 1e9
				if a.tgt:
					dt2 = (a.tgt.x - a.x) * (a.tgt.x - a.x) + (a.tgt.z - a.z) * (a.tgt.z - a.z)
				if dp < R * R and dp < dt2 + 1.0:
					a.tgt = null
					a.tgt_pl = true
		var gx := 0.0
		var gz := 0.0
		var has_t := false
		if a.tgt_pl and pl_alive:
			gx = pp.x
			gz = pp.z
			has_t = true
		elif a.tgt and a.tgt.alive:
			gx = a.tgt.x
			gz = a.tgt.z
			has_t = true
		else:
			a.tgt = null
			a.tgt_pl = false
		var spd := a.spd * a.spk
		if a.stg > 0.0:
			spd *= 0.3
		a.mv = 0.0
		if has_t:
			var dx := gx - a.x
			var dz := gz - a.z
			var d := sqrt(dx * dx + dz * dz)
			var reach := 1.35 + (0.6 if a.wsp else 0.0) + (0.9 if a.big else 0.0)
			a.yaw = atan2(dx, dz)
			if d > reach:
				a.eng = false
				var ok := true
				if a.team == 0 and not a.free and not endgame:
					var lx := a.x + dx / d * spd * dt - a.tx
					var lz := a.z + dz / d * spd * dt - a.tz
					ok = lx * lx + lz * lz < 4.0
				if ok:
					a.x += dx / d * spd * dt
					a.z += dz / d * spd * dt
					a.mv = 1.0
			else:
				a.eng = true
				a.cd -= dt
				if a.cd <= 0.0 and a.stg <= 0.0:
					a.cd = randf_range(0.9, 1.6) * (1.4 if a.big else 1.0)
					if a.tgt_pl:
						a.sw = 1.0
						pl.hurt(a.dmg * 0.55 * (1.4 if a.big else 1.0), Vector3(a.x, 1.0, a.z))
						if a.big and not pl.blocking:
							game.shake(0.25)
					else:
						_strike(a, a.tgt)
		else:
			a.eng = false
			_goal(a, spd, dt)
	# Separacion
	_separate(pp)
	_sector_bars(secs)
	_cnt.text = "LUZ %d      LUCIFER %d" % [alive_n[0], alive_n[1]]
	_arrows_tick(dt)
	_render()
	if not over:
		if float(alive_n[1]) <= init_n[1] * 0.35 and not endgame and hold_done:
			endgame = true
			_phase_txt("A LA CARGA")
			if game.hud:
				game.hud.banner("A LA CARGA", "LA HORDA RETROCEDE")
			for a in A:
				if a.team == 0:
					a.free = true
		if alive_n[1] <= maxi(3, int(init_n[1] * 0.03)):
			_end(true)
		elif alive_n[0] <= int(init_n[0] * 0.08):
			_end(false)


func _goal(a: Agent, spd: float, dt: float) -> void:
	var gx := a.tx
	var gz := a.tz
	if a.team == 1:
		if a.wp.size() > 0:
			var w: Vector2 = a.wp[0]
			gx = w.x
			gz = w.y
			if Vector2(gx - a.x, gz - a.z).length() < 3.0:
				a.wp.pop_front()
		elif a.role == "horde":
			gx = a.sx
			gz = luc_anc - a.rk * luc_rs
			if hold_done or endgame:
				gz = FRONT + 6.0
		elif a.role == "arch":
			gz = minf(a.tz + t * 0.8, luc_anc - 40.0)
	elif a.free:
		gz = minf(a.tz, luc_f + 2.0) if endgame else a.tz
	var dx := gx - a.x
	var dz := gz - a.z
	var d := sqrt(dx * dx + dz * dz)
	if d > 0.3:
		var s := minf(spd * dt, d)
		a.x += dx / d * s
		a.z += dz / d * s
		a.mv = 1.0
		a.yaw = lerp_angle(a.yaw, atan2(dx, dz), minf(1.0, dt * 6.0))
	else:
		a.yaw = lerp_angle(a.yaw, 0.0 if a.team == 1 else PI, minf(1.0, dt * 3.0))


func _fly(a: Agent, dt: float) -> void:
	a.x += a.fvx * dt
	a.z += a.fvz * dt
	a.fvy -= 20.0 * dt
	a.fy += a.fvy * dt
	if a.fy <= 0.0:
		a.fy = 0.0
		a.flying = false


func _separate(pp: Vector3) -> void:
	var half := _fr % 2
	for k in grid:
		var L: Array = grid[k]
		var n := L.size()
		if n < 2:
			continue
		for i in range(half, n, 2):
			var a: Agent = L[i]
			for j in n:
				if j == i:
					continue
				var o: Agent = L[j]
				var dx := a.x - o.x
				var dz := a.z - o.z
				var d2 := dx * dx + dz * dz
				var rr := 0.75 * (a.sc + o.sc)
				if d2 < rr * rr and d2 > 0.0001:
					var d := sqrt(d2)
					var push := (rr - d) * 0.35
					a.x += dx / d * push
					a.z += dz / d * push
	for o in each(pp.x, pp.z, 1.3):
		var dx: float = o.x - pp.x
		var dz: float = o.z - pp.z
		var d := maxf(0.01, sqrt(dx * dx + dz * dz))
		var rr: float = 0.75 + 0.45 * o.sc
		if d < rr:
			o.x += dx / d * (rr - d)
			o.z += dz / d * (rr - d)


func _hold_end() -> void:
	hold = 0.0
	hold_done = true
	flank_t = 22.0
	_phase_txt("EL CHOQUE")
	if game.hud:
		game.hud.banner("LOS OGROS ROMPEN LA LINEA", "")
	Sfx.play("wave")
	for a in A:
		if a.team == 1 and a.big and a.alive:
			a.spk = 1.7
		if a.team == 0 and (a.role == "front" or a.role == "second" or a.role == "sup"):
			a.free = true


func _flank() -> void:
	var n := 0
	var lim := int(round(70 * float(TIER["k"])))
	for a in A:
		if n >= lim:
			break
		if a.team != 1 or not a.alive or a.eng or a.big or not a.type.begins_with("g_"):
			continue
		var dir := 1 if n % 2 else -1
		a.wp = [Vector2(dir * (X + 10 + randf() * 8), a.z), Vector2(dir * (X + 8 + randf() * 6), FRONT + randf_range(10, 20)),
			Vector2(dir * (X - 18 + randf_range(-6, 6)), FRONT + 30.0)]
		a.spk = 1.35
		a.role = "flank"
		n += 1
	if n > 0:
		_phase_txt("DEFIENDE A LOS ARQUEROS")
		if game.hud:
			game.hud.banner("LOS DUENDES ATACAN A LOS ARQUEROS", "")


func _end(win: bool) -> void:
	over = true
	_phase_txt("VICTORIA" if win else "DERROTA")
	if game.hud:
		if win:
			game.hud.banner("EL EJERCITO DE LUCIFER HA CAIDO", "LA LUZ RESISTE   %d BAJAS" % kills)
		else:
			game.hud.banner("LAS LINEAS HAN CAIDO", "NO QUEDA NADIE EN PIE")
	Sfx.play("wave" if win else "die")
	_end_t = 5.0


# ------------------------------------------------------------------
# Dibujo de la multitud
# ------------------------------------------------------------------

func _render() -> void:
	var cam: Camera3D = game.cam
	var cp := cam.global_position
	var nv := visuals.size()
	var bufs := []
	var cnts := []
	var caps := []
	for v in nv:
		var cap: int = visuals[v]["cap"]
		caps.append(cap)
		var b := PackedFloat32Array()
		b.resize(cap * 12 * NPOSE * 2)
		bufs.append(b)
		var c := PackedInt32Array()
		c.resize(NPOSE * 2)
		cnts.append(c)
	# Se agrupa por visual para escribir cada buffer en una variable local
	var by_vis := []
	by_vis.resize(nv)
	for v in nv:
		by_vis[v] = []
	for a in A:
		if a.vis >= 0 and (a.alive or a.dead_t < 60.0):
			(by_vis[a.vis] as Array).append(a)
	for v in nv:
		var b: PackedFloat32Array = bufs[v]
		bufs[v] = null
		var c: PackedInt32Array = cnts[v]
		var cap: int = caps[v]
		for a: Agent in by_vis[v]:
			var pose := 0
			var lying := false
			if not a.alive:
				lying = true
			elif a.flying:
				pose = 3
			elif a.sw > 0.55:
				pose = 3
			elif a.blk > 0.0 or (a.shield and a.team == 0 and t > inbound and t < inbound + 4.2):
				pose = 4
			elif a.mv > 0.3:
				pose = 1 if fmod(t * 1.7 * a.spd / 3.4 + a.bob, 1.0) < 0.5 else 2
			var dx := a.x - cp.x
			var dz := a.z - cp.z
			var lod := 0 if dx * dx + dz * dz < 1600.0 else 1
			var slot := lod * NPOSE + pose
			var i := c[slot]
			if i >= cap:
				continue
			c[slot] = i + 1
			var o := (slot * cap + i) * 12
			var s := a.sc
			var y := a.fy
			if lying:
				var bs := Basis(Vector3.UP, a.yaw + a.fall) * Basis(Vector3.RIGHT, -PI * 0.5 * minf(1.0, a.dead_t * 2.5))
				bs = bs.scaled(Vector3(s, s, s))
				b[o] = bs.x.x; b[o + 1] = bs.y.x; b[o + 2] = bs.z.x; b[o + 3] = a.x
				b[o + 4] = bs.x.y; b[o + 5] = bs.y.y; b[o + 6] = bs.z.y; b[o + 7] = 0.15
				b[o + 8] = bs.x.z; b[o + 9] = bs.y.z; b[o + 10] = bs.z.z; b[o + 11] = a.z
			else:
				var cy := cos(a.yaw) * s
				var sy := sin(a.yaw) * s
				b[o] = cy; b[o + 1] = 0.0; b[o + 2] = sy; b[o + 3] = a.x
				b[o + 4] = 0.0; b[o + 5] = s; b[o + 6] = 0.0; b[o + 7] = y
				b[o + 8] = -sy; b[o + 9] = 0.0; b[o + 10] = cy; b[o + 11] = a.z
		var mms: Array = visuals[v]["mms"]
		for slot in NPOSE * 2:
			var mm: MultiMesh = (mms[slot] as MultiMeshInstance3D).multimesh
			if cap == 0:
				continue
			RenderingServer.multimesh_set_buffer(mm.get_rid(), b.slice(slot * cap * 12, (slot + 1) * cap * 12))
			mm.visible_instance_count = c[slot]


# ------------------------------------------------------------------
# Interfaz (sgHud)
# ------------------------------------------------------------------

func _build_hud() -> void:
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.ui.add_child(hud)
	_ph = UIStyle.label("", 22, UIStyle.GOLD, UIStyle.title_font())
	_ph.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ph.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_ph.position = Vector2(-300, 74)
	_ph.size = Vector2(600, 30)
	hud.add_child(_ph)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	row.position = Vector2(-153, 110)
	for i in 5:
		var bg := ColorRect.new()
		bg.color = Color8(0xd9, 0x4a, 0x3d)
		bg.custom_minimum_size = Vector2(56, 8)
		var fg := ColorRect.new()
		fg.color = Color8(0xff, 0xd3, 0x4d)
		fg.size = Vector2(28, 8)
		bg.add_child(fg)
		row.add_child(bg)
		_bars.append(fg)
	hud.add_child(row)
	_cnt = UIStyle.label("", 13, UIStyle.TEXT, UIStyle.head_font())
	_cnt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cnt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_cnt.position = Vector2(-300, 124)
	_cnt.size = Vector2(600, 20)
	hud.add_child(_cnt)
	_load = Control.new()
	_load.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.03, 0.05, 0.92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_load.add_child(shade)
	var lt := UIStyle.label("PREPARANDO LA BATALLA", 30, UIStyle.GOLD, UIStyle.title_font())
	lt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lt.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lt.position = Vector2(-300, -50)
	lt.size = Vector2(600, 40)
	_load.add_child(lt)
	var lb := ColorRect.new()
	lb.color = Color(1, 1, 1, 0.12)
	lb.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	lb.position = Vector2(-200, 10)
	lb.size = Vector2(400, 6)
	_load.add_child(lb)
	_load_bar = ColorRect.new()
	_load_bar.color = UIStyle.GOLD
	_load_bar.size = Vector2(0, 6)
	lb.add_child(_load_bar)
	_load.visible = false
	hud.add_child(_load)


func _phase_txt(s: String) -> void:
	_ph.text = s


func _sector_bars(secs: Array) -> void:
	for i in 5:
		var s: Array = secs[i]
		var tot := int(s[0]) + int(s[1])
		var k := 0.5 if tot == 0 else float(s[0]) / tot
		(_bars[i] as ColorRect).size.x = 56.0 * k


func cleanup() -> void:
	if hud:
		hud.queue_free()
	queue_free()
