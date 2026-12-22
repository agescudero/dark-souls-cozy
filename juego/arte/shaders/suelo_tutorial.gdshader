// Suelo del nivel tutorial: bosque frío (musgo y hojarasca oscura), tierra en los caminos, losas en las ruinas y barro
// en las orillas del arroyo. Qué va dónde lo dice el color de cada vértice (lo calcula NivelTutorial):
//   r = camino (1 dentro de lo transitable, 0 en el bosque) · g = losas de las ruinas · b = barro de la orilla.
// El borde del camino se deshilacha con ruido para que no se vea la línea recta de la rejilla.
//
// Tarea mejora-tutorial: que se lea tierra y no un plano liso.
//   - grano fino de 2 a 5 cm en el color y en la luz;
//   - piedrecitas pintadas (celdas de 9 cm: algunas tienen una piedra más clara, con su lado de sombra y su bulto);
//   - tonos: la tierra varía entre parda, ocre y gris; manchas rojizas de hojarasca en el bosque; zonas húmedas,
//     más oscuras y algo menos ásperas;
//   - relieve: la normal se tuerce con el ruido (la malla no trae tangentes: se tuerce en el mundo, no con NORMAL_MAP);
//   - rodadas: dos franjas apenas hundidas a lo largo del sendero; y los dos surcos de derrape del carro, oscuros y
//     húmedos, con el borde levantado más claro.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 musgo_oscuro : source_color = vec3(0.10, 0.15, 0.12);
uniform vec3 musgo : source_color = vec3(0.17, 0.23, 0.17);
uniform vec3 hojarasca : source_color = vec3(0.20, 0.17, 0.13);
uniform vec3 hojarasca_roja : source_color = vec3(0.25, 0.14, 0.09);
uniform vec3 tierra : source_color = vec3(0.29, 0.25, 0.20);
uniform vec3 tierra_ocre : source_color = vec3(0.34, 0.27, 0.17);
uniform vec3 tierra_gris : source_color = vec3(0.27, 0.26, 0.24);
uniform vec3 tierra_clara : source_color = vec3(0.40, 0.35, 0.27);
uniform vec3 piedrecita : source_color = vec3(0.33, 0.31, 0.28);
uniform vec3 losa : source_color = vec3(0.35, 0.35, 0.37);
uniform vec3 junta : source_color = vec3(0.13, 0.15, 0.13);
uniform vec3 barro : source_color = vec3(0.14, 0.12, 0.10);
uniform float relieve = 0.35;  // cuánto tuerce la luz el grano
uniform float mas_musgo = 0.0;  // 0: el musgo de juntas del tramo 1; más, en más juntas y comiéndose más losa
uniform vec3 tinte = vec3(0.0);  // (altura baja, altura alta, fuerza): aclara arriba y oscurece abajo; fuerza 0 = nada
uniform float recorte_oeste = -1.0e9;  // m (x del mundo): no se dibuja nada al oeste de esto. La vista libre del mirador (contemplar-libre) lo usa para quitar la bajada y dejar a la vista el arte

uniform vec4 surcos[12];  // tramos (a.xy, b.xy) de las dos huellas, cada una de lejos hacia el carro
uniform int n_surcos = 0;
uniform vec2 sendero[8];
uniform int n_sendero = 0;
const int TRAMOS_SURCO = 5;  // tramos de cada huella (MapaTutorial.surcos)
const float ANCHO_RODADA = 0.65;  // m del centro del sendero a cada rodada

varying vec3 pos_w;
varying vec3 normal_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_w = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

// Losas: las mismas medidas y proporciones que MapaTutorial (LOSA, LOSAS_*); el paso central va de la rampa
// (HONDONADA, último punto) a la salida norte.
const vec2 LOSA = vec2(0.9, 0.6);
const float LOSAS_AUSENTES = 0.06;
const float LOSAS_HUNDIDAS = 0.08;
const float LOSAS_AGRIETADAS = 0.25;
const vec2 PASO_A = vec2(76.5, 26.0);
const vec2 PASO_B = vec2(86.0, 12.3);

// Azar en [0, 1) por losa y «sal»: cuenta entera de 32 bits, idéntica a MapaTutorial.azar_losa.
float azar_losa(ivec2 id, int sal) {
	uint x = uint(id.x + 1000 + sal * 7919);
	uint y = uint(id.y + 1000);
	uint h = (x * 73856093u) ^ (y * 19349663u);
	h = (h ^ (h >> 13u)) * 1274126177u;
	h = h ^ (h >> 16u);
	return float(h & 16777215u) / 16777216.0;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float grano_en(vec2 p) {
	return texture(ruido, p * 4.0).b * 0.6 + texture(ruido, p * 9.0 + 0.37).b * 0.4;
}

void fragment() {
	if (pos_w.x < recorte_oeste) {
		discard;
	}
	vec2 p = pos_w.xz;
	float grande = texture(ruido, p * 0.04).r;
	float media = texture(ruido, p * 0.17).g;
	float fino = texture(ruido, p * 1.1).b;
	float tonos = texture(ruido, p * 0.09 + vec2(0.3, 0.7)).r;
	float humedad = smoothstep(0.62, 0.8, texture(ruido, p * 0.06 + vec2(0.61, 0.13)).g);
	float grano = grano_en(p);
	vec2 inclina = vec2(0.0);  // cuánto se tuerce la normal en x y z (mundo)
	float e = 0.015;
	inclina += vec2(grano_en(p + vec2(e, 0.0)) - grano, grano_en(p + vec2(0.0, e)) - grano) * -relieve * 6.0;
	inclina += vec2(texture(ruido, p * 1.1 + vec2(0.05, 0.0)).b - fino, texture(ruido, p * 1.1 + vec2(0.0, 0.05)).b - fino) * -relieve * 1.5;

	// Bosque: musgo con manchas de hojarasca, algunas rojizas.
	vec3 bosque = mix(musgo_oscuro, musgo, smoothstep(0.3, 0.7, grande));
	bosque = mix(bosque, hojarasca, smoothstep(0.55, 0.75, media) * 0.6);
	bosque = mix(bosque, hojarasca_roja, smoothstep(0.62, 0.82, tonos) * 0.5);
	// Camino: tierra pisada parda, ocre o gris, más clara por el centro; borde deshilachado.
	float camino = smoothstep(0.42, 0.58, COLOR.r + (media - 0.5) * 0.45);
	vec3 t = mix(tierra, tierra_ocre, smoothstep(0.35, 0.65, tonos));
	t = mix(t, tierra_gris, smoothstep(0.55, 0.8, grande) * 0.6);
	t = mix(t, tierra_clara, smoothstep(0.75, 1.0, COLOR.r) * grande * 0.8);
	// Rodadas del sendero: dos franjas apenas más oscuras y hundidas en el centro del camino.
	float ds = 99.0;
	bool en_punta = false;  // más allá de los extremos del sendero no hay rodadas (harían un lazo)
	vec2 dir_s = vec2(0.0);
	for (int i = 0; i < n_sendero - 1; i++) {
		vec2 a = sendero[i];
		vec2 ab = sendero[i + 1] - a;
		float kk = dot(p - a, ab) / dot(ab, ab);
		vec2 d = p - (a + ab * clamp(kk, 0.0, 1.0));
		if (length(d) < ds) {
			ds = length(d);
			dir_s = d;
			en_punta = (i == 0 && kk < 0.0) || (i == n_sendero - 2 && kk > 1.0);
		}
	}
	float centro = smoothstep(0.8, 1.0, COLOR.r);
	float rodada = (1.0 - smoothstep(0.05, 0.13, abs(ds - ANCHO_RODADA))) * centro * (en_punta ? 0.0 : 1.0);
	t *= 1.0 - 0.13 * rodada;
	vec3 suelo = mix(bosque, t, camino);

	// Piedrecitas pintadas: celdas de 9 cm con su punto; en unas pocas, una piedra más clara.
	vec2 g = p / 0.09;
	vec2 gi = floor(g);
	vec2 gf = fract(g);
	float mejor = 9.0;
	vec2 al_centro = vec2(0.0);
	float suerte = 1.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 o = vec2(float(i), float(j));
			vec2 id = gi + o;
			vec2 punto = o + 0.15 + 0.7 * vec2(hash(id + 3.1), hash(id + 7.7));
			vec2 d = gf - punto;
			float dd = dot(d, d);
			if (dd < mejor) {
				mejor = dd;
				al_centro = d;
				suerte = hash(id);
			}
		}
	}
	float r = mix(0.18, 0.36, fract(suerte * 13.7));
	float hay = step(suerte, mix(0.03, 0.08, camino));
	float dist = sqrt(mejor);
	float piedra_m = hay * (1.0 - smoothstep(r * 0.75, r, dist));
	vec2 lado = al_centro / max(dist, 1e-4);
	float luz_piedra = 0.85 + 0.35 * dot(lado, vec2(-0.6, -0.8)) * smoothstep(0.0, r, dist);  // sombra hacia +x +z
	vec3 piedra_c = piedrecita * (0.8 + 0.35 * hash(gi + 1.9)) * luz_piedra;

	// Losas de las ruinas (tarea mejora-tutorial: lugar antiguo). Hiladas desplazadas media losa; cada losa con su
	// tono y su suerte, con la MISMA cuenta que MapaTutorial.losa_en / azar_losa (el esparcido pone hierba en los
	// huecos): ~6 % faltan (tierra y hierba en el hueco), ~8 % hundidas (más oscuras, con el borde en sombra), ~25 %
	// con una grieta; musgo en la mayoría de las juntas, que invade el borde de algunas losas; más claras y gastadas
	// por el paso central (de la rampa a la salida norte).
	vec2 q = p / LOSA;
	q.x += floor(q.y) * 0.5;
	vec2 id = floor(q);
	vec2 f = fract(q);
	ivec2 iid = ivec2(id);
	float suerte_losa = azar_losa(iid, 0);
	bool ausente = suerte_losa < LOSAS_AUSENTES;
	bool hundida = !ausente && suerte_losa < LOSAS_AUSENTES + LOSAS_HUNDIDAS;
	float borde = min(min(f.x, 1.0 - f.x) * LOSA.x, min(f.y, 1.0 - f.y) * LOSA.y);  // m hasta el borde de la losa
	vec2 c = f - 0.5;
	float paso = 1.0 - smoothstep(0.6, 2.8, abs(dot(p - PASO_A, normalize(vec2(-(PASO_B - PASO_A).y, (PASO_B - PASO_A).x)))));
	vec3 piedra = losa * (0.68 + 0.55 * azar_losa(iid, 2)) * (0.85 + 0.3 * media);
	piedra *= 1.0 + 0.22 * paso;  // gastadas por el paso
	piedra *= 0.9 + 0.2 * grano;
	piedra *= 1.0 - 0.3 * smoothstep(0.58, 0.8, texture(ruido, p * 0.5 + 0.4).b) * (1.0 - paso);  // manchas de mugre
	piedra *= mix(0.82, 1.0, smoothstep(0.02, 0.1, borde));  // suciedad en los cantos
	// Grieta: una línea fina y quebrada que cruza la losa.
	if (azar_losa(iid, 1) < LOSAS_AGRIETADAS) {
		float ang = azar_losa(iid, 3) * 3.1416;
		vec2 lp = c * LOSA;
		float d = abs(dot(lp, vec2(cos(ang), sin(ang))) + (texture(ruido, p * 2.3).g - 0.5) * 0.14 + (texture(ruido, p * 7.0).r - 0.5) * 0.05);
		float grieta = (1.0 - smoothstep(0.004, 0.012, d)) * step(abs(dot(lp, vec2(-sin(ang), cos(ang)))), 0.32);
		piedra = mix(piedra, junta * 0.6, grieta);
	}
	// Musgo en las juntas (en ~60 % de ellas) y comiéndose el borde de algunas losas.
	float hay_musgo = smoothstep(0.36 - 0.2 * mas_musgo, 0.44 - 0.2 * mas_musgo, texture(ruido, p * 0.35 + 0.21).r);
	float come = hay_musgo * smoothstep(0.45, 0.8, texture(ruido, p * 1.3).g) * 0.13 * (1.0 + mas_musgo);
	vec3 musgo_junta = mix(vec3(0.15, 0.21, 0.11), vec3(0.24, 0.31, 0.15), fino);
	piedra = mix(piedra, musgo_junta, (1.0 - smoothstep(0.015, 0.035 + come, borde)) * hay_musgo);
	vec3 junta_c = mix(junta, musgo_junta, hay_musgo);
	piedra = mix(junta_c, piedra, smoothstep(0.012, 0.03, borde));
	if (hundida) {
		piedra *= 0.7;
		piedra *= mix(0.55, 1.0, smoothstep(0.02, 0.09, borde));  // el borde de las vecinas le hace sombra
	}
	if (ausente) {
		vec3 hueco = mix(tierra * 0.75, musgo, smoothstep(0.35, 0.65, media));
		piedra = mix(junta, hueco * (0.8 + 0.3 * grano), smoothstep(0.015, 0.06, borde));
	}
	float losas = smoothstep(0.4, 0.6, COLOR.g + (grande - 0.5) * 0.3);
	// Relieve: los cantos de cada losa se redondean (y en las hundidas y los huecos, la pared de las vecinas).
	vec2 al_borde = abs(c.x) * LOSA.x > abs(c.y) * LOSA.y ? vec2(sign(c.x), 0.0) : vec2(0.0, sign(c.y));
	float canto = 1.0 - smoothstep(0.0, 0.05, borde);
	inclina += al_borde * canto * (hundida || ausente ? -0.9 : 0.6) * losas;
	float barro_m = smoothstep(0.3, 0.8, COLOR.b);
	float sin_piedras = (1.0 - losas) * (1.0 - barro_m * 0.7);
	suelo = mix(suelo, piedra_c, piedra_m * sin_piedras);
	inclina += lado * piedra_m * sin_piedras * 0.9;
	suelo = mix(suelo, piedra, losas);
	// Barro en las orillas.
	suelo = mix(suelo, barro, barro_m);

	// Surcos de derrape: huella oscura y húmeda, borde levantado más claro; aparecen poco a poco desde lejos.
	float dsur = 99.0;
	float a_lo_largo = 0.0;
	vec2 dir_sur = vec2(0.0);
	for (int i = 0; i < n_surcos; i++) {
		vec2 a = surcos[i].xy;
		vec2 ab = surcos[i].zw - a;
		float k = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0);
		vec2 d = p - (a + ab * k);
		if (length(d) < dsur) {
			dsur = length(d);
			dir_sur = d;
			a_lo_largo = (float(i % TRAMOS_SURCO) + k) / float(TRAMOS_SURCO);
		}
	}
	float aparece = smoothstep(0.0, 0.3, a_lo_largo);
	float hondo = (1.0 - smoothstep(0.075, 0.1, dsur)) * aparece;
	float labio = smoothstep(0.085, 0.105, dsur) * (1.0 - smoothstep(0.105, 0.16, dsur)) * aparece;
	suelo = mix(suelo, barro * 0.95, hondo * 0.8);
	suelo = mix(suelo, tierra_clara, labio * 0.45);
	vec2 fuera = dir_sur / max(dsur, 1e-4);
	inclina += -fuera * smoothstep(0.03, 0.09, dsur) * hondo * 0.8 + fuera * labio * 0.5;
	inclina += -dir_s / max(ds, 1e-4) * sign(ds - ANCHO_RODADA) * rodada * 0.25 * camino;

	// Zonas húmedas: más oscuras y algo menos ásperas.
	float humedo = max(humedad * 0.7, hondo);
	ALBEDO = suelo * (0.82 + 0.36 * grano) * (1.0 - 0.28 * humedo * (1.0 - losas));
	ALBEDO *= 1.0 + tinte.z * (clamp((pos_w.y - tinte.x) / max(tinte.y - tinte.x, 0.01), 0.0, 1.0) - 0.5);
	ROUGHNESS = mix(mix(0.95, 0.8, losas), 0.7, humedo * (1.0 - losas));
	vec3 n = normalize(normal_w + vec3(inclina.x, 0.0, inclina.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
