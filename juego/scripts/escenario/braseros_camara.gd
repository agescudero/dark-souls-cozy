class_name BraserosCamara
extends RefCounted
## Los cuatro braseros de la cámara de la llama (tareas t3-fases-vuelo y t3-atmosfera): pasan de naranja a violeta en el cambio
## 2→3, el de destino llamea 0,5 s antes de que llegue el jefe y al caer el jefe bajan a un naranja débil. Son las luces
## `LuzBrasero1…4` que pone AtmosferaCamara (con su `Llama`).
## El brasero «i» es el de `MapaCamara.BRASEROS[i]` (P1 NO, P2 NE, P3 SE, P4 SO).

const VIOLETA := Color("a65cff")
const LLAMEO := 2.2  ## veces la energía de reposo al llamear

var luces: Array[LuzParpadeo] = []
var violeta := false
var bajo := false  ## los braseros están bajos (final de la pelea)
var llameos := 0  ## veces que ha llameado alguno (lo cuenta el piloto)
var ultimo_llameo := -1  ## el brasero que llameó la última vez

var _llamas: Array[StandardMaterial3D] = []
var _reposo: Array[float] = []
var _tween: Array[Tween] = []


## Busca las cuatro luces en el tramo. Cada una lleva su propio material de llama para poder recolorearla sola.
func construir(tramo: Node) -> void:
	for i in MapaCamara.BRASEROS.size():
		var luz := tramo.find_child("LuzBrasero%d" % (i + 1), true, false) as LuzParpadeo
		luces.append(luz)
		_reposo.append(luz.energia_base if luz else 0.0)
		_tween.append(null)
		var llama: MeshInstance3D = luz.get_node_or_null(^"Llama") as MeshInstance3D if luz else null
		var mat: StandardMaterial3D = null
		if llama and llama.material_override is StandardMaterial3D:
			mat = (llama.material_override as StandardMaterial3D).duplicate() as StandardMaterial3D
			llama.material_override = mat
		_llamas.append(mat)


## Todos a naranja o a violeta, con un fundido de «segundos».
func pintar(en_violeta: bool, segundos: float) -> void:
	violeta = en_violeta
	var color := VIOLETA if en_violeta else LuzParpadeo.COLOR
	for i in luces.size():
		var luz := luces[i]
		if not is_instance_valid(luz):
			continue
		luz.color = color
		var mat := _llamas[i]
		var emision := color.lerp(Color.WHITE, 0.15)
		if segundos <= 0.0:
			luz.light_color = color
			if mat:
				mat.emission = emision
				mat.albedo_color = color.lerp(Color.WHITE, 0.3)
			continue
		var t := luz.create_tween().set_parallel()
		t.tween_property(luz, "light_color", color, segundos)
		if mat:
			t.tween_property(mat, "emission", emision, segundos)
			t.tween_property(mat, "albedo_color", color.lerp(Color.WHITE, 0.3), segundos)


## El brasero «i» sube su luz dentro de «tras» s (0,15 s de subida y 0,6 s de bajada).
func llamear(i: int, tras: float) -> void:
	var luz := luces[i]
	if not is_instance_valid(luz):
		return
	if _tween[i]:
		_tween[i].kill()
	luz.energia_base = _reposo[i]
	var t := luz.create_tween()
	_tween[i] = t
	t.tween_interval(maxf(tras, 0.0))
	t.tween_callback(func() -> void:
		llameos += 1
		ultimo_llameo = i)
	t.tween_property(luz, "energia_base", _reposo[i] * LLAMEO, 0.15)
	t.tween_property(luz, "energia_base", _reposo[i], 0.6)


## El final (tarea t3-atmosfera): los cuatro bajan en «segundos» s a la fracción «fraccion» de su energía y se quedan así hasta
## `reiniciar()`. Sin el violeta: al caer el jefe vuelven al naranja.
func bajar(segundos: float, fraccion: float) -> void:
	bajo = true
	pintar(false, segundos)
	for i in luces.size():
		if _tween[i]:
			_tween[i].kill()
		if not is_instance_valid(luces[i]):
			continue
		var t := luces[i].create_tween()
		_tween[i] = t
		t.tween_property(luces[i], "energia_base", _reposo[i] * fraccion, segundos)


## Vuelta a empezar: naranja y en reposo, sin llameos a medias (el color, con un fundido de «segundos»).
func reiniciar(segundos := 0.0) -> void:
	for i in luces.size():
		if _tween[i]:
			_tween[i].kill()
			_tween[i] = null
		if is_instance_valid(luces[i]):
			luces[i].energia_base = _reposo[i]
	pintar(false, segundos)
	ultimo_llameo = -1
	bajo = false
