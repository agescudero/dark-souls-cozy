class_name Animador
extends RefCounted
## Monta y conduce el AnimationTree de un personaje del muñeco articulado (caballero, esqueleto...).
## Es una clase de ayuda normal (RefCounted ≈ objeto Java con recolección por referencias), no un nodo.
##
## Capas, de abajo arriba:
##   1. locomoción: reposo ↔ caminar ↔ correr, mezcla continua según la velocidad real. Con «lateral»
##      (enemigo fijado), además, según la dirección relativa al frente: adelante, atrás o de lado (chassé)
##   1b. marcha libre (opcional, armas guardadas): la misma locomoción con los brazos sueltos, mezclada con la
##      armada en FUNDIDO_LIBRE s según libre_obj
##   2. guardia (opcional): el torso (brazos, escudo, espada, cabeza) toma la pose «guardia» y las piernas
##      siguen caminando; parado, la pose entera. Así se puede andar con el escudo en alto.
##   2b. brazos (opcional): sacar o guardar las armas, solo hombros y manos (se anda mientras)
##   3. acción: un clip suelto (salto, voltereta, golpes, daño...) que tapa todo con un fundido corto

const FPS := 24.0

## Un pie apoya en la marcha (tarea pasos). fuerte: false en la junta del chassé (la pierna que se arrima). Solo si
## con_pisadas; no suena durante las acciones, en el aire ni con la marcha casi parada.
signal pisada(fuerte: bool)

## Fases de apoyo del ciclo de marcha (0..1; todos los clips de marcha se estiran a 1 s y van sincronizados), medidas
## en animaciones_v3.py: de frente y hacia atrás, la pose «a» (fotograma 1) y la «b» (a mitad de ciclo).
const APOYOS_FRENTE: Array[float] = [0.0, 0.5]
## Chassé (paso_der / paso_izq, 24 fotogramas): la pierna de delante se planta en la pose «abre» (5 y 17: fuertes) y la
## otra se junta en «junto» (1 y 13: suaves).
const APOYOS_LADO: Array[float] = [0.0, 1.0 / 6.0, 0.5, 2.0 / 3.0]
const APOYOS_LADO_FUERTES: Array[float] = [1.0 / 6.0, 2.0 / 3.0]
const DESFASE_PISADA := 0.0  ## fase que se suma a los apoyos si el contacto visual cae algo después de la clave
const UMBRAL_PISADA := 0.5  ## peso visible de la marcha a partir del cual suenan las pisadas
const T_SUBIR_GUARDIA := 0.1  ## s que tarda en alzarse la capa de guardia (y en bajar, salvo t_bajar_guardia)
var con_pisadas := false  ## emite «pisada» (solo el caballero; los demás no pagan la consulta)
var _fase := -1.0  ## fase de la marcha en el paso anterior (-1: sin lectura)

var accion := &""  ## clip de acción activo ("" = ninguno)
var t_anim := 0.0  ## posición del clip de acción, en segundos
var ritmo_accion := 1.0  ## 0 congela el clip (pose de vuelo, tendido en el suelo...)
var guardia_obj := 0.0  ## 0..1: cuánto se quiere la capa de guardia
## s que tarda la capa de guardia en bajar del todo (subir tarda siempre T_SUBIR_GUARDIA). El caballero la pone a
## su bajada_guardia mientras el escudo baja despacio (tarea parry-esqueleto); los demás, la de siempre.
var t_bajar_guardia := T_SUBIR_GUARDIA
## Punto de la mezcla de marcha: 0 = caminar, 1 = correr, 2 = esprintar (solo lectura).
var marcha: float:
	get: return _marcha

## Metros que avanza un ciclo (dos pasos) del clip caminar y del clip correr: con otros, los pies patinan. Los del muñeco
## de siempre; los Rumes dan pasos más cortos.
var zancadas := Vector2(1.0, 2.0)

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
const CLIPS_BRAZOS: Array[StringName] = [&"sacar", &"guardar"]
var brazos := &""  ## clip de la capa de brazos activo ("" = ninguno; ver poner_brazos)
const FUNDIDO_LIBRE := 0.2  ## s del fundido entre la marcha armada y la libre
var libre_obj := 0.0  ## 0..1: cuánto se quiere la marcha libre (brazos sueltos: armas guardadas)
var _libre := 0.0
var _con_libre := false
var _con_brazos := false
var _nodo_brazos: AnimationNodeTransition
var _brazos := 0.0
var _brazos_obj := 0.0
## Animar a saltos (vecinos fuera de pantalla): segundos entre pasos del árbol; 0 = en cada fotograma. Las capas, las
## peticiones y t_anim (lo que lee la lógica) siguen al día en cada «actualizar».
var intervalo := 0.0: set = _poner_intervalo
var _sin_avanzar := 0.0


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

	# Marcha libre (tarea guardar-armas): con las armas guardadas, los brazos sueltos. Misma mezcla que la armada (sin
	# rombo lateral: fijar saca las armas), mismas duraciones y la misma pierna delante; las dos siguen sonando a la vez
	# (sync) para que el fundido entre ellas no cruce los pies. Solo si el modelo trae los clips «_libre».
	_con_libre = _con_esprintar and ap.has_animation(&"reposo_libre") and ap.has_animation(&"caminar_libre") \
			and ap.has_animation(&"correr_libre") and ap.has_animation(&"esprintar_libre")
	if _con_libre:
		bt.add_node(&"reposo_libre", _clip(&"reposo_libre", 2.0, true))
		var marcha_l := AnimationNodeBlendSpace1D.new()
		marcha_l.min_space = 0.0
		marcha_l.max_space = 2.0
		marcha_l.sync = true
		marcha_l.add_blend_point(_clip(&"caminar_libre", 1.0, true), 0.0, -1, &"caminar")
		marcha_l.add_blend_point(_clip(&"correr_libre", 1.0, true), 1.0, -1, &"correr")
		marcha_l.add_blend_point(_clip(&"esprintar_libre", 1.0, true), 2.0, -1, &"esprintar")
		bt.add_node(&"marcha_libre", marcha_l)
		bt.add_node(&"ritmo_libre", AnimationNodeTimeScale.new())
		bt.add_node(&"andar_libre", AnimationNodeBlend2.new())
		bt.connect_node(&"ritmo_libre", 0, &"marcha_libre")
		bt.connect_node(&"andar_libre", 0, &"reposo_libre")
		bt.connect_node(&"andar_libre", 1, &"ritmo_libre")
		var libre := AnimationNodeBlend2.new()
		libre.sync = true
		bt.add_node(&"libre", libre)
		bt.connect_node(&"libre", 0, &"andar")
		bt.connect_node(&"libre", 1, &"andar_libre")
		base = &"libre"

	if con_guardia:
		# Mezcla filtrada: solo las pistas del torso y lo que cuelga de él (menos la capa, que sigue
		# ondeando con la marcha) vienen de la guardia; piernas y raíz siguen en la locomoción.
		var alta := AnimationNodeBlend2.new()
		alta.filter_enabled = true
		var anim_g := ap.get_animation(&"guardia")
		for i in anim_g.get_track_count():
			var ruta := Piezas.ruta_por_partes(modelo, anim_g.track_get_path(i))
			if ruta.contains("/torso") and not ruta.contains("rig_capa"):
				alta.set_filter_path(anim_g.track_get_path(i), true)
		bt.add_node(&"guardia_alta", alta)
		bt.add_node(&"clip_guardia_alta", _clip(&"guardia", 1.0, true))
		bt.add_node(&"guardia_total", AnimationNodeBlend2.new())
		bt.add_node(&"clip_guardia_total", _clip(&"guardia", 1.0, true))
		bt.connect_node(&"guardia_alta", 0, base)
		bt.connect_node(&"guardia_alta", 1, &"clip_guardia_alta")
		bt.connect_node(&"guardia_total", 0, &"guardia_alta")
		bt.connect_node(&"guardia_total", 1, &"clip_guardia_total")
		base = &"guardia_total"

	# Brazos (tarea guardar-armas): sacar y guardar las armas solo con los brazos (hombros, manos y lo que cuelga de
	# ellas): piernas, torso y capa siguen con la marcha, así se puede andar mientras. Solo si el modelo trae los clips.
	_con_brazos = ap.has_animation(&"sacar") and ap.has_animation(&"guardar")
	if _con_brazos:
		var capa_brazos := AnimationNodeBlend2.new()
		capa_brazos.filter_enabled = true
		_nodo_brazos = AnimationNodeTransition.new()
		_nodo_brazos.allow_transition_to_self = true
		bt.add_node(&"brazos_clip", _nodo_brazos)
		for i in CLIPS_BRAZOS.size():
			var nombre := CLIPS_BRAZOS[i]
			var anim_b := ap.get_animation(nombre)
			for t in anim_b.get_track_count():
				if Piezas.ruta_por_partes(modelo, anim_b.track_get_path(t)).contains("hombro_"):
					capa_brazos.set_filter_path(anim_b.track_get_path(t), true)
			_nodo_brazos.add_input(nombre)
			var clip := AnimationNodeAnimation.new()
			clip.animation = nombre
			bt.add_node(&"clip_" + nombre, clip)
			bt.add_node(&"seek_" + nombre, AnimationNodeTimeSeek.new())
			bt.connect_node(&"seek_" + nombre, 0, &"clip_" + nombre)
			bt.connect_node(&"brazos_clip", i, &"seek_" + nombre)
		bt.add_node(&"brazos", capa_brazos)
		bt.connect_node(&"brazos", 0, base)
		bt.connect_node(&"brazos", 1, &"brazos_clip")
		base = &"brazos"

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


## Para los que están lejos (RitmoPersonajes): sin animar.
func activar(si: bool) -> void:
	_arbol.active = si


## Reproduce un clip de acción desde un fotograma (24 fps) con un fundido de entrada en segundos.
func poner(clip: StringName, desde_fotograma: float, fundido: float) -> void:
	_al_dia()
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


## Capa de brazos (sacar o guardar las armas) desde el principio, encima de la marcha y debajo de las acciones.
func poner_brazos(clip: StringName) -> void:
	if not _con_brazos:
		return
	_arbol.set(&"parameters/brazos_clip/transition_request", String(clip))
	_arbol.set(&"parameters/seek_" + clip + &"/seek_request", 0.0)
	brazos = clip
	_brazos_obj = 1.0


## Quita la capa de brazos con un fundido corto (al acabar el clip o si otra acción lo corta).
func soltar_brazos() -> void:
	brazos = &""
	_brazos_obj = 0.0


## Peso de la capa de brazos ahora mismo (0..1; para las pruebas).
func peso_brazos() -> float:
	return _brazos


## Si el personaje cambia de velocidad máxima (p. ej. por el equipo), la mezcla andar ↔ correr se reescala.
## vel_esprintar: velocidad de la carrera, a la que se ve «esprintar» del todo (0 = sin carrera).
func cambiar_velocidades(vel_caminar: float, vel_correr: float, vel_esprintar := 0.0) -> void:
	_vel_caminar = vel_caminar
	_vel_correr = vel_correr
	_vel_esprintar = vel_esprintar


func _poner_intervalo(v: float) -> void:
	if is_equal_approx(v, intervalo):
		return
	if v <= 0.0:
		_al_dia()
	intervalo = v
	_arbol.callback_mode_process = (AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL if v > 0.0
			else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE)


func _al_dia() -> void:
	if _sin_avanzar > 0.0:
		_arbol.advance(_sin_avanzar)
		_sin_avanzar = 0.0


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
	var zancada := lerpf(zancadas.x, zancadas.y, minf(_marcha, 1.0)) + 0.4 * maxf(_marcha - 1.0, 0.0)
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
	if _con_libre:
		# Con fijado no hay marcha libre (fijar saca las armas): la libre siempre va hacia delante.
		_libre = move_toward(_libre, libre_obj, delta / FUNDIDO_LIBRE)
		_arbol.set(&"parameters/libre/blend_amount", smoothstep(0.0, 1.0, _libre))
		_arbol.set(&"parameters/andar_libre/blend_amount", smoothstep(0.0, 1.0, _andar))
		_arbol.set(&"parameters/marcha_libre/blend_position", _marcha)
		_arbol.set(&"parameters/ritmo_libre/scale", ritmo)
	_arbol.set(&"parameters/ritmo_accion/scale", ritmo_accion)
	_arbol.set(&"parameters/mezcla/blend_amount", smoothstep(0.0, 1.0, _mezcla))
	if _con_brazos:
		_brazos = move_toward(_brazos, _brazos_obj, delta / (0.05 if _brazos_obj > _brazos else 0.12))
		_arbol.set(&"parameters/brazos/blend_amount", smoothstep(0.0, 1.0, _brazos))
	if _con_guardia:
		_guardia = move_toward(_guardia, guardia_obj,
				delta / (T_SUBIR_GUARDIA if guardia_obj > _guardia else t_bajar_guardia))
		var g := smoothstep(0.0, 1.0, _guardia)
		_arbol.set(&"parameters/guardia_alta/blend_amount", g)
		# Parado, también las piernas adoptan la postura de guardia.
		_arbol.set(&"parameters/guardia_total/blend_amount", g * (1.0 - smoothstep(0.0, 1.0, _andar)))
	if con_pisadas:
		_pisadas(en_suelo)
	if intervalo > 0.0:
		_sin_avanzar += delta
		if _sin_avanzar >= intervalo - 0.001:
			_al_dia()


## Fase 0..1 del ciclo de marcha que se está viendo (la libre, si pesa más que la armada). La da el propio árbol.
func fase_marcha() -> float:
	var ruta := &"parameters/marcha_libre/current_position" if _con_libre and _libre > 0.5 \
			else &"parameters/marcha/current_position"
	return fposmod(float(_arbol.get(ruta)), 1.0)


## ¿Va de lado (chassé)? Solo con fijado y cuando el lado domina sobre delante / atrás.
func de_lado() -> bool:
	return _con_lateral and absf(_dir.x) > absf(_dir.y)


## Emite «pisada» por cada apoyo que la fase haya cruzado desde el paso anterior, si se ve la marcha.
func _pisadas(en_suelo: bool) -> void:
	var ahora := fase_marcha()
	var antes := _fase
	_fase = ahora
	if antes < 0.0 or not en_suelo or smoothstep(0.0, 1.0, _andar) < UMBRAL_PISADA \
			or smoothstep(0.0, 1.0, _mezcla) >= 0.5:
		return
	var lado := de_lado()
	for a in apoyos_cruzados(antes, ahora, APOYOS_LADO if lado else APOYOS_FRENTE, DESFASE_PISADA):
		pisada.emit(not lado or a in APOYOS_LADO_FUERTES)


## Apoyos (fases 0..1) cruzados al pasar la fase de «antes» a «ahora», con la vuelta de 1 a 0. Un apoyo justo en
## «antes» ya contó en el paso anterior. Un salto de más de medio ciclo no es avance (el árbol se ha reiniciado o ha
## ido hacia atrás): no cuenta nada.
static func apoyos_cruzados(antes: float, ahora: float, apoyos: Array[float], desfase := 0.0) -> Array[float]:
	var cruzados: Array[float] = []
	var avance := fposmod(ahora - antes, 1.0)
	if avance <= 0.0 or avance > 0.5:
		return cruzados
	for a in apoyos:
		var x := fposmod(a + desfase - antes, 1.0)
		if x > 0.0 and x <= avance:
			cruzados.append(a)
	return cruzados


## Peso de la marcha libre ahora mismo (0..1; para las pruebas).
func peso_libre() -> float:
	return _libre
