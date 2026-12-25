shader_type sky;
// Langit malam dengan awan yang bergerak, menebal saat hujan, dan menyala saat kilat
uniform sampler2D panorama : source_color, filter_linear, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
global uniform float mendung;
global uniform float kilat;

void sky() {
	vec3 c = texture(panorama, SKY_COORDS).rgb;
	float y = EYEDIR.y;
	if (y > 0.0) {
		vec2 p = EYEDIR.xz / (y + 0.14);
		vec2 g = vec2(0.0042, 0.0025) * TIME * (0.6 + mendung);
		float a = texture(derau, p * 0.030 + g).r;
		float b = texture(derau, p * 0.085 + g * 1.7 + 0.3).g;
		float d = texture(derau, p * 0.26 + g * 2.6).g;
		float n = a * 0.55 + b * 0.32 + d * 0.13;
		float tutup = smoothstep(0.66 - 0.50 * mendung, 0.88 - 0.42 * mendung, n) * smoothstep(0.0, 0.10, y) * min(1.0, mendung * 1.8 + 0.10);
		// perut awan memantulkan lampu kota, tepinya lebih terang di dekat bulan
		float bulan = max(dot(EYEDIR, vec3(-0.4407, 0.2355, -0.8661)), 0.0);
		vec3 awan = mix(vec3(0.125, 0.098, 0.088), vec3(0.036, 0.038, 0.050), smoothstep(0.35, 0.72, n));
		awan += vec3(0.16, 0.18, 0.21) * pow(bulan, 26.0) * (1.0 - 0.75 * mendung) * (1.2 - n);
		awan += kilat * vec3(0.42, 0.48, 0.64) * (0.25 + 1.3 * smoothstep(0.30, 0.70, b * 0.6 + a * 0.4));
		c = mix(c, awan, tutup);
	}
	COLOR = c + kilat * vec3(0.05, 0.06, 0.09);
}
