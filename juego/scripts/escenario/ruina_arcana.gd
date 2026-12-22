class_name RuinaArcana
extends RefCounted
## Las mallas de la ruina espectral de lo arcano (tarea sala-magica): pilar roto, pretil de sillares mellados, altar y losa
## de suelo con los bordes deshilachados. Puras y deterministas (misma semilla, misma malla), low-poly con caras planas.
## Solo dibujan: las colisiones las pone quien las usa. Las pinta `arcano.gdshader`, que lee UV2:
## x = cuánto se deshace (0 = macizo, 1 = jirón) e y = reborde claro del límite de lo pisable.

const LADOS_PILAR := 7
const RADIO_PILAR := 0.19  ## m: cabe en los 0,35 x 0,35 m del choque
const FUERA := 0.4  ## m que salen como mucho los jirones del borde de una losa
const REBORDE := 0.28  ## m de reborde claro hacia dentro
const TRAMO_BORDE := 0.9  ## m entre picos del borde deshilachado


## Un fuste de `alto` m centrado en el origen, algo irregular, con la cabeza rota en dientes.
static func pilar(alto: float, semilla: int) -> ArrayMesh:
	var azar := _azar(semilla)
	var st := _empezar()
	var base := PackedVector3Array()
	var medio := PackedVector3Array()
	var cima := PackedVector3Array()
	var diente := azar.randi_range(0, LADOS_PILAR - 1)  # el diente más alto marca la altura
	for i in LADOS_PILAR:
		var a := TAU * i / LADOS_PILAR
		var dir := Vector3(cos(a), 0.0, sin(a))
		var caida := 0.0 if i == diente else azar.randf_range(0.08, minf(0.55, alto * 0.3))
		base.append(dir * RADIO_PILAR + Vector3.UP * (-alto * 0.5))
		medio.append(dir * RADIO_PILAR * azar.randf_range(0.78, 0.92) + Vector3.UP * (-alto * 0.5 + alto * azar.randf_range(0.35, 0.55)))
		cima.append(dir * RADIO_PILAR * azar.randf_range(0.7, 0.9) + Vector3.UP * (alto * 0.5 - caida))
	var centro := Vector3.UP * (alto * 0.5 - minf(0.6, alto * 0.35))
	for i in LADOS_PILAR:
		var j := (i + 1) % LADOS_PILAR
		var fuera := base[i] + base[j]
		fuera.y = 0.0
		_cara(st, [base[i], base[j], medio[j], medio[i]], fuera, [0.45, 0.45, 0.0, 0.0])
		_cara(st, [medio[i], medio[j], cima[j], cima[i]], fuera)
		_cara(st, [cima[i], cima[j], centro], Vector3.UP)
	return st.commit()


## Un pretil de `largo` m (eje X) y `alto` m como mucho, centrado en el origen: sillares sueltos de alturas distintas.
static func muro(largo: float, alto: float, grosor: float, semilla: int) -> ArrayMesh:
	var azar := _azar(semilla)
	var st := _empezar()
	var x := -largo * 0.5
	while x < largo * 0.5 - 0.01:
		var ancho := azar.randf_range(0.4, 0.75)
		if largo * 0.5 - x - ancho < 0.3:
			ancho = largo * 0.5 - x
		var hueco := 0.05 if ancho > 0.2 else 0.0
		_bloque(st, Vector2(x, x + ancho - hueco), -alto * 0.5, alto, grosor * 0.5, azar)
		x += ancho
	return st.commit()


## Un altar de piedra tallada (zócalo, fuste y tablero) de `lado` x `alto` x `lado` m, centrado en el origen.
static func altar(lado: float, alto: float) -> ArrayMesh:
	var st := _empezar()
	var y := -alto * 0.5
	var m := lado * 0.5
	_caja(st, Vector3(m * 0.9, alto * 0.11, m * 0.9), Vector3(0, y + alto * 0.11, 0), 0.4)
	_caja(st, Vector3(m * 0.62, alto * 0.27, m * 0.62), Vector3(0, y + alto * 0.49, 0), 0.0)
	_caja(st, Vector3(m, alto * 0.12, m), Vector3(0, alto * 0.5 - alto * 0.12, 0), 0.0)
	return st.commit()


## La losa de suelo de un polígono convexo `poli` (XZ) con la cara de arriba en `y`. Las aristas de `abiertas` (índices:
## la arista i va del vértice i al i + 1) enlazan con otro suelo: ni reborde ni jirones. Las demás llevan reborde claro por
## dentro, jirones hasta `FUERA` m por fuera y un canto que cuelga, desigual.
static func losa(poli: PackedVector2Array, abiertas: PackedInt32Array, y: float, semilla: int) -> ArrayMesh:
	var azar := _azar(semilla)
	var st := _empezar()
	var n := poli.size()
	var medio := Vector2.ZERO
	for p in poli:
		medio += p / n
	var dentro := PackedVector2Array()
	for p in poli:
		dentro.append(p + (medio - p).normalized() * REBORDE)
	var normales: Array[Vector2] = []
	for i in n:
		var d := (poli[(i + 1) % n] - poli[i]).normalized()
		var normal := Vector2(d.y, -d.x)
		normales.append(normal if normal.dot(poli[i] - medio) > 0.0 else -normal)
	for i in n:
		var j := (i + 1) % n
		var cerrada := not abiertas.has(i)
		var reborde := 1.0 if cerrada else 0.0
		_cara(st, [_en(poli[i], y), _en(poli[j], y), _en(dentro[j], y), _en(dentro[i], y)], Vector3.UP,
				[0.0, 0.0, 0.0, 0.0], [reborde, reborde, 0.0, 0.0])
		_cara(st, [_en(dentro[i], y), _en(dentro[j], y), _en(medio, y)], Vector3.UP)
		if not cerrada:
			continue
		# La dirección en las esquinas es la media con la arista vecina cerrada: los jirones no se abren en el vértice.
		var antes := (i + n - 1) % n
		var dir_a := normales[i] if abiertas.has(antes) else (normales[i] + normales[antes]).normalized()
		var dir_b := normales[i] if abiertas.has(j) else (normales[i] + normales[j]).normalized()
		var trozos := maxi(1, roundi(poli[i].distance_to(poli[j]) / TRAMO_BORDE))
		var a := poli[i]
		var sale_a := dir_a * FUERA * 0.8
		var cae_a := 0.55
		for k in range(1, trozos + 1):
			var b := poli[i].lerp(poli[j], float(k) / trozos)
			var fin := k == trozos
			var sale_b := dir_b * FUERA * 0.8 if fin else normales[i] * azar.randf_range(0.2, FUERA)
			var cae_b := 0.55 if fin else azar.randf_range(0.3, 0.8)
			var fuera := Vector3(normales[i].x, 0.0, normales[i].y)
			_cara(st, [_en(a, y), _en(b, y), _en(b + sale_b, y - 0.02), _en(a + sale_a, y - 0.02)], Vector3.UP,
					[0.0, 0.0, 1.0, 1.0])
			_cara(st, [_en(a, y), _en(b, y), _en(b, y - cae_b), _en(a, y - cae_a)], fuera, [0.15, 0.15, 1.0, 1.0])
			a = b
			sale_a = sale_b
			cae_a = cae_b
	return st.commit()


# --- Utilidades -----------------------------------------------------------------------------------

static func _azar(semilla: int) -> RandomNumberGenerator:
	var azar := RandomNumberGenerator.new()
	azar.seed = hash(semilla)
	return azar


static func _empezar() -> SurfaceTool:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	return st


static func _en(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


## Un sillar de x0 a x1 sobre `base`, con la cresta torcida y algo estrechada; alguno está muy desgastado.
static func _bloque(st: SurfaceTool, x: Vector2, base: float, alto: float, medio_grosor: float, azar: RandomNumberGenerator) -> void:
	var h := alto * (azar.randf_range(0.5, 0.65) if azar.randf() < 0.2 else azar.randf_range(0.75, 1.0))
	var z := medio_grosor * azar.randf_range(0.85, 1.15)
	var abajo: Array[Vector3] = [Vector3(x.x, base, -z), Vector3(x.y, base, -z), Vector3(x.y, base, z), Vector3(x.x, base, z)]
	var arriba: Array[Vector3] = []
	for i in 4:
		var p := abajo[i]
		var dentro_x := 0.04 if i == 0 or i == 3 else -0.04
		arriba.append(Vector3(p.x + dentro_x, base + h - azar.randf_range(0.0, alto * 0.16), p.z * 0.85))
	_prisma(st, abajo, arriba, 0.4)


static func _caja(st: SurfaceTool, medio: Vector3, centro: Vector3, deshecho_abajo: float) -> void:
	var abajo: Array[Vector3] = []
	var arriba: Array[Vector3] = []
	for e: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		abajo.append(centro + Vector3(e.x * medio.x, -medio.y, e.y * medio.z))
		arriba.append(centro + Vector3(e.x * medio.x, medio.y, e.y * medio.z))
	_prisma(st, abajo, arriba, deshecho_abajo)


## Los cuatro costados y la tapa de un sólido de cuatro lados (la base no se ve).
static func _prisma(st: SurfaceTool, abajo: Array[Vector3], arriba: Array[Vector3], deshecho_abajo: float) -> void:
	var medio := Vector3.ZERO
	for i in 4:
		medio += (abajo[i] + arriba[i]) / 8.0
	for i in 4:
		var j := (i + 1) % 4
		var fuera := (abajo[i] + abajo[j]) * 0.5 - medio
		fuera.y = 0.0
		_cara(st, [abajo[i], abajo[j], arriba[j], arriba[i]], fuera, [deshecho_abajo, deshecho_abajo, 0.0, 0.0])
	_cara(st, [arriba[0], arriba[1], arriba[2], arriba[3]], Vector3.UP)


## Una cara plana de 3 o 4 puntos mirando hacia `fuera` (se ordena sola: en Godot la cara buena gira como el reloj).
static func _cara(st: SurfaceTool, p: Array, fuera: Vector3, deshecho: Array = [], reborde: Array = []) -> void:
	for k in range(1, p.size() - 1):
		var tri := [0, k, k + 1]
		var a: Vector3 = p[0]
		var normal := ((p[k + 1] as Vector3) - a).cross((p[k] as Vector3) - a)
		if normal.dot(fuera) < 0.0:
			tri = [0, k + 1, k]
			normal = -normal
		for i: int in tri:
			st.set_normal(normal.normalized())
			st.set_uv2(Vector2(deshecho[i] if i < deshecho.size() else 0.0, reborde[i] if i < reborde.size() else 0.0))
			st.add_vertex(p[i])
