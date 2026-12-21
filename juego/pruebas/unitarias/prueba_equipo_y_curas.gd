extends "res://pruebas/prueba.gd"
## Equipo y lo que depende de él: Equipo, VidaPorEquipo, RuletaAtuendos, Curacion y EstadoFunda.


# ══ de prueba_equipo ══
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


# ══ de prueba_vida_por_equipo ══
func _cambio(vida: int, antes: int, ahora: int, oculto := 0) -> Dictionary:
	return VidaPorEquipo.tras_cambio(vida, antes, ahora, oculto)


func prueba_vida_llena_sigue_llena() -> void:
	iguales(_cambio(4, 4, 3)["vida"], 3, "4/4 → 3/3")
	iguales(_cambio(3, 3, 4)["vida"], 4, "3/3 → 4/4")


func prueba_se_conserva_el_dano() -> void:
	iguales(_cambio(3, 4, 3)["vida"], 2, "3/4 (daño 1) → 2/3")
	iguales(_cambio(2, 3, 4)["vida"], 3, "2/3 (daño 1) → 3/4 (hoy daría 2/4)")


func prueba_nunca_baja_de_uno() -> void:
	iguales(_cambio(1, 4, 3)["vida"], 1, "1/4 (daño 3) → 1/3")
	iguales(_cambio(2, 4, 3)["vida"], 1, "2/4 (daño 2) → 1/3")


func prueba_alternar_no_cura() -> void:
	var a := _cambio(1, 4, 3)
	iguales(a["oculto"], 1, "el tope de 1 se traga un rombo de daño")
	var b := _cambio(a["vida"], 3, 4, a["oculto"])
	iguales(b["vida"], 1, "1/4 → 1/3 → 1/4: no se cura")
	iguales(b["oculto"], 0, "al volver a 4, la deuda ya está en la vida")
	var c := _cambio(2, 4, 3)
	var d := _cambio(c["vida"], 3, 4, c["oculto"])
	iguales(d["vida"], 2, "2/4 → 1/3 → 2/4")


func prueba_vida_llena_borra_la_deuda() -> void:
	iguales(_cambio(3, 3, 3, 2)["oculto"], 0, "con la vida llena no queda deuda")


func prueba_curarse_del_todo_borra_la_deuda() -> void:
	var a := _cambio(1, 4, 3)  # 1/3 con deuda 1
	iguales(_cambio(3, 3, 4, a["oculto"])["vida"], 4, "curado del todo (3/3), la deuda ya no cuenta: 4/4")


# ══ de prueba_ruleta_atuendos ══
func _con(piezas: Array[StringName]) -> Equipo:
	var e := Equipo.new()
	e.obtenidas = piezas
	return e


func prueba_atuendos_son_datos() -> void:
	iguales(Equipo.ATUENDOS.size(), 2, "hay dos atuendos")
	iguales(Equipo.ATUENDOS[0]["id"], &"caballero", "el primero es el caballero")
	iguales(Equipo.ATUENDOS[0]["piezas"], [Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO], "caballero: coraza, espada y escudo")
	iguales(Equipo.ATUENDOS[1]["id"], &"hechicero", "el segundo es el hechicero")
	iguales(Equipo.ATUENDOS[1]["piezas"], [Equipo.TUNICA, Equipo.BASTON], "hechicero: túnica y bastón")


func prueba_disponibles_solo_con_todas_las_piezas() -> void:
	iguales(RuletaAtuendos.disponibles(_con([])), [] as Array[StringName], "sin nada: ruleta vacía")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.CORAZA])), [] as Array[StringName], "solo la coraza: no hay atuendo")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.CORAZA, Equipo.ESPADA])), [] as Array[StringName], "sin escudo: caballero incompleto")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO])), [&"caballero"] as Array[StringName], "coraza, espada y escudo: caballero")
	iguales(RuletaAtuendos.disponibles(_con([Equipo.TUNICA])), [] as Array[StringName], "túnica sin bastón: no hay hechicero")
	iguales(RuletaAtuendos.disponibles(Equipo.new()), [&"caballero", &"hechicero"] as Array[StringName], "con todo: los dos, en orden")


func prueba_actual() -> void:
	var e := Equipo.new()
	iguales(RuletaAtuendos.actual(e), &"caballero", "empieza de caballero")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.TUNICA)
	iguales(RuletaAtuendos.actual(e), &"", "túnica sin bastón no es un atuendo")
	e.cambiar(Equipo.Ranura.ARMA, Equipo.BASTON)
	iguales(RuletaAtuendos.actual(e), &"hechicero", "túnica y bastón: hechicero")
	e.cambiar(Equipo.Ranura.VESTIMENTA, Equipo.CORAZA)
	e.cambiar(Equipo.Ranura.ARMA, Equipo.ESPADA)
	iguales(RuletaAtuendos.actual(e), &"", "coraza y espada sin escudo: conjunto raro")


func prueba_destino_con_uno() -> void:
	var e := _con([Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO])
	iguales(RuletaAtuendos.destino(e, 1), &"", "con un solo atuendo, → no hace nada")
	iguales(RuletaAtuendos.destino(e, -1), &"", "con un solo atuendo, ← no hace nada")
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	iguales(RuletaAtuendos.destino(e, 1), &"caballero", "conjunto raro con un solo atuendo: se pone entero")


func prueba_destino_con_dos_alterna() -> void:
	var e := Equipo.new()
	iguales(RuletaAtuendos.destino(e, 1), &"hechicero", "caballero → siguiente: hechicero")
	iguales(RuletaAtuendos.destino(e, -1), &"hechicero", "caballero ← anterior: hechicero (alternan)")
	RuletaAtuendos.aplicar_a(e, &"hechicero")
	iguales(RuletaAtuendos.destino(e, 1), &"caballero", "hechicero → siguiente: caballero")
	iguales(RuletaAtuendos.destino(e, -1), &"caballero", "hechicero ← anterior: caballero")


func prueba_destino_conjunto_raro_con_dos() -> void:
	var e := Equipo.new()
	e.cambiar(Equipo.Ranura.DEFENSA, Equipo.NADA)
	iguales(RuletaAtuendos.destino(e, 1), &"caballero", "conjunto raro, →: el primero")
	iguales(RuletaAtuendos.destino(e, -1), &"hechicero", "conjunto raro, ←: el último")


func prueba_aplicar_a() -> void:
	var e := Equipo.new()
	RuletaAtuendos.aplicar_a(e, &"hechicero")
	iguales([e.vestimenta, e.arma, e.defensa], [Equipo.TUNICA, Equipo.BASTON, Equipo.NADA], "hechicero: túnica, bastón y sin escudo")
	RuletaAtuendos.aplicar_a(e, &"caballero")
	iguales([e.vestimenta, e.arma, e.defensa], [Equipo.CORAZA, Equipo.ESPADA, Equipo.ESCUDO], "caballero: coraza, espada y escudo")


# ══ de prueba_curacion ══
func prueba_valores() -> void:
	iguales(Curacion.CURA, 4, "cura 4 rombos")
	iguales(Curacion.COSTE, 1, "cuesta 1 esperanza")


func prueba_motivo() -> void:
	iguales(Curacion.motivo(1, 3, 1), Curacion.Motivo.PUEDE, "con vida por llenar y esperanza, se puede")
	iguales(Curacion.motivo(3, 4, 5), Curacion.Motivo.PUEDE, "con coraza (máximo 4) y vida 3, se puede")
	iguales(Curacion.motivo(3, 3, 2), Curacion.Motivo.VIDA_LLENA, "con la vida llena, no")
	iguales(Curacion.motivo(1, 3, 0), Curacion.Motivo.SIN_ESPERANZA, "sin esperanza, no")
	iguales(Curacion.motivo(3, 3, 0), Curacion.Motivo.VIDA_LLENA, "vida llena y sin esperanza: manda la vida llena")
	iguales(Curacion.motivo(0, 3, 1), Curacion.Motivo.MUERTO, "muerto, no")


func prueba_vida_tras_curar() -> void:
	iguales(Curacion.vida_tras_curar(1, 3), 3, "de 1 a 3 (no pasa del máximo)")
	iguales(Curacion.vida_tras_curar(3, 4), 4, "con coraza, de 3 a 4")
	iguales(Curacion.vida_tras_curar(1, 8), 5, "con un máximo mayor, cura exactamente 4")
	iguales(Curacion.vida_tras_curar(2, 8, 2), 4, "la cura es un parámetro (mejorable más adelante)")


func prueba_aviso_de_poca_vida() -> void:
	comprobar(Curacion.debe_avisar(2, false), "con 2 rombos y sin verlo antes, avisa")
	comprobar(Curacion.debe_avisar(1, false), "con 1 rombo (saltó el 2 de un golpe fuerte), avisa")
	comprobar(not Curacion.debe_avisar(3, false), "con 3 rombos no avisa")
	comprobar(not Curacion.debe_avisar(0, false), "muerto no avisa")
	comprobar(not Curacion.debe_avisar(2, true), "ya visto, no vuelve a avisar")


# ══ de prueba_funda ══
const E := EstadoFunda.Estado
const IN := EstadoFunda.Entrada
const R := EstadoFunda.Respuesta


func _funda(estado: EstadoFunda.Estado = E.FUERA) -> EstadoFunda:
	var f := EstadoFunda.new()
	f.estado = estado
	return f


## Avanza «s» segundos en pasos de un fotograma de física.
func _pasar(f: EstadoFunda, s: float, puede := true) -> void:
	var t := 0.0
	while t < s - 0.0001:
		f.avanzar(1.0 / 60.0, puede)
		t += 1.0 / 60.0


func prueba_guardar_y_sacar_con_abajo() -> void:
	var f := _funda()
	iguales(f.pedir(IN.GUARDAR, true), R.CONSUMIDA, "abajo es siempre de la funda")
	iguales(f.estado, E.GUARDANDO, "abajo con las armas fuera empieza a guardar")
	comprobar(not f.armas_en_espalda(), "antes del fotograma de cambio siguen en la mano")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.CAMBIO_GUARDAR) + 0.02)
	comprobar(f.armas_en_espalda(), "pasado el fotograma de cambio ya están en la espalda")
	iguales(f.estado, E.GUARDANDO, "y la transición sigue")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_GUARDAR))
	iguales(f.estado, E.GUARDADAS, "al acabar el clip quedan guardadas")
	f.pedir(IN.GUARDAR, true)
	iguales(f.estado, E.SACANDO, "abajo otra vez empieza a sacar")
	comprobar(f.armas_en_espalda(), "al empezar a sacar siguen en la espalda")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.02)
	iguales(f.estado, E.FUERA, "al acabar de sacar quedan fuera")
	comprobar(not f.armas_en_espalda(), "y en la mano")


func prueba_abajo_durante_la_transicion_se_ignora() -> void:
	var f := _funda()
	f.pedir(IN.GUARDAR, true)
	f.avanzar(0.05, true)
	f.pedir(IN.GUARDAR, true)
	iguales(f.estado, E.GUARDANDO, "la segunda pulsación durante el guardado se ignora (sin búfer)")


func prueba_sin_armas_no_hace_nada() -> void:
	var f := _funda()
	f.tiene_armas = false
	f.pedir(IN.GUARDAR, true)
	iguales(f.estado, E.FUERA, "sin nada equipado abajo no hace nada")
	f.al_cambiar_zona(false, true)
	_pasar(f, 0.1)
	iguales(f.estado, E.FUERA, "ni se guarda solo al entrar en una zona poblada")
	f.tiene_armas = true
	_pasar(f, 0.1)
	iguales(f.estado, E.FUERA, "lo que se ponga dentro de la zona va a la mano (no queda un guardado pendiente)")


func prueba_solo_si_puede_actuar() -> void:
	var f := _funda()
	f.pedir(IN.GUARDAR, false)
	iguales(f.estado, E.FUERA, "en el aire, atacando o rodando, abajo se ignora")
	var g := _funda(E.GUARDADAS)
	iguales(g.pedir(IN.ATACAR, false), R.CONSUMIDA, "atacar en el aire con las armas guardadas no ataca")
	iguales(g.estado, E.GUARDADAS, "ni las saca")


func prueba_atacar_saca_sin_atacar() -> void:
	iguales(_funda().pedir(IN.ATACAR, true), R.PASA, "con las armas fuera, atacar ataca")
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.ATACAR, true), R.CONSUMIDA, "con las armas guardadas, atacar no ataca…")
	iguales(f.estado, E.SACANDO, "…las saca")
	iguales(f.pedir(IN.ATACAR, true), R.CONSUMIDA, "machacar atacar mientras saca no ataca (sin búfer)")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.02)
	iguales(f.pedir(IN.ATACAR, true), R.PASA, "ya fuera, la siguiente pulsación ataca")


func prueba_defender_saca() -> void:
	iguales(_funda().pedir(IN.DEFENDER, true), R.PASA, "con las armas fuera, defender defiende")
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.DEFENDER, true), R.CONSUMIDA, "con las armas guardadas, defender no alza la guardia…")
	iguales(f.estado, E.SACANDO, "…las saca")
	comprobar(not f.permite_guardia(), "mientras saca no hay guardia")
	_pasar(f, EstadoFunda.segundos(EstadoFunda.DURACION_SACAR) + 0.02)
	comprobar(f.permite_guardia(), "al terminar de sacar, si sigue pulsado, ya puede alzarla")
	var g := _funda(E.GUARDANDO)
	iguales(g.pedir(IN.DEFENDER, true), R.CONSUMIDA, "defender mientras guarda se ignora")


func prueba_fijar_fija_y_saca() -> void:
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.FIJAR, true), R.PASA, "fijar con las armas guardadas sigue fijando")
	iguales(f.estado, E.SACANDO, "y además las saca")
	iguales(_funda().pedir(IN.FIJAR, true), R.PASA, "con las armas fuera, fijar solo fija")


func prueba_cancelar_por_el_fotograma_de_cambio() -> void:
	for entrada: EstadoFunda.Entrada in [IN.RODAR, IN.SALTAR, IN.GOLPE]:
		var f := _funda()
		f.pedir(IN.GUARDAR, true)
		f.avanzar(0.05, true)
		iguales(f.pedir(entrada, true), R.PASA, "%s sigue haciendo lo suyo" % IN.keys()[entrada])
		iguales(f.estado, E.FUERA, "%s antes del cambio, al guardar: vuelven a la mano" % IN.keys()[entrada])
		var g := _funda()
		g.pedir(IN.GUARDAR, true)
		_pasar(g, EstadoFunda.segundos(EstadoFunda.CAMBIO_GUARDAR) + 0.03)
		g.pedir(entrada, true)
		iguales(g.estado, E.GUARDADAS, "%s después del cambio, al guardar: quedan guardadas" % IN.keys()[entrada])
		var s := _funda(E.GUARDADAS)
		s.pedir(IN.GUARDAR, true)
		s.avanzar(0.05, true)
		s.pedir(entrada, true)
		iguales(s.estado, E.GUARDADAS, "%s antes del cambio, al sacar: siguen guardadas" % IN.keys()[entrada])


func prueba_golpe_con_las_armas_guardadas() -> void:
	var f := _funda(E.GUARDADAS)
	iguales(f.pedir(IN.GOLPE, true), R.PASA, "el golpe se recibe normal")
	iguales(f.estado, E.GUARDADAS, "y las armas siguen guardadas")
	f.pedir(IN.RODAR, true)
	iguales(f.estado, E.GUARDADAS, "la voltereta con las armas guardadas no las saca")


func prueba_guardado_automatico() -> void:
	var f := _funda()
	f.al_cambiar_zona(false, true)
	f.avanzar(1.0 / 60.0, false)
	iguales(f.estado, E.FUERA, "al entrar en una zona poblada en el aire, espera")
	f.avanzar(1.0 / 60.0, true)
	iguales(f.estado, E.GUARDANDO, "en cuanto puede, guarda con el clip")
	_pasar(f, 1.0)
	f.pedir(IN.GUARDAR, true)
	_pasar(f, 1.0)
	iguales(f.estado, E.FUERA, "dentro de la zona puede sacarlas")
	_pasar(f, 1.0)
	iguales(f.estado, E.FUERA, "y no se le vuelven a guardar solas mientras no salga")
	f.al_cambiar_zona(true, false)
	_pasar(f, 0.5)
	iguales(f.estado, E.FUERA, "al salir no pasa nada")
	var g := _funda(E.GUARDADAS)
	g.al_cambiar_zona(true, false)
	_pasar(g, 0.5)
	iguales(g.estado, E.GUARDADAS, "al salir no se sacan solas")


func prueba_al_instante() -> void:
	var f := _funda(E.SACANDO)
	f.guardar_al_instante()
	iguales(f.estado, E.GUARDADAS, "guardar al instante (aparecer dentro de una zona poblada)")
	f.sacar_al_instante()
	iguales(f.estado, E.FUERA, "sacar al instante (reaparecer)")
	f.tiene_armas = false
	f.guardar_al_instante()
	iguales(f.estado, E.FUERA, "sin armas no se guarda nada ni al instante")


func prueba_quitarse_las_armas() -> void:
	var f := _funda(E.GUARDADAS)
	f.cambiar_equipo(false)
	iguales(f.estado, E.FUERA, "quitárselo todo deja la funda fuera")
	var g := _funda(E.GUARDADAS)
	g.cambiar_equipo(true)
	iguales(g.estado, E.GUARDADAS, "cambiar de arma con las armas guardadas: lo nuevo va a la espalda")
