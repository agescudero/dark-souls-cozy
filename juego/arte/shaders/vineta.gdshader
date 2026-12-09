// Viñeta: oscurece los bordes y las esquinas de la pantalla. Centra la mirada en el caballero y da un aire más
// sombrío. Va en una capa por encima del 3D y por debajo de la interfaz.
shader_type canvas_item;

uniform vec3 color : source_color = vec3(0.02, 0.02, 0.035);
uniform float fuerza = 0.55;  // opacidad en las esquinas
uniform float desde = 0.45;  // distancia al centro (1 = borde izquierdo o derecho) donde empieza a oscurecer

void fragment() {
	vec2 d = (UV - 0.5) * 2.0 * vec2(1.0, 0.75);  // 1 = borde izquierdo o derecho; esquinas a 1,25
	float v = smoothstep(desde, 1.45, length(d));
	COLOR = vec4(color, v * v * fuerza);
}
