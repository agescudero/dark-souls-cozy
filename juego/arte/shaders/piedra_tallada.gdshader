// Piedra de escultura (tarea estatua-diosa): gris oscura, antigua pero entera. No sirve la de escenario.gdshader: en
// las caras que miran arriba pinta losas y musgo, y aquí caerían en un rostro vuelto al cielo.
// El dibujo sale de la posición en el MODELO (no en el mundo): la estatua es igual la pongan donde la pongan.
// COLOR.r (vértices) trae la oclusión calculada en Blender: los pliegues y las juntas entre plumas salen oscuros.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Lo que tapa al caballero se vuelve casi transparente: ver no_tapar.gdshaderinc.
#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;  // R, G, B: manchas grandes, medianas, grano
uniform vec3 color_oscuro : source_color = vec3(0.23, 0.23, 0.25);
uniform vec3 color_claro : source_color = vec3(0.33, 0.34, 0.36);
uniform vec3 musgo : source_color = vec3(0.24, 0.31, 0.17);
uniform float musgo_hasta = 0.68;  // m: por encima de esta altura no hay musgo (pedestal y pies)
uniform float relieve = 0.8;
// Las Elandas del santuario (variantes). Con 0, lo de siempre: la estatua de la demo no cambia.
// 1: musgo donde diga COLOR.g (lo pinta Blender; en el rostro, 0). Por encima de 1, cubre más y varía de tono.
uniform float musgo_pintado = 0.0;
uniform float grietas_extra = 0.0;  // más grietas y algo más anchas

varying vec3 pos_w;
varying vec3 pos_m;
varying vec3 nor_m;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pos_m = VERTEX;
	nor_m = NORMAL;
}

// Triplanar: cada cara toma el ruido de los planos a los que mira, mezclados.
vec4 rd3(vec3 p, vec3 peso) {
	return texture(ruido, p.zy) * peso.x + texture(ruido, p.xz) * peso.y + texture(ruido, p.xy) * peso.z;
}

float altura(vec3 p, vec3 peso) {
	return 0.005 * rd3(p * 0.5, peso).b + 0.010 * rd3(p * 0.7, peso).g;
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = normalize(nor_m);
	vec3 peso = pow(abs(n), vec3(4.0));
	peso /= peso.x + peso.y + peso.z;
	vec3 p = pos_m;
	vec4 grande = rd3(p * 0.28 + 0.13, peso);
	vec4 fino = rd3(p * 1.1, peso);
	vec3 c = mix(color_oscuro, color_claro, smoothstep(0.25, 0.75, grande.g));
	c *= 0.86 + 0.28 * fino.b;
	// cantos y caras que miran al cielo, lavados por la lluvia; las de abajo, más sucias
	c *= 0.92 + 0.16 * n.y;
	// churretes de humedad que bajan por las caras verticales
	vec3 alargado = vec3(p.x * 0.9, p.y * 0.07, p.z * 0.9);
	float churrete = smoothstep(0.52, 0.72, rd3(alargado, vec3(peso.x, 0.0, peso.z)).g);
	c *= 1.0 - 0.3 * churrete * (1.0 - abs(n.y));
	// alguna grieta: una línea fina donde el ruido cruza su valor medio, solo en unas pocas zonas
	float g = abs(rd3(p * 0.33 + 0.61, peso).g - 0.5);
	float zona = 0.2 * grietas_extra;
	float grieta = (1.0 - smoothstep(0.004, 0.012 + 0.006 * grietas_extra, g))
			* smoothstep(0.56 - zona, 0.64 - zona, rd3(p * 0.12 + 0.3, peso).r);
	c *= 1.0 - 0.45 * grieta;
	// musgo: solo abajo, agarrado a lo que mira arriba y a los rincones
	float donde = (1.0 - smoothstep(musgo_hasta - 0.04, musgo_hasta + 0.04, p.y)) * smoothstep(0.53, 0.62,
			grande.g * 0.6 + fino.g * 0.3 + 0.07 * max(n.y, 0.0) + 0.2 * (1.0 - COLOR.r));
	// el pintado, roto con el mismo ruido; donde Blender dice 0 no sale nunca, diga lo que diga el ruido
	// manchas: cuanto más dice el pintado, más superficie cubren; nunca una capa lisa
	float mancha = fino.g * 0.45 + rd3(p * 2.7 + 0.19, peso).g * 0.55;
	float exceso = max(musgo_pintado - 1.0, 0.0);
	float pintado = smoothstep(0.02, 0.12, COLOR.g)
			* smoothstep(0.5, 0.56, mancha + (COLOR.g - 0.85) * 0.3 + exceso * 0.22);
	donde = max(donde, min(musgo_pintado, 1.0) * pintado);
	vec3 verde = mix(musgo, musgo * vec3(1.55, 1.45, 0.85),
			smoothstep(0.44, 0.62, rd3(p * 0.9 + 0.71, peso).g) * min(exceso * 2.0, 1.0));
	c = mix(c, verde * (0.75 + 0.5 * fino.b), donde * 0.85);
	c *= mix(0.32, 1.0, smoothstep(0.1, 0.95, COLOR.r));

	float e = 0.01;
	float h = altura(p, peso);
	vec3 pendiente = vec3(altura(p + vec3(e, 0.0, 0.0), peso), altura(p + vec3(0.0, e, 0.0), peso),
			altura(p + vec3(0.0, 0.0, e), peso)) - h;
	pendiente = pendiente / e * relieve;
	vec3 nn = normalize(n - (pendiente - dot(pendiente, n) * n));
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(nn, 0.0)).xyz) * (FRONT_FACING ? 1.0 : -1.0);
	ALBEDO = c;
	ROUGHNESS = 0.95;
	SPECULAR = 0.25;
}
