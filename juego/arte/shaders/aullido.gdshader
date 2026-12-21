shader_type spatial;
render_mode unshaded, fog_disabled, blend_mix, depth_draw_never, cull_disabled;
// El Aullido sobre la Catedral (t4-panoramica, con el arte de arreglo-panoramica): la forma es `aullido.png` (capa con alfa
// del sector entero, de arte-panoramica-lordania). Una tormenta viva: el PNG se retuerce en torbellino alrededor del ojo
// (más deprisa en el centro, así el borde se enrosca), un ruido de dos capas lo ondula y lo hace respirar, y de vez en
// cuando un relámpago ilumina las nubes. Sin partículas: la malla del sector, como un telón.

uniform sampler2D forma : source_color, filter_linear, repeat_disable;
uniform sampler2D ruido : repeat_enable, filter_linear;
uniform vec2 centro = vec2(0.918, 0.326);  // el ojo de la tormenta en UV (rumbo +59°, elevación +17°)
uniform vec2 radio_grados = vec2(9.0, 7.5);  // semiejes de la tormenta (° de rumbo y de elevación)
uniform vec2 grados_uv = vec2(195.0, 45.24);  // ° que cubre el sector en u y en v (aprox. lineal junto al horizonte)
uniform float giro = 0.22;  // rad/s en el centro del torbellino
uniform float ondulacion = 0.006;  // cuánto se mueve la forma por el ruido (UV): el oleaje
uniform vec2 escala_ruido = vec2(24.0, 6.0);  // repeticiones del ruido en el sector: manchas de ≈ 8°
uniform float alfa = 1.0;
uniform float respira = 0.35;  // 0 = la forma tal cual, 1 = el ruido la apaga del todo
uniform float deriva = 0.03;
uniform float relampago = 0.55;  // brillo extra de un relámpago (0 = sin relámpagos)

void fragment() {
	// Torbellino: se rota el punto alrededor del ojo; el giro baja con la distancia a él (se retuerce el borde).
	vec2 p = (UV - centro) * grados_uv;
	float r = length(p / radio_grados);
	float ang = TIME * giro * (1.0 - smoothstep(0.0, 1.8, r)) + 0.35 * sin(TIME * 0.4 + r * 2.0) * (1.0 - smoothstep(0.0, 1.8, r));
	vec2 q = vec2(p.x * cos(ang) - p.y * sin(ang), p.x * sin(ang) + p.y * cos(ang));
	vec2 uv = centro + q / grados_uv;
	// Oleaje: dos capas de ruido que derivan en sentidos distintos desplazan la lectura de la forma.
	vec2 n = UV * escala_ruido;
	float a = texture(ruido, n + vec2(TIME * deriva, TIME * deriva * 0.4)).r;
	float b = texture(ruido, n * 2.3 - vec2(TIME * deriva * 1.7, -TIME * deriva * 0.6)).r;
	vec2 onda = vec2(a - 0.5, b - 0.5) * ondulacion;
	vec4 f = texture(forma, uv + onda);
	float masa = smoothstep(0.30, 0.80, a * 0.6 + b * 0.4);
	// Relámpago: destellos cortos e irregulares (dos senos que rara vez coinciden), más fuertes cerca del ojo.
	float rayo = pow(max(0.0, sin(TIME * 0.83) * sin(TIME * 2.31 + 1.3)), 6.0) * relampago * (1.2 - smoothstep(0.0, 1.8, r));
	ALBEDO = min(f.rgb * (1.0 + rayo * 1.6), vec3(0.9));  // nunca blanco puro
	ALPHA = clamp(f.a * (1.0 - respira + respira * masa) * alfa * (1.0 + rayo), 0.0, 1.0);
}
