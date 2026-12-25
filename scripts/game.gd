extends Node
## Datos globales del juego: elementos, armas, configuracion y controles.
## Equivale a las constantes EL, WP, CFG y KB_DEF de la version web.

const EL := {
	"rayo": {"n": "Rayo", "c": Color("6fd3ff"), "ab": ["Cadena", "Destello", "Tormenta"]},
	"fuego": {"n": "Fuego", "c": Color("ff7a3a"), "ab": ["Bola ignea", "Anillo", "Meteoro"]},
	"tierra": {"n": "Tierra", "c": Color("d8a460"), "ab": ["Picos", "Coraza", "Terremoto"]},
	"aire": {"n": "Aire", "c": Color("9ff5dc"), "ab": ["Cuchilla", "Tornado", "Huracan"]},
	"luz": {"n": "Luz", "c": Color("ffe27a"), "ab": ["Lanza solar", "Bendicion", "Juicio"]},
	"oscuridad": {"n": "Oscuridad", "c": Color("a970ff"), "ab": ["Orbe", "Paso sombrio", "Vacio"]},
	"magia": {"n": "Magia", "c": Color("ff6ad9"), "ab": ["Misiles", "Runa", "Nova"]},
}
const EL_ORDER := ["rayo", "fuego", "tierra", "aire", "luz", "oscuridad"]
const WP_ORDER := ["espada", "lanza", "martillo", "dagas", "arco"]
const WP_NAMES := {"espada": "Espada", "lanza": "Lanza", "martillo": "Martillo", "dagas": "Dagas", "arco": "Arco", "baculo": "Baculo"}
const MAPS := {"santuario": "Santuario", "elfo": "Bosque Elfico", "camelot": "Camelot"}
const MODES := {
	"oleadas": "Oleadas",
	"duelo": "Duelos",
	"jefes": "Jefes",
	"justa": "Justa",
	"asedio": "Asedio",
	"entreno": "Entrenamiento",
}

## Teclas por defecto (mismos valores que KB_DEF en la web).
const KB_DEF := {
	"up": KEY_W, "down": KEY_S, "left": KEY_A, "right": KEY_D,
	"jump": KEY_SPACE, "dash": KEY_SHIFT,
	"e": KEY_E, "f": KEY_F, "r": KEY_R, "c": KEY_C, "q": KEY_Q,
}

const CFG_PATH := "user://elementa_cfg.json"

var cfg := {
	"sens": 1.0,
	"inv": 0,
	"vol": 1.0,
	"sh": 1,
	"k": {},
}

var sel_el := "luz"

## Barajas: pilares de cartas (CARDS de la web). Formato: [id, nombre, texto, valor por nivel].
const PIL := ["mov", "atk", "def", "ctl", "el"]
const PIL_N := ["MOVIMIENTO", "ATAQUE", "DEFENSA", "CONTROL", "ELEMENTO"]
const CARDS := {
	"mov": [["prop", "Propulsión", "−%s%% recarga de dash", 8], ["zan", "Zancada", "+%s%% velocidad", 2], ["alie", "Aliento", "+%s%% regeneración de estamina", 8], ["impu", "Impulso", "−%s%% estamina en dash, sprint y vuelo", 6]],
	"atk": [["filo", "Filo", "+%s%% daño del arma", 2], ["imp", "Ímpetu", "+%s%% daño de habilidades", 3], ["rem", "Remate", "+%s%% daño a rivales bajo 40%% de vida", 5], ["romp", "Rompeguardias", "+%s%% desgaste de guardia", 7]],
	"def": [["tem", "Temple", "−%s%% daño recibido", 2], ["tza", "Templanza", "+%s%% recuperación de guardia", 8], ["refl", "Reflejo", "+%s%% ventana de bloqueo perfecto", 10], ["aplo", "Aplomo", "−%s%% tiempo con guardia rota", 10]],
	"ctl": [["rec", "Recarga", "−%s%% recarga de habilidad 1", 5], ["conc", "Concentración", "−%s%% recarga de habilidad 2", 5], ["vol", "Voluntad", "+%s%% carga de definitiva", 6], ["ten", "Tenacidad", "−%s%% duración de control recibido", 6]],
}
const CARDS_EL := {
	"rayo": [["clarga", "Carga larga", "+%s s de carga", 0.5], ["elec", "Electrocución", "+%s s de aturdimiento por golpe cargado", 0.06], ["spr", "Sprint eléctrico", "invulnerable al esprintar con carga (%s s)", 0.5], ["chisp", "Chispazo", "descarga de %s al activar la carga", 8]],
	"fuego": [["brasa", "Brasa profunda", "+%s s de quemadura", 0.5], ["tercer", "Tercer estallido", "el 3er golpe cargado explota (%s)", 6], ["metal", "Metal ardiente", "+%s%% desgaste de guardia con carga", 8], ["escal", "Escudo de calor", "quema proyectiles %s s al activar", 0.6]],
	"tierra": [["cost", "Costra", "−%s%% daño recibido tras golpe cargado", 3], ["pies", "Pies de piedra", "inamovible con carga, +%s s", 0.2], ["dens", "Densidad", "+%s%% daño con carga", 3], ["esq", "Esquirlas", "golpe cargado daña cerca (%s)", 4]],
	"aire": [["filoE", "Filo extendido", "+%s m de alcance con carga", 0.15], ["ritmo", "Ritmo", "+%s%% velocidad de ataque con carga", 3], ["doble", "Corte doble", "segundo corte de %s%%", 10], ["pulm", "Pulmones", "+%s%% regeneración de estamina con carga", 20]],
	"luz": [["desl", "Deslumbrar", "golpe cargado ciega %s s", 0.2], ["lint", "Luz intensa", "+%s%% daño con carga", 3], ["aura", "Aura", "−%s%% daño recibido con carga", 3], ["fogo", "Fogonazo", "bloquear con carga ciega %s s", 0.25]],
	"oscuridad": [["vlento", "Veneno lento", "+%s s de veneno", 0.5], ["lastre", "Lastre", "golpe cargado ralentiza %s s", 0.4], ["vprof", "Veneno profundo", "+%s%% daño extra de veneno", 4], ["entu", "Entumecer", "−%s%% velocidad de ataque del rival", 5]],
}
const DK_EL := {"rayo": ["chisp", "spr", "elec"], "fuego": ["tercer", "escal", "metal"], "tierra": ["esq", "cost", "pies"], "aire": ["doble", "pulm", "filoE"], "luz": ["lint", "aura", "desl"], "oscuridad": ["vprof", "entu", "lastre"]}


static func card_text(c: Array, lv: int) -> String:
	var v: float = float(c[3]) * lv
	var vs := str(int(v)) if absf(v - round(v)) < 0.001 else ("%.2f" % v).rstrip("0").replace(".", ",")
	return str(c[2]) % vs


func cards_of(pi: String, el: String) -> Array:
	return CARDS_EL.get(el, []) if pi == "el" else CARDS[pi]


## Personalizacion de un elemento: 6 barajas (3 predefinidas) y la activa.
func cust_of(el: String) -> Dictionary:
	if not cfg.has("cu") or not (cfg["cu"] is Dictionary):
		cfg["cu"] = {}
	var cu: Dictionary = cfg["cu"]
	if not cu.has(el) or not (cu[el] is Dictionary) or not cu[el].has("decks"):
		var D := []
		var dk := 0
		for i in AbKit.PRESETS.size():
			var P: Array = AbKit.PRESETS[i]
			var cards: Dictionary = (P[2] as Dictionary).duplicate(true)
			cards["el"] = [DK_EL[el][i], 5]
			D.append({"n": P[0], "ab": [AbKit.pick_ab(el, 0, P[1][0]), AbKit.pick_ab(el, 1, P[1][1]), AbKit.pick_ab(el, 2, P[1][2])], "cards": cards, "pre": true})
		for i in [4, 5, 6]:
			D.append({"n": "BARAJA %d" % i, "ab": [0, 0, 0], "cards": {}, "e": true})
		cu[el] = {"decks": D, "dk": dk}
	var C: Dictionary = cu[el]
	C["dk"] = clampi(int(C["dk"]), 0, 5)
	return C


func deck_of(el: String) -> Dictionary:
	var C := cust_of(el)
	return C["decks"][int(C["dk"])]


## Nivel de una carta en la baraja activa (solo el jugador lleva cartas).
func card_lv(x, id: String) -> int:
	if not (x is Player):
		return 0
	var cards: Dictionary = deck_of(x.el).get("cards", {})
	for k in cards:
		var c: Array = cards[k]
		if c.size() >= 2 and str(c[0]) == id:
			return int(c[1])
	return 0


func deck_pts(D: Dictionary) -> int:
	var n := 0
	for k in D.get("cards", {}):
		n += int(D["cards"][k][1])
	return n
var sel_wp := "espada"
var sel_mode := "oleadas"
var sel_map := "santuario"
## Radio del escenario (ARENA_R de la web): todos quedan dentro
var arena_r := 29.5
var sel_fac := "horda"
var autotest := false
var shots_dir := ""
var shots_part2 := false
var shots_siege := false
var adapta_dir := ""  # prueba: graba una oleada 12 con la adaptacion


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	autotest = "--autotest" in args
	shots_part2 = "--part2" in args
	shots_siege = "--siege" in args
	var ia := args.find("--adapta")
	if ia >= 0 and ia + 1 < args.size():
		adapta_dir = args[ia + 1]
	var i := args.find("--shots")
	if i >= 0 and i + 1 < args.size():
		shots_dir = args[i + 1]
	load_cfg()
	apply_inputs()


## Aplica las opciones graficas (sombras) a la escena actual.
func apply_graphics() -> void:
	var on := int(cfg.get("sh", 1)) == 1
	for n in get_tree().get_nodes_in_group("sun"):
		(n as DirectionalLight3D).shadow_enabled = on
	var gq := int(cfg.get("gq", 2))
	var vp := get_tree().root
	vp.scaling_3d_scale = [0.6, 0.8, 1.0, 1.0][gq]
	vp.msaa_3d = Viewport.MSAA_4X if gq == 3 else Viewport.MSAA_DISABLED
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if gq >= 1 else Viewport.SCREEN_SPACE_AA_DISABLED


## Multiplicador de particulas (POCAS, MEDIAS, TODAS).
func pt_k() -> float:
	return [0.25, 0.5, 1.0][int(cfg.get("pt", 2))]


## Cantidad de tropas en el asedio (BAJA, MEDIA, ALTA, EPICA).
func tr_k() -> float:
	return [0.35, 0.5, 0.75, 1.0][int(cfg.get("tr", 1))]


func el_color(el: String) -> Color:
	return (EL.get(el, EL["luz"]) as Dictionary)["c"]


func load_cfg() -> void:
	if FileAccess.file_exists(CFG_PATH):
		var f := FileAccess.open(CFG_PATH, FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				for k in d.keys():
					cfg[k] = d[k]
				sel_el = str(d.get("sel_el", sel_el))
				sel_wp = str(d.get("sel_wp", sel_wp))
				sel_mode = str(d.get("sel_mode", sel_mode))
				sel_map = str(d.get("sel_map", sel_map))
				sel_fac = str(d.get("sel_fac", sel_fac))
	if not EL_ORDER.has(sel_el):
		sel_el = "luz"
	if not WP_ORDER.has(sel_wp):
		sel_wp = "espada"
	if not MAPS.has(sel_map):
		sel_map = "santuario"
	if not MODES.has(sel_mode):
		sel_mode = "oleadas"


## Elemento y arma guardados por modo de juego (selSave y selLoad de la web)
const SEL_MODES := ["oleadas", "duelos", "jefes", "entreno", "asedio", "justa", "cust"]


func sel_save(m: String) -> void:
	if not m in SEL_MODES:
		return
	if not cfg.has("selM") or not (cfg["selM"] is Dictionary):
		cfg["selM"] = {}
	cfg["selM"][m] = {"el": sel_el, "wp": sel_wp}
	save_cfg()


## Devuelve true si cambio el elemento
func sel_load(m: String) -> bool:
	var S: Dictionary = {"el": "rayo", "wp": "espada"}
	if cfg.has("selM") and cfg["selM"] is Dictionary and (cfg["selM"] as Dictionary).has(m):
		S = cfg["selM"][m]
	var e := str(S.get("el", "rayo"))
	if not EL_ORDER.has(e):
		e = "rayo"
	var w := str(S.get("wp", "espada"))
	if not WP_ORDER.has(w):
		w = "espada"
	if w == "baculo" and e != "magia":
		w = "espada"
	var ch := e != sel_el
	sel_el = e
	sel_wp = w
	return ch


func save_cfg() -> void:
	var d := cfg.duplicate(true)
	d["sel_el"] = sel_el
	d["sel_wp"] = sel_wp
	d["sel_mode"] = sel_mode
	d["sel_map"] = sel_map
	d["sel_fac"] = sel_fac
	var f := FileAccess.open(CFG_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))


func key_for(action: String) -> int:
	var k: Dictionary = cfg.get("k", {})
	if k.has(action):
		return int(k[action])
	return int(KB_DEF[action])


func apply_inputs() -> void:
	for a in KB_DEF.keys():
		var act := "k_" + str(a)
		if InputMap.has_action(act):
			InputMap.erase_action(act)
		InputMap.add_action(act)
		var ev := InputEventKey.new()
		ev.physical_keycode = key_for(a)
		InputMap.action_add_event(act, ev)
	_mouse_action("m_atk", MOUSE_BUTTON_LEFT)
	_mouse_action("m_blk", MOUSE_BUTTON_RIGHT)
	_key_action("ui_pause", KEY_ESCAPE)


func _mouse_action(act: String, btn: MouseButton) -> void:
	if InputMap.has_action(act):
		InputMap.erase_action(act)
	InputMap.add_action(act)
	var ev := InputEventMouseButton.new()
	ev.button_index = btn
	InputMap.action_add_event(act, ev)


func _key_action(act: String, key: Key) -> void:
	if InputMap.has_action(act):
		InputMap.erase_action(act)
	InputMap.add_action(act)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(act, ev)
