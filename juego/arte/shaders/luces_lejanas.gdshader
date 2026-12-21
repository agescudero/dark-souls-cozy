shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled;
// Las luces lejanas de la panorámica de Lordania (t4-panoramica): un MultiMesh de cuadrados que miran siempre a la cámara
// (billboard), aditivos, con un punto de luz suave que titila. Por instancia: color (COLOR) y, en INSTANCE_CUSTOM, la fase
// y la frecuencia del titileo, de modo que todas las luces van en un solo dibujo.

uniform float intensidad = 1.0;
uniform float titileo = 0.35;  // 0 = fija, 1 = se apaga del todo

varying vec4 v_color;
varying vec2 v_titileo;

void vertex() {
	v_color = COLOR;
	v_titileo = INSTANCE_CUSTOM.xy;
	// Billboard: la base de la cámara y la posición y escala de la instancia.
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	MODELVIEW_MATRIX = MODELVIEW_MATRIX * mat4(
			vec4(length(MODEL_MATRIX[0].xyz), 0.0, 0.0, 0.0),
			vec4(0.0, length(MODEL_MATRIX[1].xyz), 0.0, 0.0),
			vec4(0.0, 0.0, length(MODEL_MATRIX[2].xyz), 0.0),
			vec4(0.0, 0.0, 0.0, 1.0));
}

void fragment() {
	float d = length(UV - vec2(0.5)) * 2.0;
	float punto = pow(clamp(1.0 - d, 0.0, 1.0), 2.2);
	float titila = step(0.001, v_titileo.y);  // frecuencia 0 = luz fija
	float vivo = 1.0 - titila * titileo * (0.5 - 0.5 * sin(TIME * v_titileo.y + v_titileo.x));
	ALBEDO = v_color.rgb * intensidad;
	ALPHA = punto * vivo * v_color.a;
}
