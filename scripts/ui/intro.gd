class_name IntroVideo
extends CanvasLayer
## Video de INSIGHTERS al abrir el juego (#intro de la web): negro con barra
## de carga, luego el video con sonido. Clic, Esc, Espacio o Enter lo saltan.

signal finished

var _bg: ColorRect
var _bar: Control
var _bar_i: ColorRect
var _v: VideoStreamPlayer
var _t := 0.0
var _started := false
var _done := false
var _end_t := 0.0


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bg = ColorRect.new()
	_bg.color = Color.BLACK
	_bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_bg)
	_v = VideoStreamPlayer.new()
	_v.stream = load("res://assets/video/intro.ogv")
	_v.expand = true
	_v.modulate.a = 0.0
	_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_v.finished.connect(_end)
	_bg.add_child(_v)
	# Barra de carga: 260 px, 2 px de alto, a 9% del borde inferior
	_bar = Control.new()
	_bar.clip_contents = true
	_bar.size = Vector2(260, 2)
	_bg.add_child(_bar)
	var tr := ColorRect.new()
	tr.color = Color(1, 1, 1, 0.08)
	tr.size = Vector2(260, 2)
	_bar.add_child(tr)
	_bar_i = ColorRect.new()
	_bar_i.color = Color(233 / 255.0, 220 / 255.0, 192 / 255.0, 0.55)
	_bar_i.size = Vector2(78, 2)
	_bar.add_child(_bar_i)


func _process(dt: float) -> void:
	_t += dt
	var vs := get_viewport().get_visible_rect().size
	_bar.position = Vector2((vs.x - 260) * 0.5, vs.y * 0.91 - 2)
	# Animacion introBar: el trozo claro recorre la barra
	var ph := fmod(_t / 1.3, 1.0)
	_bar_i.position.x = lerpf(-78.0, 260.0, 0.5 - 0.5 * cos(ph * PI))
	# Video a pantalla completa recortado (object-fit: cover)
	var k := maxf(vs.x / 1920.0, vs.y / 1080.0)
	_v.size = Vector2(1920, 1080) * k
	_v.position = (vs - _v.size) * 0.5
	if not _started and _t > 0.6:
		_started = true
		_bar.visible = false
		_v.play()
		_v.modulate.a = 1.0
		get_tree().create_timer(14.0).timeout.connect(_end)
	if _done:
		_end_t += dt
		_v.modulate.a = maxf(0.0, 1.0 - _end_t / 0.35)
		if _end_t > 1.0:
			_bg.modulate.a = maxf(0.0, 1.0 - (_end_t - 1.0) / 0.6)
		if _end_t > 1.65:
			queue_free()


func _input(e: InputEvent) -> void:
	if _done:
		return
	var skip := false
	if e is InputEventMouseButton and e.pressed:
		skip = true
	elif e is InputEventKey and e.pressed and not e.echo:
		skip = e.keycode in [KEY_ESCAPE, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
	if skip:
		get_viewport().set_input_as_handled()
		if _started:
			_end()


func _end() -> void:
	if _done:
		return
	_done = true
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	finished.emit()
	get_tree().create_timer(1.0).timeout.connect(func(): if is_instance_valid(_v): _v.stop())
