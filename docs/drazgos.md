# Los drazgos — lenguaje visual

Mezcla de los elfos nocturnos y los orcos de Warcraft (Álvaro, tarea `kit-drazgo`). Lo que dice el mundo de ellos:
`mundo/lordania.md` §2.5. Fuente de las piezas: `arte/escenario/drazgo/`.

## Rasgos
| Rasgo | Cómo se talla | De dónde viene |
|---|---|---|
| Sillares | Enormes, biselados y toscos: esquinas rotas y ninguno igual a otro | orco |
| Columnas | Gruesas, fuste estriado en espiral y aros | élfico (la estría), orco (el grosor) |
| Capitel | Cuernos de carnero | orco |
| Arcos | Apuntados, de dovelas grandes, con nervios curvos que suben a un remate | élfico |
| Friso | Tallo sinuoso con hojas | élfico |
| Hierro y pinchos | Cinchos, aros de pinchos, bandas en la puerta | orco |
| Emblema | Luna creciente con la llama de Elanda dentro (la llama es la de la estatua) | los dos |

## Color
Piedra verdosa y ocre, distinta de la de las ruinas humanas del vado. Los **remates claros** (cuernos, nervios) dibujan
la silueta de noche. De noche y lejos de un fuego la piedra se ve gris azulada: el verde y el ocre aparecen con luz
cálida.

| Material | Colores en el juego (`KitDrazgo.PIEDRAS`) |
|---|---|
| verde | `#68725A` – `#7C866A` |
| verde oscuro | `#555D49` – `#666F57` |
| ocre | `#947E4C` – `#A58E59` |
| claro (remates) | `#C0A872` – `#DCC48C` |
| junta | `#23261E` – `#333829` |
| hierro | `#3E2C24` |

Los muros llevan musgo abajo; lo que se pisa (losas y peldaños), no.

## Piezas
Rejilla de 1 m, giros de 90° (las piezas monumentales de la cámara también a 45°, para la diagonal del octógono). El origen es el centro de la planta, a ras de suelo; el frente mira a +Z. Medidas y choque:
`KitDrazgo.PIEZAS`. Hoja de vistas: `arte/previews/drazgo/hoja_kit.png`.

- Muros: `muro_alto_4`, `muro_alto_2` (2,5 m), `muro_bajo_4`, `muro_bajo_2` (1 m), `muro_roto`, `contrafuerte`,
  `hornacina`, `panel_relieve`.
- Columnas: `columna` (3,6 m), `columna_rota`, `columna_caida`.
- Huecos: `arco` (6 × 1 m, paso de 4 m, ≈ 6,5 m con el remate), `puerta_marco` (paso de 4 × 2,6 m) y `puerta_losa`.
- Suelo: `losa_a`, `losa_b`, `losa_c` (2 × 2 m), `peldano_4`, `peldano_2` (se inclinan con la rampa; la colisión es la
  rampa), `pretil_2`.
- `brasero`.
- **El sello** (tutorial 04, tarea `kit-drazgo-sello`; cobalto = magia drazga, #2A55FF y #8FB0FF, nada blanco): `cristal_drazgo`
  (bipirámide de 0,75 m, origen en su centro), `pedestal_alto` (plinto de 2,4 × 2,4 × 1,3 m y columna de radio 0,35 hasta
  3 m, con un remate donde flota el cristal, a 3,6 m), `puerta_losa_grande` (losa de 6 × 4,5 × 0,8 m con su marco; el sello, una runa orca de aro con espinas y un tridente de colmillos,
  de 1,6 m a 3 m de alto, partido en dos mitades), `relieve_baston` (panel de 2,4 × 1,6 m: una figura con túnica apunta su
  bastón a un cristal sobre un pedestal alto, con una puerta de sello partido al lado; vértices en
  `docs/niveles/tutorial_04_relieve.json`) y `balaustrada_entera_2`, `_huecos_2`, `_caida_2` (el mirador). Hoja:
  `arte/previews/drazgo/hoja_sello.png`.
- **Monumentales** (cámara del jefe, tutorial 03): `muro_monumental_4` y `_2` (5 m, remate roto; campo liso de
  3,2 × 2,0 y 1,4 × 2,4 m con la base a 0,95 m), los grabados `grabado_g1_ofrenda`, `g2_vigilia`, `g3_diosa_luna`,
  `g4_sombra`, `g5_ultima_llama` (desde `docs/niveles/tutorial_03_grabados.json`, 4–12 cm de relieve; se cuelgan del
  nodo `Hueco` del muro), `contrafuerte_monumental` (5,4 m, con su cuerno), `media_columna` (adosada, 3,6 m),
  `pila_ritual` (radio 0,8, nodo `Fuego`) y `circulo_ritual` (suelo de 6,4 m con diez lunas, pisable).

**Panel de relieve:** el campo liso mide 4,4 × 1,2 m y su centro es el nodo `Hueco`. El motivo lo decide Álvaro
(pendiente). **Brasero:** el nodo `Fuego` marca dónde va la llama; la pone el nivel.
