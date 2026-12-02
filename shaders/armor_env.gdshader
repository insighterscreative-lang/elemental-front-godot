shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_default, cull_back;
// Reflejo del cielo de la armadura (ARMOR_ENV de la web, envMapIntensity 0.85)
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D env_tex : source_color, filter_linear_mipmap, repeat_disable;
uniform float env_k = 0.85;
uniform float metal = 0.5;
uniform float lod = 3.5;

void fragment() {
	vec3 a = texture(albedo_tex, UV).rgb * albedo.rgb;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 v = normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz);
	vec3 r = reflect(-v, n);
	vec2 uv = vec2(atan(r.z, r.x) / (2.0 * PI) + 0.5, acos(clamp(r.y, -1.0, 1.0)) / PI);
	vec3 env = textureLod(env_tex, uv, lod).rgb;
	vec3 f0 = mix(vec3(0.04), a, metal);
	float nv = clamp(dot(n, v), 0.0, 1.0);
	vec3 fr = f0 + (max(vec3(1.0 - 0.48), f0) - f0) * pow(1.0 - nv, 5.0);
	ALBEDO = env * fr * env_k;
}
