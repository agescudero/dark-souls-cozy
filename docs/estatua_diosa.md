# Ficha: la estatua de Elanda (la diosa)

Pieza recurrente del escenario. Es **Elanda, diosa de la esperanza**. Petición y decisiones: `juego/tasks/estatua-diosa/SPEC.md`.
Fuente: `arte/escenario/estatua_diosa/estatua_diosa_v1.py`. Vistas: `arte/previews/estatua_diosa/`.

## Diseño
- Mujer joven, esbelta (cabeza a 1/5), en un pedestal con una llama en relieve. Rostro estándar, sin ojos ni boca,
  vuelto al cielo 37°: con la cámara del juego queda de cara al jugador.
- **Un ala**, en su lado derecho, desplegada y alzada. En el izquierdo no hay nada.
- **Dos antorchas:** la izquierda, en alto; la derecha, adelantada a la altura de la cintura, como guiando a alguien.
- **Armadura a lo Atenea:** yelmo corintio echado hacia atrás, égida de escamas, llama en el peto (en vez de la Medusa),
  faldellín de tiras y túnica larga de pliegues.
- **Barbilla sin pincelada:** con la frente medio tapada se leía como una boca. El mentón lo da la forma de la cara.

## Medidas
| Qué | Valor |
|---|---|
| Pedestal | 1,1 × 1,1 × 0,65 m |
| Alto del yelmo / ala / cuenco alto | 2,84 / 3,45 / 3,14 m |
| Saliente del ala desde el eje | 1,36 m |
| Triángulos | 7.862 (límite 8.000) |
| Cruce más justo de los medidos | 3,2 cm (yelmo–torso) |

## Variantes (santuario drazgo; tarea `estatua-elanda-variantes`)
Mismo script (`-- variante musgo|rota`; la geometría propia, en `variantes_estatua.py`) y mismas medidas. Piedra ×0,8.

| Variante | Qué es | Triángulos |
|---|---|---|
| `musgo` | Invadida por la naturaleza: musgo por casi toda la piedra, enredaderas hasta el pecho, los brazos y el ala, ramas colgando, raíces, maleza al pie. Grietas y antorchas apagadas. Límite propio: 22.000 | 19.712 |
| `rota` | Derrumbada por el tiempo: corte en diagonal que deja en pie el pecho con la llama, el hombro y el brazo de la antorcha alta (3,14 m). En el suelo: cabeza con yelmo boca arriba, el resto del pecho, el brazo de la antorcha baja y el ala en dos. Límite: 10.000 | 8.150 |

- El musgo se pinta en Blender (verde del color de vértice) y **nunca en el rostro**.
- En los trozos caídos no hay musgo por altura: en el suelo les cubriría la cara.
- **Colocación:** la cámara del juego mira desde el sureste. Mirando al sureste se ve el ala entera; al sur, escorzada.
- Colisión de la rota: tronco, cabeza y torso caídos. El ala y el brazo caídos se pisan.
- Vistas: `arte/previews/estatua_diosa/variantes/hoja.png` (`juego/utilidades/hoja_estatuas.gd`).

## Material y estados
- `piedra_tallada.gdshader`: musgo solo en el pedestal y los pies, nunca en el rostro. `musgo_pintado` y
  `grietas_extra` (0 en la original) son de las variantes.
- **Apagada:** un lugar sin esperanza. **Encendida:** llama blanca y luz en los dos cuencos (`EstatuaDiosa.encendida`).
- Colócala de forma que la cámara la vea desde su derecha: desde la izquierda el ala se ve de canto.
