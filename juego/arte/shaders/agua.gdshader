// Agua alrededor de las ruinas: oscura y verdosa, más clara donde hay poca profundidad, con espuma grisácea en las
// orillas (donde el agua toca piedra: se mide con la profundidad de lo que hay debajo) y ondas que se mueven.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_back;

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D profundidad : hint_depth_texture, filter_linear;
uniform vec3 hondo : source_color = vec3(0.04, 0.08, 0.095);
uniform vec3 somero : source_color = vec3(0.12, 0.22, 0.23);
uniform vec3 espuma : source_color = vec3(0.6, 0.66, 0.67);
uniform float ancho_espuma = 0.3;
uniform float rugosidad = 0.15;
uniform float especular = 0.6;  // el vado del descenso los baja: su lámina llana devolvía la luna en blanco

varying vec3 pos_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float d = texture(profundidad, SCREEN_UV).r;
	vec4 v = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, d, 1.0);
	v.xyz /= v.w;
	float bajo = max(VERTEX.z - v.z, 0.0);  // metros de agua (en la dirección de la vista) hasta el fondo
	vec2 p = pos_w.xz;
	float t = TIME;
	float o1 = texture(ruido, p * 0.025 + vec2(t * 0.004, t * 0.003)).g;
	float o2 = texture(ruido, p * 0.04 - vec2(t * 0.003, -t * 0.005)).g;
	float onda = o1 + o2;
	vec3 c = mix(somero, hondo, smoothstep(0.0, 3.0, bajo));
	c *= 0.92 + 0.14 * onda;
	// algunas líneas de luz que se mueven por la superficie
	float brillo = smoothstep(0.02, 0.0, abs(onda - 1.05)) * smoothstep(0.45, 0.7, texture(ruido, p * 0.01).r);
	c += vec3(0.5, 0.6, 0.62) * brillo * 0.18;
	// espuma de orilla: una franja pegada a la piedra y una segunda línea que va y viene
	float vaiven = 0.5 + 0.5 * sin(t * 1.3 + o1 * 6.0);
	float f1 = 1.0 - smoothstep(ancho_espuma * 0.35, ancho_espuma * 0.5, bajo);
	float f2 = smoothstep(0.015, 0.0, abs(bajo - ancho_espuma * (0.8 + 0.5 * vaiven))) * (0.4 + 0.6 * o2);
	c = mix(c, espuma, clamp(f1 + f2 * 0.8, 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = rugosidad;
	SPECULAR = especular;
	ALPHA = 1.0;  // pasa por la cola de transparentes: así puede leer la profundidad de lo opaco
}
