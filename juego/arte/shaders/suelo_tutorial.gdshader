// Suelo del nivel tutorial: bosque frío (musgo y hojarasca oscura), tierra en los caminos, losas en las ruinas y barro
// en las orillas del arroyo. Qué va dónde lo dice el color de cada vértice (lo calcula NivelTutorial):
//   r = camino (1 dentro de lo transitable, 0 en el bosque) · g = losas de las ruinas · b = barro de la orilla.
// El borde del camino se deshilacha con ruido para que no se vea la línea recta de la rejilla.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 musgo_oscuro : source_color = vec3(0.10, 0.15, 0.12);
uniform vec3 musgo : source_color = vec3(0.17, 0.23, 0.17);
uniform vec3 hojarasca : source_color = vec3(0.20, 0.17, 0.13);
uniform vec3 tierra : source_color = vec3(0.29, 0.25, 0.20);
uniform vec3 tierra_clara : source_color = vec3(0.40, 0.35, 0.27);
uniform vec3 losa : source_color = vec3(0.35, 0.35, 0.37);
uniform vec3 junta : source_color = vec3(0.13, 0.15, 0.13);
uniform vec3 barro : source_color = vec3(0.14, 0.12, 0.10);

varying vec3 pos_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 p = pos_w.xz;
	float grande = texture(ruido, p * 0.04).r;
	float media = texture(ruido, p * 0.17).g;
	float grano = texture(ruido, p * 1.1).b;
	// Bosque: musgo con manchas de hojarasca.
	vec3 bosque = mix(musgo_oscuro, musgo, smoothstep(0.3, 0.7, grande));
	bosque = mix(bosque, hojarasca, smoothstep(0.55, 0.75, media) * 0.6);
	// Camino: tierra pisada, más clara por el centro; borde deshilachado.
	float camino = smoothstep(0.42, 0.58, COLOR.r + (media - 0.5) * 0.45);
	vec3 suelo = mix(bosque, mix(tierra, tierra_clara, smoothstep(0.75, 1.0, COLOR.r) * grande), camino);
	// Losas de las ruinas: hiladas desplazadas, cada losa con su tono, juntas oscuras con musgo.
	vec2 q = p / vec2(0.9, 0.6);
	q.x += floor(q.y) * 0.5;
	vec2 id = floor(q);
	vec2 f = fract(q);
	float borde = min(min(f.x, 1.0 - f.x) * 0.9, min(f.y, 1.0 - f.y) * 0.6);
	vec3 piedra = losa * (0.8 + 0.35 * hash(id)) * (0.85 + 0.3 * media);
	piedra = mix(junta, piedra, smoothstep(0.02, 0.06, borde));
	float losas = smoothstep(0.4, 0.6, COLOR.g + (grande - 0.5) * 0.3);
	suelo = mix(suelo, piedra, losas);
	// Barro en las orillas.
	suelo = mix(suelo, barro, smoothstep(0.3, 0.8, COLOR.b));
	ALBEDO = suelo * (0.86 + 0.28 * grano);
	ROUGHNESS = mix(0.95, 0.8, losas);
}
