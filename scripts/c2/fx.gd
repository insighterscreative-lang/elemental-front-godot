class_name C2Fx
extends RefCounted
## Librería de efectos del prototipo, pasada tal cual: sprites con ruido, humo, polvo,
## hebras de viento, fuego de partículas, rayos, escombros, terreno y sombras.

var C  # Combate2 (Node3D donde se agregan los efectos)
var areas: Array = []
var _sys := {}
var _fu: Array = []
var _fh: Array = []
var _fu_mm: MultiMeshInstance3D
var _fh_mm: MultiMeshInstance3D
var _fu_t := 0.0
var TERR: Array = []

static var TXS: ImageTexture
static var TEX_RUIDO: ImageTexture
static var TEX_POLVO: ImageTexture
static var TEX_ESTRELLA: ImageTexture
static var _GEO_ESC: ArrayMesh
static var _sh := {}

const JY := Vector3(0, 1, 0)
const COLS := {"rayo": 0x5ad0ff, "fuego": 0xff5a1e, "tierra": 0xc98a3a, "aire": 0x5affc8, "luz": 0xffe04a, "oscuridad": 0xa040ff}
const GC := {"rayo": 0x9fe0ff, "fuego": 0xff7a2a, "tierra": 0xb08a5a, "aire": 0xd8f6ff, "luz": 0xfff3c4, "oscuridad": 0x7a1fb3}
const FUEGO_COLS := [0xff7a1a, 0xffb030, 0xff3a0a, 0xffe08a, 0xff6a20, 0xffb347, 0xff5a1f]
const CADENAS := [["Head", "Spine2"], ["Spine2", "Hips"], ["Neck", "LeftArm"], ["Neck", "RightArm"], ["LeftArm", "LeftForeArm"], ["LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm"], ["RightForeArm", "RightHand"], ["Hips", "LeftUpLeg"], ["Hips", "RightUpLeg"], ["LeftUpLeg", "LeftLeg"], ["LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"], ["Spine2", "LeftForeArm"], ["Hips", "RightLeg"], ["Head", "LeftHand"], ["Spine1", "RightHand"]]


func fx_init(c) -> void:
	C = c
	_texturas()


# ------------------------------------------------------------ tiempo
func fx_t(T: float, upd: Callable, fin := Callable()) -> void:
	areas.append({"dur": T, "t": 0.0, "u": upd, "end": fin})


func later(t: float, fn: Callable) -> void:
	areas.append({"dur": t, "t": 0.0, "end": fn})


func area(o: Dictionary) -> void:
	o["t"] = 0.0
	o["acc"] = 0.0
	areas.append(o)


static func rnd() -> float:
	return randf()


static func cc(c) -> Color:
	if c is Color:
		return c
	return Color.hex((int(c) << 8) | 0xff)


static func v3(x: float, y: float, z: float) -> Vector3:
	return Vector3(x, y, z)


static func sety(p: Vector3, y: float) -> Vector3:
	return Vector3(p.x, y, p.z)


static func rot_y(v: Vector3, a: float) -> Vector3:
	return v.rotated(JY, a)


# ------------------------------------------------------------ texturas de ruido (iguales al prototipo)
static func _vnoise(N: int, octs: Array, a0: float) -> PackedFloat32Array:
	var gs := []
	for f in octs:
		var g := PackedFloat32Array()
		g.resize(f * f)
		for i in f * f:
			g[i] = randf()
		gs.append(g)
	var out := PackedFloat32Array()
	out.resize(N * N)
	for y in N:
		for X in N:
			var v := 0.0
			var a := a0
			var tot := 0.0
			for oi in octs.size():
				var f: int = octs[oi]
				var g: PackedFloat32Array = gs[oi]
				var fx := float(X) / N * f
				var fy := float(y) / N * f
				var ix := int(fx)
				var iy := int(fy)
				var tx := fx - ix
				var ty := fy - iy
				tx = tx * tx * (3.0 - 2.0 * tx)
				ty = ty * ty * (3.0 - 2.0 * ty)
				var g00 := g[(iy % f) * f + (ix % f)]
				var g10 := g[(iy % f) * f + ((ix + 1) % f)]
				var g01 := g[((iy + 1) % f) * f + (ix % f)]
				var g11 := g[((iy + 1) % f) * f + ((ix + 1) % f)]
				v += ((g00 * (1 - tx) + g10 * tx) * (1 - ty) + (g01 * (1 - tx) + g11 * tx) * ty) * a
				tot += a
				a *= 0.5
			out[y * N + X] = v / tot
	return out


static func _texturas() -> void:
	if TXS != null:
		return
	var N := 128
	var v := _vnoise(N, [5, 9, 17], 0.55)
	var im := Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for X in N:
			var n := v[y * N + X]
			var dx := float(X) / N * 2 - 1
			var dy := float(y) / N * 2 - 1
			var r := sqrt(dx * dx + dy * dy)
			var w := clampf((n - 0.38) * 3.0, 0, 1) * pow(maxf(0.0, 1.0 - r * (1.15 - n * 0.4)), 1.3)
			im.set_pixel(X, y, Color(1, 1, 1, w))
	TXS = ImageTexture.create_from_image(im)
	var rv := _vnoise(N, [4, 8, 16, 32], 0.5)
	var ir := Image.create(N, N, false, Image.FORMAT_RGBA8)
	var ip := Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for X in N:
			var k := clampf(((rv[y * N + X] - 0.5) * 1.8 * 255.0 + 128.0), 0, 255) / 255.0
			ir.set_pixel(X, y, Color(k, k, k, 1))
			var dx := float(X) / N * 2 - 1
			var dy := float(y) / N * 2 - 1
			var r := sqrt(dx * dx + dy * dy)
			var a := clampf((k - 0.3) * 2.2, 0, 1) * pow(maxf(0.0, 1.0 - r), 1.5)
			ip.set_pixel(X, y, Color(1, 1, 1, a))
	TEX_RUIDO = ImageTexture.create_from_image(ir)
	TEX_POLVO = ImageTexture.create_from_image(ip)
	var ie := Image.create(N, N, false, Image.FORMAT_RGBA8)
	for y in N:
		for X in N:
			var px := X - N / 2.0
			var py := y - N / 2.0
			var acc := 0.0
			for i in 8:
				var L := 34.0 if i % 2 == 1 else 62.0
				var w := 1.6 if i % 2 == 1 else 3.0
				var an := i * PI / 4 + 0.2
				var xr := px * cos(an) + py * sin(an)
				var yr := -px * sin(an) + py * cos(an)
				if xr >= 0 and xr <= L and absf(yr) <= w * (1.0 - xr / L):
					acc += 1.0 - xr / L
			acc = minf(1.0, acc)
			ie.set_pixel(X, y, Color(1, lerpf(0.94, 1.0, acc), lerpf(0.75, 1.0, acc), acc))
	TEX_ESTRELLA = ImageTexture.create_from_image(ie)


# ------------------------------------------------------------ shaders
const SH_SPR := """shader_type spatial;
render_mode unshaded, %s, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D tex : source_color, filter_linear, repeat_disable;
varying vec4 col;
void vertex() {
	float r = INSTANCE_CUSTOM.x;
	float s = INSTANCE_CUSTOM.y;
	vec2 q = VERTEX.xy * s;
	q = vec2(q.x * cos(r) - q.y * sin(r), q.x * sin(r) + q.y * cos(r));
	vec4 vp = VIEW_MATRIX * (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0));
	vp.xy += q;
	POSITION = PROJECTION_MATRIX * vp;
	col = COLOR;
}
void fragment() {
	vec4 t = texture(tex, UV);
	ALBEDO = col.rgb * t.rgb;
	ALPHA = t.a * col.a;
}
"""

const SH_FU := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D uN : filter_linear, repeat_enable;
uniform float uT;
varying vec4 vD;
vec3 lin(vec3 c) { return pow(c, vec3(2.2)); }
void vertex() {
	vD = INSTANCE_CUSTOM;
	vec4 vp = VIEW_MATRIX * (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0));
	vp.xy += VERTEX.xy * vD.y;
	POSITION = PROJECTION_MATRIX * vp;
}
void fragment() {
	vec2 c = UV - 0.5; c.y = -c.y;
	float t = vD.x, sd = vD.z;
	vec2 q = c; q.x *= 1.0 + (q.y + 0.5) * 1.1; q.y -= 0.08;
	float r = length(q * vec2(1.0, 0.78));
	float n = texture(uN, vec2(c.x * 1.2 + sd * 7.1, c.y * 1.1 - uT * 1.7 + sd * 3.3)).r;
	float n2 = texture(uN, vec2(c.x * 2.6 - sd * 5.3, c.y * 2.3 - uT * 2.9 + sd)).r;
	float nn = n * 0.62 + n2 * 0.38;
	float m = smoothstep(0.5, 0.12, r + (nn - 0.5) * 0.55 + t * 0.14);
	if (m <= 0.003) discard;
	float h = m * (1.0 - t * 0.85) * (0.75 + nn * 0.5);
	vec3 col = mix(vec3(0.55, 0.08, 0.02), vec3(1.0, 0.42, 0.08), smoothstep(0.12, 0.5, h));
	col = mix(col, vec3(1.0, 0.86, 0.55), smoothstep(0.5, 0.85, h));
	col = mix(col, vec3(1.0, 0.97, 0.88), smoothstep(0.85, 1.1, h));
	float a = m * pow(1.0 - t, 1.25) * smoothstep(0.0, 0.07, t) * vD.w;
	ALBEDO = lin(col);
	ALPHA = clamp(a, 0.0, 1.0);
}
"""

const SH_FH := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D uN : filter_linear, repeat_enable;
uniform float uT;
varying vec4 vD;
void vertex() {
	vD = INSTANCE_CUSTOM;
	vec4 vp = VIEW_MATRIX * (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0));
	vp.xy += VERTEX.xy * vD.y;
	POSITION = PROJECTION_MATRIX * vp;
}
void fragment() {
	vec2 c = UV - 0.5;
	float t = vD.x, sd = vD.z;
	float n = texture(uN, vec2(c.x * 1.3 + sd * 5.0, c.y * 1.3 - uT * 0.4 + sd * 2.0)).r;
	float r = length(c) + (n - 0.5) * 0.35;
	float m = smoothstep(0.5, 0.1, r);
	if (m <= 0.003) discard;
	float a = m * smoothstep(0.0, 0.15, t) * (1.0 - t) * 0.55 * vD.w;
	ALBEDO = pow(vec3(0.1, 0.085, 0.08) + n * 0.05, vec3(2.2));
	ALPHA = clamp(a, 0.0, 1.0);
}
"""

const SH_HEBRA := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float uHead = -1.0;
uniform float uLen = 0.45;
uniform float uOp = 0.55;
uniform float uT = 0.0;
uniform vec3 uCol : source_color = vec3(0.93, 0.97, 1.0);
uniform sampler2D uN : filter_linear, repeat_enable;
void fragment() {
	float d = (uHead - UV.x) / uLen;
	if (d < 0.0 || d > 1.0) discard;
	float a = smoothstep(0.0, 0.1, d) * pow(1.0 - d, 1.5);
	float n = texture(uN, vec2(UV.x * 2.2 - uT * 1.4, UV.y * 0.3 + UV.x * 0.5)).r;
	a *= smoothstep(0.28, 0.72, n);
	ALBEDO = uCol;
	ALPHA = clamp(a * uOp, 0.0, 1.0);
}
"""

const SH_CAPA := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float uT = 0.0;
uniform float uOp = 0.5;
uniform float uSp = 1.5;
uniform vec3 uC : source_color = vec3(1.0);
uniform sampler2D uN : filter_linear, repeat_enable;
void fragment() {
	vec2 q = vec2(UV.x * 4.0 + uT * uSp + UV.y * 1.3, UV.y * 2.0);
	float n = texture(uN, q).r * 0.7 + texture(uN, q * 2.3 + vec2(uT * 0.4, 0.0)).r * 0.3;
	float a = smoothstep(0.5, 0.82, n) * sin(UV.y * 3.14159);
	ALBEDO = uC;
	ALPHA = clamp(a * uOp, 0.0, 1.0);
}
"""

const SH_EMBUDO := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform float uT = 0.0;
uniform float uH = 6.0;
uniform float uW = 0.35;
uniform float uOp = 0.0;
uniform float uSp = 1.6;
uniform vec3 uC0 : source_color = vec3(0.56, 0.51, 0.45);
uniform vec3 uC1 : source_color = vec3(0.85, 0.87, 0.88);
uniform sampler2D uN : filter_linear, repeat_enable;
void vertex() {
	float k = VERTEX.y / uH;
	VERTEX.x += sin(VERTEX.y * 0.7 + uT * 2.2) * uW * k;
	VERTEX.z += cos(VERTEX.y * 0.55 + uT * 1.7) * uW * k * 0.7;
}
void fragment() {
	float y = UV.y;
	vec2 q = vec2(UV.x * 3.0 + y * 2.4 + uT * uSp, y * 1.3 - uT * 0.45);
	float n = texture(uN, q).r * 0.65 + texture(uN, q * vec2(2.0, 3.0) + vec2(uT * 0.3, 0.0)).r * 0.35;
	float a = smoothstep(0.44, 0.84, n) * smoothstep(0.0, 0.1, y) * smoothstep(1.0, 0.72, y);
	ALBEDO = mix(uC0, uC1, y);
	ALPHA = clamp(a * uOp, 0.0, 1.0);
}
"""

const SH_VENTANA := """shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled;
uniform float lo = 0.0;
uniform float hi = 0.0;
uniform vec4 col : source_color = vec4(1.0);
void fragment() {
	if (UV.x < lo || UV.x > hi) discard;
	ALBEDO = col.rgb;
	ALPHA = col.a;
}
"""

const SH_FILTRO := """shader_type canvas_item;
uniform sampler2D scr : hint_screen_texture, filter_linear;
uniform float br = 1.0;
uniform float sat = 1.0;
uniform float con = 1.0;
uniform float sep = 0.0;
uniform float gray = 0.0;
uniform float inv = 0.0;
uniform float hue = 0.0;
void fragment() {
	vec3 c = texture(scr, SCREEN_UV).rgb;
	c *= br;
	c = (c - 0.5) * con + 0.5;
	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	c = mix(vec3(l), c, sat);
	vec3 s = vec3(dot(c, vec3(0.393, 0.769, 0.189)), dot(c, vec3(0.349, 0.686, 0.168)), dot(c, vec3(0.272, 0.534, 0.131)));
	c = mix(c, s, sep);
	c = mix(c, vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), gray);
	c = mix(c, 1.0 - c, inv);
	float ca = cos(hue), sa = sin(hue);
	mat3 hm = mat3(vec3(0.213 + ca * 0.787 - sa * 0.213, 0.213 - ca * 0.213 + sa * 0.143, 0.213 - ca * 0.213 - sa * 0.787),
		vec3(0.715 - ca * 0.715 - sa * 0.715, 0.715 + ca * 0.285 + sa * 0.140, 0.715 - ca * 0.715 + sa * 0.715),
		vec3(0.072 - ca * 0.072 + sa * 0.928, 0.072 - ca * 0.072 - sa * 0.283, 0.072 + ca * 0.928 + sa * 0.072));
	c = hm * c;
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}
"""


static func shader(k: String, code: String) -> Shader:
	if not _sh.has(k):
		var s := Shader.new()
		s.code = code
		_sh[k] = s
	return _sh[k]


# ------------------------------------------------------------ sprites (spr, nube, humoN, polvo)
func _sistema(tex: Texture2D, add: bool) -> Dictionary:
	var key := str(tex.get_instance_id()) + ("a" if add else "n")
	if _sys.has(key):
		return _sys[key]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	mm.mesh = q
	mm.instance_count = 4000
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 400, 1000))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mt := ShaderMaterial.new()
	mt.shader = shader("spr_a" if add else "spr_n", SH_SPR % ("blend_add" if add else "blend_mix"))
	mt.set_shader_parameter("tex", tex)
	mt.render_priority = 2 if add else 1
	mi.material_override = mt
	C.add_child(mi)
	var S := {"mi": mi, "mm": mm, "l": []}
	_sys[key] = S
	return S


## sprite con textura de ruido: o = {v, T, s1, g, op, dr, normal, map}
func spr(p: Vector3, c, s: float, o := {}) -> Dictionary:
	var tex: Texture2D = o.get("map", TXS)
	var S := _sistema(tex, not o.get("normal", false))
	var col := cc(c).srgb_to_linear()
	var e := {"p": p, "v": o.get("v", Vector3.ZERO), "t": 0.0, "T": float(o.get("T", 0.5)), "s0": s, "s1": float(o.get("s1", s)), "g": float(o.get("g", 0.0)), "op": float(o.get("op", 1.0)), "dr": float(o.get("dr", 0.0)), "c": col, "rot": randf() * 6.28}
	if S["l"].size() < 4000:
		S["l"].append(e)
	return e


func nube(p: Vector3, c, n: int, o := {}) -> void:
	if not o.get("normal", false) and c is Array:
		var es_fuego := false
		for k in c:
			if int(k) in FUEGO_COLS:
				es_fuego = true
		if es_fuego:
			var fw = (o["dir"] as Vector3) * (float(o.get("sp", 3.0)) * 0.8) if o.has("dir") else null
			fuego(p, maxi(1, roundi(n * 0.8)), {"r": o.get("r", 0.4), "v": fw if fw != null else Vector3(0, float(o.get("up", 0.6)) * 1.5, 0), "sp": (float(o.get("spread", 0.35)) if o.has("dir") else 1.0) * float(o.get("sp", 3.0)) * 0.55, "s": maxf(0.35, float(o.get("s", 0.35)) * 1.4), "s1": 1.6, "T": maxf(0.35, float(o.get("T", 0.5))), "up": 2.2, "dr": 2.0})
			return
	var r := float(o.get("r", 0.4))
	var sp := float(o.get("sp", 3.0))
	for i in n:
		var q := p + Vector3((randf() - 0.5) * r * 2, (randf() - 0.5) * float(o.get("ry", r)) * 2, (randf() - 0.5) * r * 2)
		var v := Vector3.ZERO
		if o.has("dir"):
			v = (o["dir"] as Vector3) * (sp * (0.6 + randf() * 0.6))
		var j := Vector3((randf() - 0.5) * sp, (randf() - 0.3) * sp * float(o.get("up", 0.6)), (randf() - 0.5) * sp)
		v += j * (float(o.get("spread", 0.35)) if o.has("dir") else 1.0)
		var cl = c[randi() % c.size()] if c is Array else c
		var so := {"v": v, "T": float(o.get("T", 0.5)) * (0.6 + randf() * 0.8), "normal": o.get("normal", false), "op": o.get("op", 1.0), "dr": o.get("dr", 0.0), "g": o.get("g", 0.0)}
		if o.has("s1"):
			so["s1"] = o["s1"]
		spr(q, cl, float(o.get("s", 0.35)) * (0.6 + randf() * 0.8), so)


func humoN(p: Vector3, c, n: int, o := {}) -> void:
	var b := {"normal": true, "op": 0.55, "s": 0.9, "s1": 2.2, "T": 1.2, "sp": 1.2, "up": 1.2, "dr": 1.5}
	b.merge(o, true)
	nube(p, c, n, b)


func emit(p: Vector3, c, n := 12, sp := 4.0, life := 0.4, size := 0.2) -> void:
	nube(p, c, n, {"sp": sp, "T": life, "s": size * 2.4, "s1": size * 0.6, "r": 0.1})


func polvo(p: Vector3, n: int, o := {}) -> void:
	var r := float(o.get("r", 0.5))
	for i in n:
		var q := p + Vector3((randf() - 0.5) * 2 * r, randf() * float(o.get("ry", 0.15)), (randf() - 0.5) * 2 * r)
		var v: Vector3
		if o.has("dir"):
			v = (o["dir"] as Vector3) * (float(o.get("sp", 2.0)) * (0.5 + randf()))
		else:
			v = Vector3(randf() - 0.5, 0, randf() - 0.5).normalized() * (float(o.get("sp", 1.0)) * randf())
		v.y += float(o.get("up", 0.4)) * randf()
		var s := float(o.get("s", 0.8)) * (0.6 + randf() * 0.8)
		spr(q, o.get("c", 0xb3a58e), s, {"v": v, "T": float(o.get("T", 1.0)) * (0.7 + randf() * 0.6), "s1": s * float(o.get("crece", 2.2)), "normal": true, "op": o.get("op", 0.32), "dr": o.get("dr", 1.4), "map": TEX_POLVO})


func onda(p: Vector3, _c, r: float, _dur: float) -> void:
	polvo(sety(p, 0.05), roundi(5 + r * 3), {"r": r * 0.35, "sp": r * 1.8, "s": 0.8, "T": 0.9, "op": 0.3})


func destello(p: Vector3, c, s: float, T: float) -> void:
	spr(p, 0xffffff, s * 0.6, {"T": T, "s1": s * 1.3})
	spr(p, c, s, {"T": T * 1.3, "s1": s * 1.6, "op": 0.8})
	luz(p, c, 60, T)


func flash(p: Vector3, c, s := 4.0) -> void:
	destello(p, c, s * 0.8, 0.25)


# ------------------------------------------------------------ fuego de partículas (FU)
func _fu_sys(add: bool) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	mm.mesh = q
	mm.instance_count = 7000
	mm.visible_instance_count = 0
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.custom_aabb = AABB(Vector3(-500, -100, -500), Vector3(1000, 400, 1000))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mt := ShaderMaterial.new()
	mt.shader = shader("fu" if add else "fh", SH_FU if add else SH_FH)
	mt.set_shader_parameter("uN", TEX_RUIDO)
	mt.render_priority = 5 if add else 4
	mi.material_override = mt
	C.add_child(mi)
	return mi


func _fu_add(L: Array, p: Vector3, o: Dictionary) -> void:
	if L.size() >= 7000:
		return
	var v: Vector3 = (o["v"] as Vector3) if o.has("v") else Vector3.ZERO
	v += Vector3((randf() - 0.5) * 2, randf() * 0.6, (randf() - 0.5) * 2) * float(o.get("sp", 0.8))
	L.append({"p": p, "v": v, "t": 0.0, "T": float(o.get("T", 0.6)) * (0.7 + randf() * 0.6), "s0": float(o.get("s", 0.45)) * (0.7 + randf() * 0.6), "s1": float(o.get("s1", 1.3)), "sd": randf(), "up": float(o.get("up", 3.0)), "dr": float(o.get("dr", 1.6)), "op": float(o.get("op", 1.0))})


func fuego(p: Vector3, n: int, o := {}) -> void:
	if _fu_mm == null:
		_fh_mm = _fu_sys(false)
		_fu_mm = _fu_sys(true)
	var r := float(o.get("r", 0.15))
	for i in n:
		_fu_add(_fu, p + Vector3((randf() - 0.5) * 2 * r, (randf() - 0.5) * 2 * float(o.get("ry", r)), (randf() - 0.5) * 2 * r), o)


func humoF(p: Vector3, n: int, o := {}) -> void:
	if _fu_mm == null:
		_fh_mm = _fu_sys(false)
		_fu_mm = _fu_sys(true)
	var r := float(o.get("r", 0.3))
	var b := {"T": 1.6, "s": 0.9, "s1": 2.6, "up": 1.2, "dr": 1.2, "sp": 0.5}
	b.merge(o, true)
	for i in n:
		_fu_add(_fh, p + Vector3((randf() - 0.5) * 2 * r, randf() * r, (randf() - 0.5) * 2 * r), b)


func _fu_paso(L: Array, mi: MultiMeshInstance3D, dt: float) -> void:
	var buf := PackedFloat32Array()
	var k := 0
	var keep: Array = []
	for q in L:
		q["t"] += dt
		if q["t"] >= q["T"]:
			continue
		var v: Vector3 = q["v"]
		v.y += q["up"] * dt
		v *= maxf(0.0, 1.0 - q["dr"] * dt)
		v.x += sin(_fu_t * 7.0 + q["sd"] * 40.0) * dt * 1.2
		v.z += cos(_fu_t * 6.0 + q["sd"] * 31.0) * dt * 1.2
		q["v"] = v
		q["p"] += v * dt
		keep.append(q)
	L.assign(keep)
	buf.resize(L.size() * 16)
	for q in L:
		var p: Vector3 = q["p"]
		var u: float = q["t"] / q["T"]
		var o := k * 16
		buf[o] = 1; buf[o + 1] = 0; buf[o + 2] = 0; buf[o + 3] = p.x
		buf[o + 4] = 0; buf[o + 5] = 1; buf[o + 6] = 0; buf[o + 7] = p.y
		buf[o + 8] = 0; buf[o + 9] = 0; buf[o + 10] = 1; buf[o + 11] = p.z
		buf[o + 12] = u; buf[o + 13] = q["s0"] * (1.0 + (q["s1"] - 1.0) * u); buf[o + 14] = q["sd"]; buf[o + 15] = q["op"]
		k += 1
	var mm := mi.multimesh
	if k > 0:
		var full := buf
		full.resize(mm.instance_count * 16)
		mm.buffer = full
	mm.visible_instance_count = k
	(mi.material_override as ShaderMaterial).set_shader_parameter("uT", _fu_t)


# llamas que salen de un punto hacia una dirección; devuelve un grupo que se puede mover
func llama(p: Vector3, dir: Vector3, L := 1.2, r0 := 0.06, r1 := 0.25, T := 0.5, op := 1.0) -> Node3D:
	var g := Node3D.new()
	C.add_child(g)
	g.global_position = p
	g.quaternion = Quaternion(JY, dir.normalized())
	g.set_meta("dir", dir.normalized())
	fx_t(T, func(u, dt):
		if not is_instance_valid(g):
			return
		var s := sin(minf(1.0, u * 3.0) * PI / 2) * (1.0 - maxf(0.0, u - 0.6) / 0.4)
		if s <= 0.02 or not g.visible:
			return
		var d: Vector3 = g.global_transform.basis * JY
		var n := maxi(1, roundi((dt if dt else 0.016) * 90.0 * minf(2.0, L) * s * g.scale.y))
		fuego(g.global_position, n, {"r": r0 + 0.03, "v": d * (L * 2.6 * s), "sp": 0.35 + L * 0.2, "s": (r1 * 2.4 + 0.12) * op, "s1": 1.5, "T": 0.28 + L * 0.12, "up": 2.5, "dr": 2.2})
		if randf() < 0.08:
			humoF(g.global_position + d * (L * 0.7), 1, {"s": 0.4 * L, "T": 1.1, "op": 0.6}),
		func():
			if is_instance_valid(g):
				g.queue_free())
	return g


func anilloFuego(p: Vector3, R := 4.0, T := 0.5) -> void:
	fx_t(T, func(u, _dt):
		var r = 0.4 + u * R
		var n := roundi(30 * (1 - u))
		for i in n:
			var a := randf() * 6.28
			fuego(p + Vector3(cos(a) * r, 0.15, sin(a) * r), 1, {"v": Vector3(cos(a) * 2, 1.5, sin(a) * 2), "sp": 0.5, "s": 0.9, "T": 0.5}))


func boomFuego(p: Vector3, R := 3.0, n := 120) -> void:
	fuego(p, roundi(n * 0.5), {"r": R * 0.2, "sp": R * 3, "s": R * 0.55, "s1": 1.8, "T": 0.7, "up": 2, "dr": 2.5})
	fuego(p, roundi(n * 0.5), {"r": R * 0.35, "sp": R * 1.5, "s": R * 0.4, "T": 0.9, "up": 3})
	humoF(p, roundi(n * 0.15), {"r": R * 0.4, "sp": R * 0.8, "s": R * 0.5, "s1": 3, "T": 2.2})
	luz(p, 0xff7a2a, 160, 0.7)


func muroFuego(a: Vector3, b: Vector3, h := 3.0, k := 1.0) -> void:
	var L := a.distance_to(b)
	var n := maxi(2, roundi(L * 2.2 * k))
	for i in n:
		var q := a.lerp(b, randf())
		q.y = 0.1
		fuego(q, 1, {"v": Vector3(0, h * 1.6, 0), "sp": 0.4, "s": 0.55 + h * 0.18, "s1": 1.4, "T": 0.35 + h * 0.12, "up": 2, "dr": 1.4})
	if randf() < 0.3 * k:
		humoF(sety(a.lerp(b, randf()), h), 1, {"s": 1, "T": 1.8})


func arderCuerpo(f, k := 1.0, dt := 0.016) -> void:
	var n := maxi(1, roundi(dt * 60 * k))
	for i in n:
		fuego(puntoCuerpo(f), 1, {"r": 0.06, "v": Vector3(0, 1.2 + k * 0.5, 0), "sp": 0.4, "s": 0.28 + k * 0.14, "s1": 1.5, "T": 0.4 + k * 0.1, "up": 2.5})
	if randf() < dt * 2 * k:
		humoF(sety(ctr(f), f.position.y + 2), 1, {"s": 0.5, "T": 1.4, "op": 0.5})


func cuerpoArde(f, n := 1, k := 1.0) -> void:
	arderCuerpo(f, k * n * 0.8)


const PUNTOS_MELENA := [["Head", [0, 0.08, -0.05], 1.3], ["Head", [0.07, 0.04, -0.07], 1.0], ["Head", [-0.07, 0.04, -0.07], 1.0], ["Neck", [0, 0.02, -0.08], 0.9], ["LeftShoulder", [0, 0.05, 0], 0.8], ["RightShoulder", [0, 0.05, 0], 0.8], ["LeftArm", [0, 0.04, 0], 0.6], ["RightArm", [0, 0.04, 0], 0.6]]


func tickMelena(f, dt: float, on: bool) -> void:
	if not on:
		return
	var fw: Vector3 = f.fwd()
	for e in PUNTOS_MELENA:
		var off: Array = e[1]
		var k: float = e[2]
		var p := wp(f, e[0]) + Vector3(off[0], off[1], off[2]).rotated(JY, f.yaw)
		var n := maxi(1, roundi(dt * 70 * k))
		fuego(p, n, {"r": 0.05 * k, "v": Vector3(0, 1.6 * k, 0) + fw * (-0.7 * k), "sp": 0.35, "s": 0.28 * k + 0.1, "s1": 1.6, "T": 0.4 + k * 0.12, "up": 2.5})
	if randf() < dt * 5:
		humoF(wp(f, "Head") + Vector3(0, 0.6, 0), 1, {"s": 0.5, "T": 1.3, "op": 0.5})


# ------------------------------------------------------------ mallas
func malla(mesh: Mesh, c, o := {}) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.rotation_order = EULER_ORDER_XYZ
	var mt := StandardMaterial3D.new()
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.blend_mode = BaseMaterial3D.BLEND_MODE_MIX if o.get("normal", false) else BaseMaterial3D.BLEND_MODE_ADD
	mt.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mt.cull_mode = BaseMaterial3D.CULL_DISABLED
	var col := cc(c)
	col.a = float(o.get("op", 0.9))
	mt.albedo_color = col
	m.material_override = mt
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	C.add_child(m)
	return m


## malla sombreada (MeshStandardMaterial del prototipo)
func solida(mesh: Mesh, c, o := {}) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.rotation_order = EULER_ORDER_XYZ
	var mt := StandardMaterial3D.new()
	mt.albedo_color = cc(c)
	mt.roughness = float(o.get("rough", 1.0))
	mt.metallic = float(o.get("metal", 0.0))
	if o.has("em"):
		mt.emission_enabled = true
		mt.emission = cc(o["em"])
		mt.emission_energy_multiplier = float(o.get("emi", 1.0))
	if o.get("op", 1.0) < 1.0:
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mt.albedo_color.a = o["op"]
	m.material_override = mt
	if not o.get("sombra", true):
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if o.get("add", true):
		C.add_child(m)
	return m


func shader_malla(mesh: Mesh, k: String, code: String, params := {}) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.rotation_order = EULER_ORDER_XYZ
	var mt := ShaderMaterial.new()
	mt.shader = shader(k, code)
	mt.set_shader_parameter("uN", TEX_RUIDO)
	for p in params:
		mt.set_shader_parameter(p, params[p])
	m.material_override = mt
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 50.0
	C.add_child(m)
	return m


static func op(m, v: float) -> void:
	if not is_instance_valid(m):
		return
	var mt = m.material_override
	if mt is StandardMaterial3D:
		mt.albedo_color.a = v
	elif mt is ShaderMaterial:
		mt.set_shader_parameter("uOp", v)


static func op_de(m) -> float:
	if not is_instance_valid(m):
		return 0.0
	var mt = m.material_override
	if mt is StandardMaterial3D:
		return mt.albedo_color.a
	return 0.0


static func quitar(m) -> void:
	if m is Dictionary:
		if m.has("fin"):
			m["fin"].call()
		return
	if m != null and is_instance_valid(m):
		m.queue_free()


func luz(p: Vector3, c, I: float, T: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = cc(c)
	l.light_energy = I / 35.0
	l.omni_range = 12.0
	l.shadow_enabled = false
	C.add_child(l)
	l.global_position = p
	fx_t(T, func(u, _dt):
		if is_instance_valid(l):
			l.light_energy = I / 35.0 * (1 - u),
		func():
			if is_instance_valid(l):
				l.queue_free())
	return l


# ------------------------------------------------------------ geometrías (como three.js)
static func _mk(V: PackedVector3Array, N: PackedVector3Array, U: PackedVector2Array, I: PackedInt32Array) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = V
	a[Mesh.ARRAY_NORMAL] = N
	a[Mesh.ARRAY_TEX_UV] = U
	if I.size() > 0:
		a[Mesh.ARRAY_INDEX] = I
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


## caras planas (flatShading): duplica vértices con la normal de cada triángulo
static func _plano_caras(V: PackedVector3Array, I: PackedInt32Array) -> ArrayMesh:
	var v2 := PackedVector3Array()
	var n2 := PackedVector3Array()
	var u2 := PackedVector2Array()
	for t in range(0, I.size(), 3):
		var a := V[I[t]]
		var b := V[I[t + 1]]
		var c := V[I[t + 2]]
		var n := (c - b).cross(a - b).normalized()
		for p in [a, b, c]:
			v2.append(p)
			n2.append(n)
			u2.append(Vector2.ZERO)
	return _mk(v2, n2, u2, PackedInt32Array())


static func _idx_grid(I: PackedInt32Array, cols: int, rows: int, flip := false) -> void:
	for y in rows:
		for x in cols:
			var a := y * (cols + 1) + x
			var b := a + cols + 1
			if flip:
				I.append_array([a, a + 1, b, b, a + 1, b + 1])
			else:
				I.append_array([a, b, a + 1, b, b + 1, a + 1])


static func g_plane(w: float, h: float, xf := Transform3D.IDENTITY) -> ArrayMesh:
	var V := PackedVector3Array([xf * Vector3(-w / 2, h / 2, 0), xf * Vector3(w / 2, h / 2, 0), xf * Vector3(-w / 2, -h / 2, 0), xf * Vector3(w / 2, -h / 2, 0)])
	var n := (xf.basis * Vector3(0, 0, 1)).normalized()
	return _mk(V, PackedVector3Array([n, n, n, n]), PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(0, 0), Vector2(1, 0)]), PackedInt32Array([0, 2, 1, 2, 3, 1]))


static func g_box(w: float, h: float, d: float) -> ArrayMesh:
	var b := BoxMesh.new()
	b.size = Vector3(w, h, d)
	return b as Mesh


static func g_circle(r: float, seg: int) -> ArrayMesh:
	var V := PackedVector3Array([Vector3.ZERO])
	var U := PackedVector2Array([Vector2(0.5, 0.5)])
	var I := PackedInt32Array()
	for i in seg + 1:
		var a := float(i) / seg * TAU
		V.append(Vector3(cos(a) * r, sin(a) * r, 0))
		U.append(Vector2((cos(a) + 1) / 2, (sin(a) + 1) / 2))
	for i in range(1, seg + 1):
		I.append_array([i, i + 1, 0])
	var N := PackedVector3Array()
	for v in V:
		N.append(Vector3(0, 0, 1))
	return _mk(V, N, U, I)


static func g_cyl(rt: float, rb: float, h: float, rs: int, hs := 1, abierto := false, xf := Transform3D.IDENTITY) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	var slope := (rb - rt) / h
	for y in hs + 1:
		var v := float(y) / hs
		var r := v * (rb - rt) + rt
		for x in rs + 1:
			var u := float(x) / rs
			var th := u * TAU
			V.append(xf * Vector3(r * sin(th), -v * h + h / 2, r * cos(th)))
			N.append((xf.basis * Vector3(sin(th), slope, cos(th))).normalized())
			U.append(Vector2(u, 1 - v))
	for y in hs:
		for x in rs:
			var a := y * (rs + 1) + x
			var b := (y + 1) * (rs + 1) + x
			I.append_array([a, b, a + 1, b, b + 1, a + 1])
	if not abierto:
		for top in [true, false]:
			var rr := rt if top else rb
			if rr <= 0:
				continue
			var yy := h / 2 if top else -h / 2
			var c0 := V.size()
			V.append(xf * Vector3(0, yy, 0))
			N.append(xf.basis * Vector3(0, 1 if top else -1, 0))
			U.append(Vector2(0.5, 0.5))
			for x in rs + 1:
				var th := float(x) / rs * TAU
				V.append(xf * Vector3(rr * sin(th), yy, rr * cos(th)))
				N.append(xf.basis * Vector3(0, 1 if top else -1, 0))
				U.append(Vector2(0.5 + sin(th) * 0.5, 0.5 + cos(th) * 0.5))
			for x in rs:
				if top:
					I.append_array([c0, c0 + 1 + x, c0 + 2 + x])
				else:
					I.append_array([c0, c0 + 2 + x, c0 + 1 + x])
	return _mk(V, N, U, I)


static func g_cone(r: float, h: float, rs: int, xf := Transform3D.IDENTITY) -> ArrayMesh:
	return g_cyl(0.0, r, h, rs, 1, false, xf)


static func g_sphere(r: float, ws := 16, hs := 12) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for y in hs + 1:
		var v := float(y) / hs
		for x in ws + 1:
			var u := float(x) / ws
			var p := Vector3(-r * cos(u * TAU) * sin(v * PI), r * cos(v * PI), r * sin(u * TAU) * sin(v * PI))
			V.append(p)
			N.append(p.normalized())
			U.append(Vector2(u, 1 - v))
	for y in hs:
		for x in ws:
			var a := y * (ws + 1) + x + 1
			var b := y * (ws + 1) + x
			var c := (y + 1) * (ws + 1) + x
			var d := (y + 1) * (ws + 1) + x + 1
			if y != 0:
				I.append_array([a, b, d])
			if y != hs - 1:
				I.append_array([b, c, d])
	return _mk(V, N, U, I)


static func g_torus(R: float, tube: float, rs: int, ts: int, arc := TAU) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for j in rs + 1:
		for i in ts + 1:
			var u := float(i) / ts * arc
			var v := float(j) / rs * TAU
			var p := Vector3((R + tube * cos(v)) * cos(u), (R + tube * cos(v)) * sin(u), tube * sin(v))
			V.append(p)
			N.append((p - Vector3(R * cos(u), R * sin(u), 0)).normalized())
			U.append(Vector2(float(i) / ts, float(j) / rs))
	for j in range(1, rs + 1):
		for i in range(1, ts + 1):
			var a := (ts + 1) * j + i - 1
			var b := (ts + 1) * (j - 1) + i - 1
			var c := (ts + 1) * (j - 1) + i
			var d := (ts + 1) * j + i
			I.append_array([a, b, d, b, c, d])
	return _mk(V, N, U, I)


static func g_ring(r0: float, r1: float, seg: int, t0 := 0.0, tl := TAU) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	for k in 2:
		var r := r0 if k == 0 else r1
		for i in seg + 1:
			var a := t0 + float(i) / seg * tl
			V.append(Vector3(cos(a) * r, sin(a) * r, 0))
			N.append(Vector3(0, 0, 1))
			U.append(Vector2(float(i) / seg, k))
	for i in seg:
		I.append_array([i, i + seg + 1, i + 1, i + seg + 1, i + seg + 2, i + 1])
	return _mk(V, N, U, I)


static func g_lathe(pts: Array, seg: int) -> ArrayMesh:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	var n := pts.size()
	for i in seg + 1:
		var phi := float(i) / seg * TAU
		for j in n:
			var q: Vector2 = pts[j]
			V.append(Vector3(q.x * sin(phi), q.y, q.x * cos(phi)))
			N.append(Vector3(sin(phi), 0, cos(phi)))
			U.append(Vector2(float(i) / seg, float(j) / (n - 1)))
	for i in seg:
		for j in n - 1:
			var a := i * n + j
			var b := a + n
			I.append_array([a, b, a + 1, b, b + 1, a + 1])
	return _mk(V, N, U, I)


static func g_shape_suelo(poly: Array) -> ArrayMesh:
	var p2 := PackedVector2Array(poly)
	var tri := Geometry2D.triangulate_polygon(p2)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	for q in p2:
		V.append(Vector3(q.x, 0, -q.y))
		N.append(JY)
		U.append(q)
	return _mk(V, N, U, tri)


## piedra de caras planas (DodecahedronGeometry / IcosahedronGeometry)
static func g_roca(r: float, deform := 0.0, esc := Vector3.ONE) -> ArrayMesh:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var P := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var V := PackedVector3Array()
	for p in P:
		var k := 1.0 if deform <= 0 else (0.7 + randf() * deform)
		V.append(Vector3(p.normalized().x * esc.x, p.normalized().y * esc.y, p.normalized().z * esc.z) * r * k)
	var I := PackedInt32Array([0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1])
	return _caras_afuera(V, I)


static func GEO_ESC() -> ArrayMesh:
	if _GEO_ESC == null:
		_GEO_ESC = g_roca(1.0, 0.5, Vector3(1.2, 0.8, 1.0))
	return _GEO_ESC


# ------------------------------------------------------------ curvas (CatmullRomCurve3)
static func _cr_poly(x0: float, x1: float, t0: float, t1: float) -> Array:
	return [x0, t0, -3 * x0 + 3 * x1 - 2 * t0 - t1, 2 * x0 - 2 * x1 + t0 + t1]


static func _cr_eval(c: Array, t: float) -> float:
	return c[0] + c[1] * t + c[2] * t * t + c[3] * t * t * t


## punto de la curva en t (0..1), tipo "centripetal" o "catmullrom" con tensión
static func cr_point(pts: Array, t: float, tipo := "centripetal", tension := 0.5) -> Vector3:
	var l := pts.size()
	var p := (l - 1) * t
	var ip := int(floor(p))
	var w := p - ip
	if w == 0 and ip == l - 1:
		ip = l - 2
		w = 1
	var p0: Vector3
	var p3: Vector3
	if ip > 0:
		p0 = pts[(ip - 1) % l]
	else:
		p0 = (pts[0] as Vector3) - ((pts[1] as Vector3) - (pts[0] as Vector3))
	var p1: Vector3 = pts[ip % l]
	var p2: Vector3 = pts[(ip + 1) % l]
	if ip + 2 < l:
		p3 = pts[(ip + 2) % l]
	else:
		p3 = (pts[l - 1] as Vector3) - ((pts[l - 2] as Vector3) - (pts[l - 1] as Vector3))
	var out := Vector3.ZERO
	if tipo == "centripetal" or tipo == "chordal":
		var pw := 0.25 if tipo == "centripetal" else 0.5
		var dt0 := pow(p0.distance_squared_to(p1), pw)
		var dt1 := pow(p1.distance_squared_to(p2), pw)
		var dt2 := pow(p2.distance_squared_to(p3), pw)
		if dt1 < 1e-4:
			dt1 = 1.0
		if dt0 < 1e-4:
			dt0 = dt1
		if dt2 < 1e-4:
			dt2 = dt1
		for ax in 3:
			var x0: float = p0[ax]
			var x1: float = p1[ax]
			var x2: float = p2[ax]
			var x3: float = p3[ax]
			var t1 := ((x1 - x0) / dt0 - (x2 - x0) / (dt0 + dt1) + (x2 - x1) / dt1) * dt1
			var t2 := ((x2 - x1) / dt1 - (x3 - x1) / (dt1 + dt2) + (x3 - x2) / dt2) * dt1
			out[ax] = _cr_eval(_cr_poly(x1, x2, t1, t2), w)
	else:
		for ax in 3:
			out[ax] = _cr_eval(_cr_poly(p1[ax], p2[ax], tension * (p2[ax] - p0[ax]), tension * (p3[ax] - p1[ax])), w)
	return out


## puntos espaciados por longitud (getPointAt) y sus tangentes
static func cr_muestras(pts: Array, n: int, tipo := "centripetal", tension := 0.5) -> Array:
	var D := maxi(40, n * 3)
	var cache := []
	var lens := PackedFloat32Array([0.0])
	var prev := cr_point(pts, 0.0, tipo, tension)
	cache.append(prev)
	for i in range(1, D + 1):
		var q := cr_point(pts, float(i) / D, tipo, tension)
		lens.append(lens[i - 1] + q.distance_to(prev))
		prev = q
	var tot := lens[D]
	var res := []
	for i in n + 1:
		var tl := float(i) / n * tot
		var lo := 0
		var hi := D
		while lo < hi - 1:
			var mid := (lo + hi) / 2
			if lens[mid] < tl:
				lo = mid
			else:
				hi = mid
		var seglen := lens[hi] - lens[lo]
		var f := 0.0 if seglen <= 0 else (tl - lens[lo]) / seglen
		var t := (lo + f) / D
		var p := cr_point(pts, t, tipo, tension)
		var t1 := clampf(t - 0.0001, 0, 1)
		var t2 := clampf(t + 0.0001, 0, 1)
		var tg := (cr_point(pts, t2, tipo, tension) - cr_point(pts, t1, tipo, tension)).normalized()
		res.append([p, tg])
	return res


## TubeGeometry: tubo a lo largo de la curva (uv.x a lo largo, uv.y alrededor)
static func g_tube(pts: Array, ts: int, r: float, rs: int, tipo := "centripetal", tension := 0.5, afina := 0.0) -> ArrayMesh:
	var sm := cr_muestras(pts, ts, tipo, tension)
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var U := PackedVector2Array()
	var I := PackedInt32Array()
	var t0: Vector3 = sm[0][1]
	var nrm: Vector3
	var mn := INF
	var ax := Vector3.ZERO
	for k in 3:
		if absf(t0[k]) <= mn:
			mn = absf(t0[k])
			ax = Vector3.ZERO
			ax[k] = 1
	var vv := t0.cross(ax).normalized()
	nrm = t0.cross(vv)
	var bin := t0.cross(nrm)
	var prev_t := t0
	for i in ts + 1:
		var P: Vector3 = sm[i][0]
		var T: Vector3 = sm[i][1]
		if i > 0:
			var c := prev_t.cross(T)
			if c.length() > 1e-6:
				var ang := acos(clampf(prev_t.dot(T), -1, 1))
				nrm = nrm.rotated(c.normalized(), ang)
			bin = T.cross(nrm)
			prev_t = T
		var rr := r * (1.0 - float(i) / ts * afina)
		for j in rs + 1:
			var v := float(j) / rs * TAU
			var s := sin(v)
			var cc2 := -cos(v)
			var n := (nrm * cc2 + bin * s).normalized()
			V.append(P + n * rr)
			N.append(n)
			U.append(Vector2(float(i) / ts, float(j) / rs))
	for i in range(1, ts + 1):
		for j in range(1, rs + 1):
			var a := (rs + 1) * (i - 1) + (j - 1)
			var b := (rs + 1) * i + (j - 1)
			var c := (rs + 1) * i + j
			var d := (rs + 1) * (i - 1) + j
			I.append_array([a, b, d, b, c, d])
	return _mk(V, N, U, I)


# ------------------------------------------------------------ cuerpo y espada
func wp(f, n: String) -> Vector3:
	var bi: int = f.m.skel.find_bone("mixamorig_" + n)
	if bi < 0:
		return ctr(f)
	return f.m.skel.global_transform * f.m.skel.get_bone_global_pose(bi).origin


func ctr(x) -> Vector3:
	return x.position + Vector3(0, 1.1, 0)


func puntoCuerpo(f) -> Vector3:
	return f.position + Vector3((randf() - 0.5) * 0.55, 0.1 + randf() * 1.65, (randf() - 0.5) * 0.55)


## punta de la espada en el espacio de la mano (el vértice más lejano, como el prototipo)
func puntaLocal(f) -> Vector3:
	if f.has_meta("punta"):
		return f.get_meta("punta")
	var best := Vector3(0, 0, 0.9)
	var bd := -1.0
	var hold: Node3D = f.m.hold
	var inv := hold.global_transform.affine_inverse()
	for mi in f.m.sw.find_children("*", "MeshInstance3D", true, false):
		var mesh: Mesh = (mi as MeshInstance3D).mesh
		if mesh == null:
			continue
		for s in mesh.get_surface_count():
			var arr := mesh.surface_get_arrays(s)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var st := maxi(1, V.size() / 3000)
			for i in range(0, V.size(), st):
				var q: Vector3 = inv * ((mi as MeshInstance3D).global_transform * V[i])
				if q.length_squared() > bd:
					bd = q.length_squared()
					best = q
	best *= 0.97
	f.set_meta("punta", best)
	return best


func tip(f) -> Vector3:
	return f.m.hold.global_transform * puntaLocal(f)


func manoP(f) -> Vector3:
	return f.m.hold.global_transform.origin


func frente(f, d: float, y := 1.2) -> Vector3:
	var p: Vector3 = f.position + f.fwd() * d
	p.y = f.position.y + y
	return p


func girar(f, ang: float) -> void:
	f.m.rotation.x = ang
	f.m.position.y = 1 - cos(ang)
	f.m.position.z = -sin(ang)


# ------------------------------------------------------------ rayos
func rayoGeo(a: Vector3, b: Vector3, w: float, desv: float, seg := 14) -> ArrayMesh:
	var pts := []
	var d := b - a
	var L := d.length()
	var n := d.normalized()
	var u := JY.cross(n)
	if u.length_squared() < 0.01:
		u = Vector3(1, 0, 0)
	u = u.normalized()
	var v := n.cross(u)
	for i in seg + 1:
		var k := float(i) / seg
		var j := 0.0 if (i == 0 or i == seg) else 1.0
		pts.append(a + d * k + u * ((randf() - 0.5) * desv * L * j) + v * ((randf() - 0.5) * desv * L * j))
	return g_tube(pts, seg * 3, w, 4, "catmullrom", 0.0)


func rayo(a: Vector3, b: Vector3, c, T := 0.3, w := 0.045, ramas := 2) -> void:
	var dv := 0.18 * minf(1.0, 3.0 / maxf(0.1, a.distance_to(b)))
	var ms := [malla(rayoGeo(a, b, w, dv), 0xffffff), malla(rayoGeo(a, b, w * 2, dv), c, {"op": 0.4})]
	for i in ramas:
		var k := 0.2 + randf() * 0.6
		var q := a.lerp(b, k)
		var e := q + Vector3((randf() - 0.5) * 2, (randf() - 0.5) * 1.5, (randf() - 0.5) * 2) * (a.distance_to(b) * 0.18)
		ms.append(malla(rayoGeo(q, e, w * 0.6, 0.3, 6), c, {"op": 0.8}))
	luz(b, c, 30, T)
	var st := {"tt": 0.0}
	fx_t(T, func(u, dt):
		st["tt"] += dt
		for m in ms:
			op(m, (1.0 if m == ms[0] else 0.6) * (1 - u) * (0.3 if randf() < 0.25 else 1.0))
		if st["tt"] > 0.06 and u < 0.7 and is_instance_valid(ms[0]):
			st["tt"] = 0.0
			ms[0].mesh = rayoGeo(a, b, w, dv),
		func():
			for m in ms:
				quitar(m))


func bolt(a: Vector3, b: Vector3, c, w := 0.15, T := 0.25) -> void:
	rayo(a, b, c, T, maxf(0.01, w * 0.1), 1)


func chispazo(a: Vector3, b: Vector3, c, k := 1.0, T := 0.09) -> void:
	var ms := [malla(rayoGeo(a, b, 0.008 * k, 0.25, 6), 0xffffff), malla(rayoGeo(a, b, 0.03 * k, 0.25, 6), c, {"op": 0.5})]
	fx_t(T, func(u, _dt):
		op(ms[0], 1.0 * (1 - u))
		op(ms[1], 0.5 * (1 - u)),
		func():
			for m in ms:
				quitar(m))


func electroCuerpo(f, n := 1) -> void:
	for i in n:
		var a := puntoCuerpo(f)
		chispazo(a, a + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized() * (0.2 + randf() * 0.4), COLS["rayo"], 0.6)


func electroEnvolver(f, n := 1, k := 0.75) -> void:
	for i in n:
		var par: Array = CADENAS[randi() % CADENAS.size()]
		var pa := wp(f, par[0]) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.28
		var pb := wp(f, par[1]) + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.28
		chispazo(pa, pb, COLS["rayo"], k, 0.14 + randf() * 0.08)
	var l: OmniLight3D = f.get_meta("luzE") if f.has_meta("luzE") else null
	if l == null or not is_instance_valid(l):
		l = OmniLight3D.new()
		l.light_color = cc(COLS["rayo"])
		l.omni_range = 5.0
		C.add_child(l)
		f.set_meta("luzE", l)
	l.global_position = ctr(f)
	l.light_energy = (3 + randf() * 5) / 6.0
	f.set_meta("luzET", C.t_now + 0.12)


func arcoSuelo(a: Vector3, dir: Vector3, L: float, c = null, T := 0.09) -> void:
	if c == null:
		c = COLS["rayo"]
	var p := sety(a, 0.06)
	var pasos := 4 + int(L * 1.5)
	for i in pasos:
		var d := dir.rotated(JY, (randf() - 0.5) * 0.9)
		var q := p + d * (L / pasos)
		q.y = 0.04 + randf() * 0.15
		var p1 := p
		var q1 := q
		later(i * 0.018, func(): chispazo(p1, q1, c, 0.45, T))
		p = q


func hazFino(a: Vector3, b: Vector3, c = null, w := 0.012) -> Dictionary:
	if c == null:
		c = COLS["rayo"]
	var ms := [malla(rayoGeo(a, b, w, 0.12, 16), 0xffffff), malla(rayoGeo(a, b, w * 2.4, 0.12, 16), c, {"op": 0.4})]
	return {"upd": func(a2: Vector3, b2: Vector3):
		for k in 2:
			if is_instance_valid(ms[k]):
				ms[k].mesh = rayoGeo(a2, b2, w if k == 0 else w * 2.4, 0.12, 16)
				op(ms[k], (1.0 if k == 0 else 0.4) * (0.35 if randf() < 0.2 else 1.0)),
		"fin": func():
			for m in ms:
				quitar(m)}


func rayoCielo(q: Vector3, n := 1, w := 0.03) -> void:
	for i in n:
		var top := q + Vector3((randf() - 0.5) * 4, 28, (randf() - 0.5) * 4)
		rayo(top, q, GC["rayo"], 0.35, w, 4)
	luz(sety(q, q.y + 1.5), COLS["rayo"], 80, 0.3)


# ------------------------------------------------------------ formas simples
func pilar(p: Vector3, c, h: float, r: float, T: float, o := {}) -> void:
	var m := malla(g_cyl(r, r * float(o.get("base", 1.0)), h, 24, 1, true), c, {"op": 0.75})
	m.global_position = sety(p, h / 2 + float(o.get("y", 0.0)))
	fx_t(T, func(u, _dt):
		op(m, 0.8 * sin(PI * minf(1.0, u * 1.3)))
		var s = 1 + u * float(o.get("abre", 0.4))
		m.scale = Vector3(s, 1, s),
		func(): quitar(m))


func esfera(p: Vector3, c, r0: float, r1: float, T: float, o2 := 0.5) -> void:
	var m := malla(g_sphere(1, 20, 14), c, {"op": o2})
	m.global_position = p
	fx_t(T, func(u, _dt):
		m.scale = Vector3.ONE * (r0 + (r1 - r0) * u)
		op(m, o2 * (1 - u)),
		func(): quitar(m))


func disco(r: float, c, o2: float) -> MeshInstance3D:
	var m := malla(g_circle(1, 48), c, {"op": o2})
	m.rotation.x = -PI / 2
	m.scale = Vector3(r, r, 1)
	return m


func piedra(r: float) -> MeshInstance3D:
	return piedra_m(g_roca_irreg(r))


func rocaM(sz: float) -> MeshInstance3D:
	var m := piedra(sz)
	m.scale = Vector3(1, 0.85, 1)
	return m


# ------------------------------------------------------------ piedra (tierra): formas irregulares, material, grietas y escombros
const SH_PIEDRA := """
shader_type spatial;
render_mode cull_back;
uniform vec3 c1 = vec3(0.36, 0.32, 0.27);
uniform vec3 c2 = vec3(0.60, 0.54, 0.45);
uniform float semilla = 0.0;
varying vec3 lp;
varying vec3 wn;
float h3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float n3(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z);
}
float fbm(vec3 p) { float v = 0.0; float a = 0.5; for (int i = 0; i < 4; i++) { v += a * n3(p); p *= 2.07; a *= 0.5; } return v; }
void vertex() {
	lp = VERTEX + vec3(semilla);
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	vec3 p = lp * 2.2;
	float n = fbm(p);
	float vena = abs(fbm(p * 1.7 + 11.0) - 0.5);
	float grieta = smoothstep(0.022, 0.0, vena) * smoothstep(0.35, 0.6, n3(p * 0.7 + 3.0));
	float moteado = n3(p * 9.0) * 0.6 + n3(p * 23.0) * 0.4;
	float capas = 0.5 + 0.5 * sin(lp.y * 7.0 + fbm(p * 0.8) * 4.0);
	vec3 col = mix(c1, c2, smoothstep(0.2, 0.8, n));
	col *= 0.9 + 0.1 * capas;
	col *= 0.8 + 0.3 * moteado;
	col *= 1.0 - 0.4 * grieta;
	col = mix(col, col * 1.12, clamp(wn.y, 0.0, 1.0) * 0.3);
	ALBEDO = col;
	ROUGHNESS = 0.96;
	SPECULAR = 0.06;
}
"""
const TONOS_PIEDRA := [[Color(0.30, 0.26, 0.22), Color(0.50, 0.44, 0.36)], [Color(0.27, 0.25, 0.23), Color(0.46, 0.43, 0.39)], [Color(0.33, 0.27, 0.20), Color(0.53, 0.45, 0.34)]]
static var _mats_piedra: Array = []


static func mat_piedra(oscura := false) -> Material:
	# roca real (Poly Haven rock_face_03): color, relieve y rugosidad, proyectada desde los tres ejes para que no se estire
	if _mats_piedra.is_empty():
		var tc: Texture2D = load("res://assets/tex/tierra_roca_c.jpg")
		var tn: Texture2D = load("res://assets/tex/tierra_roca_n.jpg")
		var tr: Texture2D = load("res://assets/tex/tierra_roca_r.jpg")
		var tintes := [Color(1, 1, 1), Color(0.93, 0.9, 0.86), Color(1.04, 0.98, 0.92)]
		for i in 6:
			var m := StandardMaterial3D.new()
			m.albedo_texture = tc
			m.albedo_color = tintes[i % 3] * (0.72 if i >= 3 else 1.0)
			m.normal_enabled = true
			m.normal_texture = tn
			m.normal_scale = 1.4
			m.roughness_texture = tr
			m.roughness = 1.0
			m.metallic_specular = 0.25
			m.uv1_triplanar = true
			m.uv1_world_triplanar = false
			m.uv1_triplanar_sharpness = 4.0
			m.uv1_scale = Vector3.ONE * (0.9 + 0.15 * (i % 3))
			m.uv1_offset = Vector3(0.37 * i, 0.21 * i, 0.13 * i)
			_mats_piedra.append(m)
	return _mats_piedra[(randi() % 3) + (3 if oscura else 0)]


## caras planas orientadas hacia afuera del centro (formas casi convexas)
static func _caras_afuera(V: PackedVector3Array, I: PackedInt32Array) -> ArrayMesh:
	var cen := Vector3.ZERO
	for v in V:
		cen += v
	cen /= maxf(1.0, V.size())
	var v2 := PackedVector3Array()
	var n2 := PackedVector3Array()
	var u2 := PackedVector2Array()
	for t in range(0, I.size(), 3):
		var a := V[I[t]]
		var b := V[I[t + 1]]
		var c := V[I[t + 2]]
		var n := (b - a).cross(c - a).normalized()
		if n.dot((a + b + c) / 3.0 - cen) < 0.0:
			n = -n
			var tmp := b
			b = c
			c = tmp
		# Godot dibuja la cara de adelante en sentido horario: a, c, b con la normal hacia afuera
		for q in [a, c, b]:
			v2.append(q)
			n2.append(n)
			u2.append(Vector2.ZERO)
	return _mk(v2, n2, u2, PackedInt32Array())


## bloque de piedra partido: caja subdividida con los vértices movidos y las esquinas mordidas
static func g_bloque(w: float, h: float, d: float, jag := 0.1, sub := 2) -> ArrayMesh:
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var idx := {}
	var m := minf(w, minf(h, d))
	var desp := {}
	var vert := func(x: float, y: float, z: float) -> int:
		var key := Vector3i(roundi(x * 1000), roundi(y * 1000), roundi(z * 1000))
		if idx.has(key):
			return idx[key]
		var p := Vector3(x * w, y * h, z * d)
		var esq := (absf(x) > 0.49 and absf(y) > 0.49) or (absf(y) > 0.49 and absf(z) > 0.49) or (absf(x) > 0.49 and absf(z) > 0.49)
		var j := Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * m * jag * 2.0
		if esq:
			j -= p.normalized() * m * jag * (0.6 + randf() * 0.9)
		if y < -0.49:
			j.y = 0.0
		p += j
		idx[key] = V.size()
		V.append(p)
		return idx[key]
	var caras := [[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], [Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)],
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)], [Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3(1, 0, 0)],
		[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)]]
	for cf in caras:
		var nn: Vector3 = cf[0]
		var uu: Vector3 = cf[1]
		var vv: Vector3 = cf[2]
		for iy in sub:
			for ix in sub:
				var q := []
				for o in [[0, 0], [1, 0], [1, 1], [0, 1]]:
					var a := -0.5 + float(ix + o[0]) / sub
					var b := -0.5 + float(iy + o[1]) / sub
					var pt: Vector3 = nn * 0.5 + uu * a + vv * b
					q.append(vert.call(pt.x, pt.y, pt.z))
				I.append_array([q[0], q[1], q[2], q[0], q[2], q[3]])
	return _caras_afuera(V, I)


## pico de roca: pirámide de 5 a 7 lados, torcida, con la punta corrida
static func g_pico_roca(r: float, h: float) -> ArrayMesh:
	var n := 5 + randi() % 3
	var V := PackedVector3Array()
	var I := PackedInt32Array()
	var aros := [[0.0, 1.0], [0.45, 0.62], [0.78, 0.3]]
	var gir := randf() * TAU
	for a in aros:
		for i in n:
			var ang := gir + TAU * i / n + randf() * 0.35 + float(a[0]) * 0.8
			var rr := r * float(a[1]) * (0.75 + randf() * 0.45)
			V.append(Vector3(cos(ang) * rr, h * float(a[0]), sin(ang) * rr))
	V.append(Vector3((randf() - 0.5) * r * 0.5, h, (randf() - 0.5) * r * 0.5))
	var top := V.size() - 1
	for k in aros.size() - 1:
		for i in n:
			var a := k * n + i
			var b := k * n + (i + 1) % n
			I.append_array([a, b, b + n, a, b + n, a + n])
	var ult := (aros.size() - 1) * n
	for i in n:
		I.append_array([ult + i, ult + (i + 1) % n, top])
	for i in range(1, n - 1):
		I.append_array([0, i + 1, i])
	return _caras_afuera(V, I)


## roca grande con detalle: icosaedro subdividido con relieve de ruido (sin huecos entre caras)
static func g_roca_det(r: float, esc := Vector3.ONE, rug := 0.22) -> ArrayMesh:
	var t := (1.0 + sqrt(5.0)) / 2.0
	var P := [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var F := [0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8, 3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1]
	var V: Array = []
	for p in P:
		V.append((p as Vector3).normalized())
	var cache := {}
	var mid := func(a: int, b: int) -> int:
		var key := Vector2i(mini(a, b), maxi(a, b))
		if cache.has(key):
			return cache[key]
		V.append(((V[a] as Vector3) + (V[b] as Vector3)).normalized())
		cache[key] = V.size() - 1
		return cache[key]
	var I: Array = F.duplicate()
	for _n in 2:
		var I2: Array = []
		for k in range(0, I.size(), 3):
			var a: int = I[k]
			var b: int = I[k + 1]
			var c: int = I[k + 2]
			var ab: int = mid.call(a, b)
			var bc: int = mid.call(b, c)
			var ca: int = mid.call(c, a)
			I2.append_array([a, ab, ca, b, bc, ab, c, ca, bc, ab, bc, ca])
		I = I2
		cache.clear()
	var ns := FastNoiseLite.new()
	ns.seed = randi()
	ns.frequency = 1.4
	var cortes := []
	for i in 5:
		cortes.append([Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5).normalized(), 0.72 + randf() * 0.2])
	var VV := PackedVector3Array()
	for v in V:
		var d: Vector3 = v
		var k := 1.0 + ns.get_noise_3dv(d * 1.3) * rug + ns.get_noise_3dv(d * 4.0) * rug * 0.35
		var q := d * k
		# caras partidas: la roca se recorta contra unos planos (aristas rectas, como piedra rota)
		for cp in cortes:
			var nn: Vector3 = cp[0]
			var lim: float = cp[1]
			var e := q.dot(nn)
			if e > lim:
				q -= nn * (e - lim)
		VV.append(Vector3(q.x * esc.x, q.y * esc.y, q.z * esc.z) * r)
	var II := PackedInt32Array(I)
	return _caras_afuera(VV, II)


## roca suelta: icosaedro deformado con proporciones al azar
static func g_roca_irreg(r: float) -> ArrayMesh:
	var esc := Vector3(0.85 + randf() * 0.4, 0.7 + randf() * 0.35, 0.85 + randf() * 0.4)
	if r >= 0.3:
		return g_roca_det(r, esc)
	return g_roca_det(r, esc, 0.3)


func piedra_m(mesh: Mesh, add := true, oscura := false, mat: Material = null) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.rotation_order = EULER_ORDER_XYZ
	m.material_override = mat if mat != null else mat_piedra(oscura)
	if add:
		C.add_child(m)
	return m


## armadura de piedra pegada a los huesos: "coraza" (pecho, espalda y hombros) o completa (todo el cuerpo)
const ARM_CORAZA := [
	["Spine2", "b", Vector3(0.44, 0.3, 0.1), Vector3(0, 0.06, 0.16), Vector3(0.12, 0, 0)],
	["Spine2", "b", Vector3(0.44, 0.32, 0.1), Vector3(0, 0.06, -0.15), Vector3(-0.08, 0, 0)],
	["Spine1", "b", Vector3(0.36, 0.17, 0.09), Vector3(0, 0.02, 0.15), Vector3(0, 0, 0)],
	["Spine1", "b", Vector3(0.36, 0.17, 0.09), Vector3(0, 0.02, -0.13), Vector3(0, 0, 0)],
	["LeftArm", "r", Vector3(0.16, 0.12, 0.16), Vector3(0, 0.02, 0), Vector3(0, 0, 0)],
	["RightArm", "r", Vector3(0.16, 0.12, 0.16), Vector3(0, 0.02, 0), Vector3(0, 0, 0)],
]
const ARM_RESTO := [
	["Spine", "b", Vector3(0.38, 0.15, 0.3), Vector3(0, 0.05, 0.0), Vector3(0, 0, 0)],
	["Neck", "b", Vector3(0.2, 0.09, 0.2), Vector3(0, 0.03, 0), Vector3(0, 0, 0)],
	["Head", "r", Vector3(0.125, 0.075, 0.14), Vector3(0, 0.115, -0.01), Vector3(0, 0, 0)],
	["LeftArm", "b", Vector3(0.15, 0.17, 0.15), Vector3(0, 0.15, 0), Vector3(0, 0, 0)],
	["RightArm", "b", Vector3(0.15, 0.17, 0.15), Vector3(0, 0.15, 0), Vector3(0, 0, 0)],
	["LeftForeArm", "b", Vector3(0.13, 0.2, 0.13), Vector3(0, 0.14, 0), Vector3(0, 0, 0)],
	["RightForeArm", "b", Vector3(0.13, 0.2, 0.13), Vector3(0, 0.14, 0), Vector3(0, 0, 0)],
	["LeftHand", "r", Vector3(0.075, 0.055, 0.075), Vector3(0, 0.04, 0), Vector3(0, 0, 0)],
	["RightHand", "r", Vector3(0.075, 0.055, 0.075), Vector3(0, 0.04, 0), Vector3(0, 0, 0)],
	["Hips", "b", Vector3(0.44, 0.2, 0.32), Vector3(0, -0.02, 0), Vector3(0, 0, 0)],
	["LeftUpLeg", "b", Vector3(0.23, 0.34, 0.23), Vector3(0, 0.2, 0.0), Vector3(0, 0, 0)],
	["RightUpLeg", "b", Vector3(0.23, 0.34, 0.23), Vector3(0, 0.2, 0.0), Vector3(0, 0, 0)],
	["LeftLeg", "r", Vector3(0.1, 0.08, 0.1), Vector3(0, 0.0, 0), Vector3(0, 0, 0)],
	["RightLeg", "r", Vector3(0.1, 0.08, 0.1), Vector3(0, 0.0, 0), Vector3(0, 0, 0)],
	["LeftLeg", "b", Vector3(0.17, 0.32, 0.17), Vector3(0, 0.22, 0), Vector3(0, 0, 0)],
	["RightLeg", "b", Vector3(0.17, 0.32, 0.17), Vector3(0, 0.22, 0), Vector3(0, 0, 0)],
]


func armadura_piedra(f, completa: bool) -> Array:
	var sk: Skeleton3D = f.m.skel
	var esc := sk.global_transform.basis.get_scale()
	var inv := Vector3(1.0 / maxf(0.0001, esc.x), 1.0 / maxf(0.0001, esc.y), 1.0 / maxf(0.0001, esc.z))
	var mat := mat_piedra()
	var lista: Array = ARM_CORAZA.duplicate()
	if completa:
		lista.append_array(ARM_RESTO)
	var out: Array = []
	for pz in lista:
		var bi := sk.find_bone("mixamorig_" + str(pz[0]))
		if bi < 0:
			continue
		var ba := BoneAttachment3D.new()
		ba.bone_name = sk.get_bone_name(bi)
		sk.add_child(ba)
		var sz: Vector3 = pz[2]
		var mesh: Mesh = g_bloque(sz.x, sz.y, sz.z, 0.16, 2) if pz[1] == "b" else g_roca_det(1.0, sz, 0.18)
		var m := piedra_m(mesh, false, false, mat)
		var hold := Node3D.new()
		ba.add_child(hold)
		hold.scale = inv
		hold.add_child(m)
		m.position = pz[3]
		m.rotation = pz[4] + Vector3((randf() - 0.5) * 0.12, (randf() - 0.5) * 0.12, (randf() - 0.5) * 0.12)
		m.scale = Vector3.ONE * 0.01
		out.append(ba)
	# las piezas se arman una tras otra desde los pies, con un golpe de polvo
	trozos(sety(f.position, 0.1), 10 if completa else 6, 3.5, 0.1, 1.0)
	humoN(f.position, 0x8a7a64, 5, {"s": 0.9})
	var n := out.size()
	fx_t(0.55, func(u, _dt):
		for i in n:
			if not is_instance_valid(out[i]):
				continue
			var k := clampf(u * 1.8 - float(i) / n * 0.8, 0.0, 1.0)
			var e := 1.0 + 0.25 * sin(k * PI)
			var mm: Node3D = (out[i] as Node3D).get_child(0).get_child(0)
			mm.scale = Vector3.ONE * maxf(0.01, k * e if k < 1.0 else 1.0),
		func():
			for ba in out:
				if is_instance_valid(ba):
					((ba as Node3D).get_child(0).get_child(0) as Node3D).scale = Vector3.ONE)
	return out


func quitar_armadura(piezas: Array) -> void:
	for ba in piezas:
		if is_instance_valid(ba):
			trozos((ba as Node3D).global_position, 2, 3.0, 0.07, 0.9)
			(ba as Node).queue_free()


## grietas en el suelo: patron de piedra partida (celdas irregulares) que oscurece el piso, se abre desde el centro y se borra
const SH_GRIETA := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform float prog = 1.0;
uniform float alpha = 1.0;
uniform float semilla = 0.0;
varying vec2 lp;
void vertex() { lp = VERTEX.xz; }
vec2 h2(vec2 p) { p = vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3))); return fract(sin(p + semilla) * 43758.5453); }
float hn(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	float a = h2(i).x; float b = h2(i + vec2(1, 0)).x; float c = h2(i + vec2(0, 1)).x; float d = h2(i + vec2(1, 1)).x;
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y); }
// distancia al borde de la celda mas cercana (Voronoi)
vec2 borde(vec2 x) {
	vec2 n = floor(x); vec2 f = fract(x); vec2 mg = vec2(0.0); vec2 mr = vec2(0.0); float md = 8.0;
	for (int j = -1; j <= 1; j++) for (int i = -1; i <= 1; i++) {
		vec2 g = vec2(float(i), float(j)); vec2 o = h2(n + g); vec2 r = g + o - f; float d = dot(r, r);
		if (d < md) { md = d; mr = r; mg = g; } }
	md = 8.0;
	for (int j = -2; j <= 2; j++) for (int i = -2; i <= 2; i++) {
		vec2 g = mg + vec2(float(i), float(j)); vec2 o = h2(n + g); vec2 r = g + o - f;
		if (dot(mr - r, mr - r) > 0.00001) md = min(md, dot(0.5 * (mr + r), normalize(r - mr))); }
	return vec2(md, h2(n + mg).y);
}
void fragment() {
	vec2 p = lp;
	float d = length(p);
	vec2 q = p * 3.0 + vec2(hn(p * 4.0), hn(p * 4.0 + 7.3)) * 0.6 + vec2(hn(p * 13.0), hn(p * 13.0 + 2.1)) * 0.12;
	vec2 b = borde(q);
	// las grietas son mas anchas cerca del golpe y se afinan hacia afuera; algunas celdas no se parten
	float w = mix(0.04, 0.008, smoothstep(0.0, 1.0, d));
	float corte = pow(1.0 - smoothstep(0.0, w, b.x), 1.6);
	corte *= step(0.18 + d * 0.45, hn(q * 0.9 + b.y * 9.0) + 0.35);
	// grietas finas secundarias dentro de las celdas, solo cerca del centro
	vec2 b2 = borde(q * 2.6 + 3.1);
	float fina = (1.0 - smoothstep(0.004, 0.012, b2.x)) * (1.0 - smoothstep(0.15, 0.6, d)) * 0.7;
	// mancha de tierra removida en el centro
	float mancha = (1.0 - smoothstep(0.0, 0.42, d)) * 0.28 * (0.7 + 0.3 * hn(p * 9.0));
	float borde_r = 1.0 - smoothstep(0.62, 1.0, d);
	float crece = 1.0 - smoothstep(prog - 0.18, prog, d);
	float k = clamp(max(max(corte, fina), mancha) * borde_r * crece * alpha, 0.0, 1.0);
	// se mezcla con transparencia (no multiplicando), asi no salen cuadros negros con la niebla de la arena
	ALBEDO = vec3(0.1, 0.075, 0.055);
	ALPHA = k * 0.85;
}
"""


func grietas_suelo(p: Vector3, r: float, T := 2.4, ramas := 7) -> void:
	var m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2, 2)
	m.mesh = pm
	var mt := ShaderMaterial.new()
	mt.shader = shader("grieta", SH_GRIETA)
	mt.set_shader_parameter("semilla", randf() * 100.0 + ramas)
	mt.set_shader_parameter("prog", 0.0)
	mt.set_shader_parameter("alpha", 1.0)
	m.material_override = mt
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	C.add_child(m)
	m.global_position = Vector3(p.x, 0.02 + randf() * 0.01, p.z)
	m.rotation.y = randf() * TAU
	m.scale = Vector3(r, 1.0, r)
	fx_t(T, func(u, _dt):
		if not is_instance_valid(m):
			return
		mt.set_shader_parameter("prog", minf(1.25, u * T * 7.0))
		mt.set_shader_parameter("alpha", 1.0 if u < 0.7 else (1.0 - u) / 0.3),
		func(): quitar(m))


## trozos de roca que saltan, caen, rebotan y se hunden en el suelo
func trozos(p: Vector3, n := 8, fuerza := 5.0, tam := 0.14, T := 1.5) -> void:
	for i in n:
		var k := piedra_m(g_roca_irreg(tam * (0.6 + randf() * 0.9)))
		k.global_position = p + Vector3((randf() - 0.5) * 0.4, 0.05, (randf() - 0.5) * 0.4)
		var ang := randf() * TAU
		var st := {"v": Vector3(cos(ang) * fuerza * (0.4 + randf() * 0.7), fuerza * (0.6 + randf() * 0.8), sin(ang) * fuerza * (0.4 + randf() * 0.7)),
			"w": Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 14.0}
		fx_t(T * (0.8 + randf() * 0.4), func(u, dt):
			if not is_instance_valid(k):
				return
			var v: Vector3 = st["v"]
			v.y -= 20.0 * dt
			k.global_position += v * dt
			k.rotation += st["w"] * dt
			if k.global_position.y < 0.06:
				k.global_position.y = 0.06
				v = Vector3(v.x * 0.5, -v.y * 0.35, v.z * 0.5)
				st["w"] = st["w"] * 0.5
			st["v"] = v
			if u > 0.75:
				k.scale = Vector3.ONE * maxf(0.01, (1.0 - u) / 0.25),
			func(): quitar(k))


## la roca sale del suelo: grietas, polvo y piedritas
func brote(p: Vector3, r := 1.0, n := 5) -> void:
	grietas_suelo(p, r * 1.0, 1.8, 4 + randi() % 2)
	trozos(p, n, 3.5 + r * 1.5, 0.09 + r * 0.04, 1.2)
	humoN(p, 0x8a7a64, 3 + int(r * 2), {"s": 0.7 + r * 0.2, "T": 0.9})


func pico(p: Vector3, h: float, c) -> void:
	var osc: bool = cc(c) == cc(GC["oscuridad"])
	if osc:
		var mo := solida(g_cone(0.35 * h + 0.15, 1.8 * h, 6), 0x1a0828, {"em": 0x3a0a6a})
		mo.global_position = p
		mo.rotation = Vector3((randf() - 0.5) * 0.3, randf() * 3, (randf() - 0.5) * 0.3)
		humoN(p, 0x12061e, 2, {"s": 0.6, "T": 0.8})
		fx_t(1.3, func(u, _dt):
			if is_instance_valid(mo):
				mo.global_position.y = p.y - 0.9 * h + (u / 0.12 if u < 0.12 else (1 - (u - 0.8) / 0.2 if u > 0.8 else 1.0)) * 1.8 * h * 0.55,
			func(): quitar(mo))
		return
	# roca: un pico grande torcido y dos astillas alrededor, que rompen el suelo al salir
	var g := Node3D.new()
	C.add_child(g)
	g.global_position = p
	var H := 1.8 * h * 0.62
	var mp := piedra_m(g_pico_roca(0.42 * h + 0.16, H), false)
	g.add_child(mp)
	mp.rotation = Vector3((randf() - 0.5) * 0.35, randf() * TAU, (randf() - 0.5) * 0.35)
	for i in 2:
		var a := randf() * TAU
		var ms := piedra_m(g_pico_roca(0.18 * h + 0.06, H * (0.35 + randf() * 0.25)), false)
		g.add_child(ms)
		ms.position = Vector3(cos(a), 0, sin(a)) * (0.3 + 0.2 * h)
		ms.rotation = Vector3(cos(a) * 0.5, randf() * TAU, -sin(a) * 0.5)
	brote(p, 0.5 + h * 0.3, 3)
	fx_t(1.3, func(u, _dt):
		if is_instance_valid(g):
			var k: float = (u / 0.12 if u < 0.12 else (1 - (u - 0.8) / 0.2 if u > 0.8 else 1.0))
			g.position.y = p.y - H * 1.05 * (1.0 - k),
		func(): quitar(g))


func remolino(c: Vector3, r: float, T: float, o := {}) -> void:
	var ms := []
	for i in 3:
		var m := malla(g_torus(r * (0.7 + i * 0.25), 0.02, 4, 40, PI * 1.2), 0xeefaff, {"op": 0})
		m.rotation.x = PI / 2
		m.global_position = sety(c, c.y - 0.5 + i * 0.5)
		ms.append(m)
	fx_t(T, func(u, dt):
		for i in ms.size():
			var m = ms[i]
			if not is_instance_valid(m):
				continue
			m.rotation.z += dt * float(o.get("sentido", 1)) * (10 - i * 2)
			op(m, 0.65 * sin(PI * u))
			m.scale = Vector3.ONE * ((1.3 - u * 0.6) if o.get("cierra", false) else (0.7 + u * 0.6)),
		func():
			for m in ms:
				quitar(m))


func vientoTubo(a: Vector3, b: Vector3, o := {}) -> void:
	var n: int = o.get("n", 5)
	var T: float = o.get("T", 0.5)
	var ms := []
	var d := b - a
	var dir := d.normalized()
	var u := JY.cross(dir)
	if u.length_squared() < 0.01:
		u = Vector3(1, 0, 0)
	u = u.normalized()
	var v := dir.cross(u)
	var esc: float = o.get("esc", 0.25)
	for i in n:
		var ph := randf() * 6.28
		var R := float(o.get("r", 0.5)) * (0.6 + randf() * 0.6)
		var turns := float(o.get("turns", 1.2)) * (0.8 + randf() * 0.4)
		var pts := []
		for k in 41:
			var t := k / 40.0
			var rr := R * (1 - t * float(o.get("taper", 0.6))) * minf(1.0, t * 6 + 0.3)
			var an := ph + t * turns * 6.28
			pts.append(a + d * t + u * (cos(an) * rr) + v * (sin(an) * rr))
		var col := cc(0xffffff if i % 2 == 1 else 0xd8f6ff)
		var m := shader_malla(g_tube(pts, 80, float(o.get("w", 0.022)) * (0.6 + randf() * 0.8), 4), "ventana", SH_VENTANA, {"lo": 0.0, "hi": 0.0, "col": Color(col.r, col.g, col.b, 0)})
		ms.append({"m": m, "del": randf() * esc, "c": col})
	var largo: float = o.get("largo", 0.4)
	fx_t(T + esc, func(uu, _dt):
		var tt = uu * (T + esc)
		for s in ms:
			var k := clampf((tt - s["del"]) / T, 0, 1)
			var st := (1.0 + largo) * k - largo
			var mt: ShaderMaterial = s["m"].material_override
			mt.set_shader_parameter("lo", maxf(0.0, st))
			mt.set_shader_parameter("hi", minf(1.0, st + largo))
			var cl: Color = s["c"]
			mt.set_shader_parameter("col", Color(cl.r, cl.g, cl.b, float(o.get("op", 0.75)) * sin(PI * k))),
		func():
			for s in ms:
				quitar(s["m"]))


# ------------------------------------------------------------ viento: hebras, ráfagas, capas, tornado
func hebra(pts: Array, o := {}) -> MeshInstance3D:
	var m := shader_malla(g_tube(pts, int(o.get("seg", 40)), float(o.get("w", 0.012)), 3), "hebra", SH_HEBRA, {"uHead": -1.0, "uLen": float(o.get("len", 0.45)), "uOp": float(o.get("op", 0.55)), "uT": randf() * 5, "uCol": cc(o.get("col", 0xeef8ff))})
	var L := float(o.get("len", 0.45))
	var T := float(o.get("T", 0.45))
	var dl := float(o.get("del", 0.0))
	var st := {"t": randf() * 5}
	fx_t(T + dl, func(u, dt):
		if not is_instance_valid(m):
			return
		var tt = u * (T + dl) - dl
		st["t"] += dt
		var mt: ShaderMaterial = m.material_override
		mt.set_shader_parameter("uT", st["t"])
		mt.set_shader_parameter("uHead", -1.0 if tt < 0 else tt / T * (1 + L)),
		func(): quitar(m))
	return m


func curvaRafaga(a: Vector3, dir: Vector3, L: float, o := {}) -> Array:
	return curvaRecta(a, dir, L, o)


func curvaRecta(a: Vector3, dir: Vector3, L: float, o := {}) -> Array:
	var side := JY.cross(dir)
	if side.length_squared() < 0.01:
		side = Vector3(1, 0, 0)
	side = side.normalized()
	var up2 := dir.cross(side).normalized()
	var bend := (randf() - 0.5) * float(o.get("bend", 0.5))
	var lift := (randf() - 0.5) * float(o.get("lift", 0.3))
	var pts := []
	for i in 13:
		var t := i / 12.0
		pts.append(a + dir * (L * t) + side * (sin(t * PI) * bend * L * 0.25) + up2 * (sin(t * PI) * lift * L * 0.2))
	return pts


func rafagaCono(origen: Vector3, dir: Vector3, L: float, ang: float, o := {}) -> void:
	for i in int(o.get("n", 24)):
		var d := dir.rotated(JY, (randf() - 0.5) * 2 * ang)
		d.y += (randf() - 0.5) * float(o.get("vert", 0.1))
		d = d.normalized()
		var a := origen + Vector3((randf() - 0.5) * float(o.get("r", 0.6)), (randf() - 0.3) * float(o.get("h", 1.4)), (randf() - 0.5) * float(o.get("r", 0.6)))
		hebra(curvaRafaga(a, d, L * (0.55 + randf() * 0.5), {"bend": o.get("bend", 0.6)}), {"w": float(o.get("w", 0.012)) * (0.6 + randf() * 1.2), "T": float(o.get("T", 0.35)) * (0.8 + randf() * 0.4), "del": randf() * float(o.get("esc", 0.12)), "len": 0.3 + randf() * 0.25, "op": float(o.get("op", 0.5)) * (0.6 + randf() * 0.6)})


func remolinoHebras(c: Vector3, r: float, o := {}) -> void:
	var sg := float(o.get("sentido", 1))
	for i in int(o.get("n", 12)):
		var a0 := randf() * 6.28
		var arc := float(o.get("arc", 3.5)) * (0.7 + randf() * 0.6)
		var y0 := float(o.get("y0", -0.6)) + randf() * float(o.get("alto", 1.4))
		var rr := r * (0.75 + randf() * 0.5)
		var pts := []
		for k in 17:
			var t := k / 16.0
			var rad := rr * ((1 - t * 0.75) if o.get("cierra", false) else ((0.4 + t * 0.9) if o.get("abre", false) else 1.0))
			var an := a0 + sg * arc * t
			pts.append(Vector3(c.x + cos(an) * rad, c.y + y0 + float(o.get("sube", 0.0)) * t, c.z + sin(an) * rad))
		hebra(pts, {"w": float(o.get("w", 0.012)) * (0.6 + randf() * 1.1), "T": float(o.get("T", 0.45)) * (0.8 + randf() * 0.4), "del": randf() * float(o.get("esc", 0.15)), "len": o.get("len", 0.45), "op": float(o.get("op", 0.5)) * (0.6 + randf() * 0.6)})


func capaViento(mesh: Mesh, col, o2: float, sp := 1.5) -> MeshInstance3D:
	return shader_malla(mesh, "capa", SH_CAPA, {"uT": randf() * 10, "uOp": o2, "uSp": sp, "uC": cc(col)})


static func capa_t(m, t: float) -> void:
	if is_instance_valid(m):
		(m.material_override as ShaderMaterial).set_shader_parameter("uT", t)


static func capa_add_t(m, dt: float) -> void:
	if is_instance_valid(m):
		var mt: ShaderMaterial = m.material_override
		mt.set_shader_parameter("uT", float(mt.get_shader_parameter("uT")) + dt)


func embudo(h: float, r0: float, r1: float, o := {}) -> MeshInstance3D:
	var pts := []
	for i in 25:
		var t := i / 24.0
		pts.append(Vector2(r0 + (r1 - r0) * pow(t, float(o.get("curva", 1.6))), t * h))
	var m := shader_malla(g_lathe(pts, 48), "embudo", SH_EMBUDO, {"uT": 0.0, "uH": h, "uW": float(o.get("wob", 0.35)), "uOp": 0.0, "uSp": float(o.get("sp", 1.6)), "uC0": cc(o.get("c0", 0x8f8373)), "uC1": cc(o.get("c1", 0xd9dde0))})
	C.remove_child(m)
	return m


func tornado(p: Vector3, o := {}) -> Dictionary:
	var h: float = o.get("h", 6.0)
	var R: float = o.get("r", 2.4)
	var g := Node3D.new()
	C.add_child(g)
	g.global_position = sety(p, 0)
	var capas := [embudo(h, 0.3 * R / 2.4, R, {"sp": 1.8}), embudo(h * 0.97, 0.45 * R / 2.4, R * 1.2, {"sp": 1.2, "c0": 0x7a6e60, "c1": 0xbfc4c8}), embudo(h * 0.9, 0.18 * R / 2.4, R * 0.65, {"sp": 2.6, "c0": 0xa49a8a, "c1": 0xf0f4f6})]
	for m in capas:
		g.add_child(m)
	var esc := []
	for i in int(o.get("esc", 26)):
		var m := solida(GEO_ESC(), 0x4e4236 if randf() < 0.5 else 0x6b5a46, {"add": false})
		m.scale = Vector3.ONE * (0.03 + randf() * 0.07)
		g.add_child(m)
		esc.append({"m": m, "a": randf() * 6.28, "y": randf() * h, "w": 3 + randf() * 3})
	var st := {"t": 0.0}
	return {"g": g, "upd": func(dt: float, k: float):
		if not is_instance_valid(g):
			return
		st["t"] += dt
		var t: float = st["t"]
		for i in capas.size():
			var mt: ShaderMaterial = capas[i].material_override
			mt.set_shader_parameter("uT", t)
			mt.set_shader_parameter("uOp", (0.45 if i == 2 else 0.6) * k)
			capas[i].rotation.y -= dt * (3 + i * 1.5)
		for e in esc:
			e["y"] += dt * 2.4
			if e["y"] > h:
				e["y"] = 0.0
			e["a"] += dt * e["w"]
			var kk: float = e["y"] / h
			var r := (0.25 + 0.9 * pow(kk, 1.6)) * R
			var mm = e["m"]
			mm.position = Vector3(cos(e["a"]) * r + sin(e["y"] * 0.7 + t * 2.2) * 0.35 * kk, e["y"], sin(e["a"]) * r + cos(e["y"] * 0.55 + t * 1.7) * 0.25 * kk)
			mm.rotation.x += dt * 9
			mm.visible = k > 0.2
		if randf() < dt * 30 * k:
			polvo(g.global_position, 1, {"r": R * 0.6, "s": 1.6, "sp": 3, "up": 1, "T": 1.3, "op": 0.3, "crece": 2.6}),
		"fin": func():
			if is_instance_valid(g):
				g.queue_free()}


func escombros(p: Vector3, n: int, o := {}) -> void:
	for i in n:
		var m := piedra_m(GEO_ESC())
		var s := float(o.get("s", 0.035)) * (0.5 + randf())
		m.scale = Vector3.ONE * s
		m.global_position = p + Vector3((randf() - 0.5) * float(o.get("r", 0.8)), 0.05 + float(o.get("y", 0.0)), (randf() - 0.5) * float(o.get("r", 0.8)))
		var v: Vector3
		if o.has("dir"):
			v = (o["dir"] as Vector3) * (float(o.get("sp", 5.0)) * (0.5 + randf()))
		else:
			v = Vector3(randf() - 0.5, 0, randf() - 0.5).normalized() * (float(o.get("sp", 3.0)) * randf())
		v.y += float(o.get("up", 3.0)) * (0.4 + randf())
		var rv := Vector3(randf(), randf(), randf()) * 12
		var st := {"v": v}
		fx_t(float(o.get("T", 1.1)), func(u, dt):
			if not is_instance_valid(m):
				return
			var vv: Vector3 = st["v"]
			vv.y -= 14 * dt
			m.global_position += vv * dt
			if m.global_position.y < s:
				m.global_position.y = s
				vv *= 0.5
				vv.y = absf(vv.y) * 0.3
			st["v"] = vv
			m.rotation += rv * dt
			if u > 0.75:
				m.scale = Vector3.ONE * (s * (1 - u) * 4),
			func(): quitar(m))


# ------------------------------------------------------------ tierra: grietas, losas, cráteres, espinas
func _mat_tierra() -> int:
	return [0x8b6a47, 0x7d5f3f, 0x94744e][randi() % 3]


func losa(p: Vector3, w: float, d: float, ang: float, tilt: float, dy: float, ax := Vector3(1, 0, 0)) -> MeshInstance3D:
	var m := piedra_m(g_bloque(w, 0.3, d, 0.12, 3))
	m.global_position = sety(p, -0.4)
	m.rotation = Vector3(0, ang, 0)
	m.rotate_object_local(ax.normalized(), tilt)
	TERR.append(m)
	fx_t(0.18, func(u, _dt):
		if is_instance_valid(m):
			m.global_position.y = -0.4 + (dy + 0.4) * (1 - (1 - u) * (1 - u)))
	return m


func hueco(p: Vector3, w: float, L: float, ang: float) -> MeshInstance3D:
	var m := solida(g_plane(w, L, Transform3D(Basis(Vector3(1, 0, 0), -PI / 2), Vector3.ZERO)), 0x0d0805, {"sombra": false})
	(m.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.global_position = sety(p, 0.015)
	m.rotation.y = ang
	TERR.append(m)
	return m


func grietas(c: Vector3, n: int, L: float) -> void:
	var ms := []
	for i in n:
		var a := float(i) / n * 6.28 + randf() * 0.4
		var p := sety(c, 0.025)
		var pts := [p]
		for k in 7:
			var d := Vector3(cos(a), 0, sin(a)).rotated(JY, (randf() - 0.5) * 1.1)
			p = p + d * (L / 7.0 * (0.4 + randf() * 0.9) * (1 - k * 0.06))
			p.y = 0.025
			pts.append(p)
		var m1 := malla(g_tube(pts, 30, 0.028, 4, "catmullrom", 0.0), 0x17110c, {"normal": true, "op": 0.75})
		var m2 := malla(g_tube(pts, 30, 0.008, 3, "catmullrom", 0.0), COLS["rayo"], {"op": 0.9})
		m1.scale.y = 0.08
		m2.scale.y = 0.08
		m1.position.y = 0.025 * 0.92
		m2.position.y = 0.025 * 0.92
		ms.append([m1, false])
		ms.append([m2, true])
		if randf() < 0.6:
			var k := 2 + randi() % 3
			var q: Vector3 = pts[k]
			var d2: Vector3 = ((pts[k + 1] as Vector3) - q).rotated(JY, (1 if randf() < 0.5 else -1) * (0.5 + randf() * 0.5)) * 1.4
			var mr := malla(g_tube([q, q + d2 * 0.5 + Vector3((randf() - 0.5) * 0.2, 0, (randf() - 0.5) * 0.2), q + d2], 10, 0.018, 4), 0x17110c, {"normal": true, "op": 0.75})
			mr.scale.y = 0.08
			mr.position.y = 0.025 * 0.92
			ms.append([mr, false])
	fx_t(4, func(u, _dt):
		for e in ms:
			op(e[0], (0.9 * maxf(0.0, 1 - u * 2.5)) if e[1] else (0.9 * minf(1.0, (1 - u) * 3))),
		func():
			for e in ms:
				quitar(e[0]))


func fractura(a: Vector3, b: Vector3, T := 1.0, o := {}) -> void:
	var d := sety(b - a, 0)
	var L := d.length()
	var n := maxi(2, roundi(L / 0.55))
	d = d.normalized()
	var sdv := Vector3(-d.z, 0, d.x)
	var prev := sety(a, 0)
	var off := 0.0
	var segs := []
	for i in range(1, n + 1):
		off = clampf(off + (randf() - 0.5) * 0.5, -0.6, 0.6)
		var q := sety(a, 0) + d * (L * i / n) + sdv * (off * (1.0 if i < n else 0.0))
		segs.append([prev, q])
		prev = q
	for i in segs.size():
		var p: Vector3 = segs[i][0]
		var q: Vector3 = segs[i][1]
		later(T * i / segs.size() + 0.001, func():
			var m := p.lerp(q, 0.5)
			var v := q - p
			var l := v.length()
			var ang := atan2(v.x, v.z)
			var sv := Vector3(-v.z, 0, v.x).normalized()
			var w := float(o.get("w", 0.22)) * (0.7 + randf() * 0.6)
			hueco(m, w, l * 1.05, ang)
			for s in [-1, 1]:
				var k := randf()
				losa(m + sv * (s * (w * 0.5 + 0.3)), 0.55 + randf() * 0.4, l * (0.8 + randf() * 0.3), ang, s * (0.15 + randf() * 0.35) * (1 if k < 0.65 else -1), (0.05 + randf() * 0.15) if k < 0.65 else -0.12, Vector3(0, 0, 1))
			polvo(sety(m, 0.05), 3, {"r": 0.3, "sp": 2, "s": 0.9, "T": 1, "op": 0.3})
			if randf() < 0.5:
				escombros(m, 3, {"sp": 3, "up": 3}))


func crater(c: Vector3, R := 2.0, n := 10, hundir := 0.25) -> void:
	var pts := []
	for i in 9:
		var a := i / 9.0 * 6.28
		var r := R * (0.55 + randf() * 0.25)
		pts.append(Vector2(cos(a) * r, sin(a) * r))
	var m := solida(g_shape_suelo(pts), 0x0d0805, {"sombra": false})
	(m.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.global_position = sety(c, 0.014)
	TERR.append(m)
	for i in n:
		var a := float(i) / n * 6.28 + randf() * 0.3
		var p := c + Vector3(cos(a) * R * 0.85, 0, sin(a) * R * 0.85)
		losa(p, R * 0.55 + randf() * 0.3, 0.7 + randf() * 0.4, -a + PI / 2, -(0.35 + randf() * 0.4), 0.08 + randf() * 0.2, Vector3(1, 0, 0))
	for i in roundi(n * 0.5):
		var a := randf() * 6.28
		var r := randf() * R * 0.45
		var p := c + Vector3(cos(a) * r, 0, sin(a) * r)
		losa(p, 0.5 + randf() * 0.4, 0.5 + randf() * 0.4, randf() * 3, (randf() - 0.5) * 0.6, -hundir - randf() * 0.15)
	polvo(sety(c, 0.05), 16, {"r": R * 0.6, "sp": 4, "s": 1.2, "T": 1.4, "op": 0.38})
	escombros(c, 10, {"sp": 5, "up": 5})


func espina(base: Vector3, tp: Vector3, T := 0.12) -> MeshInstance3D:
	var d := tp - base
	var L := d.length()
	var m := piedra_m(g_pico_roca(0.11, L))
	m.global_position = base
	m.quaternion = Quaternion(JY, d.normalized())
	m.scale = Vector3(1, 0.01, 1)
	TERR.append(m)
	fx_t(T, func(u, _dt):
		if is_instance_valid(m):
			m.scale = Vector3(1, maxf(0.01, u), 1))
	escombros(base, 3, {"sp": 3, "up": 3})
	polvo(sety(base, 0.05), 3, {"r": 0.2, "sp": 2, "s": 0.8, "T": 0.8, "op": 0.3})
	return m


func limpiarTerreno(t := 2.5) -> void:
	var ms := TERR.duplicate()
	TERR.clear()
	later(t, func():
		fx_t(1.2, func(_u, _dt):
			for m in ms:
				if is_instance_valid(m):
					m.global_position.y -= 0.012,
			func():
				for m in ms:
					quitar(m)))


func quitarYa(m) -> void:
	TERR.erase(m)
	quitar(m)


# ------------------------------------------------------------ oscuridad: cadenas, manos, tentáculos, charcos
func _mat_sombra() -> StandardMaterial3D:
	var mt := StandardMaterial3D.new()
	mt.albedo_color = cc(0x040206)
	mt.roughness = 0.5
	mt.metallic = 0.35
	mt.emission_enabled = true
	mt.emission = cc(0x24063e)
	mt.emission_energy_multiplier = 0.3
	return mt


func cadena(n := 20) -> Dictionary:
	var mat := _mat_sombra()
	var geo := g_torus(0.075, 0.022, 6, 12)
	var ms := []
	for i in n:
		var m := MeshInstance3D.new()
		m.mesh = geo
		m.material_override = mat
		m.scale = Vector3(1, 1.35, 1)
		C.add_child(m)
		ms.append(m)
	return {"upd": func(a: Vector3, b: Vector3, caida := 0.25):
		var d := b - a
		var L := d.length()
		var N := mini(n, maxi(2, ceili(L / 0.13)))
		for i in n:
			var m = ms[i]
			if not is_instance_valid(m):
				continue
			m.visible = i < N
			if not m.visible:
				continue
			var t := (i + 0.5) / N
			var p := a.lerp(b, t)
			p.y -= sin(t * PI) * caida * minf(1.0, L / 4)
			var t2 := minf(1.0, t + 1.0 / N)
			var p2 := a.lerp(b, t2)
			p2.y -= sin(t2 * PI) * caida * minf(1.0, L / 4)
			m.global_position = p
			var dd := (p2 - p)
			if dd.length() > 1e-5:
				m.quaternion = Quaternion(JY, dd.normalized())
			if i % 2 == 1:
				m.rotate_object_local(JY, PI / 2)
			m.scale = Vector3(1, 1.35, 1),
		"fin": func():
			for m in ms:
				quitar(m),
		"mat": mat}


func manoSombra(escala := 1.0) -> Dictionary:
	var g := Node3D.new()
	var mat := _mat_sombra()
	var palma := MeshInstance3D.new()
	palma.mesh = g_sphere(0.18, 10, 8)
	palma.material_override = mat
	palma.scale = Vector3(1, 0.45, 1.2)
	g.add_child(palma)
	var dedos := []
	for i in 5:
		var pulgar := i == 4
		var base := Node3D.new()
		base.rotation_order = EULER_ORDER_XYZ
		base.position = Vector3(0.17 if pulgar else -0.12 + i * 0.08, 0, 0.02 if pulgar else 0.18)
		base.rotation.y = -1.1 if pulgar else (i - 1.5) * 0.12
		g.add_child(base)
		var f1 := MeshInstance3D.new()
		f1.mesh = g_cone(0.04, 0.2, 6)
		f1.material_override = mat
		f1.rotation.x = PI / 2
		f1.position.z = 0.1
		base.add_child(f1)
		var j := Node3D.new()
		j.position.z = 0.2
		base.add_child(j)
		var f2 := MeshInstance3D.new()
		f2.mesh = g_cone(0.03, 0.22, 6)
		f2.material_override = mat
		f2.rotation.x = PI / 2
		f2.position.z = 0.11
		j.add_child(f2)
		dedos.append([base, j])
	g.scale = Vector3.ONE * escala
	C.add_child(g)
	return {"g": g, "cerrar": func(k: float):
		for i in dedos.size():
			dedos[i][0].rotation.x = k * (0.5 if i == 4 else 0.9)
			dedos[i][1].rotation.x = k * 1.1,
		"fin": func():
			if is_instance_valid(g):
				g.queue_free()}


func tentaculo(_base = null, _largo := 2.6, grosor := 0.16) -> Dictionary:
	var mat := _mat_sombra()
	var st := {"m": null}
	return {"upd": func(pts: Array):
		var mesh := g_tube(pts, 36, grosor, 8, "centripetal", 0.5, 0.88)
		if st["m"] == null:
			var m := MeshInstance3D.new()
			m.material_override = mat
			C.add_child(m)
			st["m"] = m
		if is_instance_valid(st["m"]):
			st["m"].mesh = mesh,
		"fin": func():
			if st["m"] != null:
				quitar(st["m"])}


func curvaTentaculo(base: Vector3, obj: Vector3, t: float, fase: float, enrosca := 1.0) -> Array:
	var pts := []
	for i in 9:
		var k := i / 8.0
		var h := obj - base
		var p := base + h * (k * minf(1.0, t))
		var ond := sin(k * 5 + fase) * 0.25 * (1 - k * 0.5)
		p.x += cos(fase + k * 3) * ond
		p.z += sin(fase + k * 3) * ond
		if k > 0.55 and enrosca != 0:
			var a := fase + k * 11
			var r := 0.32 * enrosca
			p.x = p.x * (1 - (k - 0.55) * 1.5) + (obj.x + cos(a) * r) * (k - 0.55) * 1.5
			p.z = p.z * (1 - (k - 0.55) * 1.5) + (obj.z + sin(a) * r) * (k - 0.55) * 1.5
		pts.append(p)
	return pts


func charcoSombra(p: Vector3, r: float, T: float) -> MeshInstance3D:
	var m := malla(g_circle(1, 40), 0x05000a, {"normal": true, "op": 0})
	m.rotation.x = -PI / 2
	m.global_position = sety(p, 0.03)
	m.scale = Vector3.ONE * r
	fx_t(T, func(u, _dt): op(m, 0.9 * minf(1.0, minf(u * 6, (1 - u) * 5))), func(): quitar(m))
	return m


func espiralLuz(c: Vector3, r: float, h: float, a0: float, y0 := 0.0) -> void:
	var pts := []
	for k in 25:
		var a := a0 + k * 0.32
		var rr := r * (1 - k / 40.0)
		pts.append(Vector3(c.x + cos(a) * rr, y0 + k / 24.0 * h, c.z + sin(a) * rr))
	hebra(pts, {"col": 0xffe6a0, "w": 0.018, "T": 0.6, "len": 0.5, "op": 0.7, "seg": 60})


func oscurecer(x, k: float) -> void:
	if not x.has_meta("col_orig"):
		var l := []
		for mi in x.m.model.find_children("*", "MeshInstance3D", true, false):
			var mt: StandardMaterial3D = (mi as MeshInstance3D).material_override
			if mt:
				l.append([mt, mt.albedo_color])
		x.set_meta("col_orig", l)
	for e in x.get_meta("col_orig"):
		var c0: Color = e[1]
		e[0].albedo_color = Color(c0.r * (1 - k), c0.g * (1 - k), c0.b * (1 - k), c0.a)


func restaurarColor(x) -> void:
	if x.has_meta("col_orig"):
		for e in x.get_meta("col_orig"):
			e[0].albedo_color = e[1]


# ------------------------------------------------------------ paso de los sistemas
func fx_tick(dt: float) -> void:
	_fu_t += dt
	for S in _sys.values():
		var L: Array = S["l"]
		var keep: Array = []
		for s in L:
			s["t"] += dt
			var u: float = s["t"] / s["T"]
			if u >= 1.0:
				continue
			var v: Vector3 = s["v"]
			v.y += s["g"] * dt
			if s["dr"] != 0.0:
				v *= maxf(0.0, 1.0 - s["dr"] * dt)
			s["v"] = v
			s["p"] += v * dt
			keep.append(s)
		L.assign(keep)
		var mm: MultiMesh = S["mm"]
		var n := L.size()
		if n == 0:
			mm.visible_instance_count = 0
			continue
		var buf := PackedFloat32Array()
		buf.resize(mm.instance_count * 20)
		var k := 0
		for s in L:
			var p: Vector3 = s["p"]
			var u: float = s["t"] / s["T"]
			var c: Color = s["c"]
			var o := k * 20
			buf[o] = 1; buf[o + 1] = 0; buf[o + 2] = 0; buf[o + 3] = p.x
			buf[o + 4] = 0; buf[o + 5] = 1; buf[o + 6] = 0; buf[o + 7] = p.y
			buf[o + 8] = 0; buf[o + 9] = 0; buf[o + 10] = 1; buf[o + 11] = p.z
			buf[o + 12] = c.r; buf[o + 13] = c.g; buf[o + 14] = c.b
			buf[o + 15] = s["op"] * (1 - u) * (u * 10 if u < 0.1 else 1.0)
			buf[o + 16] = s["rot"]; buf[o + 17] = s["s0"] + (s["s1"] - s["s0"]) * u; buf[o + 18] = 0; buf[o + 19] = 0
			k += 1
		mm.buffer = buf
		mm.visible_instance_count = n
	if _fu_mm != null:
		_fu_paso(_fu, _fu_mm, dt)
		_fu_paso(_fh, _fh_mm, dt)
	for f in C.todos():
		if f.has_meta("luzE") and C.t_now > float(f.get_meta("luzET", 0.0)):
			var l = f.get_meta("luzE")
			if is_instance_valid(l):
				l.light_energy = 0.0


func fx_limpiar() -> void:
	for S in _sys.values():
		S["l"].clear()
	_fu.clear()
	_fh.clear()


# ---------- aire control: cintas de viento planas con rizos en la punta ----------
const SH_CINTA := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec3 uCol = vec3(0.92, 0.97, 1.0);
uniform float uOp = 0.6;
uniform float uHead = 0.0;
uniform float uLen = 0.5;
uniform float uT = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	float s = UV.x;
	float tail = uHead - uLen;
	// la cinta aparece en la cabeza y se borra por la cola
	float a = smoothstep(tail, tail + uLen * 0.7, s) * (1.0 - smoothstep(uHead - 0.04, uHead, s));
	float across = 1.0 - abs(UV.y * 2.0 - 1.0);
	float borde = smoothstep(0.0, 0.75, across);
	// hebras finas a lo largo, como trazos de pincel
	float hb = n2(vec2(s * 4.0 - uT * 3.0, UV.y * 11.0));
	float hb2 = n2(vec2(s * 9.0 - uT * 5.0, UV.y * 23.0 + 7.0));
	float trazo = 0.35 + 0.65 * smoothstep(0.25, 0.75, hb * 0.6 + hb2 * 0.4);
	ALBEDO = uCol;
	ALPHA = uOp * a * borde * trazo;
}"""

const SH_DISTORSION := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap;
uniform float uK = 0.0;
void fragment() {
	float fr = 1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	float anillo = clamp(fr * (1.0 - fr) * 4.0, 0.0, 1.0);
	vec2 off = NORMAL.xy * anillo * uK * 0.025;
	ALBEDO = texture(scr, SCREEN_UV - off).rgb + vec3(0.85, 0.95, 1.0) * anillo * uK * 0.04;
	ALPHA = 1.0;
}"""


## cinta plana a lo largo de una curva, siempre de cara a la camara
func cinta(pts: Array, o := {}) -> MeshInstance3D:
	var cam: Camera3D = C.get_viewport().get_camera_3d() if C and C.is_inside_tree() else null
	var W := float(o.get("w", 0.08))
	var n := pts.size()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var L := 0.0
	var acc := [0.0]
	for i in range(1, n):
		L += (pts[i] - pts[i - 1]).length()
		acc.append(L)
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	for i in n:
		var p: Vector3 = pts[i]
		var tg: Vector3 = (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var vd: Vector3 = (cam.global_position - p).normalized() if cam else Vector3.UP
		var sd := tg.cross(vd)
		if sd.length_squared() < 1e-4:
			sd = tg.cross(Vector3.UP)
		sd = sd.normalized()
		var s: float = acc[i] / maxf(L, 1e-3)
		# ancha en el medio, fina en el inicio y muy fina en el rizo final
		var w := W * pow(sin(clampf(s, 0.0, 1.0) * PI), 0.55) * (1.0 - 0.55 * s) + W * 0.05
		var pl := p - sd * w
		var pr := p + sd * w
		if i > 0:
			var s0: float = acc[i - 1] / maxf(L, 1e-3)
			st.set_uv(Vector2(s0, 0)); st.add_vertex(prev_l)
			st.set_uv(Vector2(s0, 1)); st.add_vertex(prev_r)
			st.set_uv(Vector2(s, 1)); st.add_vertex(pr)
			st.set_uv(Vector2(s0, 0)); st.add_vertex(prev_l)
			st.set_uv(Vector2(s, 1)); st.add_vertex(pr)
			st.set_uv(Vector2(s, 0)); st.add_vertex(pl)
		prev_l = pl
		prev_r = pr
	var Lc := float(o.get("len", 0.55))
	var m := shader_malla(st.commit(), "cinta", SH_CINTA, {"uHead": -0.01, "uLen": Lc, "uOp": float(o.get("op", 0.6)), "uT": randf() * 5, "uCol": cc(o.get("col", 0xeef8ff))})
	var T := float(o.get("T", 0.45))
	var dl := float(o.get("del", 0.0))
	var vt := {"t": 0.0}
	fx_t(T + dl, func(u, dt):
		if not is_instance_valid(m):
			return
		var tt = u * (T + dl) - dl
		vt["t"] += dt
		var mt: ShaderMaterial = m.material_override
		mt.set_shader_parameter("uT", vt["t"])
		# avanza rapido al inicio y frena (como una rafaga)
		var k := clampf(tt / T, 0.0, 1.0)
		k = 1.0 - pow(1.0 - k, 2.2)
		mt.set_shader_parameter("uHead", -0.01 if tt < 0 else k * (1.0 + Lc)),
		func(): quitar(m))
	return m


## trazo de rafaga: una linea que sale en una direccion y termina enrollandose (el rizo del aire control)
func curvaRizo(a: Vector3, dir: Vector3, L: float, normal: Vector3, o := {}) -> Array:
	dir = dir.normalized()
	var perp := normal.cross(dir).normalized()
	var sg := float(o.get("sentido", 1.0 if randf() < 0.5 else -1.0))
	var recto := float(o.get("recto", 0.6))
	var curva := float(o.get("curva", 0.25)) * (randf() - 0.5)
	var pts := []
	var n1 := 14
	for i in n1:
		var t := i / float(n1 - 1)
		pts.append(a + dir * (L * recto * t) + perp * (sin(t * PI) * curva * L))
	var e: Vector3 = pts[n1 - 1]
	var R := float(o.get("r", L * 0.16))
	var vueltas := float(o.get("vueltas", 1.15))
	var c := e + perp * R * sg
	var n2 := 22
	for i in range(1, n2):
		var t := i / float(n2 - 1)
		var an := -sg * t * vueltas * TAU
		var rr := R * (1.0 - 0.6 * t)
		var v := (e - c).normalized()
		var vr := v.rotated(normal, an)
		pts.append(c + vr * rr)
	return pts


## onda de distorsion del aire (como el calor de un motor): esfera que se abre y deforma lo que hay detras
func distorsion(p: Vector3, r0: float, r1: float, T: float, k := 1.0) -> void:
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 32
	sm.rings = 16
	var m := shader_malla(sm, "distorsion", SH_DISTORSION, {"uK": 0.0})
	m.global_position = p
	fx_t(T, func(u, _dt):
		if not is_instance_valid(m):
			return
		var e := 1.0 - pow(1.0 - u, 2.5)
		m.scale = Vector3.ONE * lerpf(r0, r1, e)
		(m.material_override as ShaderMaterial).set_shader_parameter("uK", k * (1.0 - u) * minf(1.0, u * 10.0)),
		func(): quitar(m))


# ---------- estilo aire control para las habilidades de aire ----------
const SH_CAPA_AIRE := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform sampler2D scr : hint_screen_texture, filter_linear_mipmap;
uniform float uT = 0.0;
uniform float uOp = 0.5;
uniform float uSp = 1.5;
uniform vec3 uC : source_color = vec3(1.0);
uniform sampler2D uN : filter_linear, repeat_enable;
void fragment() {
	float k = clamp(uOp, 0.0, 1.0);
	float fr = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	// el aire deforma lo que hay detras, mas en los bordes
	vec2 off = NORMAL.xy * (0.006 + 0.02 * fr) * k;
	vec3 bg = texture(scr, SCREEN_UV - off).rgb;
	// trazos blancos que giran, como pinceladas de viento
	vec2 q = vec2(UV.x * 3.0 + uT * uSp + UV.y * 1.5, UV.y * 1.6);
	float n = texture(uN, q).r * 0.6 + texture(uN, q * 2.1 + vec2(uT * 0.3, 0.0)).r * 0.4;
	float trazo = smoothstep(0.56, 0.8, n) * sin(UV.y * 3.14159);
	ALBEDO = mix(bg, uC, clamp(trazo * 0.8 * k + fr * fr * 0.1 * k, 0.0, 1.0));
	ALPHA = 1.0;
}"""


## hebra de aire: cinta plana como pincelada (en lugar del tubo redondo)
func hebraAire(pts: Array, o := {}) -> MeshInstance3D:
	return cinta(pts, {"w": clampf(float(o.get("w", 0.012)) * 7.0, 0.06, 0.17), "T": float(o.get("T", 0.45)) * 1.1,
		"del": o.get("del", 0.0), "len": clampf(float(o.get("len", 0.45)) + 0.15, 0.4, 0.9),
		"op": clampf(float(o.get("op", 0.55)) * 1.2, 0.0, 0.9), "col": o.get("col", 0xf2faff)})


## trazo de rafaga de aire: casi siempre termina en un rizo
func curvaRafagaAire(a: Vector3, dir: Vector3, L: float, o := {}) -> Array:
	if randf() < 0.3 or L < 0.8:
		return curvaRecta(a, dir, L, o)
	var d := dir.normalized()
	var nor := JY.cross(d)
	if nor.length_squared() < 0.01:
		nor = Vector3(1, 0, 0)
	nor = nor.normalized() if randf() < 0.5 else JY
	return curvaRizo(a, d, L, nor, {"recto": 0.75, "r": L * (0.06 + randf() * 0.04), "vueltas": 0.7 + randf() * 0.25, "curva": float(o.get("bend", 0.4)) * 0.5})


## capa de viento: el aire se ve como distorsion con trazos blancos, no como una esfera solida
func capaVientoAire(mesh: Mesh, col, o2: float, sp := 1.5) -> MeshInstance3D:
	return shader_malla(mesh, "capa_aire", SH_CAPA_AIRE, {"uT": randf() * 10, "uOp": o2, "uSp": sp, "uC": cc(col)})


func rafagaConoAire(origen: Vector3, dir: Vector3, L: float, ang: float, o := {}) -> void:
	for i in int(o.get("n", 24)):
		var d := dir.rotated(JY, (randf() - 0.5) * 2 * ang)
		d.y += (randf() - 0.5) * float(o.get("vert", 0.1))
		d = d.normalized()
		var a := origen + Vector3((randf() - 0.5) * float(o.get("r", 0.6)), (randf() - 0.3) * float(o.get("h", 1.4)), (randf() - 0.5) * float(o.get("r", 0.6)))
		hebraAire(curvaRafagaAire(a, d, L * (0.55 + randf() * 0.5), {"bend": o.get("bend", 0.6)}), {"w": float(o.get("w", 0.012)) * (0.6 + randf() * 1.2), "T": float(o.get("T", 0.35)) * (0.8 + randf() * 0.4), "del": randf() * float(o.get("esc", 0.12)), "len": 0.3 + randf() * 0.25, "op": float(o.get("op", 0.5)) * (0.6 + randf() * 0.6)})


func remolinoHebrasAire(c: Vector3, r: float, o := {}) -> void:
	var sg := float(o.get("sentido", 1))
	for i in int(o.get("n", 12)):
		var a0 := randf() * 6.28
		var arc := float(o.get("arc", 3.5)) * (0.7 + randf() * 0.6)
		var y0 := float(o.get("y0", -0.6)) + randf() * float(o.get("alto", 1.4))
		var rr := r * (0.75 + randf() * 0.5)
		var pts := []
		for k in 17:
			var t := k / 16.0
			var rad := rr * ((1 - t * 0.75) if o.get("cierra", false) else ((0.4 + t * 0.9) if o.get("abre", false) else 1.0))
			var an := a0 + sg * arc * t
			pts.append(Vector3(c.x + cos(an) * rad, c.y + y0 + float(o.get("sube", 0.0)) * t, c.z + sin(an) * rad))
		hebraAire(pts, {"w": float(o.get("w", 0.012)) * (0.6 + randf() * 1.1), "T": float(o.get("T", 0.45)) * (0.8 + randf() * 0.4), "del": randf() * float(o.get("esc", 0.15)), "len": o.get("len", 0.45), "op": float(o.get("op", 0.5)) * (0.6 + randf() * 0.6)})


# ---------- luz solida: la luz como materia (armas, escudos, espejos, clones) ----------
const LUZ_ORO := Color(1.0, 0.74, 0.22)
const SH_LUZ_SOLIDA := """shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_back, shadows_disabled, fog_disabled;
uniform vec3 uC = vec3(1.0, 0.74, 0.22);
uniform float uOp = 1.0;
uniform float uG = 1.0;
void fragment() {
	// cristal de luz: centro dorado y bordes blancos encendidos
	float fr = 1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	vec3 borde = vec3(1.0, 0.97, 0.88);
	ALBEDO = mix(uC * 1.6, borde * 1.3, pow(fr, 1.2)) * (0.85 + 0.4 * uG);
	ALPHA = uOp * (0.78 + 0.22 * fr);
}"""


## rombo alargado facetado (hoja de daga, punta de lanza, cristal): punta en +Z
static func gRombo(L: float, w: float, th: float, atras := 0.12) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pf := Vector3(0, 0, L)
	var pb := Vector3(0, 0, -L * atras)
	var b := 0.18 * L
	var an := [Vector3(w, 0, b), Vector3(0, th, b), Vector3(-w, 0, b), Vector3(0, -th, b)]
	for i in 4:
		var a: Vector3 = an[i]
		var c: Vector3 = an[(i + 1) % 4]
		st.add_vertex(pf); st.add_vertex(c); st.add_vertex(a)
		st.add_vertex(pb); st.add_vertex(a); st.add_vertex(c)
	st.generate_normals()
	return st.commit()


static func gHex(r: float, th: float) -> CylinderMesh:
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = th
	cm.radial_segments = 6
	cm.rings = 1
	return cm


static func gCaja(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


func luzSolida(mesh: Mesh, op := 1.0) -> MeshInstance3D:
	return shader_malla(mesh, "luz_solida", SH_LUZ_SOLIDA, {"uC": LUZ_ORO, "uOp": op, "uG": 1.0})


func brilloLuz(n: Node3D, I := 1.2, r := 4.0) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = LUZ_ORO
	l.light_energy = I
	l.omni_range = r
	n.add_child(l)
	return l


## la pieza de luz se forma con un destello y crece desde cero
func formarLuz(m: Node3D, T := 0.15) -> void:
	var s0 := m.scale
	m.scale = s0 * 0.01
	spr(m.global_position, 0xfff4d0, 0.35, {"T": 0.25, "s1": 0.7})
	fx_t(T, func(u, _dt):
		if is_instance_valid(m):
			m.scale = s0 * maxf(0.01, u))


## se rompe en astillas de luz que caen y se disuelven
func astillarLuz(m: Node3D, n := 8, s := 0.08) -> void:
	if not is_instance_valid(m):
		return
	var p := m.global_position
	for i in n:
		var a := luzSolida(gRombo(s * (1.0 + randf()), s * 0.35, s * 0.25), 0.9)
		a.global_position = p + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.3
		a.rotation = Vector3(randf(), randf(), randf()) * TAU
		var v := Vector3(randf() - 0.5, randf() * 0.8, randf() - 0.5).normalized() * (2.0 + randf() * 3.0)
		var rv := Vector3(randf(), randf(), randf()) * 12.0
		fx_t(0.5 + randf() * 0.3, func(u, dt):
			if not is_instance_valid(a):
				return
			v.y -= 9.0 * dt
			a.global_position += v * dt
			a.rotation += rv * dt
			op(a, 0.9 * (1.0 - u)),
			func(): quitar(a))
	for i in 5:
		spr(p, 0xffe6a0, 0.08, {"v": Vector3(randf() - 0.5, randf(), randf() - 0.5) * 3.0, "T": 0.5, "s1": 0.0, "g": -4.0})
	spr(p, 0xfff4d0, 0.5, {"T": 0.2, "s1": 0.9, "op": 0.8})
	quitar(m)


## copia de luz del cuerpo de un luchador en su pose actual (o la de un clip en un momento dado)
func clonCuerpoLuz(f, clip := "", tt := 0.0) -> Node3D:
	var M = f.m
	var prev: String = M.cur
	var prev_t: float = M.ap.current_animation_position if M.ap.is_playing() else 0.0
	var prev_sp: float = M.ap.speed_scale
	if clip != "" and M.ap.has_animation(clip):
		M.play_at(clip, tt, 0.0)
	var g := Node3D.new()
	C.add_child(g)
	g.global_transform = M.model.global_transform
	for mi in M.model.find_children("*", "MeshInstance3D", true, false):
		var m3 := mi as MeshInstance3D
		if m3.skin == null or not m3.visible:
			continue
		var am := m3.bake_mesh_from_current_skeleton_pose()
		if am == null:
			continue
		var s := luzSolida(am, 0.85)
		s.reparent(g, false)
		s.transform = M.model.global_transform.affine_inverse() * m3.global_transform
	if clip != "" and prev != "":
		M.play(prev, 0.0, 1.0, true)
		if M.ap.has_animation(prev):
			M.ap.seek(prev_t, true)
		M.ap.speed_scale = prev_sp
	return g


func opGrupo(g: Node3D, v: float) -> void:
	if not is_instance_valid(g):
		return
	for c in g.get_children():
		if c is MeshInstance3D:
			op(c, v)


## vuela de a hasta b (apuntando), dejando un rastro dorado
func vuelaLuz(m: Node3D, a: Vector3, b: Vector3, T: float, fin := Callable()) -> void:
	m.global_position = a
	if a.distance_to(b) > 0.01:
		m.look_at(b, Vector3.UP if absf((b - a).normalized().y) < 0.95 else Vector3.RIGHT, true)
	fx_t(T, func(u, _dt):
		if is_instance_valid(m):
			m.global_position = a.lerp(b, u)
			spr(m.global_position, 0xffd070, 0.22, {"T": 0.22, "s1": 0.0, "op": 0.7}),
		fin)
