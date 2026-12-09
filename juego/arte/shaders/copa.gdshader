// Árboles del bosque del tutorial (troncos y copas, dibujados con MultiMesh). Cada copia toma un tono un poco distinto
// según dónde está plantada. Lo que tapa al caballero se vuelve casi transparente: ver no_tapar.gdshaderinc.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform vec3 color : source_color = vec3(0.12, 0.23, 0.18);
uniform float variacion = 0.18;  // cuánto cambia el brillo de un árbol a otro
uniform vec3 tinte : source_color = vec3(0.2, 0.22, 0.12);  // oliva apagado: algunos árboles tiran hacia él
uniform float mezcla_tinte = 0.45;  // cuánto como mucho

varying float tono;
varying float matiz;
varying vec3 pos_w;

void vertex() {
	vec2 sitio = MODEL_MATRIX[3].xz;
	tono = fract(sin(dot(floor(sitio * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	matiz = fract(sin(dot(floor(sitio * 3.0), vec2(39.346, 11.135))) * 24634.6345);
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 base = mix(color, tinte * (length(color) / length(tinte)), mezcla_tinte * matiz * matiz);
	ALBEDO = base * (1.0 - variacion * 0.5 + variacion * tono);
	ROUGHNESS = 0.9;
}
