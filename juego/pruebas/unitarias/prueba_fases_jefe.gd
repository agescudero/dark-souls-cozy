extends "res://pruebas/prueba.gd"
## FasesJefe (tarea mago-negro-jefe, CA1): 40 de vida en cuatro fases de 10, cada una empieza justo en 30, 20 y 10; el
## daño que sobra al cambiar de fase se pierde; daño por tipo de golpe; tope de 5 por aturdimiento.

const T := FasesJefe.Tipo


## Quita «n» de vida con tajos sueltos, acabando cada cambio de fase para que siga entrando daño.
func _tajos(f: FasesJefe, n: int) -> void:
	for i in n:
		f.golpear(T.TAJO)
		if f.en_cambio():
			f.terminar_cambio()


func prueba_inicio() -> void:
	var f := FasesJefe.new()
	iguales(f.vida(), 40, "empieza con 40 de vida")
	iguales(f.fase(), 1, "empieza en la fase 1")
	comprobar(not f.en_cambio() and not f.derrotado(), "ni en cambio ni derrotado")


func prueba_dano_por_tipo() -> void:
	var f := FasesJefe.new()
	iguales(f.golpear(T.TAJO)["dano"], 1, "tajo: 1")
	iguales(f.golpear(T.CAIDA)["dano"], 2, "ataque en caída: 2")
	iguales(f.golpear(T.BOLA_DEVUELTA, 7)["dano"], 2, "primera devuelta de una ráfaga: 2")
	iguales(f.golpear(T.BOLA_DEVUELTA, 7)["dano"], 1, "segunda de la misma ráfaga: 1")
	iguales(f.golpear(T.BOLA_DEVUELTA, 7)["dano"], 1, "tercera: 1")
	iguales(f.golpear(T.BOLA_DEVUELTA, 8)["dano"], 2, "otra ráfaga: su primera vuelve a valer 2")
	iguales(f.vida(), 40 - 1 - 2 - 2 - 1 - 1 - 2, "la vida resta lo aplicado")
	var g := FasesJefe.new()
	iguales(g.golpear(T.OTRO, -1, 9)["dano"], 2, "otro golpe: su daño, con tope 2")
	iguales(g.golpear(T.OTRO, -1, 1)["dano"], 1, "otro golpe de 1: 1")


func prueba_umbrales_exactos() -> void:
	var f := FasesJefe.new()
	_tajos(f, 9)
	iguales(f.vida(), 31, "con 9 tajos quedan 31")
	iguales(f.fase(), 1, "31 sigue en la fase 1")
	var r := f.golpear(T.TAJO)
	iguales(f.vida(), 30, "el décimo la deja en 30")
	iguales(f.fase(), 2, "30 es la fase 2")
	comprobar(r["cambio_de_fase"], "avisa del cambio de fase")
	f.terminar_cambio()
	_tajos(f, 10)
	iguales(f.vida(), 20, "20")
	iguales(f.fase(), 3, "20 es la fase 3")
	_tajos(f, 10)
	iguales(f.vida(), 10, "10")
	iguales(f.fase(), 4, "10 es la fase 4")
	var u := f.golpear(T.CAIDA)
	_tajos(f, 8)
	iguales(f.vida(), 0, "0")
	comprobar(f.derrotado(), "a 0 está derrotado")
	comprobar(not u["derrotado"], "el golpe de la fase 4 que no vacía no derrota")


func prueba_dano_sobrante_se_pierde() -> void:
	var f := FasesJefe.new()
	_tajos(f, 9)  # 31
	var r := f.golpear(T.CAIDA)  # 2 de daño con 1 hasta el umbral
	iguales(f.vida(), 30, "se queda justo en 30")
	iguales(r["dano"], 1, "solo se aplica lo que llega al umbral")
	comprobar(r["cambio_de_fase"], "y cambia de fase")


func prueba_cambio_de_fase_no_deja_pasar_dano() -> void:
	var g := FasesJefe.new()
	for i in 10:
		g.golpear(T.TAJO)  # no se termina el cambio al llegar a 30
	comprobar(g.en_cambio(), "está en cambio de fase")
	var r := g.golpear(T.CAIDA)
	iguales(r["dano"], 0, "durante el cambio no entra daño")
	iguales(g.vida(), 30, "la vida no se mueve")
	g.terminar_cambio()
	iguales(g.golpear(T.TAJO)["dano"], 1, "acabado el cambio vuelve a entrar")


func prueba_no_se_salta_umbrales() -> void:
	var f := FasesJefe.new()
	_tajos(f, 9)
	f.golpear(T.CAIDA)  # 31 -> 30
	f.terminar_cambio()
	_tajos(f, 8)  # 22
	f.golpear(T.CAIDA)
	f.golpear(T.CAIDA)  # 22 -> 20, se queda en el umbral
	iguales(f.vida(), 20, "el golpe que cruza se queda en el primer umbral")
	iguales(f.fase(), 3, "fase 3")


func prueba_derrota() -> void:
	var f := FasesJefe.new()
	f.restaurar(1)
	var r := f.golpear(T.CAIDA)
	iguales(f.vida(), 0, "no baja de 0")
	iguales(r["dano"], 1, "solo se aplica la vida que quedaba")
	comprobar(r["derrotado"] and f.derrotado(), "derrotado")
	iguales(f.golpear(T.TAJO)["dano"], 0, "no entra más daño")


func prueba_tope_del_aturdimiento() -> void:
	var f := FasesJefe.new()
	f.empezar_aturdimiento()
	for i in 4:
		var r := f.golpear(T.TAJO)
		comprobar(not r["fin_aturdimiento"], "el golpe %d no corta el aturdimiento" % (i + 1))
	iguales(f.dano_del_aturdimiento(), 4, "van 4")
	var r5 := f.golpear(T.TAJO)
	comprobar(r5["fin_aturdimiento"], "el quinto lo corta")
	iguales(f.dano_del_aturdimiento(), 5, "tope de 5")
	iguales(f.vida(), 35, "5 de vida perdida")
	# Un golpe grande no pasa de 5.
	var g := FasesJefe.new()
	g.empezar_aturdimiento()
	g.golpear(T.CAIDA)
	g.golpear(T.CAIDA)
	var r2 := g.golpear(T.CAIDA)  # llevaba 4, solo caben 1
	iguales(r2["dano"], 1, "el golpe que completa se limita a lo que falta")
	comprobar(r2["fin_aturdimiento"], "y lo corta")
	iguales(g.vida(), 35, "tope de 5 con golpes grandes")
	# Fuera de un aturdimiento no hay tope.
	var h := FasesJefe.new()
	_tajos(h, 6)
	iguales(h.vida(), 34, "sin aturdimiento no hay tope")


func prueba_cambio_de_fase_corta_el_aturdimiento() -> void:
	var f := FasesJefe.new()
	_tajos(f, 8)  # 32
	f.empezar_aturdimiento()
	f.golpear(T.TAJO)  # 31
	var r := f.golpear(T.TAJO)  # 30: cambio de fase
	comprobar(r["cambio_de_fase"] and r["fin_aturdimiento"], "prima el cambio de fase y corta el aturdimiento")
