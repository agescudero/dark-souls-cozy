@tool
class_name Maderas
extends RefCounted
## Tabla de maderas de los personajes (tarea «juguetes»): los personajes son muñecos tallados, y la piel que se les
## ve es madera barnizada (madera.gdshader); los huesos de los esqueletos, boj. La aplica arte/importar_personaje.gd
## al importar cada .glb. Aquí solo hay datos y una consulta pura.
##
## La clave es el archivo .glb (sin extensión) + el nombre del material: «rostro_sombra» y «piel» se repiten entre
## personajes (y el mago enemigo tiene una cara negra que no es madera). Lo que no está en la tabla no se toca.
## Las sombras de la cara son la misma madera oscurecida (×0,7 sanos, ×0,45 corrompidos): se leen como tinte
## pintado sobre la madera, con la veta debajo.

const SHADER := "res://arte/shaders/madera.gdshader"

## Especie → colores (sRGB) de la madera temprana (clara) y de la tardía (veta), espaciado entre anillos (m) y
## contraste (cuánto se acerca la banda al color de veta).
const ESPECIES := {
	&"arce": {"claro": Color("e6c9a1"), "veta": Color("b98e62"), "espaciado": 0.04, "contraste": 0.45},
	&"roble": {"claro": Color("c9a273"), "veta": Color("8a6239"), "espaciado": 0.04, "contraste": 0.45},
	&"cedro": {"claro": Color("c98e68"), "veta": Color("8e5538"), "espaciado": 0.04, "contraste": 0.45},
	&"haya": {"claro": Color("d9ae8a"), "veta": Color("a97a58"), "espaciado": 0.04, "contraste": 0.45},
	&"nogal": {"claro": Color("8a5e3e"), "veta": Color("4e3220"), "espaciado": 0.04, "contraste": 0.45},
	&"blanqueada": {"claro": Color("cfcbc6"), "veta": Color("8f8a86"), "espaciado": 0.04, "contraste": 0.45},
	&"gris_envejecida": {"claro": Color("8c8780"), "veta": Color("4f4a45"), "espaciado": 0.04, "contraste": 0.6},
	&"boj": {"claro": Color("e2cd98"), "veta": Color("bfa56e"), "espaciado": 0.022, "contraste": 0.32},
	&"boj_oscuro": {"claro": Color("a88e5e"), "veta": Color("7a6440"), "espaciado": 0.022, "contraste": 0.32},
	&"ebano": {"claro": Color("2b2829"), "veta": Color("080708"), "espaciado": 0.026, "contraste": 0.85},
	&"olivo_viejo": {"claro": Color("b59a63"), "veta": Color("5f4a2a"), "espaciado": 0.035, "contraste": 0.75},
	&"olivo": {"claro": Color("cdb582"), "veta": Color("8a6c3f"), "espaciado": 0.035, "contraste": 0.5},
	&"tejo": {"claro": Color("b9784a"), "veta": Color("6e3b22"), "espaciado": 0.035, "contraste": 0.5},
}

## Archivo .glb → material → [especie, oscurecer].
const PERSONAJES := {
	"reina_v2_animado": {"piel_reina": [&"arce", 1.0], "rostro_sombra": [&"arce", 0.7]},
	"rey_v2_animado": {"piel_rey": [&"roble", 1.0], "rostro_sombra": [&"roble", 0.7]},
	"reina_oscura_v2_animado": {"piel_reina": [&"blanqueada", 1.0], "rostro_sombra": [&"blanqueada", 0.45]},
	"rey_oscuro_v2_animado": {"piel_rey": [&"gris_envejecida", 1.0], "rostro_sombra": [&"gris_envejecida", 0.45]},
	"sacerdote_v2_animado": {"piel_sacerdote": [&"cedro", 1.0], "rostro_sombra": [&"cedro", 0.7]},
	"curandero_v2_animado": {"piel_curandero": [&"haya", 1.0], "rostro_sombra": [&"haya", 0.7]},
	"aldeano_granjero_v1_animado": {"piel": [&"roble", 1.0], "rostro_sombra": [&"roble", 0.7]},
	"aldeano_herrero_v1_animado": {"piel": [&"nogal", 1.0], "rostro_sombra": [&"nogal", 0.7]},
	"aldeano_guardia_v1_animado": {"piel": [&"tejo", 1.0], "rostro_sombra": [&"tejo", 0.7]},
	"aldeano_tabernera_v1_animado": {"piel": [&"roble", 1.0], "rostro_sombra": [&"roble", 0.7]},
	"aldeano_mercader_v1_animado": {"piel": [&"olivo_viejo", 1.0], "rostro_sombra": [&"olivo_viejo", 0.7]},
	"aldeano_nina_v1_animado": {"piel": [&"haya", 1.0], "rostro_sombra": [&"haya", 0.7]},
	"aldeano_nino_v1_animado": {"piel": [&"arce", 1.0], "rostro_sombra": [&"arce", 0.7]},
	"aldeano_anciana_v1_animado": {"piel": [&"boj_oscuro", 1.0], "rostro_sombra": [&"boj_oscuro", 0.7]},
	"aldeano_pastora_v1_animado": {"piel": [&"olivo", 1.0], "rostro_sombra": [&"olivo", 0.7]},
	"aldeano_pescador_v1_animado": {"piel": [&"haya", 1.0], "rostro_sombra": [&"haya", 0.7]},
	"aldeano_panadera_v1_animado": {"piel": [&"arce", 1.0], "rostro_sombra": [&"arce", 0.7]},
	"aldeano_lenador_v1_animado": {"piel": [&"cedro", 1.0], "rostro_sombra": [&"cedro", 0.7]},
	"esqueleto_v1_animado": {"hueso": [&"boj", 1.0], "hueso_oscuro": [&"boj_oscuro", 1.0]},
	"arquero_v1_animado": {"hueso": [&"boj", 1.0], "hueso_oscuro": [&"boj_oscuro", 1.0]},
	"esqueleto_sin_escudo_v1_animado": {"hueso": [&"boj", 1.0], "hueso_oscuro": [&"boj_oscuro", 1.0]},
	"esqueleto_mago_v1_animado": {"hueso": [&"boj", 1.0], "hueso_oscuro": [&"boj_oscuro", 1.0]},
	"mago_negro_v1_animado": {"negro_ebano": [&"ebano", 1.0]},
	"rume_anciano_v1_animado": {"piel_rume": [&"olivo_viejo", 1.0], "rostro_sombra": [&"olivo_viejo", 0.7]},
	"rume_mujer_v1_animado": {"piel_rume": [&"olivo", 1.0], "rostro_sombra": [&"olivo", 0.7]},
	"rume_artesano_v1_animado": {"piel_rume": [&"tejo", 1.0], "rostro_sombra": [&"tejo", 0.7]},
}

## Materiales de tela: llevan la trama de tejido (tejido.png) como capa de detalle en vez del poro. Fuera, a
## propósito: terciopelo (sin trama), encaje, armiño, pieles, plumas, penachos, cuero y cuerdas.
const TELAS: Array[String] = [
	"tela", "tela_verde", "azul_gastado", "tunica_morada", "tunica_morada_osc", "ropa", "ropa_oscura", "lino",
	"panuelo", "capa_rey", "manto", "manto_osc", "vestido", "vestido_osc", "camisa_pizarra", "tabardo", "rojo",
	"capitan_ocre", "capitan_granate", "mago_granate", "mago_granate_forro", "mago_negro", "mago_ribete",
	"sacerdote_rojo", "sacerdote_rojo_osc", "sacerdote_granate", "sacerdote_vino", "curandero_pardo",
	"curandero_gris", "curandero_tunica", "curandero_tunica_osc", "aldea_ropa_oscura", "aldea_lino", "aldea_lino_blanco",
	"aldea_parche", "aldea_parche2", "aldea_tabardo", "aldea_panuelo", "aldea_chal", "oscuro_noche", "oscuro_banda",
	"negro_carbon", "negro_carbon_osc", "negro_granate", "rume_musgo", "rume_musgo_osc", "rume_crema", "rume_liquen",
]

## Telas bastas (arpillera, lana gorda; tarea diseno-mago-negro): material → m entre hilos. La trama normal (6 mm) no se
## ve a la distancia del juego; estas sí, y con más relieve. Tienen que estar también en TELAS.
const TELAS_BASTAS := {
	"negro_carbon": 0.011, "negro_carbon_osc": 0.011, "negro_granate": 0.014,
	"rume_musgo": 0.008, "rume_musgo_osc": 0.008, "rume_crema": 0.008, "rume_liquen": 0.008,  # lana fina
	"ropa": 0.008, "aldea_ropa_oscura": 0.008, "aldea_lino": 0.008, "aldea_lino_blanco": 0.008, "aldea_parche": 0.01, "aldea_parche2": 0.01,
	"aldea_tabardo": 0.01, "aldea_panuelo": 0.01, "aldea_chal": 0.012,  # lana de aldeanos (tarea mejorar-aldeanos)
}


## Madera de un material de un .glb (ruta o nombre de archivo), o {} si no lleva. Devuelve especie, colores claro y
## veta, espaciado, contraste y oscurecer.
static func madera(archivo: String, material: String) -> Dictionary:
	var tabla: Dictionary = PERSONAJES.get(archivo.get_file().get_basename(), {})
	if not tabla.has(material):
		return {}
	var entrada: Array = tabla[material]
	var especie: StringName = entrada[0]
	var r: Dictionary = (ESPECIES[especie] as Dictionary).duplicate()
	r["especie"] = especie
	r["oscurecer"] = entrada[1]
	return r


## Materiales de pelo: llevan la textura de hebras (hebras.png; tarea mejora-modelos-realeza) en vez del poro.
const PELOS: Array[String] = ["pelo_rey", "pelo_reina", "curandero_barba"]


static func es_pelo(material: String) -> bool:
	return material in PELOS


static func es_tela(material: String) -> bool:
	return material in TELAS


## Metros entre hilos de la trama de una tela, o «normal» si no es basta.
static func paso_hilo(material: String, normal: float) -> float:
	return TELAS_BASTAS.get(material, normal)
