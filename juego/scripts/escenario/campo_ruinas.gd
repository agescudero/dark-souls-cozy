class_name CampoRuinas
extends RefCounted
## El relieve del tramo 2, calculado una vez en una rejilla de 0,5 m a partir de MapaRuinas: la «distancia con signo» a
## lo pisable y la altura del suelo, que fuera de lo pisable es una ladera.
##
## Cómo es la ladera: cae desde lo pisable cercano («CAIDA» m por metro) y nunca sube tanto que tape a alguien que esté
## detrás de ella. La cámara mira al noroeste y baja 35°, así que un punto a «d» m al sureste de otro (en diagonal) solo
## puede estar d·tan 35° más alto; se recorre la rejilla de noroeste a sureste arrastrando ese tope.

const CELDA := ConstructorTerreno.CELDA
const CAIDA := 0.7  ## m que baja la ladera por cada metro que se aleja de lo pisable
const TOPE_DIAGONAL := 0.4  ## m que puede subir por cada celda en diagonal (algo menos que la vista: 0,5)
const BORDE := 0.75  ## m fuera de lo pisable que aún siguen su altura (la celda del borde queda llana)
const ALCANCE_MINIMO := 5.0  ## m alrededor de cada forma donde hay que saber la distancia a lo pisable

var _origen := Vector2.ZERO
var _nx := 0
var _nz := 0
var _s := PackedFloat32Array()
var _h := PackedFloat32Array()
var _losas := PackedFloat32Array()  ## distancia con signo a las losas (se pregunta por cada vértice y cada hierbajo)
# Solo mientras se calcula:
var _forma := PackedInt32Array()  ## la forma que manda junto a cada vértice
var _cercana := PackedFloat32Array()  ## cuánto manda
var _cajas: Array[Rect2i] = []  ## los vértices que mira cada forma


func _init() -> void:
	var zona := MapaRuinas.MAPA.grow(MapaRuinas.MARGEN)
	_origen = zona.position
	_nx = ceili(zona.size.x / CELDA)
	_nz = ceili(zona.size.y / CELDA)
	var total := (_nx + 1) * (_nz + 1)
	_s.resize(total)
	_s.fill(-10.0)
	_h.resize(total)  # la ladera: empieza a 0
	_losas.resize(total)
	_losas.fill(-10.0)
	_forma.resize(total)
	_forma.fill(-1)
	_cercana.resize(total)
	_cercana.fill(-INF)
	for f: Array in MapaRuinas.FORMAS:
		# Las bajas apenas levantan ladera: no hace falta mirar tan lejos como con las altas.
		var alrededor := MapaRuinas.caja_forma(f).grow(maxf(MapaRuinas.techo(f[0]) / CAIDA, ALCANCE_MINIMO))
		var desde := Vector2i(((alrededor.position - _origen) / CELDA).floor()).maxi(0)
		var hasta := Vector2i(((alrededor.end - _origen) / CELDA).ceil()).min(Vector2i(_nx, _nz))
		_cajas.append(Rect2i(desde, hasta - desde))
	# Cada fila es independiente: se reparten entre los núcleos (el arranque lo nota) y se espera a que acaben.
	var tarea := WorkerThreadPool.add_group_task(_medir_fila, _nz + 1, -1, true)
	WorkerThreadPool.wait_for_group_task_completion(tarea)
	_alturas()
	_forma.clear()
	_cercana.clear()


# Cada forma solo mira los vértices de su alrededor: mucho más barato que preguntar por todas en cada vértice.
# Se llama desde varios hilos a la vez: cada uno escribe solo en los vértices de su fila.
func _medir_fila(j: int) -> void:
	for n in MapaRuinas.FORMAS.size():
		var caja := _cajas[n]
		if j < caja.position.y or j > caja.end.y:
			continue
		var f: Array = MapaRuinas.FORMAS[n]
		var id: StringName = f[0]
		var pendiente := id in MapaRuinas.PENDIENTES
		var losa: bool = f[4] == &"losas"
		var techo := MapaRuinas.techo(id)
		for i in range(caja.position.x, caja.end.x + 1):
			var k := j * (_nx + 1) + i
			var p := _origen + Vector2(i, j) * CELDA
			var d := MapaRuinas.distancia_forma(f, p)
			_s[k] = maxf(_s[k], d)
			if losa:
				_losas[k] = maxf(_losas[k], d)
			# Manda la de pendiente que lo contiene; si no, la que más dentro (o más cerca) lo tiene.
			var peso := d + (1000.0 if pendiente and d >= 0.0 else 0.0)
			if peso > _cercana[k]:
				_cercana[k] = peso
				_forma[k] = n
			if d < -BORDE and id != &"entrada" and techo + d * CAIDA > _h[k]:
				var caida := -d * CAIDA
				# (la rampa levanta ladera como si fuera llana a su altura baja: calcular la suya lejos no aporta)
				var alto := 2.5 if id == &"rampa" else MapaRuinas.altura_forma(id, p)
				_h[k] = maxf(_h[k], alto - caida)


func _alturas() -> void:
	var tope := PackedFloat32Array()
	tope.resize(_h.size())
	var junto_foso := MapaRuinas.FOSO.grow(1.0)
	for j in _nz + 1:
		for i in _nx + 1:
			var k := j * (_nx + 1) + i
			var p := _origen + Vector2(i, j) * CELDA
			var t := tope[k - _nx - 2] + TOPE_DIAGONAL if i > 0 and j > 0 else INF
			var junto := _s[k] >= -BORDE
			if junto:
				_h[k] = MapaRuinas.altura_forma(MapaRuinas.FORMAS[_forma[k]][0], p)
				if _s[k] >= 0.0:
					t = minf(t, _h[k])
				elif MapaRuinas.FORMAS[_forma[k]][0] == &"entrada":
					# La costura con el vecino: el camino se funde a ras enseguida, sin ladera.
					_h[k] *= smoothstep(-0.4, 0.2, _s[k])
				elif _s[k] < -BORDE * 0.33 and _h[k] - t > 0.5:  # ya fuera y taparía a lo de detrás
					_h[k] = t
			else:
				_h[k] = minf(_h[k], t)
			tope[k] = t
			# Bajo el muro de contención, el suelo va a la altura de la escalinata; junto al foso, al de su borde.
			if p.x > MapaRuinas.MURO_RETEN_X.x + 0.01 and p.x < MapaRuinas.MURO_RETEN_X.y - 0.01 \
					and p.y >= MapaRuinas.MURO_RETEN_Z.x and p.y <= MapaRuinas.MURO_RETEN_Z.y:
				_h[k] = MapaRuinas.altura_escalinata(p.y)
			elif _s[k] < 0.0 and junto_foso.has_point(p):
				_h[k] = 9.0 if p.y < MapaRuinas.FOSO.get_center().y else 8.5


func losas(p: Vector2) -> float:
	return _interpolar(_losas, p)


func s(p: Vector2) -> float:
	return _interpolar(_s, p)


func h(p: Vector2) -> float:
	return _interpolar(_h, p)


func _interpolar(v: PackedFloat32Array, p: Vector2) -> float:
	var q := (p - _origen) / CELDA
	var i := clampi(floori(q.x), 0, _nx - 1)
	var j := clampi(floori(q.y), 0, _nz - 1)
	var f := (q - Vector2(i, j)).clamp(Vector2.ZERO, Vector2.ONE)
	var a := lerpf(v[j * (_nx + 1) + i], v[j * (_nx + 1) + i + 1], f.x)
	var b := lerpf(v[(j + 1) * (_nx + 1) + i], v[(j + 1) * (_nx + 1) + i + 1], f.x)
	return lerpf(a, b, f.y)
