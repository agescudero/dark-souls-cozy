// Común a todo lo que puede tapar al caballero desde la cámara isométrica (escenario de la demo, árboles del tutorial):
// lo que queda entre la cámara y él, dentro de un círculo de «radio_hueco» metros alrededor de su figura en pantalla,
// se vuelve casi transparente con tramado («dither»: se descarta un patrón regular de píxeles y solo queda
// «opacidad_hueco» de ellos). El caballero se ve tal cual, sin siluetas.
//
// Funciona en coordenadas del mundo con dos uniforms globales (declarados en project.godot) que actualiza CamaraIso
// cada fotograma: dónde está el caballero y hacia dónde mira la cámara. Así da lo mismo en el pase de sombras, y lo
// que se vuelve transparente también deja pasar parte de la luz.
//
// Uso en el fragment():  if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) { discard; }   (pos_w = posición en el mundo)

global uniform vec3 jugador_pos;
global uniform vec3 camara_dir;
uniform float radio_hueco = 2.4;  // m alrededor del caballero, en el plano de la pantalla
uniform float opacidad_hueco = 0.12;  // lo que queda visible de lo que tapa (0 = nada, 1 = todo)

// Matriz de Bayer 4 × 4: umbrales repartidos para que el tramado sea regular y no parpadee.
float no_tapar_bayer(vec2 pixel) {
	ivec2 p = ivec2(mod(pixel, 4.0));
	int i = p.x + p.y * 4;
	float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0, 3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return (m[i] + 0.5) / 16.0;
}

bool no_tapar_ocultar(vec3 pos_w, vec2 pixel) {
	// Solo lo que se alza sobre los pies del caballero: el suelo que pisa nunca se agujerea.
	if (pos_w.y < jugador_pos.y + 0.25) {
		return false;
	}
	vec3 d = pos_w - (jugador_pos + vec3(0.0, 0.6, 0.0));
	float hacia_camara = -dot(d, camara_dir);  // > 0: más cerca de la cámara que el caballero
	if (hacia_camara < 0.4) {
		return false;
	}
	float en_pantalla = length(d + hacia_camara * camara_dir);  // distancia en el plano de la pantalla
	float tapa = 1.0 - smoothstep(radio_hueco * 0.7, radio_hueco, en_pantalla);
	return no_tapar_bayer(pixel) < tapa * (1.0 - opacidad_hueco);
}
