extends "res://pruebas/prueba.gd"
## Modelo del mago negro (tarea diseno-mago-negro): clips y duraciones, piernas recogidas en vuelo, enlaces entre clips
## y final de la derrota igual que el sombrero caído. Lo que dice arte/personajes/mago_negro/clips_mago_negro.py.

const MODELO := "res://arte/mago_negro/mago_negro_v1_animado.glb"
const SOMBRERO := "res://arte/mago_negro/sombrero_caido_v1.glb"
const FPS := 24.0
const CLIPS := {
	"reposo": 48, "caminar": 24, "correr": 16, "reir": 36, "elevarse": 30, "flotar": 48, "flotar_avanzar": 24,
	"flotar_atras": 24, "flotar_der": 24, "flotar_izq": 24, "lanzar": 28, "conjuro_grande": 60, "recibir_dano": 18,
	"aturdido": 48, "posarse": 24, "derrota": 84,
}
const BUCLES: Array[String] = ["reposo", "caminar", "correr", "flotar", "flotar_avanzar", "flotar_atras", "flotar_der",
	"flotar_izq", "aturdido"]
const VUELO: Array[String] = ["flotar", "flotar_avanzar", "flotar_atras", "flotar_der", "flotar_izq", "lanzar",
	"conjuro_grande", "recibir_dano", "aturdido"]

var _modelo: Node3D
var _animador: AnimationPlayer


func prueba_clips() -> void:
	_cargar()
	iguales(_animador.get_animation_list().size(), CLIPS.size(), "el modelo trae sus 16 clips y ninguno más")
	for clip: String in CLIPS:
		if not _animador.has_animation(clip):
			comprobar(false, "está el clip %s" % clip)
			continue
		# los bucles llevan una clave más, igual que la primera, para cerrar el ciclo
		var dura := _animador.get_animation(clip).length * FPS
		var quiere: float = CLIPS[clip] if clip in BUCLES else CLIPS[clip] - 1
		comprobar(absf(dura - quiere) < 0.1, "%s dura %d fotogramas" % [clip, CLIPS[clip]], "dura %.2f" % dura)
	_modelo.free()


func prueba_piernas() -> void:
	_cargar()
	for clip: String in ["reposo", "caminar", "correr", "reir"]:
		comprobar(_pierna(clip, 5) > 0.9, "en %s se ven las piernas" % clip, "escala %.2f" % _pierna(clip, 5))
	for clip: String in VUELO:
		for f: int in [1, int(CLIPS[clip] / 2.0), CLIPS[clip]]:
			comprobar(_pierna(clip, f) < 0.1, "en %s van recogidas (fotograma %d)" % [clip, f],
					"escala %.2f" % _pierna(clip, f))
	_modelo.free()


func prueba_enlaces() -> void:
	_cargar()
	for enlace: Array in [["elevarse", 30, "flotar"], ["posarse", 24, "reposo"], ["lanzar", 28, "flotar"],
			["conjuro_grande", 60, "flotar"], ["recibir_dano", 18, "flotar"]]:
		for nodo: String in ["MagoNegro", "torso", "cabeza", "hombro_L", "hombro_R", "pierna_R"]:
			var a := _pose(enlace[0] as String, enlace[1] as int, nodo)
			var b := _pose(enlace[2] as String, 1, nodo)
			comprobar(_lejos(a, b) < 0.01, "%s acaba donde empieza %s (%s)" % [enlace[0], enlace[2], nodo],
					"a %.3f" % _lejos(a, b))
	_modelo.free()


func prueba_derrota() -> void:
	_cargar()
	comprobar(_pose("derrota", 84, "torso").basis.get_scale().x < 0.1, "al final el cuerpo se ha esfumado")
	var fin := _pose("derrota", 84, "sombrero")
	var peor := 0.0
	casi(fin.basis.get_scale().x, 1.0, "el sombrero conserva su tamaño")
	for k in range(40 * 4, 84 * 4):  # cuartos de fotograma: entre claves también (el juego va a más de 24 fps)
		var escala := _pose("derrota", k / 4.0, "sombrero").basis.get_scale().x
		peor = maxf(peor, absf(escala - 1.0))
	comprobar(peor < 0.05, "ni se hincha ni encoge mientras se traga el cuerpo y cae", "hasta un %.1f %%" % (peor * 100))
	var caido := (load(SOMBRERO) as PackedScene).instantiate() as Node3D
	var resto := _global(caido, caido.find_child("sombrero_caido", true, false) as Node3D)
	comprobar(fin.origin.distance_to(resto.origin) < 0.01, "el sombrero caído está donde acaba la derrota",
			"a %.3f m" % fin.origin.distance_to(resto.origin))
	var giro := rad_to_deg(fin.basis.get_rotation_quaternion().angle_to(resto.basis.get_rotation_quaternion()))
	comprobar(giro < 2.0, "y con el mismo giro", "%.1f°" % giro)
	caido.free()
	_modelo.free()


func _cargar() -> void:
	_modelo = (load(MODELO) as PackedScene).instantiate() as Node3D
	_animador = _modelo.find_child("AnimationPlayer", true, false) as AnimationPlayer


func _pierna(clip: String, f: int) -> float:
	return _pose(clip, f, "pierna_R").basis.get_scale().x


## Transformada de un nodo respecto a la raíz del modelo en un fotograma. Se lee de las pistas (sin árbol de escena); lo
## que el clip no anima vale lo que traiga el modelo, como en el juego.
func _pose(clip: String, f: float, nodo: String) -> Transform3D:
	var anim := _animador.get_animation(clip)
	var t := (f - 1) / FPS
	var n := _modelo.find_child(nodo, true, false) as Node3D
	var total := Transform3D.IDENTITY
	while n and n != _modelo:
		var local := n.transform
		var pos := local.origin
		var rot := local.basis.get_rotation_quaternion()
		var esc := local.basis.get_scale()
		var ruta := NodePath(_modelo.get_path_to(n))
		for i in anim.get_track_count():
			if anim.track_get_path(i) != ruta:
				continue
			match anim.track_get_type(i):
				Animation.TYPE_POSITION_3D:
					pos = anim.position_track_interpolate(i, t)
				Animation.TYPE_ROTATION_3D:
					rot = anim.rotation_track_interpolate(i, t)
				Animation.TYPE_SCALE_3D:
					esc = anim.scale_track_interpolate(i, t)
		total = Transform3D(Basis(rot).scaled_local(esc), pos) * total
		n = n.get_parent() as Node3D
	return total


func _global(raiz: Node3D, n: Node3D) -> Transform3D:
	var total := Transform3D.IDENTITY
	while n and n != raiz:
		total = n.transform * total
		n = n.get_parent() as Node3D
	return total


func _lejos(a: Transform3D, b: Transform3D) -> float:
	return maxf(a.origin.distance_to(b.origin), (a.basis.x - b.basis.x).length())
