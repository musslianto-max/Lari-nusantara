shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap, specular_schlick_ggx;
// Daun: bergoyang diterpa angin, tembus cahaya matahari, dan warnanya berbeda tiap rumpun
uniform sampler2D warna : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float potong = 0.34;
#include "res://shader/gi.gdshaderinc"
global uniform float angin;
varying vec3 beda;
varying vec3 letak;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	w.z -= geser_dunia;
	letak = w;
	float g = sin(TIME * 1.3 + w.x * 0.35 + w.z * 0.28) + 0.5 * sin(TIME * 2.9 + w.z * 0.9);
	float getar = sin(TIME * 6.5 + w.x * 4.0 + w.y * 5.0) * 0.5 + sin(TIME * 9.1 + w.z * 6.0) * 0.3;
	float t = clamp(VERTEX.y * 0.14, 0.0, 1.0) * (1.0 + angin * 2.6);
	g += angin * 1.2;
	VERTEX.x += (g * 0.05 + 0.03) * t + getar * 0.016 * t;
	VERTEX.z += g * 0.03 * t + getar * 0.012 * t;
	vec3 d = textureLod(derau, w.xz * 0.09 + w.y * 0.05, 0.0).rgb;
	beda = mix(vec3(0.78, 0.90, 0.70), vec3(1.22, 1.08, 0.80), d.r) * mix(0.8, 1.15, d.g);
}

void fragment() {
	vec4 c = texture(warna, UV);
	ALBEDO = c.rgb * pow(COLOR.rgb, vec3(1.7)) * beda * 0.92;
	ALPHA = c.a;
	ALPHA_SCISSOR_THRESHOLD = potong;
	if (!FRONT_FACING) {
		NORMAL = normalize(NORMAL);
	}
	ROUGHNESS = 0.58;
	SPECULAR = 0.30;
	BACKLIGHT = c.rgb * vec3(0.40, 0.55, 0.20) * COLOR.g;
	vec3 n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec4 gi = cahaya_pantul(letak, normalize(n * 0.5 + vec3(0.0, 0.5, 0.0)));
	EMISSION = ALBEDO * gi.rgb * clamp(COLOR.r * 1.1, 0.25, 1.0) * 1.1;
	SPECULAR *= mix(0.2, 1.0, gi.a);
}
