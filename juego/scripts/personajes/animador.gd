class_name Animador
extends RefCounted
## Monta y conduce el AnimationTree de un personaje del muñeco articulado (caballero, esqueleto...).
## Es una clase de ayuda normal (RefCounted ≈ objeto Java con recolección por referencias), no un nodo.
##
## Capas, de abajo arriba:
##   1. locomoción: reposo ↔ caminar ↔ correr, mezcla continua según la velocidad real. Con «lateral»
##      (enemigo fijado), además, según la dirección relativa al frente: adelante, atrás o de lado (chassé)
##   2. guardia (opcional): el torso (brazos, escudo, espada, cabeza) toma la pose «guardia» y las piernas
##      siguen caminando; parado, la pose entera. Así se puede andar con el escudo en alto.
##   3. acción: un clip suelto (salto, voltereta, golpes, daño...) que tapa todo con un fundido corto

const FPS := 24.0

var accion := &""  ## clip de acción activo ("" = ninguno)
var t_anim := 0.0  ## posición del clip de acción, en segundos
var ritmo_accion := 1.0  ## 0 congela el clip (pose de vuelo, tendido en el suelo...)
var guardia_obj := 0.0  ## 0..1: cuánto se quiere la capa de guardia
## Punto de la mezcla de marcha: 0 = caminar, 1 = correr, 2 = esprintar (solo lectura).
var marcha: float:
	get: return _marcha

var _arbol: AnimationTree
var _nodo_accion: AnimationNodeTransition
var _vel_caminar: float
var _vel_correr: float
var _vel_esprintar := 0.0  ## carrera (botón de esquivar mantenido); 0 = no esprinta
var _con_esprintar := false
var _con_guardia: bool
var _mezcla := 0.0
var _mezcla_obj := 0.0
var _t_fundido_salida := 0.15
var _andar := 0.0
var _marcha := 0.0
var _guardia := 0.0
var _con_lateral: bool
var _dir := Vector2(0, 1)  ## dirección de la marcha relativa al frente (x = su derecha, y = adelante)


func _init(modelo: Node3D, clips_accion: Array[StringName], vel_caminar: float, vel_correr: float,
		con_guardia := false, con_lateral := false) -> void:
	_con_lateral = con_lateral
	_vel_caminar = vel_caminar
	_vel_correr = vel_correr
	_con_guardia = con_guardia
	var ap: AnimationPlayer = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	var bt := AnimationNodeBlendTree.new()

	# Locomoción. caminar (1 s) y correr (0,67 s) empiezan con la misma pierna: estirados a la misma
	# duración y sincronizados, se mezclan en cualquier proporción sin que los pies se crucen.
	bt.add_node(&"reposo", _clip(&"reposo", 2.0, true))
	var marcha := AnimationNodeBlendSpace1D.new()
	marcha.min_space = 0.0
	# Esprintar (tarea correr): un tercer punto más allá de correr, solo si el modelo trae el clip.
	_con_esprintar = ap.has_animation(&"esprintar")
	marcha.max_space = 2.0 if _con_esprintar else 1.0
	marcha.sync = true
	marcha.add_blend_point(_clip(&"caminar", 1.0, true), 0.0, -1, &"caminar")
	marcha.add_blend_point(_clip(&"correr", 1.0, true), 1.0, -1, &"correr")
	if _con_esprintar:
		marcha.add_blend_point(_clip(&"esprintar", 1.0, true), 2.0, -1, &"esprintar")
	var locomocion: AnimationRootNode = marcha
	if con_lateral:
		# Espacio 2D de direcciones: un rombo con la marcha normal delante, la marcha atrás detrás y los
		# chassés a los lados. Las diagonales mezclan dos vecinos. Todos duran 1 s y van sincronizados.
		var dir := AnimationNodeBlendSpace2D.new()
		dir.sync = true
		dir.add_blend_point(marcha, Vector2(0, 1), -1, &"adelante")
		dir.add_blend_point(_clip(&"caminar_atras", 1.0, true), Vector2(0, -1), -1, &"atras")
		dir.add_blend_point(_clip(&"paso_der", 1.0, true), Vector2(1, 0), -1, &"derecha")
		dir.add_blend_point(_clip(&"paso_izq", 1.0, true), Vector2(-1, 0), -1, &"izquierda")
		locomocion = dir
	bt.add_node(&"marcha", locomocion)
	bt.add_node(&"ritmo_marcha", AnimationNodeTimeScale.new())
	bt.add_node(&"andar", AnimationNodeBlend2.new())
	bt.connect_node(&"ritmo_marcha", 0, &"marcha")
	bt.connect_node(&"andar", 0, &"reposo")
	bt.connect_node(&"andar", 1, &"ritmo_marcha")
	var base := &"andar"

	if con_guardia:
		# Mezcla filtrada: solo las pistas del torso y lo que cuelga de él (menos la capa, que sigue
		# ondeando con la marcha) vienen de la guardia; piernas y raíz siguen en la locomoción.
		var alta := AnimationNodeBlend2.new()
		alta.filter_enabled = true
		var anim_g := ap.get_animation(&"guardia")
		for i in anim_g.get_track_count():
			var ruta := String(anim_g.track_get_path(i))
			if ruta.contains("/torso") and not ruta.contains("rig_capa"):
				alta.set_filter_path(anim_g.track_get_path(i), true)
		bt.add_node(&"guardia_alta", alta)
		bt.add_node(&"clip_guardia_alta", _clip(&"guardia", 1.0, true))
		bt.add_node(&"guardia_total", AnimationNodeBlend2.new())
		bt.add_node(&"clip_guardia_total", _clip(&"guardia", 1.0, true))
		bt.connect_node(&"guardia_alta", 0, &"andar")
		bt.connect_node(&"guardia_alta", 1, &"clip_guardia_alta")
		bt.connect_node(&"guardia_total", 0, &"guardia_alta")
		bt.connect_node(&"guardia_total", 1, &"clip_guardia_total")
		base = &"guardia_total"

	# Acciones: selector con fundido entre clips; cada clip pasa por un TimeSeek para poder entrar a
	# mitad (p. ej. el golpe 2 del combo empieza en su fotograma de preparación).
	_nodo_accion = AnimationNodeTransition.new()
	_nodo_accion.allow_transition_to_self = true
	bt.add_node(&"accion", _nodo_accion)
	for i in clips_accion.size():
		var nombre := clips_accion[i]
		_nodo_accion.add_input(nombre)
		var clip := AnimationNodeAnimation.new()
		clip.animation = nombre
		bt.add_node(&"clip_" + nombre, clip)
		bt.add_node(&"seek_" + nombre, AnimationNodeTimeSeek.new())
		bt.connect_node(&"seek_" + nombre, 0, &"clip_" + nombre)
		bt.connect_node(&"accion", i, &"seek_" + nombre)
	bt.add_node(&"ritmo_accion", AnimationNodeTimeScale.new())
	bt.add_node(&"mezcla", AnimationNodeBlend2.new())
	bt.connect_node(&"ritmo_accion", 0, &"accion")
	bt.connect_node(&"mezcla", 0, base)
	bt.connect_node(&"mezcla", 1, &"ritmo_accion")
	bt.connect_node(&"output", 0, &"mezcla")

	_arbol = AnimationTree.new()
	_arbol.name = "Arbol"
	ap.get_parent().add_child(_arbol)
	_arbol.anim_player = _arbol.get_path_to(ap)
	_arbol.tree_root = bt
	_arbol.active = true


func _clip(nombre: StringName, duracion: float, bucle: bool) -> AnimationNodeAnimation:
	var c := AnimationNodeAnimation.new()
	c.animation = nombre
	c.use_custom_timeline = true
	c.timeline_length = duracion
	c.stretch_time_scale = true
	c.loop_mode = Animation.LOOP_LINEAR if bucle else Animation.LOOP_NONE
	return c


## Reproduce un clip de acción desde un fotograma (24 fps) con un fundido de entrada en segundos.
func poner(clip: StringName, desde_fotograma: float, fundido: float) -> void:
	# Si no había ninguna acción visible, no hay nada de lo que fundir dentro del selector.
	_nodo_accion.xfade_time = fundido if _mezcla > 0.05 else 0.0
	_arbol.set(&"parameters/accion/transition_request", String(clip))
	accion = clip
	buscar(desde_fotograma)
	_mezcla_obj = 1.0


func buscar(fotograma: float) -> void:
	t_anim = fotograma / FPS
	ritmo_accion = 1.0
	_arbol.set(&"parameters/seek_" + accion + &"/seek_request", t_anim)


## Deja de mostrar la acción y vuelve a la locomoción (o a la guardia) con un fundido.
func soltar(fundido: float) -> void:
	_mezcla_obj = 0.0
	_t_fundido_salida = maxf(fundido, 0.001)
	accion = &""
	ritmo_accion = 1.0


func fotograma() -> float:
	return t_anim * FPS


## Si el personaje cambia de velocidad máxima (p. ej. por el equipo), la mezcla andar ↔ correr se reescala.
## vel_esprintar: velocidad de la carrera, a la que se ve «esprintar» del todo (0 = sin carrera).
func cambiar_velocidades(vel_caminar: float, vel_correr: float, vel_esprintar := 0.0) -> void:
	_vel_caminar = vel_caminar
	_vel_correr = vel_correr
	_vel_esprintar = vel_esprintar


## direccion: hacia dónde se mueve respecto a su frente (x = su derecha, y = adelante); solo cuenta con «lateral».
func actualizar(delta: float, velocidad: float, en_suelo: bool, direccion := Vector2(0, 1)) -> void:
	t_anim += delta * ritmo_accion
	var paso := delta / (0.07 if _mezcla_obj > _mezcla else _t_fundido_salida)
	_mezcla = move_toward(_mezcla, _mezcla_obj, paso)

	var v := velocidad if en_suelo else minf(velocidad, _vel_correr)
	_andar = lerpf(_andar, clampf(v / _vel_caminar, 0.0, 1.0), 1.0 - exp(-12.0 * delta))
	var marcha_obj := clampf((v - _vel_caminar) / (_vel_correr - _vel_caminar), 0.0, 1.0)
	if _con_esprintar and _vel_esprintar > _vel_correr + 0.05 and v > _vel_correr:
		marcha_obj += clampf((v - _vel_correr) / (_vel_esprintar - _vel_correr), 0.0, 1.0)
	_marcha = lerpf(_marcha, marcha_obj, 1.0 - exp(-8.0 * delta))
	# Zancada (m por ciclo de dos pasos): ciclos/s = velocidad / zancada.
	# Esprintando la zancada se alarga hasta 2,4 m: el ritmo sube, pero menos que la velocidad.
	var zancada := lerpf(1.0, 2.0, minf(_marcha, 1.0)) + 0.4 * maxf(_marcha - 1.0, 0.0)
	if _con_lateral:
		_dir = _dir.lerp(direccion.normalized() if direccion.length() > 0.1 else Vector2(0, 1),
				1.0 - exp(-10.0 * delta))
		# Hacia atrás la zancada es más corta (0,8 m andando); de lado, dos chassés de unos 0,35 m (0,7 m por
		# ciclo). A la carrera se alargan (1,5 y 1,4 m) para que el ritmo no se dispare: de lado y hacia atrás
		# se va tan rápido como de frente.
		zancada = lerpf(zancada, lerpf(0.8, 1.5, minf(_marcha, 1.0)), clampf(-_dir.y, 0.0, 1.0))
		zancada = lerpf(zancada, lerpf(0.7, 1.4, minf(_marcha, 1.0)), absf(_dir.x))
	var ritmo := clampf(v / zancada, 0.8, 2.8) if v > 0.05 else 1.0

	_arbol.set(&"parameters/andar/blend_amount", smoothstep(0.0, 1.0, _andar))
	if _con_lateral:
		_arbol.set(&"parameters/marcha/blend_position", _dir)
		_arbol.set(&"parameters/marcha/adelante/blend_position", _marcha)
	else:
		_arbol.set(&"parameters/marcha/blend_position", _marcha)
	_arbol.set(&"parameters/ritmo_marcha/scale", ritmo)
	_arbol.set(&"parameters/ritmo_accion/scale", ritmo_accion)
	_arbol.set(&"parameters/mezcla/blend_amount", smoothstep(0.0, 1.0, _mezcla))
	if _con_guardia:
		_guardia = move_toward(_guardia, guardia_obj, delta / 0.1)
		var g := smoothstep(0.0, 1.0, _guardia)
		_arbol.set(&"parameters/guardia_alta/blend_amount", g)
		# Parado, también las piernas adoptan la postura de guardia.
		_arbol.set(&"parameters/guardia_total/blend_amount", g * (1.0 - smoothstep(0.0, 1.0, _andar)))
