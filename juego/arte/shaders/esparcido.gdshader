// Piedrecitas, hojas y matas esparcidas por el suelo del tutorial (EsparcidoTutorial: un MultiMesh por tipo).
// El color de cada pieza llega en el color de la instancia (COLOR). Las matas se oscurecen hacia la raíz y se mecen;
// las piedras llevan grano. Con no_tapar, como todo el escenario (aunque es tan bajo que casi nunca tapa).
shader_type spatial;
render_mode diffuse_burley, cull_disabled;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform int tipo = 0;  // 0 piedras, 1 hojas, 2 matas
uniform sampler2D ruido : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform float viento = 0.04;

varying vec3 pos_w;
varying float alto;

void vertex() {
	alto = clamp(VERTEX.y, 0.0, 1.0);  // las matas miden 1 en su malla (se escalan por instancia)
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	if (tipo == 2) {
		float fase = w.x * 1.7 + w.z * 1.3;
		VERTEX.x += sin(TIME * 1.6 + fase) * viento * alto * alto;
		VERTEX.z += cos(TIME * 1.2 + fase * 0.7) * viento * 0.6 * alto * alto;
	}
	pos_w = w;
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 c = COLOR.rgb;
	if (tipo == 0) {
		c *= 0.8 + 0.35 * texture(ruido, pos_w.xz * 9.0).b;
		ROUGHNESS = 0.85;
	} else if (tipo == 1) {
		c *= 0.85 + 0.3 * texture(ruido, pos_w.xz * 5.0).g;
		ROUGHNESS = 0.95;
		BACKLIGHT = c * 0.25;
	} else {
		c *= mix(0.45, 1.15, alto);
		ROUGHNESS = 0.95;
		BACKLIGHT = c * 0.3;
	}
	ALBEDO = c;
	SPECULAR = 0.2;
}
