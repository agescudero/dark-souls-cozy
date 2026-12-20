extends Node3D
## Escena de muestra de los cristales drazgos (escenas/muestra_cristal.tscn; se abre y se juega con F6): una sala llana de
## 26 × 26 m con los dos cristales del tutorial 04 (§5.4) para probar el fijado de blancos que no son enemigos
## (tarea fijar-blancos). No es un nivel: sin enemigos, sin sellos, sin textos.
##   - El cristal BAJO (×1,25, centro a 1,3 m) sobre una pila, interactuable, alcance de fijado 12 m.
##   - El cristal ALTO (×1,0, centro a 3,6 m) sobre un pedestal: un plinto de 2,4 × 2,4 × 1,3 m y una columna de radio
##     0,35 m hasta 3,0 m. Alcance de fijado 14 m.
## Sin fijar, la bola sale a ras de suelo y revienta contra el plinto; fijado, sube hasta el cristal.

const LADO := 26.0  ## m de la sala
const INICIO_CABALLERO := Vector3(0, 0, 6.0)
const PILA_C := Vector3(-4, 0, -3)  ## suelo bajo el cristal bajo
const PLINTO_C := Vector3(4, 0, -3)  ## suelo bajo el cristal alto
const PILA_RADIO := 0.5
const PILA_ALTO := 0.55  ## m: la pila (el cristal bajo flota a 1,3 m de centro)
const PLINTO_LADO := 2.4
const PLINTO_ALTO := 1.3
const COLUMNA_RADIO := 0.35
const COLUMNA_ALTO := 3.0
const MARGEN_PLINTO := 0.9  ## m de muro invisible alrededor del plinto (ver _sala)

var cristal_bajo: CristalDrazgo
var cristal_alto: CristalDrazgo

@onready var jugador: Jugador = $Jugador


func _ready() -> void:
	_sala()
	cristal_bajo = _cristal(PILA_C, 1.25, 1.3, 12.0, true)
	cristal_alto = _cristal(PLINTO_C, 1.0, 3.6, 14.0, false)
	var cam := jugador.camara
	if cam:
		cam.forzar_lejos(&"muestra_cristal", true)  # ver la sala entera
	var relleno := OmniLight3D.new()  # relleno frío desde arriba
	relleno.light_color = Color(0.7, 0.8, 1.0)
	relleno.light_energy = 1.0
	relleno.omni_range = 30.0
	relleno.position = Vector3(0, 8.0, 0)
	add_child(relleno)


func _cristal(suelo: Vector3, escala: float, centro: float, alcance: float, examinable: bool) -> CristalDrazgo:
	var c := (load("res://escenas/cristal_drazgo.tscn") as PackedScene).instantiate() as CristalDrazgo
	c.escala = escala
	c.altura_centro = centro
	c.alcance_fijado = alcance
	c.interactuable = examinable
	if examinable:
		c.texto_clave = &"tut_recoger"
	c.position = suelo
	add_child(c)
	return c


func _sala() -> void:
	var mitad := LADO * 0.5
	_caja("Suelo", Vector3(0, -0.5, 0), Vector3(LADO + 2.0, 1, LADO + 2.0), Capas.ESCENARIO, Color(0.16, 0.17, 0.2))
	for lado: Array in [[Vector3(0, 1.5, mitad + 0.5), Vector3(LADO + 2.0, 3, 1)],
			[Vector3(0, 1.5, -mitad - 0.5), Vector3(LADO + 2.0, 3, 1)],
			[Vector3(mitad + 0.5, 1.5, 0), Vector3(1, 3, LADO)], [Vector3(-mitad - 0.5, 1.5, 0), Vector3(1, 3, LADO)]]:
		_caja("Limite", lado[0], lado[1], Capas.LIMITES)
	var piedra := Color(0.34, 0.35, 0.4)
	_caja("Pila", PILA_C + Vector3(0, PILA_ALTO * 0.5, 0), Vector3(PILA_RADIO * 2.0, PILA_ALTO, PILA_RADIO * 2.0), Capas.ESCENARIO, piedra)
	_caja("Plinto", PLINTO_C + Vector3(0, PLINTO_ALTO * 0.5, 0), Vector3(PLINTO_LADO, PLINTO_ALTO, PLINTO_LADO), Capas.ESCENARIO, piedra)
	# Columna del pedestal: debajo del cristal (su borde de abajo está a 3,15 m, la columna llega a 3,0 m).
	_caja("Columna", PLINTO_C + Vector3(0, COLUMNA_ALTO * 0.5, 0), Vector3(COLUMNA_RADIO * 2.0, COLUMNA_ALTO, COLUMNA_RADIO * 2.0), Capas.ESCENARIO, piedra)
	# Anillo vedado: un muro invisible (capa LIMITES: lo atraviesan los proyectiles, no el caballero) a 0,9 m del plinto. Más cerca
	# la bola nace dentro del plinto o lo roza y su explosión no llega al cristal (ver tasks/fijar-blancos/SPEC.md, «Impacto»).
	var lado := PLINTO_LADO + 2.0 * MARGEN_PLINTO
	for s: Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		_caja("Vedado", PLINTO_C + s * (lado * 0.5 + 0.5) + Vector3(0, 1.5, 0), Vector3(lado + 2.0, 3, 1), Capas.LIMITES)
	for s: Vector3 in [Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		_caja("Vedado", PLINTO_C + s * (lado * 0.5 + 0.5) + Vector3(0, 1.5, 0), Vector3(1, 3, lado), Capas.LIMITES)


func _caja(nombre: String, donde: Vector3, tam: Vector3, capa: int, color := Color(0, 0, 0, 0)) -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = capa
	cuerpo.collision_mask = 0
	cuerpo.position = donde
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	cuerpo.add_child(col)
	if color.a > 0.0:
		var malla := BoxMesh.new()
		malla.size = tam
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		malla.material = mat
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		cuerpo.add_child(mi)
	add_child(cuerpo)
