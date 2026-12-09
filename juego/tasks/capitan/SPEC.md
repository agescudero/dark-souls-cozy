# El capitán de la guardia: variante del caballero con capa y pluma doradas y abalorios

- **Tarea:** `capitan`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-08 · **Última revisión:** 2026-12-08

## Petición original

> Vamos a diseñar un nuevo modelo para el capitán de la guardia. Será nuestro personaje caballero de base, pero con
> una capa dorada, pluma dorada también, y más abalorios. Tendrá por el momento las mismas animaciones que el caballero.

(El nombre llegó como `CAPITAN`; normalizado a `capitan`.)

## Resumen

Un personaje nuevo, el **capitán de la guardia**: el caballero v3 (mismo muñeco, mismas medidas, misma espada, misma
armadura) con uniforme de oficial: capa de paño dorado con forro granate, pluma dorada más grande, corona de laurel
en el yelmo, charreteras con flecos, banda granate cruzada con medallas, cordón de honor y borlas. El escudo lleva
el emblema de la guardia (torre dorada sobre granate). Hereda **todos los clips del caballero** sin animar nada
nuevo. En el juego aparece como personaje de exhibición (`Deambulante`) en la sala del trono, el probador de
personajes. No tiene IA ni combate todavía.

## Experiencia de juego buscada

Al entrar en la sala del trono, el capitán pasea cerca de la entrada como si la custodiara. A primera vista, con la
cámara isométrica, tiene que leerse como **«un caballero como yo, pero de más rango»**: la misma familia visual que
el protagonista, pero que no se confunde con él. Lo distinguen la silueta (hombros más anchos por las charreteras,
pluma más alta y frondosa, laurel en el yelmo, un 8 % más alto) y el color (dos colores de uniforme, ocre y granate,
frente al rojo y azul del protagonista). El dorado de la tela es **paño mate**, no metal: los adornos metálicos
(ribetes, laurel, medallas, torre) brillan y la tela no, así que no se funden en una mancha. Tono sombrío y
señorial, nada de oro chillón.

## Alcance

- **Incluye:**
  - Modelo por código `arte/personajes/capitan/capitan_v1.py`, construido sobre `caballero_v3.construir()`.
  - Variante `capitan` en `animaciones_v3.py`: `.glb` con **todos los clips** que se generan para el caballero
    (los mismos de `ANIMS`, como hacen los esqueletos), con capa y pluma simuladas y horneadas.
  - Medición de holguras de las piezas nuevas en `comprobar_choques.py`.
  - Vistas previas: frente, juego, espalda y una hoja comparando caballero y capitán lado a lado.
  - Escena `juego/escenas/capitan.tscn` (`Deambulante`, escala 1,08) colocada en la sala del trono.
  - Prueba de juego: el capitán está en la sala y pasea (ampliar `pruebas/guiones/trono.gd`).
  - Documentación: `docs/capitan.md` nuevo; `CLAUDE.md`, `juego/README.md` y `docs/biblia_arte.md` actualizados.
- **No incluye:**
  - IA, diálogo, combate o reacciones (que salude al caballero, que pelee...). Será otra tarea.
  - Clips propios (saludo militar, firmes...). «Por el momento las mismas animaciones que el caballero.»
  - Piezas del hechicero (túnica, sombrero, bastón): el capitán **no** las lleva.
  - Cambios en el caballero protagonista: su `.glb`, su aspecto, sus triángulos y sus holguras no cambian.
  - Muelles en flecos, borlas o cordón: en la v1 son piezas rígidas (ver «Decisiones»).
  - Cambiar el emblema del escudo del protagonista (la estrella sigue siendo provisional, eso es aparte).

## Diseño

### Aspecto (pieza a pieza)

Base: todo el caballero v3 tal cual (`docs/caballero.md`): yelmo con visera en pico, armadura de acero oscuro,
ribetes dorados, cinturón, espada. Cambia o se añade:

| Pieza | Cómo es | Pivote (cuelga de) |
|---|---|---|
| **Capa** | Misma forma y mismo `rig_capa` (3 × 3 huesos) que el caballero, en **paño ocre** mate. Lleva un **forro granate** por dentro: una segunda banda paralela algo más cerca del cuerpo (≈ 4 mm), con los mismos pesos, que se ve al ondear y por los bordes. | `capa` |
| **Pluma** | Más grande y frondosa: ≈ 20 % más gruesa y ≈ 10 % más larga que la del caballero, y 4 mechones en vez de 2 (dos a cada lado, a distinta altura). Pluma en **ocre** y mechones en **ocre oscuro**. Sigue con `rig_penacho` de 6 huesos y sus muelles. | `cabeza` |
| **Corona de laurel** | Aro dorado metálico alrededor del yelmo, por encima de la visera superior y por debajo del porta-penacho, con ≈ 8 hojas por lado (rombos alargados y algo inclinados, como una rama), que se cierran por detrás. No tapa la rendija. | `cabeza` |
| **Charreteras** | Sobre cada hombrera, un disco dorado ovalado algo más ancho que la hombrera, con una fila de **flecos** (≈ 8 cilindros finos de oro, de ≈ 5 cm) colgando por fuera y por detrás. Ensanchan la silueta. | `hombro_R` / `hombro_L` |
| **Banda cruzada** | Banda granate de hombro derecho a cadera izquierda sobre la coraza y el peto, pegada a ellos y siguiendo su forma. Pieza rígida. | `torso` |
| **Medallas** | 3 medallas pequeñas (discos dorados de ≈ 2,5 cm con cinta granate corta) en el lado izquierdo del pecho, sobre la banda o junto a ella. | `torso` |
| **Broche de la capa** | Disco dorado grande a cada lado del cuello, donde nace la capa. | `torso` |
| **Cordón de honor** | Cordón dorado trenzado (tubo fino) que sale de la charretera derecha y cuelga en curva sobre el pecho hasta el centro del peto. Rígido. | `torso` (no del brazo: así no atraviesa la coraza al mover el brazo; se comprueba que no choca con la hombrera) |
| **Borlas** | 2 borlas doradas (cono con flecos) colgando del cinturón, en los costados delanteros, sobre el faldón. Rígidas. | `torso` |
| **Escudo** | Misma forma y mismo borde dorado. **Campo granate** y, en lugar de la estrella, una **torre almenada dorada** (cuerpo, tres almenas y puerta oscura). | `mano_L` |

### Paleta del capitán (se añade a `docs/biblia_arte.md`)

| Nombre | Color | Material | Uso |
|---|---|---|---|
| pano_ocre | `#A88437` | rugosidad 0,85, metal 0 | capa, pluma |
| pano_ocre_oscuro | `#6E5424` | rugosidad 0,9, metal 0 | mechones de la pluma |
| granate | `#5C1A1F` | rugosidad 0,85, metal 0 | forro de la capa, banda, cintas, campo del escudo |
| oro | `#C8962E` | el del caballero | laurel, charreteras, flecos, medallas, broches, cordón, borlas, torre |
| puerta | `#0E0F11` | el material `rendija` | puerta de la torre |

Valores iniciales, **ajustables** tras verlos en render y en el juego, con su iluminación sombría.

### Parámetros

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Escala en el juego | 1,08 | sí | `capitan.tscn`, nodo `Modelo` |
| Colisión | cilindro: altura 1,03 m, radio 0,26 m, centro a 0,515 m | sí | `capitan.tscn` |
| Capa de colisión / máscara | `NEUTRALES` (32) / 35, como el rey | no | `capitan.tscn` |
| Posición inicial | (8,6, 0, 11,8): sala del trono, junto a la entrada desde el pasillo | sí | `demo.tscn`, nodo `Guardia/Capitan` |
| Paseo | `radio_paseo` 2,0 m (el capitán no se aleja de la entrada); resto, los valores por defecto de `Deambulante` | sí | `demo.tscn` |
| Presupuesto de triángulos | objetivo ≤ 6.000; tope 6.500 | sí (consultando) | `capitan_v1.py` imprime `TRIANGULOS` |
| Grosor de la pluma / largo | ×1,2 / ×1,1 sobre el caballero | sí | `capitan_v1.py` |

### Casos límite

- **Clips del hechicero sin bastón:** `lanzar` se exporta aunque el capitán no lleve bastón (los esqueletos ya lo
  hacen así). No debe fallar; si algún clip necesita el bastón, se omite solo ese y se documenta.
- **`ataque_caida` y `atacar_5`:** la espada roza el suelo; el capitán es el mismo muñeco, así que la holgura
  hoja–suelo tiene que dar lo mismo que en el caballero.
- **Voltereta (`rodar`) y `caer_bocabajo`:** con la pluma más grande, el laurel, las charreteras y las borlas,
  ninguna pieza nueva debe atravesar el suelo de forma visible. Pluma y capa siguen con su colisión con el suelo.
  `caer_bocabajo` ya tiene en el caballero −7,9 cm de hoja–suelo (conocido); no debe empeorar.
- **Escala 1,08:** la colisión de la escena se ajusta a esa altura; el capitán no debe atascarse en el pasillo ni
  quedarse enganchado con la realeza (el `T_ATASCO` de `Deambulante` ya lo cubre).
- **Prueba del trono:** el guion cuenta los hijos del nodo `Realeza` (tienen que ser 4). Por eso el capitán va en un
  nodo hermano `Guardia`, no dentro de `Realeza`.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Papel en esta tarea | Modelo + `.glb` + `Deambulante` en la sala del trono | PNJ de la aldea, enemigo o jefe: mucho más código e IA, otra tarea. Solo el modelo: no se vería en el juego | Álvaro |
| Abalorios | Laurel + pluma mayor, charreteras con flecos, banda y medallas, cordón y borlas (todos) | — | Álvaro |
| Dorado de capa y pluma | Paño ocre mate con forro granate | Oro brillante como los ribetes: la tela parecería de metal y se fundiría con los adornos | Álvaro |
| Armadura y escudo | Armadura igual; escudo con emblema propio | Todo igual (menos rango); armadura más noble (se aleja de la familia del protagonista y cuesta más) | Álvaro |
| Color secundario | Granate | Azul noche (se acerca al azul real del rey), negro | Álvaro |
| Emblema | Torre almenada | Yelmo de pico, llave, espadas cruzadas (aprietan en la lágrima) | Álvaro |
| Adorno del yelmo | Corona de laurel + pluma mayor | Cresta metálica; solo pluma mayor | Álvaro |
| Tamaño | Escala 1,08 en el juego | 1,0 (sin presencia); 1,2 (talla de jefe) | Álvaro |
| Cómo se reutiliza el caballero | `capitan_v1.py` llama a `caballero_v3.construir()` y después recolorea y añade piezas. Si para la pluma mayor o el escudo hace falta parametrizar `construir()`, se permite con **valores por defecto que dejan al caballero idéntico** | Copiar `caballero_v3.py` entero (duplicado que se desincroniza) | Claude |
| Piezas del hechicero | No se añaden (`anadir_hechicero` no se llama) | Llevarlas ocultas como el protagonista: triángulos inútiles en un PNJ | Claude |
| Flecos, borlas y cordón | Rígidos en la v1 | Con muelles: más esqueletos y más simulación para piezas de 5 cm que apenas se notan con la cámara isométrica. Si Álvaro los ve de plástico, se añaden en una v1.1 | Claude |
| Forro de la capa | Segunda banda con los mismos pesos | Material de dos caras: Godot y el acabado de `importar_personaje.gd` no lo distinguen bien | Claude |
| Cordón colgado del torso | Pivote `torso` | Del brazo: atravesaría la coraza al mover el brazo | Claude |
| Presupuesto | Objetivo ≤ 6.000, tope 6.500 | El protagonista tiene < 6.000 y la realeza 7.000; el capitán está entre los dos | Claude |
| Dónde va en la escena | Nodo `Guardia` hermano de `Realeza` | Dentro de `Realeza`: rompe la cuenta de 4 de `trono.gd` y no es de la realeza | Claude |
| Versión | `capitan_v1` (archivos `_v1`) | — | Claude |

## Impacto en lo existente

- **Nuevos:** `arte/personajes/capitan/capitan_v1.py`; `arte/exportados/capitan/capitan_v1_animado.glb`;
  `arte/previews/capitan/`; `juego/arte/capitan/capitan_v1_animado.glb` (+ `.import` con
  `import_script/path` = `arte/importar_personaje.gd`, como todos los personajes); `juego/escenas/capitan.tscn`;
  `docs/capitan.md`.
- **Modificados:**
  - `arte/personajes/caballero/animaciones_v3.py`: rama `PERSONAJE == "capitan"` (importa `capitan_v1`,
    `ARCHIVO = "capitan_v1_animado.glb"`), sin filtrar clips. El `render` del caballero oculta `mago_`/`baston_`;
    con el capitán no hay nada que ocultar.
  - `arte/personajes/caballero/comprobar_choques.py`: acepta `personaje capitan` y mide las piezas nuevas (ver
    «Arte y sonido»).
  - `arte/personajes/caballero/caballero_v3.py`: **solo si hace falta** parametrizar (decisión de arriba); el
    caballero debe salir igual.
  - `juego/escenas/demo.tscn`: nodo `Guardia` con `Capitan`.
  - `juego/pruebas/guiones/trono.gd`: comprobaciones del capitán.
  - `CLAUDE.md` (estado, comandos de Blender, lista de carpetas de `juego/arte/<personaje>/`), `juego/README.md`,
    `docs/biblia_arte.md` (paleta del capitán).
- **Contradicciones detectadas y cómo se resuelven:**
  - Exceso de dorado frente a los adornos de oro → tela en paño ocre mate, metal solo en los adornos.
  - Confusión con el protagonista con la cámara isométrica → silueta (charreteras, pluma, laurel, escala) y colores
    distintos.
  - Choques nuevos con escudo y espada → se miden en todos los clips (lección de `CLAUDE.md`: «mide siempre»).
  - Cuenta de la realeza en `trono.gd` → nodo `Guardia` aparte.

## Arte y sonido

- **Modelo:** ver «Diseño». Referencia visual: el caballero v3 (`arte/previews/caballero/v3_frente.png`,
  `v3_juego.png`). No hay imágenes de Álvaro para esta tarea.
- **Animaciones:** ninguna nueva; todos los clips de `ANIMS` del caballero, a 24 fps, con capa y pluma simuladas y
  horneadas (mismo `VIENTO` relativo).
- **Holguras que hay que medir** (`comprobar_choques.py -- personaje capitan <clips>`), **todas ≥ 0 en todos los
  clips** (salvo el −7,9 cm conocido de hoja–suelo en `caer_bocabajo`, que no debe empeorar):
  - las del caballero: escudo–yelmo, hoja–cabeza/coraza, hoja–suelo; el laurel cuenta como parte de la cabeza;
  - **escudo–charretera izquierda** y **hoja–charretera derecha** (con sus flecos);
  - **escudo y hoja contra banda, medallas, broches, cordón y borlas**;
  - **charreteras contra yelmo/laurel** (los hombros suben en algunos clips);
  - **cordón contra hombrera derecha** (el cordón es del torso; la hombrera, del brazo);
  - piezas nuevas contra el suelo en `rodar` y `caer_bocabajo`.
  Si un par da negativo, se corrige la pieza (tamaño, posición, inclinación), **no la animación**: el capitán
  comparte los clips del protagonista.
- **Vistas previas** en `arte/previews/capitan/`: `capitan_frente.png`, `capitan_juego.png`, `capitan_espalda.png`
  (que se vea el forro y la torre no, la espalda sí: la capa) y `comparativa_caballero.png` (caballero y capitán
  lado a lado, vista de juego). Fotogramas de `correr`, `guardia` y `atacar_4` en hoja de contactos. En el juego:
  captura en la sala del trono con la luz sombría.
- **Sonido:** no aplica (como `Deambulante`, no emite sonidos propios).

## Plan de implementación

1. **Modelo:** `capitan_v1.py` con todas las piezas y la paleta; imprime triángulos y renderiza frente, juego,
   espalda y la comparativa. Si toca `caballero_v3.py`, regenerar el caballero y comprobar que da 4.904 triángulos
   y el mismo aspecto. → Enseñar las vistas a Álvaro.
2. **Animación:** rama `capitan` en `animaciones_v3.py`; exportar el `.glb` con todos los clips. Render de `correr`,
   `guardia`, `atacar_4`, `rodar`.
3. **Holguras:** ampliar `comprobar_choques.py` con los pares nuevos, validarlo rompiendo una pieza a propósito
   (charretera desplazada hacia el escudo → debe dar negativo) y corregir piezas hasta tener todo ≥ 0.
4. **Juego:** copiar el `.glb` a `juego/arte/capitan/`, `.import` con el script de importación, `--import`;
   `capitan.tscn`; nodo `Guardia/Capitan` en `demo.tscn`.
5. **Pruebas:** ampliar `trono.gd`; validarlo rompiéndolo; `pruebas.bat` en verde.
6. **Documentación** y captura en el juego para Álvaro.

## Criterios de aceptación

- [x] **CA1** — Existe `arte/personajes/capitan/capitan_v1.py` y genera el modelo con todas las piezas de «Diseño»
  y la paleta del capitán. · *Cómo se comprueba:* vistas `capitan_frente/juego/espalda.png` y la comparativa.
- [x] **CA2** — Triángulos ≤ 6.500 (objetivo ≤ 6.000), anotados en `docs/capitan.md`. · *Cómo:* `TRIANGULOS` del script.
- [x] **CA3** — El caballero protagonista no cambia: si se ha tocado `caballero_v3.py`, el caballero regenerado da
  4.904 triángulos, su `.glb` lleva los mismos 20 clips y sus holguras no cambian. · *Cómo:* salida del script y
  `comprobar_choques.py` del caballero antes y después.
- [x] **CA4** — `animaciones_v3.py -- personaje capitan` exporta `arte/exportados/capitan/capitan_v1_animado.glb`
  con los mismos clips que el caballero (incluidos `reposo`, `caminar`, `correr`, el combo, `guardia`, `rodar`,
  `ataque_caida`); capa y pluma se mueven horneadas. · *Cómo:* `utilidades/inspeccionar.gd` lista los clips; hoja de
  fotogramas de `correr`.
- [x] **CA5** — Todas las holguras de «Arte y sonido» ≥ 0 en todos los clips (salvo la excepción conocida, sin
  empeorar), y la medición nueva se ha validado rompiéndola a propósito. · *Cómo:* `comprobar_choques.py -- personaje
  capitan` sobre todos los clips; informe en `docs/capitan.md`.
- [ ] **CA6** — El dorado de la tela se distingue del oro metálico de los adornos y el forro granate se ve al ondear.
  · *Cómo:* vistas previas y captura en el juego; lo valida Álvaro.
- [ ] **CA7** — En la vista de juego el capitán no se confunde con el protagonista. · *Cómo:* comparativa y captura en
  el juego con los dos a la vez; lo valida Álvaro.
- [x] **CA8** — En la demo, el capitán está en la sala del trono (nodo `Guardia/Capitan`), a escala 1,08, pertenece a
  la zona `trono` y pasea sin salir de ella ni caerse; la realeza sigue siendo 4. · *Cómo:* guion `trono` ampliado.
- [x] **CA9** — El `.glb` se importa con el acabado (grano, poro y relieve) y la escena se instancia sin errores.
  · *Cómo:* unitarias existentes (modelos importados con el acabado; todas las escenas se instancian).
- [x] **CA10** — `pruebas.bat` en verde. · *Cómo:* `juego/pruebas/resultado.txt`.
- [x] **CA11** — Documentación al día: `docs/capitan.md`, `CLAUDE.md`, `juego/README.md`, `docs/biblia_arte.md`.
  · *Cómo:* revisión.

**Evidencias (2026-12-08):**
- CA1: `arte/previews/capitan/capitan_frente|juego|espalda|cerca.png`, `comparativa_caballero.png`.
- CA2: 6.324 triángulos (por debajo del tope; el objetivo de 6.000 no se alcanza).
- CA3: el penacho pasó a `caballero_v3.penacho()`; el caballero da 4.904 triángulos y el mismo hash de todos sus
  vértices antes y después (`8a3a6aa1…`). Sus clips no cambian (solo se añadió la rama `capitan`).
- CA4: `capitan_v1_animado.glb` con los 20 clips del caballero (`lanzar` y `ataque_caida` incluidos); hojas
  `hoja_correr_guardia.png` y `hoja_ataque_rodar.png`.
- CA5: **parcial; desviación en la medida.** El caballero ya tiene cruces ocultos que nunca se midieron (pomo ~2 cm
  dentro de la coraza, hombreras 3,5–5,7 cm dentro de la gola y el cráneo, cuerpo 7,2 cm bajo el suelo en
  `caer_bocabajo`), así que «≥ 0» a secas no se puede cumplir con nada en el pecho o los hombros. Se mide el
  **exceso** sobre esos cruces (`docs/capitan.md`, «Holguras»). Quedan negativos: charreteras–cabeza (hasta −4,9 cm:
  entran bajo el yelmo al subir el brazo, sin asomar) y roces de 0,3–1,1 cm con las armas en 4 clips. Validado
  rompiendo: el cordón metido en la hombrera da −6,6 cm. **Álvaro los acepta (2026-12-08)**, roces y charreteras.
- CA6, CA7: `arte/previews/capitan/juego/05_capitan.png` (capitán junto al caballero, con la luz del juego). Los valida Álvaro.
- CA8: guion `trono`, 23 comprobaciones bien. Validado rompiéndolo: sin el capitán falla «está el capitán»; con
  `radio_paseo = 0` falla «Capitan pasea».
- CA9: unitaria `modelos_con_acabado` (16) y `escenas_se_instancian` (34). Validado rompiéndolo: sin
  `import_script/path`, falla el acabado de `capitan_v1_animado.glb`.
- CA10: `pruebas.bat` completo: TODO BIEN, 0 fallos.
- CA11: `docs/capitan.md` (nuevo), `CLAUDE.md`, `juego/README.md`, `docs/biblia_arte.md`, `juego/pruebas/LEEME.md`.

## Pruebas

- **`pruebas/guiones/trono.gd` (ampliado):** el nodo `Guardia` tiene un `Deambulante` llamado `Capitan`; su
  `Modelo` tiene escala 1,08; `zona == &"trono"`; en los 10 s de paseo recorre > 1,5 m con ≥ 2 tramos sin salir de
  la sala ni caer por debajo de −0,3 m. *Se rompe a propósito:* quitar el capitán de `demo.tscn` (debe fallar
  «está el capitán») y ponerle `radio_paseo = 0` (debe fallar «pasea»).
- **Unitarias existentes:** cubren el acabado del `.glb` importado y que `capitan.tscn` se instancia. *Se rompe a
  propósito:* quitar `import_script/path` del `.import` → debe fallar la unitaria del acabado.
- **Blender (`comprobar_choques.py`):** pares nuevos. *Se rompe a propósito:* desplazar la charretera izquierda hacia
  el escudo → holgura negativa.

## Riesgos

- **Choques de las charreteras con el escudo** en `guardia`, `bloquear`, `paso_izq`/`paso_der` (holgura escudo–yelmo
  de solo 4,1 cm en el paso lateral) y con la espada en los tajos. Solución prevista: charreteras más planas y
  pegadas, flecos más cortos o solo por detrás.
- **Laurel y pluma:** el laurel no puede chocar con la base de la pluma ni con su muelle; si la pluma mayor choca con
  la capa o el suelo en `rodar`, se ajustan su radio y la colisión del penacho.
- **Presupuesto:** con todos los abalorios se roza el tope; hay que recortar lados en flecos, hojas y cordón.
- **Refactor de `caballero_v3.py`:** riesgo de cambiar sin querer al protagonista; lo cubre el CA3.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-08 — creada (dos rondas de preguntas con Álvaro).
- 2026-12-08 — aprobada por Álvaro.
- 2026-12-08 — implementación (/game-implement). Desviaciones: el cordón cuelga del broche izquierdo, no de la
  charretera derecha (en la derecha lo atravesaba el pomo); las charreteras cubren solo la mitad de fuera del hombro;
  la medida de holguras de CA5 pasa a «exceso sobre los cruces que ya tenía el caballero». Pendiente: que Álvaro
  decida los roces que quedan (CA5) y valide CA6 y CA7.
- 2026-12-08 — Álvaro acepta los roces que quedan y las charreteras bajo el yelmo (CA5). Implementada; CA6 y CA7
  quedan para que los valide jugando.
