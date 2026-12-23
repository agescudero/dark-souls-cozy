// Las luces del poblado visto desde arriba (t5-atmosfera): puntos cálidos que miran a la cámara y titilan. El color va
// por instancia y INSTANCE_CUSTOM.x desfasa el titileo. Sin niebla: la volumétrica los volvía azules.
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, fog_disabled, cull_disabled;

varying float fase;

void vertex() {
	fase = INSTANCE_CUSTOM.x;
	float escala = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * escala, INV_VIEW_MATRIX[1] * escala,
			INV_VIEW_MATRIX[2] * escala, MODEL_MATRIX[3]);
}

void fragment() {
	float d = length(UV - 0.5) * 2.0;
	float nucleo = smoothstep(0.45, 0.25, d) * 0.9;
	float halo = pow(max(1.0 - d, 0.0), 2.0) * 0.3;
	float titila = 0.85 + 0.15 * sin(TIME * (2.0 + fase) + fase * 40.0) * sin(TIME * 0.7 + fase * 11.0);
	ALBEDO = COLOR.rgb * titila * 0.75;  // por debajo de 1: el resplandor no la aclara hasta el blanco
	ALPHA = clamp(nucleo + halo, 0.0, 1.0);
}
