// Matas de hierba y flores: el color pasa de oscuro en la raíz a claro en la punta y la punta se mece con el
// viento (más cuanto más alta; cada mata con su desfase según dónde está).
shader_type spatial;
render_mode cull_disabled, diffuse_burley;

uniform vec3 raiz : source_color = vec3(0.1, 0.15, 0.08);
uniform vec3 punta : source_color = vec3(0.44, 0.48, 0.25);
uniform float alto = 0.3;
uniform float viento = 0.05;

void vertex() {
	vec3 w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float h = clamp(VERTEX.y / alto, 0.0, 1.0);
	float fase = w.x * 1.7 + w.z * 1.3;
	VERTEX.x += sin(TIME * 1.6 + fase) * viento * h * h;
	VERTEX.z += cos(TIME * 1.2 + fase * 0.7) * viento * 0.6 * h * h;
	COLOR = vec4(h);
}

void fragment() {
	ALBEDO = mix(raiz, punta, COLOR.r);
	ROUGHNESS = 0.9;
	BACKLIGHT = vec3(0.14, 0.17, 0.07);  // la luz se trasluce un poco por las hojas
}
