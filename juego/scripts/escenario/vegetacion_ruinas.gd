class_name VegetacionRuinas
extends Vegetacion
## La vegetación que se está comiendo el santuario (tarea t2-atmosfera): raíces por encima de muros y arco, hiedra, y los
## árboles que salen de entre las losas. Mallas low-poly por código con semilla fija, con los sombreadores del tramo 1
## (madera_decorado y copa, que se desvanecen si tapan al caballero). Sin colisión: la de los troncos la pone
## DecoradoRuinas. Lo que se repite va en un MultiMeshInstance3D (una sola orden de dibujo para todas sus copias).
## Datos: MapaRuinasAtmosfera.

const SEMILLA := 21


func _ready() -> void:
	_rng.seed = SEMILLA
	var madera: Array[Transform3D] = []
	for raiz: Array in MapaRuinasAtmosfera.RAICES:
		var puntos: Array[Vector3] = []
		puntos.assign(raiz[1])
		_tubo(madera, puntos, raiz[0])
	var copas: Array[Transform3D] = []
	for arbol: Array in MapaRuinasAtmosfera.ARBOLES:
		_arbol(madera, copas, arbol[0], arbol[1])
	_multi("Madera", Recursos.obtener(&"veg_ruinas_tramo", _malla_tramo), _material_madera(), madera)
	_multi("Copas", Recursos.obtener(&"veg_ruinas_copa", _malla_copa), _material_copa(&"veg_ruinas_copa_mat",
			Color(0.24, 0.33, 0.14), 0.16), copas)
	var hojas: Array[Transform3D] = []
	var copas_bajas: Array[Transform3D] = []
	var pilar: Array = MapaRuinasAtmosfera.HIEDRA_PILAR
	for p in MapaRuinas.PILARES:
		var centro := Vector3(p.x + 0.22, MapaRuinas.altura(p) + float(pilar[1]) * 0.5, p.y + 0.22)
		_mata(hojas, [centro, pilar[0], pilar[1], pilar[2], pilar[3]])
	for p in MapaRuinas.ARBUSTOS:
		_arbusto(copas_bajas, p)
	_multi("Arbustos", Recursos.obtener(&"veg_ruinas_copa", _malla_copa), _material_copa(&"veg_ruinas_arbusto_mat",
			Color(0.18, 0.31, 0.2), 0.1), copas_bajas)
	for mata: Array in MapaRuinasAtmosfera.HIEDRA:
		_mata(hojas, mata)
	for m: Array in MapaRuinasAtmosfera.MATAS_RETEN:
		var z: float = m[0]
		var x := MapaRuinas.MURO_RETEN_X
		_mata(hojas, [Vector3((x.x + x.y) * 0.5 + _rng.randf_range(-0.5, 0.6), MapaRuinas.alto_muro_reten(z) + 0.28, z), 1.5, 0.55, m[1], m[2]])
	_multi("Hiedra", Recursos.obtener(&"veg_ruinas_hoja", _malla_hoja), _material_copa(&"veg_ruinas_hiedra_mat",
			Color(0.25, 0.38, 0.15), 0.03), hojas)


func _arbol(madera: Array[Transform3D], copas: Array[Transform3D], p: Vector2, semilla: int) -> void:
	var azar := RandomNumberGenerator.new()
	azar.seed = semilla
	var pie := Vector3(p.x, MapaRuinas.altura(p), p.y)
	var tronco: Array[Vector3] = [pie + Vector3.DOWN * 0.2, pie + Vector3(0.06, 1.1, -0.04), pie + Vector3(-0.08, 2.1, 0.06),
			pie + Vector3(0.05, 3.0, 0.0)]
	_tubo(madera, tronco, 0.3)
	for i in 4:  # ramas, cada una con su copa en la punta
		var ang := TAU * i / 4.0 + azar.randf_range(-0.4, 0.4)
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var nace := pie + Vector3(0.0, azar.randf_range(2.1, 2.8), 0.0)
		var punta := nace + d * azar.randf_range(1.0, 1.5) + Vector3.UP * azar.randf_range(0.7, 1.3)
		var rama: Array[Vector3] = [nace, (nace + punta) * 0.5 + Vector3.UP * 0.2, punta]
		_tubo(madera, rama, 0.14)
		var t := azar.randf_range(0.85, 1.15)
		copas.append(Transform3D(Basis(Vector3.UP, azar.randf() * TAU).scaled(Vector3(t, t * 0.75, t)), punta + Vector3.UP * 0.25))
	copas.append(Transform3D(Basis().scaled(Vector3(1.35, 1.0, 1.35)), pie + Vector3.UP * 4.1))
	for i in 6:  # raíces que salen del pie levantando las losas
		var ang := TAU * i / 6.0 + azar.randf_range(-0.3, 0.3)
		var d := Vector3(cos(ang), 0.0, sin(ang))
		var lado := Vector3(-d.z, 0.0, d.x) * azar.randf_range(-0.3, 0.3)
		var largo := azar.randf_range(1.3, 2.2)
		var raiz: Array[Vector3] = [pie + Vector3.UP * 0.35, pie + d * 0.5 + Vector3.UP * 0.16,
				pie + d * largo * 0.65 + lado + Vector3.UP * 0.1, pie + d * largo + Vector3.DOWN * 0.06]
		_tubo(madera, raiz, 0.15)
		if i % 2 == 0:
			_losa_levantada(pie + d * largo * 0.62 + lado, d, azar)


func _losa_levantada(sitio: Vector3, hacia: Vector3, azar: RandomNumberGenerator) -> void:
	var losa := MeshInstance3D.new()
	losa.name = "LosaLevantada"
	losa.mesh = Recursos.obtener(&"veg_ruinas_losa", _malla_losa)
	losa.material_override = KitDrazgo.material("drazgo_verde", true)
	var eje := hacia.cross(Vector3.UP).normalized()
	losa.transform = Transform3D(Basis(eje, deg_to_rad(azar.randf_range(10.0, 17.0))), sitio + Vector3.UP * 0.1)
	add_child(losa)


# Mata de tres bolas achatadas, sin colisión: tapa a medias la cornisa sin estrecharla.
func _arbusto(salida: Array[Transform3D], p: Vector2) -> void:
	var y := MapaRuinas.altura(p)
	for b: Vector4 in [Vector4(0.0, 0.5, 0.0, 0.7), Vector4(0.5, 0.35, 0.2, 0.45), Vector4(-0.4, 0.3, -0.3, 0.42)]:
		salida.append(Transform3D(Basis.from_scale(Vector3(b.w, b.w * 0.8, b.w)), Vector3(p.x + b.x, y + b.y, p.y + b.z)))



