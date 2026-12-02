shader_type spatial;
render_mode cull_back;
// Terrenos de la web en coordenadas de mundo (liza y colinas del bastion)
uniform int kind = 0; // 0 liza, 1 colinas del bastion
uniform sampler2D tG1 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tG2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tG3 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tG4 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tS : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tD : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tR : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tR2 : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tSn : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tN1 : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tND : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tNR : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rG1 : filter_linear_mipmap, repeat_enable;
uniform sampler2D rG2 : filter_linear_mipmap, repeat_enable;
uniform sampler2D rS : filter_linear_mipmap, repeat_enable;
varying vec3 vWp;
varying vec3 vWn;

void vertex() {
	vWp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vWn = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

vec3 tri(sampler2D t, vec3 p, vec3 w, float s) {
	return texture(t, p.zy * s).rgb * w.x + texture(t, p.xz * s).rgb * w.y + texture(t, p.xy * s).rgb * w.z;
}

void fragment() {
	vec3 wn = normalize(vWn);
	vec3 bw = pow(abs(wn), vec3(4.0));
	bw /= bw.x + bw.y + bw.z;
	vec2 wu = vWp.xz / 3.76;
	vec3 col;
	vec3 nmap = texture(tN1, wu).xyz;
	if (kind == 0) {
		vec2 bu = vWp.xz / 140.0;
		float nz = texture(rG2, bu * 2.3).g * 0.6 + texture(rS, bu * 5.1).r * 0.4;
		vec3 g1 = texture(tG1, wu).rgb, g1b = texture(tG1, wu * 0.37 + 0.13).rgb, g2 = texture(tG2, wu * 0.8 + 0.5).rgb;
		vec3 grs = mix(mix(g1, g1b, 0.35), g2, smoothstep(0.32, 0.6, nz) * 0.55) * vec3(0.72, 0.74, 0.6);
		float n2 = texture(rG2, bu * 3.7 + 0.13).r, n3 = texture(rG1, bu * 2.1 + 0.51).g;
		grs = mix(grs, texture(tG3, wu * 0.9).rgb * 0.95, smoothstep(0.5, 0.72, n2) * 0.7);
		grs = mix(grs, texture(tG4, wu * 0.75).rgb * 0.85, smoothstep(0.5, 0.7, n3) * 0.75);
		vec3 snd = mix(texture(tD, wu * 1.3).rgb * vec3(0.95, 0.82, 0.64), texture(tS, wu * 0.8).rgb * vec3(0.8, 0.74, 0.6), 0.35 + 0.3 * nz);
		float ex = max(abs(vWp.x) - 47.0, 0.0), ez = max(abs(vWp.z) - 11.5, 0.0);
		float dd = length(vec2(ex, ez)) + (nz - 0.5) * 1.6;
		float lzS = 1.0 - smoothstep(0.0, 2.5, dd);
		float tr = 1.0 - smoothstep(1.2, 2.6, abs(abs(vWp.z) - 2.4) + (nz - 0.5) * 0.6);
		snd = mix(snd, snd * vec3(0.8, 0.74, 0.66), tr * smoothstep(46.0, 40.0, abs(vWp.x)) * 0.6);
		vec3 path = texture(tD, wu * 1.1).rgb * vec3(0.8, 0.7, 0.56);
		float pa2 = 1.0 - smoothstep(1.5, 3.0, abs(vWp.z - sin(vWp.x * 0.03) * 6.0 - 28.0));
		pa2 = max(pa2, 1.0 - smoothstep(1.5, 3.0, abs(vWp.x - sin(vWp.z * 0.04) * 5.0 - 60.0)));
		col = mix(grs, path, pa2 * 0.8 * (1.0 - lzS));
		col = mix(col, snd, lzS);
		vec3 rk = mix(tri(tR, vWp, bw, 1.0 / 27.0), tri(tR2, vWp, bw, 1.0 / 33.0), smoothstep(0.35, 0.7, texture(rG2, vWp.xz / 310.0).g));
		float lzR = smoothstep(0.25, 0.5, 1.0 - wn.y) * smoothstep(4.0, 12.0, vWp.y);
		col = mix(col, rk * 0.85, lzR);
		nmap = mix(nmap, texture(tND, vWp.xz / 4.1).xyz, lzS);
		nmap = mix(nmap, normalize(texture(tNR, vWp.xz / 27.0).xyz * 2.0 - 1.0 + vec3(0.0, 0.0, 0.6)) * 0.5 + 0.5, lzR);
		ROUGHNESS = 0.96;
	} else {
		vec2 bu = vWp.xz / 128.0;
		float slope = 1.0 - wn.y;
		vec3 g1 = texture(tG1, wu).rgb, g1b = texture(tG1, wu * 0.37 + 0.13).rgb, g2 = texture(tG2, wu * 0.8 + 0.5).rgb;
		float nz = texture(rG2, bu * 2.3).g * 0.6 + texture(rS, bu * 5.1).r * 0.4;
		vec3 grs = mix(mix(g1, g1b, 0.35), g2, smoothstep(0.32, 0.6, nz) * 0.55) * vec3(0.7, 0.7, 0.6);
		float n2 = texture(rG2, bu * 3.7 + 0.13).r, n3 = texture(rG1, bu * 2.1 + 0.51).g;
		grs = mix(grs, texture(tG3, wu * 0.9).rgb * 0.95, smoothstep(0.5, 0.72, n2) * 0.7);
		grs = mix(grs, texture(tG4, wu * 0.75).rgb * 0.85, smoothstep(0.5, 0.7, n3) * 0.75);
		vec3 dry = texture(tS, wu * 0.7).rgb * 0.62;
		vec3 rk = mix(tri(tR, vWp, bw, 1.0 / 9.0), tri(tR2, vWp, bw, 1.0 / 11.0) * 0.85, smoothstep(0.35, 0.7, texture(rG2, bu * 1.3 + 0.4).r));
		rk = mix(rk, tri(tR, vWp, bw, 1.0 / 37.0), 0.35);
		vec3 sn = tri(tSn, vWp, bw, 1.0 / 8.0) * 1.05;
		float tD_ = smoothstep(10.0, 24.0, vWp.y + (nz - 0.5) * 14.0) * 0.7;
		float tR_ = max(smoothstep(0.3, 0.52, slope + (nz - 0.5) * 0.2), smoothstep(26.0, 44.0, vWp.y + (nz - 0.5) * 16.0));
		float tSn_ = smoothstep(88.0, 104.0, vWp.y + (nz - 0.5) * 22.0) * (1.0 - smoothstep(0.45, 0.72, slope));
		col = mix(grs, dry, tD_);
		col = mix(col, rk, tR_);
		col = mix(col, sn, tSn_);
		nmap = mix(nmap, texture(tNR, vWp.xz / 9.0).xyz, clamp(tR_, 0.0, 1.0));
		ROUGHNESS = 0.95;
	}
	ALBEDO = col;
	NORMAL_MAP = nmap;
	NORMAL_MAP_DEPTH = 0.9;
}
