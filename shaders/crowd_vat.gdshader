shader_type spatial;
render_mode cull_disabled;
// Multitud animada por vertices (crMat de la web): cada soldado mezcla dos cuadros
// horneados segun INSTANCE_CUSTOM (cuadro A, cuadro B, mezcla).
uniform highp sampler2D tPos : filter_nearest;
uniform highp sampler2D tNor : filter_nearest;
uniform int rows = 1;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_tex = false;
uniform float rough = 0.78;
uniform float metal = 0.12;

ivec2 crc(int id, float f) {
	return ivec2(id % 1024, id / 1024 + int(f + 0.5) * rows);
}

varying float v_dk;

void vertex() {
	int id = VERTEX_ID;
	v_dk = INSTANCE_CUSTOM.w;
	vec3 pa = texelFetch(tPos, crc(id, INSTANCE_CUSTOM.x), 0).xyz;
	vec3 pb = texelFetch(tPos, crc(id, INSTANCE_CUSTOM.y), 0).xyz;
	VERTEX = mix(pa, pb, INSTANCE_CUSTOM.z);
	vec3 na = texelFetch(tNor, crc(id, INSTANCE_CUSTOM.x), 0).xyz;
	vec3 nb = texelFetch(tNor, crc(id, INSTANCE_CUSTOM.y), 0).xyz;
	NORMAL = normalize(mix(na, nb, INSTANCE_CUSTOM.z));
}

void fragment() {
	vec3 c = albedo.rgb;
	if (has_tex) {
		c *= texture(tex, UV).rgb;
	}
	// Los caidos se ven mas oscuros (tinte 0.6 de la web)
	ALBEDO = c * (1.0 - 0.4 * v_dk);
	ROUGHNESS = rough;
	METALLIC = metal;
}
