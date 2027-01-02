class_name C2Luchador
extends Node3D

var jug := false
var bot := false
var el := "aire"
var m: C2Modelo
var yaw := 0.0
var vel := Vector3.ZERO
var vy := 0.0
var on_ground := true
var hp := 450.0
var post := 0.0
var g_hp := 100.0
var est := 1.0
var st := "idle"
var st_t := 0.0
var guard := false
var g_set_t := -9.0
var g_prev := -9.0
var atk = null
var combo := 0
var combo_t := 0.0
var bags := {}
var cds := {"Q": 0.0, "E": 0.0, "F": 0.0, "R": 35.0, "C": 22.0}
var ult_c := 0.0
var en := 100.0
var c_hits := 0
var charge := 0.0
var modo_c := ""
var dash = null
var inv := 0.0
var counter := 0.0
var dead := false
var warn = null
var hit_fl := 0.0
var rec := 0.0
var aire := 0.0
var mov = null
var moving := false
var huye := false
var t_combate := -9.0
var racha := 0
var racha_t := -9.0
var lunge = null
var rm_last = null
var atk_ts: Array = []
var ult_esq := -9.0
var dash_fin := -9.0
var persigue = null
var lanz_o = null
var lanz_t := -9.0
var aire_n := 0
var salto_v := false
var buf_salto := 0.0
var shift_t := 0.0
var shift_fase := 0  # 0 apretado, 1 dash del elemento, 2 modo mantenido
var c_pend := 0.0
var pasivo := false
var inmortal := false
var ai := {}
var flinch = null
var luz_glow: OmniLight3D
var kit := {}
var sx := {}
var dot = null
var paral := 0.0
var rk = null
var ult_uso = null
var tether_src = null
var fear_from = null
var marca_de = null
var marca_t := -9.0
var c_hit_t := -9.0
var armadura := -9.0
var en_aviso := -9.0
var glow_n = null
var luz_n := 0
var luz_t := 0.0
var luz_lt := -9.0
var luz_stack := 0
var roca_t := -9.0
var ult_prev := 0.0
var ult_win = null
var manten = null
var losa_caida := false
var sombra_t := -9.0
var hp_max := 450.0
var k_dmg := 1.0
var k_ab := 1.0
var k_def := 1.0
var k_cd := 1.0
var k_ult := 1.0
var unidad := {}
var eq := 0
var muerto_t := 0.0
## En linea: id del jugador al que pertenece este luchador ("" si es tuyo o de la IA)
var red := ""
var red_s := {}
var red_t := 0.0


func setup(element: String, es_jug: bool, tinte: bool) -> void:
	el = element
	jug = es_jug
	m = C2Modelo.new()
	add_child(m)
	m.setup(el, tinte)
	luz_glow = OmniLight3D.new()
	luz_glow.light_color = C2Modelo.COL[el]
	luz_glow.light_energy = 0.0
	luz_glow.omni_range = 3.0
	m.hold.add_child(luz_glow)
	luz_glow.position = Vector3(0, 0, 0.5)


func fwd() -> Vector3:
	return Vector3(sin(yaw), 0, cos(yaw))


func ctr() -> Vector3:
	return position + Vector3(0, 1.1, 0)


func play(n: String, fade := 0.12, speed := 1.0, reset := false) -> void:
	m.play(n, fade, speed, reset)
	rm_last = null
	if m.up_name != "":
		m.play_up("")


func play_keep(n: String, fade := 0.12, speed := 1.0) -> void:
	m.play(n, fade, speed, false)


func pick(i: int, A: Array) -> Array:
	var vs: Array = A[i]
	var bag: Array = bags.get(i, [])
	if bag.is_empty():
		for k in vs.size():
			bag.append(k)
		bag.shuffle()
		var l = bags.get("l%d" % i, -1)
		if bag.size() > 1 and bag[bag.size() - 1] == l:
			bag.reverse()
	var j: int = bag.pop_back()
	bags[i] = bag
	bags["l%d" % i] = j
	return vs[j]
