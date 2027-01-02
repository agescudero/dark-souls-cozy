class_name CampoRelieve
extends RefCounted
## El relieve de un tramo, calculado una vez en una rejilla de 0,5 m a partir de sus «formas» (datos puros, MapaRuinas o
## MapaCamara): la «distancia con signo» a lo pisable y la altura del suelo, que fuera de lo pisable es una ladera.
## Es la parte común de CampoRuinas y CampoCamara; cada subclase dice cuáles son sus formas y alturas (los métodos
## «_…» que sobrescribe, como los abstractos de Java) y llama a calcular() al final de su _init. Con el terreno horneado
## (tarea arranque-suelo) las rejillas no se calculan: se leen.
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
var _formas: Array = []
# Solo mientras se calcula:
var _forma := PackedInt32Array()  ## la forma que manda junto a cada vértice
var _cercana := PackedFloat32Array()  ## cuánto manda
var _cajas: Array[Rect2i] = []  ## los vértices que mira cada forma


# --- Lo que dice cada subclase ------------------------------------------------------------------------

## La zona que cubre la rejilla: el dibujo del tramo con su margen de bosque.
func _zona() -> Rect2:
	return Rect2()


## Las formas, [id, tipo, datos, ancho o radio, suelo].
func _lista_formas() -> Array:
	return []


func _distancia(f: Array, p: Vector2) -> float:
	return Geometria.distancia_forma(f, p)


func _caja(f: Array) -> Rect2:
	return Geometria.caja_forma(f)


func _altura_forma(_id: StringName, _p: Vector2) -> float:
	return 0.0


## Lo más alto que llega una forma (hasta dónde puede levantar ladera).
func _techo(_id: StringName) -> float:
	return 0.0


## ¿Tiene pendiente? Donde se solapa con una llana, manda ella.
func _es_pendiente(_id: StringName) -> bool:
	return false


## ¿Levanta ladera a su alrededor? (la costura con el vecino, no.)
func _levanta_ladera(_id: StringName) -> bool:
	return true


## La altura desde la que cae la ladera de una forma.
func _alto_ladera(id: StringName, p: Vector2) -> float:
	return _altura_forma(id, p)


## ¿Es la forma de la costura con el vecino? El camino se funde a ras enseguida, sin ladera.
func _es_costura(_id: StringName) -> bool:
	return false


## Retoque final de la altura de un vértice (muros de contención, bordes de un foso…). «s»: su distancia a lo pisable.
func _retocar(_p: Vector2, _s_p: float, h: float) -> float:
	return h


# --- Cálculo -------------------------------------------------------------------------------------------

func calcular(horneado: TerrenoHorneado = null) -> void:
	if horneado and horneado.completo:
		_origen = horneado.relieve_origen
		_nx = horneado.relieve_nx
		_nz = horneado.relieve_nz
		_s = horneado.relieve_s
		_h = horneado.relieve_h
		_losas = horneado.relieve_losas
		return
	var zona := _zona()
	_formas = _lista_formas()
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
	for f: Array in _formas:
		# Las bajas apenas levantan ladera: no hace falta mirar tan lejos como con las altas.
		var alrededor := _caja(f).grow(maxf(_techo(f[0]) / CAIDA, ALCANCE_MINIMO))
		var desde := Vector2i(((alrededor.position - _origen) / CELDA).floor()).maxi(0)
		var hasta := Vector2i(((alrededor.end - _origen) / CELDA).ceil()).min(Vector2i(_nx, _nz))
		_cajas.append(Rect2i(desde, hasta - desde))
	# En un solo hilo a propósito: repartido entre núcleos no tardaba menos (1022 ms frente a 991 ms los cuatro tramos)
	# y Godot se cerraba de golpe en ≈ 1 de cada 160 arranques (tarea bateria-estable).
	for j in _nz + 1:
		_medir_fila(j)
	_alturas()
	_forma.clear()
	_cercana.clear()
	if horneado:
		horneado.relieve_origen = _origen
		horneado.relieve_nx = _nx
		horneado.relieve_nz = _nz
		horneado.relieve_s = _s
		horneado.relieve_h = _h
		horneado.relieve_losas = _losas


# Cada forma solo mira los vértices de su alrededor: mucho más barato que preguntar por todas en cada vértice.
# Mide la fila j de la rejilla.
func _medir_fila(j: int) -> void:
	for n in _formas.size():
		var caja := _cajas[n]
		if j < caja.position.y or j > caja.end.y:
			continue
		var f: Array = _formas[n]
		var id: StringName = f[0]
		var pendiente := _es_pendiente(id)
		var losa: bool = f[4] == &"losas"
		var techo := _techo(id)
		var levanta := _levanta_ladera(id)
		var rect := _caja(f)
		for i in range(caja.position.x, caja.end.x + 1):
			var k := j * (_nx + 1) + i
			var p := _origen + Vector2(i, j) * CELDA
			# Atajo sin cambiar el resultado: si ya desde su caja esta forma está lejos y no puede mejorar ni la distancia ni
			# la ladera de este vértice, no hace falta medirla (medir un polígono es lo caro del relieve).
			var fuera := p.distance_to(p.clamp(rect.position, rect.end))
			if fuera > BORDE and -fuera <= _s[k] and not losa and (not levanta or techo - fuera * CAIDA <= _h[k]):
				continue
			var d := _distancia(f, p)
			_s[k] = maxf(_s[k], d)
			if losa:
				_losas[k] = maxf(_losas[k], d)
			# Manda la de pendiente que lo contiene; si no, la que más dentro (o más cerca) lo tiene.
			var peso := d + (1000.0 if pendiente and d >= 0.0 else 0.0)
			if peso > _cercana[k]:
				_cercana[k] = peso
				_forma[k] = n
			if d < -BORDE and levanta and techo + d * CAIDA > _h[k]:
				_h[k] = maxf(_h[k], _alto_ladera(id, p) - (-d * CAIDA))


func _alturas() -> void:
	var tope := PackedFloat32Array()
	tope.resize(_h.size())
	for j in _nz + 1:
		for i in _nx + 1:
			var k := j * (_nx + 1) + i
			var p := _origen + Vector2(i, j) * CELDA
			var t := tope[k - _nx - 2] + TOPE_DIAGONAL if i > 0 and j > 0 else INF
			var junto := _s[k] >= -BORDE
			if junto:
				var id: StringName = _formas[_forma[k]][0]
				_h[k] = _altura_forma(id, p)
				if _s[k] >= 0.0:
					t = minf(t, _h[k])
				elif _es_costura(id):
					_h[k] *= smoothstep(-0.4, 0.2, _s[k])
				elif _s[k] < -BORDE * 0.33 and _h[k] - t > 0.5:  # ya fuera y taparía a lo de detrás
					_h[k] = t
			else:
				_h[k] = minf(_h[k], t)
			tope[k] = t
			_h[k] = _retocar(p, _s[k], _h[k])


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
