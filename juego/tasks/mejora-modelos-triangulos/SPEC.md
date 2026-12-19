# Presupuesto de triángulos por categoría (directriz permanente) y plan de rediseño

- **Tarea:** `mejora-modelos-triangulos`
- **Estado:** implementada
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

> Ahora mismo hay mucha inconsistencia entre el tope de triángulos de cada modelo. Se da incluso el caso de que los
> aldeanos son el modelo más detallado, lo que no tiene sentido. Vamos a replantear límites y que quede como directriz
> permanente de juego:
> - Personaje (con sus variantes): el más detallado, unos 20.000 triángulos.
> - Realeza diseñada al inicio (reyes y variantes, caballero real, obispo y herbolario): 16.000; aplicable a otros
>   personajes importantes que hagamos.
> - Jefes: 18.000 (de momento solo el mago negro).
> - Enemigos comunes y aldeanos: 12.000.
> La tarea debe incluir una mejora en el diseño de cada personaje para ajustarse a esto.

## Resumen

Se fija una **directriz única de presupuesto de triángulos** (tabla de datos + prueba unitaria que la hace cumplir sobre
los `.glb` importados) y un **plan de rediseño por personaje** para llegar a ella. Esta tarea construye la directriz, la
prueba, **rediseña al caballero como piloto** (20.000 triángulos; fija el listón de calidad) y deja los SPEC de las demás
tareas; el resto de modelos se rediseña en 2 tareas posteriores (ver «Alcance»).

## Experiencia de juego buscada

Jerarquía visual coherente: lo más cuidado es el protagonista, luego la realeza y los personajes importantes, luego los
jefes y, por debajo, la gente común. Más silueta, volumen y accesorios legibles desde la cámara isométrica, sin cambiar
el estilo (low-poly suavizado, cabezones, tipo *Tunic*).

## Alcance

- **Incluye (esta tarea):**
  1. Tabla de categorías y asignación de cada `.glb` de personaje (`PresupuestoTriangulos`).
  2. Prueba unitaria que mide los triángulos de cada `.glb` y falla si pasa del tope o, una vez rediseñado, baja del suelo.
  3. Reescribir la directriz en `docs/biblia_arte.md`, `ia/conocimiento/estructura/arte_reglas.md` y `CLAUDE.md` (Arte).
  4. **Piloto: rediseño del caballero** (y su variante hechicero con túnica, si comparte `.glb`) hasta 17.000–20.000
     triángulos, con los clips regenerados, holguras ≥ 0 y hoja de vistas aprobada por Álvaro.
  5. Escribir los **SPEC en borrador** de las dos tareas hijas, con el plan de diseño por personaje de este documento.
- **Tareas hijas (cada una con su `/game-refine` final y validación de Álvaro por hoja de vistas):**
  - `mejora-modelos-realeza`: rey, rey oscuro, reina, reina oscura, capitán, sacerdote, curandero.
  - `mejora-modelos-comunes`: mago negro (jefe, 18.000), esqueletos (espada, arquero, sin escudo, mago), hechicero oscuro,
    12 aldeanos y 3 Rumes. (Si resulta muy larga se divide en `…-jefe`, `…-enemigos`, `…-aldeanos`.)
- **No incluye:** tronos, kit drazgo, estatua de Elanda, poblado Rume, memorial, armas rotas, sombrero caído (escenario y
  props; sus límites propios siguen en sus fichas). Tampoco cambia animaciones ni mecánicas.

## Diseño

### Categorías (datos, `juego/arte/presupuesto_triangulos.gd`, clase `PresupuestoTriangulos`)

| Categoría | Tope (triángulos) | Suelo (85 %) | Asignados |
|---|---|---|---|
| `protagonista` | 20.000 | 17.000 | `caballero_v3_animado` (+ variante hechicero si sale en su propio `.glb`) |
| `realeza` | 16.000 | 13.600 | `rey`, `rey_oscuro`, `reina`, `reina_oscura`, `capitan`, `sacerdote`, `curandero` (y todo personaje importante nuevo) |
| `jefe` | 18.000 | 15.300 | `mago_negro` |
| `comun` | 12.000 | 10.200 | `esqueleto`, `arquero`, `esqueleto_sin_escudo`, `esqueleto_mago`, `hechicero_oscuro`, 12 `aldeano_*`, 3 `rume_*` |

Equivalencias de nombres de Álvaro: caballero real = `capitan`; obispo = `sacerdote`; herbolario = `curandero`.

### Cómo se mide

- Se cuentan los triángulos de las `MeshInstance3D` **visibles en reposo** del `.glb` importado en Godot (suma de
  `ARRAY_INDEX.size() / 3` de cada superficie). Quedan fuera las fundas de armas a la espalda y las piezas ocultas por
  defecto. Es lo que ya hace `kit.tri_count` en Blender, pero medido sobre lo que entra en el juego.
- **Tope duro:** nunca se supera. **Suelo del 85 %:** la jerarquía solo se garantiza si el modelo no se queda corto.
- **Transición:** el caballero sale ya con exigencia plena (tope + suelo). Mientras un grupo no está rediseñado, su `.glb` figura en `PENDIENTES` con una cota provisional (= su
  recuento actual redondeado hacia arriba) y solo se le exige no crecer. Cada tarea hija mueve su grupo de `PENDIENTES` a
  exigencia plena (tope + suelo). Cuando `PENDIENTES` queda vacía, se borra.
- La prueba falla también si un `.glb` de personaje de `juego/arte/` no está asignado a ninguna categoría.

### Plan de diseño por personaje (guía para las tareas hijas)

Reparto de los triángulos extra: **silueta y volumen**, **accesorios y utensilios** y **suavidad de curvas**. **Manos:**
solo los Rumes llevan manos con dedos; todos los demás conservan el aspecto «muñón».

| Grupo | Hoy | Meta | En qué se gasta |
|---|---|---|---|
| Caballero (**piloto, en esta tarea**) | ~4.900 | 20.000 | Placas de armadura superpuestas (hombreras de varias láminas, codal y rodillera aunque el muñeco sea rígido), gola, faldón de placas, yelmo con más forma (cresta, remaches, visera con grosor), espada con filo biselado, guarda y pomo, escudo con umbo, refuerzos y borde, cinturón con bolsas y hebillas, penacho y capa con más malla. Mano muñón. |
| Realeza | 6.300–7.500 | 16.000 | Coronas, mitra, báculo, cetros y joyas con más facetas; telas de varias capas (manto, sobrefalda, mangas anchas, ribetes); cuello, cinturones, colgantes; herbolario: bolsas, manojos de hierbas, frascos. Mano muñón. |
| Mago negro (jefe) | 7.200 | 18.000 | Sombrero y capa con más vuelo y capas de tela, túnica con ribetes y runas en relieve, bastón con engarces, accesorios flotantes. Más presencia que un enemigo común. Mano muñón. |
| Enemigos comunes (esqueletos, hechicero oscuro) | 3.200–6.800 | 12.000 | Huesos con más forma (costillas, vértebras visibles), armadura de retales, escudo y espada con más detalle, capucha con volumen. Suavidad de curvas. Mano muñón. |
| Aldeanos (12) | 7.400–9.200 | 12.000 | Ropa con más capas (delantales, chalecos, bufandas, remiendos), utensilios de oficio, tocados más elaborados. **Pierden los dedos** (vuelven al muñón); lo ahorrado se gasta en ropa y utensilios. |
| Rumes (3) | 7.700–8.900 | 12.000 | Mantienen manos con dedos. Raíces, hojas y tejidos del vestuario con más volumen. |

### Casos límite

- Un modelo que ya está por encima de su tope (p. ej. un aldeano con 9.200 frente a 12.000: no pasa; pero si un modelo
  nuevo llegara a 12.500) obliga a recortar, no a subir el tope.
- Un personaje importante nuevo entra en `realeza` por defecto; un jefe nuevo, en `jefe`; un enemigo nuevo, en `comun`.
- Si un modelo no puede llegar al suelo sin inflar con geometría que no se ve, se acepta una excepción **escrita en la
  tabla con su motivo**, aprobada por Álvaro.
- Los clips y las holguras (`comprobar_choques.py`) se rehacen en cada tarea hija: más piezas = más cruces posibles.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Cifras | 20.000 / 16.000 / 18.000 / 12.000 | — | Álvaro |
| Cómo se aplica | Tope duro + suelo del 85 % | Solo tope (no garantiza jerarquía); ±5 % (obliga a ajuste fino) | Álvaro |
| Categorías sin nombrar | Capitán, sacerdote, curandero = realeza; Rumes y hechicero oscuro = comunes | Rumes como importantes | Álvaro |
| Troceado | Esta tarea = directriz + prueba + **caballero piloto** + SPEC hijos; 2 tareas de rediseño (realeza, comunes) | Todo en una (inabarcable de validar) | Álvaro |
| Gasto de triángulos | Silueta/volumen, accesorios y utensilios, suavidad de curvas | Manos con dedos (solo Rumes) | Álvaro |
| Manos | Solo Rumes con dedos; aldeanos vuelven al muñón | Dejar dedos a los aldeanos | Álvaro |
| Dónde vive la tabla | `juego/arte/` junto a `Maderas` (datos y consulta pura) | `scripts/nucleo/` (tocarlo lanza la batería completa) | Claude |
| Medición | En Godot sobre el `.glb` importado, mallas visibles | Solo en Blender (no ve lo que llega al juego) | Claude |

## Impacto en lo existente

- Cifras contradictorias a unificar: `docs/biblia_arte.md` §Construcción (protagonista < 6.000; comunes < 4.000),
  `arte_reglas.md` («protagonista < 6.000»), `arte/personajes/esqueleto/esqueleto_v1.py` (docstring «< 2.000»),
  `docs/esqueleto.md` («< 4.000»), `docs/realeza.md` (7.000), `docs/capitan.md`, `docs/sacerdote.md`, `docs/curandero.md`,
  `docs/hechicero*.md`, `docs/mago_negro.md` (8.000), `docs/rumes.md`, `docs/aldeano.md`. Las fichas de `docs/` de cada
  personaje se corrigen en su tarea hija; esta tarea unifica las directrices generales y deja en cada una un aviso.
- `aldeano_v2` y la tarea `mejorar-aldeanos` (fusionada) se corrigen: sin dedos.
- Rendimiento: ~12 aldeanos × 12.000 ≈ 144.000 triángulos solo en la aldea. Cada tarea hija mide el arranque
  (regla de 1 s de `CLAUDE.md`) y los fps; si empeoran, se pregunta antes de cachear o reducir.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/arte/presupuesto_triangulos.gd` (nuevo) | `PresupuestoTriangulos`: `CATEGORIAS`, `ASIGNACION` (glb → categoría), `PENDIENTES` (glb → cota provisional), `tope()`, `suelo()`, `categoria_de()`, `triangulos()` (cuenta mallas visibles) |
| `juego/pruebas/unitarias/prueba_presupuesto_triangulos.gd` (nuevo) | Recorre `juego/arte/**/*.glb` de personajes, mide, aplica tope/suelo/pendientes y exige asignación |
| `juego/pruebas/cobertura.txt` | Fila para `juego/arte/presupuesto_triangulos` (unitarias bastan) si hace falta |
| `docs/biblia_arte.md` | §Construcción: nueva directriz y tabla |
| `CLAUDE.md` | Arte: una línea con la directriz y remisión a `arte_reglas.md` |
| `juego/tasks/mejora-modelos-{realeza,comunes}/SPEC.md` (nuevos, borrador) | Con las filas correspondientes del plan de diseño |
| `arte/personajes/caballero/caballero_v3.py` (o `caballero_v4.py` si el cambio es grande: dejar la v3 hasta aprobación) | Rediseño: placas, yelmo, espada, escudo, cinturón, penacho (`penacho()`), capa con esqueleto |
| `arte/personajes/caballero/animaciones_v3.py` (solo tramos: `medidas()`, `MUELLES`) y `hechicero_v2.py`, `fundas.py` | Ajustes que pidan las piezas nuevas; regenerar el `.glb` |
| `arte/personajes/caballero/comprobar_choques.py` | Se ejecuta sobre todos los clips; solo se cambia si falta un par que medir |
| `arte/exportados/caballero/` y `juego/arte/caballero/` | `.glb` regenerado y copiado; reimportar con Godot |
| `juego/pruebas/` (guiones del piloto del caballero) | Solo si el cambio de piezas rompe alguna medida |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md`, `arte.md` (sección `juego/arte/`), `pruebas.md`,
  `herramientas.md` (ruta de Godot); `juego/arte/maderas.gd` y `juego/pruebas/unitarias/prueba_acabado_personajes.gd`
  como modelo de clase de datos + prueba.
- **Actualizar al terminar:** `arte_reglas.md` (directriz y lección «presupuesto» en una sola tabla, quitando
  «protagonista < 6.000»), `arte.md` (nuevo archivo bajo `juego/arte/`), `pruebas.md` (nueva prueba), `INDICE.md` de
  estructura (palabras clave: presupuesto, triángulos, tope).
- **Corregido durante el refinado:** nada todavía; la dispersión de cifras está listada en «Impacto».

## Arte y sonido

Solo el caballero. Seguir `arte_reglas.md` (control de calidad: `comprobar_choques.py` en todos los clips, fotogramas
clave renderizados, hoja de vistas a Álvaro). Mano «muñón». Tela con trama (estándar de tejido). Respetar las lecciones:
cabeza enorme, escudo nunca hacia la cara, orden de `ANIMS`, cruces ocultos ya existentes (medir lo que se añade). Se
enseña una hoja antes/después y un GIF de caminar y atacar en Godot. El resto de personajes, en las tareas hijas.

## Plan de implementación

1. Medir los triángulos actuales de cada `.glb` de personaje con una utilidad temporal (script de Godot headless en el
   scratchpad) y rellenar `PENDIENTES` con ese recuento.
2. Crear `PresupuestoTriangulos` con categorías y asignación.
3. Escribir `prueba_presupuesto_triangulos.gd`; ejecutarla en verde.
4. Validarla rompiendo: bajar un tope por debajo de un modelo, quitar una asignación, y poner un modelo a exigencia plena
   (debe fallar por el suelo). Restaurar.
5. Unificar la directriz en `biblia_arte.md`, `arte_reglas.md`, `CLAUDE.md`.
6. **Piloto caballero:** recuento actual por piezas, reparto de los ~15.000 triángulos extra, modelar, hoja de vistas a
   Álvaro; iterar hasta su visto bueno (antes de regenerar clips).
7. Regenerar clips, `comprobar_choques.py` (holguras ≥ 0), copiar el `.glb`, reimportar y sacar al caballero de `PENDIENTES`.
8. Crear los 2 SPEC hijos en borrador.
9. Actualizar el conocimiento (incluye `docs/caballero.md`) y pasar `pruebas.bat cambios`; la batería completa al fusionar.

## Criterios de aceptación

- [x] **CA1** — Existe una única tabla de categorías (20.000 / 16.000 / 18.000 / 12.000) y todos los `.glb` de personaje están asignados. · *Prueba unitaria `prueba_presupuesto_triangulos`.*
- [x] **CA2** — La prueba falla si un modelo pasa de su tope, si uno exigido baja del 85 %, o si falta asignación. · *Rompiendo a propósito cada caso.*
- [x] **CA3** — Ninguna ficha ni documento general conserva las cifras antiguas de presupuesto (salvo los `docs/` de personaje, con aviso). · *Revisión con `grep -n` en `docs/` y `ia/`.*
- [x] **CA4** — Existen los 2 SPEC hijos (realeza, comunes) con su plan de diseño. · *Álvaro los lee.*
- [x] **CA6** — El caballero (y variante hechicero) mide entre 17.000 y 20.000 triángulos. · *`prueba_presupuesto_triangulos`.*
- [x] **CA7** — Holguras sin exceso sobre el modelo anterior salvo lo anotado en Historial (clip `rodar` del hechicero y fundas). · *`comprobar_choques.py` contra `main`.*
- [ ] **CA8** — Se ve más detallado y sigue siendo reconocible, sin facetado raro; fps y arranque (+1 s máx.) no empeoran. · *Álvaro, hoja de vistas y jugando.*
- [x] **CA5** — `pruebas.bat cambios` en verde, sin fugas ni `ERROR`. · *`juego/pruebas/resultado.txt`.*

## Pruebas

`prueba_presupuesto_triangulos` (nueva). Se valida con las 3 roturas del paso 4. Las de arte (`prueba_acabado_personajes`,
`prueba_escenario`) no cambian en esta tarea.

## Riesgos

- Los modelos que hoy sobrepasan lo que el motor cuenta (mallas ocultas, fundas) pueden dar un recuento distinto al de
  Blender; por eso se mide en Godot.
- Cada tarea hija es grande (15–25 modelos); el riesgo es la validación visual de tantas hojas. Se mitiga con hojas de
  plantel por grupo.
- Rendimiento con mucha gente en pantalla (ver «Impacto»).

## Preguntas abiertas

- Ninguna que cambie lo construido. Por defecto: los **animales o criaturas nuevas** entran en `comun` salvo que Álvaro
  diga otra cosa; el hechicero con túnica del protagonista cuenta como `protagonista` si es un `.glb` propio.

## Historial

- 2026-12-19 — creada tras la ronda de preguntas de `/game-refine`.
- 2026-12-19 — Álvaro aprueba e incluye al caballero como piloto en esta tarea; quedan 2 tareas hijas (realeza, comunes).
- 2026-12-19 — implementada. Caballero 18.066 y túnica 17.822 triángulos; `pruebas.bat cambios` en verde (750 s). Excesos de holgura que quedan frente al modelo anterior, todos de más fino muestreo o del clip `rodar`: capa del hechicero bajo el suelo en `rodar` (−4,5 cm frente a +0,3), capa–brazos −0,7 y sombrero–suelo −0,2 en `rodar`; coraza: armas–suelo −11,5 (ya −10,0); escudo–capa −1,7 (ya −1,3). Pendiente: CA8 (Álvaro mira el juego, fps y arranque).
