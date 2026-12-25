class_name Adapta
extends RefCounted
## En oleadas el enemigo se adapta a tu elemento:
## desde la 5 trae equipo que resiste tus habilidades, desde la 7 artefactos que protegen a los de alrededor
## (los lleva un portador: si lo matas, se acaba) y desde la 10 forma en el campo segun como peleas.
## Tus golpes con el arma siempre hacen el dano completo.

const DATA := {
	"fuego": {"eq": "CAPAS EMPAPADAS", "art": "TOTEM DE LLUVIA", "col": Color(0.3, 0.6, 1.0)},
	"rayo": {"eq": "ARMADURA SIN METAL", "art": "PARARRAYOS", "col": Color(0.95, 0.55, 0.2)},
	"tierra": {"eq": "BOTAS LIGERAS", "art": "ESTACA DE RAICES", "col": Color(0.4, 0.85, 0.3)},
	"aire": {"eq": "BOTAS DE HIERRO", "art": "ANCLA DE CADENAS", "col": Color(0.5, 0.45, 0.4)},
	"luz": {"eq": "VISORES OSCUROS", "art": "ESTANDARTE DE SOMBRA", "col": Color(0.45, 0.2, 0.6)},
	"oscuridad": {"eq": "AMULETOS DE SAL", "art": "FAROL SAGRADO", "col": Color(1.0, 0.85, 0.4)},
}
const FORM := {
	"muro": {"n": "MURO DE ESCUDOS", "tt": {"guard": 0.9, "aggression": 0.55, "flank": 0.1, "dodge": 0.1}},
	"rodeo": {"n": "RODEO", "tt": {"flank": 1.0, "aggression": 0.9}},
	"caza": {"n": "CAZA DEL LANZADOR", "tt": {"focus": 1.0, "aggression": 1.0, "dodge": 0.5}},
}
const R_EQ := 0.35      # resistencia del equipo a tus habilidades
const R_ART := 0.3      # resistencia extra cerca de un artefacto
const R_MAX := 0.6
const RADIO := 7.0

var G
var el := "fuego"
var p_eq := 0.0
var portadores := 0
var forma := ""
var _port: Array = []


func _init(g) -> void:
	G = g


func activo() -> bool:
	return Game.sel_mode == "oleadas"


## Plan de la oleada; devuelve el texto del aviso ("" si aun no se adaptan)
func nueva(n: int, mi_el: String) -> String:
	el = mi_el if DATA.has(mi_el) else "fuego"
	_port.clear()
	p_eq = 0.0 if n < 5 else minf(0.65, 0.25 + float(n - 5) * 0.04)
	portadores = 0 if n < 7 else (1 if n < 12 else 2)
	forma = ""
	if n >= 10:
		var arma: String = str(G.player.weapon) if G.player else ""
		forma = "caza" if arma in ["arco", "baculo"] else ["muro", "rodeo", "caza"][n % 3]
	if not activo() or n < 5:
		return ""
	var D: Dictionary = DATA[el]
	var partes := [str(D["eq"])]
	if portadores > 0:
		partes.append(str(D["art"]))
	if forma != "":
		partes.append(str(FORM[forma]["n"]))
	return " + ".join(partes)


## Se llama al aparecer cada tropa
func equipar(f) -> void:
	if not activo() or not (f is Fighter) or f.is_boss:
		return
	var D: Dictionary = DATA[el]
	var col: Color = D["col"]
	if portadores > 0:
		portadores -= 1
		f.set_meta("porta", true)
		f.set_meta("eq_el", true)
		_port.append(f)
		_vis_portador(f, col)
	elif randf() < p_eq:
		f.set_meta("eq_el", true)
		_vis_equipo(f, col)
	if forma != "":
		f.TT.merge(FORM[forma]["tt"], true)


## Resistencia de cada enemigo a tus habilidades segun su equipo y los artefactos cercanos
func tick(_dt: float) -> void:
	if not activo():
		return
	var vivos := []
	for p in _port:
		if is_instance_valid(p) and p.alive:
			vivos.append(p)
	_port = vivos
	for f in G.enemies:
		if not is_instance_valid(f) or not (f is Fighter):
			continue
		var r := R_EQ if f.has_meta("eq_el") else 0.0
		for p in _port:
			if p != f and p.global_position.distance_to(f.global_position) < RADIO:
				r += R_ART
				break
		f.set_meta("res_el", minf(R_MAX, r))


func _mat(col: Color, alfa := 1.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(col.r, col.g, col.b, alfa)
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = 1.6
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alfa < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _alto(f) -> float:
	var h := 1.8
	if f.model and is_instance_valid(f.model):
		h = clampf(float(f.model.height), 0.8, 4.0)
	return h


## Equipo: una gema del color del contra elemento sobre la cabeza
func _vis_equipo(f, col: Color) -> void:
	var g := MeshInstance3D.new()
	var pm := PrismMesh.new()
	pm.size = Vector3(0.18, 0.22, 0.06)
	g.mesh = pm
	g.material_override = _mat(col)
	g.rotation_degrees = Vector3(180, 0, 0)
	f.add_child(g)
	g.position = Vector3(0, _alto(f) + 0.35, 0)
	g.name = "AdaptaGema"


## Portador: lleva el artefacto en alto en la espalda y un aro en el suelo marca su zona
func _vis_portador(f, col: Color) -> void:
	var h := _alto(f)
	var raiz := Node3D.new()
	raiz.name = "AdaptaArtefacto"
	if f.model and is_instance_valid(f.model):
		f.model.add_child(raiz)
	else:
		f.add_child(raiz)
	raiz.position = Vector3(0, 0, -0.32 * h / 1.8)
	var palo := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.035
	cm.bottom_radius = 0.045
	cm.height = h * 1.45
	palo.mesh = cm
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.32, 0.22, 0.14)
	palo.material_override = pmat
	raiz.add_child(palo)
	palo.position = Vector3(0, h * 0.72, 0)
	var orbe := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.16
	sm.height = 0.32
	orbe.mesh = sm
	orbe.material_override = _mat(col)
	raiz.add_child(orbe)
	orbe.position = Vector3(0, h * 1.48, 0)
	var luz := OmniLight3D.new()
	luz.light_color = col
	luz.light_energy = 1.4
	luz.omni_range = 3.0
	orbe.add_child(luz)
	var aro := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = RADIO - 0.3
	tm.outer_radius = RADIO
	tm.rings = 64
	aro.mesh = tm
	aro.material_override = _mat(col, 0.6)
	f.add_child(aro)
	aro.position = Vector3(0, 0.04, 0)
	aro.name = "AdaptaAro"
	_vis_equipo(f, col)
