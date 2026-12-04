shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;

// Secuencia horneada de simulacion (8 x 8 cuadros) para particulas:
// mezcla suave entre cuadros, volteo al azar, borde suave con el piso y,
// para el humo, una luz falsa de volumen que viene del fuego.
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform float bright = 2.0;
uniform float lit = 0.0;
uniform vec3 amb = vec3(0.32, 0.31, 0.31);
uniform float floor_fade = 0.35;
// Luz ambiente que reciben las partes de humo (sin brillo propio) de las llamas
uniform vec3 amb_add = vec3(0.0);
global uniform vec3 fire_light_pos;
global uniform vec3 fire_light_col;
global uniform float fire_light_e;

varying float seed;
varying float fr;
varying vec3 wpos;

void vertex() {
	seed = fract(float(INSTANCE_ID) * 0.6180339 + 0.21);
	mat4 mw = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	float a = INSTANCE_CUSTOM.x;
	mw = mw * mat4(vec4(cos(a), -sin(a), 0.0, 0.0), vec4(sin(a), cos(a), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	float sx = length(MODEL_MATRIX[0].xyz);
	mat4 sc = mat4(vec4(sx, 0, 0, 0), vec4(0, sx, 0, 0), vec4(0, 0, sx, 0), vec4(0, 0, 0, 1));
	MODELVIEW_MATRIX = VIEW_MATRIX * mw * sc;
	wpos = (mw * sc * vec4(VERTEX, 1.0)).xyz;
	fr = clamp(INSTANCE_CUSTOM.z, 0.0, 1.0) * 63.0;
	if (seed > 0.5) {
		UV.x = 1.0 - UV.x;
	}
}

vec4 cell(float f, vec2 uv, float lod) {
	vec2 o = vec2(mod(f, 8.0), floor(f / 8.0));
	// Margen para que no se mezclen cuadros vecinos, y nivel de detalle
	// limitado: en niveles muy chicos cada cuadro se mezcla con sus vecinos
	vec2 u = clamp(uv, vec2(0.02), vec2(0.98));
	return textureLod(atlas, (u + o) / 8.0, lod);
}

void fragment() {
	vec2 dx = dFdx(UV * 128.0);
	vec2 dy = dFdy(UV * 128.0);
	float lod = clamp(0.5 * log2(max(dot(dx, dx), dot(dy, dy))), 0.0, 2.5);
	float f0 = floor(fr);
	float f1 = min(f0 + 1.0, 63.0);
	vec4 c = mix(cell(f0, UV, lod), cell(f1, UV, lod), fract(fr));
	vec3 rgb = c.rgb;
	if (lit > 0.5) {
		// Normal de una esfera aproximada sobre la imagen, en espacio de vista
		vec2 p = (UV - 0.5) * 2.0;
		vec3 n = normalize(vec3(p.x, -p.y, sqrt(max(0.0, 1.0 - dot(p, p))) + 0.35));
		vec3 lv = (VIEW_MATRIX * vec4(fire_light_pos, 1.0)).xyz - VERTEX;
		float dist = length(lv);
		float diff = max(dot(n, lv / dist) * 0.6 + 0.4, 0.0);
		float att = fire_light_e / (1.0 + dist * dist * 0.35);
		vec3 light = amb + fire_light_col * diff * att * 0.35;
		// El humo es mas oscuro donde es mas denso
		rgb = c.rgb * light * (1.15 - c.a * 0.35);
	}
	float hot = smoothstep(0.02, 0.25, max(c.r, max(c.g, c.b)) / max(c.a, 0.001));
	rgb += amb_add * c.a * (1.0 - hot) / max(bright, 0.001);
	float ff = smoothstep(0.0, floor_fade, wpos.y);
	float ga = COLOR.a * ff;
	ALBEDO = rgb * bright * COLOR.rgb * ga;
	ALPHA = c.a * ga;
}
