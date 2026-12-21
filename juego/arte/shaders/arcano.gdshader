// La vista arcana (tarea vista-arcana): lo que solo existe con la túnica. Turquesa etéreo translúcido con fresnel.
// `progreso` (0 = ausente, 1 = existe) lo pone ConjuntoArcano durante el fundido de 0,6 s: la superficie se disuelve con
// un umbral que avanza desde `origen` (en el tramo 3, el pretil) hacia fuera, con un borde luminoso. Con progreso 1 queda
// el translúcido fijo: es la identidad visual de lo arcano. Sirve como material propio de las piezas del conjunto
// y como `material_overlay` (solo durante el fundido) de lo que ya tiene el suyo (vasijas, altar).
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, unshaded;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform vec3 color : source_color = vec3(0.372549, 0.890196, 0.815686);  // #5FE3D0
uniform float alfa = 0.45;
uniform float fresnel_potencia = 2.5;
uniform float progreso : hint_range(0.0, 1.0) = 1.0;
uniform vec3 origen = vec3(0.0);  // en el mundo: de dónde parte el barrido
uniform float alcance = 14.0;  // m que recorre el barrido hasta el borde más lejano
uniform float borde = 0.12;  // fracción del alcance que dura el borde luminoso
uniform float glifos = 0.0;  // 1: rayas de glifos tenues (suelo del oratorio)

varying vec3 pos_w;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	float d = distance(pos_w, origen) / alcance;
	float ruido = (hash(floor(pos_w * 6.0)) - 0.5) * 0.08;
	// Con progreso 1 todo está dentro; con 0, nada. El umbral va de -borde a 1 + borde.
	float umbral = mix(-borde, 1.0 + borde, progreso);
	float t = umbral - (d + ruido);
	if (t < 0.0) {
		discard;
	}
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_potencia);
	float luz_borde = (progreso < 1.0) ? 1.0 - smoothstep(0.0, borde, t) : 0.0;
	float marca = 0.0;
	if (glifos > 0.5) {
		vec2 g = fract(pos_w.xz * 1.6);
		marca = 0.18 * (step(0.9, g.x) + step(0.9, g.y));
	}
	ALBEDO = color * (1.0 + fresnel * 0.3 + luz_borde * 0.4 + marca);
	ALPHA = clamp(alfa + fresnel * 0.35 + luz_borde * 0.4 + marca * 0.5, 0.0, 1.0);
}
