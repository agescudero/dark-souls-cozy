class_name RuletaAtuendos
extends RefCounted
## La ruleta (invisible) de atuendos: qué atuendos hay disponibles, cuál lleva puesto el protagonista y a cuál
## se pasa con la cruceta. Reglas puras sobre un Equipo, sin nada del motor: se prueban con pruebas unitarias.
## Los atuendos son datos (Equipo.ATUENDOS). Solo entran los que tienen TODAS sus piezas obtenidas.


## Ids de los atuendos con todas las piezas obtenidas, en el orden de Equipo.ATUENDOS.
static func disponibles(equipo: Equipo) -> Array[StringName]:
	var salida: Array[StringName] = []
	for a: Dictionary in Equipo.ATUENDOS:
		var completo := true
		for p: StringName in a["piezas"]:
			if not equipo.tiene(p):
				completo = false
		if completo:
			salida.append(a["id"])
	return salida


## El atuendo cuyas piezas son exactamente lo puesto, o &"" si lo puesto no es un atuendo (conjunto montado a mano).
static func actual(equipo: Equipo) -> StringName:
	for a: Dictionary in Equipo.ATUENDOS:
		var id: StringName = a["id"]
		if equipo.vestimenta == pieza_de(id, Equipo.Ranura.VESTIMENTA) and equipo.arma == pieza_de(id, Equipo.Ranura.ARMA) \
				and equipo.defensa == pieza_de(id, Equipo.Ranura.DEFENSA):
			return id
	return &""


## El atuendo al que se pasa en el sentido dado (+1 siguiente, −1 anterior), o &"" si no hay cambio. Con un conjunto
## que no es de la lista se pone el primero (+1) o el último (−1) disponible.
static func destino(equipo: Equipo, sentido: int) -> StringName:
	var lista := disponibles(equipo)
	if lista.is_empty():
		return &""
	var ahora := actual(equipo)
	var i := lista.find(ahora)
	if i < 0:
		return lista[0] if sentido > 0 else lista[lista.size() - 1]
	var j := posmod(i + sentido, lista.size())
	return &"" if lista[j] == ahora else lista[j]


## La pieza del atuendo en una ranura (NADA si no cubre esa ranura).
static func pieza_de(id: StringName, ranura: Equipo.Ranura) -> StringName:
	for a: Dictionary in Equipo.ATUENDOS:
		if a["id"] == id:
			for p: StringName in a["piezas"]:
				if Equipo.datos(p).ranura == ranura:
					return p
	return Equipo.NADA


## Pone las piezas del atuendo (vestimenta primero) y devuelve las que se han quitado por incompatibles.
static func aplicar_a(equipo: Equipo, id: StringName) -> Array[StringName]:
	var quitadas: Array[StringName] = equipo.cambiar(Equipo.Ranura.VESTIMENTA, pieza_de(id, Equipo.Ranura.VESTIMENTA))
	equipo.cambiar(Equipo.Ranura.ARMA, pieza_de(id, Equipo.Ranura.ARMA))
	equipo.cambiar(Equipo.Ranura.DEFENSA, pieza_de(id, Equipo.Ranura.DEFENSA))
	return quitadas
