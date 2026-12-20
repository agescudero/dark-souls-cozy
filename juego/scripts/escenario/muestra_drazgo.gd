extends Node3D
## Escena de muestra del kit drazgo (escenas/muestra_drazgo.tscn; se abre y se juega con F6): un rincón de santuario con
## todas las piezas, de noche, con la cámara de juego y el caballero. No es un nivel del juego: nada lleva aquí.
##
## Se entra por el arco, desde el sur. Al fondo, el muro con la hornacina, el relieve y, sobre una rampa, la puerta.

## [pieza, posición, giro Y en grados]. El frente de cada pieza mira a +Z (sur), que es lo que ve la cámara.
const PIEZAS := [
	# Entrada: el arco y los muros bajos del lado de la cámara.
	[&"arco", Vector3(0, 0, 4), 0.0],
	[&"muro_bajo_4", Vector3(-5, 0, 4), 0.0], [&"muro_bajo_4", Vector3(5, 0, 4), 0.0],
	[&"muro_bajo_2", Vector3(-8, 0, 4), 0.0], [&"muro_bajo_2", Vector3(8, 0, 4), 0.0],
	[&"muro_bajo_4", Vector3(11.5, 0, -5.5), 90.0], [&"muro_bajo_4", Vector3(11.5, 0, -1.5), 90.0],
	[&"muro_bajo_2", Vector3(11.5, 0, 1.5), 90.0],
	# Fondo norte.
	[&"muro_alto_4", Vector3(-9, 0, -8), 0.0], [&"hornacina", Vector3(-6, 0, -8), 0.0],
	[&"muro_alto_2", Vector3(-4, 0, -8), 0.0], [&"panel_relieve", Vector3(0, 0, -8), 0.0],
	[&"muro_alto_2", Vector3(4, 0, -8), 0.0], [&"contrafuerte", Vector3(-9.5, 0, -7), 0.0],
	# La puerta, en lo alto de la rampa: el marco y la losa que se hundirá.
	[&"puerta_marco", Vector3(7.5, 1, -8), 0.0], [&"puerta_losa", Vector3(7.5, 1, -8), 0.0],
	[&"pretil_2", Vector3(5.75, 1, -4), 90.0], [&"pretil_2", Vector3(5.75, 1, -6), 90.0],
	# Oeste.
	[&"muro_alto_4", Vector3(-11.5, 0, -5.5), 90.0], [&"muro_roto", Vector3(-11.5, 0, -1.5), 90.0],
	# En medio.
	[&"columna", Vector3(-4, 0, -3), 0.0], [&"columna", Vector3(3, 0, -3), 0.0],
	[&"columna_rota", Vector3(-4, 0, 1), 0.0], [&"columna_caida", Vector3(2.8, 0, 0.8), 0.0],
	[&"brasero", Vector3(-2, 0, -6.5), 0.0], [&"brasero", Vector3(2, 0, -6.5), 0.0],
]
## El rincón de la cámara (kit-drazgo-camara): la esquina noroeste de la cámara del jefe a escala real, al este del
## santuario (se llega andando por donde estaba el muro este). Cada pieza, relativa al centro de la pila (CAMARA_C).
## El muro de G3 es la diagonal noroeste del octógono: gira 45° para que su frente mire a la cámara (sureste).
const CAMARA_C := Vector3(30, 0, 0)
const CAMARA_PIEZAS := [
	[&"muro_monumental_4", Vector3(-6.854, 0, -5.354), 45.0],
	[&"brasero", Vector3(-6.0, 0, -4.5), 0.0],
	[&"circulo_ritual", Vector3(0, 0, 0), 0.0], [&"pila_ritual", Vector3(0, 0, 0), 0.0],
	# Muro oeste (frente al este): G1 y G2, con el hueco de la media columna entre los dos.
	# (4 + 2 + 4 m, como los 10 m del muro oeste de la cámara)
	[&"muro_monumental_4", Vector3(-8.5, 0, 4.5), 90.0], [&"muro_monumental_4", Vector3(-8.5, 0, -1.5), 90.0],
	[&"muro_monumental_2", Vector3(-8.5, 0, 1.5), 90.0], [&"media_columna", Vector3(-7.775, 0, 1.5), 90.0],
	# Las esquinas del octógono.
	[&"contrafuerte_monumental", Vector3(-8.0, 0, -3.9), 45.0], [&"contrafuerte_monumental", Vector3(-5.5, 0, -6.4), 45.0],
	# Muro norte, a los lados de la salida: G4 y G5.
	[&"muro_monumental_2", Vector3(-4, 0, -7), 0.0], [&"muro_monumental_2", Vector3(4, 0, -7), 0.0],
]
## Grabados que se cuelgan del «Hueco» de un muro del rincón: [grabado, índice en CAMARA_PIEZAS del muro].
const CAMARA_GRABADOS := [[&"grabado_g3_diosa_luna", 0], [&"grabado_g1_ofrenda", 4], [&"grabado_g2_vigilia", 5],
		[&"grabado_g4_sombra", 10], [&"grabado_g5_ultima_llama", 11]]
## El rincón del sello (kit-drazgo-sello, tutorial 04), andando al este del rincón de la cámara. Posiciones relativas a
## SELLO_C. Un muro de 4 m girado 45° (su frente mira al sureste, a la cámara) con el relieve del bastón colgado; dos
## pedestales altos con su cristal y, entre ellos y al fondo, la puerta grande; y la balaustrada del mirador.
const SELLO_C := Vector3(58, 0, 0)
const SELLO_PIEZAS := [
	[&"muro_alto_2", Vector3(-8.707, 0, -5.293), 45.0], [&"muro_alto_2", Vector3(-7.293, 0, -6.707), 45.0],
	[&"pedestal_alto", Vector3(4.5, 0, -5.5), 0.0], [&"pedestal_alto", Vector3(15.5, 0, -5.5), 0.0],
	[&"puerta_losa_grande", Vector3(10, 0, -9.5), 0.0],
	[&"balaustrada_entera_2", Vector3(1, 0, 9), 0.0], [&"balaustrada_huecos_2", Vector3(3, 0, 9), 0.0],
	[&"balaustrada_caida_2", Vector3(5, 0, 9), 0.0], [&"balaustrada_entera_2", Vector3(7, 0, 9), 0.0],
]
## El relieve: el centro del muro, su cara hacia el sureste y la altura de la base del campo (0,6 m).
const RELIEVE_MURO := Vector3(-8, 0, -6)
const RELIEVE_BASE := 0.6
const LOSAS: Array[StringName] = [&"losa_a", &"losa_a", &"losa_a", &"losa_b", &"losa_a", &"losa_c"]
## La rampa sube 1 m hacia el norte, del suelo (z = 1) a la puerta (z = -3): unos 14°.
const RAMPA_X := 7.5
const RAMPA_PIE := 1.0
const RAMPA_CIMA := -3.0
const ALTO_PUERTA := 1.0
const HACES: Array[Vector3] = [Vector3(0, 0, 4.5), Vector3(-4, 0, -3), Vector3(7.5, 1, -6.5)]

var _luna: SpotLight3D

@onready var jugador: Jugador = $Jugador


func _ready() -> void:
	_suelo()
	_rampa()
	for p: Array in PIEZAS:
		var pieza := KitDrazgo.crear(p[0])
		pieza.position = p[1]
		pieza.rotation_degrees.y = p[2]
		add_child(pieza, true)
		if p[0] == &"brasero":
			_fuego(pieza.find_child("Fuego", true, false) as Node3D)
	_rincon_camara()
	_rincon_sello()
	_luces()


## Las piezas del rincón y, colgados de los «Hueco» de sus muros, los grabados.
func _rincon_camara() -> void:
	var puestas: Array[Node3D] = []
	for p: Array in CAMARA_PIEZAS:
		var pieza := KitDrazgo.crear(p[0])
		pieza.position = CAMARA_C + (p[1] as Vector3)
		pieza.rotation_degrees.y = p[2]
		add_child(pieza, true)
		puestas.append(pieza)
		if p[0] == &"brasero" or p[0] == &"pila_ritual":
			_fuego(pieza.find_child("Fuego", true, false) as Node3D)
	for g: Array in CAMARA_GRABADOS:
		var hueco := puestas[g[1]].find_child("Hueco", true, false) as Node3D
		hueco.add_child(KitDrazgo.crear(g[0]))


## El rincón del sello: las piezas, el relieve colgado del muro, los cristales en sus pedestales y un cristal a ×1,25 para
## comparar. Las luces cobalto son provisionales (los cristales y el sello del tutorial las ponen en su nivel); el
## relieve no lleva luz propia.
func _rincon_sello() -> void:
	var pedestales: Array[Node3D] = []
	for p: Array in SELLO_PIEZAS:
		var pieza := KitDrazgo.crear(p[0])
		pieza.position = SELLO_C + (p[1] as Vector3)
		pieza.rotation_degrees.y = p[2]
		add_child(pieza, true)
		if p[0] == &"pedestal_alto":
			pedestales.append(pieza)
		elif p[0] == &"puerta_losa_grande":
			_luz_cobalto(pieza.find_child("CentroSello", true, false) as Node3D, 1.2, 5.0, Vector3(0, 0, 1.2))
	for pedestal in pedestales:
		var sitio := pedestal.find_child("Cristal", true, false) as Node3D
		sitio.add_child(KitDrazgo.crear(&"cristal_drazgo"))
		_luz_cobalto(sitio, 1.4, 4.0)
	var grande := KitDrazgo.crear(&"cristal_drazgo")
	grande.position = SELLO_C + Vector3(2, 1.3, 5)
	grande.scale = Vector3.ONE * 1.25
	add_child(grande, true)
	_luz_cobalto(grande, 1.2, 4.0)
	var normal := Vector3(1, 0, 1).normalized()
	var relieve := KitDrazgo.crear(&"relieve_baston")
	relieve.position = SELLO_C + RELIEVE_MURO + normal * 0.62 + Vector3(0, RELIEVE_BASE, 0)
	relieve.rotation_degrees.y = 45.0
	add_child(relieve, true)


func _luz_cobalto(donde: Node3D, energia: float, alcance: float, desplazo := Vector3.ZERO) -> void:
	var luz := OmniLight3D.new()
	luz.light_color = Color("2a55ff")
	luz.light_energy = energia
	luz.omni_range = alcance
	luz.position = desplazo
	donde.add_child(luz)


func _process(_delta: float) -> void:
	# Como en el tutorial: un foco pálido que acompaña al caballero, desde el noroeste.
	_luna.global_position = jugador.global_position + Vector3(-0.45, 1.0, -0.45).normalized() * 14.0
	_luna.look_at(jugador.global_position, Vector3.FORWARD)


func _suelo() -> void:
	_bloque("Suelo", Transform3D(Basis.IDENTITY, Vector3(0, -0.5, 0)), Vector3(28, 1, 22), Capas.ESCENARIO, -0.04)
	for lado: Array in [[Vector3(0, 1, 11.5), Vector3(28, 2, 1)], [Vector3(0, 1, -11.5), Vector3(28, 2, 1)],
			[Vector3(-14.5, 1, 0), Vector3(1, 2, 22)], [Vector3(28, 1, 11.5), Vector3(28, 2, 1)],
			[Vector3(28, 1, -11.5), Vector3(28, 2, 1)], [Vector3(58, 1, 11.5), Vector3(32, 2, 1)],
			[Vector3(58, 1, -11.5), Vector3(32, 2, 1)], [Vector3(74.5, 1, 0), Vector3(1, 2, 22)]]:
		_bloque("Limite", Transform3D(Basis.IDENTITY, lado[0]), lado[1], Capas.LIMITES)
	_bloque("SueloCamara", Transform3D(Basis.IDENTITY, Vector3(28, -0.5, 0)), Vector3(28, 1, 22), Capas.ESCENARIO, -0.04)
	_bloque("SueloSello", Transform3D(Basis.IDENTITY, Vector3(58, -0.5, 0)), Vector3(32, 1, 22), Capas.ESCENARIO, -0.04)
	for i in 12:
		for j in 10:
			var losa := KitDrazgo.crear(LOSAS[(i * 7 + j * 3) % LOSAS.size()])
			losa.position = Vector3(-11 + i * 2, 0, -9 + j * 2)
			losa.rotation_degrees.y = 90.0 * ((i + j * 2) % 4)
			add_child(losa, true)


func _rampa() -> void:
	var largo := RAMPA_PIE - RAMPA_CIMA
	var angulo := atan(ALTO_PUERTA / largo)
	var marco := Basis(Vector3.RIGHT, angulo)
	var medio := Vector3(RAMPA_X, ALTO_PUERTA * 0.5, (RAMPA_PIE + RAMPA_CIMA) * 0.5)
	_bloque("Rampa", Transform3D(marco, medio - marco.y * 0.2), Vector3(4, 0.4, Vector2(largo, ALTO_PUERTA).length()),
			Capas.ESCENARIO, 0.0, "drazgo_verde_osc")
	_bloque("Umbral", Transform3D(Basis.IDENTITY, Vector3(RAMPA_X, ALTO_PUERTA * 0.5, (RAMPA_CIMA - 8.5) * 0.5)),
			Vector3(4, ALTO_PUERTA, RAMPA_CIMA + 8.5), Capas.ESCENARIO, 0.0, "drazgo_verde_osc")
	var n := 6
	for k in n:
		var z := RAMPA_PIE - (k + 0.5) * largo / n
		var peldano := KitDrazgo.crear(&"peldano_4")
		peldano.position = Vector3(RAMPA_X, (RAMPA_PIE - z) / largo * ALTO_PUERTA, z)
		peldano.rotation.x = angulo
		add_child(peldano, true)


## Un cuerpo macizo. Con «capa» ESCENARIO se ve (bajado «hundir» m, para que no parpadee con las losas).
func _bloque(nombre: String, donde: Transform3D, tam: Vector3, capa: int, hundir := 0.0,
		material := "drazgo_junta") -> void:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = capa
	cuerpo.collision_mask = 0
	cuerpo.transform = donde
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	cuerpo.add_child(col)
	if capa == Capas.ESCENARIO:
		var malla := BoxMesh.new()
		malla.size = tam
		var mi := MeshInstance3D.new()
		mi.mesh = malla
		mi.position.y = hundir
		mi.material_override = KitDrazgo.material(material)
		cuerpo.add_child(mi)
	add_child(cuerpo, true)


## Provisional, para juzgar las piezas con luz cálida: el fuego definitivo es cosa del nivel.
func _fuego(donde: Node3D) -> void:
	var luz := OmniLight3D.new()
	luz.light_color = Color("ff9a45")
	luz.light_energy = 1.6
	luz.omni_range = 5.5
	luz.shadow_enabled = true
	luz.position.y = 0.35
	donde.add_child(luz)
	var ascua := SphereMesh.new()
	ascua.radius = 0.2
	ascua.height = 0.18
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("3a1408")
	mat.emission_enabled = true
	mat.emission = Color("ff6a1e")
	mat.emission_energy_multiplier = 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = ascua
	mi.material_override = mat
	donde.add_child(mi)


func _luces() -> void:
	_luna = _foco(Color(0.78, 0.85, 1.0), 2.2, 28.0, rad_to_deg(atan(7.0 / 14.0)))
	_luna.light_volumetric_fog_energy = 0.0
	for p in HACES:
		var haz := _foco(Color(0.6, 0.72, 1.0), 2.0, 16.0, 12.0)
		haz.position = p + Vector3(0, 10, 0)
		haz.rotation_degrees.x = -90.0


func _foco(color: Color, energia: float, alcance: float, angulo: float) -> SpotLight3D:
	var luz := SpotLight3D.new()
	luz.light_color = color
	luz.light_energy = energia
	luz.spot_range = alcance
	luz.spot_attenuation = 0.0
	luz.spot_angle = angulo
	luz.spot_angle_attenuation = 1.6
	luz.shadow_enabled = true
	add_child(luz)
	return luz
