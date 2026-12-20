class_name VegetacionCamara
extends Vegetacion
## El paso del tiempo en la cámara de la llama (tarea t3-atmosfera; docs/niveles/tutorial_03_prompt.md §6): raíces que pasan
## por encima de los muros y cuelgan de su cara interior, hiedra en los bordes de los grabados G1 y G4 (nunca sobre el campo
## grabado), losas levantadas junto a los muros y un derrumbe pequeño fuera del arco de salida. Nada de esto toca el suelo
## de la pelea (a más de 1 m del borde de la sala). Sin colisión. Datos: MapaCamaraAtmosfera. La crea TramoCamara.

const SEMILLA := 29
const INCLINACION_LOSA := 12.0  ## grados que se levanta una losa apoyada en el muro


func _ready() -> void:
	_rng.seed = SEMILLA
	var tramo := get_parent() as Tramo  # no TramoCamara: tipar contra quien nos crea haría un ciclo entre scripts (fuga al cerrar)
	var madera: Array[Transform3D] = []
	for raiz: Array in MapaCamaraAtmosfera.RAICES + MapaCamaraAtmosfera.RAICES_PASILLO:
		var puntos: Array[Vector3] = []
		puntos.assign(raiz[1])
		_tubo(madera, puntos, raiz[0])
	_multi("Raices", Recursos.obtener(&"veg_ruinas_tramo", _malla_tramo), _material_madera(), madera)
	var hojas: Array[Transform3D] = []
	for mata: Array in MapaCamaraAtmosfera.HIEDRA + MapaCamaraAtmosfera.HIEDRA_PASILLO:
		_mata(hojas, mata)
	_multi("Hiedra", Recursos.obtener(&"veg_ruinas_hoja", _malla_hoja), _material_copa(&"veg_ruinas_hiedra_mat",
			Color(0.25, 0.38, 0.15), 0.03), hojas)
	var losas: Array[Transform3D] = []
	for l: Array in MapaCamaraAtmosfera.LOSAS + MapaCamaraAtmosfera.LOSAS_PASILLO:
		var p: Vector2 = l[0]
		var hacia := Vector2.from_angle(deg_to_rad(float(l[1])))
		var eje := Vector3(-hacia.y, 0.0, hacia.x)  # la losa se levanta del lado del muro: gira sobre el eje que lo cruza
		losas.append(Transform3D(Basis(eje, deg_to_rad(INCLINACION_LOSA)), Vector3(p.x, tramo.altura(p) + 0.1, p.y)))
	_multi("Losas", Recursos.obtener(&"veg_ruinas_losa", _malla_losa), KitDrazgo.material("drazgo_verde", true), losas)
	var sillares: Array[Transform3D] = []
	for d: Array in MapaCamaraAtmosfera.DERRUMBE + MapaCamaraAtmosfera.SILLARES_PASILLO:
		var p: Vector2 = d[0]
		var tam: Vector3 = d[2]
		var base := Basis(Vector3.UP, deg_to_rad(float(d[1]))) * Basis(Vector3.RIGHT, deg_to_rad(float(d[3])))
		sillares.append(Transform3D(base.scaled_local(tam), Vector3(p.x, tramo.altura(p) + tam.y * 0.5 - 0.05, p.y)))
	_multi("Derrumbe", Recursos.obtener(&"veg_camara_sillar", _malla_sillar), KitDrazgo.material("drazgo_verde"), sillares)
	var parches: Array[Transform3D] = []
	for m: Array in MapaCamaraAtmosfera.MUSGO_PASILLO:
		var q: Vector2 = m[0]
		parches.append(Transform3D(Basis.from_scale(Vector3(m[1], 0.04, m[2])), Vector3(q.x, tramo.altura(q) + 0.02, q.y)))
	_multi("Musgo", Recursos.obtener(&"veg_camara_sillar", _malla_sillar), _material_copa(&"veg_camara_musgo_mat",
			Color(0.2, 0.33, 0.13), 0.0), parches)


## Un cubo de lado 1, que se escala por sillar.
static func _malla_sillar() -> Mesh:
	var m := BoxMesh.new()
	m.size = Vector3.ONE
	return m
