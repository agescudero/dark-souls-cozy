// Acabado del escenario: todo se pinta por código desde la posición en el mundo, sin texturas dibujadas ni
// coordenadas UV («triplanar»: cada cara toma el dibujo del plano al que más mira).
//   tipo 0  piedra: sillares en los lados, con musgo que cuelga del borde de arriba y manchas de humedad;
//           arriba, según «cubierta»: 0 piedra con musgo, 1 hierba con losas que asoman, 2 tierra, 3 musgo;
//           4 roca suelta (sin sillares)
//   tipo 1  adobe: revoque con ladrillos al descubierto y salpicaduras de barro abajo
//   tipo 2  madera: tablas con veta
//   tipo 3  tejado: hileras de tejas con verdín
// Lo que cambia de un bloque a otro va en «instance uniform» (cada MeshInstance3D el suyo, mismo material).
// Encima de todo: grano de 2 cm, manchas de suciedad y bultos finos que mueven la normal (relieve sin geometría).
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

// Lo que tapa al caballero (pilares, muros, casas...) se vuelve casi transparente: ver no_tapar.gdshaderinc.
#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;  // R, G, B: manchas grandes, medianas, grano; A: celdas
uniform int tipo = 0;
uniform vec3 color_a : source_color = vec3(0.30, 0.29, 0.34);  // piedra oscura / revoque / madera / teja
uniform vec3 color_b : source_color = vec3(0.45, 0.43, 0.48);  // piedra clara / ladrillo / madera clara / teja clara
uniform vec3 musgo : source_color = vec3(0.33, 0.42, 0.24);
uniform vec3 musgo_claro : source_color = vec3(0.52, 0.58, 0.30);
uniform vec3 tierra : source_color = vec3(0.47, 0.39, 0.28);
uniform vec3 hondo : source_color = vec3(0.035, 0.06, 0.075);  // color al que tiende la piedra al bajar hacia el agua
uniform float relieve = 1.0;  // fuerza de los bultos finos que cogen la luz
uniform float mugre = 0.35;  // cuánto oscurecen las manchas grandes de suciedad (0 = limpio)

instance uniform float tope = 0.0;  // altura (mundo) del borde de arriba del bloque
instance uniform float base = -4.0;  // altura de su base (si está sobre el suelo, oscurece el pie)
instance uniform float cubierta = 1.0;
instance uniform float tono = 0.0;  // -1..1: un bloque más oscuro o más claro que otro

varying vec3 pos_w;
varying vec3 nor_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nor_w = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

vec4 rd(vec2 p) {
	return texture(ruido, p);
}

// Altura de los bultos finos (en metros) en un punto del plano de la cara: picado de 2 cm y ondulación de 15 cm.
float altura(vec2 q) {
	return 0.004 * rd(q * 0.35).b + 0.012 * rd(q * 0.6).g;
}

// Sillares: devuelve (color, sombreado del canto) para la coordenada de pared (u a lo largo, v = altura).
vec3 sillares(vec2 uv, out float canto) {
	float alto = 0.36;
	float fila = floor(uv.y / alto);
	float ancho = 0.62 + 0.25 * hash(vec2(fila, 3.1));
	float u = uv.x + hash(vec2(fila, 7.7)) * 2.0;
	vec2 id = vec2(floor(u / ancho), fila);
	vec2 f = vec2(fract(u / ancho), fract(uv.y / alto));
	vec2 d = min(f, 1.0 - f) * vec2(ancho, alto);
	float borde = min(d.x, d.y) + (rd(uv * 0.9).b - 0.5) * 0.025;
	float junta = 1.0 - smoothstep(0.008, 0.03, borde);
	float h = hash(id);
	vec3 c = mix(color_a, color_b, clamp(h * 0.7 + 0.15 + tono * 0.25, 0.0, 1.0));
	c *= 0.82 + 0.3 * rd(uv * 0.35 + id * 0.13).g;
	// canto de arriba más claro y de abajo más oscuro: cada sillar parece abultado con luz cenital
	canto = smoothstep(0.07, 0.0, (1.0 - f.y) * alto) * 0.18 - smoothstep(0.06, 0.0, f.y * alto) * 0.16;
	return mix(c, c * 0.45, junta);
}

// Losas del suelo (vistas desde arriba).
vec3 losas(vec2 p, out float junta) {
	vec2 t = p / 0.7;
	vec2 id = floor(t);
	vec2 f = fract(t);
	vec2 d = min(f, 1.0 - f) * 0.7;
	float borde = min(d.x, d.y) + (rd(p * 1.3).b - 0.5) * 0.03;
	junta = 1.0 - smoothstep(0.01, 0.035, borde);
	vec3 c = mix(color_a, color_b, 0.35 + 0.5 * hash(id));
	return c * (0.85 + 0.25 * rd(p * 0.4).g);
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = normalize(nor_w);
	vec3 p = pos_w;
	float arriba = smoothstep(0.55, 0.85, n.y);
	vec2 pared = vec2(abs(n.x) > abs(n.z) ? p.z : p.x, p.y);  // coordenadas en el plano de la pared
	vec4 r_suelo = rd(p.xz * 0.12);
	vec4 r_fino = rd(p.xz * 0.9);
	vec3 c;
	float rugo = 0.95;

	if (tipo == 0) {
		float canto = 0.0;
		vec3 lado;
		if (cubierta > 3.5) {  // roca suelta: sin sillares, solo vetas y manchas
			lado = mix(color_a, color_b, rd(pared * 0.7 + p.xz * 0.3).g) * (0.85 + 0.25 * rd(pared * 2.0).b);
		} else {
			lado = sillares(pared, canto);
		}
		lado += canto;
		// manchas verticales de humedad que bajan desde arriba
		float churrete = smoothstep(0.62, 0.8, rd(vec2(pared.x * 0.5, p.y * 0.03)).g);
		lado *= 1.0 - 0.25 * churrete * smoothstep(-3.0, tope, p.y);
		// musgo colgando del borde de arriba, con el filo ondulado
		float cuelga = tope - p.y;
		float hasta = (cubierta > 0.5 ? 0.10 : 0.04) + 0.28 * rd(vec2(pared.x * 0.22, 0.5)).g * rd(vec2(pared.x * 0.07, 0.2)).r * 2.0;
		float musgo_lado = 1.0 - smoothstep(hasta - 0.025, hasta, cuelga);
		vec3 m = mix(musgo, musgo_claro, rd(pared * 0.6).g) * (0.85 + 0.25 * rd(pared * 2.5).b);
		lado = mix(lado, m * 0.85, musgo_lado);
		// hacia el agua, la piedra se apaga y se vuelve azulada (da profundidad); y al pie de un muro, sombra
		lado = mix(hondo, lado, smoothstep(-2.6, -0.2, p.y));
		if (base > -1.0) {
			lado *= mix(0.6, 1.0, smoothstep(0.0, 0.3, p.y - base));
		}

		vec3 cima;
		if (cubierta < 0.5 || cubierta > 3.5) {  // piedra desnuda con calvas de musgo
			float j;
			cima = losas(p.xz + 0.31, j);
			cima = mix(cima, cima * 0.5, j);
			cima = mix(cima, mix(musgo, musgo_claro, r_fino.g), smoothstep(0.45, 0.6, r_suelo.g));
		} else if (cubierta < 1.5 || cubierta > 2.5) {  // hierba (o musgo de pilar) con losas que asoman
			float claro = smoothstep(0.3, 0.8, r_suelo.r * 0.7 + rd(p.xz * 0.3).g * 0.5 - 0.1);
			cima = mix(musgo, musgo_claro, claro * 0.85);
			cima *= 0.9 + 0.18 * rd(p.xz * 2.1).b;
			float j;
			vec3 l = losas(p.xz, j);
			float calva = smoothstep(0.66, 0.69, rd(p.xz * 0.05 + 0.37).r * 0.8 + rd(p.xz * 0.25).g * 0.35
					+ (cubierta > 2.5 ? 0.08 : 0.0));
			cima = mix(cima, mix(l, l * 0.5, j), calva);
			cima = mix(cima, tierra * 0.9, smoothstep(0.7, 0.78, r_suelo.r) * (1.0 - calva) * 0.7);
		} else {  // tierra pisada con guijarros y matojos
			cima = tierra * (0.8 + 0.3 * r_suelo.g) * (0.9 + 0.2 * rd(p.xz * 2.4).b);
			float guijarro = step(0.93, rd(p.xz * 0.55).a) * 0.25;
			cima = mix(cima, color_b, guijarro);
			cima = mix(cima, musgo * 0.9, smoothstep(0.66, 0.72, r_suelo.r) * 0.8);
		}
		c = mix(lado, cima, arriba);
	} else if (tipo == 1) {  // adobe
		vec3 revoque = color_a * (0.86 + 0.2 * rd(pared * 0.5).g) * (0.94 + 0.1 * rd(pared * 3.0).b);
		vec2 lt = pared / vec2(0.26, 0.12);
		lt.x += floor(lt.y) * 0.5;
		vec2 lf = fract(lt);
		float lj = 1.0 - smoothstep(0.0, 0.08, min(min(lf.x, 1.0 - lf.x) * 2.0, min(lf.y, 1.0 - lf.y)));
		vec3 ladrillo = mix(color_b * (0.85 + 0.3 * hash(floor(lt))), color_b * 0.45, lj);
		float desconchon = smoothstep(0.83, 0.86, rd(pared * 0.3 + 0.5).r + 0.25 * rd(pared * 1.1).g);
		c = mix(revoque, ladrillo, desconchon);
		c *= mix(0.62, 1.0, smoothstep(0.0, 0.35 + 0.15 * rd(pared * 0.8).g, p.y - max(base, 0.0)));
		c = mix(c, color_a * 1.05, arriba);
	} else if (tipo == 2) {  // madera
		float veta = rd(vec2(pared.x * 0.25, pared.y * 5.0)).g;
		float tabla = floor(pared.y / 0.09);
		c = mix(color_a, color_b, 0.3 + 0.45 * hash(vec2(tabla, 1.0))) * (0.75 + 0.45 * veta);
		c *= 1.0 - 0.4 * (1.0 - smoothstep(0.0, 0.08, fract(pared.y / 0.09)));
		rugo = 0.85;
	} else {  // tejado
		float fila_f = p.y / 0.1;
		float fila = floor(fila_f);
		vec2 id = vec2(floor(p.z / 0.15 + fila * 0.5), fila);
		vec3 teja = mix(color_a, color_b, hash(id) * 0.8);
		teja *= 0.62 + 0.38 * smoothstep(0.0, 0.7, fract(fila_f));  // la teja de arriba hace sombra sobre la de abajo
		teja *= 0.9 + 0.2 * rd(p.xz * 2.0).b;
		float verdin = smoothstep(0.7, 0.8, rd(vec2(p.z, p.y) * 0.25).r + 0.2 * rd(p.xz * 0.7).g);
		c = mix(teja, musgo * 0.8, verdin * 0.55);
		rugo = 0.8;
	}
	// Detalle a la escala que se ve desde la cámara (cada píxel de pantalla son 1-2 cm): grano de 2 cm y de 1 cm en el color
	// y, en la luz, la pendiente de los bultos finos (se mide la altura en tres puntos y se inclina la normal).
	vec2 q = arriba > 0.5 ? p.xz : pared;
	c *= (0.84 + 0.32 * rd(q * 0.35 + 0.17).b) * (0.92 + 0.16 * rd(q * 0.9 + 0.41).b);
	// manchas grandes de suciedad y humedad: lo apagan todo un poco, sin dibujo (más sombrío, más viejo)
	float sucio = smoothstep(0.35, 0.7, rd(p.xz * 0.035 + pared * 0.02).r);
	c *= 1.0 - mugre * sucio * (1.0 - 0.5 * arriba);
	c = mix(c, c * vec3(0.92, 0.95, 1.0), sucio * 0.5);
	float e = 0.01;
	float h0 = altura(q);
	vec2 pendiente = vec2(altura(q + vec2(e, 0.0)) - h0, altura(q + vec2(0.0, e)) - h0) / e * relieve;
	vec3 nn;
	if (arriba > 0.5) {
		nn = normalize(n - vec3(pendiente.x, 0.0, pendiente.y));
	} else {
		vec3 eje = abs(n.x) > abs(n.z) ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
		nn = normalize(n - eje * pendiente.x - vec3(0.0, pendiente.y, 0.0));
	}
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	ALBEDO = c;
	ROUGHNESS = rugo;
	SPECULAR = 0.25;
}
