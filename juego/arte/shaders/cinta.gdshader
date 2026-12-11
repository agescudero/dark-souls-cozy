// Cinta del túmulo del memorial (tarea mecanica-memorial): un jirón de tela atado a la guarda de la espada que ondea
// con la brisa. Lo mueve el vértice, sin huesos: cuanto más lejos del nudo (más abajo en la propia malla), más se
// desplaza; el nudo se queda quieto. Dos ondas de distinta frecuencia para que no parezca un péndulo, y una ondulación
// que baja por la tira. Cada túmulo va desfasado según dónde esté.
shader_type spatial;
render_mode cull_disabled;

uniform vec4 color : source_color = vec4(0.9, 0.9, 0.85, 1.0);
uniform float nudo_y = 0.7;  // altura del nudo en el espacio de la malla (m)
uniform float largo = 0.28;  // de ahí a la punta de la tira más larga (m)
uniform float amplitud = 0.045;  // desplazamiento en la punta (m)
uniform float velocidad = 1.7;  // rad/s de la onda principal

void vertex() {
	float w = clamp((nudo_y - VERTEX.y) / largo, 0.0, 1.0);
	w *= w;  // se dobla más abajo: la tela cuelga del nudo
	vec3 sitio = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float t = TIME * velocidad + sitio.x * 1.7 + sitio.z * 1.3;
	float onda = sin(t) + 0.35 * sin(t * 2.3 + VERTEX.y * 14.0);
	VERTEX.x += w * amplitud * onda;  // de lado: el escudo está delante, así no se mete en él
	VERTEX.z -= w * amplitud * 0.35 * (0.6 + 0.4 * sin(t * 1.3 + 1.0));  // y un poco hacia atrás, nunca hacia el escudo
	VERTEX.y += w * amplitud * 0.25 * abs(onda);  // al apartarse, la punta sube un poco (la tira no se estira)
}

void fragment() {
	ALBEDO = color.rgb;
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
