class_name Factions
extends RefCounted
## Facciones de las oleadas (FAC de la web).

const FAC := {
	"camelot": {"n": "EJERCITO DE CAMELOT", "u": {
		"soldado": {"mk": "soldado", "el": "luz", "els": [], "wp": ["espada", "lanza"], "hp": 380.0, "r": "tropa", "sc": 1, "n": ""},
		"arquero": {"mk": "soldado", "el": "luz", "els": [], "wp": ["arco"], "hp": 280.0, "r": "arquero", "sc": 1, "n": ""},
		"elemental": {"mk": "soldado", "el": "rayo", "els": ["luz", "fuego", "tierra", "rayo"], "wp": ["espada", "lanza", "martillo"], "hp": 420.0, "r": "apoyo", "sc": 1.03, "n": ""},
		"caballero": {"mk": "soldado", "el": "rayo", "els": [], "wp": ["martillo", "espada"], "hp": 640.0, "r": "elite", "sc": 1.08, "n": ""},
		"jefe": {"mk": "soldado", "el": "luz", "els": [], "wp": ["espada"], "hp": 2700.0, "r": "jefe", "sc": 1.3, "n": "CAMPEON DEL REY"},
		"jefe2": {"mk": "soldado", "el": "rayo", "els": [], "wp": ["lanza"], "hp": 2500.0, "r": "jefe", "sc": 1.28, "n": "CABALLERO LANCERO"},
	}},
	"enanos": {"n": "EJERCITO ENANO", "u": {
		"guerrero": {"mk": "enano", "el": "tierra", "els": [], "wp": ["hacha", "hacha", "martillo"], "hp": 440.0, "r": "tropa", "sc": 0.8, "n": ""},
		"ballestero": {"mk": "enanob", "el": "tierra", "els": [], "wp": ["arco"], "hp": 300.0, "r": "arquero", "sc": 0.8, "n": ""},
		"rompescudos": {"mk": "enano", "el": "fuego", "els": [], "wp": ["martillo"], "hp": 720.0, "r": "elite", "sc": 0.84, "n": ""},
		"runico": {"mk": "enanob", "el": "tierra", "els": [], "wp": ["lanza"], "hp": 360.0, "r": "apoyo", "sc": 0.8, "n": ""},
		"jefe": {"mk": "enano", "el": "fuego", "els": [], "wp": ["martillo"], "hp": 3000.0, "r": "jefe", "sc": 1.05, "n": "SENOR DE LA FORJA"},
		"jefe2": {"mk": "enano", "el": "tierra", "els": [], "wp": ["martillo"], "hp": 2800.0, "r": "jefe", "sc": 1.02, "n": "EL ROMPESCUDOS"},
	}},
	"elfos_sol": {"n": "ELFOS SOLARES", "u": {
		"danzante": {"mk": "elfosol", "el": "luz", "els": [], "wp": ["espada", "dagas"], "hp": 320.0, "r": "tropa", "sc": 1.03, "n": ""},
		"arquero": {"mk": "elfosol", "el": "luz", "els": [], "wp": ["arco"], "hp": 260.0, "r": "arquero", "sc": 1.03, "n": ""},
		"sacerdote": {"mk": "elfosol", "el": "luz", "els": [], "wp": ["lanza"], "hp": 340.0, "r": "apoyo", "sc": 1, "n": ""},
		"jefe": {"mk": "elfosol", "el": "luz", "els": [], "wp": ["lanza"], "hp": 2400.0, "r": "jefe", "sc": 1.3, "n": "SACERDOTISA SOLAR"},
		"jefe2": {"mk": "elfosol", "el": "luz", "els": [], "wp": ["espada"], "hp": 2500.0, "r": "jefe", "sc": 1.25, "n": "MAESTRO DE ESPADAS"},
	}},
	"elfos_osc": {"n": "ELFOS OSCUROS", "u": {
		"cuchilla": {"mk": "elfoosc", "el": "oscuridad", "els": [], "wp": ["dagas", "espada"], "hp": 300.0, "r": "tropa", "sc": 1.03, "n": ""},
		"arquero": {"mk": "elfoosc", "el": "oscuridad", "els": [], "wp": ["arco"], "hp": 260.0, "r": "arquero", "sc": 1.03, "n": ""},
		"hechicera": {"mk": "elfoosc", "el": "oscuridad", "els": [], "wp": ["dagas"], "hp": 320.0, "r": "apoyo", "sc": 1, "n": ""},
		"jefe": {"mk": "elfoosc", "el": "oscuridad", "els": [], "wp": ["dagas"], "hp": 2300.0, "r": "jefe", "sc": 1.25, "n": "LA ASESINA"},
		"jefe2": {"mk": "elfoosc", "el": "oscuridad", "els": [], "wp": ["espada"], "hp": 2400.0, "r": "jefe", "sc": 1.3, "n": "BRUJO DE LAS SOMBRAS"},
	}},
	"bandidos": {"n": "BANDIDOS", "u": {
		"bandido": {"mk": "bandido", "el": "fuego", "els": [], "wp": ["espada", "hacha", "hacha", "dagas", "lanza"], "hp": 300.0, "r": "tropa", "sc": 1, "n": ""},
		"arquero": {"mk": "bandido", "el": "tierra", "els": [], "wp": ["arco"], "hp": 240.0, "r": "arquero", "sc": 1, "n": ""},
		"asesino": {"mk": "asesino", "el": "oscuridad", "els": [], "wp": ["dagas"], "hp": 280.0, "r": "apoyo", "sc": 1, "n": ""},
		"maton": {"mk": "bandido", "el": "tierra", "els": [], "wp": ["martillo"], "hp": 600.0, "r": "elite", "sc": 1.15, "n": ""},
		"jefe": {"mk": "bandido", "el": "fuego", "els": [], "wp": ["hacha"], "hp": 2400.0, "r": "jefe", "sc": 1.3, "n": "EL VERDUGO"},
		"jefe2": {"mk": "bandido", "el": "tierra", "els": [], "wp": ["espada"], "hp": 2100.0, "r": "jefe", "sc": 1.15, "n": "EL CABECILLA"},
	}},
	"horda": {"n": "LA HORDA", "u": {
		"goblin": {"mk": "goblin", "el": "rayo", "els": [], "wp": ["dagas", "lanza", "espada"], "hp": 170.0, "r": "tropa", "sc": 0.68, "n": ""},
		"arquero": {"mk": "goblin", "el": "rayo", "els": [], "wp": ["arco"], "hp": 150.0, "r": "arquero", "sc": 0.68, "n": "GOBLIN ARQUERO"},
		"orco": {"mk": "orco", "el": "fuego", "els": [], "wp": ["espada", "hacha", "hacha", "martillo"], "hp": 500.0, "r": "tropa", "sc": 1.12, "n": ""},
		"chaman": {"mk": "chaman_horda", "el": "magia", "els": [], "wp": ["baculo"], "hp": 330.0, "r": "apoyo", "sc": 0.95, "n": ""},
		"ogro": {"mk": "ogro", "el": "tierra", "els": [], "wp": ["martillo"], "hp": 1300.0, "r": "elite", "sc": 1.6, "n": ""},
		"jefe": {"mk": "orco_caudillo", "el": "fuego", "els": [], "wp": ["martillo"], "hp": 8000.0, "r": "jefe", "sc": 1.45, "n": "CAUDILLO ORCO"},
		"jefe2": {"mk": "orco_domador", "el": "tierra", "els": [], "wp": ["espada"], "hp": 5000.0, "r": "jefe", "sc": 1.35, "n": "EL DOMADOR"},
	}},
	"demonios": {"n": "LEGION INFERNAL", "u": {
		"diablillo": {"mk": "diablillo", "el": "rayo", "els": [], "wp": ["dagas"], "hp": 200.0, "r": "tropa", "sc": 0.75, "n": ""},
		"demonio": {"mk": "demonio", "el": "fuego", "els": [], "wp": ["espada", "lanza"], "hp": 460.0, "r": "tropa", "sc": 1.1, "n": ""},
		"brujo": {"mk": "demonio", "el": "oscuridad", "els": [], "wp": ["dagas"], "hp": 330.0, "r": "apoyo", "sc": 1, "n": ""},
		"jefe": {"mk": "demonio", "el": "oscuridad", "els": [], "wp": ["martillo"], "hp": 5200.0, "r": "jefe", "sc": 1.95, "n": "SENOR DEL ABISMO"},
		"jefe2": {"mk": "demonio", "el": "oscuridad", "els": [], "wp": ["espada"], "hp": 2800.0, "r": "jefe", "sc": 1.3, "n": "EL ACECHADOR"},
	}},
}

## Legiones con modelo propio (RACE_OWN de la web). La horda saca sus
## goblins, orcos, ogros y arqueros de aqui (alias).
const LEG := {
	"l_orc": {
		"guerrero": {"mk": "orco_guerrero", "el": "fuego", "els": [], "wp": ["espada"], "hp": 500.0, "r": "tropa", "sc": 1.12, "n": ""},
		"hachero": {"mk": "orco_hachero", "el": "fuego", "els": [], "wp": ["hacha"], "hp": 500.0, "r": "tropa", "sc": 1.16, "n": ""},
		"lancero": {"mk": "orco_lancero", "el": "fuego", "els": [], "wp": ["lanza"], "hp": 460.0, "r": "tropa", "sc": 1.1, "n": ""},
		"arquero": {"mk": "orco_arquero", "el": "fuego", "els": [], "wp": ["arco"], "hp": 380.0, "r": "arquero", "sc": 1.06, "n": ""},
		"rompe": {"mk": "orco_rompe", "el": "fuego", "els": [], "wp": ["martillo"], "hp": 720.0, "r": "elite", "sc": 1.22, "n": ""},
		"pesado": {"mk": "orco_pesado", "el": "fuego", "els": [], "wp": ["hacha"], "hp": 820.0, "r": "elite", "sc": 1.26, "n": ""},
	},
	"l_due": {
		"infanteria": {"mk": "duende_infanteria", "el": "rayo", "els": [], "wp": ["espada"], "hp": 190.0, "r": "tropa", "sc": 0.68, "n": ""},
		"lancero": {"mk": "duende_lancero", "el": "rayo", "els": [], "wp": ["lanza"], "hp": 180.0, "r": "tropa", "sc": 0.68, "n": ""},
		"arquero": {"mk": "duende_arquero", "el": "rayo", "els": [], "wp": ["arco"], "hp": 150.0, "r": "arquero", "sc": 0.68, "n": ""},
		"hostigador": {"mk": "duende_hostigador", "el": "rayo", "els": [], "wp": ["dagas"], "hp": 160.0, "r": "tropa", "sc": 0.64, "n": ""},
	},
	"l_ogr": {
		"guerrero": {"mk": "ogro_guerrero", "el": "tierra", "els": [], "wp": ["martillo"], "hp": 1300.0, "r": "elite", "sc": 1.6, "n": ""},
		"lanzador": {"mk": "ogro_lanzador", "el": "tierra", "els": [], "wp": ["martillo"], "hp": 1200.0, "r": "elite", "sc": 1.6, "n": ""},
		"rompescudos": {"mk": "ogro_rompescudos", "el": "tierra", "els": [], "wp": ["martillo"], "hp": 1400.0, "r": "elite", "sc": 1.65, "n": ""},
	},
}
## alias de la web: [lista de unidades, {indice: oleada minima}]
const ALIAS := {
	"horda.goblin": [["l_due.infanteria", "l_due.lancero", "l_due.hostigador"], {}],
	"horda.orco": [["l_orc.guerrero", "l_orc.hachero", "l_orc.lancero", "l_orc.rompe"], {3: 6}],
	"horda.ogro": [["l_ogr.guerrero", "l_ogr.rompescudos", "l_ogr.lanzador"], {2: 6}],
	"horda.arquero": [["l_due.arquero", "l_due.arquero", "l_orc.arquero"], {}],
}


## Unidad real que sale al campo (spawnTroop de la web con alias)
static func troop(key: String, wave: int) -> Dictionary:
	var vi := -1
	if "~" in key:
		vi = int(key.split("~")[1])
		key = key.split("~")[0]
	var U: Dictionary = unit(key).duplicate()
	U["uk"] = key
	if not ALIAS.has(key):
		return U
	var L: Array = ALIAS[key][0]
	var AW: Dictionary = ALIAS[key][1]
	var ok := []
	for j in L.size():
		if not AW.has(j) or (Game.sel_mode == "oleadas" and wave >= int(AW[j])):
			ok.append(j)
	if vi < 0 or vi >= L.size():
		vi = ok[randi() % ok.size()]
	var p := str(L[vi]).split(".")
	var A: Dictionary = (LEG[p[0]][p[1]] as Dictionary).duplicate()
	if not AW.has(vi):
		A["hp"] = U["hp"]
		A["r"] = U["r"]
	if str(U["n"]) != "":
		A["n"] = U["n"]
	A["uk"] = key + "~" + str(vi)
	return A


const FAC_MAP := {"horda": "bastion", "camelot": "camelot", "enanos": "santuario", "elfos_sol": "elfo", "elfos_osc": "elfo", "bandidos": "camelot", "demonios": "camelot"}
const SHORT := {"horda": "Horda", "camelot": "Camelot", "enanos": "Enanos", "elfos_sol": "Elfos sol", "elfos_osc": "Elfos osc", "bandidos": "Bandidos", "demonios": "Demonios"}
const ORDER := ["horda", "camelot", "enanos", "elfos_sol", "elfos_osc", "bandidos", "demonios"]


static func pick_u(fk: String, r: String) -> String:
	var F: Dictionary = FAC[fk]["u"]
	var L := []
	for k in F:
		if F[k]["r"] == r:
			L.append(k)
	return (fk + "." + str(L[randi() % L.size()])) if L.size() > 0 else ""


## Arma el grupo de una oleada (squad de la web).
static func squad(fk: String, n: int, w: int) -> Array:
	var ne := mini(4, (w - 1) / 4) if w >= 4 else 0
	var na := mini(3, (w - 17) / 3) if w > 20 else 0
	var nb := mini(3 if w > 20 else 2, maxi(1, int(n * (0.15 if w > 20 else 0.1)))) if w > 10 else 0
	var L := []
	for i in n:
		var r := "tropa"
		if i < ne:
			r = "elite"
		elif i < ne + na:
			r = "apoyo"
		elif i < ne + na + nb:
			r = "arquero"
		var k := pick_u(fk, r)
		if k == "":
			k = pick_u(fk, "tropa")
		L.append(k)
	L.shuffle()
	for i in L.size():
		if unit(L[i])["r"] == "tropa":
			var t = L[0]
			L[0] = L[i]
			L[i] = t
			break
	return L


static func unit(key: String) -> Dictionary:
	var p := key.split(".")
	return FAC[p[0]]["u"][p[1]]


static func plan(fk: String, n: int) -> Dictionary:
	var F: Dictionary = FAC[fk]
	var i := (n - 1) % 10
	var cyc := (n - 1) / 10
	var cnt := mini(20, 2 + n + n / 2)
	if i == 9:
		var bu := "jefe2" if cyc % 2 == 0 and F["u"].has("jefe2") else "jefe"
		var q := [fk + "." + bu]
		if not (fk == "horda" and bu == "jefe2"):
			q.append_array(squad(fk, mini(8, 3 + cyc * 2), n))
		return {"t": "JEFE", "s": F["u"][bu]["n"], "q": q, "cap": 7, "boss": true}
	if i == 4 or i == 8:
		return {"t": "OLEADA %d" % n, "s": "ASALTO  " + str(F["n"]), "q": squad(fk, mini(22, cnt + 3), n), "cap": 8}
	return {"t": "OLEADA %d" % n, "s": F["n"], "q": squad(fk, cnt, n), "cap": 6}
