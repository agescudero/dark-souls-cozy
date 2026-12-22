// La silueta de un dormido delatado (tarea t5-tabas-vigia): sus huesos bajo tierra, vistos con la túnica. Turquesa de lo
// arcano, sumada sobre lo que haya y sin prueba de profundidad (atraviesa el suelo), con un pulso lento.
shader_type spatial;
render_mode blend_add, depth_test_disabled, depth_draw_never, unshaded, cull_back, fog_disabled;

uniform vec3 color : source_color = vec3(0.372549, 0.890196, 0.815686);  // #5FE3D0
uniform float periodo = 2.0;  // s por pulso
uniform float alfa_min = 0.55;
uniform float alfa_max = 0.95;
uniform float relleno = 0.1;  // lo que brilla el centro de cada hueso frente a su contorno
instance uniform float presencia = 0.0;  // 0 = no está; lo pone MarcaDelatora

void fragment() {
	float pulso = 0.5 + 0.5 * sin(TIME * TAU / periodo);
	ALBEDO = color;
	// Más luz en el contorno: así se distinguen los huesos y no una mancha, aunque se pisen unos con otros.
	float canto = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 1.6);
	ALPHA = presencia * mix(alfa_min, alfa_max, pulso) * mix(relleno, 1.0, canto);
}
