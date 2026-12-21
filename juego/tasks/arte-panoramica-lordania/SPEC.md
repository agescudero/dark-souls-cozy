# Arte de la panorámica de Lordania (maqueta low-poly y telones)

- **Tarea:** `arte-panoramica-lordania`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-21 · **Última revisión:** 2026-12-21

## Petición original

> La maqueta low-poly de Lordania y los telones de la panorámica del tutorial. Lee docs/niveles/tutorial_04_prompt.md §1 (colores) y §5.6, y mira docs/mundo/mapa_lordania.png; mira también docs/niveles/tutorial_04_panoramica.png y usa docs/niveles/tutorial_04_panoramica.json como fuente. Ficha: arte_reglas.
>
> Alcance: `arte/escenario/lordania/panoramica.py` construye con el JSON una maqueta muy simple, a la distancia y el rumbo de cada lugar (poblado y cruce, calzada y puertas de piedra; cordillera con su collado, montaña oculta y camino real cortado; Galen Lorian y el castillo sobre su risco asomando por encima del collado; meseta y monte de la Catedral con el volumen del Aullido; fiordo y torre de la Atalaya; pico rojo de los Silvafauces; valle; bahía con los mástiles del cementerio y el remolino). Nada del interior de las cavernas de los Rumes.
> Render de noche, de cada capa (C2–C5) por separado, como panorámica cilíndrica de −120° a +75° con alfa (≈ 4096 × 1024), con la perspectiva aérea hecha en el color de cada capa. Las luces (poblado, pueblo pesquero, ventanas, la de la Atalaya, el castillo, la neblina violeta de la capital) salen como datos aparte, para los sprites de Godot. Nada de blanco puro.
> Si cambia mapa_lordania, volver a ejecutar el script tiene que bastar.
> Primero, enséñame la capa C4 con C5 detrás en una imagen, y espera mi visto bueno a las siluetas.
> Hecha cuando: en el juego, en los tres encuadres del guion, reconozco cada sitio del mapa de Lordania y la vista da ganas de ir.

## Resumen

Un script de Blender (`arte/escenario/lordania/panoramica.py`) lee `docs/niveles/tutorial_04_panoramica.json`, construye una maqueta
low-poly de Lordania vista desde el mirador y renderiza de noche cuatro telones cilíndricos con alfa (C2–C5), una capa aparte
para el Aullido y un JSON de luces. Sustituye los telones provisionales de `t4-panoramica` sin tocar su código: mismo formato (§5.6).

## Experiencia de juego buscada

Al asomarse al mirador, de noche, el jugador ve todo lo que le queda por delante y **reconoce cada sitio del mapa** por su silueta
y su luz: el poblado cálido y vivo abajo, la calzada como un hilo pálido hacia las puertas, la cordillera con su collado y, por
encima del collado, la capital enferma en violeta y el castillo con una luz fría; al este la meseta helada y la Catedral con la
ventisca; al oeste el fiordo, la Atalaya con su ventana violeta-rosa, el pico rojo, y al fondo la bahía con los mástiles.
Debe dar **ganas de ir**: cada sitio, un motivo; ninguno, un cartel.

## Alcance

- **Incluye:**
  - `arte/escenario/lordania/panoramica.py` (y los módulos que necesite en esa carpeta).
  - Cuatro PNG RGBA, uno por capa (C2 600 m, C3 1.500 m, C4 3.000 m, C5 5.000 m), 4096 × 1024, de −120° a +75°.
  - Una quinta PNG: el Aullido (volumen de ventisca sobre la Catedral), con alfa, en el rumbo +59°.
  - `luces.json`: las luces como datos para los *sprites* de Godot.
  - Hojas de validación (capa suelta, C4 sobre C5, composición completa de noche) en `arte/previews/lordania/`.
  - Comando `-- comprobar` (medidas automáticas de los PNG y del JSON).
- **No incluye:**
  - Código de Godot, escenas, cámara, guion, luna, cielo ni estrellas (son de `t4-panoramica` y `t4-atmosfera`).
  - C0 y C1 (geometría real del tramo).
  - El interior de las cavernas de los Rumes.
  - Animar el Aullido ni titilar las luces (lo hace Godot con los *sprites*; aquí solo se entregan los datos y la capa).

## Diseño

**Fuente de verdad:** `docs/niveles/tutorial_04_panoramica.json` (lugares: `id`, `rumbo`, `distancia_celdas`, `capa`, `luces`).
Si cambia el mapa del mundo se corrige ese JSON y se vuelve a ejecutar el script: todo lo demás se recalcula.
Lo que el JSON no trae (forma y altura de cada silueta) vive en una **tabla por `id` de lugar** dentro de
`arte/escenario/lordania/` (datos, no código escondido), con valores iniciales sacados del boceto aprobado.

**Maqueta:** cada lugar se construye en 3D low-poly a la distancia del radio de su capa y en su rumbo. Los tamaños en metros
se eligen para que el tamaño **angular** sea el del boceto aprobado. Facetas planas, luz de luna (sol tenue frío a +26° de
rumbo), sin texturas pintadas: colores de vértice y materiales sencillos.

**Render:** Blender, noche, fondo transparente. Cada capa se renderiza sola con una cámara panorámica y se remapea por
código a **cilindro verdadero** (filas lineales en tan de la elevación, no en el ángulo), que es lo que pondrá Godot en cada
telón. Una capa más cercana tapa lo de atrás: **todas las capas tienen el cuerpo opaco hasta el borde inferior**.

**Perspectiva aérea hecha en el color:** cada capa mezcla su color hacia su neblina según la altura (más densa abajo) y según
la distancia: C2 casi sin velo, C3 poco, C4 algo azulada, C5 muy velada y violeta. La neblina de cada capa es un dato.

### Siluetas aprobadas por Álvaro (boceto `recursos/boceto_c4_c5.png`, 2026-12-21)

Elevaciones aproximadas de la cresta, en grados desde el mirador. «Hay que mejorarlo bastante»: el boceto es una guía de
composición; la maqueta 3D le da volumen (facetas, caras, bruma entre crestas).

| Lugar | Capa | Rumbo | Silueta |
|---|---|---|---|
| Cordillera | C4 | −62° a +60° | crestas de 5° a 14°; collado en +20° (baja a ≈ 5°) |
| Pico rojo de los Silvafauces | C4 | −39° | cono óxido, cumbre a ≈ 15°; nieve apagada (no blanca) |
| Camino real cortado | C4 | −15° | tajo oscuro con escombro **tallado en la ladera** |
| Montaña oculta | C4 | +12° | pico macizo y ancho, cumbre ≈ 14°; nada de interior |
| Galen Lorian | C5 | +24° | torres y murallas sobre loma; asoma sobre el collado (≈ 12°–18°) |
| Castillo de Galen Lorian | C5 | +39° | risco con torre central (≈ 26°) y dos laterales, con puente |

El resto (poblado, cruce, calzada, puertas, meseta, Catedral, fiordo, Atalaya, valle, pueblo pesquero, cementerio) se valida
por hitos (abajo) con el mismo método.

### Colores y luces (§1 de `tutorial_04_prompt.md`)

- **Nada de blanco puro** (el blanco es solo la esperanza): ningún píxel de ningún PNG con los tres canales ≥ 0,95.
  La nieve y el reflejo de luna van en gris azulado claro.
- **Un color de luz por sitio** (propuesta aceptada): cálido (poblado, cruce, pueblo pesquero), violeta enfermizo (Galen
  Lorian), azul frío (castillo, ventanas de la Catedral, Aullido pálido), violeta-rosa (ventana de la Atalaya),
  reflejo de luna azul-plata (fiordo, remolino).
- **Hilo de calzada** (propuesta aceptada): la calzada drazga y el camino de la tundra se ven como una cinta pálida y fina
  (gris azulado, no blanca) desde el poblado hasta las puertas y hacia la meseta, para llevar el ojo.
- Las luces **no** se pintan en los PNG (salvo el resplandor de reflejos de luna de agua): salen en `luces.json`.

### `luces.json` (formato)

Lista de objetos: `id` (lugar), `capa`, `rumbo` (°), `elevacion` (°), `color` (RGB 0–1, sin blanco puro), `radio_px`
(en la textura de su capa), `intensidad`, `titila` (bool y periodo en s), y `neblina` (para la neblina violeta de la capital:
región en grados). Poblado ≈ 40 luces en posiciones deterministas (semilla fija), cruce 3, pueblo pesquero unas pocas,
Atalaya 1 (violeta-rosa), castillo 1 (fría, en lo alto), ventanas de la Catedral, Aullido (pálido).

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Rango de rumbo | −120° a +75° (195°) | no (§5.6) | constantes de `panoramica.py` |
| Resolución por capa | 4096 × 1024 | sí | constante |
| Radios de capa | 600 / 1.500 / 3.000 / 5.000 m | no (§5.6) | JSON de capas / constantes |
| Elevación del borde inferior | −18° (≈ 1.024 px a 21 px/°) | sí, si el encuadre de `t4-panoramica` lo pide | constante |
| Neblina por capa | C2 casi 0 · C3 baja · C4 0,20→0,60 · C5 0,35→0,75 | sí | tabla de capas |
| Semilla de luces del poblado | fija | sí | constante |

### Casos límite

- Mover un lugar en el JSON (rumbo o capa) lo mueve en el render sin tocar el script; un `id` sin silueta en la tabla
  **falla con un error claro** (no se dibuja en silencio).
- El empalme izquierda-derecha no es necesario (195° no cierran el círculo), pero los bordes de −120° y +75° deben
  tener cresta y alfa coherentes: nada cortado a medio monte.
- Capas contiguas con crestas a la misma altura se ven como una sola: el color de neblina debe separar C4 de C5.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Entrega por hitos con visto bueno | H1 C4+C5, H2 C3 (+Aullido), H3 C2 + luces | Todo al final: riesgo de rehacer capas | Álvaro |
| Aullido | Capa aparte con alfa | Pintado en C3: quedaría quieto | Álvaro |
| Hilo de calzada y camino de la tundra | Sí | — | Álvaro |
| Un color de luz por sitio | Sí | — | Álvaro |
| Siluetas de C4/C5 | Las del boceto, con mejora 3D posterior | — | Álvaro |
| Nivel de modelado (2026-12-21, tras ver el hito 1) | **Relieve modelado**: terreno fractal con laderas, espolones, barrancos, bosque, nieve y tierra por pendiente y altura; varias cordilleras por capa con bruma de valle. Sustituye a la «maqueta muy simple» de la petición | Solo recolorear el campo de altura simple: Álvaro lo vio escaso, monocromático y sin profundidad | Álvaro |
| Castillo (2026-12-21) | Risco ancho y escarpado, muralla, torre del homenaje y torreones de alturas distintas, **puente-viaducto a la izquierda** (hacia Galen) con pilares que tocan el suelo | Tres torres finas sobre un montículo con una viga en diagonal: parecía un cohete y el «brazo» no se entendía | Álvaro |
| Alturas en una tabla por `id`, no en el JSON | Tabla en `arte/escenario/lordania/` | Meterlas en el JSON: mezcla datos del mapa con diseño de silueta | Claude |
| Cilindro verdadero | Remapeo a lineal en tan(elevación) | Equirrectangular tal cual: el telón de Godot se vería estirado | Claude |
| Cuerpo opaco hasta abajo | Sí | Alfa solo en la cresta: se vería la capa de atrás | Claude |
| Herramienta | Blender (arte como código) + numpy para el remapeo | Boceto 2D en el scratchpad: no es la fuente final | Claude |
| Luces como datos | `luces.json` | Pintarlas: no titilarían | Álvaro (petición) |

## Impacto en lo existente

- **`t4-panoramica`** (worktree `.claude/worktrees/t4-panoramica`, aún sin SPEC): pone telones provisionales con el mismo
  formato; al terminar esta tarea basta cambiar las texturas. No hay contradicción, pero el nombre de los archivos y la
  carpeta de salida deben coincidir (ver abajo); si `t4-panoramica` ya eligió otros, se alinean aquí.
- Presupuesto de triángulos (`PresupuestoTriangulos`): no aplica, no son personajes.
- **Blanco puro:** regla del tutorial 04 (§1), se comprueba en `-- comprobar`.
- `prueba_salud` exige que todo archivo nuevo del arte salga en una ficha de `ia/conocimiento/estructura/`.
- Las PNG se versionan (son pequeñas y es lo que consume Godot); la fuente de verdad es el script.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/escenario/lordania/panoramica.py` | **Nuevo.** Maqueta, render por capa, remapeo, luces, `-- comprobar`, `-- hoja` |
| `arte/escenario/lordania/siluetas.json` (o `.py` de datos) | **Nuevo.** Forma y altura por `id`, neblina por capa, color por sitio |
| `juego/arte/panoramica/c2.png … c5.png`, `aullido.png`, `luces.json` | **Nuevos.** Salida para Godot (nombres fijados aquí; carpeta fuera de `scripts/`) |
| `arte/previews/lordania/*.png` | **Nuevos.** Hojas de validación (capa suelta, C4 sobre C5, composición, encuadres A/B/C) |
| `ia/conocimiento/estructura/arte.md` | Añadir `lordania/panoramica.py`, su comando y sus salidas |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md` y `arte.md` (sección «Escenario» y comandos);
  `docs/niveles/tutorial_04_prompt.md` §1 y §5.6; `docs/niveles/tutorial_04_panoramica.json` y `.png`; `docs/mundo/mapa_lordania.png`.
- **Actualizar o crear al terminar:** `arte.md` (script, comandos, salidas); `arte_reglas.md` (lecciones: cilindro
  verdadero, cuerpo opaco, no blanco puro); `escenario_tramos.md` solo si `t4-panoramica` ya existe y cita los telones;
  `ia/conocimiento/estructura/documentacion.md` si se toca `docs/`.
- **Corregido durante el refinado:** nada (las fichas coinciden con el código leído).

## Arte y sonido

- Boceto de composición aprobado: `recursos/boceto_c4_c5.png` (2D, hecho con numpy en Blender; solo guía).
- Referencias: `docs/niveles/tutorial_04_panoramica.png`, `docs/mundo/mapa_lordania.png`.
- Sin sonido.

## Plan de implementación

1. **Esqueleto del script:** leer el JSON, tabla de siluetas, constantes, comando `-- comprobar` vacío. Falla claro si
   falta un `id`.
2. **Hito 1 — C4 y C5 en 3D:** cordillera con collado, pico rojo, camino cortado tallado, montaña oculta, Galen Lorian y
   castillo. Cámara panorámica, remapeo a cilindro, perspectiva aérea en el color. Hoja «C4 sobre C5». **Parar y enseñar a Álvaro.**
3. **Hito 2 — C3:** meseta, Catedral con su monte en espiral, fiordo, Atalaya, puertas de piedra, bahía con mástiles y
   remolino, pueblo pesquero. Aullido como capa aparte. Luces de estos sitios. **Enseñar.**
4. **Hito 3 — C2:** poblado, cruce, calzada y camino de la tundra como hilo pálido, valle y lomas. `luces.json` completo.
   **Enseñar.**
5. **Composición y encuadres:** hoja con todas las capas de noche y recortes de los encuadres A (−80°), B (hasta +40°) y C
   (−5° con cabeceo −14°) con una cámara en perspectiva de 43° de vertical, para valorar «reconozco cada sitio».
6. **`-- comprobar`:** tamaño, alfa, ausencia de blanco puro, cuerpo opaco hasta abajo, luces dentro del rango, `id`
   completos.
7. **Reproducibilidad:** cambiar un rumbo del JSON y volver a ejecutar mueve el lugar (se enseña antes/después).
8. Actualizar el conocimiento (fichas de la sección «Conocimiento»).
9. Pasar `pruebas.bat cambios` (debe salir en verde: `prueba_salud` mira las fichas) y revisar con Álvaro.

## Criterios de aceptación

- [ ] **CA1** — Cada capa C2–C5 existe como PNG RGBA de 4096 × 1024 y cubre −120° a +75° · *Se comprueba:* `panoramica.py -- comprobar`
- [ ] **CA2** — Ningún píxel es blanco puro (los tres canales ≥ 0,95) ni en los PNG ni en `luces.json` · *Se comprueba:* `-- comprobar`
- [ ] **CA3** — Cada capa tiene cuerpo opaco hasta el borde inferior (sin huecos por los que se vea la capa de atrás) · *Se comprueba:* `-- comprobar`
- [ ] **CA4** — Cada lugar del JSON está en su rumbo (±1°) y su capa, y un `id` sin silueta falla con error · *Se comprueba:* `-- comprobar` + hoja con los rumbos marcados
- [ ] **CA5** — Cambiar un rumbo del JSON y volver a ejecutar mueve el lugar sin tocar el script · *Se comprueba:* ejecución antes/después enseñada
- [ ] **CA6** — Hay un `luces.json` con poblado (≈ 40), cruce, pueblo pesquero, Atalaya, castillo, Catedral y neblina violeta de la capital · *Se comprueba:* `-- comprobar`
- [ ] **CA7** — El Aullido sale como capa propia con alfa en +59° · *Se comprueba:* `-- comprobar` + imagen
- [ ] **CA8** — La perspectiva aérea separa las capas: C4 y C5 se distinguen con las crestas a la misma altura · *Se comprueba:* hoja «C4 sobre C5» (valida Álvaro a ojo)
- [ ] **CA9** — En los encuadres A, B y C se reconoce cada sitio del mapa y la vista da ganas de ir · *Se comprueba:* hojas de los encuadres; lo valida Álvaro; en el juego, con `t4_panoramica` cuando exista `t4-panoramica`
- [ ] **CA10** — `pruebas.bat cambios` en verde (todo archivo nuevo del arte está en su ficha) · *Se comprueba:* `juego/pruebas/resultado.txt`

## Pruebas

- No hay prueba de Godot nueva: la batería no debe crecer. Las medidas de arte van en `panoramica.py -- comprobar`.
- Validar `-- comprobar` **rompiendo a propósito**: pintar un píxel blanco, recortar una capa a media altura, quitar un
  `id` de la tabla y mover un rumbo fuera de rango; cada uno debe hacerlo fallar.
- `prueba_salud` cubre que los archivos nuevos estén en las fichas.

## Riesgos

- **Mucho arte a mano por código** (tamaño L): se mitiga con los hitos y con formas muy simples.
- **Encaje con `t4-panoramica`:** nombres de archivos y rango de elevación del borde inferior pueden requerir un ajuste.
  Se alinea al integrarlo; la hoja de encuadres lo anticipa.
- **Cycles/Eevee de noche con alfa** puede dar bordes ruidosos o halos: usar el render que dé bordes limpios y comprobar
  el alfa en `-- comprobar`.
- **Tiempo de render** de cuatro capas de 4096 × 1024: aceptable; si pasa de unos minutos, un modo `-- capa C4` para iterar.

## Preguntas abiertas

- Ninguna. Valor por defecto aceptado: carpeta de salida `juego/arte/panoramica/` (se cambia si `t4-panoramica` ya usa otra).

## Historial

- 2026-12-21 — creada tras visto bueno a las siluetas de C4+C5; revisión por hitos, Aullido aparte, hilo de calzada y color por sitio.
- 2026-12-21 — aprobada por Álvaro.
- 2026-12-21 — durante el hito 1, Álvaro pide más relieve, color y profundidad y elige el modelado más trabajado; rehace el castillo (ver Decisiones).
