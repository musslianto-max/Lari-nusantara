shader_type canvas_item;
render_mode unshaded;
// Rasa kamera: tajam, nada warna film, kabur laju di tepi, tepi gelap, dan butir halus
uniform sampler2D layar : hint_screen_texture, filter_linear, repeat_disable;
uniform float laju = 0.0;
uniform float kuat = 1.0;
uniform float tetes = 0.0;

// Beberapa tetes air di lensa, terutama di tepi supaya jalur tetap terlihat
vec2 lensa(vec2 uv, float rasio) {
	vec2 h = vec2(0.0);
	for (int i = 0; i < 2; i++) {
		vec2 p = uv * vec2(7.0, 7.0 * rasio) * (1.0 + float(i) * 0.8) + float(i) * 3.7;
		vec2 c = floor(p);
		float a = fract(sin(dot(c, vec2(41.3, 289.1))) * 45758.5453);
		float b = fract(a * 91.7);
		float t = fract(TIME * 0.11 * (0.6 + b) + a * 5.0);
		vec2 q = fract(p) - 0.5 - (vec2(b, fract(a * 37.0)) - 0.5) * 0.5;
		q.y -= max(0.0, t - 0.6) * 0.5;
		float r = 0.10 + 0.10 * b;
		float m = smoothstep(r, r * 0.35, length(q)) * step(a, 0.34) * smoothstep(0.0, 0.05, t) * smoothstep(1.0, 0.7, t);
		h -= q * m * 0.22;
	}
	return h * smoothstep(0.03, 0.22, dot(uv - 0.5, uv - 0.5));
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 px = SCREEN_PIXEL_SIZE;
	if (tetes > 0.02) {
		uv += lensa(uv, px.x / px.y) * tetes;
	}
	vec3 c = textureLod(layar, uv, 0.0).rgb;
	vec3 tepi = textureLod(layar, uv + vec2(px.x, 0.0), 0.0).rgb + textureLod(layar, uv - vec2(px.x, 0.0), 0.0).rgb
		+ textureLod(layar, uv + vec2(0.0, px.y), 0.0).rgb + textureLod(layar, uv - vec2(0.0, px.y), 0.0).rgb;
	vec3 tajam = c + clamp((c * 4.0 - tepi) * 0.09, vec3(-0.04), vec3(0.04));
	vec2 r = uv - vec2(0.5, 0.36);
	float j = dot(r, r);
	float k = laju * smoothstep(0.07, 0.34, j);
	if (k > 0.002) {
		vec3 t = c;
		float a = fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.00584))));
		for (int i = 1; i < 7; i++) {
			t += textureLod(layar, uv - r * k * 0.075 * (float(i) - a) / 6.0, 0.0).rgb;
		}
		tajam = mix(tajam, t / 7.0, smoothstep(0.0, 0.2, k));
	}
	c = clamp(tajam, 0.0, 1.0);
	float l = dot(c, vec3(0.299, 0.587, 0.114));
	// lengkung film: hitam sedikit terangkat, kontras di tengah, putih melandai
	vec3 s = c * c * (3.0 - 2.0 * c);
	c = mix(c, s, 0.30);
	c = mix(vec3(l), c, mix(0.88, 1.04, smoothstep(0.05, 0.45, l)));
	c *= mix(vec3(0.985, 1.0, 1.02), vec3(1.03, 1.005, 0.955), smoothstep(0.1, 0.8, l));
	c = c * 0.985 + 0.008;
	vec2 g = uv - 0.5;
	c *= 1.0 - 0.22 * smoothstep(0.14, 0.62, dot(g, g));
	float butir = fract(sin(dot(FRAGCOORD.xy + fract(TIME) * 61.0, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;
	c += butir * 0.028 * (1.0 - l * 0.6);
	COLOR = vec4(mix(textureLod(layar, uv, 0.0).rgb, c, kuat), 1.0);
}
