shader_type spatial;
// Piedra vieja del santuario (escalones y muro de contención): el color lo da cada vértice y aquí se le ponen las
// manchas, las grietas y el musgo, en coordenadas de mundo (sin UV: las mallas se generan por código).

uniform sampler2D ruido : filter_linear_mipmap, repeat_enable;
uniform vec4 musgo : source_color = vec4(0.19, 0.29, 0.13, 1.0);
uniform float cuanto_musgo = 0.2;
uniform float grietas = 0.5;

varying vec3 en_mundo;
varying vec3 normal_mundo;

void vertex() {
	en_mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

float muestra(vec3 p, vec3 n, float escala) {
	vec3 w = abs(n);
	w /= w.x + w.y + w.z;
	return texture(ruido, p.zy * escala).r * w.x + texture(ruido, p.xz * escala).r * w.y
			+ texture(ruido, p.xy * escala).r * w.z;
}

void fragment() {
	vec3 n = normalize(normal_mundo);
	float mancha = muestra(en_mundo, n, 0.13);
	float grano = muestra(en_mundo + vec3(7.3), n, 0.55);
	vec3 color = pow(COLOR.rgb, vec3(2.2)) * mix(0.62, 1.18, mancha) * mix(0.86, 1.1, grano);
	// Grietas: la línea de nivel de un ruido ancho, y solo donde otro ruido lo permite (si no, sería una red).
	float linea = 1.0 - smoothstep(0.006, 0.022, abs(muestra(en_mundo + vec3(3.1), n, 0.21) - 0.5));
	float deja = smoothstep(0.42, 0.6, muestra(en_mundo + vec3(11.7), n, 0.07));
	color *= 1.0 - 0.75 * grietas * linea * deja;
	float verde = smoothstep(1.0 - cuanto_musgo, 1.08 - cuanto_musgo, muestra(en_mundo + vec3(5.9), n, 0.17) * 1.25);
	verde *= mix(0.45, 1.0, smoothstep(0.3, 0.8, n.y));
	ALBEDO = mix(color, musgo.rgb * mix(0.7, 1.2, grano), verde);
	ROUGHNESS = 0.95;
	SPECULAR = 0.15;
}
