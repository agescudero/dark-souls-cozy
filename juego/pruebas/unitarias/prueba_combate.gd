extends "res://pruebas/prueba.gd"
## Reglas de combate sin escena: Devolucion, PulsacionEsquivar, Percepcion y TacticaFlanqueo.


# ══ de prueba_devolucion ══
const O := Vector3.ZERO
const FRENTE := Vector3.FORWARD  # -Z; la derecha del caballero es +X


## Punto a «d» metros en horizontal, «grados» a la derecha (+) o izquierda (−) del frente.
func _a(grados: float, d: float, y := 0.0) -> Vector3:
	var r := deg_to_rad(grados)
	return Vector3(sin(r) * d, y, -cos(r) * d)


## Troncos rodantes (ReglasTronco): a quién toca uno que va de s = 4,0 a 4,1.
func prueba_tronco_toca() -> void:
	comprobar(ReglasTronco.toca(4.3, 0.0, 0.0, 4.0, 4.1, 2.0), "de pie en la calle, le toca")
	comprobar(ReglasTronco.toca(4.0, 1.2, 0.0, 4.0, 4.1, 2.0), "con medio cuerpo en la calle, también")
	comprobar(not ReglasTronco.toca(4.0, 1.3, 0.0, 4.0, 4.1, 2.0), "fuera de la calle, no")
	comprobar(not ReglasTronco.toca(5.0, 0.0, 0.0, 4.0, 4.1, 2.0), "por delante, todavía no")
	comprobar(not ReglasTronco.toca(3.2, 0.0, 0.0, 4.0, 4.1, 2.0), "ya pasado, no")
	comprobar(not ReglasTronco.toca(4.0, 0.0, 0.4, 4.0, 4.1, 2.0), "saltando (pies a 0,4), no")
	comprobar(ReglasTronco.toca(4.0, 0.0, 0.3, 4.0, 4.1, 2.0), "con los pies a 0,3, sí")
	comprobar(ReglasTronco.toca(4.0, 0.0, 0.4, 4.0, 4.1, 2.0, 0.5), "a un esqueleto le pilla hasta arriba del tronco")
	comprobar(not ReglasTronco.toca(4.0, 0.0, -3.0, 4.0, 4.1, 2.0), "muy por debajo (el tronco va por arriba), no")
	comprobar(not ReglasTronco.toca(-0.45, 0.0, 0.0, 0.0, 0.1, 2.0), "quien empuja, detrás del arranque, no")
	comprobar(ReglasTronco.toca(0.0, 0.0, 0.0, 0.0, 0.1, 2.0), "en el mismo arranque, sí")


func prueba_tronco_busca_calle() -> void:
	var calles := PackedFloat32Array([125.0, 120.0])
	var elegir := func(p: Vector2, vz: float) -> int:
		return ReglasTronco.elegir_calle(p, vz, calles, 36.3, 5.0, 0.8, 2.0, 2.0)
	iguales(elegir.call(Vector2(46, 125.5), 0.0), 0, "parado en la calle 125")
	iguales(elegir.call(Vector2(46, 119.0), 0.0), 1, "parado en la calle 120")
	iguales(elegir.call(Vector2(46, 129.0), 0.0), -1, "lejos de las dos y quieto: alternan")
	iguales(elegir.call(Vector2(46, 129.0), -2.7), 0, "subiendo desde el sur: a donde va a estar (z 123,6)")
	iguales(elegir.call(Vector2(46, 124.5), -2.7), 1, "a punto de salir de la 125: la siguiente")
	iguales(elegir.call(Vector2(46, 126.0), 3.8), 0, "si se va fuera, cuenta dónde está")
	iguales(ReglasTronco.golpes_de_cuna(1.4), 1, "un golpe flojo de cuña")
	iguales(ReglasTronco.golpes_de_cuna(Golpe.ROMPE_DE_UNA), 2, "uno fuerte vale por dos")


func prueba_tronco_primero_espera() -> void:
	var calles := PackedFloat32Array([125.0, 120.0])
	var espera := func(z: float, vz: float) -> bool:
		return ReglasTronco.conviene_esperar(z, vz, calles, 2.74)
	comprobar(not espera.call(129.5, 0.0), "quieto: tira ya")
	comprobar(espera.call(129.5, -2.66), "con coraza aún no habría llegado a la 120: espera")
	comprobar(not espera.call(127.3, -2.66), "ya coinciden en la 120: tira")
	comprobar(not espera.call(129.5, -3.8), "con túnica ya coinciden: tira")
	comprobar(not espera.call(118.0, -2.66), "las dos calles atrás: tira")
	comprobar(espera.call(115.0, 2.66), "lo mismo viniendo del norte: aún no habría llegado a la 120")


func prueba_cono() -> void:
	comprobar(Devolucion.valido(O, FRENTE, _a(59.0, 5.0), true), "a 59° del frente vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(61.0, 5.0), true), "a 61° del frente no vale")
	comprobar(Devolucion.valido(O, FRENTE, _a(-59.0, 5.0), true), "a 59° a la izquierda vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(180.0, 3.0), true), "a la espalda no vale")
	comprobar(Devolucion.valido(O, FRENTE, _a(0.0, 14.9), true), "a 14,9 m vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(0.0, 15.1), true), "a 15,1 m no vale")
	comprobar(Devolucion.valido(O, FRENTE, _a(10.0, 6.0, 2.5), true), "subido a un pilar (la altura no cuenta) vale")
	comprobar(not Devolucion.valido(O, FRENTE, _a(0.0, 5.0), false), "tapado por un muro no vale")


func prueba_eleccion() -> void:
	var cerca := _a(30.0, 3.0)
	var lejos := _a(-10.0, 8.0)
	var fuera := _a(90.0, 1.0)
	var c: Array[Vector3] = [lejos, cerca, fuera]
	var v: Array[bool] = [true, true, true]
	iguales(Devolucion.elegir(O, FRENTE, c, v), 1, "sin fijado: el más cercano dentro del cono")
	iguales(Devolucion.elegir(O, FRENTE, c, v, 0), 0, "el lejano fijado: va al fijado")
	iguales(Devolucion.elegir(O, FRENTE, c, v, 2), 1, "fijado fuera del cono: el más cercano")
	var v2: Array[bool] = [true, false, true]
	iguales(Devolucion.elegir(O, FRENTE, c, v2), 0, "el cercano tapado: el siguiente")
	var nadie: Array[Vector3] = [fuera, _a(0.0, 20.0)]
	var vn: Array[bool] = [true, true]
	iguales(Devolucion.elegir(O, FRENTE, nadie, vn), -1, "nadie válido: −1 (rebote)")
	var vacia: Array[Vector3] = []
	var vv: Array[bool] = []
	iguales(Devolucion.elegir(O, FRENTE, vacia, vv), -1, "sin enemigos: −1")


func prueba_rebote() -> void:
	# Llega desde la izquierda del caballero (viaja hacia +X y hacia él): sale por la derecha.
	var desde_izq := Vector3(0.6, 0.0, 0.8).normalized()
	var r := Devolucion.rebote(FRENTE, desde_izq, 0.5)
	casi(rad_to_deg(r.angle_to(FRENTE)), 45.0, "sale a 45° del frente")
	comprobar(r.x > 0.0, "llega desde la izquierda: sale por la derecha (%s)" % r)
	casi(r.y, 0.0, "el rebote es horizontal")
	casi(r.length(), 1.0, "dirección unitaria")
	var r2 := Devolucion.rebote(FRENTE, Vector3(-0.6, -0.1, 0.8), 0.5)
	comprobar(r2.x < 0.0, "llega desde la derecha: sale por la izquierda (%s)" % r2)
	casi(rad_to_deg(r2.angle_to(FRENTE)), 45.0, "también a 45°")
	var izq := Devolucion.rebote(FRENTE, Vector3.BACK, 0.2)
	var der := Devolucion.rebote(FRENTE, Vector3.BACK, 0.8)
	comprobar(izq.x < 0.0 and der.x > 0.0, "de frente exacto: el lado lo decide el azar (%s, %s)" % [izq, der])
	casi(rad_to_deg(izq.angle_to(FRENTE)), 45.0, "de frente, también a 45°")
	# Con otro frente (mirando a +X), el resultado gira con él.
	var r3 := Devolucion.rebote(Vector3.RIGHT, Vector3(-0.8, 0.0, 0.6), 0.5)
	casi(rad_to_deg(r3.angle_to(Vector3.RIGHT)), 45.0, "mirando a +X, a 45° de su frente")
	comprobar(r3.z > 0.0, "mirando a +X, llega desde su izquierda (−Z): sale por su derecha (+Z) (%s)" % r3)


# ══ de prueba_pulsacion_esquivar ══
const DT := 1.0 / 60.0


## Mantiene el botón «segundos» y lo suelta. Devuelve [voltereta al soltar, mantenido justo antes de soltar].
func _pulsar(p: PulsacionEsquivar, segundos: float) -> Array[bool]:
	var voltereta := p.actualizar(true, DT)
	var t := 0.0
	while t + DT <= segundos + 0.0001:
		voltereta = p.actualizar(true, DT) or voltereta
		t += DT
	var mantenido := p.mantenido
	voltereta = p.actualizar(false, DT) or voltereta
	return [voltereta, mantenido]


func prueba_pulsacion_corta() -> void:
	var p := PulsacionEsquivar.new()
	var r := _pulsar(p, 0.1)
	comprobar(r[0], "0,1 s pulsado: voltereta al soltar")
	comprobar(not r[1], "0,1 s pulsado: no llega a ser carrera")
	r = _pulsar(p, 0.0)
	comprobar(r[0], "pulsar y soltar en el fotograma siguiente: voltereta")


func prueba_mantener() -> void:
	var p := PulsacionEsquivar.new()
	comprobar(not p.actualizar(true, DT), "al pulsar no sale nada todavía")
	var t := 0.0
	while t < 0.2:
		comprobar(not p.actualizar(true, DT), "mientras se mantiene no hay voltereta")
		t += DT
	comprobar(not p.mantenido, "a los 0,2 s aún no es carrera")
	while t < 0.3:
		p.actualizar(true, DT)
		t += DT
	comprobar(p.mantenido, "a los 0,3 s ya es carrera")
	comprobar(not p.actualizar(false, DT), "soltar tras mantener no hace voltereta")
	comprobar(not p.mantenido, "al soltar deja de ser carrera")


func prueba_umbral() -> void:
	var p := PulsacionEsquivar.new()
	iguales(p.umbral, 0.25, "el umbral es 0,25 s")
	comprobar(_pulsar(p, 0.2)[0], "0,2 s: voltereta")
	comprobar(not _pulsar(p, 0.27)[0], "0,27 s: carrera, sin voltereta")


func prueba_descartar() -> void:
	var p := PulsacionEsquivar.new()
	p.actualizar(true, DT)
	p.actualizar(true, DT)
	p.descartar()  # p. ej., se abrió un menú con el botón pulsado
	comprobar(not p.mantenido, "descartada, no es carrera")
	var t := 0.0
	while t < 0.5:
		p.actualizar(true, DT)
		t += DT
	comprobar(not p.mantenido, "si se sigue manteniendo tras descartar, tampoco")
	comprobar(not p.actualizar(false, DT), "y al soltar no hay voltereta fantasma")
	comprobar(_pulsar(p, 0.1)[0], "la siguiente pulsación vuelve a funcionar")


# ══ de prueba_percepcion ══
func prueba_cono_percepcion() -> void:
	var o := Vector3.ZERO
	var frente := Vector3(0, 0, 1)
	var a59 := Vector3(sin(deg_to_rad(59.0)), 0, cos(deg_to_rad(59.0))) * 3.0
	var a61 := Vector3(sin(deg_to_rad(61.0)), 0, cos(deg_to_rad(61.0))) * 3.0
	comprobar(Percepcion.en_cono(o, frente, a59, 60.0, 7.0), "a 59° del frente y 3 m, dentro del cono")
	comprobar(not Percepcion.en_cono(o, frente, a61, 60.0, 7.0), "a 61° del frente, fuera")
	comprobar(not Percepcion.en_cono(o, frente, -a59, 60.0, 7.0), "por la espalda, fuera")
	comprobar(Percepcion.en_cono(o, frente, Vector3(0, 0, 6.99), 60.0, 7.0), "de frente a 6,99 m, dentro")
	comprobar(not Percepcion.en_cono(o, frente, Vector3(0, 0, 7.01), 60.0, 7.0), "de frente a 7,01 m, fuera (alcance)")
	comprobar(Percepcion.en_cono(o, frente, Vector3(0, 2.05, 5.0), 60.0, 7.0), "la altura no cuenta (desde un pilar)")
	comprobar(Percepcion.en_cono(Vector3(10, 0, 0), Vector3(-1, 0, 0), Vector3(8, 0, 0.5), 60.0, 7.0),
			"funciona en cualquier posición y frente")


func prueba_oido() -> void:
	comprobar(not Percepcion.oye(0.1, 0), "ruido 0 es silencio: ni pegado se oye")
	comprobar(Percepcion.oye(4.24, 8), "radio 8 se oye a 4,24 m")
	comprobar(not Percepcion.oye(4.26, 8), "radio 8 no se oye a 4,26 m")
	comprobar(Percepcion.oye(6.24, 12), "radio 12 se oye a 6,24 m")
	comprobar(not Percepcion.oye(6.26, 12), "radio 12 no se oye a 6,26 m")
	iguales(Percepcion.RUIDO_TROTE, 8, "trotar: radio 8")
	iguales(Percepcion.RUIDO_CARRERA, 12, "correr: radio 12")
	iguales(Percepcion.RUIDO_EXPLOSION, 8, "explosión: radio 8")
	iguales(Percepcion.MULT_FURTIVO, 2, "el golpe furtivo hace el doble")


func prueba_distraido() -> void:
	comprobar(Percepcion.oye(2.12, 8, true), "distraído: el trote (radio 8) se oye a 2,12 m")
	comprobar(not Percepcion.oye(2.6, 8, true), "distraído: desde el borde de la cornisa (2,6 m) no oye trotar")
	comprobar(Percepcion.oye(2.6, 8, false), "sin estar distraído, a 2,6 m sí oye trotar")
	comprobar(Percepcion.oye(3.1, 12, true), "distraído: esprintar sí se oye a 3,1 m")
	casi(Percepcion.vista(7.0, true), 1.5, "distraído: ve a 1,5 m")
	casi(Percepcion.vista(7.0, false), 7.0, "sin distraerse, su vista de siempre")
	casi(Percepcion.vista(1.0, true), 1.0, "distraerse nunca amplía la vista")


func prueba_ruido_jugador() -> void:
	var vc := 1.06  # andar con coraza y escudo
	iguales(Percepcion.ruido_jugador(0.0, vc, true, false, false, false), 0, "quieto: sin ruido")
	iguales(Percepcion.ruido_jugador(1.06, vc, true, false, false, false), 0, "andando: sin ruido")
	iguales(Percepcion.ruido_jugador(1.33, vc, true, false, false, false), 0, "con la guardia alzada (0,5 × correr): sin ruido")
	iguales(Percepcion.ruido_jugador(2.66, vc, true, false, false, false), 8, "trotando: 8")
	iguales(Percepcion.ruido_jugador(1.0, vc, true, true, false, false), 8, "rodando: 8")
	iguales(Percepcion.ruido_jugador(0.0, vc, true, false, false, true), 8, "aterrizando: 8")
	iguales(Percepcion.ruido_jugador(3.7, vc, true, false, true, false), 12, "corriendo: 12")
	iguales(Percepcion.ruido_jugador(3.0, vc, false, false, false, false), 0, "en el aire: sin ruido hasta aterrizar")
	iguales(Percepcion.ruido_jugador(3.7, vc, false, false, true, true), 12, "corriendo manda sobre aterrizar")


func prueba_vistazos_ciclo() -> void:
	var c := ConductaVistazos.new(4.0, 0.6, 2.5, 0.5)
	var base := 0.0
	var alterna := deg_to_rad(135.0)
	iguales(c.fase, ConductaVistazos.Fase.BASE, "empieza mirando a la base")
	casi(c.mirada(base, alterna), base, "en la base, mira a la base")
	var avisos := 0
	var t := 0.0
	var paso := 1.0 / 60.0
	var cambios: Array[float] = []
	var fase_antes := c.fase
	while t < 4.0 + 0.6 + 0.5 + 2.5 + 0.5 + 4.0 + 0.6 + 0.01:
		if c.avanzar(paso):
			avisos += 1
		t += paso
		if c.fase != fase_antes:
			cambios.append(t)
			fase_antes = c.fase
		if c.fase == ConductaVistazos.Fase.AVISO:
			var m := c.mirada(base, alterna)
			comprobar(m > 0.0 and m < deg_to_rad(25.0), "en el aviso gira un poco hacia la alterna (%.1f°)" % rad_to_deg(m))
	casi(cambios[0], 4.0, "4,0 s mirando a la base", 0.02)
	casi(cambios[1], 4.6, "0,6 s de aviso", 0.02)
	casi(cambios[2], 5.1, "giro de ida", 0.02)
	casi(cambios[3], 7.6, "2,5 s mirando a la alterna", 0.02)
	casi(cambios[4], 8.1, "giro de vuelta y otra vez la base", 0.02)
	iguales(avisos, 2, "un aviso por cada giro hacia la alterna (dos ciclos), ninguno en la vuelta")


func prueba_vistazos_miradas() -> void:
	var c := ConductaVistazos.new(1.0, 0.5, 1.0, 0.5)
	var base := deg_to_rad(-135.0)
	var alterna := deg_to_rad(45.0)
	c.avanzar(1.01)
	iguales(c.fase, ConductaVistazos.Fase.AVISO, "tras la base, el aviso")
	c.avanzar(0.5)
	iguales(c.fase, ConductaVistazos.Fase.IDA, "tras el aviso, el giro de ida")
	casi(c.mirada(base, alterna), alterna, "en la ida, a la alterna")
	c.avanzar(0.5)
	iguales(c.fase, ConductaVistazos.Fase.ALTERNA, "mirando a la alterna")
	c.avanzar(1.0)
	iguales(c.fase, ConductaVistazos.Fase.VUELTA, "giro de vuelta")
	casi(c.mirada(base, alterna), base, "en la vuelta, a la base")
	c.reiniciar()
	iguales(c.fase, ConductaVistazos.Fase.BASE, "reiniciar vuelve a la base")
	casi(c.t, 0.0, "y con el reloj a cero")


# ══ de prueba_tactica_flanqueo ══
func prueba_punto_de_flanco() -> void:
	var caballero := Vector2(34, 27)
	var frontal := Vector2(34, 20)  # F1 al norte
	var este := TacticaFlanqueo.punto_de_flanco(caballero, frontal, 1.0, 2.2)
	var oeste := TacticaFlanqueo.punto_de_flanco(caballero, frontal, -1.0, 2.2)
	casi(este.x, 36.2, "el lado +1 cae al este con el frontal al norte", 0.001)
	casi(este.y, 27.0, "y a la altura del caballero", 0.001)
	casi(oeste.x, 31.8, "el lado -1 cae al oeste", 0.001)
	casi(este.distance_to(caballero), 2.2, "a 2,2 m del caballero", 0.001)
	# Perpendicular al eje caballero → F1, con cualquier orientación.
	for f: Vector2 in [Vector2(40, 20), Vector2(30, 33), Vector2(34, 27.5)]:
		var p := TacticaFlanqueo.punto_de_flanco(caballero, f, 1.0, 2.2)
		casi((p - caballero).normalized().dot((f - caballero).normalized()), 0.0, "perpendicular al eje hacia %s" % f, 0.001)
	# Sin eje (frontal encima del caballero) no falla y mantiene la distancia.
	var sin_eje := TacticaFlanqueo.punto_de_flanco(caballero, caballero, 1.0, 2.2)
	casi(sin_eje.distance_to(caballero), 2.2, "sin eje sigue a 2,2 m", 0.001)


func prueba_cadencia_de_grupo() -> void:
	var vacio: Array[float] = []
	comprobar(TacticaFlanqueo.grupo_permite(vacio, 0.9), "sin compañeros se puede atacar")
	comprobar(not TacticaFlanqueo.grupo_permite([0.5, 99.0] as Array[float], 0.9), "un compañero atacó hace 0,5 s: no")
	comprobar(TacticaFlanqueo.grupo_permite([0.9, 5.0] as Array[float], 0.9), "a los 0,9 s ya se puede")
	comprobar(TacticaFlanqueo.grupo_permite([0.1] as Array[float], 0.0), "con cadencia 0 siempre")


## La fila de la franja (PatrullaCarril, tarea zona-troncos): va y viene, pelea con histéresis y no sale de la franja.
func prueba_patrulla_en_franja() -> void:
	var en := func(t: float) -> Vector2: return PatrullaCarril.centro_en(t, 49.0, 1.5, 1.0, 1.0)
	iguales(en.call(0.0), Vector2(49.0, -1.0), "sale del centro hacia el oeste")
	iguales(en.call(2.0), Vector2(47.5, 0.0), "se para en el extremo oeste")
	iguales(en.call(4.0), Vector2(49.0, 1.0), "vuelve hacia el este")
	iguales(en.call(6.0), Vector2(50.5, 0.0), "se para en el extremo este")
	iguales(en.call(8.0), Vector2(49.0, -1.0), "y repite cada 8 s")
	var r := func(p: Vector2, v: Vector2) -> Vector2: return PatrullaCarril.recortar(p, v, 115.5, 0.75, 43.5, 54.5)
	iguales(r.call(Vector2(49, 115.5), Vector2(1, 1)), Vector2(1, 1), "dentro de la franja se mueve libre")
	iguales(r.call(Vector2(49, 116.25), Vector2(1, 1)), Vector2(1, 0), "en el borde no sale")
	iguales(r.call(Vector2(54.5, 115.5), Vector2(1, -1)), Vector2(0, -1), "ni por el extremo")
	iguales(r.call(Vector2(49, 117.0), Vector2(0, 0.5)), Vector2(0, -1), "empujado fuera, vuelve")
	comprobar(PatrullaCarril.pelea(false, 3.9, 4.0, 5.0) and not PatrullaCarril.pelea(false, 4.1, 4.0, 5.0),
			"deja la fila a 4 m")
	comprobar(PatrullaCarril.pelea(true, 4.9, 4.0, 5.0) and not PatrullaCarril.pelea(true, 5.1, 4.0, 5.0),
			"y vuelve a ella a 5 m")
