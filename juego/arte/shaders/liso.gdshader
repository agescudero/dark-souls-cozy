// Material de un solo color (objetos provisionales del greybox, puente, árbol hueco...). Lo que tapa al caballero se
// vuelve casi transparente, como el resto del escenario: ver no_tapar.gdshaderinc.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform vec3 color : source_color = vec3(0.5);
uniform float rugosidad = 0.9;
uniform vec3 emision : source_color = vec3(0.0);  // brasas: brillan sin luz (por defecto, nada)

varying vec3 pos_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	ALBEDO = color;
	ROUGHNESS = rugosidad;
	EMISSION = emision;
}
