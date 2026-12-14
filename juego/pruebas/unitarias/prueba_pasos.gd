extends "res://pruebas/prueba.gd"
## Pasos (tarea pasos): qué apoyos del ciclo de marcha se cruzan entre dos lecturas de la fase (Animador) y qué se pisa
## en cada zona de la demo (Nivel.suelo_en).

const FRENTE := Animador.APOYOS_FRENTE
const LADO := Animador.APOYOS_LADO


func prueba_cruce_simple() -> void:
	comprobar(Animador.apoyos_cruzados(0.45, 0.52, FRENTE) == [0.5], "de 0,45 a 0,52 se cruza el apoyo 0,5")
	comprobar(Animador.apoyos_cruzados(0.1, 0.2, FRENTE).is_empty(), "de 0,1 a 0,2 no hay apoyo de frente")
	comprobar(Animador.apoyos_cruzados(0.1, 0.2, LADO) == [1.0 / 6.0], "de lado, de 0,1 a 0,2 se planta el pie (1/6)")


func prueba_vuelta() -> void:
	comprobar(Animador.apoyos_cruzados(0.97, 0.02, FRENTE) == [0.0], "de 0,97 a 0,02 se cruza el apoyo 0 (vuelta)")
	comprobar(Animador.apoyos_cruzados(0.97, 0.0, FRENTE) == [0.0], "llegar justo a 0 cuenta")
	comprobar(Animador.apoyos_cruzados(0.0, 0.03, FRENTE).is_empty(), "salir de 0 no vuelve a contar")


func prueba_dos_apoyos() -> void:
	comprobar(Animador.apoyos_cruzados(0.45, 0.7, LADO) == [0.5, 2.0 / 3.0], "dos apoyos en un paso: los dos, una vez")


func prueba_sin_avance() -> void:
	comprobar(Animador.apoyos_cruzados(0.3, 0.3, FRENTE).is_empty(), "fase quieta: nada")
	comprobar(Animador.apoyos_cruzados(0.6, 0.4, FRENTE).is_empty(), "hacia atrás (salto de más de medio ciclo): nada")


func prueba_desfase() -> void:
	comprobar(Animador.apoyos_cruzados(0.45, 0.52, FRENTE, 0.05).is_empty(), "con desfase 0,05, en 0,52 aún no")
	comprobar(Animador.apoyos_cruzados(0.52, 0.56, FRENTE, 0.05) == [0.5], "con desfase 0,05, en 0,55")


func prueba_suelos_demo() -> void:
	comprobar(Nivel.suelo_en(Vector3(0, 0, -22)) == &"tierra", "aldea: tierra")
	comprobar(Nivel.suelo_en(Vector3(0, 0, 0)) == &"piedra", "ruinas: piedra")
	comprobar(Nivel.suelo_en(Vector3(8.6, 0, 5)) == &"piedra", "sala del trono: piedra")
	comprobar(Nivel.suelo_en(Vector3(-12, 0, 16)) == &"madera", "poblado Rume: madera")
	comprobar(Nivel.suelo_en(Vector3(0, 0, 13)) == &"piedra", "inicio: piedra")
	comprobar(Nivel.suelo_en(Vector3(0, 0, -38)) == &"piedra", "arena: piedra")
	comprobar(Nivel.suelo_en(Vector3(0, 0, 8)) == &"piedra", "pasillo: piedra")
