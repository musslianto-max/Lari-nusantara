shader_type spatial;
render_mode unshaded, blend_mix, depth_test_disabled, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
// Bayangan celah dan bayangan sentuh, dihitung dari kedalaman layar
uniform sampler2D dalam : hint_depth_texture, filter_nearest, repeat_disable;
uniform float kuat = 0.72;
uniform vec3 matahari = vec3(0.17, 0.68, -0.71);

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float mentah(vec2 uv) {
	return textureLod(dalam, uv, 0.0).r;
}

vec3 titik(vec2 uv, float d, mat4 balik) {
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec4 p = balik * vec4(uv * 2.0 - 1.0, d * 2.0 - 1.0, 1.0);
#else
	vec4 p = balik * vec4(uv * 2.0 - 1.0, d, 1.0);
#endif
	return p.xyz / p.w;
}

void fragment() {
	float d = mentah(SCREEN_UV);
	vec3 p = titik(SCREEN_UV, d, INV_PROJECTION_MATRIX);
	float jauh = -p.z;
	float hasil = 1.0;
	if (jauh < 60.0) {
		vec2 px = 1.0 / VIEWPORT_SIZE;
		vec3 kx = titik(SCREEN_UV + vec2(px.x, 0.0), mentah(SCREEN_UV + vec2(px.x, 0.0)), INV_PROJECTION_MATRIX) - p;
		vec3 kx2 = p - titik(SCREEN_UV - vec2(px.x, 0.0), mentah(SCREEN_UV - vec2(px.x, 0.0)), INV_PROJECTION_MATRIX);
		vec3 ky = titik(SCREEN_UV + vec2(0.0, px.y), mentah(SCREEN_UV + vec2(0.0, px.y)), INV_PROJECTION_MATRIX) - p;
		vec3 ky2 = p - titik(SCREEN_UV - vec2(0.0, px.y), mentah(SCREEN_UV - vec2(0.0, px.y)), INV_PROJECTION_MATRIX);
		kx = abs(kx.z) < abs(kx2.z) ? kx : kx2;
		ky = abs(ky.z) < abs(ky2.z) ? ky : ky2;
		vec3 n = normalize(cross(kx, ky));
		n = dot(n, p) > 0.0 ? -n : n;
		float acak = fract(52.9829189 * fract(dot(FRAGCOORD.xy, vec2(0.06711056, 0.00583715))));
		float jari = 0.55 + jauh * 0.02;
		float layar = jari / jauh * PROJECTION_MATRIX[1][1] * 0.5;
		float rasio = VIEWPORT_SIZE.y / VIEWPORT_SIZE.x;
		float tutup = 0.0;
		for (int i = 0; i < 16; i++) {
			float r = sqrt((float(i) + acak) / 16.0);
			float s = float(i) * 2.39996 + acak * 0.55;
			vec2 uv = SCREEN_UV + vec2(cos(s) * rasio, sin(s)) * r * min(layar, 0.16);
			vec3 v = titik(uv, mentah(uv), INV_PROJECTION_MATRIX) - p;
			float l2 = dot(v, v);
			tutup += max(0.0, dot(v, n) - 0.018 - 0.006 * jauh) / (l2 + 0.02) * max(0.0, 1.0 - l2 / (jari * jari)) * jari;
		}
		float celah = clamp(1.03 - tutup * 0.088, 0.0, 1.0);
		celah = mix(1.0, celah, 0.85);
		// bayangan sentuh: telusuri pendek ke arah matahari
		float sentuh = 1.0;
		if (jauh < 22.0) {
			vec3 l = normalize((VIEW_MATRIX * vec4(matahari, 0.0)).xyz);
			if (dot(n, l) > 0.35) {
				for (int i = 0; i < 7; i++) {
					vec3 q = p + n * 0.012 + l * (0.02 + 0.26 * (float(i) + acak) / 7.0);
					vec4 k = PROJECTION_MATRIX * vec4(q, 1.0);
					vec2 uv = k.xy / k.w * 0.5 + 0.5;
					float beda = titik(uv, mentah(uv), INV_PROJECTION_MATRIX).z - q.z;
					if (beda > 0.02 && beda < 0.22) {
						sentuh = mix(0.72, 1.0, (float(i) + acak) / 7.0);
						break;
					}
				}
			}
		}
		hasil = mix(celah * sentuh, 1.0, smoothstep(30.0, 60.0, jauh));
	}
	ALBEDO = vec3(0.012, 0.010, 0.009);
	ALPHA = clamp((1.0 - hasil) * kuat, 0.0, 0.92);
}
