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
var sel_wp := "espada"
var sel_mode := "oleadas"
var sel_map := "santuario"
var sel_fac := "horda"
var autotest := false
var shots_dir := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var args := OS.get_cmdline_user_args()
	autotest = "--autotest" in args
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
