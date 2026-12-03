extends CanvasLayer
## Actualizador automatico: al abrir el juego revisa si hay una version nueva
## en GitHub, la descarga mostrando el progreso y reinicia el juego ya
## actualizado. Solo funciona en el .exe exportado para Windows.

## Avisa cuando no hay nada que actualizar (o fallo) para cargar el juego
signal listo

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
	if not OS.has_feature("windows") or not OS.has_feature("template") or BuildVer.SHA == "dev" or Game.autotest:
		_done.call_deferred()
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
	_build_ui()
	_st.text = "BUSCANDO ACTUALIZACIONES"
	_bar.visible = false
	_pc.text = ""
	if _http.request(BASE + "version.txt") != OK:
		_http.queue_free()
		_done()


func _on_version(res: int, code: int, _h: PackedStringArray, body: PackedByteArray) -> void:
	_http.queue_free()
	if res != HTTPRequest.RESULT_SUCCESS or code != 200:
		_done()
		return
	var remota := body.get_string_from_utf8().strip_edges()
	if remota.length() < 7 or remota == BuildVer.SHA:
		_done()
		return
	_start_download()


func _start_download() -> void:
	_st.text = "ACTUALIZANDO"
	_bar.visible = true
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
	var tot := _dl.get_body_size()
	_dl.queue_free()
	_dl = null
	if res != HTTPRequest.RESULT_SUCCESS or code != 200:
		_fail("descarga %d/%d" % [res, code])
		return
	var f := FileAccess.open(_new, FileAccess.READ)
	if f == null:
		_fail("archivo")
		return
	var n := f.get_length()
	f.close()
	if n < 1048576 or (tot > 0 and n != tot):
		_fail("incompleto %d/%d" % [n, tot])
		return
	_st.text = "INSTALANDO"
	_bar.value = 100.0
	_pc.text = "Reiniciando el juego..."
	# El antivirus suele revisar el archivo recien bajado y lo deja ocupado
	# unos segundos: se reintenta antes de rendirse
	var ok := false
	for i in 16:
		await get_tree().create_timer(0.5).timeout
		var e1 := DirAccess.rename_absolute(_exe, _old)
		if e1 != OK:
			_log("apartar exe intento %d error %d" % [i, e1])
			continue
		var e2 := DirAccess.rename_absolute(_new, _exe)
		if e2 == OK:
			ok = true
			break
		_log("poner nuevo intento %d error %d" % [i, e2])
		DirAccess.rename_absolute(_old, _exe)
	if ok:
		OS.create_process(_exe, [])
		get_tree().quit()
		return
	# Plan B: al cerrar el juego, un comando de Windows cambia el archivo y
	# vuelve a abrir el juego
	var bat := OS.get_user_data_dir().path_join("actualizar.bat")
	var w := FileAccess.open(bat, FileAccess.WRITE)
	if w == null:
		_fail("bat")
		return
	var ne := _new.replace("/", "\\")
	var ex := _exe.replace("/", "\\")
	w.store_string("@echo off\r\nset n=0\r\n:loop\r\nping -n 2 127.0.0.1 >nul\r\nmove /y \"%s\" \"%s\" >nul 2>&1\r\nif not errorlevel 1 goto ok\r\nset /a n+=1\r\nif %%n%% lss 40 goto loop\r\nexit /b 1\r\n:ok\r\nstart \"\" \"%s\"\r\n" % [ne, ex, ex])
	w.close()
	_log("plan b " + bat)
	OS.create_process("cmd.exe", ["/c", bat.replace("/", "\\")])
	get_tree().quit()


func _log(t: String) -> void:
	var p := "user://actualizacion.log"
	var f := FileAccess.open(p, FileAccess.READ_WRITE) if FileAccess.file_exists(p) else FileAccess.open(p, FileAccess.WRITE)
	if f:
		f.seek_end()
		f.store_line(Time.get_datetime_string_from_system() + " " + t)
		f.close()


func _fail(why := "") -> void:
	_log("fallo " + why)
	if FileAccess.file_exists(_new):
		DirAccess.remove_absolute(_new)
	if _st:
		_st.text = "NO SE PUDO ACTUALIZAR"
		_pc.text = "Se intentara de nuevo la proxima vez" + ("  (" + why + ")" if why != "" else "")
	await get_tree().create_timer(3.0).timeout
	_done()


func _done() -> void:
	listo.emit()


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
