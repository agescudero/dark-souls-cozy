# Ficha: la estatua de la diosa

Pieza recurrente del escenario. Representa la esperanza. Petición y decisiones: `juego/tasks/estatua-diosa/SPEC.md`.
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

## Material y estados
- `piedra_tallada.gdshader`: musgo solo en el pedestal y los pies, nunca en el rostro.
- **Apagada:** un lugar sin esperanza. **Encendida:** llama blanca y luz en los dos cuencos (`EstatuaDiosa.encendida`).
- Colócala de forma que la cámara la vea desde su derecha: desde la izquierda el ala se ve de canto.
