// Paredes del foso del santuario: sillares en penumbra junto al borde, que se funden a negro hacia abajo. Arriba se ve
// que hay una pared (y por tanto una caída); el fondo, no. Sin luz: tiene que leerse igual con la sala a oscuras o no.
// La malla va en coordenadas del tramo (DecoradoRuinas._paredes_foso).
shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 piedra : source_color = vec3(0.165, 0.17, 0.25);
uniform vec3 negro : source_color = vec3(0.012, 0.011, 0.018);
uniform float borde_norte = 9.0;  // Y del borde de la pared norte (la galería de los magos)
uniform float borde = 8.5;  // Y del borde de las demás
uniform float z_norte = 16.65;
uniform float fondo = 1.85;  // m por debajo del borde a los que ya es negra
uniform vec2 sillar = vec2(0.95, 0.42);  // m: largo y alto

varying vec3 local;

float azar(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void vertex() {
	local = VERTEX;
}

void fragment() {
	bool norte = abs(local.z - z_norte) < 0.05;
	float hondo = (norte ? borde_norte : borde) - local.y;
	vec2 p = vec2(local.x + local.z, hondo) / sillar;
	float hilada = floor(p.y);
	p.x += 0.5 * mod(hilada, 2.0) + 0.3 * azar(vec2(hilada, 3.0));
	vec2 dentro = fract(p) * sillar;
	vec2 al_canto = min(dentro, sillar - dentro);
	float junta = smoothstep(0.015, 0.055, min(al_canto.x, al_canto.y));
	float tono = 0.72 + 0.45 * azar(floor(p));
	vec3 c = piedra * tono * mix(0.42, 1.0, junta);
	c *= 1.0 + 0.55 * (1.0 - smoothstep(0.04, 0.16, hondo));  // el canto, que coge algo de luna
	float luz = 1.0 - smoothstep(0.1, fondo, hondo);
	ALBEDO = mix(negro, c, luz * luz);
}
