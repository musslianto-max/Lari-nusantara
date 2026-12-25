// Isi udara di sekitar kamera: debu, hujan, percik, kabut rendah, dan daun terbang.
// Letaknya dihitung di shader dari nomor butir, jadi ribuan butir cukup satu perintah gambar
#include "res://shader/gi.gdshaderinc"
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform int jenis = 0;
uniform float laju = 0.0;
uniform vec4 peron = vec4(25.0, 287.0, 92.0, 386.0);
global uniform float hujan;
global uniform float debu_udara;
global uniform float kabut;
global uniform float angin;
varying vec3 sinar;
varying float pudar;
varying float acak;
varying float daur;

vec3 hash3(float n) {
	return fract(sin(vec3(n * 12.9898, n * 78.233 + 3.1, n * 37.719 + 7.7)) * vec3(43758.5453, 22578.1459, 19642.3490));
}

// cahaya di titik udara, termasuk dari lampu jalan
vec3 cahaya_udara(vec3 p) {
	vec3 k = _kisi(p);
	vec3 a = _lapis(k, 0.0).rgb;
	vec3 b = _lapis(k, 2.0).rgb;
	return (a * a + b * b) * 2.0 + vec3(0.018, 0.022, 0.032) + kilat * vec3(0.5, 0.6, 0.8);
}

void vertex() {
	float id = float(INSTANCE_ID);
	vec3 h = hash3(id + 1.0);
	vec3 mata = CAMERA_POSITION_WORLD;
	vec3 kotak = vec3(15.0, 7.0, 30.0);
	vec3 gerak = vec3(0.0);
	acak = h.x;
	daur = 0.0;
	if (jenis == 0) {
		kotak = vec3(11.0, 5.5, 22.0);
		gerak = vec3(0.25 + angin * 2.4, 0.04, 0.15) * TIME + 0.35 * vec3(sin(TIME * 0.7 + h.x * 40.0), sin(TIME * 0.5 + h.y * 40.0), cos(TIME * 0.6 + h.z * 40.0));
	} else if (jenis == 1) {
		kotak = vec3(17.0, 10.0, 26.0);
		gerak = vec3(1.2 + angin * 2.6, -(11.0 + 4.0 * h.y), 0.0) * TIME;
	} else if (jenis == 2) {
		kotak = vec3(9.0, 0.0, 20.0);
		float t = TIME * (1.7 + h.z) + h.x * 9.0;
		daur = fract(t);
		h = hash3(id + floor(t) * 131.0 + 5.0);
	} else if (jenis == 3) {
		kotak = vec3(34.0, 0.9, 64.0);
		gerak = vec3(0.35 + angin * 1.2, 0.0, 0.1) * TIME;
	} else {
		kotak = vec3(18.0, 4.5, 30.0);
		gerak = vec3(2.2 + angin * 5.0, -0.35, 0.6) * TIME + vec3(0.0, 0.5 * sin(TIME * 2.0 + h.x * 30.0), 0.0);
	}
	vec3 q = h * kotak * 7.0 + gerak;
	q.z += geser_dunia;
	vec3 p;
	p.x = mod(q.x, kotak.x) - kotak.x * 0.5 + mata.x;
	p.y = kotak.y > 0.0 ? mod(q.y, kotak.y) + (jenis == 1 ? mata.y - 3.6 : 0.05) : 0.07;
	p.z = mod(q.z, kotak.z) - kotak.z + (jenis == 3 ? -3.0 : mata.z - 0.4);
	vec3 peta = p - vec3(0.0, 0.0, geser_dunia);
	sinar = cahaya_udara(peta);
	// butir yang diterangi dari belakang tampak lebih cerah daripada permukaan
	sinar = jenis == 1 || jenis == 2 ? sinar * 1.5 + vec3(0.075, 0.085, 0.105) : (jenis == 0 ? sinar * 5.0 + vec3(0.16, 0.15, 0.14) : sinar * 2.2 + vec3(0.130, 0.135, 0.155));
	vec3 ke = p - mata;
	float jauh = length(ke);
	vec3 pandang = ke / max(jauh, 0.01);
	// di bawah atap peron tidak kena hujan
	float s = -peta.z;
	float atap = step(3.7, abs(p.x)) * step(p.y, 6.0) * (p.x < 0.0 ? step(peron.x, s) * step(s, peron.y) : step(peron.z, s) * step(s, peron.w));
	vec3 kanan = normalize(cross(pandang, vec3(0.0, 1.0, 0.0)));
	vec3 atas = cross(kanan, pandang);
	vec2 v = VERTEX.xy;
	if (jenis == 0) {
		float u = mix(0.010, 0.032, h.y * h.y) * (1.0 + jauh * 0.09);
		VERTEX = p + (kanan * v.x + atas * v.y) * u;
		pudar = debu_udara * smoothstep(0.7, 2.2, jauh) * smoothstep(20.0, 9.0, jauh) * (0.45 + 0.55 * sin(TIME * (1.0 + h.z * 2.0) + h.x * 60.0));
	} else if (jenis == 1) {
		// garis hujan searah kecepatannya terhadap kamera yang ikut melaju
		vec3 arah = normalize(vec3(1.2 + angin * 2.6, -(11.0 + 4.0 * h.y), laju * 0.55));
		vec3 sisi = normalize(cross(arah, pandang));
		VERTEX = p + arah * v.y * mix(0.16, 0.34, h.z) + sisi * v.x * (0.0042 + jauh * 0.0009);
		pudar = step(h.x, hujan) * (0.4 + 0.6 * hujan) * smoothstep(0.8, 2.5, jauh) * smoothstep(26.0, 14.0, jauh) * (1.0 - atap);
	} else if (jenis == 2) {
		float u = mix(0.03, 0.10, daur) * mix(0.7, 1.4, h.y);
		VERTEX = p + kanan * v.x * u + vec3(0.0, 1.0, 0.0) * (v.y * 0.7 + 0.7) * u;
		pudar = step(h.x, hujan) * (1.0 - daur) * smoothstep(18.0, 8.0, jauh) * (1.0 - atap) * step(abs(p.x), 9.0);
	} else if (jenis == 3) {
		VERTEX = p + vec3(kanan.x, 0.0, kanan.z) * v.x * 6.5 + vec3(0.0, 1.0, 0.0) * (v.y * 1.5 + 0.9);
		pudar = kabut * smoothstep(5.0, 13.0, jauh) * smoothstep(64.0, 40.0, jauh);
	} else {
		float a = TIME * (3.0 + h.x * 4.0) + h.y * 30.0;
		vec3 x = vec3(cos(a), sin(a * 0.7), sin(a));
		vec3 y = normalize(cross(x, vec3(0.3, 0.9, 0.2)));
		VERTEX = p + (x * v.x + y * v.y * 0.5) * 0.055;
		pudar = step(h.z, angin * 1.1 - 0.15) * smoothstep(1.0, 2.5, jauh) * smoothstep(28.0, 18.0, jauh);
	}
	if (pudar <= 0.001) {
		VERTEX = vec3(0.0, -500.0, 0.0);
	}
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	vec3 w = vec3(1.0);
	float a = 0.0;
	if (jenis == 0) {
		a = smoothstep(1.0, 0.0, r);
		a *= a * 0.85 * pudar;
		w = vec3(1.0, 0.93, 0.82);
	} else if (jenis == 1) {
		a = (1.0 - q.x * q.x) * smoothstep(1.0, 0.2, abs(q.y)) * 0.62 * pudar;
		w = vec3(0.85, 0.93, 1.0) * 1.15;
	} else if (jenis == 2) {
		// mahkota percikan: tetes kecil terlempar membentuk lengkung
		float t = q.x * 0.5 + 0.5;
		float y = (1.0 - UV.y);
		float tinggi = (0.25 + 0.7 * daur) * (0.35 + 1.3 * abs(q.x)) * (1.25 - abs(q.x));
		float butir = 0.5 + 0.5 * sin(t * 38.0 + acak * 50.0);
		a = smoothstep(0.16, 0.0, abs(y - tinggi)) * butir * 0.65 * pudar;
		w = vec3(0.88, 0.95, 1.0);
	} else if (jenis == 3) {
		float n = texture(derau, UV * vec2(0.55, 0.22) + vec2(acak * 7.0 + TIME * 0.012, acak * 3.0)).r * 0.6 + texture(derau, UV * vec2(1.3, 0.5) - vec2(TIME * 0.02, acak)).g * 0.4;
		a = smoothstep(1.0, 0.15, r) * smoothstep(0.28, 0.66, n) * 0.60 * pudar;
		w = vec3(0.85, 0.90, 1.0);
	} else {
		a = step(abs(q.y), (1.0 - q.x * q.x) * 0.9) * pudar;
		w = mix(vec3(0.42, 0.30, 0.10), vec3(0.20, 0.28, 0.09), acak);
	}
	ALBEDO = w * sinar;
	ALPHA = a;
}
