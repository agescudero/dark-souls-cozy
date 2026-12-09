shader_type canvas_item;
// Quita color a lo que hay debajo en pantalla (el mundo 3D): 0 = color normal, 1 = escala de grises.
// La lección de bloqueo del tutorial lo pone al 50 % durante la cámara lenta (ver Cine).

uniform sampler2D pantalla : hint_screen_texture, filter_linear_mipmap;
uniform float cantidad : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 c = texture(pantalla, SCREEN_UV).rgb;
	float gris = dot(c, vec3(0.299, 0.587, 0.114));
	COLOR = vec4(mix(c, vec3(gris), cantidad), 1.0);
}
