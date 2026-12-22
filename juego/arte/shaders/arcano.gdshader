// La vista arcana (tareas vista-arcana y sala-magica): lo que solo existe con la túnica. Una ruina espectral: piedra
// translúcida en turquesa y violeta que fluye despacio, como humo. Con `suelo` = 1 (material propio de los suelos):
// losas irregulares con las juntas como vetas de luz, niebla debajo y el fondo deformado al mirar a través.
// `progreso` (0 = ausente, 1 = existe) lo pone ConjuntoArcano durante el fundido de 0,6 s: se forma como niebla desde
// `origen` (en el tramo 3, el pretil) hacia fuera. Sirve como material propio de las piezas del conjunto y como
// `material_overlay` (solo durante el fundido) de lo que ya tiene el suyo (vasijas).
// Las mallas de RuinaArcana le dicen en UV2 cuánto se deshacen (x) y dónde va el reborde claro (y).
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded, fog_disabled;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform vec3 color : source_color = vec3(0.372549, 0.890196, 0.815686);  // #5FE3D0: vetas y rebordes
uniform vec3 color_hondo : source_color = vec3(0.121569, 0.431373, 0.470588);  // #1F6E78: cuerpo de la piedra
uniform vec3 color_violeta : source_color = vec3(0.431373, 0.309804, 0.768627);  // #6E4FC4
uniform float alfa_min = 0.35;
uniform float alfa_max = 0.7;
uniform float tam_losa = 0.8;  // m
uniform float flujo = 0.1;  // m/s a los que derivan los remolinos
uniform float distorsion = 0.006;  // desplazamiento del fondo, en UV de pantalla
uniform float fresnel_potencia = 2.5;
uniform float progreso : hint_range(0.0, 1.0) = 1.0;
uniform vec3 origen = vec3(0.0);  // en el mundo: de dónde parte la materialización
uniform float alcance = 14.0;  // m hasta el borde más lejano
uniform float borde = 0.25;  // fracción del alcance que dura el frente de niebla
uniform float suelo = 0.0;

uniform sampler2D pantalla : hint_screen_texture, filter_linear;
uniform sampler2D profundidad : hint_depth_texture, filter_nearest;

varying vec3 pos_w;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Ruido de gradiente (no de valores: aquel deja manchas cuadradas alineadas con los ejes), entre 0 y 1.
vec2 pendiente(vec2 i) {
	float a = azar(i) * TAU;
	return vec2(cos(a), sin(a));
}

float ruido(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	float a = dot(pendiente(i), f);
	float b = dot(pendiente(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));
	float c = dot(pendiente(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));
	float d = dot(pendiente(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));
	return clamp(0.5 + mix(mix(a, b, u.x), mix(c, d, u.x), u.y), 0.0, 1.0);
}

// Tres capas, cada una girada respecto a la anterior.
float bruma(vec2 p) {
	mat2 giro = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8));
	float r = ruido(giro * p) * 0.6;
	p = giro * giro * p;
	r += ruido(p * 2.17 + 7.3) * 0.28;
	return r + ruido(giro * p * 4.31 + 1.9) * 0.12;
}

// Losas de Voronoi: x = distancia a la junta (en celdas), y = un número propio de la losa.
vec2 losas(vec2 p) {
	vec2 n = floor(p);
	vec2 f = fract(p);
	vec2 cerca_g = vec2(0.0);
	vec2 cerca_r = vec2(0.0);
	float menor = 8.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 r = g + vec2(azar(n + g), azar(n + g + 19.7)) * 0.7 + 0.15 - f;
			float d = dot(r, r);
			if (d < menor) {
				menor = d;
				cerca_r = r;
				cerca_g = g;
			}
		}
	}
	float junta = 8.0;
	for (int j = -2; j <= 2; j++) {
		for (int i = -2; i <= 2; i++) {
			vec2 g = cerca_g + vec2(float(i), float(j));
			vec2 r = g + vec2(azar(n + g), azar(n + g + 19.7)) * 0.7 + 0.15 - f;
			if (dot(cerca_r - r, cerca_r - r) > 0.0001) {
				junta = min(junta, dot(0.5 * (cerca_r + r), normalize(r - cerca_r)));
			}
		}
	}
	return vec2(junta, azar(n + cerca_g + 3.1));
}

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	float t = TIME * flujo;
	// En los costados la altura entra en el dibujo: sin rayas verticales.
	vec2 p = pos_w.xz + pos_w.y * vec2(0.73, 0.61) * (1.0 - suelo);

	// La materialización: un frente de niebla, no una línea.
	float lejos = distance(pos_w, origen) / alcance + (bruma(p * 1.3 + TIME * 0.4) - 0.5) * 0.5;
	float frente = mix(-borde - 0.3, 1.0 + borde + 0.3, progreso) - lejos;
	if (progreso < 1.0 && frente < 0.0) {
		discard;
	}
	float formado = progreso < 1.0 ? smoothstep(0.0, borde, frente) : 1.0;

	vec2 remolino = vec2(bruma(p * 0.4 + vec2(t, -t * 0.7)), bruma(p * 0.4 + vec2(5.2 - t * 0.8, t)));
	float violeta = smoothstep(0.52, 0.7, bruma(p * 0.45 + remolino * 2.2 + t * 0.5));
	vec3 tono = mix(color_hondo, color * 0.5, smoothstep(0.35, 0.8, bruma(p * 1.1 - remolino * 1.5 + t)));
	tono = mix(tono, color_violeta, violeta);
	float alfa = mix(alfa_min, alfa_max, bruma(p * 0.9 + remolino * 2.0 - t * 1.5));

	if (suelo > 0.5) {
		// Juntas torcidas y ondulando despacio (solo el dibujo: la malla no se mueve). Giradas: nada sigue los ejes.
		vec2 q = mat2(vec2(0.866, 0.5), vec2(-0.5, 0.866)) * (pos_w.xz + (remolino - 0.5) * 0.3
				+ (vec2(ruido(pos_w.xz * 2.6 + t * 2.0), ruido(pos_w.xz * 2.6 - t * 2.0 + 4.0)) - 0.5) * 0.12);
		vec2 l = losas(q / tam_losa);
		float veta = (1.0 - smoothstep(0.008, 0.045, l.x)) * smoothstep(0.3, 0.75, bruma(pos_w.xz * 0.8 + t * 1.6));
		// Cada losa con su tono, gastada (moteada) y con el canto en sombra: se lee como piedra, no como reflejos.
		tono *= mix(0.7, 1.15, l.y) * (0.8 + 0.4 * bruma(pos_w.xz * 4.5));
		tono *= mix(0.55, 1.0, smoothstep(0.02, 0.2, l.x));
		tono = mix(tono, color * 0.85, veta * 0.65);
		alfa += veta * 0.2 + (1.0 - smoothstep(0.02, 0.12, l.x)) * 0.1;
		// Niebla por debajo: se muestrea donde el rayo de la cámara cruzaría un plano 0,9 m más abajo.
		vec3 rayo = -INV_VIEW_MATRIX[2].xyz;
		vec2 abajo = pos_w.xz + rayo.xz / max(-rayo.y, 0.2) * 0.9;
		float niebla = smoothstep(0.5, 0.8, bruma(abajo * 0.8 + vec2(t * 1.3, t * 0.4)));
		tono = mix(tono, mix(color, color_violeta, 1.0 - violeta), niebla * 0.35);
		alfa += niebla * 0.12;
	} else {
		float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_potencia);
		// Piedra: moteada y con las juntas torcidas entre tambores e hiladas.
		float hilada = fract(pos_w.y / 0.42 + (bruma(pos_w.xz * 2.0) - 0.5) * 0.35);
		tono *= (0.72 + 0.55 * bruma(p * 4.5)) * mix(0.55, 1.0, smoothstep(0.0, 0.12, min(hilada, 1.0 - hilada)));
		tono += color * fresnel * 0.15;
		alfa += fresnel * 0.15 + 0.08;
		// Las caras planas se distinguen entre sí por cuánto miran al cielo.
		tono *= 0.8 + 0.35 * clamp((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).y, 0.0, 1.0);
	}

	// Reborde claro: dónde acaba lo pisable.
	float reborde = smoothstep(0.35, 1.0, UV2.y);
	tono = mix(tono, color * 0.95, reborde * 0.6);
	alfa = clamp(alfa + reborde * 0.3, 0.0, 0.92);

	// Jirones.
	if (UV2.x > 0.0) {
		float jiron = bruma(p * 3.0 + pos_w.y * 2.0 + vec2(t * 2.0, -t));
		alfa *= clamp(1.0 - UV2.x * 1.05 - (jiron - 0.5) * 2.2 * min(UV2.x * 3.0, 1.0), 0.0, 1.0);
	}

	// El frente lleva un halo claro mientras se forma.
	float halo = progreso < 1.0 ? 1.0 - formado : 0.0;
	tono += color * halo * 0.6;
	alfa *= formado;

	if (suelo > 0.5) {
		// El fondo deformado, como el aire sobre el fuego. Una muestra más cercana que el suelo (el caballero, una
		// vasija) se descarta: no deja fantasmas.
		vec2 d = vec2(bruma(pos_w.xz * 1.4 + t * 2.5), bruma(pos_w.xz * 1.4 - t * 2.0 + 3.1)) - 0.5;
		vec2 uv = SCREEN_UV + d * distorsion * 4.0 * formado;
		float z = textureLod(profundidad, uv, 0.0).r;
		vec4 vista = INV_PROJECTION_MATRIX * vec4(uv * 2.0 - 1.0, z, 1.0);
		if (-vista.z / vista.w < -VERTEX.z - 0.02) {
			uv = SCREEN_UV;
		}
		ALBEDO = mix(textureLod(pantalla, uv, 0.0).rgb, tono, alfa);
		ALPHA = 1.0;
	} else {
		ALBEDO = tono;
		ALPHA = alfa;
	}
}
