shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Berkas cahaya lampu di udara yang berdebu, berkabut, atau hujan
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform float kuat = 1.0;
global uniform float geser_dunia;
global uniform float hujan;
global uniform float kabut;
global uniform float debu_udara;
varying vec3 letak;
varying vec3 rona;

void vertex() {
	letak = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	letak.z -= geser_dunia;
	rona = COLOR.rgb;
}

void fragment() {
	float tepi = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float n = texture(derau, letak.xz * 0.11 + vec2(TIME * 0.03, letak.y * 0.13 - TIME * 0.02)).g * 0.7 + texture(derau, vec2(letak.x + letak.z, letak.y) * 0.31 + TIME * 0.05).r * 0.5;
	float garis = mix(1.0, 0.55 + 0.9 * texture(derau, vec2((letak.x + letak.z) * 2.3, letak.y * 0.12 + TIME * 1.9)).g, hujan);
	float turun = pow(1.0 - UV.y, 1.7) * smoothstep(0.0, 0.03, UV.y);
	float a = pow(tepi, 1.7) * turun * (0.45 + 0.8 * n) * garis;
	a *= 0.10 + 0.11 * debu_udara + 0.24 * kabut + 0.15 * hujan;
	a *= smoothstep(1.2, 5.0, -VERTEX.z) * smoothstep(120.0, 60.0, -VERTEX.z);
	ALBEDO = rona;
	ALPHA = clamp(a * kuat, 0.0, 1.0);
}
