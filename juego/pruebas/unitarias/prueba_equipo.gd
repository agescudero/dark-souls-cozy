extends "res://pruebas/prueba.gd"
## Reglas del equipo (scripts/equipo/equipo.gd y pieza.gd): catálogo, compatibilidad, cambios automáticos,
## menú, velocidad, vida y maná. Lógica pura: no hace falta arrancar el juego.


func prueba_equipo_inicial() -> void:
	var e := Equipo.new()
	iguales(e.vestimenta, Equipo.CORAZA, "empieza con la coraza")
	iguales(e.arma, Equipo.ESPADA, "empieza con la espada")
	iguales(e.defensa, Equipo.ESCUDO, "empieza con el escudo")


func prueba_compatibilidad() -> void:
	var e := Equipo.new()
	comprobar(e.compatible(Equipo.ESPADA, Equipo.CORAZA), "espada con coraza")
	comprobar(e.compatible(Equipo.ESCUDO, Equipo.CORAZA), "escudo con coraza")
	comprobar(not e.compatible(Equipo.BASTON, Equipo.CORAZA), "bastón no va con coraza")
	comprobar(e.compatible(Equipo.BASTON, Equipo.TUNICA), "bastón con túnica")
	comprobar(not e.compatible(Equipo.ESPADA, Equipo.TUNICA), "espada no va con túnica")
	comprobar(not e.compatible(Equipo.ESCUDO, Equipo.TUNICA), "escudo no va con túnica")
	comprobar(e.compatible(Equipo.NADA, Equipo.TUNICA), "ranura vacía siempre vale")


func prueba_cambiar_vestimenta_guarda_lo_incompatible() -> void:
	var e := Equipo.new()
	var quitadas := e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	iguales(quitadas, [Equipo.ESPADA, Equipo.ESCUDO] as Array[StringName], "la túnica guarda espada y escudo")
	iguales(e.arma, Equipo.NADA, "arma vacía tras la túnica")
	iguales(e.defensa, Equipo.NADA, "defensa vacía tras la túnica")


func prueba_no_se_pone_lo_incompatible() -> void:
	var e := Equipo.new()
	e.cambiar(Equipo.Ranura.ARMA, Equipo.BASTON)
	iguales(e.arma, Equipo.ESPADA, "con coraza, el bastón no se pone")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	iguales(e.defensa, Equipo.NADA, "con túnica, el escudo no se pone")


func prueba_menu_se_salta_lo_incompatible() -> void:
	var e := Equipo.new()
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	iguales(e.siguiente(Equipo.Ranura.ARMA, 1), Equipo.BASTON, "→ en arma: de nada salta al bastón")
	iguales(e.siguiente(Equipo.Ranura.DEFENSA, 1), Equipo.NADA, "→ en defensa: no hay nada que poner")
	iguales(e.siguiente(Equipo.Ranura.VESTIMENTA, 1), Equipo.CORAZA, "la vestimenta nunca queda vacía")


func prueba_velocidad() -> void:
	var e := Equipo.new()
	casi(e.factor_velocidad(), 0.7, "coraza + escudo = 0,7")
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	casi(e.factor_velocidad(), 0.8, "solo coraza = 0,8")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	casi(e.factor_velocidad(), 1.0, "túnica = 1")


func prueba_vida_y_mana_salen_de_las_piezas() -> void:
	var e := Equipo.new()
	iguales(e.vida_extra(), 1, "la coraza da +1 rombo")
	iguales(e.mana_max(), 0, "con la coraza no hay maná")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	iguales(e.vida_extra(), 0, "la túnica no da vida")
	iguales(e.mana_max(), 3, "la túnica da 3 de maná")
	iguales(Equipo.MANA_INICIAL, e.mana_max(), "se empieza con el maná de la túnica lleno")


func prueba_ataque_en_caida_solo_con_armas_cuerpo_a_cuerpo() -> void:
	var e := Equipo.new()
	comprobar(e.arma_es_mele(), "la espada es cuerpo a cuerpo")
	e.cambiar(Equipo.Ranura.ARMA, Equipo.NADA)
	comprobar(not e.arma_es_mele(), "sin arma no hay ataque en caída")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	e.cambiar(Equipo.Ranura.ARMA, Equipo.BASTON)
	comprobar(not e.arma_es_mele(), "el bastón no es cuerpo a cuerpo")


func prueba_radio_en_personajes() -> void:
	casi(Medidas.radio(0), 0.25, "radio 0 = nuestro cuerpo (0,25 m)")
	casi(Medidas.radio(1), 0.75, "radio 1 = un personaje pegado (0,75 m)")
	casi(Medidas.radio(2), 1.25, "radio 2 = dos personajes (1,25 m)")
	casi(Medidas.radio(BolaFuego.RADIO), 1.5, "la bola de fuego sigue explotando a 1,5 m")


## Cada opción del menú tiene su ficha en el catálogo, con nombre, descripción y la ranura correcta.
func prueba_catalogo() -> void:
	for r: int in Equipo.OPCIONES:
		comprobar(Equipo.NOMBRE_RANURA.has(r), "la ranura %d tiene nombre" % r)
		for p: StringName in Equipo.OPCIONES[r]:
			comprobar(Equipo.CATALOGO.has(p), "la pieza «%s» está en el catálogo" % p)
			if not Equipo.CATALOGO.has(p):
				continue
			var d := Equipo.datos(p)
			comprobar(d.nombre != "", "la pieza «%s» tiene nombre" % p)
			comprobar(p == Equipo.NADA or d.descripcion != "", "la pieza «%s» tiene descripción" % p)
			comprobar(p == Equipo.NADA or d.ranura == r, "la pieza «%s» es de su ranura" % p)
			comprobar(d.requiere == Equipo.NADA or Equipo.CATALOGO.has(d.requiere), "lo que pide «%s» existe" % p)


## Piezas obtenidas (tutorial-v1): la demo empieza con todo; el tutorial solo con la coraza y recoge espada y escudo.
func prueba_obtenidas() -> void:
	var e := Equipo.new()
	for p: StringName in [Equipo.CORAZA, Equipo.TUNICA, Equipo.ESPADA, Equipo.BASTON, Equipo.ESCUDO]:
		comprobar(e.tiene(p), "la demo empieza con «%s»" % p)
	comprobar(e.armado(), "con espada y escudo va armado")
	e.empezar_sin_armas()
	iguales([e.vestimenta, e.arma, e.defensa], [Equipo.CORAZA, Equipo.NADA, Equipo.NADA], "sin armas: coraza y nada más")
	comprobar(not e.armado(), "sin armas no va armado")
	iguales(e.siguiente(Equipo.Ranura.ARMA, 1), Equipo.NADA, "el menú no ofrece armas que no se tienen")
	iguales(e.siguiente(Equipo.Ranura.DEFENSA, 1), Equipo.NADA, "ni el escudo")
	iguales(e.siguiente(Equipo.Ranura.VESTIMENTA, 1), Equipo.CORAZA, "ni la túnica")
	e.cambiar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	iguales(e.arma, Equipo.NADA, "no se puede poner lo que no se tiene")
	e.obtener(Equipo.ESPADA)
	e.obtener(Equipo.ESCUDO)
	e.obtener(Equipo.ESPADA)
	iguales(e.obtenidas.size(), 3, "obtener dos veces no la duplica")
	iguales(e.siguiente(Equipo.Ranura.ARMA, 1), Equipo.ESPADA, "obtenida la espada, el menú la ofrece")
	iguales(e.siguiente(Equipo.Ranura.ARMA, -1), Equipo.ESPADA, "y solo a ella (el bastón no se tiene)")
	e.cambiar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.ESCUDO)
	comprobar(e.armado(), "con las dos recogidas y puestas va armado")
