shader_type spatial;
// Piedra del altar (propPut de la web): textura de altar mezclada con musgo abajo
uniform sampler2D t_c : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_mo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint = vec3(0.95, 0.93, 0.9);
uniform float rep = 0.5;
varying float wy;
void vertex() {
	wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}
void fragment() {
	vec2 uv = UV * rep;
	vec3 c = texture(t_c, uv).rgb;
	vec3 m = texture(t_mo, uv).rgb;
	ALBEDO = mix(m, c, smoothstep(0.35, 0.95, wy)) * tint;
	NORMAL_MAP = texture(t_n, uv).rgb;
	ROUGHNESS = 0.9;
	METALLIC = 0.0;
}
