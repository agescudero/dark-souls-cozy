class_name TerrenoHorneado
extends Resource
## Lo que un tramo calcula al montarse y sale siempre igual: relieve, suelo, límites y reparto del bosque (tarea
## arranque-suelo). Si «completo», vino de disco y los constructores solo lo leen; si no, está vacío y lo van llenando al
## calcular (así lo recoge utilidades/hornear_terreno.gd). Es de solo lectura una vez lleno.

@export var completo := false

@export_group("Relieve (CampoRelieve)")
@export var relieve_origen := Vector2.ZERO
@export var relieve_nx := 0
@export var relieve_nz := 0
@export var relieve_s := PackedFloat32Array()
@export var relieve_h := PackedFloat32Array()
@export var relieve_losas := PackedFloat32Array()

@export_group("Suelo (ConstructorTerreno)")
@export var origen := Vector2.ZERO
@export var nx := 0
@export var nz := 0
@export var s := PackedFloat32Array()
@export var s_limite := PackedFloat32Array()
@export var s_propio := PackedFloat32Array()
@export var h := PackedFloat32Array()
@export var propia := PackedByteArray()
@export var malla: ArrayMesh
# Del choque se guardan los triángulos, no las formas: una forma leída de disco se prepara entera en el hilo principal
# en cuanto llega, y son decenas de milisegundos de golpe (tarea carga-por-proximidad).
@export var caras_suelo: Array[PackedVector3Array] = []  ## el choque del suelo, en trozos
@export var caras_limites := PackedVector3Array()  ## vacío si el tramo no levanta ninguno

@export_group("Bosque (ConstructorBosque)")
@export var arboles: Array = []  ## por variante, sus Array[Transform3D]
@export var troncos := PackedVector3Array()  ## dónde va cada tronco que choca
@export var copas := PackedVector2Array()
@export var rng_estado := 0  ## del azar del tramo al acabar el bosque: lo que venga después no cambia
