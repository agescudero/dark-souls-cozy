extends "res://pruebas/prueba.gd"
## Modelos de los Rumes (tarea diseno-rumes): cada variante trae solo sus clips y con su duración, los gestos empiezan y
## acaban en la pose del reposo, y la raza es más alta que los demás. Lo que dice arte/personajes/rume/clips_rume.py.

const MODELO := "res://arte/rume/rume_%s_v1_animado.glb"
const FPS := 24.0
const CLIPS := {
	"anciano": {"reposo": 48, "caminar": 24, "correr": 16, "saludar": 40, "hablar": 72, "magia": 60},
	"mujer": {"reposo": 48},
	"artesano": {"reposo": 48},
}
const BUCLES: Array[String] = ["reposo", "caminar", "correr", "hablar"]
const ALTURAS := {"anciano": 1.35, "mujer": 1.32, "artesano": 1.22}
const NODOS: Array[String] = ["Rume", "torso", "cabeza", "hombro_R", "hombro_L", "mano_R", "mano_L", "pierna_R", "pierna_L",
	"baston"]

var _modelo: Node3D
var _animador: AnimationPlayer


func prueba_clips() -> void:
	for variante: String in CLIPS:
		_cargar(variante)
		var clips: Dictionary = CLIPS[variante]
		iguales(_animador.get_animation_list().size(), clips.size(), "%s trae solo sus clips" % variante)
		for clip: String in clips:
			if not _animador.has_animation(clip):
				comprobar(false, "%s: está el clip %s" % [variante, clip])
				continue
			var dura := _animador.get_animation(clip).length * FPS
			# los bucles llevan una clave más, igual que la primera, para cerrar el ciclo
			var quiere: float = clips[clip] if clip in BUCLES else clips[clip] - 1
			comprobar(absf(dura - quiere) < 0.1, "%s: %s dura %d fotogramas" % [variante, clip, clips[clip]], "dura %.2f" % dura)
		_modelo.free()


func prueba_enlaces() -> void:
	_cargar("anciano")
	for clip: String in ["saludar", "hablar", "magia"]:
		if not _animador.has_animation(clip):
			comprobar(false, "está el clip %s" % clip)
			continue
		var fin := _animador.get_animation(clip).length
		for nodo in NODOS:
			var reposo := _pose("reposo", 0.0, nodo)
			comprobar(_lejos(_pose(clip, 0.0, nodo), reposo) < 0.01, "%s empieza en el reposo (%s)" % [clip, nodo],
					"a %.3f" % _lejos(_pose(clip, 0.0, nodo), reposo))
			comprobar(_lejos(_pose(clip, fin, nodo), reposo) < 0.01, "%s acaba en el reposo (%s)" % [clip, nodo],
					"a %.3f" % _lejos(_pose(clip, fin, nodo), reposo))
	_modelo.free()


## Solo las mallas rígidas (las de tela y pelo van en el marco de su esqueleto); la coronilla lo es en los tres.
func prueba_alturas() -> void:
	for variante: String in ALTURAS:
		_cargar(variante)
		var alto := 0.0
		for n: Node in _modelo.find_children("*", "MeshInstance3D", true, false):
			var mi := n as MeshInstance3D
			if mi.skin != null or String(mi.name).begins_with("cayado") or String(mi.name).begins_with("oreja") \
					or String(mi.name).begins_with("diadema"):
				continue
			alto = maxf(alto, (_global(mi) * mi.get_aabb()).end.y)
		comprobar(absf(alto - float(ALTURAS[variante])) < 0.06, "%s mide %.2f m" % [variante, ALTURAS[variante]], "%.3f m" % alto)
		_modelo.free()


func _cargar(variante: String) -> void:
	_modelo = (load(MODELO % variante) as PackedScene).instantiate() as Node3D
	_animador = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer


## Transformada local de un nodo en el segundo t de un clip; lo que el clip no anima vale lo que traiga el modelo.
func _pose(clip: String, t: float, nodo: String) -> Transform3D:
	var anim := _animador.get_animation(clip)
	var n := _modelo.find_child(nodo, true, false) as Node3D
	if n == null:
		return Transform3D(Basis(), Vector3.INF)
	var ruta := NodePath(_modelo.get_path_to(n))
	var pos := n.transform.origin
	var giro := n.transform.basis.get_rotation_quaternion()
	for i in anim.get_track_count():
		if anim.track_get_path(i) != ruta:
			continue
		match anim.track_get_type(i):
			Animation.TYPE_POSITION_3D:
				pos = anim.position_track_interpolate(i, t)
			Animation.TYPE_ROTATION_3D:
				giro = anim.rotation_track_interpolate(i, t)
	return Transform3D(Basis(giro), pos)


func _global(n: Node3D) -> Transform3D:
	var total := Transform3D.IDENTITY
	while n and n != _modelo:
		total = n.transform * total
		n = n.get_parent() as Node3D
	return total


func _lejos(a: Transform3D, b: Transform3D) -> float:
	return maxf(a.origin.distance_to(b.origin), maxf((a.basis.x - b.basis.x).length(), (a.basis.y - b.basis.y).length()))
