class_name Equipo
extends RefCounted
## Lo que lleva puesto el protagonista: una pieza por ranura y las reglas de compatibilidad.
## Solo datos y reglas (como un objeto de dominio en Java), sin nada del motor: se prueba con pruebas
## unitarias. Los efectos (vida, maná, aspecto) los aplica Jugador.equipar() y el menú está en interfaz.gd.
##
## Reglas:
##   - Siempre hay una vestimenta (la ranura no admite «nada»). Arma y defensa pueden ir vacías.
##   - Espada y escudo solo con la coraza; el bastón solo con la túnica (Pieza.requiere).
##   - Al cambiar de vestimenta, lo incompatible se guarda solo (la ranura queda vacía).
##   - Cada pieza tiene un modificador de velocidad que se suma: factor = 1 + suma (coraza −0,2, escudo −0,1).
##   - Solo se puede poner lo obtenido (encontrado). La demo empieza con todo; el tutorial, solo con la coraza
##     (empezar_sin_armas()), y recoge la espada y el escudo en el campamento.
##
## Para añadir una pieza: su constante de id, una entrada en _crear_catalogo() y su id en OPCIONES.

enum Ranura { VESTIMENTA, ARMA, DEFENSA }

## Velocidad de carrera del protagonista (m/s) sin nada que le estorbe. Es el número que hay que tocar para
## probar: lo multiplica el factor del equipo (velocidad real = VELOCIDAD_BASE · factor_velocidad()).
const VELOCIDAD_BASE := 3.8
## Andar es esta fracción de correr (lo usa el animador para mezclar andar ↔ correr).
const PROPORCION_CAMINAR := 0.4
## Maná con el que se empieza (el máximo de la túnica).
const MANA_INICIAL := 3

const NADA := &""
const CORAZA := &"coraza"
const TUNICA := &"tunica"
const ESPADA := &"espada"
const BASTON := &"baston"
const ESCUDO := &"escudo"

## Qué se puede elegir en cada ranura, en el orden del menú.
const OPCIONES := {
	Ranura.VESTIMENTA: [CORAZA, TUNICA],
	Ranura.ARMA: [NADA, ESPADA, BASTON],
	Ranura.DEFENSA: [NADA, ESCUDO],
}
## Atuendos: conjuntos completos que se alternan con la cruceta (ver RuletaAtuendos). Datos: añadir uno es añadir
## una entrada. El orden es el de la ruleta. «piezas» son las piezas del conjunto; una ranura de arma o defensa
## que no nombre se queda vacía.
const ATUENDOS := [
	{"id": &"caballero", "piezas": [CORAZA, ESPADA, ESCUDO]},
	{"id": &"hechicero", "piezas": [TUNICA, BASTON]},
]
const NOMBRE_RANURA := {Ranura.VESTIMENTA: "Vestimenta", Ranura.ARMA: "Arma", Ranura.DEFENSA: "Defensa"}

## id → Pieza. Estático: se crea una vez al cargar la clase y lo comparten todos.
static var CATALOGO: Dictionary = _crear_catalogo()

var vestimenta: StringName = CORAZA
var arma: StringName = ESPADA
var defensa: StringName = ESCUDO
## Piezas que tiene el protagonista: el menú solo ofrece estas (y «nada» en arma y defensa).
var obtenidas: Array[StringName] = [CORAZA, TUNICA, ESPADA, BASTON, ESCUDO]


static func _crear_catalogo() -> Dictionary:
	var c := {}
	var nada := Pieza.crear(NADA, Ranura.ARMA, "— nada —", "")
	c[NADA] = nada
	var coraza := Pieza.crear(CORAZA, Ranura.VESTIMENTA, "Coraza de caballero",
			"+1 rombo de vida (4 en total). Velocidad −20 %.")
	coraza.vida_extra = 1
	coraza.mod_velocidad = -0.2
	c[CORAZA] = coraza
	var tunica := Pieza.crear(TUNICA, Ranura.VESTIMENTA, "Túnica de mago",
			"3 puntos de maná; recupera 1 cada 3 s. Sin penalización de velocidad.")
	tunica.mana = 3
	c[TUNICA] = tunica
	var espada := Pieza.crear(ESPADA, Ranura.ARMA, "Espada",
			"Combo de cinco golpes. Ataque en caída (saltando desde alto): 2 de daño, imbloqueable, con onda.")
	espada.requiere = CORAZA
	espada.cuerpo_a_cuerpo = true
	c[ESPADA] = espada
	var baston := Pieza.crear(BASTON, Ranura.ARMA, "Bastón de mago",
			"Bola de fuego (1 de maná): explota y quita 2 de vida a lo que haya cerca (1 si lo para un escudo).")
	baston.requiere = TUNICA
	c[BASTON] = baston
	var escudo := Pieza.crear(ESCUDO, Ranura.DEFENSA, "Escudo", "Guardia, bloqueo, parry y defensa perfecta. Velocidad −10 %.")
	escudo.requiere = CORAZA
	escudo.mod_velocidad = -0.1
	c[ESCUDO] = escudo
	return c


## Los datos de una pieza (nombre, descripción, modificadores).
static func datos(id: StringName) -> Pieza:
	return CATALOGO[id]


func pieza(r: Ranura) -> StringName:
	match r:
		Ranura.VESTIMENTA: return vestimenta
		Ranura.ARMA: return arma
	return defensa


func puestas() -> Array[Pieza]:
	return [datos(vestimenta), datos(arma), datos(defensa)]


## La tiene (la ha encontrado). «Nada» siempre se tiene.
func tiene(p: StringName) -> bool:
	return p == NADA or p in obtenidas


func obtener(p: StringName) -> void:
	if not tiene(p):
		obtenidas.append(p)


## Inicio del tutorial: solo la coraza, sin arma ni escudo.
func empezar_sin_armas() -> void:
	obtenidas = [CORAZA]
	vestimenta = CORAZA
	arma = NADA
	defensa = NADA


## «Armado» (del tutorial): lleva arma y escudo.
func armado() -> bool:
	return arma != NADA and defensa != NADA


func compatible(p: StringName, con_vestimenta := vestimenta) -> bool:
	var req := datos(p).requiere
	return req == NADA or req == con_vestimenta


func arma_es_mele() -> bool:
	return datos(arma).cuerpo_a_cuerpo


## Multiplicador de la velocidad base con lo que se lleva puesto (coraza + escudo = 0,7; túnica = 1).
func factor_velocidad() -> float:
	var f := 1.0
	for p in puestas():
		f += p.mod_velocidad
	return maxf(f, 0.1)


## Rombos de vida extra del equipo puesto.
func vida_extra() -> int:
	var v := 0
	for p in puestas():
		v += p.vida_extra
	return v


## Maná máximo del equipo puesto (0 = sin barra de maná).
func mana_max() -> int:
	var m := 0
	for p in puestas():
		m += p.mana
	return m


## Pone la pieza (si se tiene y es compatible). Devuelve las piezas que se han quitado por incompatibles.
func cambiar(r: Ranura, p: StringName) -> Array[StringName]:
	var quitadas: Array[StringName] = []
	if not tiene(p) or (not compatible(p) and r != Ranura.VESTIMENTA):
		return quitadas
	match r:
		Ranura.VESTIMENTA:
			assert(p != NADA, "Siempre hay que llevar una vestimenta")
			vestimenta = p
			if not compatible(arma):
				quitadas.append(arma)
				arma = NADA
			if not compatible(defensa):
				quitadas.append(defensa)
				defensa = NADA
		Ranura.ARMA: arma = p
		Ranura.DEFENSA: defensa = p
	return quitadas


## La siguiente pieza de la ranura en el sentido dado, saltándose las que no son compatibles o no se tienen.
func siguiente(r: Ranura, sentido: int) -> StringName:
	var lista: Array = OPCIONES[r]
	var i := lista.find(pieza(r))
	for _k in lista.size():
		i = posmod(i + sentido, lista.size())
		if tiene(lista[i]) and (compatible(lista[i]) or r == Ranura.VESTIMENTA):
			return lista[i]
	return pieza(r)
