class_name Capas
## Capas de colisión con nombre (en vez de números sueltos por el código).
##
## En Godot cada cuerpo físico está EN unas capas (collision_layer: «qué soy») y CHOCA con otras
## (collision_mask: «qué me importa»). Son bits: la capa 3 es el valor 4, la 5 es 16. Las consultas
## (rayos, esferas de golpe) también llevan máscara. Los mismos nombres están en project.godot
## (layer_names/3d_physics) para que el editor los muestre.

const ESCENARIO := 1  ## capa 1: suelos, muros, pilares
const JUGADOR := 2  ## capa 2: el caballero
const DESTRUCTIBLES := 4  ## capa 3: vasijas y cajas
const ESCOMBROS := 8  ## capa 4: trozos con física (solo chocan con el escenario)
const ENEMIGOS := 16  ## capa 5: esqueletos
const NEUTRALES := 32  ## capa 6: aldeanos (no atacan, pero se les puede golpear)
const LIMITES := 64  ## capa 7: paredes invisibles del borde de lo pisable (los proyectiles las atraviesan)
const CRISTALES := 128  ## capa 8: cristales drazgos (golpeables, no bloquean el paso)

## Contra lo que choca quien anda (o rueda por el suelo).
const ANDAR := ESCENARIO | LIMITES

## Lo que se puede golpear con la espada o el fuego.
const GOLPEABLES := DESTRUCTIBLES | ENEMIGOS | NEUTRALES | CRISTALES
## Lo que cuenta como suelo bajo los pies.
const SUELO := ESCENARIO | DESTRUCTIBLES
