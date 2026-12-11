extends "res://pruebas/piloto/piloto.gd"
## Tarea error-puente: el caballero no se atasca al bajar del puente ni en la rampa de las ruinas.
## Con el cilindro de colisión de antes, el canto de su base se enganchaba en las aristas de la malla del terreno en
## pendiente (la bajada del puente, la rampa): giraba pero no avanzaba, o «flotaba» apoyado en una arista que la
## física daba por pared. Barrido: desde el tablero hacia cada orilla, por varios carriles y hacia varios puntos de
## llegada, andando, trotando y corriendo; y subiendo y bajando la rampa. Cada tirada falla si el caballero no avanza
## (< 0,05 m en 0,5 s con el stick pulsado), si flota (sin suelo > 0,6 s y a < 0,4 m de él) o si no llega a tiempo.
## En la batería, cada tirada va trotando o corriendo (por turnos). Para investigar (mejor con --fixed-fps 60): «-- --todo» hace
## cada tirada en los tres modos, «-- --modo=0|1|2» todas en uno y «-- --solo=este|oeste|rampa» solo esa parte.
## Ojo: con --fixed-fps, el vigilante de 240 s del piloto cuenta tiempo de juego; las tandas largas, por partes.

enum Modo { ANDAR, TROTAR, CORRER }
const NOMBRE_MODO := ["andando", "trotando", "corriendo"]

const CARRILES := [-1.0, -0.75, -0.5, -0.25, 0.0, 0.25, 0.5, 0.75, 1.0]  ## m del eje del puente al salir
const LLEGADAS := [0.0, 1.2]  ## m del eje del camino adonde se va (DESPUES m más allá del extremo)
const ANTES := 1.0  ## m antes del extremo del tablero desde donde sale (los atascos eran en el último metro y el primero)
const DESPUES := 2.5  ## m más allá del extremo adonde llega (ya en la bajada)
const CARRILES_RAMPA := [-1.6, 0.0, 1.6]
const ATASCO_DIST := 0.05
const ATASCO_T := 0.5
const FLOTAR_T := 0.6
const FLOTAR_ALTO := 0.4

var _modo := -1  ## -1: trotar y correr por turnos; 0-2: siempre ese; 3: los tres
var _solo := ""


func inicio() -> Vector3:
	return _en(MapaTutorial.PUENTE)


func _en(p: Vector2) -> Vector3:
	return Vector3(p.x, MapaTutorial.altura_pisable(p), p.y)


func guion() -> void:
	_modo = 3 if "--todo" in OS.get_cmdline_user_args() else -1
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--solo="):
			_solo = arg.trim_prefix("--solo=")
		elif arg.begins_with("--modo="):
			_modo = int(arg.trim_prefix("--modo="))
	print("  · motor de física: %s (%s)" % [ProjectSettings.get_setting("physics/3d/physics_engine"),
			PhysicsServer3D.get_class()])
	Controles.forzado = true
	var nivel := get_parent().get_node(^"Nivel") as NivelTutorial
	nivel.inicio.omitir()
	_apartar(nivel.combate.esqueleto)
	nivel.combate.process_mode = Node.PROCESS_MODE_DISABLED
	nivel.ruinas.process_mode = Node.PROCESS_MODE_DISABLED
	await _esperar(0.5)
	var malas: Array[String] = []
	var tiradas := 0
	var u := MapaTutorial.PUENTE_DIR.normalized()
	var medio := MapaTutorial.PUENTE_TAM.x * 0.5
	# Orillas: [extremo del tablero, hacia dónde sigue el camino]. Al este sigue recto; al oeste tuerce hacia el sur.
	var hacia_oeste := (MapaTutorial.HONDONADA[2] - MapaTutorial.HONDONADA[3]).normalized()
	var orillas := [["este", MapaTutorial.PUENTE + u * medio, u, u],
			["oeste", MapaTutorial.PUENTE - u * medio, -u, hacia_oeste]]
	var n := 0
	for orilla: Array in orillas:
		var extremo: Vector2 = orilla[1]
		var fuera: Vector2 = orilla[2]  # a lo largo del tablero, hacia la orilla
		var camino: Vector2 = orilla[3]
		if _solo != "" and _solo != orilla[0]:
			continue
		for c: float in CARRILES:
			for l: float in LLEGADAS:
				var desde := extremo - fuera * ANTES + fuera.orthogonal() * c
				var hasta := extremo + camino * DESPUES + camino.orthogonal() * l
				for m: int in _modos(n):
					var r := await _tirada(_en(desde), _en(hasta), m)
					tiradas += 1
					if r != "":
						malas.append("puente %s, carril %+.2f → %+.1f, %s: %s" % [orilla[0], c, l, NOMBRE_MODO[m], r])
						print("    · %s" % malas.back())
				n += 1
	# Rampa de las ruinas, subiendo y bajando.
	var a := MapaTutorial.HONDONADA[6]
	var b := MapaTutorial.HONDONADA[7]
	var eje := (b - a).normalized()
	for c: float in (CARRILES_RAMPA if _solo == "" or _solo == "rampa" else []):
		var abajo := a - eje * 0.5 + eje.orthogonal() * c
		var arriba := b - eje * 0.3 + eje.orthogonal() * c * 0.6
		for sentido: int in 2:
			var desde := abajo if sentido == 0 else arriba
			var hasta := arriba if sentido == 0 else abajo
			for m: int in _modos(n):
				var r := await _tirada(_en(desde), _en(hasta), m)
				tiradas += 1
				if r != "":
					malas.append("rampa %s, carril %+.1f, %s: %s" % ["subiendo" if sentido == 0 else "bajando", c,
							NOMBRE_MODO[m], r])
					print("    · %s" % malas.back())
			n += 1
	_comprobar(malas.is_empty(), "tutorial_puente: ni atascos ni flotar al bajar del puente ni en la rampa (%d tiradas)" % tiradas,
			"%d mal" % malas.size())
	_terminar()


## Lleva al caballero de «desde» a «hasta» con el stick hacia el destino. Devuelve "" si llegó bien o qué pasó.
func _tirada(desde: Vector3, hasta: Vector3, modo: int) -> String:
	_mover(Vector3.ZERO)
	Input.action_release(&"rodar")
	_colocar(desde)
	jugador.velocity = Vector3.ZERO
	await _esperar(0.15)
	if modo == Modo.CORRER:
		Input.action_press(&"rodar")  # mantener esquivar es correr (a los 0,25 s)
	var vel := 1.3 if modo == Modo.ANDAR else 2.6
	var limite := desde.distance_to(hasta) / vel * 1.6 + 1.0
	var historia: Array[Vector3] = []  # una posición por fotograma de física, los últimos ATASCO_T s
	var dt := get_physics_process_delta_time()
	var t := 0.0
	var t_aire := 0.0
	var res := ""
	while t < limite:
		var d := hasta - jugador.global_position
		d.y = 0.0
		if d.length() < 0.3:
			break
		_mover(d.normalized() * (0.5 if modo == Modo.ANDAR else 1.0))
		await get_tree().physics_frame
		t += dt
		var p := jugador.global_position
		historia.append(p)
		if historia.size() > roundi(ATASCO_T / dt):
			historia.pop_front()
			if Vector2(p.x - historia[0].x, p.z - historia[0].z).length() < ATASCO_DIST:
				res = "atascado %s" % _diagnostico()
				break
		var alto := p.y - MapaTutorial.altura_pisable(Vector2(p.x, p.z))
		t_aire = t_aire + dt if not jugador.is_on_floor() and alto < FLOTAR_ALTO else 0.0
		if t_aire > FLOTAR_T:
			res = "flotando %s" % _diagnostico()
			break
	if res == "" and t >= limite:
		res = "no llegó en %.1f s %s" % [limite, _diagnostico()]
	_mover(Vector3.ZERO)
	Input.action_release(&"rodar")
	await _esperar(0.05)
	return res


func _diagnostico() -> String:
	var p := jugador.global_position
	var choques: Array[String] = []
	for i in jugador.get_slide_collision_count():
		var c := jugador.get_slide_collision(i)
		var col := c.get_collider() as Node
		choques.append("%s n%s" % [col.name if col else "?", c.get_normal().snapped(Vector3.ONE * 0.01)])
	return "en (%.3f, %.3f, %.3f), %.3f sobre el suelo, suelo %s, pared %s, estado %d, vel %s, choques %s" % [
			p.x, p.y, p.z, p.y - MapaTutorial.altura_pisable(Vector2(p.x, p.z)), jugador.is_on_floor(),
			jugador.is_on_wall(), jugador.estado, jugador.velocity.snapped(Vector3.ONE * 0.01), choques]


## En qué modos se hace la tirada n.
func _modos(n: int) -> Array:
	if _modo == 3:
		return [Modo.ANDAR, Modo.TROTAR, Modo.CORRER]
	# Por turnos, trotando y corriendo: andar es lo más lento y, con el cilindro, nunca se atascó donde no lo hicieran
	# los otros dos (sigue en --todo y --modo=0).
	return [(Modo.TROTAR if n % 2 == 0 else Modo.CORRER) if _modo < 0 else _modo]
