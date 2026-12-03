extends CanvasLayer
## Actualizador automatico: al abrir el juego revisa si hay una version nueva
## en GitHub, la descarga mostrando el progreso y reinicia el juego ya
## actualizado. Solo funciona en el .exe exportado para Windows.

const BASE := "https://github.com/insighterscreative-lang/elemental-front-godot/releases/download/ultima/"

var _http: HTTPRequest
var _dl: HTTPRequest
var _exe := ""
var _new := ""
var _old := ""
var _bar: ProgressBar
var _st: Label
var _pc: Label
var _root: Control
var _t := 0.0


func _ready() -> void:
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.has_feature("windows") or not OS.has_feature("template"):
		return
	if BuildVer.SHA == "dev":
		return
	_exe = OS.get_executable_path()
	_new = _exe + ".nuevo"
	_old = _exe + ".anterior"
	# Limpia lo que haya quedado de la actualizacion anterior
	for p in [_old, _new]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	_http = HTTPRequest.new()
	_http.timeout = 8.0
	add_child(_http)
	_http.request_completed.connect(_on_version)
	if _http.request(BASE + "version.txt") != OK:
		_http.queue_free()


func _on_version(res: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	_http.queue_free()
	if res != HTTPRequest.RESULT_SUCCESS or code != 200:
		return
	var remota := body.get_string_from_utf8().strip_edges()
	if remota.length() < 7 or remota == BuildVer.SHA:
		return
	_start_download()


func _start_download() -> void:
	_build_ui()
	get_tree().paused = true
	_dl = HTTPRequest.new()
	_dl.download_file = _new
	_dl.download_chunk_size = 262144
	add_child(_dl)
	_dl.request_completed.connect(_on_exe)
	if _dl.request(BASE + "ElementalFront.exe") != OK:
		_fail()


func _process(dt: float) -> void:
	if _dl == null or not is_instance_valid(_dl):
		return
	_t += dt
	var tot := _dl.get_body_size()
	var got := _dl.get_downloaded_bytes()
	if tot > 0:
		var r := clampf(float(got) / float(tot), 0.0, 1.0)
		_bar.value = r * 100.0
		_pc.text = "Descargando contenido (%d %%)   %.0f de %.0f MB" % [int(r * 100.0), got / 1048576.0, tot / 1048576.0]
	else:
		_pc.text = "Conectando..."


func _on_exe(res: int, code: int, _h: PackedStringArray, _b: PackedByteArray) -> void:
	_dl.queue_free()
	_dl = null
	if res != HTTPRequest.RESULT_SUCCESS or code != 200:
		_fail()
		return
	var f := FileAccess.open(_new, FileAccess.READ)
	if f == null or f.get_length() < 1048576:
		_fail()
		return
	f.close()
	_st.text = "INSTALANDO"
	_bar.value = 100.0
	_pc.text = "Reiniciando el juego..."
	await get_tree().create_timer(0.4).timeout
	# Windows deja renombrar el .exe que esta abierto: se aparta el actual y
	# el nuevo toma su lugar
	if DirAccess.rename_absolute(_exe, _old) != OK:
		_fail()
		return
	if DirAccess.rename_absolute(_new, _exe) != OK:
		DirAccess.rename_absolute(_old, _exe)
		_fail()
		return
	OS.create_process(_exe, [])
	get_tree().quit()


func _fail() -> void:
	if FileAccess.file_exists(_new):
		DirAccess.remove_absolute(_new)
	if _st:
		_st.text = "NO SE PUDO ACTUALIZAR"
		_pc.text = "Se intentara de nuevo la proxima vez"
	await get_tree().create_timer(2.0).timeout
	get_tree().paused = false
	if _root:
		_root.queue_free()
		_root = null


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_root)
	var bg := ColorRect.new()
	bg.color = Color(0.02, 0.025, 0.04, 0.97)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(bg)
	var c := CenterContainer.new()
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(c)
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(520, 0)
	box.add_theme_constant_override("separation", 14)
	c.add_child(box)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/ui/logo.webp")
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size = Vector2(520, 150)
	box.add_child(logo)
	var sp := Control.new()
	sp.custom_minimum_size = Vector2(0, 18)
	box.add_child(sp)
	_st = WUI.lbl("ACTUALIZANDO", 15, WUI.GOLD, WUI.cinzel(), 4)
	box.add_child(_st)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(520, 6)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.1)
	var sf := StyleBoxFlat.new()
	sf.bg_color = WUI.GOLD
	_bar.add_theme_stylebox_override("background", sb)
	_bar.add_theme_stylebox_override("fill", sf)
	box.add_child(_bar)
	_pc = WUI.lbl("Conectando...", 13, WUI.MUT, WUI.inter(false))
	box.add_child(_pc)
