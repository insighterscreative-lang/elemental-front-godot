class_name Siege
extends Node3D
## ASEDIO: LA PRIMERA GRAN GUERRA (startSiege, sgArmy, sgTick de la web).
## El ejercito de la Luz forma en linea (muro de escudos, lanceros, apoyo,
## arqueros y reserva) y aguanta la carga de la horda de Lucifer: orcos,
## duendes, corruptos, demonios y ogros. Tu peleas en la primera fila.

const FRONT := 80.0
const SP := 4.4
const CELL := 4.0
const SG_TIER := [{"k": 0.5, "x": 110.0, "hp": 1.5}, {"k": 1.0, "x": 150.0, "hp": 1.2}, {"k": 1.85, "x": 220.0, "hp": 1.0}, {"k": 3.1, "x": 300.0, "hp": 1.0}]
var TIER: Dictionary = SG_TIER[0]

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
## Que modelo y arma usa cada unidad en pantalla (crKey y FAC de la web: humanos con guardia,
## corruptos con vanguardia, demonios con demonio_corona; "+esc_*" lleva escudo, "arco_*" arco y carcaj).
const VIS := {
	"h_rec": ["race_guardia", "espada", "luz"], "h_lig": ["race_guardia", "espada", "luz"],
	"h_lin": ["race_guardia", "espada+esc_luz", "luz"], "h_pes": ["race_guardia", "espada+esc_luz", "luz"],
	"h_lan": ["race_guardia", "lanza", "luz"], "h_arq": ["race_guardia", "arco_humano", ""],
	"h_vet": ["race_guardia", "hacha", "luz"],
	"e_gue": ["race_elfo_asedio", "espada", "luz"], "e_lan": ["race_elfo_asedio", "lanza", "luz"],
	"e_arq": ["race_elfo_asedio", "arco_elfo", ""],
	"d_gue": ["race_enano_asedio", "hacha_ena", "tierra"], "d_hac": ["race_enano_asedio", "hacha_ena", "tierra"],
	"d_gua": ["race_enano_asedio", "hacha_ena+esc_luz", "tierra"],
	"o_gue": ["race_orco_guerrero", "hacha_luc+esc_orco", "fuego"], "o_hac": ["race_orco_hachero", "hacha_luc", "fuego"],
	"o_lan": ["race_orco_lancero", "lanza_orco", "fuego"], "o_arq": ["race_orco_arquero", "arco_horda", ""],
	"o_rom": ["race_orco_rompe", "martillo_luc", "fuego"], "o_pes": ["race_orco_pesado", "hacha_luc+esc_orco", "fuego"],
	"g_inf": ["race_duende_infanteria", "hacha_luc+esc_orco", "rayo"], "g_lan": ["race_duende_lancero", "lanza_orco", "rayo"],
	"g_arq": ["race_duende_arquero", "arco_horda", ""], "g_hos": ["race_duende_hostigador", "dagas_luc", "rayo"],
	"g_sab": ["race_duende_hostigador", "dagas_luc", "rayo"],
	"r_gue": ["race_ogro_guerrero", "martillo_luc", "tierra"], "r_pes": ["race_ogro_guerrero", "martillo_luc", "tierra"],
	"r_rom": ["race_ogro_rompescudos", "martillo_luc", "tierra"], "r_lan": ["race_ogro_lanzador", "", ""],
	"c_sol": ["race_vanguardia", "espada", "oscuridad"], "c_pes": ["race_vanguardia", "espada+esc_orco", "oscuridad"],
	"c_lan": ["race_vanguardia", "lanza_orco", "oscuridad"], "c_vet": ["race_vanguardia", "hacha_luc", "oscuridad"],
	"c_arq": ["race_vanguardia", "arco_horda", ""],
	"x_dem": ["race_demonio_corona", "hacha_luc", "oscuridad"], "x_dia": ["race_demonio_corona", "hacha_luc", "oscuridad"],
}


static func bow_race(type: String) -> String:
	return "elfo" if type.begins_with("e_") else ("humano" if type.begins_with("h_") or type.begins_with("d_") else "horda")


const VIS_SC := {"race_enano_asedio": 0.82}
const NPOSE := 7
const POSE_SRC := [0, 2, 3, 4, 5, 8, 10]  # lejos: quieto, cuatro pasos, golpe, escudo (de los 12 cuadros)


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
	var dk := 0  # forma de caer al morir (0 atras, 1 adelante, 2 de lado, 3 de rodillas)
	var dsd := 1.0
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
	var idx := 0
	var real: Node = null  # luchador completo que lo reemplaza de cerca (a.real de la web)
	var hid := false
	var nx := 0.0
	var nz := 0.0
	var has_n := false
	var mv_n := 0.0
	var cav_has := false
	var cav_fix := Vector2.ZERO
	var cav_fl := 0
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
var won := false
var loaded := false
var X := 110.0
var visuals: Array = []  # {key, mms:[MultiMeshInstance3D x NPOSE*2], cap}
var arrow_mm: MultiMeshInstance3D
var arrow_mms: Array = []
var rock_mm: MultiMeshInstance3D
var stuck: Array = []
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
# --- Muro de escudos, choque y duelo (sgPlTick, sgQte, sgClash, sgRing) ---
var intro_set := false
var intro_done := false
var pl_slot := Vector2.ZERO
var pl_w := ""
var shield: Node3D
var sh_up_on := false
var sh_up_t := 0.0
var no_sh_t := 0.0
var qte := {}
var qte_cd := -99.0
var clash_e: Agent = null
var og_ev := {}
var duel_e: Agent = null
var ring := {}
var ring_m: MeshInstance3D
var cin := {}
var cin0 := false
var cin_clash := 0
var tip1 := false
var tip2 := false
var eg_t0 := -1.0
var _notes: VBoxContainer
var _qbox: Control
var _qkeys: HBoxContainer
var _qbar: ColorRect
var _box: Control
var _cap: Label
var _box_a := 0.0
var box_hold := false
var guest := false
var _sn := {"k": 0, "off": 0, "last": {}, "t": 0.0, "seen": -1}
var _wait_t := 0.0
var _stg_k := -1
var hold_on := false
var cav: SiegeCav
var sky: SiegeSky


func start(g) -> void:
	game = g
	TIER = SG_TIER[clampi(int(Game.cfg.get("tr", 1)), 0, 3)]
	X = TIER["x"]
	_build_hud()
	cav = SiegeCav.new()
	add_child(cav)
	cav.setup(self)
	sky = SiegeSky.new()
	add_child(sky)
	sky.setup(self)
	guest = game.coop_on and game.coop_guest
	if game.coop_on:
		seed(hash(str(game.net.code)))
	A = _army()
	randomize()
	for i in A.size():
		A[i].idx = i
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
	if game.coop_on and game.coop_guest:
		var acc: Array = game.net.opp().get("acc", [])
		pp.x += 2.5 * (maxi(0, acc.find(game.net.me)) + 1)
	game.player.global_position = pp
	game.player.yaw = PI
	await _prepare()
	if not is_inside_tree():
		return
	loaded = true
	game.player.input_enabled = true
	_phase_txt("LOS EJERCITOS AVANZAN")
	if game.hud:
		game.hud.banner("PRIMERA GRAN GUERRA", "")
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
		[["x_dem", "x_dem", "x_dem", "x_dem"], 0.13],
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
		# Cerca: una sola malla animada por vertices que mezcla cuadros (como la web)
		var vm := MultiMesh.new()
		vm.transform_format = MultiMesh.TRANSFORM_3D
		vm.use_custom_data = true
		vm.mesh = SiegeCrowd.vat_mesh("%s|%s|%s" % [vk[0], vk[1], vk[2]], poses)
		vm.instance_count = int(caps[i])
		vm.visible_instance_count = 0
		var vmi := MultiMeshInstance3D.new()
		vmi.multimesh = vm
		vmi.custom_aabb = AABB(Vector3(-400, -10, -500), Vector3(800, 40, 900))
		add_child(vmi)
		await get_tree().process_frame
		if not is_inside_tree():
			return
		for lod in [1]:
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
		visuals.append({"mms": mms, "vat": vmi, "cap": int(caps[i])})
	_load.visible = false
	# Flechas (arrowGeo de la web): claras para la Luz, oscuras para Lucifer, y rocas de los ogros
	arrow_mms = []
	for dark in [false, true]:
		var am := MultiMesh.new()
		am.transform_format = MultiMesh.TRANSFORM_3D
		am.mesh = _arrow_mesh(dark)
		am.instance_count = 6000
		am.visible_instance_count = 0
		var mi := MultiMeshInstance3D.new()
		mi.multimesh = am
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(-500, -10, -900), Vector3(1000, 150, 1400))
		add_child(mi)
		arrow_mms.append(mi)
	arrow_mm = arrow_mms[0]
	var rm := MultiMesh.new()
	rm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := SphereMesh.new()
	sm.radius = 0.55
	sm.height = 1.0
	sm.radial_segments = 6
	sm.rings = 3
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color8(0x7d, 0x6a, 0x52)
	rmat.roughness = 1.0
	sm.material = rmat
	rm.mesh = sm
	rm.instance_count = 200
	rm.visible_instance_count = 0
	rock_mm = MultiMeshInstance3D.new()
	rock_mm.multimesh = rm
	rock_mm.custom_aabb = AABB(Vector3(-500, -10, -900), Vector3(1000, 150, 1400))
	add_child(rock_mm)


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
		if not a.alive or a.real != null or a.hid:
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

func no_bot_dmg() -> bool:
	return hold > 0.0 or hold_on or endgame


## Desgaste parejo (sgAttrition): cada pocos segundos cae uno de cada bando
## cerca de su pelea, o un par de luchadores completos que no son tu rival
var att_t := 3.0


func _attrition(dt: float) -> void:
	if not no_bot_dmg() or guest or over:
		return
	att_t -= dt
	if att_t > 0.0:
		return
	att_t = randf_range(2.4, 3.8)
	if randf() < 0.4:
		var ea := []
		var aa := []
		for R in reals:
			var f = R.get("f")
			if f == null or not is_instance_valid(f) or not f.alive or R.get("pair", false):
				continue
			if f == duel_real:
				continue
			if f.is_ally:
				aa.append(f)
			else:
				ea.append(f)
		if not ea.is_empty() and not aa.is_empty():
			var e = ea[randi() % ea.size()]
			var al = aa[randi() % aa.size()]
			var k0: int = game.kills
			var s0: int = game.score
			e.hit(e.hp + 9999.0, {"src_node": al})
			game.kills = k0
			game.score = s0
			al.hit(al.hp + 9999.0, {"src_node": e})
			return
	var pick := func(tm: int) -> Agent:
		var L := []
		for a: Agent in A:
			if a.team != tm or not a.alive or a.real != null or a.hid or a.role == "arch" or randf() > 0.08:
				continue
			var tg: Agent = a.tgt
			if tg == null or not tg.alive or tg.real != null or tg.team == tm:
				tg = _nearest(a, 3.2)
			if tg == null or not tg.alive or tg.real != null or tg.hid or tg.team == tm:
				continue
			L.append(tg)
			if L.size() > 40:
				break
		return L[randi() % L.size()] if not L.is_empty() else null
	var v1: Agent = pick.call(0)
	var v0: Agent = pick.call(1)
	if v1 != null and v0 != null and not v1.big:
		_kill(v1, false)
		_kill(v0, false)


func damage(a: Agent, d: float, by_pl := false) -> void:
	if not a.alive:
		return
	if guest:
		if by_pl:
			game.net.ev({"k": "sgh", "i": a.idx, "d": int(round(d))})
			a.stg = maxf(a.stg, 0.25)
		return
	# Como la web (sgNoBotDmg): en el aguante y en la carga final los soldados
	# solo fingen pelear; las bajas las pone el desgaste parejo
	if not by_pl and no_bot_dmg():
		a.stg = maxf(a.stg, 0.25)
		a.hp = maxf(a.mhp * 0.25, a.hp - d * 0.6)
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
	var r := randf()
	a.dk = 0 if r < 0.4 else (1 if r < 0.62 else (2 if r < 0.82 else 3))
	a.dsd = -1.0 if randf() < 0.5 else 1.0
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
		# En la caballeria los arqueros caen de un tajo (sgDamage de la web)
		damage(o, o.hp + 999.0 if (cav and cav.on and o.role == "arch") else dmg, true)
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
		inbound = t + 1.2
		if Vector3(game.player.global_position.x, 0, game.player.global_position.z - FRONT).length() < 120.0:
			get_tree().create_timer(1.1).timeout.connect(func():
				if is_instance_valid(self) and not over and game.hud:
					game.hud.banner("¡LLUVIA DE FLECHAS!", ""))
	elif phase < 2 and randf() < 0.5:
		get_tree().create_timer(0.9).timeout.connect(func():
			if is_instance_valid(self) and not over and game.hud:
				game.hud.banner("¡ARQUEROS, SUELTEN!", ""))
	Sfx.play("bow", -6.0)
	return true


static func _arrow_mesh(dark: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cs := Color8(0x3a, 0x2a, 0x1e) if dark else Color8(0x8a, 0x6a, 0x44)
	var ch := Color8(0x2a, 0x2a, 0x30) if dark else Color8(0x9a, 0xa0, 0xaa)
	var add_tri := func(a: Vector3, b: Vector3, c: Vector3, col: Color) -> void:
		st.set_color(col)
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)
	# Asta: 5 lados, radio 0.011, largo 0.82
	for i in 5:
		var a0 := TAU * i / 5.0
		var a1 := TAU * (i + 1) / 5.0
		var p0 := Vector3(cos(a0), sin(a0), 0) * 0.011
		var p1 := Vector3(cos(a1), sin(a1), 0) * 0.011
		add_tri.call(p0 + Vector3(0, 0, -0.41), p1 + Vector3(0, 0, -0.41), p1 + Vector3(0, 0, 0.41), cs)
		add_tri.call(p0 + Vector3(0, 0, -0.41), p1 + Vector3(0, 0, 0.41), p0 + Vector3(0, 0, 0.41), cs)
	# Punta: cono de 4 lados
	for i in 4:
		var a0 := TAU * i / 4.0
		var a1 := TAU * (i + 1) / 4.0
		var p0 := Vector3(cos(a0), sin(a0), 0) * 0.026 + Vector3(0, 0, 0.405)
		var p1 := Vector3(cos(a1), sin(a1), 0) * 0.026 + Vector3(0, 0, 0.405)
		add_tri.call(p0, p1, Vector3(0, 0, 0.515), ch)
	# Plumas
	for i in 3:
		var r := TAU * i / 3.0
		var bx := Vector3(cos(r), sin(r), 0)
		var c := (Color8(0x1a, 0x1a, 0x1a) if i > 0 else Color8(0x8a, 0x10, 0x10)) if dark else (Color8(0xf0, 0xec, 0xe0) if i > 0 else Color8(0xc8, 0x9e, 0x40))
		var q0 := bx * 0.0075 + Vector3(0, 0, -0.40)
		var q1 := bx * 0.0525 + Vector3(0, 0, -0.40)
		var q2 := bx * 0.0525 + Vector3(0, 0, -0.26)
		var q3 := bx * 0.0075 + Vector3(0, 0, -0.26)
		add_tri.call(q0, q1, q2, c)
		add_tri.call(q0, q2, q3, c)
	st.generate_normals()
	var m := st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.7
	mat.metallic = 0.1
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.surface_set_material(0, mat)
	return m


func _arrows_tick(dt: float) -> void:
	var bufs := [PackedFloat32Array(), PackedFloat32Array()]
	bufs[0].resize(6000 * 12)
	bufs[1].resize(6000 * 12)
	var nt := [0, 0]
	var rbuf := PackedFloat32Array()
	rbuf.resize(200 * 12)
	var nr := 0
	var cp: Vector3 = game.cam.global_position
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
			var hit := false
			for o in each(float(r["x1"]), float(r["z1"]), rad):
				if o.team != int(r["team"]) and o.alive:
					hit = true
					damage(o, (26.0 if r["rock"] else 7.0) * (0.12 if o.team == 0 else 1.0) * (5.0 if o.team == 0 else 1.0))
					if r["rock"]:
						_fling(o, o.x - float(r["x1"]), o.z - float(r["z1"]), 5.0)
			var prad := rad if r["rock"] else (1.6 if phase == 1 else 1.1)
			if int(r["team"]) == 1 and not r.get("cav", false) and not pl.dead and Vector2(pp.x - float(r["x1"]), pp.z - float(r["z1"])).length() < prad:
				if not r["rock"] and intro_set and pl.blocking and no_sh_t <= 0.0 and (_sh_up() or randf() < 0.5):
					Sfx.play("block", -6.0)
					Fx.burst(game, pp + Vector3(0, 2, 0), Color8(0xcf, 0xd8, 0xe6), 6, 3.0, 0.25, 0.15)
				else:
					hurt_pl(40.0 if r["rock"] else (30.0 if phase == 1 else 18.0), Vector3(float(r["x0"]), 1, float(r["z0"])))
			if r["rock"]:
				Fx.burst(game, Vector3(float(r["x1"]), 0.5, float(r["z1"])), Color8(0x8a, 0x7a, 0x60), 10, 5.0, 0.5)
				Fx.ring(game, Vector3(float(r["x1"]), 0.05, float(r["z1"])), Color8(0x8a, 0x7a, 0x62), 0.3, 2.4, 0.4)
			elif not hit:
				# La flecha queda clavada en el suelo (SIEGE.stuck de la web)
				stuck.append([float(r["x1"]), float(r["z1"]), atan2(float(r["x1"]) - float(r["x0"]), float(r["z1"]) - float(r["z0"])), 0.9 if float(r["h"]) > 6.0 else 0.35, int(r["team"])])
				if stuck.size() > 3500:
					stuck = stuck.slice(stuck.size() - 3500)
			arrows.remove_at(i)
			continue
		var f := func(q: float) -> Vector3:
			return Vector3(lerpf(float(r["x0"]), float(r["x1"]), q), 1.6 + sin(q * PI) * float(r["h"]) - q * 1.2, lerpf(float(r["z0"]), float(r["z1"]), q))
		var P: Vector3 = f.call(k)
		var P2: Vector3 = f.call(minf(1.02, k + 0.02))
		var dir := (P2 - P).normalized()
		if dir.length_squared() < 0.5:
			continue
		var bs := Basis.looking_at(-dir, Vector3.UP) if absf(dir.y) < 0.99 else Basis.IDENTITY
		var buf: PackedFloat32Array
		var o := 0
		if r["rock"]:
			if nr >= 200:
				continue
			bs = Basis(Vector3(1, 1, 0).normalized(), k * 8.0)
			o = nr * 12
			nr += 1
			rbuf[o] = bs.x.x; rbuf[o + 1] = bs.y.x; rbuf[o + 2] = bs.z.x; rbuf[o + 3] = P.x
			rbuf[o + 4] = bs.x.y; rbuf[o + 5] = bs.y.y; rbuf[o + 6] = bs.z.y; rbuf[o + 7] = P.y
			rbuf[o + 8] = bs.x.z; rbuf[o + 9] = bs.y.z; rbuf[o + 10] = bs.z.z; rbuf[o + 11] = P.z
			continue
		var tm := 1 if int(r["team"]) == 1 else 0
		if nt[tm] >= 6000:
			continue
		var kk := clampf(P.distance_to(cp) / 40.0, 1.0, 3.0)
		bs = bs.scaled(Vector3(kk, kk, kk * 1.25))
		buf = bufs[tm]
		o = int(nt[tm]) * 12
		nt[tm] = int(nt[tm]) + 1
		buf[o] = bs.x.x; buf[o + 1] = bs.y.x; buf[o + 2] = bs.z.x; buf[o + 3] = P.x
		buf[o + 4] = bs.x.y; buf[o + 5] = bs.y.y; buf[o + 6] = bs.z.y; buf[o + 7] = P.y
		buf[o + 8] = bs.x.z; buf[o + 9] = bs.y.z; buf[o + 10] = bs.z.z; buf[o + 11] = P.z
	for q in stuck:
		var tm2: int = 1 if int(q[4]) == 1 else 0
		if nt[tm2] >= 6000:
			continue
		var bs2 := Basis.from_euler(Vector3(float(q[3]) + 0.25, float(q[2]), 0), EULER_ORDER_YXZ)
		var b2: PackedFloat32Array = bufs[tm2]
		var o2 := int(nt[tm2]) * 12
		nt[tm2] = int(nt[tm2]) + 1
		b2[o2] = bs2.x.x; b2[o2 + 1] = bs2.y.x; b2[o2 + 2] = bs2.z.x; b2[o2 + 3] = float(q[0])
		b2[o2 + 4] = bs2.x.y; b2[o2 + 5] = bs2.y.y; b2[o2 + 6] = bs2.z.y; b2[o2 + 7] = 0.22
		b2[o2 + 8] = bs2.x.z; b2[o2 + 9] = bs2.y.z; b2[o2 + 10] = bs2.z.z; b2[o2 + 11] = float(q[1])
	for j in 2:
		if j < arrow_mms.size():
			var mm: MultiMesh = (arrow_mms[j] as MultiMeshInstance3D).multimesh
			RenderingServer.multimesh_set_buffer(mm.get_rid(), bufs[j])
			mm.visible_instance_count = nt[j]
	if rock_mm:
		RenderingServer.multimesh_set_buffer(rock_mm.multimesh.get_rid(), rbuf)
		rock_mm.multimesh.visible_instance_count = nr


# ------------------------------------------------------------------
# Cada cuadro (sgTick)
# ------------------------------------------------------------------

func tick(dt: float) -> void:
	if not loaded:
		return
	if guest:
		_tick_guest(dt)
		return
	if game.coop_on and not _peers_ready() and _wait_t < 180.0:
		_wait_t += dt
		_render()
		return
	t += dt
	_fr += 1
	var pl = game.player
	var pp: Vector3 = pl.global_position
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
		hold = 40.0
		cin_clash = 1
		og_ev = {}
		_phase_txt("FRENAR LA CARGA")
		if game.hud:
			game.hud.banner("¡AGUANTEN LA CARGA!", "")
		Sfx.play("wave")
	if hold > 0.0:
		hold -= dt
		_ogre_ev(dt)
		if hold <= 0.0:
			_hold_end()
	_pl_tick(dt)
	_death_tick(dt)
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
		if a.real != null:
			continue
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
			# En la web la multitud no ataca al jugador: solo el rival del
			# circulo (luchador completo) y las flechas.
			if false and a.team == 1 and pl_alive:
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
						hurt_pl(a.dmg * 0.55 * (1.4 if a.big else 1.0), Vector3(a.x, 1.0, a.z), a)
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
	_attrition(dt)
	_arrows_tick(dt)
	_render()
	if not over:
		if false and float(alive_n[1]) <= init_n[1] * 0.35 and not endgame and hold_done:
			endgame = true
			_phase_txt("A LA CARGA")
			if game.hud:
				game.hud.banner("A LA CARGA", "LA HORDA RETROCEDE")
			for a in A:
				if a.team == 0:
					a.free = true
		# Como la web: la multitud no decide la partida. Se pierde solo si cae
		# el jugador y se gana al final de la batalla en el cielo.
		pass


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
		game.hud.banner("¡LOS OGROS ROMPEN LA LÍNEA!", "")
	if not qte.is_empty():
		_qte_end(false, true)
	if not endgame:
		endgame = true
		eg_t0 = t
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
			game.hud.banner("¡LOS DUENDES ATACAN A LOS ARQUEROS!", "")


func _end(win: bool, why := "") -> void:
	if over:
		return
	over = true
	won = win
	_phase_txt("VICTORIA" if win else "DERROTA")
	if game.hud:
		if win:
			game.hud.banner("EL EJÉRCITO DE LUCIFER HA CAÍDO", "La Luz resiste")
		else:
			game.hud.banner("LAS LÍNEAS HAN CAÍDO", why if why != "" else "No queda nadie en pie")
	Sfx.play("wave")
	get_tree().create_timer(4.0).timeout.connect(func():
		if not is_instance_valid(self) or game.siege != self:
			return
		game.wave_state = "over"
		game.player.input_enabled = false
		var mm := "%d:%02d" % [int(t / 60.0), int(fmod(t, 60.0))]
		game.over.show_result("VICTORIA" if win else "DERROTA", win, "MINUTOS", mm, kills, game.score))


## Muerte del jugador (sgDeathTick): fuera de las etapas especiales se pierde
var _d_t := 0.0


func _death_tick(dt: float) -> void:
	var pl = game.player
	var k := phase + (10 if endgame else 0) + (100 if cav.on else 0) + (1000 if sky.on else 0)
	if _stg_k >= 0 and k != _stg_k:
		_stage_revive()
	_stg_k = k
	if not pl.dead or over:
		_d_t = 0.0
		return
	if stage_busy():
		_d_t = 0.0
		return
	_d_t += dt
	if _d_t < 1.5:
		return
	_d_t = 0.0
	if guest:
		return
	if not game.coop_on:
		_end(false, "Has caído en batalla")
	elif not game._mate_alive():
		_end(false, "Han caído en batalla")


## Las etapas de caballeria y cielo manejan la muerte por su cuenta
func stage_busy() -> bool:
	return (cav != null and cav.busy()) or (sky != null and sky.on)


func sky_start() -> bool:
	return sky.start()


## Arqueros cerca del punto tensan y sueltan hacia la caballeria (cavCine)
func cav_volley(c: Vector2) -> void:
	for a in A:
		if a.team != 1 or not a.alive or a.role != "arch" or a.cav_fl != 0 or Vector2(a.x - c.x, a.z - c.y).length() > 45.0 or randf() < 0.5:
			continue
		var tx := a.x + randf_range(-30, 30)
		var tz := a.z + randf_range(180, 260)
		var dist := Vector2(tx - a.x, tz - a.z).length()
		a.sw = 1.0
		arrows.append({"x0": a.x, "z0": a.z, "x1": tx, "z1": tz, "t": -randf_range(0.3, 0.7), "T": clampf(dist / 55.0, 1.0, 4.0),
			"h": maxf(10.0, dist * 0.2), "team": 1, "rock": false, "cav": true})


# ------------------------------------------------------------------
# Dibujo de la multitud
# ------------------------------------------------------------------

## Que par de cuadros mostrar y cuanto mezclarlos (crFrame de la web)
func _frame(a: Agent) -> Vector3:
	if a.flying:
		return Vector3(8, 8, 0)
	if a.blk > 0.0:
		return Vector3(10, 10, 0)
	if a.shield and a.team == 0 and t > inbound and t < inbound + 4.2:
		return Vector3(11, 11, 0)
	if a.role == "arch":
		if a.sw > 0.0:
			var p := 1.0 - a.sw
			return Vector3(6, 7, p * 2.0) if p < 0.5 else Vector3(7, 8, (p - 0.5) * 2.0)
	elif a.sw > 0.0:
		var p := 1.0 - a.sw
		if p < 0.25:
			return Vector3(6, 7, p / 0.25)
		if p < 0.45:
			return Vector3(7, 8, (p - 0.25) / 0.2)
		if p < 0.8:
			return Vector3(8, 9, (p - 0.45) / 0.35)
		return Vector3(9, 6, (p - 0.8) / 0.2)
	if a.mv > 0.4:
		var c := fposmod(t * a.mv * 0.42 + a.bob, 1.0) * 4.0
		var i := int(c) % 4
		return Vector3(2 + i, 2 + (i + 1) % 4, c - floorf(c))
	if a.eng:
		return Vector3(6, 6, 0)
	return Vector3(0, 1, (sin(t * 1.2 + a.bob) + 1.0) * 0.5)


func _render() -> void:
	var cam: Camera3D = game.cam
	var cp := cam.global_position
	var nv := visuals.size()
	var by_vis := []
	by_vis.resize(nv)
	for v in nv:
		by_vis[v] = []
	for a in A:
		if a.vis >= 0 and a.real == null and not a.hid and (a.alive or a.dead_t < 90.0):
			(by_vis[a.vis] as Array).append(a)
	for v in nv:
		var cap: int = visuals[v]["cap"]
		if cap == 0:
			continue
		var b := PackedFloat32Array()
		b.resize(cap * 12 * NPOSE)
		var c := PackedInt32Array()
		c.resize(NPOSE)
		var vb := PackedFloat32Array()
		vb.resize(cap * 16)
		var vn := 0
		for a: Agent in by_vis[v]:
			var s := a.sc
			var bs: Basis
			var x := a.x
			var y := a.fy
			var z := a.z
			var fr := Vector3.ZERO
			var dark := 0.0
			if not a.alive:
				# Caida como la web: hacia atras, adelante, de lado o de rodillas
				var T := a.dead_t
				var t0 := 0.38 if a.dk == 3 else 0.1
				var k := clampf((T - t0) / 0.42, 0.0, 1.0)
				var kk := k * k
				var bo := 0.06 * sin(clampf((T - t0 - 0.42) / 0.22, 0.0, 1.0) * PI) if k >= 1.0 else 0.0
				var lean := 0.0
				var roll := 0.0
				y = 0.0
				if T < t0:
					lean = 0.12 if (a.dk == 1 or a.dk == 3) else -0.2
					if a.dk == 3:
						y = -0.34 * clampf(T / 0.3, 0.0, 1.0)
				elif a.dk == 0:
					lean = -1.45 * kk - bo
					y = 0.12 * k
				elif a.dk == 1:
					lean = 1.45 * kk + bo
					y = 0.12 * k
				elif a.dk == 2:
					roll = a.dsd * (1.42 * kk + bo)
					lean = -0.15 * k
					y = 0.12 * k
				else:
					lean = 1.4 * kk + bo
					y = -0.34 * (1.0 - k) + 0.1 * k
				bs = Basis.from_euler(Vector3(lean, a.yaw + a.fall, roll), EULER_ORDER_YXZ)
				dark = 1.0
				fr = Vector3.ZERO
			else:
				bs = Basis(Vector3.UP, a.yaw)
				fr = _frame(a)
			bs = bs.scaled(Vector3(s, s, s))
			var dx := a.x - cp.x
			var dz := a.z - cp.z
			var o := 0
			if dx * dx + dz * dz < 1600.0:
				if vn >= cap:
					continue
				o = vn * 16
				vn += 1
				vb[o] = bs.x.x; vb[o + 1] = bs.y.x; vb[o + 2] = bs.z.x; vb[o + 3] = x
				vb[o + 4] = bs.x.y; vb[o + 5] = bs.y.y; vb[o + 6] = bs.z.y; vb[o + 7] = y
				vb[o + 8] = bs.x.z; vb[o + 9] = bs.y.z; vb[o + 10] = bs.z.z; vb[o + 11] = z
				vb[o + 12] = fr.x; vb[o + 13] = fr.y; vb[o + 14] = fr.z; vb[o + 15] = dark
				continue
			# Lejos: pose fija mas cercana del cuadro elegido
			var f := int(fr.x if fr.z < 0.5 else fr.y)
			var pose := 0
			match f:
				2, 3, 4, 5:
					pose = f - 1
				6, 7, 8, 9:
					pose = 5
				10, 11:
					pose = 6
			var i := c[pose]
			if i >= cap:
				continue
			c[pose] = i + 1
			o = (pose * cap + i) * 12
			b[o] = bs.x.x; b[o + 1] = bs.y.x; b[o + 2] = bs.z.x; b[o + 3] = x
			b[o + 4] = bs.x.y; b[o + 5] = bs.y.y; b[o + 6] = bs.z.y; b[o + 7] = y
			b[o + 8] = bs.x.z; b[o + 9] = bs.y.z; b[o + 10] = bs.z.z; b[o + 11] = z
		var mms: Array = visuals[v]["mms"]
		for slot in NPOSE:
			var mm: MultiMesh = (mms[slot] as MultiMeshInstance3D).multimesh
			RenderingServer.multimesh_set_buffer(mm.get_rid(), b.slice(slot * cap * 12, (slot + 1) * cap * 12))
			mm.visible_instance_count = c[slot]
		var vm: MultiMesh = (visuals[v]["vat"] as MultiMeshInstance3D).multimesh
		RenderingServer.multimesh_set_buffer(vm.get_rid(), vb)
		vm.visible_instance_count = vn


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
	# La web nueva oculta #sgHud: solo queda el titulo de arriba
	_ph.visible = false
	row.visible = false
	_cnt.visible = false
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
	# Avisos arriba a la derecha (#sgNotes)
	_notes = VBoxContainer.new()
	_notes.add_theme_constant_override("separation", 6)
	_notes.anchor_left = 1.0
	_notes.anchor_right = 1.0
	_notes.offset_left = -342
	_notes.offset_right = -22
	_notes.offset_top = 18
	_notes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(_notes)
	# Secuencia del choque (#sgQte)
	_qbox = VBoxContainer.new()
	_qbox.alignment = BoxContainer.ALIGNMENT_CENTER
	_qbox.add_theme_constant_override("separation", 10)
	_qbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var qt := WUI.lbl("¡MANTÉN LA LÍNEA!", 13, Color.WHITE, WUI.inter(true), 5)
	qt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	qt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	qt.add_theme_constant_override("shadow_outline_size", 6)
	_qbox.add_child(qt)
	_qkeys = HBoxContainer.new()
	_qkeys.alignment = BoxContainer.ALIGNMENT_CENTER
	_qkeys.add_theme_constant_override("separation", 10)
	_qbox.add_child(_qkeys)
	var qb := ColorRect.new()
	qb.color = Color(0, 0, 0, 0.6)
	qb.custom_minimum_size = Vector2(260, 6)
	qb.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_qbar = ColorRect.new()
	_qbar.color = Color("ff9a4a")
	_qbar.size = Vector2(260, 6)
	qb.add_child(_qbar)
	_qbox.add_child(qb)
	_qbox.visible = false
	hud.add_child(_qbox)
	# Franjas de cine y texto (#cavBox)
	_box = Control.new()
	_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for top in [true, false]:
		var r := ColorRect.new()
		r.color = Color.BLACK
		r.anchor_right = 1.0
		if top:
			r.anchor_bottom = 0.11
		else:
			r.anchor_top = 0.89
			r.anchor_bottom = 1.0
		_box.add_child(r)
	_cap = WUI.lbl("", 26, Color("e9dcc0"), WUI.cinzel(false), 8)
	_cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cap.anchor_right = 1.0
	_cap.anchor_top = 0.87
	_cap.anchor_bottom = 0.87
	_cap.offset_top = -40
	_cap.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	_cap.add_theme_constant_override("shadow_outline_size", 10)
	_box.add_child(_cap)
	_box.modulate.a = 0.0
	hud.add_child(_box)


func _phase_txt(s: String) -> void:
	_ph.text = s


func _sector_bars(secs: Array) -> void:
	for i in 5:
		var s: Array = secs[i]
		var tot := int(s[0]) + int(s[1])
		var k := 0.5 if tot == 0 else float(s[0]) / tot
		(_bars[i] as ColorRect).size.x = 56.0 * k


func cleanup() -> void:
	reals_clear()
	if duel_help and is_instance_valid(duel_help):
		duel_help.queue_free()
	if cav and cav.on:
		cav.end()
	if sky and sky.on:
		sky.end()
	if shield and is_instance_valid(shield):
		shield.queue_free()
	if ring_m and is_instance_valid(ring_m):
		ring_m.queue_free()
	if game and game.cam:
		game.cam.fp_body = false
		if intro_set:
			game.cam.zoom_t = CameraRig.CAM_DEF
	if hud:
		hud.queue_free()
	queue_free()


# ------------------------------------------------------------------
# Muro de escudos en primera persona (sgPlTick, sgShieldPose)
# ------------------------------------------------------------------

func _dif() -> int:
	return clampi(int(Game.cfg.get("dif", 1)), 0, 2)


func _intro_on() -> bool:
	if intro_done:
		return false
	return phase < 2 or hold > 0.0


func _sh_up() -> bool:
	var pl = game.player
	return intro_set and shield != null and pl.blocking and no_sh_t <= 0.0 and (phase <= 1 or t < inbound + 2.5)


func _pl_tick(dt: float) -> void:
	var pl = game.player
	if endgame and eg_t0 < 0.0:
		eg_t0 = t
	if endgame and not game.coop_guest and not cav.on and not sky.on and t - eg_t0 >= 210.0:
		cav.start()
	cav.tick(dt)
	sky.tick(dt)
	_cine_tick(dt)
	if cav.on or sky.on:
		if not qte.is_empty():
			_qte_end(false, true)
		if ring_m:
			ring_m.visible = false
		return
	if pl.dead:
		if ring_m:
			ring_m.visible = false
		if not qte.is_empty():
			_qte_end(false, true)
		return
	var on := _intro_on()
	if on and not intro_set:
		intro_set = true
		pl_w = pl.weapon
		if pl.weapon != "lanza":
			pl.equip_weapon("lanza")
		pl.atk = {}
		pl_slot = Vector2(pl.global_position.x, pl.global_position.z)
		game.cam.zoom_t = 0.0
		game.cam.fp_body = true
		_shield_mesh(true)
	if not on and intro_set:
		intro_set = false
		intro_done = true
		_shield_mesh(false)
		no_sh_t = 0.0
		if pl_w != "" and pl_w != pl.weapon:
			pl.equip_weapon(pl_w)
			pl.atk = {}
		game.cam.fp_body = false
		game.cam.zoom_t = CameraRig.CAM_DEF
		note("SE ROMPE LA FORMACIÓN")
	if hold > 0.0:
		var W := FRONT - 1.3
		for a in A:
			if not a.alive:
				continue
			if a.team == 1 and a.z > W - 0.6:
				a.z = W - 0.6
			elif a.team == 0 and a.z < W + 0.6 and a.z > W - 30.0:
				a.z = W + 0.6
	_clash_tick(dt)
	_ring_tick(dt)
	if not intro_set:
		return
	game.cam.zoom_t = 0.0
	var lim := 0.45 if hold > 0.0 else 1.8
	var p: Vector3 = pl.global_position
	var dx := p.x - pl_slot.x
	var dz := p.z - pl_slot.y
	var d := sqrt(dx * dx + dz * dz)
	if d > lim:
		pl.global_position = Vector3(pl_slot.x + dx / d * lim, p.y, pl_slot.y + dz / d * lim)
	if no_sh_t > 0.0:
		no_sh_t -= dt
		pl.blocking = false
		if no_sh_t <= 0.0:
			note("RECUPERAS EL ESCUDO")
	_shield_pose()
	if not tip1 and phase >= 1:
		tip1 = true
		note("¡ESCUDOS ARRIBA!")
	if hold > 0.0 and not tip2:
		tip2 = true
		note("¡AGUANTEN LA CARGA!")
	if hold > 0.0:
		_qte_tick(dt)
	elif not qte.is_empty():
		_qte_end(false, true)


func _shield_mesh(on: bool) -> void:
	var pl = game.player
	if on and shield == null and pl.model:
		shield = pl.model.shield_node()
		if shield:
			game.add_child(shield)
	if not on and shield:
		shield.queue_free()
		shield = null
	if shield:
		shield.visible = no_sh_t <= 0.0


func _shield_pose() -> void:
	if shield == null or game.player.model == null:
		return
	var pl = game.player
	var up := _sh_up()
	if up and not sh_up_on:
		sh_up_on = true
		sh_up_t = t
	if not up:
		sh_up_on = false
	var hx: Transform3D = pl.model.left_hand_xf()
	if not up:
		var b := hx.basis.orthonormalized() * Basis(Vector3.UP, PI / 2.0)
		shield.global_transform = Transform3D(b.scaled(Vector3.ONE * 1.25), hx * Vector3(0, 0.05, 0.08))
		return
	var yaw: float = game.cam.yaw
	var f := Vector3(sin(yaw), 0, cos(yaw))
	var k := minf(1.0, (t - sh_up_t) / 0.18)
	var p: Vector3 = pl.global_position
	var tgt := Vector3(p.x, p.y + 2.05 - 0.26 * 0.6, p.z) + f * 0.28
	var bx := f.cross(Vector3.UP).normalized()
	var b2 := Basis(bx, f, Vector3.UP)
	shield.global_transform = Transform3D(b2.scaled(Vector3.ONE * 1.15), hx.origin.lerp(tgt, k))


# ------------------------------------------------------------------
# Choque: un enemigo se pega a tu escudo durante la carga (sgClashTick)
# ------------------------------------------------------------------

func _clash_tick(dt: float) -> void:
	if hold <= 0.0:
		clash_e = null
		return
	var pl = game.player
	var pp: Vector3 = pl.global_position
	var W := FRONT - 1.3
	var sx := pp.x
	var sz := minf(pp.z - 1.7, W - 0.6)
	if clash_e and (not clash_e.alive or (clash_e.real == null and clash_e.hid)):
		clash_e = null
	# Como la web: el que choca contra tu escudo es un enemigo de verdad, con
	# su inteligencia y sus animaciones (ataca, bloquea, recibe golpes)
	if clash_e and clash_e.real != null and (not is_instance_valid(clash_e.real) or not clash_e.real.alive):
		clash_e = null
	if clash_e == null:
		var bd := 20.0
		for R in reals:
			var a: Agent = R["a"]
			var f = R["f"]
			if a.team != 1 or R.get("pair", false) or a.big or not is_instance_valid(f) or not f.alive:
				continue
			var d := Vector2(f.global_position.x - sx, f.global_position.z - sz).length()
			if d < bd:
				bd = d
				clash_e = a
		if clash_e == null:
			var bo: Agent = null
			for a in A:
				if a.team != 1 or not a.alive or a.big or a.role == "arch" or a.flying or a.real != null:
					continue
				var d := Vector2(a.x - sx, a.z - sz).length()
				if d < bd:
					bd = d
					bo = a
			if bo:
				_make_real(bo, atan2(pp.x - bo.x, pp.z - bo.z))
				clash_e = bo
	if clash_e == null:
		return
	var C := clash_e
	var k := minf(1.0, dt * 5.0)
	if C.real != null and is_instance_valid(C.real):
		var F = C.real
		var fp: Vector3 = F.global_position
		F.global_position = Vector3(fp.x + (sx - fp.x) * k, fp.y, fp.z + (sz - fp.z) * k)
		F.yaw = atan2(pp.x - fp.x, pp.z - fp.z)
		F.velocity.x *= 0.5
		F.velocity.z *= 0.5
		C.x = F.global_position.x
		C.z = F.global_position.z
	else:
		C.x += (sx - C.x) * k
		C.z += (sz - C.z) * k
		C.yaw = atan2(pp.x - C.x, pp.z - C.z)
		C.tgt_pl = true
	for o in each(C.x, C.z, 1.1):
		if o == C or not o.alive or o.team != 1:
			continue
		var dx: float = o.x - C.x
		var dz: float = o.z - C.z
		var d := sqrt(dx * dx + dz * dz)
		if d < 1.1 and d > 0.001:
			o.x = C.x + dx / d * 1.1
			o.z = C.z + dz / d * 1.1


## Durante el aguante con el escudo no se camina: WASD es para la secuencia
func lock_move() -> bool:
	return intro_set and hold > 0.0


# ------------------------------------------------------------------
# Secuencia de teclas del choque (sgQteTick, sgQteKey, sgQteEnd)
# ------------------------------------------------------------------

func _qte_tgt() -> Agent:
	var pp: Vector3 = game.player.global_position
	if clash_e and clash_e.alive and Vector2(clash_e.x - pp.x, clash_e.z - pp.z).length() < 4.2:
		return clash_e
	var b: Agent = null
	var bd := 3.2
	for o in each(pp.x, pp.z - 1.5, 3.2):
		if o.team != 1 or not o.alive:
			continue
		var d := Vector2(o.x - pp.x, o.z - (pp.z - 1.5)).length()
		if d < bd:
			bd = d
			b = o
	return b


func _qte_tick(dt: float) -> void:
	var pl = game.player
	if qte.is_empty():
		qte_cd = (1.2 if qte_cd < -90.0 else qte_cd) - dt
		if qte_cd > 0.0:
			return
		var T := _qte_tgt()
		if T == null:
			qte_cd = 0.4
			return
		var D := _dif()
		var n := 3 if D == 0 else (6 if D == 2 else (4 if hold > 18.0 else 5))
		var tt := 1.0 + n * 0.45 if D == 0 else (0.45 + n * 0.24 if D == 2 else 0.6 + n * 0.3)
		var seq: Array = []
		for i in n:
			seq.append(["W", "A", "S", "D"][randi() % 4])
		qte = {"seq": seq, "i": 0, "ph": "k", "t": tt, "t0": tt, "T": T, "atk0": not pl.atk.is_empty(), "x": -1}
		_qte_draw()
		return
	qte["t"] = float(qte["t"]) - dt
	_qbar.size.x = 260.0 * clampf(float(qte["t"]) / float(qte["t0"]), 0.0, 1.0)
	var T: Agent = qte["T"]
	if not T.alive:
		var T2 := _qte_tgt()
		if T2:
			qte["T"] = T2
		else:
			_qte_end(false, true)
			return
	var atk_now: bool = not pl.atk.is_empty()
	if qte["ph"] == "s" and atk_now and not bool(qte["atk0"]):
		_qte_end(true)
		return
	qte["atk0"] = atk_now
	if float(qte["t"]) <= 0.0:
		_qte_end(false)


func _input(e: InputEvent) -> void:
	if sky and sky.on and e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		sky.look((e as InputEventMouseMotion).relative)
		return
	if qte.is_empty() or qte["ph"] != "k" or not (e is InputEventKey) or not e.pressed or e.echo:
		return
	var m := {KEY_W: "W", KEY_A: "A", KEY_S: "S", KEY_D: "D"}
	var kc: int = (e as InputEventKey).physical_keycode
	if not m.has(kc):
		return
	var seq: Array = qte["seq"]
	var i: int = qte["i"]
	if m[kc] == seq[i]:
		qte["i"] = i + 1
		Sfx.play("pick", -4.0)
		if int(qte["i"]) >= seq.size():
			qte["ph"] = "s"
			qte["t"] = maxf(float(qte["t"]), 0.6)
		_qte_draw()
	else:
		qte["x"] = i
		_qte_draw()
		_qte_end(false)


func _qte_key(txt: String, st: String, w := 46) -> Control:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.set_corner_radius_all(6)
	sb.set_border_width_all(2)
	match st:
		"ok":
			sb.bg_color = Color(0.16, 0.42, 0.2, 0.85)
			sb.border_color = Color("6ad07a")
		"cur":
			sb.bg_color = Color(0.35, 0.27, 0.08, 0.9)
			sb.border_color = Color("ffd34d")
		"x":
			sb.bg_color = Color(0.45, 0.1, 0.08, 0.9)
			sb.border_color = Color("ff5a4a")
		_:
			sb.bg_color = Color(0.04, 0.04, 0.06, 0.75)
			sb.border_color = Color(1, 1, 1, 0.25)
	p.add_theme_stylebox_override("panel", sb)
	p.custom_minimum_size = Vector2(w, 46)
	var l := WUI.lbl(txt, 18 if txt.length() == 1 else 12, Color.WHITE, WUI.inter(true), 2)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	p.add_child(l)
	return p


func _qte_draw() -> void:
	for c in _qkeys.get_children():
		c.queue_free()
	if qte.is_empty():
		_qbox.visible = false
		return
	_qbox.visible = true
	var vp := hud.get_viewport_rect().size
	_qbox.size = Vector2(vp.x, 120)
	_qbox.position = Vector2(0, vp.y - 150 - 120)
	var seq: Array = qte["seq"]
	var i: int = qte["i"]
	for j in seq.size():
		var st := ""
		if j < i:
			st = "ok"
		elif j == int(qte["x"]):
			st = "x"
		elif j == i and qte["ph"] == "k":
			st = "cur"
		_qkeys.add_child(_qte_key(seq[j], st))
	_qkeys.add_child(_qte_key("GOLPE", "cur" if qte["ph"] == "s" else "", 92))


func _qte_end(ok: bool, quiet := false) -> void:
	var Q := qte
	qte = {}
	qte_cd = randf_range(0.5, 0.9) if ok else randf_range(1.2, 1.8) + (0.6 if _dif() == 0 else 0.0)
	if ok or quiet:
		_qte_draw()
	else:
		get_tree().create_timer(0.35).timeout.connect(func():
			if qte.is_empty() and is_instance_valid(_qbox):
				_qte_draw())
	if Q.is_empty() or quiet:
		return
	var pl = game.player
	var T: Agent = Q["T"]
	if ok:
		if T.real != null and is_instance_valid(T.real) and T.real.alive:
			var F = T.real
			F.hit(F.max_hp * 2.0, {"src_node": pl, "heavy": true})
		elif T.alive:
			damage(T, T.hp + 999.0, true)
			Fx.burst(game, Vector3(T.x, 1.2, T.z), Color8(0xff, 0xd8, 0x90), 10, 4.0, 0.3)
		game.shake(0.18)
		Sfx.play("block", -2.0)
		note("¡LANZAZO!")
	else:
		if T.real != null and is_instance_valid(T.real):
			T.x = T.real.global_position.x
			T.z = T.real.global_position.z
		var src: Vector3 = Vector3(T.x, 1, T.z) if T.alive else pl.global_position + Vector3(0, 0, -2)
		hurt_pl(round(pl.max_hp * [0.06, 0.1, 0.15][_dif()]), src, T if T.alive else null, false, true)
		game.shake(0.35)
		note("¡TE EMPUJAN!")


# ------------------------------------------------------------------
# Ogros en la linea al final de la carga (sgOgreEv)
# ------------------------------------------------------------------

func _ogre_ev(dt: float) -> void:
	var pp: Vector3 = game.player.global_position
	var W := FRONT - 1.3
	if og_ev.is_empty() and hold <= 13.0:
		var og: Array = []
		for a in A:
			if a.team == 1 and a.alive and a.big:
				og.append(a)
		og.sort_custom(func(p, q): return absf(p.x - pp.x) < absf(q.x - pp.x))
		og_ev = {"L": [], "k": 0, "nx": 4.4}
		for i in 2:
			if i >= og.size():
				break
			var sd := -1.0 if i == 0 else 1.0
			var a: Agent = og[i]
			var tx := clampf(pp.x + sd * randf_range(6, 8), -X + 2.0, X - 2.0)
			var tz := W - 1.2
			a.wp = [Vector2(tx, tz)]
			a.spk = 2.4
			(og_ev["L"] as Array).append({"a": a, "tx": tx, "tz": tz})
		if not (og_ev["L"] as Array).is_empty():
			note("¡OGROS EN LA LÍNEA!")
	if og_ev.is_empty() or (og_ev["L"] as Array).is_empty():
		return
	if hold <= 5.4:
		for q in og_ev["L"]:
			var a: Agent = q["a"]
			if not a.alive:
				continue
			var tx: float = q["tx"]
			var tz: float = q["tz"]
			if Vector2(a.x - tx, a.z - tz).length() > 1.2:
				var k := minf(1.0, dt * 3.0)
				a.x += (tx - a.x) * k
				a.z += (tz - a.z) * k
			a.wp = []
			a.yaw = 0.0
			a.tgt = null
	if hold <= float(og_ev["nx"]) and int(og_ev["k"]) < 3:
		og_ev["k"] = int(og_ev["k"]) + 1
		og_ev["nx"] = float(og_ev["nx"]) - 1.25
		for q in og_ev["L"]:
			var a: Agent = q["a"]
			if not a.alive:
				continue
			a.sw = 1.0
			a.cd = 2.0
			for o in each(a.x, a.z + 2.2, 4.6):
				if o.team != 0 or not o.alive:
					continue
				var dx: float = o.x - a.x
				var dz: float = o.z - a.z
				_fling(o, dx, maxf(1.0, dz), randf_range(6, 9))
				damage(o, o.mhp * 0.35)
			if Vector2(a.x - pp.x, a.z - pp.z).length() < 40.0:
				game.shake(0.5)
				Fx.burst(game, Vector3(a.x, 0.4, a.z + 1.6), Color8(0x8a, 0x6a, 0x48), 24, 6.0, 0.7, 0.5)
				Sfx.play("block", -2.0)


# ------------------------------------------------------------------
# Duelo en circulo cuando se rompe la formacion (sgRingTick)
# ------------------------------------------------------------------

func _ring_tick(dt: float) -> void:
	var pl = game.player
	var pp: Vector3 = pl.global_position
	if not guest:
		_promote_tick(dt)
		_foes_tick(dt)
		_help_tick(dt)
		pass  # parejas de soldados desactivadas: solo los jugadores comparten area
	var on: bool = endgame and not pl.dead and hold <= 0.0 and not over
	var D := duel_real
	if guest:
		D = _guest_duel()
	if not on or D == null or not is_instance_valid(D) or not D.alive:
		if ring_m:
			ring_m.visible = false
		if D == null:
			ring = {}
		return
	var big: bool = SU.get(D.sg_type, {}).has("big")
	if guest and not ring.is_empty():
		pass
	elif ring.is_empty() or ring["e"] != D:
		var c: Vector3 = (pp + D.position) * 0.5
		if _share:
			var n := 2.0
			c = pp + D.position
			for m in game.mates.values():
				if is_instance_valid(m) and not m.dead:
					c += m.global_position
					n += 1.0
			c /= n
		ring = {"x": c.x, "z": c.z, "r": 7.0 if (big or _share) else 4.0, "e": D}
	var rx: float = ring["x"]
	var rz: float = ring["z"]
	var r: float = ring["r"]
	if Vector2(pp.x - rx, pp.z - rz).length() > r + 12.0:
		if ring_m:
			ring_m.visible = false
		return
	var keep_in := func(n: Node3D, lim: float) -> void:
		var q: Vector3 = n.global_position
		var dx := q.x - rx
		var dz := q.z - rz
		var d := sqrt(dx * dx + dz * dz)
		if d > lim:
			n.global_position = Vector3(rx + dx / d * lim, q.y, rz + dz / d * lim)
	keep_in.call(pl, r - 0.25)
	if not guest:
		keep_in.call(D, r - 0.35)
		if duel_help and is_instance_valid(duel_help) and duel_help.alive:
			keep_in.call(duel_help, r - 0.35)
		# Otros luchadores completos quedan afuera del circulo
		for e in game.enemies:
			if e == D or not is_instance_valid(e) or not e.alive:
				continue
			var q: Vector3 = e.global_position
			var dx := q.x - rx
			var dz := q.z - rz
			var d := sqrt(dx * dx + dz * dz)
			if d < r + 0.5:
				var k := (r + 0.5) / maxf(0.001, d)
				e.global_position = Vector3(rx + dx * k, q.y, rz + dz * k)
	for o in each(rx, rz, r + 0.6):
		if not o.alive:
			continue
		var ox: float = o.x - rx
		var oz: float = o.z - rz
		var od := sqrt(ox * ox + oz * oz)
		var lim := r + 0.5
		if od < lim:
			if od < 0.001:
				o.x = rx + lim
			else:
				o.x = rx + ox / od * lim
				o.z = rz + oz / od * lim
	if ring_m == null:
		ring_m = MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.985
		tm.outer_radius = 1.0
		tm.rings = 96
		tm.ring_segments = 4
		ring_m.mesh = tm
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.albedo_color = Color(1.0, 0.851, 0.627, 0.35)
		ring_m.material_override = mat
		game.add_child(ring_m)
	ring_m.visible = true
	ring_m.global_position = Vector3(rx, 0.04, rz)
	ring_m.scale = Vector3(r, 0.02, r)


## El invitado usa el circulo y el rival que manda el anfitrion
func _guest_duel() -> Fighter:
	var P: Dictionary = game.net.opp()
	var S = P.get("sg")
	if not (S is Dictionary) or not (S.get("rg") is Array):
		ring = {}
		return null
	var rg: Array = S["rg"]
	var uid := int(rg[3])
	for e in game.enemies:
		if is_instance_valid(e) and e is Fighter and int(e.uid) == uid:
			ring = {"x": float(rg[0]), "z": float(rg[1]), "r": float(rg[2]), "e": e}
			duel_real = e
			return e
	return null


# ------------------------------------------------------------------
# Avisos y cinematicas (sgNote, sgCineTick)
# ------------------------------------------------------------------

func note(txt: String, sub := "") -> void:
	if _notes == null:
		return
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.03, 0.05, 0.78)
	sb.border_color = Color(1, 1, 1, 0.14)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	var l := WUI.lbl(txt, 11, Color("ffd34d"), WUI.inter(true), 2)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(l)
	if sub != "":
		var s := WUI.lbl(sub, 11, Color(0.85, 0.85, 0.85), WUI.inter(false), 0)
		s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(s)
	p.add_child(v)
	_notes.add_child(p)
	_notes.move_child(p, 0)
	while _notes.get_child_count() > 4:
		var c := _notes.get_child(_notes.get_child_count() - 1)
		_notes.remove_child(c)
		c.queue_free()
	var tw := p.create_tween()
	tw.tween_interval(5.2)
	tw.tween_property(p, "modulate:a", 0.0, 0.5)
	tw.tween_callback(p.queue_free)


func _ease(k: float) -> float:
	k = clampf(k, 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)


func _cine_tick(dt: float) -> void:
	var pl = game.player
	if guest:
		_box.modulate.a = 1.0 if box_hold else 0.0
		return
	if cin.is_empty():
		if not cin0 and phase == 0 and t > 0.4 and not cav.on and not sky.on:
			cin0 = true
			cin = {"k": "intro", "t": 0.0}
		elif cin_clash == 1:
			cin_clash = 2
			hold += 4.6
			qte_cd = 5.2
			cin = {"k": "clash", "t": 0.0}
		if cin.is_empty():
			if box_hold:
				_box_a = minf(1.0, _box_a + dt * 3.0)
			else:
				_box_a = maxf(0.0, _box_a - dt * 3.0)
			_box.modulate.a = _box_a
			return
		game.cam.active = false
		pl.input_enabled = false
	cin["t"] = float(cin["t"]) + dt
	var ct: float = cin["t"]
	_box_a = minf(1.0, _box_a + dt * 3.0)
	_box.modulate.a = _box_a
	var pp: Vector3 = pl.global_position
	var p: Vector3
	var l: Vector3
	if cin["k"] == "intro":
		var lf := luc_f if luc_f > -900.0 else FRONT - 200.0
		var px := clampf(pp.x, -X * 0.6, X * 0.6)
		if ct < 3.8:
			var k := _ease(ct / 3.8)
			p = Vector3(px + 7 - k * 3, 2.2 + k * 0.6, lf + 16 + k * 5)
			l = Vector3(px - 3, 1.8, lf - 14)
			_cap.text = "EL EJÉRCITO DE LUCIFER CARGA"
		elif ct < 7.6:
			var ac := _arch_c()
			var k := _ease((ct - 3.8) / 3.8)
			if not cin.has("vol"):
				cin["vol"] = true
				vol[1] = 0.0
			p = Vector3(ac.x + 16 - k * 4, 4.5 + k * 2, ac.y + 20 + k * 4)
			l = Vector3(ac.x, 3 + k * 14, ac.y - 2 + k * 40)
			_cap.text = "SUS ARQUEROS DISPARAN: PROTÉGETE DE LAS FLECHAS"
		else:
			_cine_end()
			return
	else:
		var k := _ease(ct / 4.6)
		p = Vector3(pp.x + 22 - k * 6, 3.2 + k, FRONT + 7 - k * 2)
		l = Vector3(pp.x, 1.4, FRONT - 3)
		_cap.text = "¡CHOCAN CONTRA LA PRIMERA LÍNEA!"
		if ct >= 4.6:
			_cine_end()
			note("¡AGUANTA EL CHOQUE!", "Presiona las teclas que aparecen y golpea")
			return
	if not cin.has("p"):
		cin["p"] = p
		cin["l"] = l
	cin["p"] = (cin["p"] as Vector3).lerp(p, minf(1.0, dt * 7.0))
	cin["l"] = (cin["l"] as Vector3).lerp(l, minf(1.0, dt * 8.0))
	var cam: Camera3D = game.cam
	cam.fov = 62.0
	cam.global_position = cin["p"]
	cam.look_at(cin["l"], Vector3.UP)
	if pl.model:
		pl.model.visible = true
		pl.model.hide_head = false


func _cine_end() -> void:
	cin = {}
	_cap.text = ""
	game.cam.active = true
	game.player.input_enabled = true


func _arch_c() -> Vector2:
	var sx := 0.0
	var sz := 0.0
	var n := 0
	for a in A:
		if a.team == 1 and a.alive and a.role == "arch":
			sx += a.x
			sz += a.z
			n += 1
	if n == 0:
		return Vector2(0, luc_f - 60.0)
	return Vector2(sx / n, sz / n)


# ------------------------------------------------------------------
# En linea (sgNetHost, sgNetGuest, sgApplyHost, sgTickGuest, sgRemoteHit)
# ------------------------------------------------------------------

## Revive al jugador caido al pasar de etapa en el cooperativo (sgStageRevive)
func _stage_revive() -> void:
	var pl = game.player
	if not game.coop_on or not pl.dead or over:
		return
	pl.dead = false
	pl.hp = pl.max_hp * 0.7
	pl.inv = 2.5
	pl.velocity = Vector3.ZERO
	if not (cav.on or sky.on):
		pl.global_position.z = minf(FRONT + 60.0, pl.global_position.z + 10.0)
	if pl.model:
		pl.model.cur = ""
	Fx.ring(game, pl.global_position, Color8(0xff, 0xe8, 0xa8), 0.4, 4.0, 0.5)
	Sfx.play("chime")
	if game.hud:
		game.hud.banner("¡VUELVES A LA BATALLA!", "")


func _peers_ready() -> bool:
	var ok := true
	for pid in game.net.peers():
		var P: Dictionary = game.net.others[pid]
		if int(P.get("sgr", 0)) != 1:
			ok = false
	return ok


static func _enc(b: PackedByteArray, o: int, a: Agent) -> void:
	var fl := 0
	if not a.alive:
		fl |= 1
	if a.eng:
		fl |= 2
	if a.blk > 0.0:
		fl |= 8
	if a.mv > 0.4:
		fl |= 128
	if (a.real != null and a.team == 1) or a.hid:
		fl |= 32
	b.encode_s16(o, clampi(int(round(a.x * 20.0)), -32767, 32767))
	b.encode_s16(o + 2, clampi(int(round(a.z * 20.0)), -32767, 32767))
	b[o + 4] = int(round(fposmod(a.yaw, TAU) / TAU * 255.0)) & 255
	b[o + 5] = fl
	b[o + 6] = int(round(clampf(a.sw, 0, 1) * 255.0))
	b[o + 7] = mini(255, int(round(a.mv * 40.0)))
	b[o + 8] = int(round(clampf(a.hp / maxf(1.0, a.mhp), 0, 1) * 255.0))


func _dec(b: PackedByteArray, o: int, a: Agent) -> void:
	var x := b.decode_s16(o) / 20.0
	var z := b.decode_s16(o + 2) / 20.0
	var fl: int = b[o + 5]
	if not a.has_n:
		a.x = x
		a.z = z
		a.has_n = true
	a.nx = x
	a.nz = z
	a.yaw = b[o + 4] / 255.0 * TAU
	a.eng = (fl & 2) != 0
	a.hid = (fl & 32) != 0
	if fl & 8:
		a.blk = 0.25
	if a.role != "arch":
		a.sw = b[o + 6] / 255.0
	a.mv_n = b[o + 7] / 40.0
	a.hp = b[o + 8] / 255.0 * a.mhp
	if fl & 1:
		if a.alive:
			a.alive = false
			a.dead_t = 0.0
			a.fall = a.yaw
	elif not a.alive:
		a.alive = true


## Lo que manda el anfitrion en su presencia (sgNetHost)
func net_host(o: Dictionary) -> void:
	if guest or A.is_empty():
		return
	var now := Time.get_ticks_msec() / 1000.0
	if now - float(_sn["t"]) < 0.1 and not (_sn["last"] as Dictionary).is_empty():
		o["sg"] = _sn["last"]
		return
	_sn["t"] = now
	var n := mini(450, A.size())
	var buf := PackedByteArray()
	buf.resize(n * 9)
	var off: int = _sn["off"]
	for i in n:
		_enc(buf, i * 9, A[(off + i) % A.size()])
	var near := []
	var MS: Array = game.mates.values()
	if not MS.is_empty():
		var cap := 110 if MS.size() > 1 else 160
		for i in A.size():
			if near.size() >= cap * MS.size():
				break
			var a := A[i]
			for m in MS:
				if not is_instance_valid(m):
					continue
				var mp: Vector3 = m.global_position
				if (a.x - mp.x) * (a.x - mp.x) + (a.z - mp.z) * (a.z - mp.z) < 34.0 * 34.0:
					near.append(i)
					break
	var nb := PackedByteArray()
	nb.resize(near.size() * 11)
	for j in near.size():
		nb.encode_u16(j * 11, near[j])
		_enc(nb, j * 11 + 2, A[near[j]])
	_sn["k"] = int(_sn["k"]) + 1
	_sn["last"] = {"hd": 1 if hold > 0.0 else 0, "k": _sn["k"], "o": off, "d": Marshalls.raw_to_base64(buf),
		"n": Marshalls.raw_to_base64(nb), "t": snappedf(t, 0.01), "ph": phase, "a0": alive_n[0], "a1": alive_n[1],
		"ov": (1 if won else 2) if over else 0, "eg": 1 if endgame else 0, "lf": int(round(luc_f))}
	if _share and not ring.is_empty() and duel_real and is_instance_valid(duel_real) and duel_real.alive and int(duel_real.uid) != 0:
		_sn["last"]["rg"] = [snappedf(float(ring["x"]), 0.01), snappedf(float(ring["z"]), 0.01), float(ring["r"]), int(duel_real.uid)]
	_sn["off"] = (off + n) % A.size()
	o["sg"] = _sn["last"]


func net_guest(o: Dictionary) -> void:
	if guest:
		o["sgr"] = 1 if loaded else 0


func _apply_host() -> void:
	var P: Dictionary = game.net.opp()
	var S = P.get("sg")
	if not (S is Dictionary) or int(S.get("k", -1)) == int(_sn["seen"]):
		return
	_sn["seen"] = int(S["k"])
	var u := Marshalls.base64_to_raw(str(S.get("d", "")))
	var o0 := int(S.get("o", 0))
	for i in u.size() / 9:
		_dec(u, i * 9, A[(o0 + i) % A.size()])
	var v := Marshalls.base64_to_raw(str(S.get("n", "")))
	for j in v.size() / 11:
		var ii := v.decode_u16(j * 11)
		if ii < A.size():
			_dec(v, j * 11 + 2, A[ii])
	luc_f = float(S.get("lf", luc_f))
	var ph := int(S.get("ph", 0))
	if ph > phase:
		phase = ph
		if ph == 2:
			hold = 40.0
			cin_clash = 1
			og_ev = {}
			if game.hud:
				game.hud.banner("¡AGUANTEN LA CARGA!", "")
			Sfx.play("wave")
	var hd := int(S.get("hd", 0)) == 1
	if hold_on and not hd:
		_hold_end()
	hold_on = hd
	if hd:
		hold = maxf(hold, 0.5)
	elif hold > 0.0 and hold_done:
		hold = 0.0
	if int(S.get("eg", 0)) == 1 and not endgame:
		endgame = true
		if game.hud:
			game.hud.banner("¡A LA CARGA!", "")
	alive_n = [int(S.get("a0", 0)), int(S.get("a1", 0))]
	var ov := int(S.get("ov", 0))
	if ov != 0 and not over:
		_end(ov == 1)


func _tick_guest(dt: float) -> void:
	t += dt
	_fr += 1
	_death_tick(dt)
	_apply_host()
	if hold > 0.0:
		hold -= dt
		if hold_on:
			hold = maxf(hold, 0.5)
	_pl_tick(dt)
	for a in A:
		if not a.has_n:
			continue
		if not a.alive:
			a.dead_t += dt
			a.x += (a.nx - a.x) * minf(1.0, dt * 3.0)
			a.z += (a.nz - a.z) * minf(1.0, dt * 3.0)
			continue
		if a.cav_has:
			continue
		var k := minf(1.0, dt * 5.0)
		var ox := a.x
		var oz := a.z
		a.x += (a.nx - a.x) * k
		a.z += (a.nz - a.z) * k
		a.mv = maxf(Vector2(a.x - ox, a.z - oz).length() / maxf(dt, 0.001), a.mv_n)
		if a.sw > 0.0 and a.role == "arch":
			a.sw = maxf(0.0, a.sw - dt * 2.2)
		if a.blk > 0.0:
			a.blk -= dt
	_hash()
	vol[0] -= dt
	vol[1] -= dt
	if vol[0] <= 0.0:
		vol[0] = 5.0 if (phase >= 1 and _volley(0)) else 1.0
	if vol[1] <= 0.0:
		vol[1] = 5.0 if (t > 6.0 and _volley(1)) else 1.0
	_arrows_tick(dt)
	_render()


## Eventos del cooperativo para el asedio
func net_event(_pid: String, from_host: bool, e: Dictionary) -> void:
	match str(e.get("k", "")):
		"sgh":
			if guest:
				return
			var i := int(e.get("i", -1))
			if i >= 0 and i < A.size() and A[i].alive:
				var g := guest
				damage(A[i], float(e.get("d", 0)), false)
				guest = g
		"cav":
			if from_host and not cav.on:
				cav.start()
		"sky":
			if from_host and not sky.on:
				sky.start()


## Reglas de dano al jugador en el asedio (playerHit de la web)
func hurt_pl(d: float, from: Vector3, src: Agent = null, by_cav := false, qte_hit := false) -> void:
	var pl = game.player
	if pl.dead:
		return
	if cav and cav.mounted() and not qte_hit:
		if float(cav.P["inv"]) > 0.0:
			return
		cav._horse_hit(cav.P, maxf(4.0, d * 0.45))
		cav.P["inv"] = 0.25
		return
	if intro_set and hold > 0.0 and not qte_hit:
		return
	if endgame and not qte_hit and not guest:
		if not by_cav and not (cav and cav.on and not cav.P.is_empty()) and (duel_e == null or not duel_e.alive or src != duel_e):
			return
	pl.hurt(d, from)


# ------------------------------------------------------------------
# Luchadores completos cerca del jugador y duelos (sgPromote, sgPolicy, sgPlayerFoes, sgRingTick)
# ------------------------------------------------------------------

const SG_RH := [1.35, 1.1, 0.9, 0.9]
const SG_DK := [0.8, 0.75, 0.7, 0.7]
var reals: Array = []
var duel_real: Fighter = null
var duel_help: Fighter = null
var _prom_t := 0.0
var _foe_t := 0.0
var _share := false


func _tier_i() -> int:
	return clampi(int(Game.cfg.get("tr", 1)), 0, 3)


## Cuantos luchadores completos y a que distancia (sgPolicy)
func _policy() -> Dictionary:
	if sky.on or cav.on:
		return {"c": [0, 0], "rz": 0.0}
	if phase < 2 and not endgame:
		return {"c": [0, 0], "rz": 0.0}
	if not endgame:
		# Como la web: en el aguante un enemigo de verdad choca contra tu escudo
		return {"c": [0, 1], "rz": 18.0}
	var big: bool = duel_real != null and is_instance_valid(duel_real) and duel_real.alive and SU.get(duel_real.sg_type, {}).has("big")
	return {"c": [1 if big else 0, 1], "rz": 24.0}


## Jugadores que pelean (el anfitrion cuenta a sus companeros)
func _players() -> Array:
	var L := []
	var pl = game.player
	if not pl.dead:
		L.append(pl)
	if game.coop_on and not guest:
		for m in game.mates.values():
			if is_instance_valid(m) and not m.dead:
				L.append(m)
	return L


func _promote_tick(dt: float) -> void:
	_prom_t -= dt
	if _prom_t > 0.0:
		return
	_prom_t = 0.4
	var POL := _policy()
	var RZ: float = POL["rz"]
	var PL := _players()
	# En linea, si estan juntos pelean los dos en el mismo circulo contra el mismo enemigo
	_share = false
	if PL.size() > 1:
		_share = true
		for q in PL:
			if (q.global_position as Vector3).distance_to(PL[0].global_position) > 26.0:
				_share = false
	var groups: Array = [PL[0]] if _share and not PL.is_empty() else PL
	var c1 := int(POL["c"][1]) * maxi(1, groups.size())
	# Soltar a los que mueren, se alejan o sobran
	for i in range(reals.size() - 1, -1, -1):
		var R: Dictionary = reals[i]
		var a: Agent = R["a"]
		var f: Fighter = R["f"]
		if R.get("pair", false):
			continue
		if not is_instance_valid(f) or not f.alive:
			a.real = null
			a.alive = false
			a.hid = true
			a.dead_t = 999.0
			if a.team == 1:
				kills += 1
			elif is_instance_valid(f):
				get_tree().create_timer(4.0).timeout.connect(func():
					if is_instance_valid(f):
						f.queue_free())
			reals.remove_at(i)
			continue
		var keep: bool = f == duel_real or f == duel_help or (clash_e != null and f == clash_e.real)
		var near := false
		for q in PL:
			if f.global_position.distance_to(q.global_position) <= RZ + 10.0:
				near = true
		var n_team := 0
		for R2 in reals:
			if R2["a"].team == a.team and not R2.get("pair", false):
				n_team += 1
		var cap := c1 if a.team == 1 else int(POL["c"][0])
		if (not near or n_team > cap) and not (keep and cap > 0):
			_demote(i)
	if PL.is_empty() or c1 <= 0:
		return
	for P in groups:
		var pp: Vector3 = P.global_position
		var n := 0
		for R in reals:
			if R["a"].team == 1 and not R.get("pair", false) and (R["f"] as Fighter).global_position.distance_to(pp) <= RZ + 4.0:
				n += 1
		var tot := 0
		for R in reals:
			if R["a"].team == 1 and not R.get("pair", false):
				tot += 1
		if n >= 1 or tot >= c1:
			continue
		var b: Agent = null
		var bd := RZ
		for o in each(pp.x, pp.z, RZ):
			if o.team != 1 or not o.alive or o.flying or o.role == "arch" or o.real != null:
				continue
			var d := Vector2(o.x - pp.x, o.z - pp.z).length()
			if d < bd:
				bd = d
				b = o
		if b:
			_make_real(b, atan2(pp.x - b.x, pp.z - b.z))
	# Aliado que entra contra el ogro (2 vs 1)
	if int(POL["c"][0]) > 0 and (duel_help == null or not is_instance_valid(duel_help) or not duel_help.alive):
		var pp2: Vector3 = game.player.global_position
		var bh: Agent = null
		var bdh := 30.0
		for o in each(pp2.x, pp2.z, 30.0):
			if o.team != 0 or not o.alive or o.role == "arch" or o.real != null or o.flying:
				continue
			var d := Vector2(o.x - pp2.x, o.z - pp2.z).length()
			if d < bdh:
				bdh = d
				bh = o
		if bh:
			duel_help = _make_real(bh, bh.yaw)


func _make_real(a: Agent, yaw0: float, pair := false) -> Fighter:
	var ti := _tier_i()
	var big: bool = a.big
	var hp0: float = game.player.max_hp * (0.4 if (a.team == 1 and not big) else float(SG_RH[ti]))
	var f := Fighter.new()
	game.add_child(f)
	f.setup_siege(game, a.type, Vector3(a.x, 0, a.z), yaw0, hp0, float(SG_DK[ti]))
	f.hp = f.max_hp * clampf(a.hp / maxf(1.0, a.mhp), 0.15, 1.0)
	f.is_ally = a.team == 0
	if a.team == 1:
		game.enemies.append(f)
	a.real = f
	f.ext_ai = pair
	reals.append({"a": a, "f": f, "pair": pair})
	return f


func _demote(i: int) -> void:
	var R: Dictionary = reals[i]
	var a: Agent = R["a"]
	var f: Fighter = R["f"]
	if is_instance_valid(f):
		a.x = f.position.x
		a.z = f.position.z
		a.yaw = f.yaw
		a.hp = a.mhp * clampf(f.hp / maxf(1.0, f.max_hp), 0.1, 1.0)
		game.enemies.erase(f)
		f.queue_free()
	if f == duel_real:
		duel_real = null
	if f == duel_help:
		duel_help = null
	a.real = null
	reals.remove_at(i)


func reals_clear() -> void:
	pairs.clear()
	for i in range(reals.size() - 1, -1, -1):
		_demote(i)
	duel_real = null
	duel_help = null


## El aliado del 2 vs 1 pelea solo contra el rival del circulo
func _help_tick(dt: float) -> void:
	var H := duel_help
	if H == null or not is_instance_valid(H) or not H.alive:
		return
	_duel_ai(H, duel_real, dt, 0.6)


## Pelea simple de un luchador contra otro (para el aliado y las parejas)
func _duel_ai(H: Fighter, D: Fighter, dt: float, k: float) -> void:
	H._bar.scale.x = maxf(0.001, H.hp / H.max_hp)
	if D == null or not is_instance_valid(D) or not D.alive:
		H.vel = H.vel.lerp(Vector3.ZERO, minf(1.0, dt * 6.0))
		H._sync(dt)
		return
	var v := D.position - H.position
	v.y = 0.0
	var d := v.length()
	var W: Dictionary = Player.WP.get(H.weapon, Player.WP["espada"])
	var steps: Array = W.get("combo", Player.WP["espada"]["combo"])
	H.yaw = lerp_angle(H.yaw, atan2(v.x, v.z), minf(1.0, dt * 10.0))
	if not H.atk.is_empty():
		var st: Dictionary = H.atk["step"]
		H.atk["t"] = float(H.atk["t"]) + dt
		H._drive()
		if not H.atk["done"] and float(H.atk["t"]) >= float(st["hit"]):
			H.atk["done"] = true
			if d <= float(st["range"]) + 0.6:
				D.hit(float(st["dmg"]) * k * H.dmg_k, {"color": Game.el_color(H.el)})
				Fx.burst(game, D.position + Vector3(0, 1.4, 0), Color8(0xff, 0xd8, 0x90), 6, 3.0, 0.3)
		if float(H.atk["t"]) >= float(st["t"]) + 0.3:
			H.atk = {}
			H.combo_t = randf_range(0.5, 1.1)
			if H.model:
				H.model.cur = ""
		H.vel = H.vel.lerp(Vector3.ZERO, minf(1.0, dt * 8.0))
	elif d > float(steps[0]["range"]) + 0.3:
		H.vel = H.vel.lerp(v.normalized() * 4.6, minf(1.0, dt * 6.0))
	else:
		H.vel = H.vel.lerp(Vector3(-v.z, 0, v.x).normalized() * 0.8, minf(1.0, dt * 4.0))
		H.combo_t -= dt
		if H.combo_t <= 0.0:
			H.atk = {"step": steps[H.combo % steps.size()], "t": 0.0, "done": false}
			H.combo += 1
	H.position += H.vel * dt
	H._sync(dt)
	# El soldado de la multitud sigue al luchador (el invitado lo ve ahi)
	for R in reals:
		if R["f"] == H:
			R["a"].x = H.position.x
			R["a"].z = H.position.z
			R["a"].yaw = H.yaw
			break


## A quien enfrenta cada jugador (sgPlayerFoes): el rival del circulo
func _foes_tick(dt: float) -> void:
	_foe_t -= dt
	if _foe_t > 0.0:
		return
	_foe_t = 0.2
	var pl = game.player
	var pp: Vector3 = pl.global_position
	var D := duel_real
	if D and (not is_instance_valid(D) or not D.alive or D.position.distance_to(pp) > 40.0):
		D = null
		duel_real = null
		ring = {}
	if D == null and not pl.dead and hold <= 0.0 and endgame:
		var bd := 14.0
		for R in reals:
			var f: Fighter = R["f"]
			if R["a"].team != 1 or R.get("pair", false) or not is_instance_valid(f) or not f.alive:
				continue
			var d := f.position.distance_to(pp)
			if d < bd:
				bd = d
				D = f
		duel_real = D


# ------------------------------------------------------------------
# Parejas de soldados en su propio circulo (sgPairTick)
# ------------------------------------------------------------------

var pairs: Array = []
var _pair_t := 0.0


func _pairs_tick(dt: float) -> void:
	if guest:
		return
	var on: bool = endgame and not cav.on and not sky.on and not over
	# Avanzar y cerrar las parejas
	for i in range(pairs.size() - 1, -1, -1):
		var q: Dictionary = pairs[i]
		var fa: Fighter = q["a"]
		var fe: Fighter = q["e"]
		var aa: bool = is_instance_valid(fa) and fa.alive
		var ae: bool = is_instance_valid(fe) and fe.alive
		if not on or not aa or not ae:
			q["end"] = float(q.get("end", 0.0)) + dt
			if aa and ae:
				q["end"] = 99.0
			if float(q["end"]) > 1.0:
				_pair_close(q)
				pairs.remove_at(i)
				continue
		if aa and ae:
			_duel_ai(fa, fe, dt, 0.5)
			_duel_ai(fe, fa, dt, 0.5)
		elif aa:
			fa._sync(dt)
		elif ae:
			fe._sync(dt)
		_pair_ring(q, dt)
	if not on:
		return
	_pair_t -= dt
	if _pair_t > 0.0 or pairs.size() >= 4:
		return
	_pair_t = 0.8
	var pp: Vector3 = game.player.global_position
	var rr: Dictionary = ring
	var best: Agent = null
	var bd := 30.0
	for o in each(pp.x, pp.z, 30.0):
		if o.team != 0 or not o.alive or o.real != null or o.role == "arch" or o.flying or o.tgt == null:
			continue
		var e: Agent = o.tgt
		if not e.alive or e.real != null or e.role == "arch" or e.flying or Vector2(e.x - o.x, e.z - o.z).length() > 3.5:
			continue
		var d := Vector2(o.x - pp.x, o.z - pp.z).length()
		if d < 7.0:
			continue
		if not rr.is_empty() and Vector2(o.x - float(rr["x"]), o.z - float(rr["z"])).length() < float(rr["r"]) + 4.0:
			continue
		var clash := false
		for q in pairs:
			if Vector2(o.x - float(q["x"]), o.z - float(q["z"])).length() < 7.0:
				clash = true
		if clash:
			continue
		if d < bd:
			bd = d
			best = o
	if best == null:
		return
	var ea: Agent = best.tgt
	var fa := _make_real(best, atan2(ea.x - best.x, ea.z - best.z), true)
	var fe := _make_real(ea, atan2(best.x - ea.x, best.z - ea.z), true)
	fe.hp = fe.max_hp * 0.6
	pairs.append({"a": fa, "e": fe, "x": (best.x + ea.x) * 0.5, "z": (best.z + ea.z) * 0.5, "r": 3.4 if ea.big else 2.2})


func _pair_ring(q: Dictionary, dt: float) -> void:
	var rx: float = q["x"]
	var rz: float = q["z"]
	var r: float = q["r"]
	for f in [q["a"], q["e"]]:
		if not is_instance_valid(f) or not f.alive:
			continue
		var p: Vector3 = f.position
		var dx := p.x - rx
		var dz := p.z - rz
		var d := sqrt(dx * dx + dz * dz)
		if d > r - 0.3:
			f.position = Vector3(rx + dx / d * (r - 0.3), p.y, rz + dz / d * (r - 0.3))
	var lim := r + 0.4
	for o in each(rx, rz, lim):
		if not o.alive or o.real != null:
			continue
		var ox: float = o.x - rx
		var oz: float = o.z - rz
		var od := maxf(0.001, sqrt(ox * ox + oz * oz))
		if od < lim:
			var k := minf(1.0, dt * 8.0)
			o.x += (rx + ox / od * lim - o.x) * k
			o.z += (rz + oz / od * lim - o.z) * k


## Al terminar la pareja el que queda vuelve a la multitud y el caido queda en el suelo
func _pair_close(q: Dictionary) -> void:
	for f in [q["a"], q["e"]]:
		for i in range(reals.size() - 1, -1, -1):
			var R: Dictionary = reals[i]
			if R["f"] != f:
				continue
			var a: Agent = R["a"]
			if is_instance_valid(f) and f.alive:
				_demote(i)
			else:
				a.real = null
				a.alive = false
				a.hid = true
				a.dead_t = 999.0
				if a.team == 1:
					kills += 1
				game.enemies.erase(f)
				if is_instance_valid(f) and f.is_ally:
					get_tree().create_timer(4.0).timeout.connect(func():
						if is_instance_valid(f):
							f.queue_free())
				reals.remove_at(i)
			break
