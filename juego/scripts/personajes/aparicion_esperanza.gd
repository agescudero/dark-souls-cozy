class_name AparicionEsperanza
extends Node3D
## Componente de un enemigo que ha ganado el sorteo de esperanza (tarea esperanza-enemigos): espera a que el cuerpo pare
## (≥ ESPERA_MIN s después del golpe, como mucho ESPERA_MAX), busca dónde pisar y suelta la llamita. Cuelga del padre del
## enemigo, nunca del enemigo: el enemigo se hunde, cae al vacío o revive.
##
## Dónde sale: bajo el cuerpo si ahí hay suelo (también encima de un pilar). Si no (foso, vacío, filo), en el punto
## pisable más cercano: con suelo debajo, a ≥ MARGEN_BORDE del borde y no vetado por suelo_seguro() del nivel. Si no hay
## ninguno, en el último punto en que el enemigo tuvo suelo bajo su centro.
##
## El suelo se mira con rayos, no con is_on_floor(): la cápsula puede apoyarse de canto con el centro ya sobre el vacío.

const ESPERA_MIN := 0.8  ## s tras la muerte antes de que pueda salir (que se vea que cae del cuerpo, no del golpe)
const ESPERA_MAX := 2.5  ## s a los que sale aunque el cuerpo no pare
const MARGEN_BORDE := 0.3  ## m mínimos al borde al recolocar
const RADIO_BUSQUEDA := 8.0  ## m a la redonda en que se busca un punto pisable
const PASO_BUSQUEDA := 0.25  ## m entre un anillo de la búsqueda y el siguiente
const SIN_SUELO := Vector3.INF
const _ARRIBA := 1.2  ## m por encima del punto de referencia desde los que baja el rayo
const _ABAJO := 3.0  ## m que baja el rayo: más hondo no es suelo
const _SALTO_MAX := 0.5  ## m de diferencia de altura con la muestra del borde para seguir contando como suelo

var _cuerpo: Enemigo
var _valor := 1
var _padre: Node
var _ultimo_suelo := SIN_SUELO
var _pos := Vector3.ZERO  ## última posición del cuerpo muerto (revivido, el cuerpo vuelve a su puesto)
var _t := 0.0
var _soltada := false


## Empieza a esperar la llamita de «e» (que acaba de morir): vale «valor» de esperanza.
static func iniciar(e: Enemigo, valor: int) -> AparicionEsperanza:
	var a := AparicionEsperanza.new()
	a.name = "AparicionEsperanza"
	a._cuerpo = e
	a._valor = valor
	a._padre = e.get_parent()
	a._pos = e.global_position
	a._ultimo_suelo = e.ultimo_suelo
	e.get_parent().add_child(a)
	return a


func _physics_process(delta: float) -> void:
	if _soltada:
		return
	_t += delta
	var vivo_otra_vez := not is_instance_valid(_cuerpo) or _cuerpo.estado != Enemigo.Estado.MUERTO
	if not vivo_otra_vez:
		_pos = _cuerpo.global_position
		if _pos.y > -6.0:  # sigue anotando el último suelo bajo su centro (resbala, cae, rueda)
			var s := suelo_bajo(get_world_3d(), _pos, _ultimo_suelo.y if _ultimo_suelo.is_finite() else _pos.y)
			if s.is_finite() and not _vetado(_nivel(), s):
				_ultimo_suelo = s
	if _t >= ESPERA_MAX or (_t >= ESPERA_MIN and (vivo_otra_vez or _cuerpo_parado())):
		_soltar()


func _cuerpo_parado() -> bool:
	return _cuerpo.global_position.y < -6.0 or _cuerpo.ha_parado()


func _soltar() -> void:
	_soltada = true
	var donde := punto_de_aparicion(get_world_3d(), _pos, _ultimo_suelo, _nivel())
	var padre3d := _padre as Node3D
	var local := padre3d.to_local(donde) if padre3d else donde
	var jefe := _valor > 1
	var l := LlamaEsperanza.soltar(_padre, local, _valor,
			LlamaEsperanza.ALCANCE_GRANDE if jefe else 3.2, LlamaEsperanza.ENERGIA_GRANDE if jefe else 0.9)
	l.set_meta(ReinicioMundo.META_SUELTA, true)  # el reinicio del mundo la borra si no se recoge
	if jefe:
		l.escala_base = LlamaEsperanza.ESCALA_GRANDE
	queue_free()


func _nivel() -> Node:
	return get_tree().get_first_node_in_group(&"nivel")


# --- Búsqueda del punto pisable (estática: la comprueba el guion con la geometría real) ------------------------------

## Dónde pone la llamita un cuerpo que ha caído en «cuerpo» (último suelo conocido: «ultimo»; «nivel» puede vetar sitios
## con suelo_seguro()).
static func punto_de_aparicion(mundo: World3D, cuerpo: Vector3, ultimo: Vector3, nivel: Node) -> Vector3:
	var cayo := cuerpo.y < -6.0
	var ref_y := ultimo.y if ultimo.is_finite() else cuerpo.y
	if not cayo and es_pisable(mundo, cuerpo, ref_y, nivel):
		return suelo_bajo(mundo, cuerpo, ref_y)
	return _buscar_pisable(mundo, cuerpo, ref_y, ultimo, nivel)


## El punto del suelo bajo «p» (el rayo sale de «ref_y» + _ARRIBA), o SIN_SUELO.
static func suelo_bajo(mundo: World3D, p: Vector3, ref_y: float) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, ref_y + _ARRIBA, p.z),
			Vector3(p.x, ref_y + _ARRIBA - _ABAJO, p.z), Capas.ESCENARIO)
	var r := mundo.direct_space_state.intersect_ray(q)
	return r["position"] as Vector3 if not r.is_empty() else SIN_SUELO


## ¿Se puede pisar «p»? Suelo bajo él, suelo alrededor a MARGEN_BORDE (sin saltos de altura) y no vetado por el nivel.
static func es_pisable(mundo: World3D, p: Vector3, ref_y: float, nivel: Node) -> bool:
	var centro := suelo_bajo(mundo, p, ref_y)
	if not centro.is_finite() or _vetado(nivel, centro):
		return false
	for i in 8:
		var a := TAU * i / 8.0
		var m := suelo_bajo(mundo, p + Vector3(cos(a), 0.0, sin(a)) * MARGEN_BORDE, ref_y)
		if not m.is_finite() or absf(m.y - centro.y) > _SALTO_MAX:
			return false
	return true


static func _buscar_pisable(mundo: World3D, cuerpo: Vector3, ref_y: float, ultimo: Vector3, nivel: Node) -> Vector3:
	var mejor := SIN_SUELO
	var radio := 0.0
	while radio <= RADIO_BUSQUEDA:
		var n := 1 if radio == 0.0 else maxi(8, int(TAU * radio / 0.5))
		var mejor_d := INF
		for i in n:
			var a := TAU * i / n
			var p := cuerpo + Vector3(cos(a), 0.0, sin(a)) * radio
			if es_pisable(mundo, p, ref_y, nivel):
				var c := suelo_bajo(mundo, p, ref_y)
				var d := Vector2(c.x - cuerpo.x, c.z - cuerpo.z).length()
				if d < mejor_d:
					mejor_d = d
					mejor = c
		if mejor.is_finite():
			return mejor
		radio += PASO_BUSQUEDA
	return ultimo if ultimo.is_finite() else cuerpo


static func _vetado(nivel: Node, p: Vector3) -> bool:
	return nivel != null and nivel.has_method(&"suelo_seguro") and not nivel.call(&"suelo_seguro", p)
