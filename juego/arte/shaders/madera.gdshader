// Madera tallada y barnizada (tarea «juguetes»): la piel de los personajes que se les ve y los huesos de los
// esqueletos (boj). Los colores y el espaciado de cada especie vienen de Maderas (arte/maderas.gd); los pone
// arte/importar_personaje.gd al importar.
//
// Es una madera procedural en 3D: el color sale de la posición del píxel EN EL ESPACIO DE LA PROPIA PIEZA (cada pieza
// del muñeco es un nodo rígido que se anima moviéndose entero), así que la veta va pegada a la pieza y no resbala al
// animar, y no hacen falta coordenadas UV (las piezas hechas por código no las tienen).
//
// «La pieza se talló de un tronco»: los anillos son la distancia a un eje vertical (Y), perturbada con ruido. El eje
// queda a un lado de la pieza y algo por detrás («cuarto aserrado»; el frente de los modelos es +Z): así la cara
// corta los anillos de lado a lado y las vetas cruzan la cara en líneas casi verticales, que la curvatura de la pieza
// arquea. Con el eje justo detrás, el frente queda tangente a los anillos y solo se ve una mancha (probado: una
// diana sobre la nariz). Arriba se ven anillos abiertos, como en una cara de corte. Encima, fibras finas a lo largo
// del eje que solo se ven de cerca.
//
// Suavidad: cada capa (anillos, fibras) se funde con su color medio cuando un ciclo ocupa menos de unos 3 píxeles
// (fwidth de su fase): de lejos queda un tono liso, sin parpadeo ni moiré. Barniz satinado con capa de brillo.
shader_type spatial;

uniform vec4 color_claro : source_color = vec4(0.9, 0.79, 0.63, 1.0);  // madera temprana
uniform vec4 color_veta : source_color = vec4(0.73, 0.56, 0.38, 1.0);  // madera tardía (la banda de cada anillo)
uniform float oscurecer = 1.0;  // multiplica los dos colores: las sombras pintadas de la cara (0,7 / 0,45 / 0,3)
uniform float espaciado = 0.04;  // m entre anillos
uniform float contraste = 0.45;  // cuánto se acerca la banda al color de veta (0 = lisa)
uniform float ondulacion = 0.3;  // ruido en la fase de los anillos, en fracción del espaciado
uniform vec2 eje = vec2(-0.42, -0.12);  // m: dónde corta el eje del tronco el plano XZ de la pieza (a un lado, detrás)
uniform float fibra = 0.08;  // intensidad de las estrías finas
uniform float manchas = 0.08;  // variación lenta de tono (duramen y albura), ± esa fracción
uniform float rugosidad = 0.45;
uniform float barniz = 0.3;
uniform float barniz_rugosidad = 0.35;

uniform bool unido = false;  // piezas unidas (unir_personaje.gd): la veta sale de la posición que tenía la pieza suelta

varying vec3 p_pieza;

void vertex() {
	p_pieza = unido ? CUSTOM0.xyz : VERTEX;
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

// Ruido de valor 3D suave, en 0..1.
float ruido(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i + vec3(0, 0, 0)), hash(i + vec3(1, 0, 0)), f.x),
			mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
			mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// 1 cuando un ciclo de la fase ocupa muchos píxeles; 0 cuando ocupa menos de unos 3 (se funde con su media).
float nitidez(float fase) {
	return 1.0 - smoothstep(0.15, 0.4, fwidth(fase));
}

void fragment() {
	vec3 p = p_pieza;
	// Anillos: distancia al eje del tronco (vertical, detrás de la pieza), ondulada.
	float d = length(p.xz - eje);
	float onda = ruido(p * vec3(9.0, 3.0, 9.0)) - 0.5;
	float fase = d / espaciado + ondulacion * 2.0 * onda;
	float f = fract(fase);
	// Banda tardía: estrecha y oscura, con entrada suave y salida algo más brusca (como la madera de verdad).
	float banda = smoothstep(0.55, 0.82, f) * (1.0 - smoothstep(0.9, 1.0, f));
	banda = mix(0.22, banda, nitidez(fase));
	// Fibras: estrías a lo largo del eje (alargadas en Y).
	vec3 q = p * vec3(320.0, 14.0, 320.0);
	float estria = (ruido(q) - 0.5) * nitidez(q.x) * nitidez(q.z);
	// Manchas lentas de tono.
	float tono = 1.0 + manchas * 2.0 * (ruido(p * 7.0 + 3.1) - 0.5);
	vec3 claro = color_claro.rgb;
	vec3 veta = color_veta.rgb;
	vec3 c = mix(claro, veta, clamp(banda * contraste + estria * fibra * 2.0, 0.0, 1.0));
	ALBEDO = c * tono * oscurecer;
	ROUGHNESS = rugosidad;
	SPECULAR = 0.5;
	CLEARCOAT = barniz;
	CLEARCOAT_ROUGHNESS = barniz_rugosidad;
	RIM = 0.2;
	RIM_TINT = 0.5;
}
