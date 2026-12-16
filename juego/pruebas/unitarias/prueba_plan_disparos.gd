extends "res://pruebas/prueba.gd"
## Reglas puras del director de disparos: adelanto, salva y turnos (tarea t2-arqueros).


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
