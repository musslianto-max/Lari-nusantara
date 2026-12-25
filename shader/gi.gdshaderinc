// Cahaya pantul seluruh rute, hasil penelusuran jalur cahaya: x melintang, y tinggi, s sepanjang rel
// gi_semua: empat lapis bertumpuk (cahaya dasar, arahnya, lampu jalan, arahnya)
uniform sampler2D gi_semua : filter_linear, repeat_disable;
uniform sampler2D langit_pantul : source_color, filter_linear_mipmap, repeat_enable;
// letak badan, anggota gerak, dan kereta saat ini; diisi ulang tiap bingkai
uniform highp sampler2D halang : filter_nearest, repeat_disable;
// 0 tidak menerima, 1 hanya bayangan orang, 2 bayangan orang, kereta, dan rintangan
uniform float terima = 2.0;
global uniform float gi_kuat;
global uniform float geser_dunia;
global uniform float lampu_nyata;
global uniform float kilat;

const vec4 JANGKAU = vec4(0.0, 14.0, 24.0, 40.0);

vec3 _kisi(vec3 p) {
	float ax = abs(p.x);
	float ix = clamp(24.0 + sign(p.x) * (-0.95 + sqrt(0.9025 + 0.26 * ax)) / 0.13, 0.0, 48.0);
	float iy = clamp((-0.55 + sqrt(0.3025 + 0.44 * max(0.0, p.y - 0.35))) / 0.22, 0.0, 8.999);
	return vec3((clamp((-p.z + 10.0) / 1.25, 0.0, 1049.0) + 0.5) / 1050.0, ix + 0.5, iy);
}

vec4 _lapis(vec3 k, float lapis) {
	float l = floor(k.z);
	float v = (lapis * 490.0 + l * 49.0 + k.y) / 1960.0;
	return mix(textureLod(gi_semua, vec2(k.x, v), 0.0), textureLod(gi_semua, vec2(k.x, v + 49.0 / 1960.0), 0.0), k.z - l);
}

// Lampu jalan di dekat pelari memakai lampu sungguhan, yang jauh memakai hasil hitungan
float bagian_nyata(float z) {
	return lampu_nyata * (1.0 - smoothstep(JANGKAU.y, JANGKAU.z, abs(-z - geser_dunia - 5.0)));
}

// Bayangan lembut satu ruas tubuh terhadap arah cahaya r (iquilezles.org, capsule soft shadow)
float _ruas(vec3 ro, vec3 rd, vec3 a, vec3 c, float r, float k) {
	vec3 ba = c - a;
	vec3 oa = ro - a;
	float oad = dot(oa, rd);
	float dba = dot(rd, ba);
	float baba = dot(ba, ba);
	float oaba = dot(oa, ba);
	vec2 th = vec2(-oad * baba + dba * oaba, oaba - oad * dba) / max(baba - dba * dba, 0.0001);
	th.x = max(th.x, 0.02);
	th.y = clamp(th.y, 0.0, 1.0);
	float d = length(a + ba * th.y - ro - rd * th.x) - r;
	float s = clamp(k * d / th.x + 0.5, 0.0, 1.0);
	return s * s * (3.0 - 2.0 * s);
}

float _kotak(vec3 p, vec3 c, vec3 h) {
	vec3 q = abs(p - c) - h;
	return length(max(q, vec3(0.0))) + min(max(q.x, max(q.y, q.z)), 0.0);
}

// x: sisa cahaya terarah, y: sisa cahaya sekitar, setelah terhalang benda bergerak
vec2 terhalang(vec3 p, vec3 n, vec3 d, float tajam) {
	vec2 hasil = vec2(1.0);
	if (terima < 0.5 || abs(-p.z - geser_dunia - 14.0) > JANGKAU.w) {
		return hasil;
	}
	p += n * 0.03;
	float k = mix(1.6, 5.0, tajam);
	for (int o = 0; o < 2; o++) {
		vec4 bola = texelFetch(halang, ivec2(0, 16 + o), 0);
		vec3 m = bola.xyz - p;
		if (bola.w > 0.0 && dot(m, m) < bola.w * bola.w) {
			for (int i = 0; i < 8; i++) {
				vec4 a = texelFetch(halang, ivec2(0, o * 8 + i), 0);
				vec3 c = texelFetch(halang, ivec2(1, o * 8 + i), 0).xyz;
				hasil.x *= _ruas(p, d, a.xyz, c, a.w, k);
				vec3 t = (a.xyz + c) * 0.5 - p;
				float l2 = dot(t, t);
				hasil.y *= 1.0 - clamp(dot(t, n) / sqrt(l2), 0.0, 1.0) * min(0.85, 2.1 * a.w * (a.w + length(c - a.xyz) * 0.5) / l2);
			}
		}
	}
	int banyak = int(texelFetch(halang, ivec2(0, 18), 0).x + 0.5);
	if (terima > 1.5 && banyak > 0) {
		float dekat = 1000.0;
		float ao = 1000.0;
		float s = 1.0;
		float t = 0.10;
		for (int j = 0; j < 7; j++) {
			vec3 q = p + d * t;
			float m = 1000.0;
			for (int i = 0; i < 8; i++) {
				if (i >= banyak) {
					break;
				}
				vec3 c = texelFetch(halang, ivec2(0, 20 + i), 0).xyz;
				vec3 h = texelFetch(halang, ivec2(1, 20 + i), 0).xyz;
				m = min(m, _kotak(q, c, h));
				if (j == 0) {
					ao = min(ao, _kotak(p + n * 0.7, c, h));
				}
			}
			s = min(s, 0.5 + 0.5 * k * m / t);
			if (s < 0.02 || (j == 0 && m > 9.0)) {
				break;
			}
			t += clamp(m, 0.12, 2.2);
		}
		s = clamp(s, 0.0, 1.0);
		hasil.x *= s * s * (3.0 - 2.0 * s);
		hasil.y *= mix(0.28, 1.0, smoothstep(-0.1, 0.72, ao));
	}
	return hasil;
}

vec3 _terang(vec3 w, vec3 d, vec3 n) {
	return w * w * 2.0 * max(0.12, 1.0 + 2.0 * dot(d, n));
}

// p memakai koordinat peta (s = -z), n arah permukaan di dunia. Hasil: cahaya sekitar dan keterbukaan ke langit
vec4 cahaya_pantul(vec3 p, vec3 n) {
	vec3 k = _kisi(p + n * 0.45);
	vec4 w = _lapis(k, 0.0);
	vec3 d = (_lapis(k, 1.0).rgb * 2.0 - 1.0) * vec3(1.0, 1.0, -1.0);
	vec3 e = _terang(w.rgb, d, n);
	float kuat_arah = length(d);
	vec2 h = terhalang(p, n, d / max(kuat_arah, 0.001), kuat_arah);
	e *= mix(1.0, h.x, clamp(kuat_arah * 2.8, 0.0, 0.92)) * h.y;
	float jauh = 1.0 - bagian_nyata(p.z);
	if (jauh > 0.003) {
		vec3 dj = (_lapis(k, 3.0).rgb * 2.0 - 1.0) * vec3(1.0, 1.0, -1.0);
		vec3 ej = _terang(_lapis(k, 2.0).rgb, dj, n) * jauh;
		float kj = length(dj);
		if (dot(ej, ej) > 0.0001) {
			ej *= mix(1.0, terhalang(p, n, dj / max(kj, 0.001), kj).x, 0.9);
		}
		e += ej;
	}
	// tanggapan film: tempat teduh diangkat lebih banyak daripada tempat terang
	float lum = dot(e, vec3(0.3, 0.6, 0.1));
	e = mix(e, vec3(lum), 0.08);
	e *= 1.30 * pow(lum + 0.010, -0.26);
	// sisa cahaya langit malam: mata yang sudah terbiasa gelap masih melihat bentuk
	w.a *= w.a;
	e += vec3(0.075, 0.092, 0.135) * (0.35 + 0.65 * w.a) * (0.75 + 0.25 * n.y) * h.y;
	// kilat menerangi semua yang terbuka ke langit
	e += kilat * vec3(0.62, 0.72, 0.95) * w.a * (0.45 + 0.55 * max(n.y, 0.0));
	return vec4(e * gi_kuat, w.a);
}

vec3 normal_dunia(vec3 peta, float kuat, vec3 t, vec3 b, vec3 n, mat4 balik) {
	vec2 q = (peta.xy * 2.0 - 1.0) * kuat;
	vec3 m = normalize(t * q.x + b * q.y + n * sqrt(max(0.05, 1.0 - dot(q, q))));
	return normalize((balik * vec4(m, 0.0)).xyz);
}

// Pantulan langit ke arah pantul a (ruang dunia); kasar mengaburkan
vec3 pantulan_langit(vec3 a, float kasar) {
	vec3 d = vec3(-0.8141 * a.x - 0.5807 * a.z, a.y, 0.5807 * a.x - 0.8141 * a.z);
	vec2 uv = vec2(atan(d.x, -d.z) * 0.1591549 + 0.5, acos(clamp(d.y, -1.0, 1.0)) * 0.3183099);
	vec3 c = textureLod(langit_pantul, uv, kasar * 7.0).rgb;
	// di bawah cakrawala: tanah dan bangunan
	return mix(vec3(0.012, 0.010, 0.009), c, smoothstep(-0.06, 0.10, a.y)) * 1.12;
}

vec3 arah_pantul(vec3 n_dunia, vec3 lihat, mat4 balik) {
	return reflect(-normalize((balik * vec4(lihat, 0.0)).xyz), n_dunia);
}

// Kilap lampu: arah cahaya utama di kisi dipakai sebagai sumber sorot
vec3 kilap_lampu(vec3 p, vec3 r, float kasar) {
	vec3 k = _kisi(p + vec3(0.0, 0.45, 0.0));
	float tajam = mix(90.0, 4.0, sqrt(kasar));
	vec3 w = _lapis(k, 0.0).rgb;
	vec3 d = (_lapis(k, 1.0).rgb * 2.0 - 1.0) * vec3(1.0, 1.0, -1.0);
	float m = length(d);
	return w * w * 2.0 * m * pow(max(dot(d / max(m, 0.001), r), 0.0), tajam) * tajam * 0.06;
}
