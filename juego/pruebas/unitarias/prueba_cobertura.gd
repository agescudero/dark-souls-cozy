extends "res://pruebas/prueba.gd"
## Selección de guiones por cambios (`pruebas.bat cambios`; lógica en pruebas/seleccion.gd, mapa en cobertura.txt):
## las reglas de selección y que el mapa real no deje guiones sueltos ni nombre guiones que no existen.

const Seleccion := preload("res://pruebas/seleccion.gd")

const TODOS: Array[String] = ["combate", "arena", "foso", "zonas", "memoria"]
const MAPA := """
# comentario
juego/scripts/combate/ | combate arena
juego/scripts/escenario/mapa_x | zonas foso   # cola
juego/scripts/nucleo/ | *
juego/audio/ | -
"""


func _elegir(cambios: Array[String]) -> Dictionary:
	return Seleccion.elegir(PackedStringArray(cambios), Seleccion.leer(MAPA), TODOS)


func prueba_lectura_del_mapa() -> void:
	var filas := Seleccion.leer(MAPA)
	iguales(filas.size(), 4, "se leen 4 filas (sin comentarios ni vacías)")
	iguales(filas[1][0], "juego/scripts/escenario/mapa_x", "el prefijo va sin espacios")
	iguales(filas[1][1], ["zonas", "foso"], "los guiones van separados, sin el comentario de cola")


func prueba_une_las_filas_que_encajan() -> void:
	var r := _elegir(["juego/scripts/combate/golpe.gd", "juego/scripts/escenario/mapa_x.gd"])
	comprobar(not r["completa"], "dos filas no es la batería completa")
	iguales(r["guiones"], ["arena", "combate", "foso", "zonas"], "unión ordenada de las dos filas")


func prueba_transversal_pasa_todo() -> void:
	var r := _elegir(["juego/scripts/combate/golpe.gd", "juego/scripts/nucleo/efectos.gd"])
	comprobar(r["completa"], "un archivo transversal pasa todo")
	iguales(r["guiones"].size(), TODOS.size(), "todos los guiones")


func prueba_archivo_sin_fila_pasa_todo() -> void:
	var r := _elegir(["juego/scripts/interfaz/nuevo.gd"])
	comprobar(r["completa"], "un archivo de juego/ que no está en el mapa pasa todo")
	comprobar("cobertura.txt" in r["motivo"], "el motivo lo explica", r["motivo"])


func prueba_fuera_de_juego_no_cuenta() -> void:
	var r := _elegir(["docs/arquitectura.md", "ia/conocimiento/estructura/pruebas.md", "CLAUDE.md"])
	comprobar(not r["completa"] and r["guiones"].is_empty(), "docs y fichas no piden guiones")


func prueba_solo_unitarias() -> void:
	var r := _elegir(["juego/audio/impacto/a.ogg", "juego/audio/impacto/a.ogg.import"])
	comprobar(not r["completa"] and r["guiones"].is_empty(), "un archivo marcado «-» no pide guiones")


func prueba_un_guion_cambiado_se_pasa_a_si_mismo() -> void:
	var r := _elegir(["juego/pruebas/guiones/foso.gd", "juego/pruebas/guiones/foso.gd.uid"])
	comprobar(not r["completa"], "un guion no pide la batería entera")
	iguales(r["guiones"], ["foso"], "solo ese guion")
	r = _elegir(["juego/pruebas/guiones/inexistente.gd"])
	comprobar(r["guiones"].is_empty() and not r["completa"], "un guion borrado no se intenta pasar")


func prueba_uid_e_import_siguen_a_su_archivo() -> void:
	var r := _elegir(["juego/scripts/combate/golpe.gd.uid"])
	iguales(r["guiones"], ["arena", "combate"], "el .uid cuenta como su script")


func prueba_sin_cambios() -> void:
	var r := _elegir([])
	comprobar(not r["completa"] and r["guiones"].is_empty(), "sin cambios, solo unitarias")


## El mapa real: cada guion sale en alguna fila y ninguna fila nombra un guion que no existe.
func prueba_mapa_real_al_dia() -> void:
	var texto := FileAccess.get_file_as_string("res://pruebas/cobertura.txt")
	comprobar(texto != "", "existe pruebas/cobertura.txt")
	var todos: Array[String] = []
	for f in ResourceLoader.list_directory("res://pruebas/guiones"):
		if f.ends_with(".gd"):
			todos.append(f.get_basename())
	var h := Seleccion.huecos(Seleccion.leer(texto), todos)
	comprobar(h["sin_fila"].is_empty(), "todo guion sale en alguna fila de cobertura.txt", "faltan: " + ", ".join(h["sin_fila"]))
	comprobar(h["inexistentes"].is_empty(), "cobertura.txt no nombra guiones que no existen", ", ".join(h["inexistentes"]))
