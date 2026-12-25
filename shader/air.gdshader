shader_type spatial;
render_mode specular_schlick_ggx;
// Air kali: riak dua arah dan pantulan langit yang menguat di sudut landai
uniform sampler2D normal_peta : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
#include "res://shader/gi.gdshaderinc"
global uniform float geser_dunia;
varying vec3 letak;

void vertex() {
	letak = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	letak.z -= geser_dunia;
}

void fragment() {
	vec3 a = texture(normal_peta, letak.xz * 0.35 + vec2(TIME * 0.05, TIME * 0.02)).rgb;
	vec3 b = texture(normal_peta, letak.zx * 0.71 - vec2(TIME * 0.03, TIME * 0.06)).rgb;
	float k = texture(derau, letak.xz * 0.06 + TIME * 0.004).r;
	NORMAL_MAP = (a + b) * 0.5;
	NORMAL_MAP_DEPTH = 0.55;
	ALBEDO = mix(vec3(0.050, 0.052, 0.030), vec3(0.105, 0.094, 0.055), k);
	vec3 riak = normalize(vec3((a.x + b.x - 1.0) * 0.35, 1.0, (a.y + b.y - 1.0) * 0.35));
	vec4 gi = cahaya_pantul(letak, vec3(0.0, 1.0, 0.0));
	float f = pow(1.0 - clamp(dot(riak, normalize((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).xyz)), 0.0, 1.0), 4.0);
	EMISSION = ALBEDO * gi.rgb + pantulan_langit(arah_pantul(riak, VIEW, INV_VIEW_MATRIX), 0.1) * (0.04 + 0.8 * f) * gi.a;
	ROUGHNESS = 0.06;
	SPECULAR = 0.7;
}
