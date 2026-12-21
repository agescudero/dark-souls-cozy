class_name VegetacionSello
extends Vegetacion
## El paso del tiempo en el pasillo, la sala y el mirador del tramo 4 (tarea t4-atmosfera; docs/niveles/tutorial_04_prompt.md §6):
## raíces que pasan por encima de los muros y cuelgan de su cara interior, hiedra en los bordes, losas levantadas junto a los
## muros, sillares caídos y musgo. Nada sobre la cara del relieve (a menos de MapaSelloAtmosfera.DISTANCIA_RELIEVE), nada dentro
## de la sala a más de 1 m del borde ni en la línea de tiro de los cristales. Sin colisión. Datos: MapaSelloAtmosfera, con las
## alturas relativas al suelo de cada punto. La crea TramoSello.

const SEMILLA := 41
const INCLINACION_LOSA := 12.0  ## grados que se levanta una losa apoyada en el muro


func _ready() -> void:
	_rng.seed = SEMILLA
	var tramo := get_parent() as Tramo  # no TramoSello: tipar contra quien nos crea haría un ciclo entre scripts (fuga al cerrar)
	var madera: Array[Transform3D] = []
	for raiz: Array in MapaSelloAtmosfera.RAICES:
		var puntos: Array[Vector3] = []
		for p: Vector3 in raiz[1]:
			puntos.append(_absoluto(tramo, p))
		_tubo(madera, puntos, raiz[0])
	_multi("Raices", Recursos.obtener(&"veg_ruinas_tramo", _malla_tramo), _material_madera(), madera)
	var hojas: Array[Transform3D] = []
	for mata: Array in MapaSelloAtmosfera.HIEDRA:
		var datos := mata.duplicate()
		datos[0] = _absoluto(tramo, mata[0])
		_mata(hojas, datos)
	_multi("Hiedra", Recursos.obtener(&"veg_ruinas_hoja", _malla_hoja), _material_copa(&"veg_ruinas_hiedra_mat",
			Color(0.25, 0.38, 0.15), 0.03), hojas)
	var losas: Array[Transform3D] = []
	for l: Array in MapaSelloAtmosfera.LOSAS:
		var p: Vector2 = l[0]
		var hacia := Vector2.from_angle(deg_to_rad(float(l[1])))
		var eje := Vector3(-hacia.y, 0.0, hacia.x)  # la losa se levanta del lado del muro: gira sobre el eje que lo cruza
		losas.append(Transform3D(Basis(eje, deg_to_rad(INCLINACION_LOSA)), Vector3(p.x, tramo.altura(p) + 0.1, p.y)))
	_multi("Losas", Recursos.obtener(&"veg_ruinas_losa", _malla_losa), KitDrazgo.material("drazgo_verde", true), losas)
	var sillares: Array[Transform3D] = []
	for d: Array in MapaSelloAtmosfera.SILLARES:
		var p: Vector2 = d[0]
		var tam: Vector3 = d[2]
		var base := Basis(Vector3.UP, deg_to_rad(float(d[1]))) * Basis(Vector3.RIGHT, deg_to_rad(float(d[3])))
		sillares.append(Transform3D(base.scaled_local(tam), Vector3(p.x, tramo.altura(p) + tam.y * 0.5 - 0.05, p.y)))
	_multi("Sillares", Recursos.obtener(&"veg_camara_sillar", _malla_sillar), KitDrazgo.material("drazgo_verde"), sillares)
	var parches: Array[Transform3D] = []
	for m: Array in MapaSelloAtmosfera.MUSGO:
		var q: Vector2 = m[0]
		parches.append(Transform3D(Basis.from_scale(Vector3(m[1], 0.04, m[2])), Vector3(q.x, tramo.altura(q) + 0.02, q.y)))
	_multi("Musgo", Recursos.obtener(&"veg_camara_sillar", _malla_sillar), _material_copa(&"veg_camara_musgo_mat",
			Color(0.2, 0.33, 0.13), 0.0), parches)


## (x, altura sobre el suelo, z) → (x, altura absoluta del tramo, z).
static func _absoluto(tramo: Tramo, p: Vector3) -> Vector3:
	return Vector3(p.x, tramo.altura(Vector2(p.x, p.z)) + p.y, p.z)
