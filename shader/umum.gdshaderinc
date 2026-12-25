// Benda umum: pakaian, tiang, papan, koin, dan lainnya, dengan cahaya pantul seluruh rute
#include "res://shader/gi.gdshaderinc"
uniform sampler2D warna : source_color, hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_peta : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec4 rona : source_color = vec4(1.0);
uniform vec3 ubin = vec3(1.0);
uniform float kasar = 0.8;
uniform float logam = 0.0;
uniform float kedalaman = 1.0;
uniform float titik = 0.0;
uniform float noda = 0.0;
uniform float serat = 0.0;
uniform float pijar = 0.0;
global uniform float basah;
varying vec3 letak;
varying vec3 dekat;
varying vec3 sisi;

void vertex() {
	UV = UV * ubin.xy;
	letak = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	letak.z -= geser_dunia;
	dekat = VERTEX;
	sisi = abs(NORMAL);
}

void fragment() {
	vec4 c = texture(warna, UV);
#ifdef POTONG
	ALPHA = c.a * rona.a;
	ALPHA_SCISSOR_THRESHOLD = 0.4;
#endif
	vec3 a = c.rgb * rona.rgb * mix(vec3(1.0), COLOR.rgb, titik);
	float k = kasar;
	if (noda > 0.0) {
		vec2 q = (sisi.y > 0.6 ? dekat.xz : (sisi.x > sisi.z ? dekat.zy : dekat.xy)) * 0.45;
		vec3 d = texture(derau, q).rgb;
		vec3 e = texture(derau, q * 0.23 + 0.37).rgb;
		a *= mix(1.0, (0.62 + 0.55 * d.g) * (0.80 + 0.35 * e.r), noda);
		a = mix(a, a * vec3(0.62, 0.50, 0.40), noda * 0.6 * smoothstep(0.60, 0.78, e.g * 0.6 + d.r * 0.45));
		k = clamp(k * mix(1.0, 0.8 + 0.45 * d.r, noda), 0.08, 1.0);
	}
	if (basah > 0.01) {
		float b = _lapis(_kisi(letak + vec3(0.0, 0.45, 0.0)), 0.0).a;
		b = basah * smoothstep(0.30, 0.62, b * b);
		a *= mix(1.0, 0.72, b * (1.0 - logam));
		k = mix(k, max(0.14, k * 0.5), b);
	}
	ALBEDO = a;
	ROUGHNESS = k;
	METALLIC = logam;
	vec3 n = texture(normal_peta, UV).rgb;
	NORMAL_MAP = n;
	NORMAL_MAP_DEPTH = kedalaman;
	vec3 nd = normal_dunia(n, kedalaman, TANGENT, BINORMAL, NORMAL, INV_VIEW_MATRIX);
	vec4 gi = cahaya_pantul(letak, nd);
	EMISSION = a * gi.rgb * (1.0 - logam * 0.75);
	SPECULAR = mix(0.5, 0.25, serat) * mix(0.15, 1.0, smoothstep(0.0, 0.75, gi.a));
	METALLIC *= mix(0.35, 1.0, gi.a);
	// serat kain menangkap cahaya di tepi
	float t = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);
	EMISSION += a * gi.rgb * t * serat * 0.8;
	vec3 ar = arah_pantul(nd, VIEW, INV_VIEW_MATRIX);
	vec3 pantul = pantulan_langit(ar, k) * mix(0.3, 1.0, gi.a) + kilap_lampu(letak, ar, k);
	EMISSION += pantul * mix(vec3((0.04 + 0.4 * t) * (1.0 - k) * (1.0 - k)), a * mix(0.6, 1.0, t), logam);
	EMISSION += a * pijar;
}
