// Oscuridad sobre la sala del foso antes de entrar (SombraFoso): una pasada a pantalla completa que, con la profundidad,
// saca dónde está en el mundo cada píxel y lo oscurece si cae dentro de alguna de las dos cajas. La misma cuenta, en
// GDScript, está en SombraFoso.oscuridad_en().
shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never, blend_mix;

uniform sampler2D profundidad : hint_depth_texture, filter_nearest, repeat_disable;
uniform vec3 caja_a_min;
uniform vec3 caja_a_max;
uniform vec3 caja_b_min;
uniform vec3 caja_b_max;
uniform float borde = 0.6;
uniform float fuerza = 1.0;
uniform vec3 color : source_color = vec3(0.008, 0.009, 0.02);

float dentro(vec3 p, vec3 minimo, vec3 maximo) {
	vec3 d = min(p - minimo, maximo - p);
	return smoothstep(0.0, borde, min(d.x, min(d.y, d.z)));
}

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

void fragment() {
	float z = texture(profundidad, SCREEN_UV).x;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, z) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, z);
#endif
	vec4 vista = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 p = (INV_VIEW_MATRIX * vec4(vista.xyz / vista.w, 1.0)).xyz;
	ALBEDO = color;
	ALPHA = fuerza * max(dentro(p, caja_a_min, caja_a_max), dentro(p, caja_b_min, caja_b_max));
}
