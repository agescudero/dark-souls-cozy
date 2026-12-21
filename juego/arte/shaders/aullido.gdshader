shader_type spatial;
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never, cull_disabled;
// El Aullido sobre la Catedral (t4-panoramica): una neblina pálida hecha con dos capas de ruido que derivan lentas en
// sentidos distintos; el borde se desvanece en elipse. Sin partículas: un solo cuadrado grande.

uniform sampler2D ruido : repeat_enable, filter_linear;
uniform vec4 color : source_color = vec4(0.62, 0.71, 0.85, 1.0);
uniform float alfa = 0.4;
uniform float deriva = 0.02;

void fragment() {
	vec2 uv = UV * vec2(1.6, 1.0);
	float a = texture(ruido, uv + vec2(TIME * deriva, TIME * deriva * 0.4)).r;
	float b = texture(ruido, uv * 2.3 - vec2(TIME * deriva * 1.7, 0.0)).r;
	float masa = smoothstep(0.35, 0.85, a * 0.6 + b * 0.4);
	vec2 c = (UV - vec2(0.5)) * 2.0;
	float borde = clamp(1.0 - dot(c, c), 0.0, 1.0);
	ALBEDO = color.rgb;
	ALPHA = masa * borde * alfa;
}
