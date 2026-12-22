class_name Vigia
extends Node
## Componente de un Esqueleto (tarea t5-tabas-vigia): al alertarse (por lo que sea) no pelea; da un respingo, corre a su
## cuerno por «ruta» y lo toca. Si le hieren tropieza y sigue; un golpe mientras toca corta el toque. Cuando el cuerno ha
## sonado, pelea como un espadachín normal con su puesto junto al cuerno. Se añade como hijo del esqueleto.

enum Fase { GUARDIA, RESPINGO, CORRIENDO, TOCANDO, HECHO }

const CLIP_TOCAR := &"bloquear"  ## provisional, hasta `tocar_cuerno` (tarea clips-esqueleto-descenso)
const LLEGADA := 0.35  ## m: a esta distancia de un punto de la ruta, pasa al siguiente

@export var velocidad := 2.6
@export var t_respingo := 0.3
@export var t_tocar := 0.8

var cuerno: Cuerno
var ruta: PackedVector3Array = []  ## puntos del mundo; el último, junto al cuerno
var fase := Fase.GUARDIA
var _e: Esqueleto
var _t := 0.0
var _punto := 0


func _ready() -> void:
	_e = get_parent() as Esqueleto
	_e.vigia = self
	_e.alertado.connect(func(_motivo: StringName) -> void: disparar())


## Empieza la carrera (la lanza la alerta o el trigger). Solo la primera vez hasta reiniciar.
func disparar() -> void:
	if fase != Fase.GUARDIA or not _e.esta_vivo() or cuerno == null or cuerno.sonado:
		return
	fase = Fase.RESPINGO
	_t = 0.0
	_punto = 0


## ¿Manda él en lo que hace el esqueleto?
func manda() -> bool:
	return fase == Fase.RESPINGO or fase == Fase.CORRIENDO or fase == Fase.TOCANDO


func reiniciar() -> void:
	fase = Fase.GUARDIA
	_t = 0.0
	_punto = 0


## Cada paso de física en que el esqueleto está libre (ni herido, ni aturdido, ni muerto).
func avanzar(delta: float) -> void:
	_e.anim.guardia_obj = 0.0
	var deseada := Vector3.ZERO
	match fase:
		Fase.RESPINGO:
			_e.estado = Enemigo.Estado.REPOSO
			_t += delta
			if _t >= t_respingo:
				fase = Fase.CORRIENDO
		Fase.CORRIENDO:
			_e.estado = Enemigo.Estado.PERSEGUIR
			var d := (ruta[_punto] - _e.global_position) * Vector3(1, 0, 1)
			if d.length() < LLEGADA:
				_punto += 1
				if _punto >= ruta.size():
					fase = Fase.TOCANDO
					_t = 0.0
			else:
				deseada = d.normalized() * velocidad
				_e.girar_hacia(deseada, 8.0, delta)
		Fase.TOCANDO:
			_e.estado = Enemigo.Estado.REPOSO
			_e.girar_hacia((cuerno.global_position - _e.global_position) * Vector3(1, 0, 1), 8.0, delta)
			if _e.anim.accion != CLIP_TOCAR:  # empieza el toque (o se lo cortaron: otra vez desde cero)
				_e.anim.poner(CLIP_TOCAR, 0.0, 0.1)
				_t = 0.0
			_t += delta
			if _t >= t_tocar:
				_sonar()
	_e.desplazar(deseada, delta)


func _sonar() -> void:
	fase = Fase.HECHO
	_e.anim.soltar(0.2)
	_e.cambiar_puesto(_e.global_position)
	_e.ancla_correa = _e.global_position
	cuerno.sonar()
