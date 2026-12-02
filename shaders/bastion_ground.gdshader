shader_type spatial;
render_mode cull_back;
// Suelo del bastion (gMat.onBeforeCompile de la web)
uniform sampler2D base_tex : source_color, filter_linear_mipmap_anisotropic;
uniform vec4 base_col : source_color = vec4(1.0);
uniform sampler2D tG1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tG2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tD : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tM : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tG3 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tG4 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tP : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tP2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tMk : filter_linear, repeat_disable;
uniform sampler2D tN1 : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tND : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tNM : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tNP : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tNP2 : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
// Los mismos datos sin pasar a lineal (la web los lee crudos para el ruido)
uniform sampler2D rG1 : filter_linear_mipmap, repeat_enable;
uniform sampler2D rG2 : filter_linear_mipmap, repeat_enable;
uniform sampler2D rM : filter_linear_mipmap, repeat_enable;

void fragment() {
	vec2 vUv = vec2(UV.x, 1.0 - UV.y);
	vec4 gMk = texture(tMk, UV);
	vec2 wu = vUv * 34.0;
	vec3 g1 = texture(tG1, wu).rgb, g1b = texture(tG1, wu * 0.37 + 0.13).rgb, g2 = texture(tG2, wu * 0.8 + 0.5).rgb;
	float nz = texture(rG2, vUv * 2.3).g * 0.6 + texture(rM, vUv * 5.1).r * 0.4;
	vec3 grs = mix(mix(g1, g1b, 0.35), g2, smoothstep(0.32, 0.6, nz) * 0.55);
	float n2 = texture(rM, vUv * 3.3 + 0.17).g, n3 = texture(rG1, vUv * 1.9 + 0.61).r;
	grs = mix(grs, texture(tG3, wu * 0.9 + 0.3).rgb * 1.1, smoothstep(0.5, 0.72, n2) * 0.75);
	grs = mix(grs, texture(tG4, wu * 0.75 + 0.7).rgb * 0.95, smoothstep(0.52, 0.7, n3) * 0.7);
	vec3 drt = texture(tD, wu * 1.15).rgb * vec3(0.92, 0.7, 0.5), mos = texture(tM, wu * 0.9).rgb * 0.9;
	grs *= vec3(0.86, 0.84, 0.74);
	float eR = smoothstep(0.18, 0.62, gMk.r + (nz - 0.5) * 0.35), eG = smoothstep(0.15, 0.6, gMk.g + (nz - 0.5) * 0.3);
	vec3 col = mix(grs, mos, eG);
	col = mix(col, drt, eR);
	vec2 pw = vec2(vUv.x * 2.0 - 1.0, 1.0 - vUv.y * 2.0) * 64.0;
	float pr = length(pw);
	vec3 pc = texture(tP, pw / 2.4).rgb * vec3(1.02, 0.98, 0.92);
	vec3 pc2 = texture(tP2, pw / 2.8).rgb * vec3(0.86, 0.8, 0.7);
	pc = mix(pc2, pc, smoothstep(3.05, 3.35, pr));
	float jl = min(abs(pr - 3.2), abs(pr - 6.5));
	pc *= mix(0.5, 1.0, smoothstep(0.06, 0.16, jl));
	pc *= 0.92 + 0.16 * texture(rG2, pw / 23.0).g;
	col = mix(col, pc, smoothstep(0.3, 0.7, gMk.b));
	ALBEDO = texture(base_tex, UV).rgb * base_col.rgb * col;
	ROUGHNESS = 0.97;
	vec3 n = texture(tN1, vUv * 34.0).xyz;
	vec3 nd = texture(tND, vUv * 39.1).xyz, nm = texture(tNM, vUv * 30.6).xyz;
	n = mix(n, nm, smoothstep(0.15, 0.6, gMk.g));
	n = mix(n, nd, smoothstep(0.18, 0.62, gMk.r));
	vec3 np = pr < 3.2 ? texture(tNP2, pw / 2.8).xyz : texture(tNP, pw / 2.4).xyz;
	n = mix(n, np, smoothstep(0.3, 0.7, gMk.b));
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = 0.9;
}
