@tool
class_name Nivel
extends Node3D
## El escenario, construido por código a partir de listas de datos (se ve también en el editor).
##
## Coordenadas de Godot: X a la derecha, Y arriba, Z hacia la cámara. La cámara mira desde +X +Z, así que
## el recorrido avanza hacia -Z (hacia arriba a la derecha en pantalla). Zonas, de la primera a la última:
##
##   INICIO  (z 17 → 9,5)    tranquila, sin enemigos; vasijas y cajas
##   pasillo (z 9,5 → 6)
##   RUINAS  (z 6 → -13)     la sala original: zona A, FOSO de 1,6 m, zona B con cuatro pilares escalonados
##                           (0,45 · 0,95 · 1,5 · 2,05 m); tres esqueletos de escudo y el arquero
##   pasillo (z -13 → -16,5)
##   ALDEA   (z -16,5 → -28,5, x ±21) ocho casas, un pozo, el poblado (PobladoAldea) y unos veinte vecinos
##   pasillo (z -28,5 → -32)
##   ARENA   (z -32 → -44)   dos pilares con un esqueleto mago encima (y escalón para subir); abajo, cinco
##                           esqueletos sin escudo
##   CRIPTA  (x -11 → -4,4; z 1 → 10) anexo de sigilo (tarea sigilo), al oeste de las ruinas: se entra por un pasillo
##           lateral desde el pasillo inicio → ruinas. Columnas para cubrirse, un esqueleto quieto de espaldas a la
##           entrada y un vigía que alterna la mirada (conducta VISTAZOS).
##   TRONO   (x 5,6 → 11,6; z 16,4 → -3,4) sala del trono, anexa a la de inicio por un pasillo en su muro derecho:
##           columnas, estrado y dos tronos. Ahí pasean los personajes nuevos (Deambulante) para verlos moverse.
##   POBLADO_RUME (x -17 → -7; z 12,6 → 21,6) anexo subterráneo de la de inicio, al oeste: se entra por un túnel (z 13,6 →
##           15,2). Aquí solo están sus suelos; raíces, casas, pasarela, setas y choques los pone PobladoRume.
##
## Los enemigos solo persiguen dentro de su zona (Enemigo.en_mi_zona): no pueden seguir al caballero por los
## pasillos, que no pertenecen a ninguna.

## Acabado (arte/shaders/escenario.gdshader): material → [tipo de dibujo, color A, color B].
## Tipos: 0 piedra, 1 adobe, 2 madera, 3 tejado. El musgo, la hierba y la tierra son colores comunes.
const MATERIALES := {
	"piedra": [0, Color("3f3c42"), Color("55504f")],
	"piedra_clara": [0, Color("625d59"), Color("7e776c")],
	"adobe": [1, Color("a48f74"), Color("7a4a35")],
	"tejado": [3, Color("5c3127"), Color("7e4636")],
	"madera": [2, Color("4a3424"), Color("63472f")],
	"madera_osc": [2, Color("2a201b"), Color("3d2d22")],
}
const MUSGO := Color("3e4f2c")
const MUSGO_CLARO := Color("6f7843")
const TIERRA := Color("6b5844")
## Lo que cubre la cara de arriba de un bloque (columna «tapa» de BLOQUES): ver «cubierta» en el sombreador.
const CUBIERTAS := {"": 0.0, "musgo": 1.0, "tierra": 2.0, "musgo_claro": 3.0}

## Zonas: nombre → rectángulo del suelo en el plano XZ (x, z, ancho, fondo). Los pasillos no son de nadie.
const ZONAS := {
	&"inicio": Rect2(-4, 9.5, 8, 7.5),
	&"ruinas": Rect2(-4, -13, 8, 19),
	&"aldea": Rect2(-21, -28.5, 42, 12),
	&"arena": Rect2(-5, -44, 10, 12),
	&"trono": Rect2(5.6, -3.4, 6, 19.8),
	&"cripta": Rect2(-11, 1, 6.6, 9),
	&"poblado_rume": Rect2(-17, 12.6, 10, 9),
}
## Zonas pobladas (tarea guardar-armas): las que tienen NPC no hostiles. En ellas rigen reglas de convivencia (de
## momento, el caballero guarda las armas al entrar). Cada nivel declara las suyas con zona_poblada_en().
const POBLADAS: Array[StringName] = [&"aldea", &"trono", &"poblado_rume"]
## Caballero caído de la zona de inicio, que se convierte en memorial (tarea mecanica-memorial): posición y giro (°).
const CAIDO_INICIO := Vector3(2.2, 0.0, 10.7)
const CAIDO_GIRO := 100.0

## [nombre, mínimo (x, y, z), máximo (x, y, z), material, lo que cubre la cara de arriba ("" = piedra con musgo)]
const BLOQUES := [
	# --- INICIO -----------------------------------------------------------------------------------------
	["suelo_inicio", Vector3(-4, -4, 9.5), Vector3(4, 0, 17), "piedra", "musgo"],
	["muro_inicio_izq_1", Vector3(-4, 0, 9.5), Vector3(-3.6, 0.5, 13.6), "piedra_clara", ""],
	["muro_inicio_izq_2", Vector3(-4, 0, 15.2), Vector3(-3.6, 0.5, 17), "piedra_clara", ""],  # entre los dos, el túnel al poblado Rume
	["muro_inicio_der_1", Vector3(3.6, 0, 9.5), Vector3(4, 0.5, 13.4), "piedra_clara", ""],
	["muro_inicio_der_2", Vector3(3.6, 0, 15.0), Vector3(4, 0.5, 17), "piedra_clara", ""],  # entre los dos, el pasillo a la sala del trono
	["muro_inicio_fondo", Vector3(-3.6, 0, 16.6), Vector3(3.6, 0.5, 17), "piedra_clara", ""],
	["muro_inicio_frente_izq", Vector3(-3.6, 0, 9.5), Vector3(-0.9, 0.5, 9.9), "piedra_clara", ""],
	["muro_inicio_frente_der", Vector3(0.9, 0, 9.5), Vector3(3.6, 0.5, 9.9), "piedra_clara", ""],
	["columna_inicio_1", Vector3(-3.3, 0, 15.4), Vector3(-2.7, 1.2, 16.0), "piedra_clara", ""],
	["columna_inicio_2", Vector3(2.6, 0, 12.2), Vector3(3.2, 0.6, 12.8), "piedra_clara", ""],
	# --- POBLADO RUME (anexo; solo los suelos: lo demás lo pone PobladoRume) --------------------------------
	["suelo_tunel_rume", Vector3(-7, -4, 13.2), Vector3(-4, 0, 15.6), "piedra", "tierra"],
	["suelo_poblado_rume", Vector3(-17, -4, 12.6), Vector3(-7, 0, 21.6), "piedra", "tierra"],
	# Pasillo inicio → ruinas
	["suelo_pasillo_1", Vector3(-1.3, -4, 5.6), Vector3(1.3, 0, 9.9), "piedra", "musgo"],
	# (el muro oeste del pasillo tiene una abertura en z 7,2 → 8,6: la entrada a la cripta)
	["muro_pasillo_1_izq_a", Vector3(-1.3, 0, 6), Vector3(-0.9, 0.5, 7.2), "piedra_clara", ""],
	["muro_pasillo_1_izq_b", Vector3(-1.3, 0, 8.6), Vector3(-0.9, 0.5, 9.5), "piedra_clara", ""],
	["muro_pasillo_1_der", Vector3(0.9, 0, 6), Vector3(1.3, 0.5, 9.5), "piedra_clara", ""],
	# --- CRIPTA (anexo de sigilo, tarea sigilo; se entra por el pasillo inicio → ruinas) -----------------------------
	# Pasillo lateral hacia el oeste (no es de ninguna zona: ni los de las ruinas ni los de la cripta ven ahí)
	["suelo_pasillo_cripta", Vector3(-4.4, -4, 6.8), Vector3(-1.3, 0, 9.0), "piedra", "musgo"],
	["muro_pasillo_cripta_n", Vector3(-4.4, 0, 6.8), Vector3(-1.3, 0.5, 7.2), "piedra_clara", ""],
	["muro_pasillo_cripta_s", Vector3(-4.4, 0, 8.6), Vector3(-1.3, 0.5, 9.0), "piedra_clara", ""],
	# La sala: muros oeste y norte altos (lejos de la cámara); sur y este bajos, con la entrada en el este
	["suelo_cripta", Vector3(-11, -4, 1), Vector3(-4.4, 0, 10), "piedra", "musgo"],
	["muro_cripta_oeste", Vector3(-11, 0, 1), Vector3(-10.6, 2.0, 10), "piedra_clara", ""],
	["muro_cripta_norte", Vector3(-10.6, 0, 1), Vector3(-4.4, 2.0, 1.4), "piedra_clara", ""],
	["muro_cripta_sur", Vector3(-10.6, 0, 9.6), Vector3(-4.4, 0.5, 10), "piedra_clara", ""],
	["muro_cripta_este_1", Vector3(-4.8, 0, 1.4), Vector3(-4.4, 0.5, 7.2), "piedra_clara", ""],
	["muro_cripta_este_2", Vector3(-4.8, 0, 8.6), Vector3(-4.4, 0.5, 9.6), "piedra_clara", ""],
	# Columnas de cobertura (1,4 m: más altas que el caballero, tapan la vista del vigía)
	["columna_cripta_1", Vector3(-7.9, 0, 5.3), Vector3(-7.3, 1.4, 5.9), "piedra_clara", ""],
	["columna_cripta_2", Vector3(-9.2, 0, 6.6), Vector3(-8.6, 1.4, 7.2), "piedra_clara", ""],
	["columna_cripta_3", Vector3(-6.9, 0, 3.3), Vector3(-6.3, 1.4, 3.9), "piedra_clara", ""],
	# --- SALA DEL TRONO (anexa a la de inicio; «probador» de personajes nuevos) ------------------------------
	# Pasillo desde el muro derecho de la sala de inicio
	["suelo_pasillo_trono", Vector3(4, -4, 13.0), Vector3(5.6, 0, 15.4), "piedra", "musgo"],
	["muro_pasillo_trono_1", Vector3(4, 0, 13.0), Vector3(5.6, 0.5, 13.4), "piedra_clara", ""],
	["muro_pasillo_trono_2", Vector3(4, 0, 15.0), Vector3(5.6, 0.5, 15.4), "piedra_clara", ""],
	# La sala: larga hacia -Z, con el trono al fondo. Los muros del fondo y del lado oeste (lejos de la cámara) son
	# altos; los del este y el sur (los de delante), bajos, para no tapar.
	["suelo_trono", Vector3(5.6, -4, -3.4), Vector3(11.6, 0, 16.4), "piedra", ""],
	["muro_trono_norte", Vector3(5.6, 0, -3.4), Vector3(11.6, 2.4, -3.0), "piedra_clara", ""],
	["muro_trono_oeste", Vector3(5.6, 0, -3.0), Vector3(6.0, 2.0, 11.0), "piedra_clara", ""],
	["muro_trono_oeste_bajo_1", Vector3(5.6, 0, 11.0), Vector3(6.0, 0.5, 13.4), "piedra_clara", ""],
	["muro_trono_oeste_bajo_2", Vector3(5.6, 0, 15.0), Vector3(6.0, 0.5, 16.4), "piedra_clara", ""],
	["muro_trono_este", Vector3(11.2, 0, -3.0), Vector3(11.6, 0.5, 16.0), "piedra_clara", ""],
	["muro_trono_sur", Vector3(6.0, 0, 16.0), Vector3(11.6, 0.5, 16.4), "piedra_clara", ""],
	# Dos hileras de columnas
	["columna_trono_o1", Vector3(6.6, 0, 12.25), Vector3(7.1, 2.0, 12.75), "piedra_clara", ""],
	["columna_trono_o2", Vector3(6.6, 0, 8.75), Vector3(7.1, 2.0, 9.25), "piedra_clara", ""],
	["columna_trono_o3", Vector3(6.6, 0, 5.25), Vector3(7.1, 2.0, 5.75), "piedra_clara", ""],
	["columna_trono_o4", Vector3(6.6, 0, 1.75), Vector3(7.1, 2.0, 2.25), "piedra_clara", ""],
	["columna_trono_e1", Vector3(10.1, 0, 12.25), Vector3(10.6, 2.0, 12.75), "piedra_clara", ""],
	["columna_trono_e2", Vector3(10.1, 0, 8.75), Vector3(10.6, 2.0, 9.25), "piedra_clara", ""],
	["columna_trono_e3", Vector3(10.1, 0, 5.25), Vector3(10.6, 2.0, 5.75), "piedra_clara", ""],
	["columna_trono_e4", Vector3(10.1, 0, 1.75), Vector3(10.6, 2.0, 2.25), "piedra_clara", ""],
	# Estrado de dos escalones (los tronos, de madera, son escenas aparte: escenas/trono_rey.tscn y trono_reina.tscn)
	["estrado_1", Vector3(6.6, -0.01, -3.0), Vector3(10.6, 0.15, -0.8), "piedra_clara", ""],
	["estrado_2", Vector3(7.2, -0.01, -3.0), Vector3(10.0, 0.3, -1.5), "piedra_clara", ""],
	# --- RUINAS (la sala original) ------------------------------------------------------------------------
	["suelo_a", Vector3(-4, -4, -2), Vector3(4, 0, 6), "piedra", "musgo"],
	["suelo_b", Vector3(-4, -4, -13), Vector3(4, 0, -3.6), "piedra", "musgo"],
	# Pilares escalonados (cada salto sube ~0,5 m; el salto alcanza 1 m)
	["pilar_1", Vector3(-3.2, -0.01, -6.4), Vector3(-1.9, 0.45, -5.1), "piedra_clara", "musgo_claro"],
	["pilar_2", Vector3(-3.2, -0.01, -8.3), Vector3(-2.0, 0.95, -7.1), "piedra_clara", "musgo_claro"],
	["pilar_3", Vector3(-1.3, -0.01, -9.9), Vector3(-0.1, 1.5, -8.7), "piedra_clara", "musgo_claro"],
	["pilar_4", Vector3(0.6, -0.01, -12.2), Vector3(3.4, 2.05, -9.4), "piedra_clara", "musgo_claro"],
	# Murete del borde (0,5 m: se puede saltar, pero detrás no hay nada)
	["muro_a_izq", Vector3(-4, 0, -2), Vector3(-3.6, 0.5, 6), "piedra_clara", ""],
	["muro_a_der", Vector3(3.6, 0, -2), Vector3(4, 0.5, 6), "piedra_clara", ""],
	["muro_a_fondo_izq", Vector3(-3.6, 0, 5.6), Vector3(-0.9, 0.5, 6), "piedra_clara", ""],
	["muro_a_fondo_der", Vector3(0.9, 0, 5.6), Vector3(3.6, 0.5, 6), "piedra_clara", ""],
	["muro_b_izq", Vector3(-4, 0, -13), Vector3(-3.6, 0.5, -3.6), "piedra_clara", ""],
	["muro_b_der", Vector3(3.6, 0, -13), Vector3(4, 0.5, -3.6), "piedra_clara", ""],
	["muro_b_fondo_izq", Vector3(-3.6, 0, -13), Vector3(-2.4, 0.5, -12.6), "piedra_clara", ""],
	["muro_b_fondo_der", Vector3(-0.6, 0, -13), Vector3(3.6, 0.5, -12.6), "piedra_clara", ""],
	# Columnas en ruinas (también son obstáculos saltables)
	["columna_1", Vector3(2.7, 0, -5.6), Vector3(3.3, 1.4, -5.0), "piedra_clara", ""],
	["columna_2", Vector3(2.8, 0, -8.0), Vector3(3.3, 0.7, -7.5), "piedra_clara", ""],
	["columna_3", Vector3(-3.4, 0, 4.4), Vector3(-2.8, 1.1, 5.0), "piedra_clara", ""],
	# Pasillo ruinas → aldea
	["suelo_pasillo_2", Vector3(-2.8, -4, -16.9), Vector3(-0.2, 0, -12.6), "piedra", "musgo"],
	["muro_pasillo_2_izq", Vector3(-2.8, 0, -16.5), Vector3(-2.4, 0.5, -13), "piedra_clara", ""],
	["muro_pasillo_2_der", Vector3(-0.6, 0, -16.5), Vector3(-0.2, 0.5, -13), "piedra_clara", ""],
	# --- ALDEA ---------------------------------------------------------------------------------------------
	["suelo_aldea", Vector3(-21, -4, -28.5), Vector3(21, 0, -16.5), "piedra", "tierra"],
	["muro_aldea_izq", Vector3(-21, 0, -28.5), Vector3(-20.6, 0.5, -16.5), "piedra_clara", ""],
	["muro_aldea_der", Vector3(20.6, 0, -28.5), Vector3(21, 0.5, -16.5), "piedra_clara", ""],
	["muro_aldea_frente_izq", Vector3(-20.6, 0, -16.9), Vector3(-2.4, 0.5, -16.5), "piedra_clara", ""],
	["muro_aldea_frente_der", Vector3(-0.6, 0, -16.9), Vector3(20.6, 0.5, -16.5), "piedra_clara", ""],
	["muro_aldea_fondo_izq", Vector3(-20.6, 0, -28.5), Vector3(-0.9, 0.5, -28.1), "piedra_clara", ""],
	["muro_aldea_fondo_der", Vector3(0.9, 0, -28.5), Vector3(20.6, 0.5, -28.1), "piedra_clara", ""],
	# Vallas de madera junto a las casas
	["valla_1", Vector3(-5.5, 0, -22.4), Vector3(-2.9, 0.35, -22.25), "madera", ""],
	["valla_2", Vector3(2.9, 0, -22.6), Vector3(5.5, 0.35, -22.45), "madera", ""],
	# Pasillo aldea → arena
	["suelo_pasillo_3", Vector3(-1.3, -4, -32.4), Vector3(1.3, 0, -28.1), "piedra", "musgo"],
	["muro_pasillo_3_izq", Vector3(-1.3, 0, -32), Vector3(-0.9, 0.5, -28.5), "piedra_clara", ""],
	["muro_pasillo_3_der", Vector3(0.9, 0, -32), Vector3(1.3, 0.5, -28.5), "piedra_clara", ""],
	# --- ARENA ---------------------------------------------------------------------------------------------
	["suelo_arena", Vector3(-5, -4, -44), Vector3(5, 0, -32), "piedra", "musgo"],
	["muro_arena_izq", Vector3(-5, 0, -44), Vector3(-4.6, 0.5, -32), "piedra_clara", ""],
	["muro_arena_der", Vector3(4.6, 0, -44), Vector3(5, 0.5, -32), "piedra_clara", ""],
	["muro_arena_fondo", Vector3(-4.6, 0, -44), Vector3(4.6, 0.5, -43.6), "piedra_clara", ""],
	["muro_arena_frente_izq", Vector3(-4.6, 0, -32.4), Vector3(-0.9, 0.5, -32), "piedra_clara", ""],
	["muro_arena_frente_der", Vector3(0.9, 0, -32.4), Vector3(4.6, 0.5, -32), "piedra_clara", ""],
	# Pilares de los magos (1,5 m: no se llega de un salto) con un escalón de 0,75 m para subir
	["pilar_mago_izq", Vector3(-4.4, -0.01, -41.6), Vector3(-2.8, 1.5, -40.0), "piedra_clara", "musgo_claro"],
	["escalon_mago_izq", Vector3(-2.8, -0.01, -41.4), Vector3(-2.0, 0.75, -40.2), "piedra_clara", "musgo_claro"],
	["pilar_mago_der", Vector3(2.8, -0.01, -41.6), Vector3(4.4, 1.5, -40.0), "piedra_clara", "musgo_claro"],
	["escalon_mago_der", Vector3(2.0, -0.01, -41.4), Vector3(2.8, 0.75, -40.2), "piedra_clara", "musgo_claro"],
	["columna_arena_1", Vector3(-1.9, 0, -37.3), Vector3(-1.4, 0.9, -36.8), "piedra_clara", ""],
	["columna_arena_2", Vector3(1.6, 0, -35.3), Vector3(2.1, 1.3, -34.8), "piedra_clara", ""],
]

## Casas de la aldea: [nombre, centro (x, z), tamaño (x, z), alto de las paredes, lado de la puerta (+1: hacia +X)]
const CASAS := [
	["casa_1", Vector2(-4.25, -19.4), Vector2(2.2, 2.0), 1.3, 1],
	["casa_2", Vector2(4.25, -19.8), Vector2(2.2, 2.2), 1.2, -1],
	["casa_3", Vector2(-4.25, -25.2), Vector2(2.2, 2.4), 1.4, 1],
	["casa_4", Vector2(4.25, -25.0), Vector2(2.2, 2.0), 1.25, -1],
	["casa_5", Vector2(-9.5, -19.3), Vector2(2.4, 2.1), 1.3, 1],
	["casa_6", Vector2(9.5, -19.5), Vector2(2.4, 2.2), 1.25, -1],
	["casa_7", Vector2(-9.0, -25.5), Vector2(2.2, 2.3), 1.35, 1],
	["casa_8", Vector2(19.0, -19.5), Vector2(2.2, 2.2), 1.3, -1],
]
const POZO := Vector2(0.0, -22.5)

const BISEL := 0.06  ## m: cantos biselados de los bloques (los finos, proporcionalmente menos)

var _mallas := {}  ## cajas biseladas ya hechas, por tamaño (en el editor no hay autoload Recursos)
# Recursos en variables del nodo, no en constantes con preload: las constantes viven en el script, que no se libera
# hasta después de que Godot cuente las fugas al cerrar (ver docs/arquitectura.md).
var _sombreador: Shader = load("res://arte/shaders/escenario.gdshader")
var _ruido: Texture2D = load("res://arte/texturas/ruido.png")


## La zona a la que pertenece un punto (&"" si está en un pasillo o fuera del escenario).
static func zona_en(p: Vector3) -> StringName:
	for z: StringName in ZONAS:
		if (ZONAS[z] as Rect2).has_point(Vector2(p.x, p.z)):
			return z
	return &""


static func es_poblada(zona: StringName) -> bool:
	return zona in POBLADAS


## Qué se pisa en un punto (sonido de los pasos, PasosJugador): tierra en la aldea (su suelo está cubierto de tierra),
## madera en el poblado Rume (raíces) y piedra en todo lo demás.
static func suelo_en(p: Vector3) -> StringName:
	match zona_en(p):
		&"aldea":
			return &"tierra"
		&"poblado_rume":
			return &"madera"
	return &"piedra"


## Contrato de los niveles (grupo «nivel»): si un punto cae en una zona poblada. Se pregunta al nivel activo, no a
## zona_en() directamente, porque zona_en() mira los rectángulos de la demo aunque se juegue otro nivel.
func zona_poblada_en(p: Vector3) -> bool:
	return es_poblada(zona_en(p))


## Grupo «mapa»: los personajes preguntan al nivel activo en qué zona cae un punto (Personaje.zona_en). Se apunta en
## _enter_tree, que Godot llama a todos los nodos de la escena antes de cualquier _ready: así, cuando un personaje mira
## su zona en su _ready, el nivel ya está en el grupo.
func _enter_tree() -> void:
	add_to_group(&"mapa")


func _ready() -> void:
	add_to_group(&"nivel")
	for h in get_children():
		h.queue_free()
	var mats := {}
	for k: String in MATERIALES:
		mats[k] = _material(MATERIALES[k][0], MATERIALES[k][1], MATERIALES[k][2])
	# Interior del pozo: negro que no recibe luz (sin sombreado) y visible por las dos caras.
	var hueco := StandardMaterial3D.new()
	hueco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	hueco.albedo_color = Color("07070a")
	hueco.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["hueco"] = hueco
	for b: Array in BLOQUES:
		_bloque(b[0], b[1], b[2], mats[b[3]], CUBIERTAS[b[4]])
	for c: Array in CASAS:
		_casa(c[0], c[1], c[2], c[3], c[4], mats)
	_pozo(mats)
	_sala_trono(mats)
	var deco := Decorado.new()
	deco.name = "Decorado"
	add_child(deco)
	deco.construir(mats["piedra_clara"], _ruido, ZONAS)
	if not Engine.is_editor_hint():
		# En la raíz de la escena, no dentro del Nivel (que es @tool). Se pusieron aquí por unos «Parameter "material" is
		# null» al descargar la escena que resultaron ser otra cosa (el destello: tarea fallo-memoria-materiales).
		_caido_de_inicio.call_deferred()
		_conectar_reinicio.call_deferred()


# --- Memorial (tarea mecanica-memorial) ------------------------------------------------------------

## Un caballero caído en la zona de inicio, junto a la salida a las ruinas, con sus armas enteras al lado y su
## Memorial encima. (Las cajas rompibles ocupan el lado izquierdo de la salida: va a la derecha.)
func _caido_de_inicio() -> void:
	var cuerpo := CuerpoCaido.new()
	cuerpo.name = "CaidoInicio"
	cuerpo.armas_rotas = false
	cuerpo.position = CAIDO_INICIO
	cuerpo.rotation.y = deg_to_rad(CAIDO_GIRO)
	get_parent().add_child(cuerpo)
	cuerpo.add_child(CuerpoCaido.armas_enteras(
			Transform3D(Basis(Vector3.UP, 0.4), Vector3(0.48, 0.03, 0.15)),
			Transform3D(Basis(Vector3.UP, -0.9), Vector3(-0.45, 0.02, -0.25))))
	var m := Memorial.new()
	m.name = "MemorialInicio"
	m.id = &"inicio"
	m.color_cinta = cuerpo.color_capa()
	m.reinicia_enemigos = ReglasMemorial.reinicia_al_descansar(false)
	var forma := cuerpo.colision.get_child(0) as CollisionShape3D
	var tam := (forma.shape as BoxShape3D).size
	m.cuerpos = [cuerpo]
	# Colocado antes de entrar en el árbol: si ya estaba formado, su _ready pone el túmulo, que nace ya en su sitio.
	m.transform = get_parent().global_transform.affine_inverse() * Memorial.transform_sobre(cuerpo,
			AABB(cuerpo.colision.position - tam * 0.5, tam), Vector3(0, 0, 13))
	get_parent().add_child(m)


## Al morir en la demo se reinician siempre los enemigos (ya no se rearman solos), en el negro de la reaparición.
func _conectar_reinicio() -> void:
	var j := get_tree().get_first_node_in_group(&"jugador") as Jugador
	if j:
		j.reaparecio.connect(_al_reaparecer)


func _al_reaparecer(revivido: bool) -> void:
	if revivido and ReglasMemorial.reinicia_al_morir(false):
		Memorial.reiniciar_enemigos(get_tree())


## Material del escenario con su dibujo y sus colores (los de musgo, hierba y tierra son comunes).
func _material(tipo: int, a: Color, b: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _sombreador
	m.set_shader_parameter(&"ruido", _ruido)
	m.set_shader_parameter(&"tipo", tipo)
	m.set_shader_parameter(&"color_a", a)
	m.set_shader_parameter(&"color_b", b)
	m.set_shader_parameter(&"musgo", MUSGO)
	m.set_shader_parameter(&"musgo_claro", MUSGO_CLARO)
	m.set_shader_parameter(&"tierra", TIERRA)
	return m


func _caja(tam: Vector3) -> ArrayMesh:
	var bisel := minf(BISEL, minf(tam.x, minf(tam.y, tam.z)) * 0.2)
	var clave := "%s_%.3f" % [tam, bisel]
	if not _mallas.has(clave):
		_mallas[clave] = Geometria.caja_biselada(tam, bisel)
	return _mallas[clave]


func _bloque(nombre: String, mn: Vector3, mx: Vector3, mat: Material, cubierta: float) -> StaticBody3D:
	var tam := mx - mn
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = (mn + mx) * 0.5
	add_child(cuerpo)

	var forma := BoxShape3D.new()
	forma.size = tam
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)

	var mi := MeshInstance3D.new()
	mi.mesh = _caja(tam)
	mi.material_override = mat
	Geometria.marcar(mi, mx.y, mn.y, cubierta, nombre)
	cuerpo.add_child(mi)
	return cuerpo


## Mallas sueltas (sin colisión) colgadas de un cuerpo: tejado, puerta, ventanas...
func _malla(padre: Node3D, malla: Mesh, mat: Material, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = malla
	mi.material_override = mat
	mi.position = pos
	padre.add_child(mi)
	return mi


## Casa de adobe con tejado a dos aguas (cumbrera a lo largo de Z), puerta hacia la calle y dos ventanas.
func _casa(nombre: String, centro: Vector2, tam: Vector2, alto: float, lado: int, mats: Dictionary) -> void:
	var mn := Vector3(centro.x - tam.x / 2, 0, centro.y - tam.y / 2)
	var mx := Vector3(centro.x + tam.x / 2, alto, centro.y + tam.y / 2)
	var cuerpo := _bloque(nombre, mn, mx, mats["adobe"], 0.0)
	var tejado := PrismMesh.new()
	tejado.size = Vector3(tam.x + 0.35, 0.85, tam.y + 0.3)
	_malla(cuerpo, tejado, mats["tejado"], Vector3(0, alto / 2 + 0.425, 0))
	var frente := lado * (tam.x / 2 + 0.01)
	_malla(cuerpo, _caja(Vector3(0.05, 0.75, 0.5)), mats["madera_osc"], Vector3(frente, -alto / 2 + 0.375, 0))
	_malla(cuerpo, _caja(Vector3(0.07, 0.07, 0.6)), mats["madera"], Vector3(frente, -alto / 2 + 0.78, 0))  # dintel
	for s: float in [-1.0, 1.0]:
		var pos := Vector3(frente, alto / 2 - 0.45, s * tam.y * 0.3)
		_malla(cuerpo, _caja(Vector3(0.05, 0.3, 0.3)), mats["madera_osc"], pos)
		_malla(cuerpo, _caja(Vector3(0.08, 0.05, 0.38)), mats["madera"], pos + Vector3(0, -0.17, 0))  # alféizar
	_malla(cuerpo, _caja(Vector3(0.08, 0.08, tam.y + 0.4)), mats["madera"], Vector3(0, alto / 2 + 0.86, 0))
	for s: float in [-1.0, 1.0]:  # pies derechos de madera en las esquinas
		for t: float in [-1.0, 1.0]:
			var esquina := Vector3(s * (tam.x / 2 - 0.03), 0, t * (tam.y / 2 - 0.03))
			_malla(cuerpo, _caja(Vector3(0.1, alto, 0.1)), mats["madera"], esquina)


## Pozo en el centro de la aldea: brocal de piedra, dos postes y un tejadillo.
func _pozo(mats: Dictionary) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = "pozo"
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	cuerpo.position = Vector3(POZO.x, 0.3, POZO.y)
	add_child(cuerpo)
	var forma := CylinderShape3D.new()
	forma.radius = 0.55
	forma.height = 0.6
	var col := CollisionShape3D.new()
	col.shape = forma
	cuerpo.add_child(col)
	# Brocal hueco: pared exterior sin tapa y un borde redondeado (toro aplastado) alrededor de la boca.
	var brocal := CylinderMesh.new()
	brocal.top_radius = 0.55
	brocal.bottom_radius = 0.6
	brocal.height = 0.56
	brocal.radial_segments = 24
	brocal.cap_top = false
	brocal.cap_bottom = false
	Geometria.marcar(_malla(cuerpo, brocal, mats["piedra_clara"], Vector3(0, -0.02, 0)), 0.58, 0.0, 4.0, "pozo")
	var borde := TorusMesh.new()
	borde.inner_radius = 0.4
	borde.outer_radius = 0.58
	borde.rings = 32
	borde.ring_segments = 10
	var mi_borde := MeshInstance3D.new()
	mi_borde.mesh = borde
	mi_borde.material_override = mats["piedra_clara"]
	mi_borde.position = Vector3(0, 0.27, 0)
	mi_borde.scale = Vector3(1, 0.5, 1)
	Geometria.marcar(mi_borde, 0.62, 0.0, 4.0, "pozo")
	cuerpo.add_child(mi_borde)
	# Por dentro, solo un agujero oscuro: pared y fondo negros que no reciben luz (sin sombreado), así no se
	# distingue dónde acaba la pared y empieza el fondo.
	var pared := CylinderMesh.new()
	pared.top_radius = 0.43
	pared.bottom_radius = 0.43
	pared.height = 0.5
	pared.radial_segments = 24
	pared.cap_top = false
	_malla(cuerpo, pared, mats["hueco"], Vector3(0, 0.03, 0))
	for s: float in [-1.0, 1.0]:
		_malla(cuerpo, _caja(Vector3(0.08, 1.0, 0.08)), mats["madera"], Vector3(s * 0.5, 0.5, 0))
	var tejadillo := PrismMesh.new()
	tejadillo.size = Vector3(1.3, 0.4, 0.7)
	_malla(cuerpo, tejadillo, mats["tejado"], Vector3(0, 1.15, 0))


## Sala del trono: lo que no choca (alfombra hasta el estrado, estandartes y dos braseros encendidos).
func _sala_trono(mats: Dictionary) -> void:
	var raiz := Node3D.new()
	raiz.name = "sala_trono"
	add_child(raiz)
	var granate := _tela(Color("4a1418"))
	var oro := StandardMaterial3D.new()
	oro.albedo_color = Color("8a6a2a")
	oro.metallic = 0.6
	oro.roughness = 0.4
	# alfombra gastada, del pasillo al estrado, con un ribete de oro viejo a cada lado
	_malla(raiz, _caja(Vector3(1.1, 0.006, 16.3)), granate, Vector3(8.6, 0.003, 7.35))
	for s: float in [-1.0, 1.0]:
		_malla(raiz, _caja(Vector3(0.06, 0.008, 16.3)), oro, Vector3(8.6 + s * 0.52, 0.004, 7.35))
	# estandartes: dos tras los tronos y tres en el muro oeste, entre las columnas
	for x: float in [6.7, 10.5]:
		_estandarte(raiz, Vector3(x, 1.45, -2.98), Vector3(0.55, 1.3, 0.03), granate, oro)
	for z: float in [10.9, 7.4, 3.9]:
		_estandarte(raiz, Vector3(6.02, 1.25, z), Vector3(0.03, 1.1, 0.5), granate, oro)
	# braseros a los lados del estrado: cuenco de piedra con fuego y una luz cálida que parpadea un poco
	for x: float in [6.3, 10.9]:
		var pie := _malla(raiz, _caja(Vector3(0.25, 0.6, 0.25)), mats["piedra"], Vector3(x, 0.3, -1.0))
		Geometria.marcar(pie, 0.6, 0.0, 4.0, "brasero")
		var cuenco := CylinderMesh.new()
		cuenco.top_radius = 0.26
		cuenco.bottom_radius = 0.14
		cuenco.height = 0.16
		_malla(raiz, cuenco, oro, Vector3(x, 0.68, -1.0))
		var llama := CylinderMesh.new()
		llama.top_radius = 0.0
		llama.bottom_radius = 0.17
		llama.height = 0.4
		llama.radial_segments = 7
		var fuego := StandardMaterial3D.new()
		fuego.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		fuego.albedo_color = Color("ffb04a")
		fuego.emission_enabled = true
		fuego.emission = Color("ff8a2a")
		fuego.emission_energy_multiplier = 3.0
		_malla(raiz, llama, fuego, Vector3(x, 0.96, -1.0))
		var luz := OmniLight3D.new()
		luz.light_color = Color("ff9a48")
		luz.light_energy = 2.2
		luz.omni_range = 4.5
		luz.position = Vector3(x, 1.2, -1.0)
		raiz.add_child(luz)


## Tela con grano (alfombra, estandartes).
func _tela(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	Geometria.con_grano(m, 3.0, 0.3, true)
	return m


## Estandarte colgado: paño con una franja de oro abajo y un rombo de oro en el centro.
func _estandarte(padre: Node3D, pos: Vector3, tam: Vector3, tela: Material, oro: Material) -> void:
	var lienzo := _malla(padre, _caja(tam), tela, pos)
	var fuera := Vector3(1, 0, 0) if tam.x < tam.z else Vector3(0, 0, 1)  # hacia la sala
	_malla(lienzo, _caja(Vector3(tam.x, 0.08, tam.z) + fuera * 0.01), oro, Vector3(0, -tam.y / 2 + 0.06, 0))
	var rombo := _malla(lienzo, _caja(Vector3(0.16, 0.16, 0.16) * (Vector3.ONE - fuera * 0.9)), oro,
			fuera * 0.012 + Vector3(0, 0.1, 0))
	rombo.rotate(fuera, PI / 4)
