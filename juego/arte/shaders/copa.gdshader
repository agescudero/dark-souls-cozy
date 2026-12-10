// Árboles del bosque del tutorial (troncos y copas, dibujados con MultiMesh). Cada copia toma un tono un poco distinto
// según dónde está plantada. Lo que tapa al caballero se vuelve casi transparente: ver no_tapar.gdshaderinc.
//
// Tarea mejora-tutorial: que no parezcan de plástico.
//   - copa (parte 1): matas de hojas de 15–25 cm que tuercen la luz y cambian el brillo, degradado por altura (oscura
//     abajo, más clara arriba), la cara de abajo más oscura (oclusión falsa), sin brillo especular y la silueta algo
//     rota (los vértices se desplazan con ruido según su posición: dos vértices en el mismo sitio se mueven igual y la
//     malla no se abre);
//   - tronco (parte 0): corteza con surcos verticales.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform int parte = 1;  // 0 tronco, 1 copa
uniform sampler2D ruido : hint_default_white, filter_linear_mipmap, repeat_enable;
uniform vec3 color : source_color = vec3(0.12, 0.23, 0.18);
uniform float variacion = 0.18;  // cuánto cambia el brillo de un árbol a otro
uniform vec3 tinte : source_color = vec3(0.2, 0.22, 0.12);  // oliva apagado: algunos árboles tiran hacia él
uniform float mezcla_tinte = 0.45;  // cuánto como mucho
uniform vec2 alto_copa = vec2(1.0, 4.4);  // m (en la malla) donde empieza y acaba la copa: para el degradado
uniform float bulto = 0.12;  // m que se desplazan los vértices de la copa

varying float tono;
varying float matiz;
varying vec3 pos_w;
varying vec3 normal_w;
varying vec3 local;

float matas(vec3 p) {
	// Ruido «3D» barato: dos lecturas cruzadas del ruido 2D, a la escala de una mata de hojas (≈ 20 cm).
	return texture(ruido, p.xz * 1.4 + p.y * 0.6).r * 0.6 + texture(ruido, p.xy * 1.4 + p.z * 0.5 + 0.5).g * 0.4;
}

void vertex() {
	vec2 sitio = MODEL_MATRIX[3].xz;
	tono = fract(sin(dot(floor(sitio * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	matiz = fract(sin(dot(floor(sitio * 3.0), vec2(39.346, 11.135))) * 24634.6345);
	local = VERTEX;
	if (parte == 1) {
		float n = textureLod(ruido, VERTEX.xz * 0.6 + VERTEX.y * 0.4 + sitio * 0.13, 0.0).r - 0.5;
		vec2 radial = length(VERTEX.xz) > 0.01 ? normalize(VERTEX.xz) : vec2(0.0);
		VERTEX += vec3(radial.x, 0.4, radial.y) * n * bulto * 2.0;
	}
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_w = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 base = mix(color, tinte * (length(color) / length(tinte)), mezcla_tinte * matiz * matiz);
	base *= 1.0 - variacion * 0.5 + variacion * tono;
	vec3 n = normal_w;
	if (parte == 1) {
		float m = matas(pos_w);
		float e = 0.08;
		vec3 g = vec3(matas(pos_w + vec3(e, 0.0, 0.0)) - m, matas(pos_w + vec3(0.0, e, 0.0)) - m,
				matas(pos_w + vec3(0.0, 0.0, e)) - m);
		n = normalize(n - g * 4.0);
		float altura = smoothstep(alto_copa.x, alto_copa.y, local.y);
		base *= mix(0.62, 1.12, altura);  // degradado: oscura abajo, más clara arriba
		base *= 0.72 + 0.5 * m;  // matas más claras y más oscuras
		base *= mix(0.55, 1.0, smoothstep(-0.6, 0.15, normal_w.y));  // la cara de abajo, en sombra
		base *= 0.92 + 0.16 * texture(ruido, pos_w.xz * 5.0 + pos_w.y * 2.0).b;  // grano
		SPECULAR = 0.1;
		ROUGHNESS = 1.0;
		BACKLIGHT = base * 0.25;
	} else {
		// Corteza: surcos verticales (ruido estirado a lo largo del tronco).
		float ang = atan(local.z, local.x);
		float surco = texture(ruido, vec2(ang * 0.9, local.y * 0.12)).g;
		float surco2 = texture(ruido, vec2(ang * 0.9 + 0.02, local.y * 0.12)).g;
		base *= 0.65 + 0.6 * smoothstep(0.3, 0.7, surco);
		base *= 0.88 + 0.24 * texture(ruido, pos_w.xz * 9.0 + pos_w.y * 6.0).b;
		vec3 tangente = normalize((MODEL_MATRIX * vec4(-sin(ang), 0.0, cos(ang), 0.0)).xyz);  // al mundo: cada árbol va girado
		n = normalize(n + tangente * (surco2 - surco) * 12.0);
		SPECULAR = 0.15;
		ROUGHNESS = 1.0;
	}
	ALBEDO = base;
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
