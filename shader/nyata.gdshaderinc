// Bahan nyata: kaca memantulkan langit, celah gelap, noda, lumut, dan variasi supaya tekstur tidak tampak berulang
#include "res://shader/gi.gdshaderinc"
uniform sampler2D warna : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_peta : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D bahan : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float ukuran = 1.0;
uniform float kedalaman = 1.0;
uniform float logam = 0.0;
uniform float kusam = 1.0;
uniform float terang = 1.0;
uniform float lumut = 0.0;
uniform float pijar = 0.0;
global uniform float basah;
global uniform float hujan;
varying vec3 letak;
varying vec3 arah;

// Riak tetes hujan di genangan: cincin yang membesar di tiap petak
vec2 riak(vec2 p) {
	vec2 h = vec2(0.0);
	for (int i = 0; i < 2; i++) {
		vec2 u = p * (3.1 + float(i) * 1.7) + float(i) * 7.3;
		vec2 c = floor(u);
		float a = fract(sin(dot(c, vec2(127.1, 311.7))) * 43758.5453);
		float t = fract(TIME * (0.9 + a * 0.5) + a * 9.0);
		vec2 q = fract(u) - 0.5 - (vec2(a, fract(a * 17.0)) - 0.5) * 0.4;
		float r = length(q);
		float s = sin((r - t * 0.45) * 42.0) * smoothstep(0.09, 0.0, abs(r - t * 0.45)) * (1.0 - t);
		h += q / max(r, 0.01) * s;
	}
	return h;
}

void vertex() {
	letak = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	letak.z -= geser_dunia;
	arah = normalize(mat3(MODEL_MATRIX) * NORMAL);
}

void fragment() {
#ifdef PETA_DUNIA
	vec3 tegak = abs(arah);
	vec2 uv = tegak.y > 0.6 ? letak.xz : (tegak.x > tegak.z ? letak.zy : letak.xy);
	uv *= ukuran;
	vec3 sx = tegak.y > 0.6 || tegak.z >= tegak.x ? vec3(1.0, 0.0, 0.0) : vec3(0.0, 0.0, 1.0);
	vec3 sy = tegak.y > 0.6 ? vec3(0.0, 0.0, -1.0) : vec3(0.0, 1.0, 0.0);
	TANGENT = normalize((VIEW_MATRIX * vec4(sx, 0.0)).xyz);
	BINORMAL = normalize((VIEW_MATRIX * vec4(sy, 0.0)).xyz);
#else
	vec2 uv = UV * ukuran;
#endif
	vec3 d1 = texture(derau, letak.xz * 0.021 + letak.y * 0.013).rgb;
	vec3 d2 = texture(derau, letak.xz * 0.17 + letak.y * 0.11).rgb;
#ifdef TANPA_ULANG
	// dua potongan tekstur digeser acak lalu dicampur, sehingga pola ulang hilang
	float bagi = texture(derau, letak.xz * 0.035).r * 8.0;
	float ke = floor(bagi);
	vec2 u1 = uv + sin(vec2(3.0, 7.0) * ke);
	vec2 u2 = uv + sin(vec2(3.0, 7.0) * (ke + 1.0));
	vec2 dx = dFdx(uv);
	vec2 dy = dFdy(uv);
	vec4 c1 = textureGrad(warna, u1, dx, dy);
	vec4 c2 = textureGrad(warna, u2, dx, dy);
	float cp = smoothstep(0.35, 0.65, bagi - ke - 0.4 * (c1.g - c2.g));
	vec4 c = mix(c1, c2, cp);
	vec3 n = mix(textureGrad(normal_peta, u1, dx, dy).rgb, textureGrad(normal_peta, u2, dx, dy).rgb, cp);
	vec3 b = mix(textureGrad(bahan, u1, dx, dy).rgb, textureGrad(bahan, u2, dx, dy).rgb, cp);
#else
	vec4 c = texture(warna, uv);
	vec3 n = texture(normal_peta, uv).rgb;
	vec3 b = texture(bahan, uv).rgb;
#endif
	vec3 cat = pow(COLOR.rgb, vec3(1.35));
#ifdef TANPA_WARNA_TITIK
	cat = vec3(1.0);
#endif
	float kaca = b.r;
	vec3 dasar = c.rgb * cat * terang;
	dasar *= mix(0.80, 1.18, d1.r) * mix(0.90, 1.10, d2.g);
	float abu = dot(dasar, vec3(0.3, 0.6, 0.1));
	dasar = mix(dasar, vec3(abu) * vec3(1.05, 1.0, 0.90), 0.16 * d1.g);
#ifdef DINDING
	// cipratan tanah dan lembap di kaki tembok, debu yang luntur dari atas
	float kaki = (1.0 - smoothstep(0.05, 1.1 + d2.r * 0.9, letak.y)) * step(-0.3, letak.y);
	dasar = mix(dasar, dasar * vec3(0.52, 0.47, 0.38), kaki * 0.75 * (1.0 - kaca));
	float luntur = texture(derau, vec2((letak.x + letak.z) * 0.21, letak.y * 0.035)).b;
	dasar *= 1.0 - 0.30 * smoothstep(0.50, 0.80, luntur) * (1.0 - kaca);
#endif
	float hijau = lumut * smoothstep(0.52, 0.78, d2.g * 0.6 + d1.r * 0.5) * max(0.0, arah.y);
	dasar = mix(dasar, vec3(0.055, 0.062, 0.030), hijau);
	float celah = b.g;
	dasar *= mix(0.62, 1.0, celah);
	// kaca: gelap di dalam, memantulkan langit, tidak rata sempurna antar daun jendela
	vec2 oleng = (texture(derau, letak.zy * 0.13 + letak.x * 0.07).rg - 0.5) * 0.10;
	n = mix(n, vec3(0.5 + oleng, 1.0), kaca);
	// basah: permukaan yang kena hujan menggelap dan mengilap, cekungan tanah tergenang
	float air = 0.0;
	float genang = 0.0;
	if (basah > 0.01) {
		float buka_langit = _lapis(_kisi(letak + arah * 0.45), 0.0).a;
		air = basah * smoothstep(0.30, 0.62, buka_langit * buka_langit) * (0.35 + 0.65 * smoothstep(-0.2, 0.7, arah.y)) * (1.0 - kaca);
#ifdef TANPA_ULANG
		float cekung = d1.r * 0.62 + d2.r * 0.38 - 0.12 * b.g;
#ifdef PETA_DUNIA
		genang = smoothstep(0.47, 0.54, cekung) * 0.55;
#else
		genang = smoothstep(0.40, 0.47, cekung);
#endif
		genang *= smoothstep(0.35, 0.95, air) * smoothstep(0.9, 0.98, arah.y);
		vec2 rk = riak(letak.xz) * hujan * 0.16;
		n = mix(n, vec3(0.5 + rk, 1.0), genang);
#endif
		dasar *= mix(1.0, 0.56, air * (1.0 - logam));
		dasar = mix(dasar, dasar * 0.45, genang);
	}
	ALBEDO = mix(dasar, dasar * 0.45, kaca);
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = kedalaman;
	ROUGHNESS = clamp(mix(b.b * kusam * mix(0.86, 1.10, d2.r) + hijau * 0.2, 0.07, kaca), 0.05, 1.0);
	ROUGHNESS = mix(ROUGHNESS, max(0.16, ROUGHNESS * 0.42), air);
	ROUGHNESS = mix(ROUGHNESS, 0.05, genang);
	METALLIC = mix(logam, 0.0, kaca);
	SPECULAR = mix(0.40, 1.0, kaca);
	vec3 nd = normal_dunia(n, kedalaman, TANGENT, BINORMAL, NORMAL, INV_VIEW_MATRIX);
	vec4 gi = cahaya_pantul(letak, nd);
	EMISSION = ALBEDO * gi.rgb * mix(0.45, 1.0, celah) * (1.0 - logam * 0.6);
	// pantulan langit hanya muncul di tempat yang terbuka ke langit
	float buka = mix(0.30, 1.0, smoothstep(0.0, 0.75, gi.a)) * mix(0.5, 1.0, celah);
	SPECULAR *= buka;
	// pantulan menguat pada sudut landai
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);
	vec3 ar = arah_pantul(nd, VIEW, INV_VIEW_MATRIX);
	vec3 pantul = pantulan_langit(ar, ROUGHNESS * (1.0 - kaca)) * buka + kilap_lampu(letak, ar, mix(ROUGHNESS, 0.15, kaca));
	EMISSION += pantul * mix(0.04 + 0.5 * f, 1.0, logam) * mix(vec3(1.0), ALBEDO, logam) * (1.0 - ROUGHNESS) * (1.0 - ROUGHNESS) * (1.0 - kaca);
	EMISSION = mix(EMISSION, dasar * 0.35 * gi.rgb + pantul * vec3(0.88, 0.96, 1.0) * (0.30 + 0.68 * f), kaca);
	EMISSION += pantul * (0.05 + 0.85 * f) * genang;
	ALBEDO = mix(ALBEDO, vec3(0.02), kaca);
	EMISSION += c.rgb * cat * pijar;
#ifdef DINDING
	// jendela: sebagian padam, sebagian lampu kuning, sedikit cahaya televisi
	float nyala = step(0.42, COLOR.a) * step(COLOR.a, 0.95);
	vec3 rona_lampu = COLOR.a < 0.80 ? mix(vec3(1.0, 0.50, 0.18), vec3(1.0, 0.72, 0.42), fract(COLOR.a * 23.0)) : vec3(0.45, 0.66, 1.0) * (0.8 + 0.2 * sin(TIME * 7.0 + COLOR.a * 400.0));
	float dalam = 0.55 + 1.5 * dot(c.rgb, vec3(0.33)) + 0.35 * smoothstep(0.0, 1.0, d2.r);
	EMISSION += kaca * nyala * rona_lampu * dalam * mix(0.75, 1.6, fract(COLOR.a * 57.0));
#endif
#ifdef WARNA
	// alfa 0: lampu menyala; 0,3 dan 0,6: lampu palang yang berkedip bergantian
	// cat kuning peringatan memantulkan cahaya
	EMISSION += cat * (COLOR.r > 0.9 && COLOR.g < 0.75 && COLOR.b < 0.1 ? 0.42 : 0.035);
	float al = COLOR.a;
	if (al < 0.15) {
		EMISSION = COLOR.rgb * 5.0;
	} else if (al < 0.8) {
		EMISSION = COLOR.rgb * (step(0.5, fract(TIME * 0.8 + (al < 0.45 ? 0.0 : 0.5))) * 5.0 + 0.05);
	}
#endif
#ifdef KERETA
	EMISSION += c.rgb * cat * vec3(0.27, 0.28, 0.32) * (1.0 - kaca);
	// lampu depan lokomotif, lampu belakang, dan kabin penumpang yang terang
	vec2 q = UV * 2048.0;
	float t = dot(c.rgb, vec3(0.33));
	if (q.x < 512.0 && q.y < 440.0 && t > 0.45 && ((q.y < 66.0 && q.x > 204.0 && q.x < 308.0) || (q.y > 388.0 && q.y < 428.0 && (q.x < 74.0 || q.x > 404.0)))) {
		EMISSION += vec3(1.0, 0.90, 0.70) * 7.0;
	}
	if (q.x < 1024.0 && q.y > 390.0 && q.y < 440.0 && c.r > 0.16 && c.r > 2.6 * c.g) {
		EMISSION += vec3(1.0, 0.05, 0.02) * 2.2;
	}
	if (kaca > 0.5 && ((q.y > 896.0 && q.y < 1280.0) || (q.y < 512.0 && q.x > 512.0 && q.x < 1024.0))) {
		EMISSION += vec3(1.0, 0.80, 0.52) * (0.7 + 0.5 * d2.g) * mix(0.5, 1.0, smoothstep(980.0, 1060.0, q.y));
	}
#endif
}
