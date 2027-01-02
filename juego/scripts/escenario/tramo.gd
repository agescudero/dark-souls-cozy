class_name Tramo
extends Node3D
## Un tramo del mundo continuo (tarea t2-mundo-continuo; norma en docs/arquitectura.md, «Mundo continuo»): datos puros
## (Mapa…) más el constructor que los convierte en nodos, colgado de su desplazamiento. Es la clase base: cada tramo
## sobrescribe lo que necesita (como los métodos abstractos de Java) y no nombra a ningún otro tramo; lo de los vecinos
## (qué es pisable, a qué altura, de quién es cada celda) se lo pregunta al nivel que lo compone (NivelPorTramos).
##
## Todos los «p» de estos métodos son coordenadas LOCALES del tramo (x, z); «mundo = local + desplazamiento».

## Quien compone los tramos (lo pone NivelPorTramos.agregar_tramo).
var nivel: NivelPorTramos
## Dónde quedó cada pieza esparcida, por tipo, en locales (para las pruebas: sin ventana el MultiMesh no se lee).
var esparcido := {}
## Dónde hay un árbol con copa, en locales (para las pruebas).
var copas := PackedVector2Array()
## El suelo de este tramo: rejilla, malla y límites.
var terreno: ConstructorTerreno

var rng := RandomNumberGenerator.new()
var _cocido: TerrenoHorneado


## Lo horneado de este tramo. Si no lo hay, uno vacío que los constructores van llenando al calcular.
func cocido() -> TerrenoHorneado:
	if _cocido == null:
		_cocido = nivel.horneado_de(self) if nivel else null
		if _cocido == null:
			_cocido = TerrenoHorneado.new()
	return _cocido


## El desplazamiento en el plano (la posición del nodo).
func desplazamiento() -> Vector2:
	return Vector2(position.x, position.z)


# --- Contrato de datos ------------------------------------------------------------------------------

## El dibujo del tramo. Alrededor lleva «margen()» m de bosque de fondo.
func mapa() -> Rect2:
	return Rect2()


func margen() -> float:
	return 15.0


## Distancia con signo a lo transitable: > 0 dentro, < 0 fuera (≈ metros al borde).
func transitable(_p: Vector2) -> float:
	return -INF


## Altura del terreno (respecto a la del nodo).
func altura(_p: Vector2) -> float:
	return 0.0


## Altura de lo que se pisa (puentes y demás, encima del terreno).
func altura_pisable(p: Vector2) -> float:
	return altura(p)


## Altura más allá de lo pisable y su holgura (el bosque de fondo): por defecto, a ras del nodo.
func altura_fondo(p: Vector2) -> float:
	return altura(p) if mapa().grow(NivelPorTramos.HOLGURA_MAPA).has_point(p) else 0.0


## La caja que encierra el hueco del tramo (vacía si no tiene).
func caja_hueco() -> Rect2:
	return Rect2()


## Distancia con signo a un hueco sin suelo (un foso): > 0 dentro. Ahí no hay terreno ni límites.
func hueco(_p: Vector2) -> float:
	return -INF


## La caja que encierra el paso por el que el terreno no levanta su pared invisible (vacía si no hay): una vista arcana
## (`ConjuntoArcano`) cruza el borde de lo pisable por ahí, con sus propios límites. Ver `paso_limites()`.
func caja_paso() -> Rect2:
	return Rect2()


## ¿Está este punto (local) en un paso? Los trozos de la pared invisible del terreno que caen ahí no se levantan; el terreno
## y su colisión no cambian (a diferencia del `hueco`).
func paso_limites(_p: Vector2) -> bool:
	return false


## ¿Deja esta parte de su dibujo (las celdas de suelo y su bosque) a otro tramo? Solo vale frente a otro que la tenga en
## el suyo; si ninguno la tiene, sigue siendo de quien le toque por margen.
func cede(_p: Vector2) -> bool:
	return false


## ¿Vale este sitio como «último suelo seguro» al que volver tras caerse?
func suelo_seguro(_p: Vector2) -> bool:
	return true


## Por debajo de qué altura se rescata a quien ha caído (agua, vacío) en este punto (local).
func cota_rescate(_p: Vector2) -> float:
	return -6.0


## Rombos que quita caer a un vacío de este tramo (se cobran al reaparecer en el borde; ver Jugador._reaparecer).
func dano_caida() -> int:
	return 0


## La zona de enemigos de un punto (&"" fuera de ellas).
func zona_en(_p: Vector2) -> StringName:
	return &""


## Qué se pisa (sonido de los pasos).
func suelo_en(_p: Vector2) -> StringName:
	return &"tierra"


# --- Aspecto del suelo -------------------------------------------------------------------------------

## Lo que el sombreador del suelo pinta además del camino: x = losas, y = barro (0..1).
func color_suelo(_p: Vector2) -> Vector2:
	return Vector2.ZERO


## El material del terreno (arte/shaders/suelo_tutorial.gdshader, que trabaja en coordenadas del mundo).
func material_suelo() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://arte/shaders/suelo_tutorial.gdshader")
	m.set_shader_parameter(&"ruido", load("res://arte/texturas/ruido.png"))
	return m


# --- Bosque -------------------------------------------------------------------------------------------

## Árboles que se plantan siempre, sin copa.
func arboles_fijos() -> PackedVector2Array:
	return PackedVector2Array()


## ¿Puede el reparto poner un árbol aquí? (agua, objetos, vistas libres…). Forma parte de la secuencia al azar: cambiarlo
## reordena el bosque entero.
func admite_arbol(_p: Vector2) -> bool:
	return true


## Criba de después del reparto (no lo reordena): ¿estorba aquí un árbol ya repartido?
func estorba_arbol(_p: Vector2) -> bool:
	return false


## Árboles con copa que se plantan siempre (un seto a propósito), antes del reparto al azar.
func arboles_forzados() -> PackedVector2Array:
	return PackedVector2Array()


func arbol_muerto(_p: Vector2) -> bool:
	return false


## Cuánto se inclina el árbol que hay en «p»: hacia dónde (x, z) y, de largo, cuántos radianes.
func inclinacion_arbol(_p: Vector2) -> Vector2:
	return Vector2.ZERO


# --- Esparcido ------------------------------------------------------------------------------------------

## Cajas con colisión junto a las que no se esparce nada: [nombre, centro, tamaño, giro Y en grados, colisión].
func objetos_solidos() -> Array:
	return []


## Hasta cuántos metros fuera de lo pisable se esparce (más allá no se mira siquiera).
func esparcido_hasta() -> float:
	return INF


## ¿Puede haber aquí piedrecitas, hojas o matas? «en_hueco»: es un hueco donde nace hierba.
func admite_esparcido(_p: Vector2, _en_hueco: bool) -> bool:
	return true


## ¿Hay aquí un hueco del que brota hierba (una losa que falta)?
func hueco_con_hierba(_p: Vector2) -> bool:
	return false


# --- Montaje (tarea carga-por-proximidad) ----------------------------------------------------------------

## Con todos sus pasos dados.
signal terminado
var montado := false
## Lo pone NivelPorTramos antes de que el tramo entre en el árbol: no se monta solo, lo monta el nivel cuando toque.
var aplazado := false
var _pendientes: Array[Callable] = []
var _empezado := false


func _ready() -> void:
	if not aplazado:
		montar()


## La construcción, como lista ordenada de pasos: cada subclase da la suya. Cada paso cuelga lo que crea (nada queda
## suelto entre uno y otro) y se da una sola vez. Un paso puede devolver otra lista de pasos, que se dan a continuación
## (así se parte un constructor largo sin cambiar el orden en que crea las cosas).
func pasos() -> Array[Callable]:
	return []


## Lo que conviene leer en segundo plano antes de montarlo (escenas y modelos). Si falta algo, se lee al usarlo.
func recursos() -> PackedStringArray:
	return PackedStringArray()


## Da el siguiente paso. Devuelve true cuando el tramo está entero.
func avanzar_montaje() -> bool:
	if montado:
		return true
	if not _empezado:
		_empezado = true
		_pendientes = pasos()
	if not _pendientes.is_empty():
		var mas: Variant = (_pendientes.pop_front() as Callable).call()
		if mas is Array:  # un paso largo devuelve los suyos, que van antes que los demás
			var delante: Array[Callable] = []
			delante.assign(mas)
			_pendientes = delante + _pendientes
	if _pendientes.is_empty():
		montado = true
		terminado.emit()
	return montado


## Todos los pasos que queden, de una vez.
func montar() -> void:
	while not avanzar_montaje():
		pass


# --- Construcción (pasos comunes) -----------------------------------------------------------------------

func construir_suelo() -> void:
	for p in pasos_suelo():
		p.call()


## El suelo, como pasos del montaje: con lo horneado, cada nodo aparte; sin ello, se calcula en uno.
func pasos_suelo() -> Array[Callable]:
	terreno = ConstructorTerreno.new(self)
	if cocido().completo:
		return terreno.pasos_de_lectura(cocido())
	terreno.construir()
	return []


func construir_bosque() -> void:
	ConstructorBosque.new(self).construir()


func pasos_esparcido() -> Array[Callable]:
	var e := Esparcido.new(self)
	add_child(e)
	esparcido = e.posiciones
	return e.pasos()


# --- Utilidades para construir ----------------------------------------------------------------------------

## Punto local (x, z) con su altura, ya compuesta con la de los vecinos.
func altura_mundo(p: Vector2) -> float:
	return nivel.altura(p + desplazamiento()) - position.y


func cuerpo_estatico(nombre: String, forma: Shape3D, t: Transform3D) -> StaticBody3D:
	var cuerpo := StaticBody3D.new()
	cuerpo.name = nombre
	cuerpo.collision_layer = Capas.ESCENARIO
	cuerpo.collision_mask = 0
	var col := CollisionShape3D.new()
	col.shape = forma
	col.transform = t
	cuerpo.add_child(col)
	add_child(cuerpo)
	return cuerpo


## ¿Hay ahora algo del tramo que no permite dormir ni despertar tramos? (La panorámica los oculta ella.)
func bloquea_activacion() -> bool:
	return false
