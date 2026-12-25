shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
// Material compartido de los personajes fundidos (arte/fundir_personaje.gd, tarea fundir-personajes). Todo lo que
// distinguía a un material de otro viaja en cada vértice. Calca el StandardMaterial3D que deja
// importar_personaje.acabar() y madera.gdshader: si cambia cualquiera de los dos, cambiar aquí.
//   COLOR     rgb: color (sRGB; en madera, el de la madera clara) · a: contraste de la veta
//   CUSTOM0/1 posición y normal de la pieza suelta (la textura no «nada» con el esqueleto); la tela no los usa
//   CUSTOM2   liso: rugosidad, metal, especular, relieve · madera: color de la veta (lineal) y espaciado
//   CUSTOM3   contorno, escala de la capa de detalle, índice (detalle: 0 poro, 1 tejido, 2 hebras; madera: oscurecer),
//             bits: tipo (0 liso, 1 madera, 2 hueco negro) + 4·marca de tinte + 16·tela deformada

uniform sampler2D grano_color : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grano_rugosidad : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relieve : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D poro : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D poro_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tejido : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D tejido_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hebras : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D hebras_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

// Tintes de un personaje concreto (el material es de todos).
instance uniform vec4 tinte_ropa = vec4(0.0);  // alfa 0: sin teñir. Se le da un Color (sRGB, como albedo_color)
instance uniform float apagar_tela = 1.0;  // multiplica la ropa (refugiado)
instance uniform float caido = 0.0;  // 1: cuerpo caído, más gris y oscuro (CuerpoCaido.apagado)
const float CAIDO_OSCURO = 0.5;  // CuerpoCaido.OSCURO
const float CAIDO_GRIS = 0.6;  // CuerpoCaido.DESATURADO

const float ESCALA = 3.0;  // ESCALA de importar_personaje.gd
const float CONTORNO_TINTE = 0.5;
// madera.gdshader
const float ONDULACION = 0.3;
const vec2 EJE = vec2(-0.42, -0.12);
const float FIBRA = 0.08;
const float MANCHAS = 0.08;

varying vec3 uv1_peso;
varying vec3 uv1_pos;
varying vec3 uv2_pos;
varying vec3 p_pieza;
varying flat int tipo;
varying flat int marca;
varying flat int indice_detalle;
varying vec4 datos;
varying vec4 color_v;
varying vec2 contorno_y_escala;
varying flat float oscurecer;

vec3 perpendicular(vec3 n) {
	return normalize(cross(n, abs(n.y) < 0.99 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
}

void vertex() {
	int bits = int(CUSTOM3.w + 0.5);
	tipo = bits & 3;
	marca = (bits >> 2) & 3;
	bool deformada = bits >= 16;
	indice_detalle = int(CUSTOM3.z + 0.5);
	oscurecer = CUSTOM3.z;
	datos = CUSTOM2;
	color_v = COLOR;
	contorno_y_escala = CUSTOM3.xy;
	vec3 p = deformada ? VERTEX : CUSTOM0.xyz;
	vec3 n = deformada ? NORMAL : CUSTOM1.xyz;
	p_pieza = p;
	uv1_peso = pow(abs(n), vec3(2.0));
	uv1_peso /= dot(uv1_peso, vec3(1.0));
	uv1_pos = p * ESCALA * vec3(1.0, -1.0, 1.0);
	uv2_pos = p * CUSTOM3.y * vec3(1.0, -1.0, 1.0);
	// Tangente y binormal del triplanar, como las del StandardMaterial3D; en las piezas rígidas, giradas como ha girado
	// la pieza (el giro sale de comparar el marco que llega con el que tenía en reposo).
	vec3 tri_t = normalize(vec3(0.0, 0.0, -1.0) * abs(n.x) + vec3(1.0, 0.0, 0.0) * abs(n.y)
			+ vec3(1.0, 0.0, 0.0) * abs(n.z));
	vec3 tri_b = normalize(vec3(0.0, 1.0, 0.0) * abs(n.x) + vec3(0.0, 0.0, -1.0) * abs(n.y)
			+ vec3(0.0, 1.0, 0.0) * abs(n.z));
	if (deformada) {
		TANGENT = tri_t;
		BINORMAL = tri_b;
	} else {
		vec3 n0 = normalize(n);
		vec3 a0 = perpendicular(n0);
		vec3 b0 = cross(n0, a0);
		vec3 t = TANGENT;
		vec3 b = BINORMAL;
		vec3 nn = NORMAL;
		TANGENT = normalize(t * dot(a0, tri_t) + b * dot(b0, tri_t) + nn * dot(n0, tri_t));
		BINORMAL = normalize(t * dot(a0, tri_b) + b * dot(b0, tri_b) + nn * dot(n0, tri_b));
	}
}

vec4 triplanar(sampler2D s, vec3 pos) {
	return texture(s, pos.xy) * uv1_peso.z + texture(s, pos.xz) * uv1_peso.y
			+ texture(s, pos.zy * vec2(-1.0, 1.0)) * uv1_peso.x;
}

vec3 a_lineal(vec3 c) {
	return mix(pow((c + vec3(0.055)) * (1.0 / 1.055), vec3(2.4)), c * (1.0 / 12.92), lessThan(c, vec3(0.04045)));
}

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float ruido(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i + vec3(0, 0, 0)), hash(i + vec3(1, 0, 0)), f.x),
			mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x),
			mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

float nitidez(float fase) {
	return 1.0 - smoothstep(0.15, 0.4, fwidth(fase));
}

vec3 apagado(vec3 c) {  // sobre el color sRGB, como CuerpoCaido._apagar
	return mix(c, vec3(dot(c, vec3(0.2126, 0.7152, 0.0722))), CAIDO_GRIS) * CAIDO_OSCURO;
}

vec3 a_srgb(vec3 c) {
	return mix((1.0 + 0.055) * pow(c, vec3(1.0 / 2.4)) - 0.055, c * 12.92, lessThan(c, vec3(0.0031308)));
}

void fragment() {
	CLEARCOAT = 0.0;
	if (tipo == 1) {  // madera (madera.gdshader)
		vec3 p = p_pieza;
		float espaciado = datos.w;
		float onda = ruido(p * vec3(9.0, 3.0, 9.0)) - 0.5;
		float fase = length(p.xz - EJE) / espaciado + ONDULACION * 2.0 * onda;
		float f = fract(fase);
		float banda = smoothstep(0.55, 0.82, f) * (1.0 - smoothstep(0.9, 1.0, f));
		banda = mix(0.22, banda, nitidez(fase));
		vec3 q = p * vec3(320.0, 14.0, 320.0);
		float estria = (ruido(q) - 0.5) * nitidez(q.x) * nitidez(q.z);
		float tono = 1.0 + MANCHAS * 2.0 * (ruido(p * 7.0 + 3.1) - 0.5);
		vec3 clara = color_v.rgb;
		vec3 veta = datos.rgb;
		if (caido > 0.5) {
			clara = apagado(clara);
			veta = a_lineal(apagado(a_srgb(veta)));
		}
		vec3 c = mix(a_lineal(clara), veta, clamp(banda * color_v.a + estria * FIBRA * 2.0, 0.0, 1.0));
		ALBEDO = c * tono * oscurecer;
		ROUGHNESS = 0.45;
		SPECULAR = 0.5;
		CLEARCOAT = 0.3;
		CLEARCOAT_ROUGHNESS = 0.35;
		RIM = 0.2;
		RIM_TINT = CONTORNO_TINTE;
	} else if (tipo == 2) {  // hueco negro: se lee negro desde cualquier ángulo
		ALBEDO = vec3(0.0);
		SPECULAR = 0.0;
		ROUGHNESS = 1.0;
	} else {
		vec3 c = color_v.rgb;
		float metalico = datos.y;
		float aspero = datos.x;
		if (caido > 0.5) {
			c = apagado(c);
			metalico *= 0.5;
			aspero = max(aspero, 0.75);
		}
		// marca 1: la ropa de un vecino; 3: la capa y el penacho del caballero.
		if ((marca == 1 || marca == 3) && tinte_ropa.a > 0.0) {
			c = a_srgb(tinte_ropa.rgb);  // un Color por instancia llega ya pasado a lineal
		}
		if (marca == 1 || marca == 2) {
			c *= apagar_tela;
		}
		ALBEDO = a_lineal(c) * triplanar(grano_color, uv1_pos).rgb;
		METALLIC = metalico;
		SPECULAR = datos.z;
		ROUGHNESS = triplanar(grano_rugosidad, uv1_pos).r * aspero;
		NORMAL_MAP_DEPTH = datos.w;
		RIM = contorno_y_escala.x;
		RIM_TINT = CONTORNO_TINTE;
		vec4 detalle;
		vec3 detalle_n;
		if (indice_detalle == 1) {
			detalle = triplanar(tejido, uv2_pos);
			detalle_n = triplanar(tejido_n, uv2_pos).rgb;
		} else if (indice_detalle == 2) {
			detalle = triplanar(hebras, uv2_pos);
			detalle_n = triplanar(hebras_n, uv2_pos).rgb;
		} else {
			detalle = triplanar(poro, uv2_pos);
			detalle_n = triplanar(poro_n, uv2_pos).rgb;
		}
		NORMAL_MAP = mix(triplanar(relieve, uv1_pos).rgb, detalle_n, detalle.a);
		ALBEDO = mix(ALBEDO, ALBEDO * detalle.rgb, detalle.a);
	}
}
