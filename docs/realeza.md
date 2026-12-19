# La realeza — ficha (v2)

El rey y la reina, cada uno en dos versiones: **antes de la corrupción** (sabio y justo) y **corrompido**. Las dos
versiones de cada uno comparten toda la base (formas, medidas, piezas) y solo cambian el color y el estado de las
piezas, para que se lea que es el mismo personaje.

- Script: `arte/personajes/realeza/realeza_v2.py` (fuente de verdad; la v1 queda de referencia). Variantes: `rey`, `rey_oscuro`, `reina`,
  `reina_oscura`.
- Exportados: `arte/exportados/<variante>/<variante>_v1_animado.glb`, copiados a `juego/arte/realeza/`.
- En el juego: `juego/escenas/rey.tscn` (y `rey_oscuro`, `reina`, `reina_oscura`), con `personajes/deambulante.gd`.
  Pasean por la sala del trono.
- Vistas: `arte/previews/realeza/` (`<variante>_cara|frente|juego|espalda.png`, `hoja_v1_2.png`,
  `carrera_tela_hoja.png`; en el juego, `juego_v1_2/`). Los .glb de la v1.1, en `arte/exportados/<variante>/anterior/`
  hasta que Álvaro valide la v1.2.
- Tronos de la sala: `arte/escenario/trono/trono_v1.py` (ver «Tronos», abajo).

## Diseño

| | Rey sabio | Rey corrompido | Reina sabia | Reina corrompida |
|---|---|---|---|---|
| Armadura / vestido | peto de plata con ribete de oro y rombo, manto marfil | hierro negro, oro viejo | vestido cobalto intenso, encaje plateado | vestido negro, encaje negro |
| Cuello | armiño abierto por delante | plumas negras | collares de plata, colgante azul que brilla | collares negros, colgante granate |
| Capa (rey) | azul real con ribete de oro | negra, harapienta | — | — |
| Pelo | plateado, por la nuca; barba corta | ceniza, más largo; barba larga | negro, larguísimo por la espalda | igual |
| Corona | oro con gemas rojas | negra de púas irregulares con puntas que brillan | **radiante**: oro claro que brilla, gemas azules | gótica negra |
| Piel | clara y cálida | gris ceniza; ojos: rendijas que brillan | clara | muy pálida |

En la petición, la reina sabia tenía una «columna radiante»: se interpretó como **corona radiante**.

**Ropa (v1.2, tarea `mejora-realeza`).** Se mueve como tela: el faldón del manto y la falda tienen pliegues en el
bajo (rey 12, reina 14) y 16 muelles de 3 huesos; las mangas (de los dos) son campanas con muelles y pliegues; la
capa del rey tiene 5 muelles y ondas. La realeza da **pasos cortos** (las piernas giran al 45 % de lo que gira el
caballero, `ZANCADA_REALEZA`): con ropa larga, la zancada del caballero hacía que el zapato atravesara la falda.

**Rostro.** Es el rostro estándar del proyecto (`kit.rostro`; ver `docs/biblia_arte.md`, «Rostros»). Sin ojos ni boca. Lo perfilan pinceladas de sombra de un tono de piel más oscuro: una L invertida a cada
lado, que va de la sien a la nariz por debajo de la ceja y baja por el lado de la nariz (la nariz es la piel que queda
entre las dos), y una pincelada más baja, casi recta, que marca la barbilla. Son trazos de pincel: gruesos (3,4 cm), finos al
empezar y al acabar, con cuerpo (`kit.pincelada`). La cabeza es un elipsoide más estrecho que hondo y más alto que ancho
(`CARA_S`), no una bola.

**Pelo.** Un casquete de base y, encima, de 26 a 28 tiras finas paralelas y pegadas (`_pelo`). Nacen bajo la corona,
bajan pegadas al cráneo abultando un poco y cuelgan; las de los flancos tapan parte de la cara. Una sí, una no, va
algo más fuera, para que se solapen sin parpadear. Todas son una sola malla.

## Muñeco y animación

Mismo muñeco articulado que el caballero (mismos pivotes salvo la raíz, `Rey` o `Reina`), así que usa sus
animaciones. Solo se exportan `reposo`, `caminar` y `correr` (`CLIPS`). Escala en el juego: rey 1,12; reina 1,06.

Muelles horneados en cada clip (`animaciones_v3.py`, `cadenas()`):

| Esqueleto | Qué mueve | Cadenas |
|---|---|---|
| `rig_faldon` | faldones del manto / falda | 16 × 3 huesos; el primero, firme (lo sujeta el cinturón); no bajan de 4 cm del suelo (`SUELO_FALDON`) ni se hunden por dentro de su forma de reposo (cono al 92 %); chocan con piernas y pies (`medidas()["pie"]`) |
| `rig_capa` | capa del rey | 5 × 3, más blanda que la del caballero |
| `rig_manga_R/L` | mangas | 6 × 2 cada una; no se acercan al eje del brazo más de `radio_min` |
| `rig_pelo` | cada tira de pelo | una cadena de 3 huesos por tira: el primero, firme (raíz → donde deja el cráneo); los otros dos, blandos y cada tira un poco distinta |

El pelo choca con el elipsoide de la cabeza (`cara_s`, `pelo_r`) y con el tronco (`tronco_r`).

## Medidas y control

- Triángulos (presupuesto de la realeza: 16.000, suelo 13.600; tarea `mejora-modelos-realeza`): rey 15.584, rey corrompido 14.612, reina 15.308, reina corrompida 15.372. v2 = mismo diseño más rico: `DETALLE` 4, peto de 5 lamas y gorjal (rey), lamas bajo las hombreras, pliegues de manto/falda doblados, más pelo, collares (5 vueltas), ballenas y gemas en el corpiño, puños de encaje, más puntas y gemas en la corona. Vistas v2: `arte/previews/realeza/v2/`.
- Holguras (`comprobar_choques.py -- personaje <variante> reposo caminar correr`), todas ≥ 0:

  | | reposo | caminar | correr |
  |---|---|---|---|
  | rey · manos–cabeza/tronco | 0,8 | 0,5 | 0,7 cm |
  | rey · tela–piernas | 5,1 | 5,1 | 1,4 cm |
  | rey · mangas–manos | 0,9 | 0,9 | 0,7 cm |
  | reina · manos–cabeza/tronco | 1,7 | 0,9 | 1,2 cm |
  | reina · tela–piernas | 4,3 | 4,2 | 3,5 cm |
  | reina · mangas–manos | 4,5 | 4,2 | 3,2 cm |

  Las versiones corrompidas dan lo mismo. «Tela–piernas»: lo que le falta a una pierna o un zapato para atravesar
  la falda (los pies que asoman por debajo del bajo no cuentan). El pelo y la capa no se miden.

## Tronos

`arte/escenario/trono/trono_v1.py` (variantes `rey` y `reina`): madera oscura tallada (`#2E1F17`), filos y remates de
oro, cojín y paño del respaldo de terciopelo (rey azul real `#1F3F99`, reina cobalto `#1F48C8`). Respaldo alto con dos
pináculos y remate: el rombo del emblema del rey o la corona gótica de la reina. Huella 0,9 × 1,0 m; asiento a
0,36 / 0,34 m y respaldo de 1,6 / 1,45 m sobre el estrado. 1.592 y 1.664 triángulos. En el juego,
`escenas/trono_rey.tscn` y `trono_reina.tscn` (`StaticBody3D` con dos cajas de colisión, asiento y respaldo), en el
nodo `Tronos` de `demo.tscn`.

## Pendiente / conocido

- (Resuelto en la v1.2) Al correr, el manto del rey se arrugaba por delante y los zapatos atravesaban la falda.
- Se quitó la espada al cinto del rey: el guantelete rozaba la empuñadura al andar.

## En el juego: muñeco de madera (tarea `juguetes`)

- La piel que se ve (cara, cuello, hombros, pecho y manos) es madera barnizada, y las pinceladas de sombra son la misma
  madera oscurecida. La reina es de **arce** y el rey de **roble**.
- La corrupción la cuentan ahora las maderas: la reina oscura es de **madera blanqueada** y el rey oscuro de **madera
  gris envejecida** (con más contraste), las dos con la sombra a ×0,45.
- El color de piel de los scripts de Blender ya solo cuenta para las vistas.
- Colores: `docs/biblia_arte.md`, «Maderas».

## v2: pelo, barba y ojos (tarea `mejora-modelos-realeza`)

- **Pelo:** mechones con la punta afilada y una onda suave (`kit.tiras_pelo(..., mechones=True)`), y en el juego la
  textura de hebras (`hebras.png`, `Maderas.PELOS`) para que se lea hilo y no goma eva. Los renders de Blender no la
  llevan: se ve en Godot.
- **Rey corrompido:** barba corta como la del rey sabio (algo más puntiaguda) y la boca en ceño (`kit.rostro(...,
  ceno=True)`: la pincelada de la barbilla, invertida en vertical).
- **Reina corrompida:** ojos que brillan, como los del rey corrompido (material `ojo_reina`).
