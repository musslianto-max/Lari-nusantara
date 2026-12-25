shader_type spatial;
render_mode specular_schlick_ggx;
// Kulit: cahaya merembes kemerahan di batas terang dan gelap, dengan kilap minyak tipis
uniform sampler2D warna : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_peta : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D derau : filter_linear_mipmap, repeat_enable;
uniform vec4 rona : source_color = vec4(1.0);
uniform float ada_normal = 0.0;

#include "res://shader/gi.gdshaderinc"
global uniform float geser_dunia;
varying vec3 letak;

void vertex() {
	letak = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	letak.z -= geser_dunia;
}

void fragment() {
	vec4 c = texture(warna, UV);
	vec3 d = texture(derau, UV * 9.0).rgb;
	ALBEDO = c.rgb * rona.rgb * mix(vec3(0.93, 0.90, 0.90), vec3(1.06, 1.03, 1.0), d.g);
	NORMAL_MAP = mix(vec3(0.5, 0.5, 1.0), texture(normal_peta, UV).rgb, ada_normal);
	ROUGHNESS = 0.44 + 0.16 * d.r;
	SPECULAR = 0.42;
	vec4 gi = cahaya_pantul(letak, normal_dunia(NORMAL_MAP, 0.7, TANGENT, BINORMAL, NORMAL, INV_VIEW_MATRIX));
	EMISSION = ALBEDO * gi.rgb * vec3(1.05, 0.99, 0.96);
	SPECULAR *= mix(0.25, 1.0, gi.a);
}

void light() {
	float n = dot(NORMAL, LIGHT);
	vec3 lebar = vec3(0.20, 0.08, 0.05);
	vec3 rembes = clamp((vec3(n) + lebar) / ((1.0 + lebar) * (1.0 + lebar)), 0.0, 1.0);
	float bayang = ATTENUATION;
	DIFFUSE_LIGHT += rembes * bayang * LIGHT_COLOR / PI;
	vec3 h = normalize(LIGHT + VIEW);
	float a = ROUGHNESS * ROUGHNESS;
	float nh = max(dot(NORMAL, h), 0.0);
	float q = nh * nh * (a * a - 1.0) + 1.0;
	float f = 0.028 + 0.972 * pow(1.0 - max(dot(VIEW, h), 0.0), 5.0);
	SPECULAR_LIGHT += a * a / (PI * q * q) * f * 0.25 * clamp(n, 0.0, 1.0) * bayang * LIGHT_COLOR / max(0.12, clamp(n, 0.0, 1.0) * max(dot(NORMAL, VIEW), 0.0) + 0.1);
}
