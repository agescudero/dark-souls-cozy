extends "res://pruebas/prueba.gd"
## Planes y tácticas de enemigos y aldeanos: PlanVuelo, PlanEsquinas, PlanEscolta, PlanDisparos y PlanRutina.


# ══ de prueba_plan_vuelo ══
const A := Vector3(0, 0, 0)
const B := Vector3(8, 2.2, 0)


func prueba_suavizado() -> void:
	casi(PlanVuelo.suavizado(0.0), 0.0, "empieza en 0")
	casi(PlanVuelo.suavizado(1.0), 1.0, "acaba en 1")
	casi(PlanVuelo.suavizado(0.5), 0.5, "a la mitad, la mitad")
	comprobar(PlanVuelo.suavizado(0.1) < 0.1, "arranca despacio", str(PlanVuelo.suavizado(0.1)))
	comprobar(PlanVuelo.suavizado(0.9) > 0.9, "frena despacio", str(PlanVuelo.suavizado(0.9)))
	# Velocidad nula en los extremos: el primer paso minúsculo apenas se mueve.
	comprobar(PlanVuelo.suavizado(0.01) < 0.00001, "velocidad casi nula al salir", str(PlanVuelo.suavizado(0.01)))
	# Monótona: nunca retrocede.
	var antes := 0.0
	var sube := true
	for i in 101:
		var v := PlanVuelo.suavizado(i / 100.0)
		sube = sube and v >= antes
		antes = v
	comprobar(sube, "siempre avanza")


func prueba_extremos_exactos() -> void:
	comprobar(PlanVuelo.posicion(A, B, 0.0).is_equal_approx(A), "sale de donde está")
	comprobar(PlanVuelo.posicion(A, B, 1.0).is_equal_approx(B), "llega a donde va (con la altura)")


func prueba_arco_y_subida_a_mitad() -> void:
	var m := PlanVuelo.posicion(A, B, 0.5, 1.0)
	var recta := A.lerp(B, 0.5)
	casi(m.y - recta.y, PlanVuelo.SUBIDA, "sube 0,4 m a mitad de camino")
	# El arco es perpendicular al avance (aquí, el eje z) y mide 1,2 m.
	casi(absf(m.z - recta.z), PlanVuelo.ARCO, "se desvía 1,2 m de lado a mitad de camino")
	casi(m.x - recta.x, 0.0, "sin desviarse a lo largo del avance")
	var otro := PlanVuelo.posicion(A, B, 0.5, -1.0)
	casi(otro.z, -m.z, "el otro lado, simétrico")


func prueba_vuelo_corto_encoge_el_arco() -> void:
	var corto := PlanVuelo.posicion(A, Vector3(1, 0, 0), 0.5)
	comprobar(absf(corto.z) < 0.5, "a 1 m no se desvía 1,2 m", str(corto.z))


func prueba_sin_movimiento() -> void:
	comprobar(PlanVuelo.posicion(A, A, 0.5).is_equal_approx(A), "origen = destino: se queda")


func prueba_clip_segun_direccion() -> void:
	iguales(PlanVuelo.clip_para(Vector2(0, 1), 3.0, &"flotar"), &"flotar_avanzar", "hacia delante")
	iguales(PlanVuelo.clip_para(Vector2(0, -1), 3.0, &"flotar"), &"flotar_atras", "hacia atrás")
	iguales(PlanVuelo.clip_para(Vector2(1, 0), 3.0, &"flotar"), &"flotar_der", "a su derecha")
	iguales(PlanVuelo.clip_para(Vector2(-1, 0), 3.0, &"flotar"), &"flotar_izq", "a su izquierda")
	iguales(PlanVuelo.clip_para(Vector2(0, 1), 0.2, &"flotar_avanzar"), &"flotar", "casi parado: flotar")
	iguales(PlanVuelo.clip_para(Vector2.ZERO, 3.0, &"flotar_avanzar"), &"flotar", "sin dirección: flotar")


func prueba_clip_no_parpadea() -> void:
	# Diagonal casi exacta: el que ya suena aguanta.
	var dir := Vector2(0.72, 0.69)  # gana «der» por poco
	iguales(PlanVuelo.clip_para(dir, 3.0, &"flotar_avanzar"), &"flotar_avanzar", "aguanta el clip actual")
	iguales(PlanVuelo.clip_para(dir, 3.0, &"flotar_der"), &"flotar_der", "y el otro, el suyo")
	iguales(PlanVuelo.clip_para(Vector2(1, 0.1), 3.0, &"flotar_avanzar"), &"flotar_der", "si la diferencia es grande, cambia")


# ══ de prueba_plan_esquinas ══
const E: Array[Vector2] = [Vector2(-6, -6), Vector2(6, -6), Vector2(6, 6), Vector2(-6, 6)]  ## P1 NO, P2 NE, P3 SE, P4 SO


func _plan() -> PlanEsquinas:
	return PlanEsquinas.new(E, 4.0)


func _azar() -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = 7
	return r


func prueba_orden_con_la_primera_mas_lejana() -> void:
	var p := _plan()
	var cab := Vector2(5, 5)  # junto a P3: la más lejana es P1
	iguales(p.siguiente(true, cab, _azar()), 0, "la primera es la más alejada del caballero")
	cab = Vector2(0, 0)
	iguales(p.siguiente(true, cab, _azar()), 1, "luego P2")
	iguales(p.siguiente(true, cab, _azar()), 2, "luego P3")
	iguales(p.siguiente(true, cab, _azar()), 3, "luego P4")
	iguales(p.siguiente(true, cab, _azar()), 0, "y vuelta a P1")


func prueba_azar_sin_repetir_y_con_diagonales() -> void:
	var p := _plan()
	var r := _azar()
	var antes := -1
	var sin_repetir := true
	var diagonales := 0
	for i in 200:
		var s := p.siguiente(false, Vector2(0, 0), r)
		if s == antes:
			sin_repetir = false
		if antes >= 0 and PlanEsquinas.es_diagonal(antes, s):
			diagonales += 1
		antes = s
	comprobar(sin_repetir, "nunca repite esquina")
	comprobar(diagonales > 20, "hay diagonales", str(diagonales))


func prueba_salto_a_menos_de_4_m() -> void:
	var p := _plan()
	var cab := Vector2(6, -6)  # encima de P2
	p.ultima = 0
	iguales(p.siguiente(true, cab, _azar()), 2, "en orden: P2 tiene al caballero encima, salta a P3")
	var r := _azar()
	for i in 100:
		p.ultima = 0
		var s := p.siguiente(false, cab, r)
		comprobar(s != 1, "al azar nunca va a la que tiene al caballero cerca", str(s))
		comprobar(s != 0, "ni repite")


func prueba_todas_cerca_va_a_la_mas_lejana() -> void:
	var p := PlanEsquinas.new(E, 100.0)  # con 100 m todas están «cerca»
	p.ultima = 0
	var s := p.siguiente(true, Vector2(5, 5), _azar())
	iguales(s, 0, "se cuelga en ninguna: elige la más lejana al caballero")


func prueba_diagonal() -> void:
	comprobar(PlanEsquinas.es_diagonal(0, 2), "P1–P3")
	comprobar(PlanEsquinas.es_diagonal(3, 1), "P4–P2")
	comprobar(not PlanEsquinas.es_diagonal(0, 1), "P1–P2 es un lado")
	comprobar(not PlanEsquinas.es_diagonal(0, 3), "P1–P4 es un lado")


# ══ de prueba_plan_escolta ══
func prueba_puesto_de_los_escoltas() -> void:
	var mago := Vector2(20, 19.7)
	var caballero := Vector2(20, 26)  # al sur: el mago le mira de frente
	var l4 := PlanEscolta.punto(mago, caballero, 1.0)
	var l5 := PlanEscolta.punto(mago, caballero, -1.0)
	casi(l4.y, 19.7 + 1.7, "1,7 m por delante del mago (hacia el caballero)", 0.001)
	casi(l5.y, 19.7 + 1.7, "los dos, a la misma altura", 0.001)
	comprobar(l4.x < 20.0 and l5.x > 20.0, "L4 al oeste y L5 al este: el caballero, mirando al norte, ve a L4 a su izquierda")
	casi(absf(l4.x - 20.0), 1.4, "1,4 m a un lado", 0.001)
	casi(l4.distance_to(l5), 2.8, "entre los dos, 2,8 m", 0.001)


func prueba_puesto_sigue_al_caballero() -> void:
	var mago := Vector2(15, 14.4)
	var caballero := Vector2(25, 14.4)  # ahora está al este
	var l4 := PlanEscolta.punto(mago, caballero, 1.0)
	casi(l4.x, 15.0 + 1.7, "por delante, hacia el este", 0.001)
	casi(l4.distance_to(mago), sqrt(1.7 * 1.7 + 1.4 * 1.4), "a la misma distancia del mago", 0.001)
	var sobre := PlanEscolta.punto(mago, mago, 1.0)
	comprobar(sobre.is_finite(), "con el caballero encima, no revienta")


func prueba_cuando_pelean() -> void:
	var mago := Vector2(20, 12.3)
	comprobar(not PlanEscolta.pelea(mago, Vector2(20, 24)), "lejos del mago no pelean")
	comprobar(not PlanEscolta.pelea(mago, Vector2(20, 16.9)), "a 4,6 m aún no")
	comprobar(PlanEscolta.pelea(mago, Vector2(20, 16.7)), "a 4,4 m sí")


# ══ de prueba_plan_disparos ══
func prueba_punto_de_mira() -> void:
	var c := Vector3(10, 2, 20)
	var v := Vector3(3, 0, -4)
	var sin := PlanDisparos.punto_de_mira(c, v, 1.0, 0.0)
	comprobar(sin.is_equal_approx(c), "sin adelanto apunta a donde está")
	var con := PlanDisparos.punto_de_mira(c, v, 1.0, 0.7)
	casi(con.x, 12.1, "con adelanto 0,7 y 1 s de vuelo, 2,1 m por delante en x", 0.001)
	casi(con.z, 17.2, "y en z", 0.001)
	casi(con.y, 2.0, "la altura no se toca", 0.001)
	var quieto := PlanDisparos.punto_de_mira(c, Vector3.ZERO, 1.0, 0.7)
	comprobar(quieto.is_equal_approx(c), "quieto, apunta a donde está")
	var tope := PlanDisparos.punto_de_mira(c, v, 1.0, 5.0)
	casi(tope.x, 13.0, "el adelanto no pasa de 1", 0.001)


func prueba_salva() -> void:
	var t := PlanDisparos.instantes_de_salva(3, 0.15)
	comprobar(t.size() == 3, "un instante por tirador")
	casi(t[0], 0.0, "el primero a la vez", 0.0001)
	casi(t[1], 0.15, "el segundo a los 0,15 s", 0.0001)
	casi(t[2], 0.30, "el tercero a los 0,30 s", 0.0001)
	comprobar(not PlanDisparos.toca_salva(2.9, 3.0), "a los 2,9 s aún no")
	comprobar(PlanDisparos.toca_salva(3.0, 3.0), "a los 3,0 s sí")


func prueba_turnos() -> void:
	var vivos: Array[bool] = [true, true, true]
	var linea: Array[bool] = [true, true, true]
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, -1) == 0, "el primer turno es del primero")
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, 0) == 1, "rota al siguiente")
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, 2) == 0, "da la vuelta")
	linea = [true, false, true]
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, 0) == 2, "salta al que tiene la línea tapada")
	vivos = [true, false, true]
	linea = [true, true, true]
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, 0) == 2, "salta al muerto")
	linea = [false, true, false]
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, 0) == -1, "nadie con línea: espera")
	vivos = [false, false, false]
	comprobar(PlanDisparos.siguiente_turno(vivos, [true, true, true] as Array[bool], -1) == -1, "todos muertos: nadie")
	linea = [true, true, true]
	vivos = [true, false, false]
	comprobar(PlanDisparos.siguiente_turno(vivos, linea, 0) == 0, "con un solo vivo, vuelve a ser él")


func prueba_intervalo_por_vivos() -> void:
	var tabla := PackedFloat32Array([1.8, 2.0, 2.4])  # con 1, 2 y 3 vivos
	casi(PlanDisparos.intervalo_por_vivos(3, tabla, 9.0), 2.4, "con tres vivos, 2,4 s", 0.0001)
	casi(PlanDisparos.intervalo_por_vivos(2, tabla, 9.0), 2.0, "con dos, 2,0 s", 0.0001)
	casi(PlanDisparos.intervalo_por_vivos(1, tabla, 9.0), 1.8, "con uno, 1,8 s", 0.0001)
	casi(PlanDisparos.intervalo_por_vivos(5, tabla, 9.0), 2.4, "con más de los previstos, el último valor", 0.0001)
	casi(PlanDisparos.intervalo_por_vivos(3, PackedFloat32Array(), 2.0), 2.0, "sin tabla, el intervalo de siempre", 0.0001)


# ══ de prueba_plan_rutina ══
func _act(nombre: StringName, fase: int, puesto: StringName, peso: float) -> ActividadAldeano:
	var a := ActividadAldeano.new()
	a.nombre = nombre
	a.fase = fase
	a.puesto = puesto
	a.peso = peso
	return a


func prueba_fases() -> void:
	iguales(PlanRutina.fase_siguiente(PlanRutina.Fase.TRABAJO), PlanRutina.Fase.DESCANSO, "trabajo → descanso")
	iguales(PlanRutina.fase_siguiente(PlanRutina.Fase.CHARLA), PlanRutina.Fase.TRABAJO, "la charla cierra el ciclo")
	casi(PlanRutina.duracion_fase(PlanRutina.Fase.TRABAJO, 0.0), 40.0, "trabajo dura 40 s como mínimo")
	casi(PlanRutina.duracion_fase(PlanRutina.Fase.TRABAJO, 1.0), 90.0, "y 90 s como máximo")
	casi(PlanRutina.duracion_fase(PlanRutina.Fase.COMIDA, 2.0), 20.0, "una tirada fuera de rango se recorta")


func prueba_elegir_por_peso() -> void:
	var lista: Array[ActividadAldeano] = [
		_act(&"a", PlanRutina.Fase.TRABAJO, &"", 1.0),
		_act(&"b", PlanRutina.Fase.TRABAJO, &"", 3.0),
		_act(&"c", PlanRutina.Fase.DESCANSO, &"", 5.0),
	]
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 0.1).nombre, &"a", "tirada baja: la primera")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 0.5).nombre, &"b", "tirada media: la de más peso")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 1.0).nombre, &"b", "tirada 1 no se sale de la lista")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.DESCANSO, {}, &"", 0.3).nombre, &"c", "solo las de su fase")
	comprobar(PlanRutina.elegir(lista, PlanRutina.Fase.COMIDA, {}, &"", 0.3) == null, "sin actividades en la fase: nada")


func prueba_elegir_con_puestos_y_sin_repetir() -> void:
	var lista: Array[ActividadAldeano] = [
		_act(&"talar", PlanRutina.Fase.TRABAJO, &"tajo", 5.0),
		_act(&"barrer", PlanRutina.Fase.TRABAJO, &"", 1.0),
	]
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {&"tajo": 1}, &"", 0.1).nombre, &"talar", "con tajo libre, tala")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {&"tajo": 0}, &"", 0.1).nombre, &"barrer", "sin tajo libre, gesto en el sitio")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {}, &"", 0.1).nombre, &"barrer", "puesto desconocido = sin libres")
	iguales(PlanRutina.elegir(lista, PlanRutina.Fase.TRABAJO, {&"tajo": 1}, &"talar", 0.1).nombre, &"barrer", "no repite la anterior si hay otra")
	var sola: Array[ActividadAldeano] = [_act(&"talar", PlanRutina.Fase.TRABAJO, &"", 1.0)]
	iguales(PlanRutina.elegir(sola, PlanRutina.Fase.TRABAJO, {}, &"talar", 0.1).nombre, &"talar", "si no hay otra, repite")


func prueba_reservas() -> void:
	var reservas := {}
	comprobar(PlanRutina.reservar(reservas, &"tajo1", 1, "ana"), "el primero reserva")
	comprobar(not PlanRutina.reservar(reservas, &"tajo1", 1, "beto"), "con aforo 1, el segundo no")
	comprobar(PlanRutina.reservar(reservas, &"tajo1", 1, "ana"), "reservar dos veces lo mismo no lo duplica")
	iguales(PlanRutina.libres_de(reservas, &"tajo1", 1), 0, "no quedan libres")
	comprobar(PlanRutina.reservar(reservas, &"banco1", 2, "ana"), "ana ocupa otro puesto a la vez")
	comprobar(PlanRutina.reservar(reservas, &"banco1", 2, "beto"), "un banco de aforo 2 admite dos")
	comprobar(not PlanRutina.reservar(reservas, &"banco1", 2, "carla"), "pero no tres")
	PlanRutina.liberar(reservas, "ana")
	iguales(PlanRutina.libres_de(reservas, &"tajo1", 1), 1, "al liberar a ana, el tajo queda libre")
	iguales(PlanRutina.libres_de(reservas, &"banco1", 2), 1, "y en el banco queda un sitio")
	comprobar(PlanRutina.reservar(reservas, &"tajo1", 1, "beto"), "ahora beto puede")


func prueba_charlas() -> void:
	var cerca: Array[Vector2] = [Vector2(3, 0), Vector2(1, 0), Vector2(20, 0)]
	var libres: Array[bool] = [true, true, true]
	iguales(PlanRutina.buscar_pareja(Vector2.ZERO, cerca, libres), 1, "la pareja es la más cercana")
	libres = [true, false, true]
	iguales(PlanRutina.buscar_pareja(Vector2.ZERO, cerca, libres), 0, "salta a los que no están libres")
	libres = [false, false, true]
	iguales(PlanRutina.buscar_pareja(Vector2.ZERO, cerca, libres), -1, "a más de 8 m no hay pareja")
	comprobar(not PlanRutina.puede_charlar(Vector2.ZERO, Vector2(1, 0), true, PlanRutina.MAX_EN_CHARLA - 1),
		"nunca un corro de tres: si el otro ya charla con alguien, no")
	iguales(PlanRutina.quien_habla(0.0, 4.0, 0), 0, "habla primero quien inicia")
	iguales(PlanRutina.quien_habla(4.5, 4.0, 0), 1, "pasado el turno, habla el otro")
	iguales(PlanRutina.quien_habla(8.5, 4.0, 0), 0, "y vuelve")


# ══ lo que se duerme por lejanía (ReglasActivacion) ══
func prueba_tramos_dormidos() -> void:
	var r := Rect2(0, 0, 10, 10)
	casi(ReglasActivacion.distancia_a_rect(Vector2(5, 5), r), 0.0, "dentro del tramo, distancia 0")
	casi(ReglasActivacion.distancia_a_rect(Vector2(13, 14), r), 5.0, "fuera, al borde más cercano")
	comprobar(not ReglasActivacion.tramo_dormido(false, 46.0, 1.0, false), "lejos, pero todavía no el tiempo de espera")
	comprobar(ReglasActivacion.tramo_dormido(false, 46.0, 2.0, false), "lejos y pasada la espera, se duerme")
	comprobar(not ReglasActivacion.tramo_dormido(false, 43.0, 9.0, false), "entre 40 y 45, el despierto sigue despierto")
	comprobar(ReglasActivacion.tramo_dormido(true, 43.0, 0.0, false), "entre 40 y 45, el dormido sigue dormido")
	comprobar(not ReglasActivacion.tramo_dormido(true, 39.0, 0.0, false), "por debajo de 40 despierta")
	comprobar(not ReglasActivacion.tramo_dormido(true, 200.0, 9.0, true), "con alguien en combate no duerme")


func prueba_montaje_por_proximidad() -> void:
	comprobar(ReglasActivacion.urgente(44.9), "a menos de 45 m tiene que estar entero")
	comprobar(not ReglasActivacion.urgente(45.0), "a 45 m aún puede montarse a trozos")
	iguales(ReglasActivacion.siguiente(PackedFloat32Array([90.0, 81.0])), -1, "a más de 80 m no se empieza ninguno")
	iguales(ReglasActivacion.siguiente(PackedFloat32Array([79.0, 60.0, 70.0])), 1, "primero el más cercano")
	iguales(ReglasActivacion.siguiente(PackedFloat32Array()), -1, "sin pendientes, ninguno")


func prueba_ritmo_de_personajes() -> void:
	var R := ReglasActivacion.Ritmo
	iguales(ReglasActivacion.ritmo(R.COMPLETO, 10.0, true, false), R.COMPLETO, "en pantalla, completo")
	iguales(ReglasActivacion.ritmo(R.COMPLETO, 20.0, false, false), R.REDUCIDO, "fuera de pantalla, reducido")
	iguales(ReglasActivacion.ritmo(R.REDUCIDO, 41.0, false, false), R.QUIETO, "a más de 40 m, quieto")
	iguales(ReglasActivacion.ritmo(R.QUIETO, 39.0, false, false), R.QUIETO, "entre 38 y 40, el quieto sigue quieto")
	iguales(ReglasActivacion.ritmo(R.REDUCIDO, 39.0, false, false), R.REDUCIDO, "entre 38 y 40, el despierto sigue")
	iguales(ReglasActivacion.ritmo(R.QUIETO, 37.0, false, false), R.REDUCIDO, "por debajo de 38 despierta")
	iguales(ReglasActivacion.ritmo(R.QUIETO, 90.0, false, true), R.COMPLETO, "en combate, completo aunque esté lejos")


func prueba_celdas_de_lo_repetido() -> void:
	var copias: Array[Transform3D] = []
	for p: Vector3 in [Vector3(1, 0, 1), Vector3(24, 0, 1), Vector3(26, 0, 1), Vector3(2, 5, 2), Vector3(-1, 0, 1)]:
		copias.append(Transform3D(Basis(), p))
	var r := Trozos.celdas(copias, Vector2.ZERO)
	iguales(r.size(), 3, "tres celdas de 25 m")
	iguales(Array(r[Vector2i(0, 0)]), [0, 1, 3], "cada copia en su celda y en el orden en que venían (la altura no cuenta)")
	iguales(Array(r[Vector2i(1, 0)]), [2], "pasados los 25 m, otra")
	iguales(Array(r[Vector2i(-1, 0)]), [4], "también en negativo")
	iguales(Trozos.celdas(copias, Vector2(1, 0)).size(), 2, "las celdas son del mundo: cuenta el desplazamiento del tramo")
