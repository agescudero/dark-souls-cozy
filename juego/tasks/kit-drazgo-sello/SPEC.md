# Kit drazgo del sello: cristal, pedestal alto, puerta grande, relieve del bastón y balaustrada rota

- **Tarea:** `kit-drazgo-sello`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-20 · **Última revisión:** 2026-12-20

## Petición original

> Las piezas drazgas nuevas del tutorial 04. Lee la ficha arte_reglas, docs/drazgos.md y docs/niveles/tutorial_04_prompt.md §1 (colores), ⑥, ⑦, §5.4 y §5.5; mira docs/niveles/tutorial_04_mapa.png.
>
> Amplía arte/escenario/drazgo/ sin tocar lo que hay y con su mismo lenguaje:
> - cristal_drazgo: bipirámide facetada de unos 0,75 m de alto, con núcleo y aristas en materiales separados (cobalto #2A55FF y #8FB0FF), pensada para emisión. Nada blanco.
> - pedestal_alto: plinto de 2,4 × 2,4 × 1,3 m con moldura y columna de radio 0,35 hasta 3,0 m, con un remate donde flota el cristal.
> - puerta_losa_grande: 6 × 4,5 × 0,8 m, con el sello de 1,6 m centrado a 3,0 m de alto y partido en dos mitades separables (cada una, su propio nodo y material) y un marco de jambas y dintel.
> - relieve_baston: un panel de unos 2,4 × 1,6 m para el chaflán del pasillo. Motivo de ⑥, aprobado: figura con túnica larga que apunta un bastón a un cristal sobre un pedestal alto, un trazo del bastón al cristal y, al lado, una puerta con el sello partido. Saca los vértices a un JSON propio, como tutorial_03_grabados.json, para cambiar el motivo sin rehacer el script.
> - balaustrada_rota para el mirador: tramos de 2 m, enteros, con huecos y caídos.
>
> El motivo está aprobado. Primero, enséñame el relieve ya tallado desde la cámara del juego, de noche y sin luz propia, y espera mi visto bueno a cómo se lee: tiene que leerse si lo miras y no llamar la atención si no.
>
> Presupuesto: ≤ 2.500 triángulos por pieza y ≤ 1.500 el relieve. Colisión simple aparte, sin cilindros. Añádelas a KitDrazgo.PIEZAS y a la escena de muestra.
>
> Hecha cuando: veo la hoja de vistas de cada pieza y el relieve colocado en la muestra desde la cámara del juego, y doy el visto bueno.

## Resumen

Siete piezas nuevas del kit drazgo para el tutorial 04 («El sello drazgo»), modeladas en Python/Blender, con acabado y
choque en `KitDrazgo` y colocadas en la escena de muestra: el cristal, el pedestal alto, la puerta grande con su sello
partido, el relieve del pasillo (con el motivo en un JSON propio) y tres tramos de balaustrada. Es solo arte y catálogo:
**no** son `CristalDrazgo`, `SelloPuerta` ni `SalaSello` (código del tutorial 04, otras tareas), que las usarán después.

## Experiencia de juego buscada

- El relieve **se lee si lo miras y no llama la atención si no** (§⑥ del prompt: silencioso, sin luz ni aviso propios).
  Es piedra sobre piedra: nada de cobalto ni emisión en él.
- De un vistazo, en la sala, los dos cristales altos «sostienen» el sello de la puerta (§⑦): cobalto eléctrico contra
  piedra verde. El cobalto es solo de la magia drazga; **nada blanco** en ninguna pieza.

## Alcance

- **Incluye:** las 7 piezas (abajo), sus `.glb`, su entrada en `KitDrazgo.PIEZAS` (con acabado y choque), el JSON del
  relieve, la hoja de vistas, su colocación en la muestra (`muestra_drazgo`) con fotos desde la cámara del juego, la
  prueba unitaria y la actualización de fichas.
- **No incluye:** `cristal_drazgo.tscn`/`CristalDrazgo` (giro, flotación, luz, golpeable), `PuertaDrazga` ampliada,
  `SelloPuerta`, `HiloLuz`, `SalaSello`, ni colocar nada en `Tramo4` (el plan de `tutorial_04_tareas.md` §«Sustituye las
  cajas del tramo 4» lo hace otra tarea). Tampoco shaders nuevos ni el atuendo/vista arcana.

## Diseño

### Convenciones comunes (las del kit)
Escala 1 u = 1 m. Origen en el centro de la planta, a ras de suelo; frente = +Z en Godot (−Y en Blender). Estilo y
`PALETA` de `tallas.py` (sillares toscos con bisel, remates claros que dibujan la silueta de noche). Una función por
pieza, en el módulo nuevo `arte/escenario/drazgo/sello.py` (importado por `drazgo_v1.py`, que solo registra las piezas en
`PIEZAS` y en `hoja()`; así no se toca lo que hay y `drazgo_v1.py` no crece más). Se exportan como
`drazgo_<id>_v1.glb` con el mismo flujo y la misma importación que el resto.

### Las piezas

| Id | Planta (X × Z) | Alto | Triángulos máx. | Choque (`KitDrazgo`) |
|---|---|---|---|---|
| `cristal_drazgo` | 0,54 × 0,54 | 0,75 | 2.500 (objetivo < 500) | ninguno (lo pondrá `CristalDrazgo`) |
| `pedestal_alto` | 2,4 × 2,4 | ≤ 3,1 | 2.500 | caja del plinto 2,4 × 1,3 × 2,4 + `prisma` [0,35; 3,0] (octogonal) |
| `puerta_losa_grande` | 7,6 × 1,0 | 5,4 | 2.500 | `Choque` (jambas y dintel, 3 cajas) y `ChoqueLosa` (caja 6 × 4,5 × 0,8) |
| `relieve_baston` | 2,7 × 0,32 | 1,75 | **1.500** | ninguno (va colgado de un muro) |
| `balaustrada_entera_2` | 2 × 0,5 | 1,0 | 2.500 | caja 2 × 1 × 0,5 |
| `balaustrada_huecos_2` | 2 × 0,5 | 1,0 | 2.500 | cajas de los trozos que quedan (el hueco de 0,8 m, libre) |
| `balaustrada_caida_2` | 2 × 0,7 | ≤ 0,3 | 2.500 | ninguno (escombro bajo; el límite del mirador lo pone el nivel) |

**`cristal_drazgo`.** Bipirámide hexagonal de 0,75 m de alto y ≈ 0,5 m de ancho en el ecuador. **Origen en el centro de
la figura** (es su eje de giro y de flotación; excepción a «origen a ras de suelo», anotada en `KitDrazgo.PIEZAS` con
`"centrado": true`). Dos materiales de Blender, cada uno su malla: `drazgo_cristal_nucleo` (#2A55FF; el cuerpo facetado)
y `drazgo_cristal_aristas` (#8FB0FF; 18 varillas prismáticas de 1,5–2 cm sobre las aristas, que dibujan las facetas).
Ningún color con los tres canales > 0,9 (nada blanco). Con ×1,25 y ×1,0 (escalas de §5.4) las proporciones se aguantan.

**`pedestal_alto`.** Plinto de 2,4 × 2,4 × 1,3 m (zócalo, cuerpo y cornisa/moldura; no se sube: el salto es de 1 m),
columna estriada de radio 0,35 (reutiliza `fuste()`) hasta 2,85 m y un **remate** de 2,85 a 3,0 m (platillo con cuatro
garras/cuernos que suben hasta 3,1 m, sin tapar el hueco central). El cristal flota con el centro a 3,6 m (§⑦): su
punta de abajo queda a 3,225 m, 12,5 cm sobre el remate. Nodo vacío **`Cristal`** en (0, 3,6, 0) (Godot) donde se cuelga.

> Corrección al prompt: §⑦ dice «borde de abajo a 3,15 m», que sale de un cristal de 0,9 m; con 0,75 m son **3,225 m**.
> El centro a 3,6 m manda. A esa altura ni saltando llega la espada.

**`puerta_losa_grande`.** Cuatro nodos hijos de la raíz, cada uno con su(s) malla(s), para que el código los mueva solo:
- `Marco`: jambas de 0,8 m de ancho y dintel de 0,9 m de alto, a ambos lados del hueco de 6 × 4,5 m (la pieza entera
  mide 7,6 × 5,4 × 1,0), con sillares, aros de pinchos de hierro y el emblema de la luna en el dintel.
- `Losa`: la losa de 6 × 4,5 × 0,8 m (con bandas de hierro y juntas), a ras de suelo; el código la hunde. Lleva un
  **campo liso** de 2,2 × 2,1 m centrado a 3,0 m de alto donde se lee el sello (decisión al implementar: el rehundido
  circular no se pudo hacer con sillares sin juntas que mordieran el anillo).
- `SelloIzq` y `SelloDer`: el sello de 1,6 m de diámetro (anillo de 0,18 m con símbolo interior), partido en vertical en
  dos mitades con una rendija de 4 cm; cada una, **su propio nodo y su propio material** (`drazgo_sello_izq`,
  `drazgo_sello_der`, cobalto #2A55FF con emisión), hijas de `Losa` (se hunden con ella) y a 2 cm por delante.
  Origen de cada mitad en el centro del sello, para poder apagarlas, moverlas o girarlas por separado.
- Nodo vacío `CentroSello` en (0, 3,0, 0,4) de la pieza, hijo de la raíz y no de la losa (de aquí parten los hilos de luz).
Orientación: el frente (con el sello) mira a +Z.

**`relieve_baston`.** El panel de **campo liso de 2,4 × 1,6 m** (fondo de 12 cm) con un marco simple (dintel y dos
montantes de piedra verde oscura, 0,15 m) y el relieve de 3 capas (4, 8 y 12 cm de saliente) hacia el frente, con los
tonos del kit (verde → ocre → claro, más claro cuanto más sale). Origen en el centro de la base del campo; sin cara
trasera. Se cuelga de un muro (el chaflán del pasillo del tramo 4, mirando al sureste). **Sin emisión, sin luz y sin
cobalto.** Motivo (aprobado; borrador a la vista en `recursos/relieve_borrador_cerca.png` y
`recursos/relieve_borrador_juego.png`, vértices en `recursos/relieve_baston_borrador.json`, 351 triángulos de relieve):
una figura con túnica larga y sombrero, sin armadura, alarga el brazo y sostiene un bastón; del remate del bastón sale
un trazo hasta un cristal facetado que flota sobre una columna con plinto y capitel; a la derecha, una puerta con su
marco y el sello en anillo partido en dos mitades desfasadas.
- Los vértices viven en **`docs/niveles/tutorial_04_relieve.json`** (mismo formato que `tutorial_03_grabados.json`: `ancho`,
  `alto`, capas con `saliente_cm` y formas `borde`/`huecos`; motivo `relieve_baston`). Se parte de la copia de
  `recursos/relieve_baston_borrador.json` (con la nota actualizada). Cambiar el JSON y regenerar cambia el `.glb`.
- `tallas.leer_motivo(id, fichero=GRABADOS_JSON)` gana el parámetro `fichero` (por defecto no cambia nada).
- **Mejoras del borrador a incluir** (las pidió Álvaro al ver la maqueta o quedaron anotadas): el trazo nace en el centro
  del remate del bastón y termina en la punta izquierda del cristal, más fino que el bastón; sin barras de pliegue
  sueltas; sombrero a 8 cm y cabeza a 12 cm; ninguna forma coplanar solapada con otra (evita parpadeos). Pendiente de
  ajuste visual, no bloqueante: el trazo se lee algo rígido («brazo de grúa»); se prueba una curva suave o tres trazos
  cortos y se enseña antes de dar por bueno.
- **Legibilidad (criterio de Álvaro):** a la cámara del juego de noche se distingue el conjunto (figura, columna con
  cristal, puerta) y no llama la atención. Si al verlo en Godot se pierde el bastón o el trazo, se aumenta el saliente
  de esas capas (valores del JSON, no del script), nunca el color.

**`balaustrada_*_2`.** Tramos de 2 m, 1 m de alto y 0,5 de fondo: zócalo, pasamanos de piedra con remate claro y
balaustres cuadrados toscos con anillo (pueden ser prismas de 8 lados en el modelo; el **choque** nunca es cilindro).
`entera`: 7 balaustres y dos pilastras; `huecos`: faltan cinco balaustres y un trozo de pasamanos y de zócalo (un
hueco libre de 0,8 m por donde cabe el caballero); `caida`: el zócalo partido y los balaustres y sillares tirados en el
suelo (≤ 0,3 m de alto, en una planta de 2 × 0,7 m). Para que las tres encajen entre sí, todas
miden 2 m de largo y su zócalo es del mismo alto.

### Acabado y choque en el juego (`KitDrazgo`)
- `PIEZAS`: 7 entradas nuevas con `planta`, `alto`, `tris`, `cajas`/`prisma` según la tabla. Las del sello llevan
  además `cajas_losa` (el choque de la losa, en un `StaticBody3D` aparte llamado **`ChoqueLosa`**, hijo de la pieza) para
  que el código lo hunda con la losa sin tocar el marco.
- Materiales nuevos con acabado, todos con `liso.gdshader` (ya se desvanece al tapar y admite `emision`):
  `drazgo_cristal_nucleo` (#2A55FF), `drazgo_cristal_aristas` (#8FB0FF), `drazgo_sello_izq` y `drazgo_sello_der`
  (#2A55FF), con emisión del mismo tono (nunca blanca). Se declaran en una constante `CRISTALES` (nombre → color y
  emisión), no en `PIEDRAS`. Hoy `_material()` hace `push_error` con un material desconocido: no debe dispararse.
- El resto de materiales (verde, ocre, claro, junta, hierro) ya tienen acabado. **Aviso para el código futuro:**
  `KitDrazgo.material()` cachea por nombre en `Recursos`; `SelloPuerta` deberá duplicar el material de la mitad antes de
  apagarla, o apagaría todas las puertas.

### Muestra (`muestra_drazgo`)
Un **rincón del sello** nuevo, andando al este del rincón de la cámara (constantes `SELLO_C` y `SELLO_PIEZAS`, como
`CAMARA_C`/`CAMARA_PIEZAS`), sin tocar lo que hay:
- un muro de 4 m (`muro_alto_2` × 2, sin emblema) girado 45° con el `relieve_baston` colgado, mirando al sureste, con
  espacio para ver a la cámara del juego «lejos» ×1,3 y «normal»;
- dos `pedestal_alto` con un `cristal_drazgo` en su nodo `Cristal` y la `puerta_losa_grande` entre ambos al fondo (los
  hilos y el latido son del código del tutorial: aquí, solo la luz cobalto provisional de los cristales y del sello);
- los tres tramos de `balaustrada` seguidos al borde del rincón y un cristal a ×1,25 al lado del caballero para
  comparar escalas.
Iluminación igual que el resto de la muestra (noche, luna y haces). **El relieve no lleva luz propia.**

### Casos límite
- Un `.glb` nuevo sin `import_script` de `importar_personaje.gd` en su `.import` rompe `prueba_escenario` (lección de
  `arte_reglas`): comprobarlo tras importar.
- `puerta_losa_grande` con mitades coplanares: el sello va 2 cm por delante para no parpadear.
- La hoja de vistas de la puerta debe verse de frente y de espaldas (la losa se hunde: la espalda es la sala).
- Piezas de 45° (el muro del relieve) no deben dejar al caballero atravesar el muro ni quedar tapado por el panel.
- El presupuesto del kit es solo un máximo (`tris` ≤, sin suelo del 85 %): lo comprueba `prueba_kit_drazgo`, no
  `prueba_presupuesto_triangulos` (que es de personajes).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Alto del cristal | 0,75 m | sí | `sello.py` (`ALTO_CRISTAL`) y `KitDrazgo.PIEZAS` |
| Centro del cristal sobre el pedestal | 3,6 m | no (§⑦) | nodo `Cristal` del `.glb` |
| Plinto / columna / remate | 1,3 m · r 0,35 hasta 2,85 m · hasta 3,0–3,1 m | sí | `sello.py` |
| Hueco de la puerta / losa | 6 × 4,5 m / 0,8 m de grueso | no (§⑦) | `sello.py` |
| Sello | Ø 1,6 m a 3,0 m, rendija de 4 cm | sí | `sello.py` |
| Salientes del relieve | 4 · 8 · 12 cm | sí | `docs/niveles/tutorial_04_relieve.json` |
| Emisión de cristal y sello | color del material (sin blanco) | sí | `KitDrazgo.CRISTALES` |

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Motivo del relieve | Figura con túnica y sombrero, bastón, trazo al cristal sobre pedestal alto, puerta con el sello partido (maqueta aprobada) | otros motivos: ya aprobado en ⑥ | Álvaro |
| Legibilidad del relieve | Tres capas 4/8/12 cm en tonos de piedra, sin emisión ni color propio | cobalto o luz: llamaría la atención | Álvaro (visto bueno a la maqueta) |
| Código de las piezas | Módulo nuevo `sello.py` registrado en `drazgo_v1.PIEZAS` | seguir en `drazgo_v1.py` (627 líneas): crece más y toca lo existente | Claude |
| Ids de la balaustrada | `balaustrada_entera_2`, `_huecos_2`, `_caida_2` | un solo `balaustrada_rota` con variantes: el kit es una pieza por id | Claude |
| Panel del relieve | Pieza autónoma con campo y marco, que se cuelga de un muro | solo el relieve sin fondo (como los grabados): el chaflán del tramo 4 es un muro simple, sin nodo `Hueco` | Claude |
| Origen del cristal | En su centro (excepción) | a ras de suelo: obligaría a compensar el giro y la flotación | Claude |
| Choque de la puerta | `Choque` (marco) y `ChoqueLosa` (losa) en cuerpos separados | un único cuerpo: no se podría hundir la losa sin el marco | Claude |
| Choque de las columnas | `prisma` octogonal del catálogo | cilindro: el caballero se engancha en las aristas | CLAUDE.md |
| Hoja de vistas | `hoja_sello.png` nueva | ampliar `hoja_kit.png`: «sin tocar lo que hay» | Claude |
| Alto del cristal sobre el pedestal | Punta a 3,225 m (no 3,15 m) | mantener 3,15 m: obligaría a un cristal de 0,9 m | Claude |

## Impacto en lo existente

- `KitDrazgo.PIEZAS` pasa de 32 a 39 piezas: `prueba_kit_drazgo` (`TODAS`, `SIN_CHOQUE`) y su ficha se actualizan.
- `KitDrazgo._material()` hoy falla con materiales sin acabado: se añade `CRISTALES`.
- `muestra_drazgo` suma un rincón; el guion `muestra_drazgo` suma fotos (no cambia las existentes).
- El plan del tutorial 04 (`docs/niveles/tutorial_04_tareas.md`) ya cuenta con esta tarea «en paralelo» (nº 4);
  `kit-drazgo` y `kit-drazgo-camara` están `implementada`. No hay contradicción con mecánicas.
- `docs/drazgos.md` (lista de piezas y la nota «el motivo lo decide Álvaro (pendiente)» del `panel_relieve`) se amplía.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/drazgo/sello.py` (nuevo) | Las 7 funciones de pieza |
| `arte/escenario/drazgo/drazgo_v1.py` | Registrar las 7 en `PIEZAS` y `ROTULOS`; `hoja()` suma `hoja_sello.png`; nodos hijos al exportar la puerta |
| `arte/escenario/drazgo/tallas.py` | `leer_motivo(id, fichero=…)` |
| `docs/niveles/tutorial_04_relieve.json` (nuevo) | Vértices del relieve |
| `arte/exportados/drazgo/drazgo_<id>_v1.glb` (7) y copia en `juego/arte/drazgo/` | Se generan (y sus `.import`) |
| `arte/previews/drazgo/hoja_sello.png`, `…/muestra/` | Hoja de vistas y fotos de la muestra |
| `juego/scripts/escenario/kit_drazgo.gd` | 7 entradas en `PIEZAS`, `CRISTALES`, `ChoqueLosa`, flag `centrado` |
| `juego/scripts/escenario/muestra_drazgo.gd` | `SELLO_C`, `SELLO_PIEZAS`, rincón y luz del sello |
| `juego/pruebas/guiones/muestra_drazgo.gd` | Camina al rincón y fotos del relieve |
| `juego/pruebas/unitarias/prueba_kit_drazgo.gd` | Piezas nuevas y comprobaciones propias |
| `docs/drazgos.md` | Piezas nuevas, color cobalto |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md` (obligatoria), `arte.md` (drazgo, comandos de
  Blender y de importación), `escenario_objetos.md` (`KitDrazgo`, `muestra_drazgo`), `pruebas.md`; `docs/drazgos.md`;
  `docs/niveles/tutorial_04_prompt.md` §1, ⑥, ⑦, §5.4, §5.5. Código: `tallas.py` (`relieve`, `fuste`, `sillar`, `leer_motivo`),
  `drazgo_v1.py` (`grabado`, `PIEZAS`, `ficha`, `hoja`), `kit_drazgo.gd` (`crear`, `_choque`, `_material`).
- **Actualizar al terminar:** `arte.md` (sello.py, JSON del relieve, `hoja_sello`), `escenario_objetos.md` (39 piezas,
  `CRISTALES`, `ChoqueLosa`, rincón del sello), `pruebas.md` (guion y unitaria), `documentacion.md` (el JSON nuevo en
  `docs/niveles/`), `docs/drazgos.md`; palabras clave nuevas en los índices: cristal, pedestal, sello, balaustrada,
  mirador, relieve del bastón.
- **Corregido durante el refinado:** nada en las fichas. Anotado aquí: el 3,15 m del prompt §⑦ (arriba).

## Arte y sonido

Sin sonido. Piezas en las tablas de arriba. Mediciones: cada pieza cabe en su planta y su alto (`medir()`), con el
presupuesto de triángulos del kit (≤ 2.500; el relieve ≤ 1.500). Referencias: `recursos/relieve_borrador_cerca.png`,
`recursos/relieve_borrador_juego.png`, `recursos/relieve_baston_borrador.json`; `docs/niveles/tutorial_04_mapa.png`.
Lección de `arte_reglas`: los renders de Blender no llevan la veta ni la trama que añade `importar_personaje.gd`: los
materiales se valoran en Godot.

## Plan de implementación

1. `tallas.leer_motivo(fichero)` y `docs/niveles/tutorial_04_relieve.json` (copia del borrador con las mejoras). Valida
   que el relieve de la maqueta sale igual (351 triángulos de relieve).
2. `sello.py`: `cristal_drazgo` y `pedestal_alto`; registrarlos en `PIEZAS`; `medir()` y una hoja parcial.
3. `puerta_losa_grande` (con nodos `Marco`, `Losa`, `SelloIzq`, `SelloDer`, `CentroSello`).
4. `relieve_baston` (JSON → mallas) y la comprobación de legibilidad de noche en Blender.
5. Las tres balaustradas.
6. Exportar los `.glb`, importarlos en Godot (`importar_personaje.gd` en el `.import`) y generar `hoja_sello.png`.
7. `KitDrazgo`: `PIEZAS`, `CRISTALES`, `ChoqueLosa`, `centrado`. Actualizar `prueba_kit_drazgo` y que esté en verde.
8. Muestra: rincón del sello, luces, guion con fotos desde la cámara del juego («lejos» ×1,3 y «normal»).
9. **Enseñar a Álvaro** la hoja de vistas y el relieve en la muestra; ajustar con su feedback (el trazo del relieve, el
   saliente del bastón).
10. Actualizar el conocimiento (fichas de «Conocimiento») y `pruebas.bat cambios` en verde.

## Criterios de aceptación

- [x] **CA1** — Las 7 piezas existen como `.glb`, están en `KitDrazgo.PIEZAS` y cada una cabe en su planta, su alto y su presupuesto (≤ 2.500; relieve ≤ 1.500) · *Cómo:* `prueba_kit_drazgo` (`prueba_catalogo`, `prueba_medidas`) y `medir()`
- [x] **CA2** — El cristal tiene dos mallas con materiales `drazgo_cristal_nucleo` y `drazgo_cristal_aristas`, con los colores #2A55FF y #8FB0FF y emisión, y ningún material de las piezas nuevas es blanco (todos los canales < 0,9) · *Cómo:* unitaria nueva, tras romperla (cambiar un color a blanco → falla)
- [x] **CA3** — `pedestal_alto`: plinto de 2,4 × 2,4 × 1,3, columna de radio 0,35 hasta 3,0 m, nodo `Cristal` a 3,6 m, choque con caja y `prisma`, **sin ningún `CylinderShape3D`** · *Cómo:* unitaria
- [x] **CA4** — `puerta_losa_grande`: nodos `Marco`, `Losa`, `SelloIzq`, `SelloDer` (cada mitad con malla y material propios y distintos), losa de 6 × 4,5 × 0,8, sello de 1,6 m centrado a 3,0 m, `ChoqueLosa` independiente de `Choque` · *Cómo:* unitaria; romperla renombrando un nodo
- [x] **CA5** — El relieve sale de `docs/niveles/tutorial_04_relieve.json`: cambiar un vértice del JSON y regenerar cambia el `.glb` · *Cómo:* prueba manual en el piloto (se anota en `PROGRESO.md`) y `prueba_kit_drazgo` lee el JSON
- [x] **CA6** — Las piezas sin choque lo dicen, las demás chocan, y el caballero no atraviesa pedestal, puerta ni balaustrada en la muestra · *Cómo:* guion `muestra_drazgo` ampliado (se camina contra cada una)
- [x] **CA7** — Todos los materiales de las piezas nuevas se desvanecen al taparte y traen la oclusión en el vértice · *Cómo:* `prueba_acabado` con las ids nuevas
- [ ] **CA8** — La hoja de vistas `arte/previews/drazgo/hoja_sello.png` enseña cada pieza (la puerta, por delante y por detrás) · *Cómo:* Álvaro la ve
- [ ] **CA9** — El relieve, colgado en el rincón de la muestra y visto desde la cámara del juego de noche y sin luz propia, **se lee si se mira y no llama la atención** · *Cómo:* fotos del guion (`--capturas`) y visto bueno de Álvaro
- [x] **CA10** — `pruebas.bat cambios` en verde, sin `ERROR` de Godot ni fugas, y `prueba_conocimiento` en verde con los archivos nuevos en sus fichas · *Cómo:* `juego/pruebas/resultado.txt`

## Pruebas

- **Unitaria** `prueba_kit_drazgo.gd`: `TODAS` + 7 ids; `SIN_CHOQUE` + cristal, relieve y balaustrada caída; comprobaciones
  nuevas: colores/emisión del cristal y sin blanco, nodos de la puerta, mitades del sello con material distinto, nodo
  `Cristal` a 3,6 m, sin cilindros en los choques, `ChoqueLosa`, el JSON del relieve existe con tres capas.
  Se rompen a propósito: material blanco, nodo renombrado, `CylinderShape3D`, JSON sin capas.
- **Guion** `muestra_drazgo`: llega andando al rincón del sello, no atraviesa pedestales ni puerta y deja las fotos.

## Riesgos

- **Legibilidad del relieve en Godot** distinta de la de Blender (luz, niebla, trama de piedra): puede pedir más saliente.
  Se prueba en el paso 8 y es criterio de Álvaro.
- **Puerta de 7,6 × 5,4 m** con nodos separables: `fundir()` hoy une todo por material; hay que fundir por subgrupo.
  Riesgo medio; tamaño total M-L.
- **Sellos con emisión:** `liso.gdshader` admite `emision` (color) pero no energía; si el cobalto no «brilla», se pide un
  retoque del shader a otra tarea.
- **Encaje con el nivel:** el tramo 4 usará estas piezas con la orientación y el desplazamiento de su propio plan; aquí
  solo se fijan el origen y el frente de cada pieza.

## Preguntas abiertas

Valores por defecto aceptados salvo que Álvaro diga otra cosa:
- La balaustrada se parte en tres ids (entera, con huecos, caída) y la caída no tiene choque.
- La puerta grande lleva su marco dentro de la misma pieza (7,6 × 5,4 m en total).
- El panel del relieve lleva marco y campo propios.

## Historial

- 2026-12-20 — aprobada por Álvaro. Creada: el motivo y la lectura del relieve se aprobaron con una maqueta en Blender (noche, sin luz propia).
- 2026-12-20 — implementada. CA1–CA7 y CA10 verificados (`prueba_kit_drazgo`, guion `muestra_drazgo`, batería completa: dos fallos intermitentes —`aldea` y un cierre del motor de `muestra_drazgo` con 4 guiones a la vez— que pasan al repetirlos solos). CA8 (hoja `hoja_sello.png`) y CA9 (lectura del relieve en la cámara del juego) quedan para el visto bueno de Álvaro. Desviaciones: campo liso en vez de rehundido circular en la losa, `CentroSello` en la raíz, planta de `balaustrada_caida_2` de 2 × 0,7 m y hueco de 0,8 m en la rota.
- 2026-12-20 — el sello pasa a ser una runa orca (aro de espinas en gancho y tridente de colmillos), a petición de Álvaro; el del relieve, igual en pequeño.
- 2026-12-20 — relieve más marcado a petición de Álvaro: salientes 6/12/18 cm (antes 4/8/12) y bastón, remate y trazo más gruesos (451 triángulos).
- 2026-12-20 — tonos del relieve aclarados a petición de Álvaro: capas de 6, 12 y 18 cm en ocre, claro y hueso (nuevo material `drazgo_hueso`, con su acabado en `KitDrazgo`). Sigue siendo piedra, sin emisión.
