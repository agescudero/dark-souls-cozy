// Madera del decorado del tutorial (tarea mejora-tutorial): carro, puente, tiendas, cajas, armero, postes, troncos.
// Todo por código, sin UV ni texturas dibujadas: la veta se pinta desde la posición.
//   modo 0  tablas: cada pieza trae en el color de sus vértices hacia dónde corre su veta (rgb: eje en el espacio del
//           objeto, de -1..1 a 0..1) y un tono propio (a). Veta estirada a lo largo, rayas finas, algún nudo y la
//           testa (la cara del corte) más oscura.
//   modo 1  tronco: el eje del tronco es el Y del objeto (un CylinderMesh sin girar). En el costado, corteza con
//           surcos verticales; en las testas, anillos de crecimiento, corazón más oscuro y un borde de corteza.
// «quemado» lo lleva hacia el carbón (los troncos de la hoguera). Lo que tapa al caballero se vuelve transparente.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform int modo = 0;
uniform vec3 claro : source_color = vec3(0.54, 0.42, 0.29);
uniform vec3 oscuro : source_color = vec3(0.33, 0.25, 0.17);
uniform vec3 corteza : source_color = vec3(0.29, 0.23, 0.18);
uniform float quemado = 0.0;  // 0 madera sana, 1 carbón
uniform float relieve = 1.0;
instance uniform float radio = 0.2;  // modo 1: radio del tronco (m), para el borde de corteza de las testas

varying vec3 pos_w;
varying vec3 pos_l;
varying vec3 nor_l;
varying vec3 eje_w;
varying float tono;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	pos_l = VERTEX;
	nor_l = NORMAL;
	vec3 eje = COLOR.rgb * 2.0 - 1.0;
	if (dot(eje, eje) < 0.25) {
		eje = vec3(1.0, 0.0, 0.0);  // sin color de vértice: veta a lo largo del X del objeto
	}
	eje_w = normalize((MODEL_MATRIX * vec4(eje, 0.0)).xyz);
	tono = COLOR.a;
}

vec4 rd(vec2 p) {
	return texture(ruido, p);
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 nw = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);
	vec3 c;
	vec3 inclina = vec3(0.0);  // hacia dónde se inclina la normal (mundo), para el relieve
	float carbon_peso = 0.6;
	if (modo == 0) {
		vec3 ax = normalize(eje_w);
		float a_lo_largo = dot(pos_w, ax);
		vec3 trav = cross(ax, nw);
		bool testa = dot(trav, trav) < 0.09;  // la cara mira a lo largo de la veta: es el corte
		if (testa) {
			trav = normalize(cross(ax, vec3(0.0, 1.0, 0.1)));
		}
		trav = normalize(trav);
		float a_traves = dot(pos_w, trav);
		float veta = rd(vec2(a_lo_largo * 0.12, a_traves * 3.5)).g;
		float rayas = 0.5 + 0.5 * sin(a_traves * 140.0 + veta * 9.0 + rd(vec2(a_lo_largo * 0.5, a_traves)).b * 3.0);
		c = mix(oscuro, claro, clamp(0.25 + 0.5 * tono + (veta - 0.5) * 0.9, 0.0, 1.0));
		c *= 0.82 + 0.18 * rayas;
		float nudo = smoothstep(0.955, 0.985, rd(vec2(a_lo_largo * 0.45, a_traves * 0.9) + tono).a);
		c = mix(c, oscuro * 0.55, nudo);
		if (testa) {
			c *= 0.62;
		}
		inclina = trav * (cos(a_traves * 140.0 + veta * 9.0) * 0.12 + (veta - 0.5) * 0.5);
	} else {
		float r = length(pos_l.xz);
		vec3 nl = normalize(nor_l);
		if (abs(nl.y) > 0.7) {  // testa: anillos
			float deforma = rd(pos_l.xz * 1.7 + pos_l.y).g * 0.45;
			float anillo = fract(r * 34.0 + deforma);
			float linea = smoothstep(0.0, 0.18, anillo) * smoothstep(0.6, 0.25, anillo);
			c = mix(claro, claro * 0.7, linea);
			c = mix(oscuro, c, smoothstep(0.02, radio * 0.35, r));  // corazón
			float grieta = smoothstep(0.985, 1.0, rd(vec2(atan(pos_l.z, pos_l.x) * 1.3, r * 0.2)).g);
			c *= 1.0 - 0.5 * grieta;
			c = mix(c, corteza * 0.8, smoothstep(radio - 0.035, radio - 0.02, r));  // borde de corteza
			carbon_peso = 1.0;
		} else {  // costado: corteza
			float ang = atan(pos_l.z, pos_l.x);
			float surco = rd(vec2(ang * 0.64, pos_l.y * 0.35)).g * 0.7 + rd(vec2(ang * 1.9, pos_l.y * 1.1)).b * 0.3;
			float hondo = 1.0 - smoothstep(0.38, 0.55, surco);
			c = corteza * (1.05 - 0.6 * hondo) * (0.85 + 0.3 * rd(pos_l.xz * 3.0 + pos_l.y * 2.0).b);
			c = mix(c, corteza * vec3(0.8, 0.95, 0.75), smoothstep(0.7, 0.8, rd(vec2(ang * 0.3, pos_l.y * 0.2)).r) * 0.4);
			vec3 tang_l = normalize(vec3(-pos_l.z, 0.0, pos_l.x));
			inclina = normalize((MODEL_MATRIX * vec4(tang_l, 0.0)).xyz) * (surco - 0.47) * 2.5;  // los surcos tuercen la luz
		}
	}
	// grano fino y carbón
	c *= 0.88 + 0.24 * rd(pos_w.xz * 3.1 + pos_w.y * 2.3).b;
	float carbon = quemado * carbon_peso * (0.75 + 0.25 * rd(pos_w.xz * 2.0 + pos_w.y).g);
	c = mix(c, vec3(0.05, 0.043, 0.038), clamp(carbon, 0.0, 1.0));
	vec3 nn = normalize(nw + inclina * 0.35 * relieve);
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	ALBEDO = min(c, vec3(0.75));
	ROUGHNESS = 0.88;
	SPECULAR = 0.2;
}
