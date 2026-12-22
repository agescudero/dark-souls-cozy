// El único material del kit de poblado (tarea kit-poblado): el color (con su oclusión) viene en el vértice, calculado en
// Blender; encima, el mismo grano y las mismas manchas de suciedad que el escenario (triplanar, sin UV ni texturas
// propias). Lo que tapa al caballero se vuelve casi transparente.
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

#include "res://arte/shaders/no_tapar.gdshaderinc"

uniform sampler2D ruido : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float mugre = 0.3;  // cuánto oscurecen las manchas grandes
uniform float ganado : hint_range(0.0, 1.0) = 0.0;  // color que gana la aldea (para «aldea-ilumina»; 1 = saturación × 1,35)

varying vec3 pos_w;
varying vec3 nor_w;

void vertex() {
	pos_w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	nor_w = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	if (no_tapar_ocultar(pos_w, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = abs(nor_w);
	vec2 q = n.y > max(n.x, n.z) ? pos_w.xz : (n.x > n.z ? pos_w.zy : pos_w.xy);
	float grano = texture(ruido, q * 1.7).b;
	float mancha = texture(ruido, q * 0.45).r;
	vec3 c = COLOR.rgb * (0.82 + 0.36 * grano) * (1.0 - mugre * smoothstep(0.45, 0.8, mancha));
	float gris = dot(c, vec3(0.299, 0.587, 0.114));
	ALBEDO = clamp(mix(vec3(gris), c, 1.0 + 0.35 * ganado), 0.0, 1.0);
	ROUGHNESS = 0.95;
}
