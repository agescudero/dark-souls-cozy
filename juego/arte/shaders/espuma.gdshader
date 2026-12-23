// Espuma del arroyo del descenso (t5-atmosfera): manchas claras, nunca blancas, que corren aguas abajo (UV.y) y se
// deshacen en los bordes. UV.x cruza la mancha (0..1), UV.y la recorre y el alfa del color dice cuánta hay.
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, specular_disabled;

uniform vec3 color : source_color = vec3(0.55, 0.63, 0.68);
uniform float velocidad = 1.0;

void fragment() {
	float t = TIME * velocidad;
	float a = sin(UV.x * 19.0 + sin(UV.y * 7.0 - t * 2.3) * 2.2);
	float b = sin(UV.y * 13.0 - t * 3.1 + sin(UV.x * 9.0 + t) * 1.7);
	float borde = smoothstep(0.0, 0.25, UV.x) * smoothstep(0.0, 0.25, 1.0 - UV.x);
	ALBEDO = color;
	ROUGHNESS = 0.9;
	EMISSION = color * 0.06;
	ALPHA = smoothstep(-0.1, 0.8, a * b) * borde * COLOR.a * 0.85;
}
