shader_type spatial;
render_mode unshaded, depth_test_disabled, depth_draw_never, cull_disabled, blend_mix;
// Aro de vida (afuera) y de ataque (adentro) bajo cada enemigo (RING_FS de la web)
uniform float uHp = 1.0;
uniform float uProg = 0.0;
uniform float uSt = 0.0;
uniform float uChg = 0.0;
uniform float uT = 0.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	p.y = -p.y;
	float r = length(p);
	float a = atan(p.x, p.y);
	float fa = (a < 0.0 ? a + 6.28318 : a) / 6.28318;
	vec4 c = vec4(0.0);
	float ob = smoothstep(0.79, 0.81, r) * (1.0 - smoothstep(0.96, 0.98, r));
	if (ob > 0.0) {
		vec3 hc = fa <= uHp ? vec3(1.0, 0.1, 0.07) : vec3(0.16, 0.04, 0.04);
		c = vec4(hc, ob * 0.95);
	}
	float rim = smoothstep(0.735, 0.75, r) * (1.0 - smoothstep(0.79, 0.81, r));
	c = mix(c, vec4(0.0, 0.0, 0.0, 0.65), rim);
	float ib = smoothstep(0.55, 0.57, r) * (1.0 - smoothstep(0.72, 0.735, r));
	if (ib > 0.0) {
		vec3 col;
		float al = 0.9;
		if (uSt < 0.5) { col = vec3(0.32, 0.3, 0.28); al = 0.5; }
		else if (uSt < 1.5) { col = fa <= uProg ? mix(vec3(1.0, 0.8, 0.12), vec3(1.0, 0.42, 0.06), uChg) : vec3(0.28, 0.22, 0.1); }
		else if (uSt < 2.5) { col = vec3(1.0, 0.66, 0.08) * (1.35 + 0.35 * sin(uT * 38.0)); }
		else { col = vec3(1.0, 0.12, 0.06) * 1.6; }
		c = vec4(mix(c.rgb, col, ib), max(c.a, ib * al));
	}
	if (uSt > 1.5) {
		float g = exp(-pow((r - 0.65) / 0.13, 2.0)) * 0.55;
		vec3 gc = uSt < 2.5 ? vec3(1.0, 0.8, 0.3) : vec3(1.0, 0.15, 0.05);
		c.rgb += gc * g;
		c.a = max(c.a, g);
	}
	if (c.a < 0.01) { discard; }
	ALBEDO = c.rgb;
	ALPHA = c.a;
}
