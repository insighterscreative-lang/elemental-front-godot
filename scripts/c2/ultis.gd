class_name C2Ultis
extends RefCounted
## Definitivas (R): si conectan, el combate se detiene y se ve la ulti completa

const CD_R := 35.0
const KG := 300.0 / 1600.0
const BAL_ULT := {"rayo:g:2:2": 1.3}
const R_TECLAS := ["g:2:0", "g:2:1", "g:2:2", "g:2:3"]
const RNG := {"rayo": [9.0, 11.0, 14.0, 7.0], "fuego": [10.0, 14.0, 9.0, 12.0], "tierra": [12.0, 14.0, 12.0, 12.0],
	"aire": [12.0, 12.0, 10.0, 16.0], "luz": [12.0, 12.0, 12.0, 20.0], "oscuridad": [12.0, 14.0, 12.0, 12.0]}

# guiones: [duración, golpes [t, daño], fases [t, quién/qué]]
# fases: c=pose o clip del que lanza, x=pose del rival, cam=plano, fx=efecto, m=movimiento del rival
const G := {
	"rayo": [
		[7.6, [[1.7, 1.5], [2.2, 1.5], [3.0, 3.0], [3.4, 3.0], [4.4, 45.0]], [
			[0.0, {"c": "TR_planta", "x": "Aire_M_Guardia", "cam": "bajo_c"}], [0.5, {"fx": "grietas_c", "sk": 0.9, "fl": true}],
			[1.7, {"x": "TR_v_electro", "fx": "haz", "m": "elevar:0.9", "cam": "cara_x", "fl": true}], [2.7, {"cam": "lado"}],
			[4.4, {"c": "TR_r_ascen", "x": "TR_v_volando", "fx": "descarga", "m": "volar:4.5", "cam": "lado", "fl": true, "sk": 2.0}],
			[5.3, {"x": "TR_v_rodilla", "m": "suelo", "cam": "x_bajo"}], [6.3, {"c": "TR_b_fin", "cam": "bajo_c"}]]],
		[8.9, [[1.6, 12.0], [2.4, 12.0], [3.2, 12.0], [4.0, 12.0], [5.6, 40.0]], [
			[0.0, {"c": "TR_v_mira", "cam": "cara_c", "gris": true}], [1.2, {"c": "TR_r_horiz", "fx": "corte_rayo", "x": "TR_v_impacto", "cam": "orbita"}],
			[2.0, {"c": "TR_r_desc", "fx": "corte_rayo", "x": "TR_v_lado"}], [2.8, {"c": "TR_r_estoc", "fx": "corte_rayo", "x": "TR_v_impacto2"}],
			[3.6, {"c": "TR_r_ascen", "fx": "corte_rayo", "x": "TR_v_doblado"}], [5.0, {"c": "TR_r_final", "cam": "lado"}],
			[5.6, {"fx": "descarga", "x": "TR_v_tendido", "m": "volar:3", "fl": true, "sk": 1.6}], [7.0, {"c": "TR_b_fin", "cam": "bajo_c"}]]],
		[7.6, [[3.1, 55.0], [3.6, 25.0]], [
			[0.0, {"c": "TR_t_iai", "cam": "cara_c"}], [1.2, {"c": "TR_t_iai2", "cam": "lado"}],
			[2.8, {"c": "TR_t_corte", "fx": "paso_trueno", "cam": "lado", "fl": true, "sk": 1.4}], [3.1, {"x": "TR_v_doblado", "fx": "electro_x"}],
			[3.6, {"x": "TR_v_tendido", "fx": "rayo_cielo", "m": "volar:2.5", "sk": 2.0}], [5.6, {"c": "TR_envaina1", "cam": "bajo_c"}], [6.3, {"c": "TR_envaina2"}]]],
		[7.4, [[1.0, 17.0], [1.5, 17.0], [2.0, 17.0], [2.5, 17.0], [3.0, 17.0], [3.6, 17.0]], [
			[0.0, {"c": "TR_carga", "cam": "cara_c"}], [0.8, {"c": "TR_r_horiz", "fx": "corte_rayo", "x": "TR_v_impacto", "cam": "orbita"}],
			[1.3, {"c": "TR_r_desc", "fx": "corte_rayo", "x": "TR_v_lado"}], [1.8, {"c": "TR_r_estoc", "fx": "corte_rayo", "x": "TR_v_impacto2"}],
			[2.3, {"c": "TR_r_ascen", "fx": "corte_rayo", "x": "TR_v_doblado"}], [2.8, {"c": "TR_r_horiz", "fx": "corte_rayo"}],
			[3.4, {"c": "TR_r_final", "fx": "descarga", "x": "TR_v_volando", "m": "volar:4", "fl": true, "sk": 1.8, "cam": "lado"}], [5.0, {"x": "TR_v_rodilla", "m": "suelo"}]]],
	],
	"fuego": [
		[8.0, [[1.2, 7.0], [2.0, 7.0], [2.8, 7.0], [3.6, 7.0], [5.2, 50.0]], [
			[0.0, {"c": "TR_f_choque", "x": "TR_forc_p", "cam": "lado"}], [1.0, {"fx": "arde_c", "cam": "orbita"}], [3.6, {"c": "TR_f_agarra", "x": "TR_v_sujeto", "cam": "cara_x"}],
			[5.2, {"fx": "explota", "x": "TR_v_volando", "m": "volar:5", "fl": true, "sk": 2.2, "cam": "lado"}], [6.6, {"x": "TR_v_tendido", "m": "suelo"}]]],
		[8.2, [[5.4, 55.0], [5.8, 45.0]], [
			[0.0, {"c": "TR_salto", "cam": "bajo_c", "m_c": "subir:9"}], [1.4, {"c": "TR_f_reune", "fx": "arde_c", "cam": "cielo"}], [2.8, {"c": "TR_f_alas", "fx": "arde_c"}],
			[4.6, {"c": "TR_picado", "m_c": "caer", "cam": "lado"}], [5.4, {"c": "TR_clavado", "fx": "explota", "x": "TR_v_volando", "m": "volar:4", "fl": true, "sk": 2.4}], [7.0, {"x": "TR_v_tendido", "m": "suelo"}]]],
		[8.4, [[1.5, 5.0], [2.5, 5.0], [3.5, 5.0], [4.5, 5.0], [6.0, 45.0]], [
			[0.0, {"c": "TR_p_concentra", "cam": "cara_c"}], [1.0, {"fx": "anillo_x", "x": "TR_v_busca", "cam": "orbita"}], [3.0, {"fx": "anillo_x", "x": "TR_v_doblado"}],
			[6.0, {"fx": "explota", "x": "TR_v_rodilla", "fl": true, "sk": 1.8, "cam": "lado"}]]],
		[8.2, [[2.0, 7.0], [2.8, 7.0], [3.6, 7.0], [4.4, 7.0], [5.6, 50.0]], [
			[0.0, {"c": "Aire_K_GS_high_spin_attack", "cam": "lado"}], [1.0, {"fx": "remolino_fuego", "x": "TR_v_volando", "m": "elevar:2", "cam": "orbita"}],
			[3.0, {"fx": "remolino_fuego"}], [5.6, {"fx": "explota", "m": "volar:4", "fl": true, "sk": 2.0, "cam": "lado"}], [6.6, {"x": "TR_v_tendido", "m": "suelo"}]]],
	],
	"tierra": [
		[7.4, [[1.2, 25.0], [2.4, 25.0], [4.2, 45.0]], [
			[0.0, {"c": "TR_e_esfuerzo", "cam": "bajo_c"}], [1.2, {"c": "TR_planta", "fx": "picos_x", "x": "TR_v_impacto", "sk": 1.2, "cam": "lado"}],
			[2.4, {"fx": "picos_x", "x": "TR_v_doblado", "m": "elevar:1"}], [4.2, {"fx": "roca_x", "x": "TR_v_volando", "m": "volar:4", "fl": true, "sk": 2.0}], [5.6, {"x": "TR_v_tendido", "m": "suelo"}]]],
		[8.6, [[2.0, 5.0], [2.6, 5.0], [3.2, 5.0], [3.8, 5.0], [4.4, 5.0], [6.0, 50.0]], [
			[0.0, {"c": "TR_e_esfuerzo", "cam": "cara_c"}], [1.6, {"c": "TR_e_lanza", "fx": "rocas_x", "x": "TR_v_impacto", "cam": "orbita"}], [3.4, {"fx": "rocas_x", "x": "TR_v_doblado"}],
			[6.0, {"fx": "roca_x", "x": "TR_v_tendido", "fl": true, "sk": 2.2, "cam": "lado"}]]],
		[8.0, [[5.8, 120.0]], [
			[0.0, {"c": "TR_planta", "cam": "lado"}], [0.8, {"fx": "prision", "x": "TR_v_sujeto", "cam": "orbita"}], [3.0, {"x": "TR_v_doblado", "sk": 0.6}],
			[5.8, {"fx": "roca_x", "x": "TR_v_rodilla", "fl": true, "sk": 2.4, "cam": "lado"}]]],
		[8.0, [[3.6, 25.0], [4.6, 25.0], [6.0, 90.0]], [
			[0.0, {"c": "TR_planta", "fx": "hundir_x", "x": "TR_v_sujeto", "m": "hundir", "cam": "lado"}], [1.6, {"c": "TR_salto", "m_c": "subir:6", "cam": "cielo"}],
			[3.4, {"c": "TR_e_patada1", "m_c": "caer_x", "fx": "polvo_x"}], [4.4, {"c": "TR_e_patada2", "fx": "polvo_x"}],
			[6.0, {"fx": "roca_x", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.2, "cam": "lado"}]]],
	],
	"aire": [
		[7.4, [[1.4, 15.0], [2.2, 15.0], [3.0, 15.0], [4.6, 60.0]], [
			[0.0, {"c": "Aire_M_CastR", "cam": "lado"}], [1.0, {"fx": "remolino_x", "x": "TR_v_volando", "m": "elevar:5", "cam": "cielo"}], [3.8, {"c": "TR_v_empuja"}],
			[4.6, {"fx": "polvo_x", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.4, "cam": "lado"}]]],
		[7.6, [[1.8, 8.0], [2.6, 8.0], [3.4, 8.0], [5.2, 55.0]], [
			[0.0, {"c": "TR_salto", "m_c": "subir:4", "cam": "cielo"}], [1.2, {"c": "TR_v_empuja", "fx": "viento_x", "x": "TR_v_doblado", "cam": "orbita"}],
			[3.0, {"x": "TR_v_rodilla", "fx": "viento_x"}], [5.0, {"m_c": "caer"}], [5.2, {"fx": "polvo_x", "x": "TR_v_tendido", "fl": true, "sk": 2.2, "cam": "lado"}]]],
		[8.2, [[2.0, 8.0], [2.6, 8.0], [3.2, 8.0], [3.8, 8.0], [4.4, 8.0], [5.0, 8.0], [6.0, 40.0]], [
			[0.0, {"c": "Aire_M_CastR", "fx": "remolino_x", "x": "TR_v_volando", "m": "elevar:3", "cam": "orbita"}], [2.0, {"c": "TR_r_horiz", "fx": "viento_x", "m_c": "junto_x"}],
			[3.0, {"c": "TR_r_desc", "fx": "viento_x"}], [4.0, {"c": "TR_r_ascen", "fx": "viento_x"}], [6.0, {"fx": "polvo_x", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.2, "cam": "lado"}]]],
		[8.6, [[3.2, 10.0], [3.8, 10.0], [4.4, 10.0], [5.0, 10.0], [6.4, 50.0]], [
			[0.0, {"c": "TR_carga2", "cam": "cara_c"}], [1.6, {"c": "TR_e_lanza", "fx": "viento_x", "cam": "cielo"}], [3.0, {"fx": "remolino_x", "x": "TR_v_volando", "m": "elevar:4", "cam": "orbita"}],
			[6.2, {"c": "TR_r_final"}], [6.4, {"fx": "polvo_x", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.6, "cam": "lado"}]]],
	],
	"luz": [
		[7.0, [[1.6, 10.0], [2.4, 10.0], [3.2, 10.0], [4.8, 40.0]], [
			[0.0, {"c": "TR_clavado", "cam": "lado"}], [1.0, {"fx": "espiral_luz", "x": "TR_v_volando", "m": "elevar:2", "cam": "orbita"}],
			[4.8, {"fx": "estallido_luz", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 1.6, "cam": "lado", "cura": 40.0}]]],
		[7.0, [[1.6, 8.0], [2.2, 8.0], [2.8, 8.0], [3.4, 8.0], [4.8, 45.0]], [
			[0.0, {"c": "Aire_M_CastR", "cam": "lado"}], [1.0, {"fx": "cristales", "x": "TR_v_sujeto", "cam": "orbita"}], [3.8, {"c": "TR_r_estoc", "m_c": "junto_x"}],
			[4.8, {"fx": "estallido_luz", "x": "TR_v_rodilla", "fl": true, "sk": 1.8, "cam": "lado"}]]],
		[6.8, [[1.8, 12.0], [2.8, 12.0], [4.6, 40.0]], [
			[0.0, {"c": "TR_p_concentra", "cam": "cara_c"}], [1.4, {"c": "TR_p_abre", "fx": "estallido_luz", "x": "TR_v_mira", "cam": "orbita", "fl": true}],
			[3.6, {"fx": "pilar_x", "x": "TR_v_doblado"}], [4.6, {"fx": "pilar_x", "x": "TR_v_tendido", "m": "suelo", "sk": 1.6, "cam": "lado"}]]],
		[6.6, [[4.0, 90.0]], [
			[0.0, {"c": "TR_carga", "cam": "cara_c"}], [1.6, {"c": "TR_carga2", "fx": "carga_luz", "cam": "lado"}],
			[4.0, {"c": "TR_r_estoc", "fx": "haz_luz", "x": "TR_v_volando", "m": "volar:6", "fl": true, "sk": 2.4}], [5.2, {"x": "TR_v_tendido", "m": "suelo"}]]],
	],
	"oscuridad": [
		[7.2, [[1.8, 8.0], [2.6, 8.0], [3.4, 8.0], [5.0, 50.0]], [
			[0.0, {"c": "TR_p_cruce", "fx": "charco_x", "cam": "lado"}], [1.2, {"fx": "tentaculos_x", "x": "TR_v_sujeto", "m": "hundir", "cam": "orbita"}],
			[5.0, {"fx": "implosion", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.0, "cam": "lado"}]]],
		[8.6, [[3.2, 10.0], [3.8, 10.0], [4.4, 10.0], [5.0, 10.0], [6.4, 50.0]], [
			[0.0, {"c": "TR_p_cruce", "fx": "humo_c", "cam": "cara_c"}], [1.4, {"c": "TR_p_arranque", "m_c": "detras_x", "fx": "humo_x", "cam": "lado"}],
			[2.4, {"c": "TR_f_agarra", "x": "TR_v_sujeto", "cam": "cara_x", "oscuro": true}], [3.0, {"fx": "espadas_sombra", "x": "TR_v_doblado", "cam": "orbita"}],
			[6.4, {"fx": "implosion", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.0, "cam": "lado"}]]],
		[8.2, [[2.2, 9.0], [2.8, 9.0], [3.4, 9.0], [4.0, 9.0], [4.6, 9.0], [6.0, 45.0]], [
			[0.0, {"c": "TR_p_abre2", "fx": "humo_c", "cam": "lado"}], [1.2, {"fx": "tentaculos_x", "x": "TR_v_sujeto", "cam": "orbita"}],
			[2.2, {"fx": "espadas_sombra", "x": "TR_v_impacto"}], [3.4, {"fx": "espadas_sombra", "x": "TR_v_doblado"}],
			[6.0, {"fx": "implosion", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.2, "cam": "lado"}]]],
		[9.8, [[2.4, 6.0], [3.2, 6.0], [4.0, 6.0], [4.8, 6.0], [5.6, 6.0], [7.4, 45.0]], [
			[0.0, {"c": "TR_p_concentra", "fx": "charco_x", "cam": "cara_c"}], [1.4, {"fx": "humo_x", "x": "TR_v_electro", "m": "elevar:1.6", "cam": "orbita"}],
			[2.4, {"x": "TR_v_doblado", "fx": "espadas_sombra"}], [4.0, {"x": "TR_v_lado", "fx": "espadas_sombra"}],
			[7.4, {"fx": "implosion", "x": "TR_v_tendido", "m": "suelo", "fl": true, "sk": 2.4, "cam": "lado"}]]],
	],
}

var C
var H: C2Habs
var U = null


func _init(c) -> void:
	C = c
	H = c.habs


func nombre(el: String, id: String) -> String:
	return H.OPT[el][2][int(id.split(":")[2])].to_upper()


func activo() -> bool:
	return U != null or (H != null and H.get("U") != null)


## lanzar la R: si no conecta, queda expuesto
func ulti(f) -> bool:
	if C.cuenta > 0.0 or f.dead or f.cds["R"] > 0.0 or f.dash != null or C.ocupado(f) or U != null:
		return false
	if f.atk != null:
		return false
	var id: String = f.kit.get("R", "g:2:0")
	var j := int(id.split(":")[2])
	f.ult_prev = f.ult_c
	f.ult_c = 0.0
	f.cds["R"] = CD_R
	f.guard = false
	f.st = "cast"
	f.st_t = 0.8
	f.atk = null
	var L = (C.LK() if C.LK() != null else C.cercano_r(f, 25.0)) if f.jug else C.objetivo_de(f)
	if C.alive(L):
		H.face(f, L.position)
	f.play("Aire_M_CastR", 0.06, 0.95, true)
	if H.has_method("carga_ult"):
		H.carga_ult(f)
	C.evento(nombre(f.el, id), C2Modelo.COL[f.el], 1.1)
	f.armadura = C.t_now + 0.85
	f.ult_win = {"hasta": C.t_now + 2.4, "hit": false}
	C.cam_punch = -9.0 if f.jug else C.cam_punch
	H.later(0.6, func():
		if f.dead or f.st in ["hit", "stun", "aire"]:
			f.ult_win = null
			return
		var fn := "_%s_g_2_%d" % [f.el, j]
		if H.has_method(fn):
			var r = H.call(fn, f)
			if r is bool and r == false:
				f.cds["R"] = 0.6
				C.fijar_ult(f, f.ult_prev)
				f.ult_win = null
			return
		var x = H.tgt(f, RNG[f.el][j])
		if x == null:
			H.whiff(f)
			f.cds["R"] = 0.6
			C.fijar_ult(f, f.ult_prev)
			f.ult_win = null
			return
		if x.dash != null or x.inv > 0.0 or C.t_now - x.ult_esq < 0.6:
			C.tag(x, "ESQUIVÓ LA ULTI")
			if x.jug or f.jug:
				C.evento("¡ESQUIVÓ LA ULTI!", Color.WHITE, 1.0)
			return
		if H.sx_on(x, "ctierra") and f.el in ["aire", "rayo", "tierra"]:
			C.tag(x, "INMUNE", Color("d8c0a0"))
			if x.jug or f.jug:
				C.evento("LA MOLE DE PIEDRA RESISTE LA ULTI", Color("d8c0a0"), 1.2)
			return
		empezar(f, x, j))
	H.later(2.4, func():
		if f.ult_win == null or f.ult_win["hit"] or f.dead:
			f.ult_win = null
			return
		f.ult_win = null
		if f.st in ["idle", "cast"]:
			f.atk = null
			f.st = "cast"
			f.st_t = 0.9
			f.play("Aire_M_Aturdido", 0.1, 0.8, true)
			C.tag(f, "EXPUESTO", Color("ffd24a")))
	return true


func empezar(f, x, j: int) -> void:
	var S: Array = G[f.el][j]
	var red: bool = x.st in ["stun", "broken", "parried"]
	if f.ult_win != null:
		f.ult_win["hit"] = true
	f.inv = 99.0
	f.atk = null
	f.st = "cast"
	f.st_t = 99.0
	x.inv = 0.0
	x.atk = null
	x.guard = false
	x.st = "stun"
	x.st_t = 99.0
	x.dash = null
	H.face(f, x.position)
	H.face(x, f.position)
	var dir: Vector3 = C.flat(x.position - f.position).normalized()
	U = {"C": f, "x": x, "t": 0.0, "dur": S[0], "golpes": S[1].duplicate(true), "fases": S[2].duplicate(true), "red": red, "dir": dir,
		"sd": Vector3(-dir.z, 0, dir.x), "xp": x.position, "cp": f.position, "cam": null, "k": 1.0, "id": "%s:g:2:%d" % [f.el, j], "mx": null, "mc": null}
	C.turno = null
	C.evento(nombre(f.el, "g:2:%d" % j), C2Modelo.COL[f.el], 1.6)


func golpe(d: float) -> void:
	var x = U["x"]
	if not C.alive(x):
		return
	var k: float = BAL_ULT.get(U["id"], 1.0) * (0.7 if U["red"] else 1.0)
	var dd: float = d * KG * 1.6 * Combate2.ULT_DANO * k * (U["C"].k_ab if U.get("C") != null else 1.0)
	x.hp -= dd * x.k_def
	x.t_combate = C.t_now
	C.habs.ult_area(U.get("C"), x, dd)
	C.revisar_muerte(x)


func paso(dt: float) -> void:
	if H.get("U") != null:
		H.paso_ult(dt)
		return
	var f = U["C"]
	var x = U["x"]
	U["t"] += dt
	var t: float = U["t"]
	while not (U["golpes"] as Array).is_empty() and t >= U["golpes"][0][0]:
		var g: Array = U["golpes"].pop_front()
		golpe(g[1])
		C.chispa(x.ctr(), C2Modelo.COL[f.el], 1.0 if g[1] < 20.0 else 2.0)
		if g[1] >= 20.0:
			C.parar(0.12)
	while not (U["fases"] as Array).is_empty() and t >= U["fases"][0][0]:
		_fase(U["fases"].pop_front()[1])
	_mover(dt)
	_camara(dt)
	for y in [f, x]:
		if is_instance_valid(y):
			y.rotation = Vector3(0, y.yaw, 0)
			y.m.avanzar(dt)
	if t >= U["dur"] or not C.alive(x) and t > U["dur"] - 1.0:
		_fin()


func _pose(y, n: String) -> void:
	if n.begins_with("TR_"):
		y.play(n, 0.18, 1.0, true)
	else:
		y.play(n, 0.08, 1.0, true)


func _fase(o: Dictionary) -> void:
	var f = U["C"]
	var x = U["x"]
	if o.has("c"):
		_pose(f, o["c"])
	if o.has("x") and C.alive(x):
		_pose(x, o["x"])
	if o.has("cam"):
		U["cam"] = o["cam"]
		U["cut"] = true
	if o.has("sk"):
		C.shake(o["sk"] * 0.4)
	if o.get("fl", false) and C.hud:
		C.hud.destello()
	if o.get("gris", false) and C.hud:
		C.hud.oscuro(0.3)
	if o.get("oscuro", false) and C.hud:
		C.hud.oscuro(0.8)
	if o.has("cura"):
		H.curar(f, o["cura"])
	if o.has("m"):
		var p: PackedStringArray = str(o["m"]).split(":")
		U["mx"] = {"k": p[0], "v": float(p[1]) if p.size() > 1 else 0.0, "t0": U["t"], "p0": x.position}
	if o.has("m_c"):
		var p2: PackedStringArray = str(o["m_c"]).split(":")
		U["mc"] = {"k": p2[0], "v": float(p2[1]) if p2.size() > 1 else 0.0, "t0": U["t"], "p0": f.position}
	if o.has("fx"):
		_fx(o["fx"])


func _mover(dt: float) -> void:
	var f = U["C"]
	var x = U["x"]
	var dir: Vector3 = U["dir"]
	var M = U["mx"]
	if M != null and C.alive(x):
		var u := clampf((U["t"] - M["t0"]) / 0.9, 0.0, 1.0)
		var p0: Vector3 = M["p0"]
		match M["k"]:
			"elevar":
				x.position = Vector3(p0.x, lerpf(p0.y, M["v"], 1.0 - pow(1.0 - u, 2.0)) + sin(U["t"] * 3.0) * 0.08, p0.z)
			"volar":
				x.position = Vector3(p0.x, 0, p0.z) + dir * (M["v"] * u) + Vector3(0, maxf(0.0, p0.y * (1.0 - u)) + sin(u * PI) * 0.8, 0)
			"suelo":
				x.position.y = lerpf(p0.y, 0.0, u)
			"hundir":
				x.position.y = lerpf(p0.y, -0.7, u)
	var N = U["mc"]
	if N != null:
		var u2 := clampf((U["t"] - N["t0"]) / 0.8, 0.0, 1.0)
		var q0: Vector3 = N["p0"]
		match N["k"]:
			"subir":
				f.position = q0 + Vector3(0, N["v"] * (1.0 - pow(1.0 - u2, 2.0)), 0)
			"caer":
				f.position = Vector3(q0.x, lerpf(q0.y, 0.0, u2 * u2), q0.z)
			"caer_x":
				var tg: Vector3 = C.flat(x.position) - dir * 1.1
				f.position = q0.lerp(Vector3(tg.x, x.position.y + 0.6, tg.z), u2 * u2)
			"junto_x":
				var tg2: Vector3 = C.flat(x.position) - dir * 1.2
				f.position = q0.lerp(Vector3(tg2.x, x.position.y, tg2.z), 1.0 - pow(1.0 - u2, 2.0))
				H.face(f, x.position)
			"detras_x":
				var tg3: Vector3 = C.flat(x.position) + dir * 1.1
				f.position = q0.lerp(tg3, u2)
				if u2 >= 1.0:
					H.face(f, x.position)


func _camara(dt: float) -> void:
	var f = U["C"]
	var x = U["x"]
	var dir: Vector3 = U["dir"]
	var sd: Vector3 = U["sd"]
	var mid: Vector3 = f.position.lerp(x.position, 0.5) + Vector3(0, 1.1, 0)
	var p: Vector3 = mid + sd * 6.0
	var m: Vector3 = mid
	var a: float = U["t"] * 0.5
	match U["cam"]:
		"bajo_c":
			p = f.position + dir * 2.6 + sd * 1.6 + Vector3(0, 0.6, 0)
			m = f.ctr() + Vector3(0, -0.2, 0)
		"cara_c":
			p = f.position + dir * 2.0 + sd * 0.5 + Vector3(0, 1.6, 0)
			m = f.position + Vector3(0, 1.5, 0)
		"cara_x":
			p = x.position - dir * 1.9 + sd * 0.4 + Vector3(0, 1.5, 0)
			m = x.position + Vector3(0, 1.5, 0)
		"x_bajo":
			p = x.position + dir * 2.6 + sd * 2.2 + Vector3(0, 0.6, 0)
			m = x.position + Vector3(0, 0.8, 0)
		"cielo":
			var hi: float = maxf(f.position.y, x.position.y)
			p = mid + sd * 5.0 - dir * 2.0 + Vector3(0, hi * 0.5 + 0.5, 0)
			m = Vector3(mid.x, hi + 1.0, mid.z)
		"orbita":
			p = mid + Vector3(cos(a) * 5.5, 0.8, sin(a) * 5.5)
		_:
			p = mid + sd * 5.5 + Vector3(0, 0.6, 0)
	var cam: Camera3D = C.cam
	if U.get("cut", false):
		cam.global_position = p
		U["cut"] = false
	else:
		cam.global_position = cam.global_position.lerp(p, minf(1.0, dt * 4.0))
	C.cam_mira = m if C.cam_mira == null else C.cam_mira.lerp(m, minf(1.0, dt * 9.0))
	if cam.global_position.distance_to(C.cam_mira) > 0.01:
		cam.look_at(C.cam_mira, Vector3.UP)
	if C.sk > 0.0:
		C.sk = maxf(0.0, C.sk - dt * 1.8)
		cam.global_position += Vector3((randf() - 0.5) * C.sk * 0.5, (randf() - 0.5) * C.sk * 0.5, 0)


func _fin() -> void:
	var f = U["C"]
	var x = U["x"]
	U = null
	f.inv = 0.4
	f.st = "idle"
	f.st_t = 0.0
	f.position.y = maxf(0.0, f.position.y)
	f.m.visible = true
	f.play("Aire_M_Guardia", 0.2)
	if C.alive(x):
		x.inv = 0.0
		x.position.y = maxf(0.0, x.position.y)
		x.st = "idle"
		x.st_t = 0.0
		x.m.visible = true
		H.aturdir(x, 1.6)
	C.cam_mira = null


# ---------------- efectos de las ultis ----------------
func _fx(k: String) -> void:
	var f = U["C"]
	var x = U["x"]
	var xp: Vector3 = x.position
	var cp: Vector3 = f.position
	var dir: Vector3 = U["dir"]
	match k:
		"grietas_c":
			for i in 8:
				var a := i / 8.0 * TAU
				H.v_arco_suelo(cp, Vector3(cos(a), 0, sin(a)), 1.6)
			H.v_polvo(cp, 8)
			H.v_electro(f, 1.2)
		"haz":
			for i in 4:
				H.v_bolt(H.punta(f), H.punto_cuerpo(x), H.RAYO_C, 0.06)
			H.v_electro(x, 2.6)
		"descarga":
			for i in 9:
				H.v_arco_suelo(cp, dir.rotated(Vector3.UP, (i - 4) * 0.12), 4.0 + randf() * 3.0)
			H.v_electro(x, 1.5)
			H.v_luz(x.ctr(), H.RAYO_C, 12.0, 0.8)
		"corte_rayo":
			H.v_bolt(H.punta(f), H.punto_cuerpo(x), H.RAYO_C, 0.08)
			H.v_electro(x, 0.5)
			var vr := VfxRayo.get_for(C)
			if vr:
				vr.trail(f.ctr(), x.ctr(), 0.5)
		"paso_trueno":
			var vr2 := VfxRayo.get_for(C)
			var dst: Vector3 = C.flat(xp + dir * 2.2)
			if vr2:
				vr2.trail(cp + Vector3(0, 1, 0), dst + Vector3(0, 1, 0), 0.8)
			f.position = dst
			H.face(f, xp)
			f.yaw += PI
			H.v_luz(dst + Vector3(0, 1, 0), H.RAYO_C, 12.0, 0.4)
		"electro_x":
			H.v_electro(x, 2.0)
		"rayo_cielo":
			var vr3 := VfxRayo.get_for(C)
			if vr3:
				vr3.sky(C.flat(xp))
				vr3.sky(C.flat(xp) + Vector3(0.6, 0, -0.4))
		"arde_c":
			H.v_burn(f, 2.0)
			H.v_fuego(cp + Vector3(0, 0.6, 0), 0.6)
		"explota":
			H.v_fuego(xp + Vector3(0, 0.5, 0), 1.6)
			H.v_anillo_fuego(C.flat(xp), 5.0)
			H.v_burn(x, 3.0)
		"anillo_x":
			H.v_anillo_fuego(C.flat(xp), 3.5)
			H.v_burn(x, 2.0)
		"remolino_fuego":
			H.v_anillo_fuego(C.flat(xp), 2.5)
			var vf := VfxFuego.get_for(C)
			if vf:
				vf.ground_fire(xp, 2.0, 2.0)
			H.v_remolino(xp, 1.6, 16, 3.0)
		"picos_x":
			for i in 6:
				var a := i / 6.0 * TAU
				H.v_pico(xp + Vector3(cos(a) * 1.2, 0, sin(a) * 1.2), 0.9)
			H.v_polvo(xp, 10, 1.5)
		"roca_x":
			var r = H.v_roca(1.2)
			r.global_position = xp + Vector3(0, 7, 0)
			H.fx_t(0.35, func(u, _dt):
				if is_instance_valid(r):
					r.global_position = xp + Vector3(0, 7.0 * (1.0 - u * u) + 0.6, 0), func():
				if is_instance_valid(r):
					H.trozos(r.global_position, 16, 7.5, 0.22, 1.8)
					r.queue_free()
				H.grietas_suelo(xp, 3.2, 3.0, 10)
				H.v_polvo(xp, 14, 2.0))
		"rocas_x":
			for i in 5:
				H.later(i * 0.18, func():
					var r2 = H.v_roca(0.35 + randf() * 0.2)
					var a0: Vector3 = cp + Vector3(randf_range(-1.5, 1.5), 0.2, randf_range(-1.5, 1.5))
					H.fx_t(0.4, func(u, _dt):
						if is_instance_valid(r2) and C.alive(x):
							r2.global_position = a0.lerp(x.ctr(), u) + Vector3(0, sin(u * PI) * 2.0, 0), func():
						if is_instance_valid(r2):
							H.trozos(r2.global_position, 5, 4.0, 0.1, 1.0)
							r2.queue_free()
						H.v_polvo(xp, 3)))
		"prision":
			for i in 8:
				var a := i / 8.0 * TAU
				H.v_pico(xp + Vector3(cos(a) * 0.9, 0, sin(a) * 0.9), 1.3)
		"hundir_x":
			H.hundir(x, 3.2)
			H.v_polvo(xp, 12, 1.6)
		"polvo_x":
			H.v_polvo(xp, 12, 1.8)
			if f.el == "tierra":
				H.trozos(xp, 8, 5.0, 0.12, 1.2)
			C.shake(0.4)
		"remolino_x":
			H.v_remolino(xp, 1.8, 26, 4.0)
			H.v_polvo(xp, 10, 1.6)
		"viento_x":
			H.v_viento(f.ctr(), (x.ctr() - f.ctr()).normalized(), f.ctr().distance_to(x.ctr()) + 2.0, 24, H.AIRE_C, 0.3)
		"espiral_luz", "cristales":
			for i in 6:
				var a := i / 6.0 * TAU
				var mi := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.02
				cm.bottom_radius = 0.18
				cm.height = 2.4
				mi.mesh = cm
				var mt = H._mat_add(Color("fff3c4"), 0.6)
				mi.material_override = mt
				C.add_child(mi)
				mi.global_position = xp + Vector3(cos(a) * 1.0, 1.2, sin(a) * 1.0)
				H.fx_t(3.0, func(u, _dt):
					if is_instance_valid(mi):
						mi.rotation.y = u * 8.0
						mt.albedo_color.a = 0.6 * (1.0 - u), func():
					if is_instance_valid(mi):
						mi.queue_free())
			H.v_luz(xp + Vector3(0, 1.4, 0), H.LUZ_C, 8.0, 3.0)
		"estallido_luz":
			H.v_luz(xp + Vector3(0, 1.2, 0), Color.WHITE, 16.0, 0.6)
			H.v_viento(xp + Vector3(0, 1, 0), Vector3.UP, 4.0, 20, Color("fff0b0"), 1.0)
		"pilar_x":
			var mi2 := MeshInstance3D.new()
			var cm2 := CylinderMesh.new()
			cm2.top_radius = 1.0
			cm2.bottom_radius = 1.0
			cm2.height = 14.0
			mi2.mesh = cm2
			var mt2 = H._mat_add(Color("fff3c4"), 0.5)
			mi2.material_override = mt2
			C.add_child(mi2)
			mi2.global_position = C.flat(xp) + Vector3(0, 7, 0)
			H.fx_t(0.8, func(u, _dt):
				if is_instance_valid(mi2):
					mt2.albedo_color.a = 0.5 * (1.0 - u), func():
				if is_instance_valid(mi2):
					mi2.queue_free())
			H.v_luz(xp + Vector3(0, 2, 0), H.LUZ_C, 14.0, 0.6)
		"carga_luz":
			H.v_luz(H.punta(f), H.LUZ_C, 10.0, 2.4)
		"haz_luz":
			H.haz(f, H.punta(f), (x.ctr() - H.punta(f)).normalized(), 32.0, 2.4, 0.0, H.LUZ_C)
		"charco_x":
			H.v_humo(xp + Vector3(0, 0.1, 0), Color(0.04, 0.01, 0.07), 12, 1.8)
		"tentaculos_x":
			for i in 6:
				var a := i / 6.0 * TAU
				H.v_tentaculo(xp + Vector3(cos(a) * 1.2, -0.05, sin(a) * 1.2), xp + Vector3(0, 0.6 + randf(), 0), 3.0)
		"humo_c":
			H.v_humo(f.ctr(), Color(0.07, 0.02, 0.12), 14, 1.4)
		"humo_x":
			H.v_humo(x.ctr(), Color(0.07, 0.02, 0.12), 14, 1.4)
		"espadas_sombra":
			for i in 3:
				var a := randf() * TAU
				var from: Vector3 = xp + Vector3(cos(a) * 3.0, 1.2 + randf(), sin(a) * 3.0)
				H.v_cadena(from, x.ctr(), 0.25)
				H.v_humo(from, Color(0.07, 0.02, 0.12), 2, 0.6)
		"implosion":
			H.v_humo(xp + Vector3(0, 0.8, 0), Color(0.07, 0.02, 0.12), 20, 2.4)
			H.v_luz(xp + Vector3(0, 1, 0), Color("7a2aff"), 14.0, 0.6)
