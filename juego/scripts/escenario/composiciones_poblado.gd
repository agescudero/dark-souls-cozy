class_name ComposicionesPoblado
extends RefCounted
## Datos puros del kit de poblado (tarea kit-poblado): qué piezas hay, con qué choque, y las composiciones (pequeñas
## escenas: el rincón del leñador, la taberna...) en coordenadas locales, para ponerlas en cualquier aldea. Las
## construye `KitPoblado`. Ejes como en el mundo: X al este, Z al sur; el giro, en grados sobre Y (0 = el frente mira a +Z).

## nombre → [planta (x, z) en m, caja de choque (tamaño; cero = no choca), centro del choque]
const PIEZAS := {
	&"cesta": [Vector2(0.38, 0.38), Vector3.ZERO, Vector3.ZERO],
	&"cantaro": [Vector2(0.28, 0.24), Vector3.ZERO, Vector3.ZERO],
	&"taburete": [Vector2(0.28, 0.28), Vector3.ZERO, Vector3.ZERO],
	&"herramientas": [Vector2(0.8, 0.34), Vector3.ZERO, Vector3.ZERO],
	&"haz_lena": [Vector2(0.6, 0.27), Vector3.ZERO, Vector3.ZERO],
	&"piedras": [Vector2(0.42, 0.33), Vector3.ZERO, Vector3.ZERO],
	&"mata": [Vector2(0.33, 0.31), Vector3.ZERO, Vector3.ZERO],
	&"barril": [Vector2(0.48, 0.48), Vector3(0.41, 0.5, 0.41), Vector3(0, 0.25, 0)],
	&"pila_lena": [Vector2(1.28, 0.52), Vector3(1.26, 0.5, 0.46), Vector3(0, 0.25, 0)],
	&"banco": [Vector2(1.1, 0.4), Vector3.ZERO, Vector3.ZERO],
	&"mesa": [Vector2(1.0, 0.6), Vector3(0.9, 0.62, 0.5), Vector3(0, 0.31, 0)],
	&"sacos": [Vector2(0.7, 0.55), Vector3(0.6, 0.4, 0.45), Vector3(0, 0.2, -0.04)],
	&"valla": [Vector2(1.08, 0.08), Vector3.ZERO, Vector3.ZERO],
	&"valla_rota": [Vector2(1.1, 0.58), Vector3.ZERO, Vector3.ZERO],
	&"poste": [Vector2(0.7, 0.26), Vector3.ZERO, Vector3.ZERO],
	&"abrevadero": [Vector2(1.12, 0.46), Vector3(1.1, 0.32, 0.4), Vector3(0, 0.16, 0)],
	&"tajo": [Vector2(0.64, 0.64), Vector3(0.54, 0.38, 0.54), Vector3(0, 0.19, 0)],
	&"carro": [Vector2(2.0, 1.0), Vector3(1.3, 0.7, 0.9), Vector3(0, 0.35, 0)],
	&"puesto_a": [Vector2(2.1, 0.96), Vector3(1.8, 0.55, 0.7), Vector3(0, 0.275, 0)],
	&"puesto_b": [Vector2(2.1, 0.96), Vector3(1.8, 0.55, 0.7), Vector3(0, 0.275, 0)],
	&"telar": [Vector2(1.32, 0.7), Vector3(1.2, 1.2, 0.3), Vector3(0, 0.6, 0)],
}
## Las pequeñas: ni sombra ni choque, y con rango de visión.
const PEQUENAS: Array[StringName] = [&"cesta", &"cantaro", &"taburete", &"herramientas", &"haz_lena", &"piedras", &"mata"]
## Las que se repiten mucho: un MultiMesh para todas sus copias; las demás se funden por composición.
const REPETIDAS: Array[StringName] = [&"mata", &"piedras", &"valla", &"banco"]

## nombre → [[pieza, x, z, giro, altura = 0, estirado en X = 1], ...], alrededor del origen de la composición.
const COMPOSICIONES := {
	# Leña a medio apilar: el hacha clavada en el tajo, haces sueltos y las herramientas apoyadas detrás.
	&"lenador": [
		[&"tajo", -0.7, 0.0, 0.0], [&"pila_lena", -0.35, -1.55, 0.0], [&"herramientas", -1.9, -1.15, 20.0],
		[&"haz_lena", 0.45, -0.75, 20.0], [&"haz_lena", 0.7, -0.35, -65.0], [&"haz_lena", -1.6, -0.45, 80.0],
		[&"cesta", 0.35, 0.45, 0.0], [&"cantaro", 0.55, -1.45, 30.0], [&"taburete", 0.75, 0.0, 0.0],
		[&"piedras", -2.15, 0.15, 0.0], [&"piedras", 0.75, -1.95, 110.0],
		[&"mata", -2.35, -0.55, 0.0], [&"mata", -1.45, -1.95, 70.0], [&"mata", 0.35, -2.1, 140.0], [&"mata", 1.15, -0.95, 210.0],
		[&"mata", -1.85, 0.8, 40.0], [&"mata", 1.1, 0.55, 300.0],
	],
	# La taberna: tres mesas recién dejadas, taburetes y los barriles.
	&"taberna": [
		[&"mesa", -1.0, -2.0, 0.0], [&"mesa", 1.0, -2.0, 0.0], [&"mesa", 0.0, 1.4, 0.0],
		[&"taburete", -1.7, -2.0, 0.0], [&"taburete", -0.3, -2.0, 40.0], [&"taburete", 0.3, -2.0, 0.0],
		[&"taburete", 1.7, -2.0, 70.0], [&"taburete", -0.7, 1.4, 20.0], [&"taburete", 0.7, 1.4, 0.0],
		[&"barril", 2.3, 1.8, 0.0], [&"barril", 2.4, 1.35, 30.0], [&"barril", 2.5, 0.9, 60.0],
		[&"cantaro", 1.95, 1.85, 150.0], [&"cantaro", 1.5, -2.4, 40.0],
		[&"mata", 2.6, 2.3, 0.0], [&"mata", -2.3, -2.5, 80.0], [&"piedras", -2.2, -1.2, 30.0],
	],
	# El mercado: dos puestos con género a medio descargar (lo de encima del mostrador lleva altura).
	&"mercado": [
		[&"puesto_a", -1.5, 0.0, 0.0], [&"puesto_b", 1.5, 0.0, 0.0], [&"sacos", 0.0, -0.1, 0.0], [&"barril", 3.05, -0.2, 0.0],
		[&"cesta", -3.2, 0.8, 0.0], [&"cesta", -3.25, 1.3, 50.0], [&"cesta", -3.1, 1.75, 110.0],
		[&"cesta", -1.95, 0.0, 20.0, 0.575], [&"cesta", -1.2, 0.05, 80.0, 0.575],
		[&"cantaro", 1.0, -0.05, 200.0, 0.575], [&"cesta", 1.9, 0.0, 140.0, 0.575],
		[&"mata", 3.3, 0.4, 0.0], [&"mata", -3.4, 0.2, 120.0],
	],
	# Corral y huerto: la cerca (con un tramo roto por donde se escapa la oveja), el abrevadero y lo del huerto.
	&"corral_huerto": [
		[&"valla", -1.425, -1.9, 0.0, 0.0, 0.95], [&"valla", -0.475, -1.9, 0.0, 0.0, 0.95], [&"valla", 0.475, -1.9, 0.0, 0.0, 0.95],
		[&"valla", 1.425, -1.9, 0.0, 0.0, 0.95],
		[&"valla", -1.425, 1.9, 0.0, 0.0, 0.95], [&"valla", -0.475, 1.9, 0.0, 0.0, 0.95], [&"valla", 0.475, 1.9, 0.0, 0.0, 0.95],
		[&"valla", 1.425, 1.9, 0.0, 0.0, 0.95],
		[&"valla", -1.9, -1.425, 90.0, 0.0, 0.95], [&"valla", -1.9, -0.475, 90.0, 0.0, 0.95], [&"valla", -1.9, 0.475, 90.0, 0.0, 0.95],
		[&"valla", -1.9, 1.425, 90.0, 0.0, 0.95],
		[&"valla", 1.9, -1.425, 90.0, 0.0, 0.95], [&"valla", 1.9, -0.475, 90.0, 0.0, 0.95], [&"valla_rota", 1.9, 0.475, 90.0, 0.0, 0.95],
		[&"valla", 1.9, 1.425, 90.0, 0.0, 0.95],
		[&"abrevadero", -1.45, 0.7, 90.0], [&"sacos", 2.6, -3.5, -20.0], [&"herramientas", 2.5, -4.3, 35.0],
		[&"cesta", 2.1, -3.0, 0.0], [&"piedras", 2.3, -1.6, 0.0],
		[&"mata", 2.3, 0.8, 0.0], [&"mata", 2.2, 1.9, 90.0], [&"mata", 3.0, -3.0, 45.0], [&"mata", -2.3, -2.3, 200.0],
	],
	# El patio de una casa: la labor a medias en el telar.
	&"patio": [
		[&"telar", -0.3, -0.25, 0.0], [&"taburete", -0.1, 0.5, 0.0], [&"cesta", 0.7, 0.35, 0.0], [&"cantaro", 0.65, -0.35, 20.0],
		[&"haz_lena", -1.3, -0.45, 85.0], [&"piedras", 1.1, -0.45, 60.0],
		[&"mata", -1.35, 0.15, 0.0], [&"mata", 1.1, 0.15, 100.0], [&"mata", -0.9, 0.55, 220.0],
	],
	# El camino: alguien acaba de llegar con el carro y aún no lo ha descargado.
	&"camino": [
		[&"carro", 0.0, 0.0, 0.0], [&"poste", -1.6, 0.15, 0.0], [&"sacos", -1.0, -0.3, 15.0],
		[&"piedras", 1.6, 0.35, 0.0], [&"mata", -1.95, -0.25, 0.0], [&"mata", 1.55, -0.45, 130.0], [&"mata", 0.55, 0.65, 250.0],
	],
	# Un banco suelto: los de los puestos de los vecinos.
	&"banco": [[&"banco", 0.0, 0.0, 0.0]],
}


## Dónde cae en el mundo cada pieza de una composición puesta en «origen» con «giro»: [pieza, Transform3D].
static func colocadas(nombre: StringName, origen: Vector3, giro := 0.0) -> Array:
	var base := Transform3D(Basis(Vector3.UP, deg_to_rad(giro)), origen)
	var salida := []
	for d: Array in COMPOSICIONES[nombre]:
		var estirado := Basis.from_scale(Vector3(d[5] if d.size() > 5 else 1.0, 1, 1))
		var local := Transform3D(Basis(Vector3.UP, deg_to_rad(d[3])) * estirado, Vector3(d[1], d[4] if d.size() > 4 else 0.0, d[2]))
		salida.append([d[0], base * local])
	return salida
