class_name Personaje
extends CharacterBody3D
## Base de todo lo que anda, pelea y se anima con el muñeco articulado: el caballero (Jugador) y los
## esqueletos (Enemigo → Esqueleto, Arquero). Reúne lo que antes estaba copiado en ambos:
##   - el modelo visual y su Animador;
##   - la orientación: «mirada» es hacia dónde QUIERE mirar (la lógica) y el modelo gira hacia ella suave;
##   - los empujes (retroceso al recibir o parar golpes) con frenada constante;
##   - utilidades de dirección (frente, hacia un punto, marcha relativa al frente).
##   - esperas ligadas al personaje (esperar()), seguras al reiniciar la escena.
##
## Jerarquía (en Java serían clases abstractas):
##   Personaje ─┬─ Jugador
##              └─ Enemigo ─┬─ Esqueleto
##                          └─ Arquero
## Cada subclase implementa el contrato «golpeable» (ver Golpe): recibir_golpe(golpe) -> StringName.

const FPS := Animador.FPS  ## las animaciones van a 24 fotogramas por segundo
const FRENADA_EMPUJE := 9.0  ## m/s² con que se apaga un empuje (salvo que se pida una duración)
const MARGEN_PANTALLA := 1.5  ## m: con este margen (cubre su sombra) todavía cuenta como a la vista

var anim: Animador
var mirada := 0.0  ## orientación objetivo (rad, eje Y)
var t_estado := 0.0  ## s en el estado actual (cada subclase tiene su propio enum de estados)
var vida := 3
var ritmo := ReglasActivacion.Ritmo.COMPLETO  ## lo pone RitmoPersonajes

var _empuje := Vector3.ZERO
var _frenada := FRENADA_EMPUJE
var _mapa: Node  ## el nivel activo (grupo «mapa»): sabe en qué zona cae cada punto

@onready var modelo: Node3D = $Modelo


func _enter_tree() -> void:
	add_to_group(&"personajes")


## ¿Se le puede animar a saltos fuera de pantalla y dejar quieto lejos? (RitmoPersonajes). Por defecto, no.
func puede_abaratarse() -> bool:
	return false


## ¿Cae dentro de lo que enseña la cámara, con su margen?
func en_pantalla() -> bool:
	var camara := get_viewport().get_camera_3d()
	if not camara:
		return true
	var p := global_position + Vector3.UP * 0.6
	for plano: Plane in camara.get_frustum():
		if plano.distance_to(p) > MARGEN_PANTALLA:
			return false
	return true


## La zona del nivel activo a la que pertenece un punto (&"" en un pasillo, fuera del escenario o sin nivel).
## El nivel (Nivel en la demo, NivelTutorial en el tutorial) se apunta al grupo «mapa» y responde zona_en(p).
func zona_en(p: Vector3) -> StringName:
	if not is_instance_valid(_mapa):
		_mapa = get_tree().get_first_node_in_group(&"mapa")
		if not _mapa:
			return &""
	return _mapa.call(&"zona_en", p) as StringName


## Gira el modelo hacia «mirada» con suavizado exponencial (rapidez: mayor = más brusco).
func _girar_modelo(delta: float, rapidez: float) -> void:
	modelo.rotation.y = lerp_angle(modelo.rotation.y, mirada, 1.0 - exp(-rapidez * delta))


## Mira hacia una dirección del suelo (de golpe; el modelo la seguirá suave). Ignora direcciones casi nulas.
func orientar(dir: Vector3) -> void:
	if Vector2(dir.x, dir.z).length() > 0.01:
		mirada = atan2(dir.x, dir.z)


## Gira «mirada» hacia una dirección a una rapidez dada (suavizado, para corregir la puntería).
func girar_hacia(dir: Vector3, rapidez: float, delta: float) -> void:
	if dir.length() > 0.01:
		mirada = lerp_angle(mirada, atan2(dir.x, dir.z), clampf(rapidez * delta, 0.0, 1.0))


## Hacia dónde mira de verdad el modelo ahora mismo (no hacia dónde quiere mirar).
func frente_visual() -> Vector3:
	return Vector3(sin(modelo.rotation.y), 0.0, cos(modelo.rotation.y))


## Dirección horizontal (normalizada) desde el personaje hacia un punto; si está encima, su frente.
func direccion_hacia(p: Vector3) -> Vector3:
	var d := (p - global_position) * Vector3(1, 0, 1)
	return d.normalized() if d.length() > 0.01 else frente_visual()


## ¿Cubre su frente el punto «p» dentro de ±«grados»? (lo usan los escudos)
func cubre(p: Vector3, grados: float) -> bool:
	return direccion_hacia(p).dot(frente_visual()) >= cos(deg_to_rad(grados))


## Hacia dónde se mueve respecto a su frente (x = su derecha, y = adelante), para la marcha en todas direcciones.
func _direccion_local() -> Vector2:
	var hv := Vector3(velocity.x, 0.0, velocity.z)
	if hv.length() < 0.1:
		return Vector2(0, 1)
	var f := frente_visual()
	return Vector2(hv.dot(f.cross(Vector3.UP)), hv.dot(f)).normalized()


## Empuje que recorre «metros» frenando de forma constante. Sin duración: frenada estándar, v0 = √(2·a·d).
## Con duración t: v0 = 2·d/t y a = v0/t (misma distancia, salida más suave y más larga).
func empujar(dir: Vector3, metros: float, duracion := 0.0) -> void:
	metros = maxf(metros, 0.0)
	if duracion > 0.0:
		var v0 := 2.0 * metros / duracion
		_empuje = dir * v0
		_frenada = v0 / duracion
	else:
		_frenada = FRENADA_EMPUJE
		_empuje = dir * sqrt(2.0 * FRENADA_EMPUJE * metros)


## Empuje directo a una velocidad (m/s) con la frenada estándar.
func empujar_a(velocidad: Vector3) -> void:
	_frenada = FRENADA_EMPUJE
	_empuje = velocidad


## El empuje manda sobre el movimiento horizontal y se va apagando.
func _aplicar_empuje(delta: float) -> void:
	velocity.x = _empuje.x
	velocity.z = _empuje.z
	_empuje = _empuje.move_toward(Vector3.ZERO, _frenada * delta)


## move_and_slide() con salida de un fallo de Godot Physics: rozando a la vez el suelo y el canto de una caja (el
## túmulo de un memorial), la cápsula puede quedar en un punto del que no la deja moverse en ninguna dirección, ni al
## saltar. Si quería moverse, no se ha movido nada y tampoco puede subir, se la levanta unos milímetros.
func mover_sin_atascarse() -> void:
	var antes := global_position
	var queria := velocity.y > 0.0 or Vector2(velocity.x, velocity.z).length_squared() > 0.01
	move_and_slide()
	# (distancia y no is_equal_approx: su margen crece con las coordenadas y a 200 m ya son 2 mm)
	if not queria or global_position.distance_squared_to(antes) > 1e-10:
		return
	var subida := KinematicCollision3D.new()
	if test_move(global_transform, Vector3.UP * 0.01, subida) and subida.get_travel().length_squared() < 1e-10:
		global_position.y += 0.003


## Espera de «segundos» ligada a este personaje: úsala con await en vez de get_tree().create_timer().
## Se congela con la pausa, como el resto del personaje (el temporizador del árbol seguía corriendo con el
## menú abierto: un esqueleto muerto se rearmaba durante la pausa). Y si el personaje desaparece mientras
## espera (al reiniciar la escena), la espera desaparece con él.
func esperar(segundos: float) -> Signal:
	var t := create_tween()
	t.tween_interval(segundos)
	return t.finished


## ¿Puede dar un paso (medio metro) en esa dirección? Sin salir de «zona» (&"" = de ninguna), con suelo delante y
## sin pared. Para los que pasean (Aldeano, Deambulante).
func paso_libre(dir: Vector3, zona: StringName) -> bool:
	var delante := global_position + dir * 0.5
	if zona != &"" and zona_en(delante) != zona:
		return false
	var espacio := get_world_3d().direct_space_state
	var alto := global_position + Vector3.UP * 0.4
	var pared := PhysicsRayQueryParameters3D.create(alto, alto + dir * 0.55, Capas.ANDAR)
	if not espacio.intersect_ray(pared).is_empty():
		return false
	var abajo := delante + Vector3.UP * 0.3
	var suelo := PhysicsRayQueryParameters3D.create(abajo, abajo + Vector3.DOWN * 0.8, Capas.ESCENARIO)
	return not espacio.intersect_ray(suelo).is_empty()


## Un punto al azar a entre 0,4 m y «radio» de «centro» que caiga en «zona» (si no lo encuentra, «centro»).
func punto_de_paseo(centro: Vector3, radio: float, zona: StringName) -> Vector3:
	for _i in 6:
		var a := randf() * TAU
		var p := centro + Vector3(cos(a), 0, sin(a)) * randf_range(0.4, radio)
		if zona == &"" or zona_en(p) == zona:
			return p
	return centro


## Velocidad horizontal hacia «v» con una aceleración corta (8 m/s²), más el empuje de los golpes.
func andar(v: Vector3, delta: float) -> void:
	var hv := Vector3(velocity.x, 0, velocity.z).move_toward(v, 8.0 * delta) + _empuje
	_empuje = _empuje.move_toward(Vector3.ZERO, _frenada * delta)
	velocity.x = hv.x
	velocity.z = hv.z
