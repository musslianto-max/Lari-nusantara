shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Pendar lampu di udara lembap malam: selalu menghadap kamera, memudar bila terlalu jauh atau dekat
uniform float kedip = 0.0;
varying vec3 rona;
varying float pudar;

void vertex() {
	vec3 pusat = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float s = length(MODEL_MATRIX[0].xyz);
	vec3 v = (VIEW_MATRIX * vec4(pusat, 1.0)).xyz;
	v += normalize(-v) * 0.25;
	POSITION = PROJECTION_MATRIX * vec4(v + vec3(VERTEX.xy * s, 0.0), 1.0);
	rona = COLOR.rgb * mix(1.0, step(0.45, fract(TIME * 1.4)), kedip);
	pudar = smoothstep(170.0, 90.0, -v.z) * smoothstep(0.4, 3.0, -v.z);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = length(q);
	float h = exp(-r * r * 26.0) * 0.85 + exp(-r * 4.6) * 0.20;
	ALBEDO = rona * h * smoothstep(1.0, 0.7, r) * pudar;
}
