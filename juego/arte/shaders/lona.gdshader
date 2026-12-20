// Lona y paños del campamento (tarea pulido-tutorial): una tela con la trama de tafetán de los personajes
// (texturas/tejido.png, 32 hilos por lado) en lugar de un color plano. Sin coordenadas UV: la trama se proyecta en
// «triplanar» desde la posición en el mundo, así se ve igual en cualquier cara de cualquier tienda. Encima, manchas
// grandes de suciedad (ruido.png) y más oscura la parte baja, donde roza el suelo.
// Doble cara y con no_tapar (lo que tapa al caballero se vuelve casi transparente), como el resto del escenario.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform sampler2D tejido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 color : source_color = vec3(0.49, 0.45, 0.39);
uniform vec3 color_oscuro : source_color = vec3(0.31, 0.28, 0.24);
uniform float lado_trama = 1.4;  // m que mide la textura (32 hilos): a 1,4 m, un hilo cada 44 mm = 4-5 px a la cámara del juego (lona gorda, a propósito)
uniform float fuerza_trama = 0.85;  // cuánto marca la trama (0 = lisa)
uniform float mugre = 0.5;  // cuánto oscurecen las manchas grandes
uniform float rozadura = 0.45;  // cuánto oscurece el borde bajo, donde roza el suelo (0 en un paño tendido)
uniform float costura = 0.7;  // m entre costuras de los paños de lona (a lo largo de X local); 0 = sin costuras
uniform float rugosidad = 0.95;

varying vec3 pos_w;
varying vec3 pos_l;
varying vec3 nor_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pos_l = VERTEX;
	nor_w = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 w = pow(abs(nor_w), vec3(4.0));
	w /= (w.x + w.y + w.z);
	float hilo = 0.0;
	hilo += w.x * texture(tejido, pos_w.zy / lado_trama).r;
	hilo += w.y * texture(tejido, pos_w.xz / lado_trama).r;
	hilo += w.z * texture(tejido, pos_w.xy / lado_trama).r;
	float manchas = texture(ruido, pos_w.xz * 0.35).r * 0.6 + texture(ruido, pos_w.xz * 1.3).g * 0.4;
	float suelo = 1.0 - smoothstep(0.0, 0.6, pos_w.y - (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).y);
	vec3 base = mix(color, color_oscuro, clamp((1.0 - manchas) * mugre + suelo * rozadura, 0.0, 1.0));
	float hebra = clamp((hilo - 0.74) / 0.26, 0.0, 1.0);  // tejido.png es casi blanco (0,74–1,0): se estira para que se lea
	float junta = 1.0;
	if (costura > 0.0) {
		float d = abs(fract(pos_l.x / costura + 0.5) - 0.5) * costura;  // m hasta la costura más cercana
		junta = 1.0 - 0.45 * (1.0 - smoothstep(0.004, 0.018, d));
	}
	ALBEDO = base * junta * mix(1.0, 0.5 + hebra * 0.75, fuerza_trama);
	ROUGHNESS = rugosidad;
}
