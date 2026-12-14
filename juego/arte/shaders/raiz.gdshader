// Madera viva del poblado Rume (tarea poblado-rume): raíces, tablas, la roca de detrás y el suelo, que es el corte de un
// tocón gigante. A diferencia de madera_decorado, la veta sale de las UV y no de la posición: las raíces se curvan.
//   modo 0  raíz o tabla: UV.x = metros a lo largo de la veta, UV.y = vueltas enteras de la textura alrededor (sin costura)
//   modo 1  suelo: anillos de crecimiento alrededor de «centro» (x, z del mundo), grietas, tierra y musgo
//   modo 2  roca con vetas y humedad
// Por la madera viva corre savia que alumbra («savia» > 0): venas finas ramificadas, a lo largo de la raíz o saliendo del
// árbol por el suelo. Laten despacio y el latido es una onda que nace en el árbol («centro») y se aleja.
// COLOR.r trae la oclusión calculada en Blender. Lo que tapa al caballero se vuelve transparente.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform int modo = 0;
uniform vec3 claro : source_color = vec3(0.33, 0.25, 0.17);
uniform vec3 oscuro : source_color = vec3(0.2, 0.15, 0.11);
uniform vec3 musgo : source_color = vec3(0.24, 0.31, 0.17);
uniform vec3 tierra : source_color = vec3(0.2, 0.15, 0.11);
uniform float cuanto_musgo = 0.6;  // 0 nada, 1 mucho: solo en lo que mira hacia arriba
uniform vec2 centro = vec2(0.0);
uniform float fin_x = 1000.0;  // modo 1: a partir de esta x el suelo se deshace en la hierba de la zona de inicio

uniform float savia = 0.0;  // brillo de las venas en lo alto del latido; 0 = madera muerta
uniform vec3 color_savia : source_color = vec3(0.37, 0.88, 0.72);
const float LATIDO = 5.0;  // s entre latidos (divisor de 3600: TIME vuelve a 0 cada hora y así no da un salto)
const float VEL_LATIDO = 2.2;  // m/s a los que se aleja del árbol

varying vec3 pos_w;
varying vec3 nor_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nor_w = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

vec4 rd(vec2 p) {
	return texture(ruido, p);
}

// El ruido sin su detalle fino: curvas largas. Con el detalle, las venas salen quebradas, como rayos.
vec4 rd_suave(vec2 p) {
	return textureLod(ruido, p, 4.0);
}

vec2 azar2(vec2 celda) {
	// sin seno: con él, la tarjeta da valores algo distintos en cada sitio donde se llama y las venas se llenan de manchas
	vec3 a = fract(celda.xyx * vec3(0.1031, 0.1030, 0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.xx + a.yz) * a.zy);
}

// Metros hasta el borde más cercano de una malla de Voronoi: los bordes se juntan de tres en tres, como los nervios de
// una hoja. «lado» son los metros que mide una celda; en «y» se repite cada «vuelta» celdas (sin costura en la raíz).
float a_la_vena(vec2 u, vec2 lado, float vuelta) {
	vec2 base = floor(u);
	vec2 f = u - base;
	vec2 cerca = vec2(0.0);
	vec2 suya = vec2(0.0);
	float mejor = 1e6;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 celda = base + g;
			vec2 r = (g + 0.15 + 0.7 * azar2(vec2(celda.x, mod(celda.y, vuelta))) - f);
			if (dot(r, r) < mejor) {
				mejor = dot(r, r);
				cerca = r;
				suya = g;
			}
		}
	}
	float borde = 1e6;
	for (int j = -2; j <= 2; j++) {
		for (int i = -2; i <= 2; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 celda = base + g;
			vec2 r = (g + 0.15 + 0.7 * azar2(vec2(celda.x, mod(celda.y, vuelta))) - f);
			if (g != suya) {
				vec2 s = normalize(r - cerca);
				borde = min(borde, dot(0.5 * (r + cerca), s) / length(s / lado));  // de celdas a metros
			}
		}
	}
	return max(borde, 0.0);
}

// Lo que brilla la savia: un hilo fino con un halo tenue. «gasto» (0 a 1) lo apaga a trechos: así se ramifica y se
// pierde en vez de dibujar una red cerrada.
float brillo_savia(float d, float gasto, float lejos) {
	float grueso = mix(0.002, 0.008, gasto);
	float px = max(fwidth(d), 0.002);
	float hilo = smoothstep(grueso + min(px, 0.015), grueso * 0.3, d);
	float halo = exp(-d * 28.0) * 0.22;
	float t = fract(TIME / LATIDO - lejos / (VEL_LATIDO * LATIDO));
	float pulso = exp(-pow((t - 0.25) / 0.11, 2.0)) + 0.5 * exp(-pow((t - 0.52) / 0.12, 2.0));  // «pum, pum» y descanso
	return (hilo + halo) * gasto * (0.2 + 0.8 * pulso);
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = normalize(nor_w);
	vec2 p = pos_w.xz;
	vec2 q = abs(n.y) > 0.6 ? p : vec2(abs(n.x) > abs(n.z) ? pos_w.z : pos_w.x, pos_w.y);
	vec3 c;
	float oclusion = 1.0;
	float surco = 0.0;
	float vena = 0.0;
	if (modo == 0) {
		float veta = rd(vec2(UV.x * 0.13, UV.y)).g;
		float fibra = rd(vec2(UV.x * 0.5, UV.y * 4.0)).b;
		float raya = 0.5 + 0.5 * sin(UV.y * 6.2832 * 4.0 + veta * 11.0 + rd(vec2(UV.x * 0.3, UV.y)).r * 4.0);
		surco = smoothstep(0.75, 1.0, raya);
		c = mix(oscuro, claro, clamp(0.15 + veta * 0.6 + fibra * 0.35, 0.0, 1.0));
		c *= 1.0 - 0.4 * surco;
		oclusion = COLOR.r;
		if (savia > 0.0) {
			vec2 u = vec2(UV.x / 0.8, UV.y * 2.0);
			u.y += (rd_suave(vec2(UV.x * 0.12, 0.2)).g - 0.5) * 1.6;  // serpentea a lo largo, sin romperse a lo ancho
			// a trechos según el sitio, no la UV: cada raíz tiene su parte viva y su parte dormida
			float gasto = smoothstep(0.50, 0.68, rd(p * 0.06 + pos_w.y * 0.07).g);
			vena = brillo_savia(a_la_vena(u, vec2(0.8, 0.15), 2.0), gasto,
					length(p - centro) + pos_w.y);
		}
	} else if (modo == 1) {
		if (pos_w.x > fin_x - 0.7 * rd(p * 0.45).g) {
			discard;
		}
		vec2 d = p - centro;
		float r = length(d) + (rd(p * 0.05).r - 0.5) * 0.6 + (rd(p * 0.22).g - 0.5) * 0.07;
		float ancho = r / 0.21;
		float anillo = fract(ancho);
		float tono = rd(vec2(floor(ancho) * 0.137, 0.31)).b;
		c = mix(oscuro, claro, clamp(0.1 + 0.75 * tono + 0.5 * (rd(p * 0.5).g - 0.5), 0.0, 1.0));
		surco = smoothstep(0.80, 0.94, anillo) * smoothstep(1.0, 0.95, anillo);
		c *= mix(1.0, 0.35, surco);
		c *= 0.9 + 0.1 * sin(r * 110.0 + rd(p * 0.4).b * 5.0);
		float grieta = smoothstep(0.02, 0.0, abs(rd(vec2(atan(d.y, d.x) * 0.95, r * 0.015)).g - 0.5)) * smoothstep(0.9, 2.2, r);
		c *= 1.0 - 0.45 * grieta;
		float sucio = smoothstep(0.52, 0.66, rd(p * 0.11 + 0.4).g * 0.7 + rd(p * 0.6).b * 0.3);
		c = mix(c, tierra * (0.8 + 0.4 * rd(p * 1.4).b), sucio * 0.45);
		if (savia > 0.0) {
			const float RAMAS = 18.0;  // celdas en una vuelta entera alrededor del árbol
			float lejos = length(d);
			vec2 u = vec2(lejos / 0.9, (atan(d.y, d.x) / 6.28318 + 0.5) * RAMAS);
			u += (rd_suave(p * 0.13).rg - 0.5) * vec2(0.8, 1.6);
			float gasto = smoothstep(0.40, 0.62, rd(p * 0.07 + 0.15).g) * smoothstep(5.5, 2.0, lejos);
			vena = brillo_savia(a_la_vena(u, vec2(0.9, 6.28318 * lejos / RAMAS), RAMAS), gasto, lejos);
		}
	} else {
		c = mix(oscuro, claro, rd(q * 0.4 + p * 0.1).g) * (0.8 + 0.4 * rd(q * 1.3).b);
		c *= 1.0 - 0.35 * smoothstep(0.6, 0.8, rd(vec2(q.x * 0.5, pos_w.y * 0.05)).g);
		oclusion = COLOR.r;
	}
	// musgo en lo que mira hacia arriba, a manchas
	float m = smoothstep(0.25, 0.8, n.y) * smoothstep(0.62 - 0.22 * cuanto_musgo, 0.78 - 0.2 * cuanto_musgo, rd(p * 0.16 + pos_w.y * 0.11).g);
	c = mix(c, musgo * (0.7 + 0.6 * rd(q * 1.7).b), m * step(0.01, cuanto_musgo));
	c *= 0.84 + 0.32 * rd(q * 0.9 + 0.2).b;
	c *= mix(0.3, 1.0, oclusion);
	// relieve: los surcos y el grano inclinan la normal
	vec3 inclina = vec3(rd(q * 0.8).b - 0.5, rd(q * 0.8 + 0.37).b - 0.5, rd(q * 0.8 + 0.71).b - 0.5) * 0.5;
	inclina.y -= surco * 0.25;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(n + inclina), 0.0)).xyz);
	ALBEDO = c;
	EMISSION = color_savia * vena * savia * mix(0.4, 1.0, oclusion);
	ROUGHNESS = 0.9;
	SPECULAR = 0.2;
}
