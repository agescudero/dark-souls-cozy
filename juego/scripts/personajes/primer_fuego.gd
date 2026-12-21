class_name PrimerFuego
extends RefCounted
## Reglas del gesto del primer disparo (tutorial 04, ③; tarea t3-cristal-pila): la primera vez de la partida que el caballero lanza una bola con
## el bastón, antes de soltarla se lleva el bastón ante el yelmo y mira su cristal, que se enciende (clip `mirar_baston`, 22 fotogramas a
## 24 fps ≈ 0,92 s; `docs/hechicero.md`). Después dispara como siempre: el clip acaba en la pose «recoge» de `lanzar` (su fotograma 6).
## Solo reglas y números: el estado lo lleva `Jugador` (`_empezar_lanzar` / `_estado_lanzar`).

const CLIP := &"mirar_baston"
const FOTOGRAMAS := 22.0  ## duración del clip
const FOTOGRAMA_ENCENDIDO := 8.0  ## el cristal queda ante la cara y se enciende (el mismo número que `F_MIRAR_BASTON` de animaciones_v3.py)
const FOTOGRAMA_RECOGE := 6.0  ## fotograma de `lanzar` en el que continúa al acabar el clip
const APAGADO := 0.4  ## s que sigue encendido el cristal tras soltar la bola


## ¿Toca el gesto? Solo la primera vez de la partida y con maná (sin maná, el cristal solo chisporrotea).
static func debe_hacerse(visto: bool, mana: int) -> bool:
	return not visto and mana > 0


## ¿Ya hay que encender el cristal? (fotograma del gesto ≥ el de encendido)
static func toca_encender(fotograma: float) -> bool:
	return fotograma >= FOTOGRAMA_ENCENDIDO


## ¿Ha terminado el clip?
static func terminado(fotograma: float) -> bool:
	return fotograma >= FOTOGRAMAS
