// Cahaya pantul seluruh rute, hasil penelusuran jalur cahaya: x melintang, y tinggi, s sepanjang rel
uniform sampler2D gi_warna : filter_linear, repeat_disable;
uniform sampler2D gi_arah : filter_linear, repeat_disable;
uniform sampler2D langit_pantul : source_color, filter_linear_mipmap, repeat_enable;
global uniform float gi_kuat;

// p memakai koordinat peta (s = -z), n arah permukaan di dunia. Hasil: cahaya sekitar dan keterbukaan ke langit
vec4 cahaya_pantul(vec3 p, vec3 n) {
	p += n * 0.45;
	float ax = abs(p.x);
	float kx = (-0.95 + sqrt(0.9025 + 0.26 * ax)) / 0.13;
	float ix = clamp(24.0 + sign(p.x) * kx, 0.0, 48.0);
	float iy = clamp((-0.55 + sqrt(0.3025 + 0.44 * max(0.0, p.y - 0.35))) / 0.22, 0.0, 8.999);
	float is = clamp((-p.z + 10.0) / 1.25, 0.0, 1049.0);
	float l = floor(iy);
	vec2 a = vec2((is + 0.5) / 1050.0, (l * 49.0 + ix + 0.5) / 490.0);
	vec2 b = a + vec2(0.0, 49.0 / 490.0);
	float f = iy - l;
	vec4 w = mix(textureLod(gi_warna, a, 0.0), textureLod(gi_warna, b, 0.0), f);
	vec3 d = mix(textureLod(gi_arah, a, 0.0).rgb, textureLod(gi_arah, b, 0.0).rgb, f) * 2.0 - 1.0;
	d.z = -d.z;
	w *= w;
	// harmonik bola tingkat satu: sisi yang menghadap sumber pantulan lebih terang
	float arah_cahaya = max(0.12, 1.0 + 2.0 * dot(d, n));
	vec3 e = w.rgb * 2.0 * arah_cahaya;
	// tanggapan film: tempat teduh diangkat lebih banyak daripada tempat terang
	float lum = dot(e, vec3(0.3, 0.6, 0.1));
	e = mix(e, vec3(lum) * vec3(1.0, 1.0, 1.0), 0.08);
	e *= 1.30 * pow(lum + 0.010, -0.26);
	// sisa cahaya langit malam: mata yang sudah terbiasa gelap masih melihat bentuk
	e += vec3(0.075, 0.092, 0.135) * (0.35 + 0.65 * w.a) * (0.75 + 0.25 * n.y);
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
	float ax = abs(p.x);
	float ix = clamp(24.0 + sign(p.x) * (-0.95 + sqrt(0.9025 + 0.26 * ax)) / 0.13, 0.0, 48.0);
	float l = floor(clamp((-0.55 + sqrt(0.3025 + 0.44 * max(0.0, p.y + 0.1))) / 0.22 + 0.5, 0.0, 9.0));
	vec2 a = vec2((clamp((-p.z + 10.0) / 1.25, 0.0, 1049.0) + 0.5) / 1050.0, (l * 49.0 + ix + 0.5) / 490.0);
	vec4 w = textureLod(gi_warna, a, 0.0);
	vec3 d = textureLod(gi_arah, a, 0.0).rgb * 2.0 - 1.0;
	d.z = -d.z;
	float k = length(d);
	float tajam = mix(90.0, 4.0, sqrt(kasar));
	return w.rgb * w.rgb * 2.0 * k * pow(max(dot(d / max(k, 0.001), r), 0.0), tajam) * tajam * 0.06;
}
