extends Node3D
## Escena de muestra del mago negro (escenas/muestra_mago_negro.tscn; se abre y se juega con F6): una sala vacía de
## 16 × 16 m con cuatro braseros, el caballero y el jefe, que repite sin parar el ciclo de la fase que elija `ciclo`.
## No es un nivel: sin esqueletos, sin sellos, sin cámara de duelo ni cinemática (tarea mago-negro-jefe).
##
## El ciclo elegido no cambia solo: la barra y la vida siguen su curso real. Al cruzar 30, 20 o 10 de vida hay un cambio
## de fase mínimo (2,5 s invulnerable, `conjuro_grande`, la barra late; al pasar a la fase 3 los braseros se vuelven
## violeta). A 0 de vida, el mago cae derrotado y se queda el sombrero.

enum Ciclo { FASE_1, FASE_2, FASE_3, FASE_4 }

const LADO := 16.0  ## m de la sala
const ESQUINA := 5.5  ## m del centro a cada esquina por la que vuela (P1 NO, P2 NE, P3 SE, P4 SO)
const BRASERO := 6.7  ## m del centro a cada brasero
const PUESTOS_F1: Array[Vector3] = [Vector3(0, 0, -5.7), Vector3(-5, 0, -3.6), Vector3(5, 0, -3.6)]  ## B1, B2, B3
const INICIO_CABALLERO := Vector3(0, 0, 6.0)
const MARCAS: Array[float] = [0.25, 0.5, 0.75]
const NARANJA := Color("ff9a45")
const VIOLETA := Color("a65cff")
const LOSAS: Array[StringName] = [&"losa_a", &"losa_a", &"losa_a", &"losa_b", &"losa_a", &"losa_c"]

@export var ciclo := Ciclo.FASE_2  ## qué ciclo repite el mago sin parar
@export_group("Tiempos (s) y alturas")
@export var primera_bola_f1 := 4.0
@export var cadencia_f1 := 8.0
@export var vuelo_f2 := 1.7
@export var apunta := 0.5
@export var quieto_f2 := 1.4
@export var vuelo_lado_f3 := 1.1
@export var vuelo_diagonal_f3 := 1.5
@export var quieto_f3 := 1.0
@export var vuelo_lado_f4 := 1.3
@export var vuelo_diagonal_f4 := 1.7
@export var quieto_f4 := 2.0
@export var salto_esquina := 4.0  ## m: si el caballero está más cerca de la esquina que toca, se la salta
@export var t_cambio_fase := 2.5
@export var vel_bola_f12 := 6.0
@export var vel_bola_f34 := 7.0

var mago: MagoNegro
var _esquinas: Array[Vector3] = []
var _braseros: Array[Dictionary] = []  ## {luz, ascua, material}
var _luna: SpotLight3D
var _token := 0  ## cada vez que cambia la fase o se reinicia, el ciclo en curso se cancela
var _indice := 0  ## esquina en la que está (o a la que vuela)
var _ultima := -1
var _brasero_violeta := false

@onready var jugador: Jugador = $Jugador
@onready var interfaz: Interfaz = $Interfaz


func _ready() -> void:
	_esquinas = [Vector3(-ESQUINA, 0, -ESQUINA), Vector3(ESQUINA, 0, -ESQUINA), Vector3(ESQUINA, 0, ESQUINA),
			Vector3(-ESQUINA, 0, ESQUINA)]
	_sala()
	_luces()
	mago = (load("res://escenas/mago_negro.tscn") as PackedScene).instantiate() as MagoNegro
	mago.name = "MagoNegro"
	mago.position = PUESTOS_F1[0]
	add_child(mago)
	mago.fase_cambiada.connect(_al_cambiar_fase)
	mago.recuperado.connect(_al_recuperarse)
	mago.derrotado.connect(_al_derrotar)
	jugador.reaparecio.connect(_al_reaparecer_caballero)
	var cam := jugador.camara
	if cam:
		cam.forzar_lejos(&"muestra_mago", true)  # ver de lejos la sala entera
	interfaz.barra_jefe().vincular(mago, tr(&"t3_jefe"), MARCAS)
	_empezar.call_deferred()


func _process(_delta: float) -> void:
	_luna.global_position = jugador.global_position + Vector3(-0.45, 1.0, -0.45).normalized() * 14.0
	_luna.look_at(jugador.global_position, Vector3.FORWARD)


func _empezar() -> void:
	_token += 1
	_configurar_ciclo()
	_correr_ciclo(_token)


# --- Ciclos ----------------------------------------------------------------------------

func _configurar_ciclo() -> void:
	mago.aturdible = ciclo == Ciclo.FASE_1
	mago.vel_bola = vel_bola_f12 if ciclo <= Ciclo.FASE_2 else vel_bola_f34
	_brasero_violeta = false
	_pintar_braseros(false, 0.0)
	if int(mago.fases.fase()) >= 3:
		_pintar_braseros(true, 0.0)


func _correr_ciclo(token: int) -> void:
	# Altura del ciclo: a ras de suelo en la fase 1, en vuelo en los demás.
	var alto := ciclo != Ciclo.FASE_1
	if alto and mago.global_position.y - _suelo_y() < 1.0:
		mago.despegar()
		await mago.ha_llegado
		if token != _token:
			return
	elif not alto and mago.global_position.y - _suelo_y() > 0.3:
		mago.volar_a(PUESTOS_F1[0], 0.0, 1.2)
		await mago.ha_llegado
		if token != _token:
			return
	while token == _token and mago.esta_vivo():
		match ciclo:
			Ciclo.FASE_1:
				await _ciclo_1(token)
			Ciclo.FASE_2:
				await _ciclo_2(token)
			_:
				await _ciclo_34(token)


func _suelo_y() -> float:
	return 0.0


## Fase 1: flota a ras de suelo, una bola cada 8 s (la primera, a los 4 s); si le aturden y se recupera, se retira
## (`_al_recuperarse`).
func _ciclo_1(token: int) -> void:
	var t := 0.0
	var siguiente := primera_bola_f1
	while token == _token:
		await get_tree().physics_frame
		if mago.invulnerable or mago.en_vuelo or mago.aturdido():
			continue
		t += get_physics_process_delta_time()
		if t >= siguiente:
			t = 0.0
			siguiente = cadencia_f1
			mago.lanzar_bola()


## Fase 2: de esquina en esquina en orden; vuelo suave, apunta y se queda quieto; una bola por esquina.
func _ciclo_2(token: int) -> void:
	var destino := _siguiente_esquina(true)
	await _volar_a_esquina(destino, vuelo_f2, token)
	if token != _token:
		return
	mago.lanzar_bola()
	await _esperar(apunta + quieto_f2, token)


## Fases 3 y 4: esquina al azar sin repetir, ráfaga de tres y se queda quieto.
func _ciclo_34(token: int) -> void:
	var destino := _siguiente_esquina(false)
	var diagonal := absi(destino - _indice) == 2
	var fase4 := ciclo == Ciclo.FASE_4
	var vuelo := (vuelo_diagonal_f4 if diagonal else vuelo_lado_f4) if fase4 else \
			(vuelo_diagonal_f3 if diagonal else vuelo_lado_f3)
	await _volar_a_esquina(destino, vuelo, token)
	if token != _token:
		return
	mago.lanzar_rafaga(3)
	await mago.rafaga_terminada
	await _esperar(quieto_f4 if fase4 else quieto_f3, token)


## Qué esquina toca: en orden (la primera, la más alejada del caballero) o al azar sin repetir; si el caballero está a
## menos de `salto_esquina` m de la que toca, se la salta (así una bola tarda siempre más de medio segundo en llegar).
func _siguiente_esquina(en_orden: bool) -> int:
	var candidata: int
	if en_orden:
		candidata = _mas_lejana() if _ultima < 0 else (_ultima + 1) % 4
	else:
		var opciones := [0, 1, 2, 3]
		opciones.erase(_ultima)
		candidata = opciones[randi() % opciones.size()]
	for i in 4:
		var e := _esquinas[candidata]
		var d := Vector2(jugador.global_position.x - e.x, jugador.global_position.z - e.z).length()
		if d >= salto_esquina:
			break
		candidata = (candidata + 1) % 4 if en_orden else _otra(candidata)
	return candidata


func _otra(excepto: int) -> int:
	var opciones := [0, 1, 2, 3]
	opciones.erase(excepto)
	opciones.erase(_ultima)
	return opciones[randi() % opciones.size()]


func _mas_lejana() -> int:
	var mejor := 0
	var mejor_d := -1.0
	for i in 4:
		var d := Vector2(jugador.global_position.x - _esquinas[i].x, jugador.global_position.z - _esquinas[i].z).length()
		if d > mejor_d:
			mejor_d = d
			mejor = i
	return mejor


## Vuela a la esquina «i» a la altura de vuelo y llamea su brasero 0,5 s antes de llegar.
func _volar_a_esquina(i: int, segundos: float, token: int) -> void:
	_indice = i
	_ultima = i
	mago.volar_a(_esquinas[i], mago.altura_vuelo, segundos)
	_llamear(i, maxf(segundos - 0.5, 0.0))
	await mago.ha_llegado
	if token != _token:
		return


## Espera `s` segundos; devuelve en cuanto el ciclo se cancela.
func _esperar(s: float, token: int) -> void:
	var t := 0.0
	while t < s and token == _token:
		await get_tree().physics_frame
		t += get_physics_process_delta_time()


# --- Reacciones ---------------------------------------------------------------------------

## Aturdido y recuperado (fase 1): se retira al puesto más alejado del caballero.
func _al_recuperarse() -> void:
	var mejor := PUESTOS_F1[0]
	var mejor_d := -1.0
	for p in PUESTOS_F1:
		var d := Vector2(jugador.global_position.x - p.x, jugador.global_position.z - p.z).length()
		if d > mejor_d:
			mejor_d = d
			mejor = p
	mago.retirarse_a(mejor)


## Cambio de fase mínimo: invulnerable 2,5 s, al centro, `conjuro_grande`; en la fase 3, braseros violeta.
func _al_cambiar_fase(fase: int) -> void:
	_token += 1  # cancela el ciclo en curso
	var token := _token
	mago.cancelar()
	mago.invulnerable = true
	var altura := mago.global_position.y - _suelo_y()
	mago.volar_a(Vector3.ZERO, altura, 0.8)
	await mago.ha_llegado
	if token != _token or not mago.esta_vivo():
		return
	mago.conjurar_grande()
	if fase >= 3:
		_pintar_braseros(true, 0.8)
	await _esperar(maxf(t_cambio_fase - 0.8, 0.0), token)
	if token != _token or not mago.esta_vivo():
		return
	mago.invulnerable = false
	mago.fases.terminar_cambio()
	_configurar_ciclo()
	_correr_ciclo(token)


func _al_derrotar() -> void:
	_token += 1
	mago.cancelar()
	var cerca := _mas_cercana_a(mago.global_position)
	var p := _esquinas[cerca].lerp(Vector3.ZERO, 0.36)  # 2 m hacia el centro desde la esquina más cercana
	mago.derrotar(p)


func _mas_cercana_a(p: Vector3) -> int:
	var mejor := 0
	var mejor_d := INF
	for i in 4:
		var d := Vector2(p.x - _esquinas[i].x, p.z - _esquinas[i].z).length()
		if d < mejor_d:
			mejor_d = d
			mejor = i
	return mejor


## El caballero ha muerto y reaparece: el jefe vuelve a empezar con la vida llena y sin bolas.
func _al_reaparecer_caballero(_revivido: bool) -> void:
	_token += 1
	mago.reiniciar_jefe(PUESTOS_F1[0])
	interfaz.barra_jefe().vincular(mago, tr(&"t3_jefe"), MARCAS)
	_empezar()


# --- La sala -------------------------------------------------------------------------------

func _sala() -> void:
	var mitad := LADO * 0.5
	_bloque("Suelo", Transform3D(Basis.IDENTITY, Vector3(0, -0.5, 0)), Vector3(LADO + 2.0, 1, LADO + 2.0),
			Capas.ESCENARIO, -0.04)
	for lado: Array in [[Vector3(0, 1.5, mitad + 0.5), Vector3(LADO + 2.0, 3, 1)],
			[Vector3(0, 1.5, -mitad - 0.5), Vector3(LADO + 2.0, 3, 1)],
			[Vector3(mitad + 0.5, 1.5, 0), Vector3(1, 3, LADO)], [Vector3(-mitad - 0.5, 1.5, 0), Vector3(1, 3, LADO)]]:
		_bloque("Limite", Transform3D(Basis.IDENTITY, lado[0]), lado[1], Capas.LIMITES)
	var n := int(LADO / 2.0)
	for i in n:
		for j in n:
			var losa := KitDrazgo.crear(LOSAS[(i * 7 + j * 3) % LOSAS.size()])
			losa.position = Vector3(-mitad + 1.0 + i * 2.0, 0, -mitad + 1.0 + j * 2.0)
			losa.rotation_degrees.y = 90.0 * ((i + j * 2) % 4)
			add_child(losa, true)
	# Muros: altos al fondo y a la izquierda (no tapan nada), bajos del lado de la cámara.
	for k in 4:
		var c := -6.0 + k * 4.0
		_muro(&"muro_alto_4", Vector3(c, 0, -mitad - 0.5), 0.0)
		_muro(&"muro_alto_4", Vector3(-mitad - 0.5, 0, c), 90.0)
		_muro(&"muro_bajo_4", Vector3(c, 0, mitad + 0.5), 0.0)
		_muro(&"muro_bajo_4", Vector3(mitad + 0.5, 0, c), 90.0)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_brasero(Vector3(sx * BRASERO, 0, sz * BRASERO))


func _muro(id: StringName, donde: Vector3, giro: float) -> void:
	var pieza := KitDrazgo.crear(id)
	pieza.position = donde
	pieza.rotation_degrees.y = giro
	add_child(pieza, true)


func _bloque(nombre: String, donde: Transform3D, tam: Vector3, capa: int, hundir := 0.0) -> void:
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
		mi.material_override = KitDrazgo.material("drazgo_junta")
		cuerpo.add_child(mi)
	add_child(cuerpo, true)


## Brasero del kit con una luz y un ascua que pueden cambiar de color (naranja ↔ violeta) y llamear.
func _brasero(donde: Vector3) -> void:
	var pieza := KitDrazgo.crear(&"brasero")
	pieza.position = donde
	add_child(pieza, true)
	var punto := pieza.find_child("Fuego", true, false) as Node3D
	var luz := OmniLight3D.new()
	luz.light_color = NARANJA
	luz.light_energy = 1.6
	luz.omni_range = 5.5
	luz.shadow_enabled = true
	luz.position.y = 0.35
	punto.add_child(luz)
	var ascua := SphereMesh.new()
	ascua.radius = 0.2
	ascua.height = 0.18
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("3a1408")
	mat.emission_enabled = true
	mat.emission = NARANJA
	mat.emission_energy_multiplier = 2.0
	var mi := MeshInstance3D.new()
	mi.mesh = ascua
	mi.material_override = mat
	punto.add_child(mi)
	_braseros.append({&"luz": luz, &"material": mat, &"pos": donde})


## Todos los braseros a naranja o violeta, con un fundido de «segundos».
func _pintar_braseros(violeta: bool, segundos: float) -> void:
	_brasero_violeta = violeta
	var color := VIOLETA if violeta else NARANJA
	for b in _braseros:
		var luz: OmniLight3D = b[&"luz"]
		var mat: StandardMaterial3D = b[&"material"]
		if segundos <= 0.0:
			luz.light_color = color
			mat.emission = color
			continue
		var t := create_tween().set_parallel()
		t.tween_property(luz, "light_color", color, segundos)
		t.tween_property(mat, "emission", color, segundos)


## El brasero más cercano a la esquina «i» llamea (sube su luz) 0,5 s antes de que llegue el mago.
func _llamear(i: int, tras: float) -> void:
	var mejor: Dictionary = _braseros[0]
	var mejor_d := INF
	for b in _braseros:
		var d := (b[&"pos"] as Vector3).distance_to(_esquinas[i])
		if d < mejor_d:
			mejor_d = d
			mejor = b
	var luz: OmniLight3D = mejor[&"luz"]
	var t := create_tween()
	t.tween_interval(tras)
	t.tween_property(luz, "light_energy", 4.0, 0.15)
	t.tween_property(luz, "light_energy", 1.6, 0.6)


func _luces() -> void:
	_luna = SpotLight3D.new()
	_luna.light_color = Color(0.78, 0.85, 1.0)
	_luna.light_energy = 3.4
	_luna.spot_range = 28.0
	_luna.spot_attenuation = 0.0
	_luna.spot_angle = rad_to_deg(atan(7.0 / 14.0))
	_luna.spot_angle_attenuation = 1.6
	_luna.shadow_enabled = true
	_luna.light_volumetric_fog_energy = 0.0
	add_child(_luna)
	# Relleno frío desde arriba: el mago es negro y sobre las losas oscuras se perdía.
	var relleno := OmniLight3D.new()
	relleno.light_color = Color(0.7, 0.8, 1.0)
	relleno.light_energy = 1.4
	relleno.omni_range = 26.0
	relleno.position = Vector3(0, 6.0, 0)
	add_child(relleno)
