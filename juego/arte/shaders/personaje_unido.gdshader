shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;
// Acabado de los materiales lisos de un personaje con las piezas unidas (arte/unir_personaje.gd). Calca el
// StandardMaterial3D que deja importar_personaje.acabar() (triplanar local, grano, relieve, capa de detalle y
// contorno), pero proyectando desde la posición y la normal que tenía cada pieza suelta (CUSTOM0 y CUSTOM1): la malla
// unida va con esqueleto y con VERTEX la textura «nadaría». Si cambia acabar(), cambiar aquí.

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float roughness : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D texture_roughness : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float metallic : hint_range(0.0, 1.0) = 0.0;
uniform float specular : hint_range(0.0, 1.0) = 0.5;
uniform float normal_scale = 0.25;
uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D texture_detail_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D texture_detail_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float rim = 0.2;
uniform float rim_tint = 0.5;
uniform float uv1_scale = 3.0;
uniform float uv2_scale = 14.0;
uniform float nitidez_triplanar = 2.0;

varying vec3 uv1_peso;
varying vec3 uv1_pos;
varying vec3 uv2_pos;

// Vector perpendicular a la normal de la pieza; unir_personaje.perpendicular() hace la misma cuenta.
vec3 perpendicular(vec3 n) {
	return normalize(cross(n, abs(n.y) < 0.99 ? vec3(0.0, 1.0, 0.0) : vec3(1.0, 0.0, 0.0)));
}

void vertex() {
	vec3 p = CUSTOM0.xyz;
	vec3 n = CUSTOM1.xyz;
	uv1_peso = pow(abs(n), vec3(nitidez_triplanar));
	uv1_peso /= dot(uv1_peso, vec3(1.0));
	uv1_pos = p * uv1_scale * vec3(1.0, -1.0, 1.0);
	uv2_pos = p * uv2_scale * vec3(1.0, -1.0, 1.0);
	// Tangente y binormal del triplanar, en los ejes de la pieza suelta, giradas como ha girado esta: el giro sale de
	// comparar el marco que llega (ya deformado por el esqueleto) con el que la pieza tenía en reposo.
	vec3 tri_t = normalize(vec3(0.0, 0.0, -1.0) * abs(n.x) + vec3(1.0, 0.0, 0.0) * abs(n.y)
			+ vec3(1.0, 0.0, 0.0) * abs(n.z));
	vec3 tri_b = normalize(vec3(0.0, 1.0, 0.0) * abs(n.x) + vec3(0.0, 0.0, -1.0) * abs(n.y)
			+ vec3(0.0, 1.0, 0.0) * abs(n.z));
	vec3 n0 = normalize(n);
	vec3 a0 = perpendicular(n0);
	vec3 b0 = cross(n0, a0);
	vec3 t = TANGENT;
	vec3 b = BINORMAL;
	vec3 nn = NORMAL;
	TANGENT = normalize(t * dot(a0, tri_t) + b * dot(b0, tri_t) + nn * dot(n0, tri_t));
	BINORMAL = normalize(t * dot(a0, tri_b) + b * dot(b0, tri_b) + nn * dot(n0, tri_b));
}

vec4 triplanar(sampler2D s, vec3 pos) {
	return texture(s, pos.xy) * uv1_peso.z + texture(s, pos.xz) * uv1_peso.y
			+ texture(s, pos.zy * vec2(-1.0, 1.0)) * uv1_peso.x;
}

void fragment() {
	// Las dos capas del triplanar usan la misma nitidez: comparten pesos.
	ALBEDO = albedo.rgb * triplanar(texture_albedo, uv1_pos).rgb;
	METALLIC = metallic;
	SPECULAR = specular;
	ROUGHNESS = triplanar(texture_roughness, uv1_pos).r * roughness;
	vec3 mapa = triplanar(texture_normal, uv1_pos).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
	RIM = rim;
	RIM_TINT = rim_tint;
	vec4 detalle = triplanar(texture_detail_albedo, uv2_pos);
	NORMAL_MAP = mix(mapa, triplanar(texture_detail_normal, uv2_pos).rgb, detalle.a);
	ALBEDO = mix(ALBEDO, ALBEDO * detalle.rgb, detalle.a);
}
