# arranque-suelo — Terreno horneado para acortar el arranque

- **Tarea:** `arranque-suelo`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-22 · **Última revisión:** 2027-01-02
- **Cuándo toca:** antes del sexto tramo. Lo vigila `prueba_salud` (`prueba_arranque_pendiente`). La necesitan
  `carga-por-proximidad` y, después, `aldea-de-lejos` (borradores).

## Petición original

> Que el suelo de los tramos no alargue el arranque. (Borrador creado en `t5-greybox`: «repartir entre núcleos la medida y
> la malla del suelo, como ya hace `CampoRelieve`».)

## Resumen

El suelo, el relieve y el reparto del bosque salen siempre iguales, pero se recalculan en cada arranque. Se calculan una
vez («horneado»), se guardan en el repo y el juego solo los lee. El juego se ve y se juega exactamente igual.

## Experiencia de juego buscada

La de hoy, con la pantalla de carga («Jugar», «Avanzar», «Reiniciar») bastante más corta.

## Medida de partida (2027-01-02)

Ryzen 7 7800X3D, headless, tres pasadas (variación ≈ 1 %). Guion: `recursos/medir_arranque.gd`
(`<godot> --headless --path juego --script <ruta absoluta del guion> -- <carpeta temporal>`).

| Tramo | 1 | 2 | 3 | 4 | 5 | Total |
|---|---|---|---|---|---|---|
| Montarlo (ms) | 1425 | 1387 | 446 | 1033 | 2088 | **6380** |

| Parte (suma de los 5) | ms |
|---|---|
| Suelo: medir 1020, malla 1530, límites 320 | 2870 |
| Relieve (`Campo*.calcular`) | 1050 |
| Bosque (`ConstructorBosque.construir`) | 840 |
| Resto (esparcido, decorado, atmósfera, vegetación, enemigos), por diferencia | ≈ 1600 |

Prueba de lectura: cargar ya guardados la malla y el choque del suelo de los 5 tramos, **273 ms** y 3,4 MB (comprimidos).
No incluye límites, rejillas, relieve ni bosque.

## Alcance

- **Incluye:** hornear, por tramo, la rejilla y la malla del suelo, su colisión, los límites invisibles, el relieve y el
  reparto del bosque; la utilidad que hornea; la comprobación de que lo horneado está al día.
- **No incluye:**
  - Cambios en el aspecto o en la jugabilidad del terreno, el bosque o los límites.
  - Esparcido, decorado, atmósfera, vegetación y enemigos (el «resto»).
  - Construir o borrar tramos por proximidad (`carga-por-proximidad`).
  - Hilos propios (`WorkerThreadPool`).

## Diseño

- **Qué se guarda** (recursos binarios comprimidos en `juego/datos/horneado/`, por Git LFS): por tramo, las rejillas de
  `CampoRelieve` (`_s`, `_h`, `_losas`), las de `ConstructorTerreno` (origen, `nx`, `nz`, `s`, `s_limite`, `s_propio`,
  `h`, `propia`), la malla «Terreno», la forma de «SueloColision», la de «Limites» y, del bosque, lo que necesita para
  plantar sin volver a sortear (árboles por variante, troncos con choque, `copas`). El material del suelo se sigue
  creando en código.
- **Azar:** `Tramo.rng` lo comparte el bosque con lo que viene después. Se guarda su estado al acabar el bosque y se
  restaura al cargar, para que nada posterior cambie.
- **Cómo se hornea:** `hornear.bat` (raíz del repo) → `juego/utilidades/hornear_terreno.gd`. Rehace los cinco tramos de
  una vez (el suelo de uno depende de sus vecinos). Lo ejecuta Claude; Álvaro no tiene que hacer nada.
- **Al día o no:** lo horneado lleva una firma: la lista de tramos con sus desplazamientos y un resumen (hash) de los
  fuentes que lo producen (`constructor_terreno`, `constructor_bosque`, `campo_*`, `mapa_*`, `tramo*`, `nivel_por_tramos`,
  `nivel_tutorial`, `geometria`). Ante la duda, un fuente entra en la lista: de más solo obliga a hornear otra vez.
  - Jugando desde el editor o en pruebas, si la firma no coincide, falta un archivo o no se lee: **se calcula como hoy**
    y sale un aviso (`push_warning`, no `ERROR`).
  - En el juego exportado no se leen los fuentes (van compilados): se confía en lo horneado. La prueba de identidad en
    verde es condición para exportar.
- **Forzar el cálculo:** el nivel tiene una propiedad `usar_horneado` (por defecto `true`) que usan la utilidad y la
  prueba. No es `static var`.

### Casos límite

- Nivel con otra lista de tramos (una prueba o una medición que quite alguno): la firma no coincide y se calcula.
- Archivo horneado a medias o corrupto: se calcula.
- Carga por partes (`Transicion`) y carga de golpe (F6, guiones): las dos leen lo horneado.
- Reiniciar: igual que arrancar.
- Dos ramas que cambian mapas: choque en los binarios al fusionar. Se resuelve horneando de nuevo, no eligiendo un lado.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Método | Hornear y versionar | Afinar el GDScript: ahorra poco (≈ 1–1,5 s, a ojo) y vuelve a crecer. Hilos: ver «Impacto» | Álvaro (2027-01-02) |
| Alcance | Suelo, relieve y bosque | Solo suelo y relieve: deja ≈ 0,8 s | Álvaro (2027-01-02) |
| Cachear (`arquitectura.md` §7 obliga a preguntar) | Aprobado | — | Álvaro (2027-01-02) |
| Si está viejo | Calcular y avisar | Fallar: dejaría el juego sin suelo mientras se edita un mapa. Rehornear solo: escribir en `res://` al jugar | Claude |
| Dónde | `juego/datos/horneado/`, en git con LFS | Generarlo en cada PC sin versionar: un clon nuevo no lo tendría | Claude |

## Impacto en lo existente

- **El borrador estaba equivocado:** `CampoRelieve` ya no usa hilos. En `bateria-estable` no ahorraban tiempo
  (1022 ms frente a 991 ms) y cerraban Godot al arrancar en 2 de 320 veces. No se reintentan aquí.
- **`carga-por-proximidad`** (borrador en el worktree `aldea-de-lejos`): propone calcular en hilos la medida, el relieve y
  el bosque. Con lo horneado le basta `ResourceLoader.load_threaded_request`. Al refinarla hay que leer este SPEC.
- `prueba_arranque_pendiente` se retira: la deuda queda pagada.
- Cada cambio de un mapa o constructor obliga a hornear; el historial crece unos MB cada vez (en LFS).

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/scripts/escenario/` (nuevo: recurso y lector de lo horneado, con su firma) | Formato, firma, carga |
| `constructor_terreno.gd` | `construir()`: leer o calcular (`_medir`, `_malla`, `_limites`) |
| `campo_relieve.gd` y `campo_{ruinas,camara,sello,descenso}.gd` | Rellenar las rejillas sin `calcular()` (`campo_descenso` tiene además `_techos`) |
| `constructor_bosque.gd` | Separar el reparto (lo que se hornea) de `_dibujar`; estado de `rng` |
| `nivel_por_tramos.gd`, `tramo.gd`, `tramo_*.gd` (`campo()`) | `usar_horneado`, dar a cada tramo lo suyo |
| `juego/utilidades/hornear_terreno.gd`, `hornear.bat` (nuevos) | Utilidad |
| `juego/datos/horneado/`, `.gitattributes` | Datos y regla de LFS para esa carpeta |
| `juego/pruebas/unitarias/` (`prueba_horneado.gd` nueva, `prueba_salud.gd`), `juego/pruebas/cobertura.txt` | Identidad, retirar la deuda, bloques de lo nuevo |
| `ia/comandos/game-commit.md` | Choque en binarios horneados: hornear otra vez |
| `docs/arquitectura.md` §7 | Una nota: el terreno va horneado |

## Conocimiento

- **Leer para implementar:** `estructura/escenario_tramos.md` (terreno, bosque, relieve), `mecanicas/mundo_continuo.md`,
  `estructura/pruebas.md`, `estructura/herramientas.md`.
- **Actualizar o crear al terminar:** `escenario_tramos` (horneado, archivos nuevos), `mundo_continuo` (línea «Antes de
  añadir un sexto tramo» → cómo se hornea una zona nueva), `herramientas` (`hornear.bat`), `pruebas` (la unitaria),
  `INDICE` de estructura (palabra «horneado»).
- **Corregido durante el refinado:** nada en las fichas (el error estaba en el borrador del SPEC).

## Arte y sonido

No aplica.

## Coste de rendimiento

No añade arte ni nivel: las mallas son las mismas, así que no cambian órdenes de dibujo ni p99. Coste nuevo: ≈ 4–8 MB en
disco (estimado a partir de los 3,4 MB medidos). **Objetivo:** montar los 5 tramos en **≤ 3 s** (de 6,4 s); es una
estimación. Si no se llega, se enseña el desglose a Álvaro antes de dar la tarea por terminada.

**Medido:** montar los tramos 6,38 → 1,93 s; 5,1 MB en disco. `pruebas.bat rendimiento` en verde: p99 entre 6,9 y 13,1 ms,
órdenes de dibujo dentro de tope.

## Plan de implementación

1. Huella de referencia del terreno calculado hoy: rejillas, mallas, caras de colisión y límites, árboles y estado de
   `rng` de cada tramo. Es el comienzo de `prueba_horneado.gd`.
2. Formato, firma, utilidad y `hornear.bat`; hornear sin que el juego lo lea todavía.
3. El suelo y los límites leen lo horneado; huella idéntica.
4. El relieve; huella idéntica.
5. El bosque; huella idéntica.
6. Casos de reserva (firma vieja, archivo ausente o roto), LFS, `cobertura.txt`, `game-commit.md`, retirar la deuda.
7. Medir antes → después y actualizar el conocimiento.

## Criterios de aceptación

- [x] **CA1** — Lo cargado es idéntico a lo calculado en los 5 tramos (rejillas, vértices, colisiones, límites, árboles,
  `rng`). · `prueba_horneado`
- [x] **CA2** — Los datos del repo están al día: un fuente cambiado sin hornear hace fallar la batería. · `prueba_horneado`
- [x] **CA3** — Con la firma vieja, sin un archivo o con uno roto, el nivel se calcula como hoy, sin `ERROR`. ·
  `prueba_horneado`
- [x] **CA4** — Montar los 5 tramos tarda ≤ 3 s, y con lo horneado al día no sale ningún aviso. ·
  `recursos/medir_arranque.gd`, antes y después
- [x] **CA5** — Se ve y se anda igual. · guiones de recorrido y límites; capturas de los 5 tramos antes y después
- [x] **CA6** — En un ejecutable exportado se usa lo horneado. · exportación de medición (`export_presets.cfg`)

**Evidencia (2027-01-02):**
- CA1–CA3: `prueba_horneado` en verde; falla al no restaurar el `rng`, al saltarse las alturas o los límites al leer, al
  cambiar un mapa sin hornear y, sin el resumen MD5, Godot se cierra con un archivo a medias.
- CA4: 6,38 → **1,93 s** (tres pasadas, `recursos/medir_arranque.gd`), sin avisos.
- CA5: 40 guiones en verde y `recursos/antes_despues.png` (antes a la izquierda). Con el tiempo de los sombreadores
  parado, la diferencia media entre antes y después es la misma que entre dos capturas del terreno calculado.
- CA6: el ejecutable de medición carga los cinco `.res` sin avisos y monta el tutorial en ≈ 1,4 s. En él, `tutorial_carga`
  (a mano, con `--fixed-fps`) da 22 de 23: falla «negro entre 1 y 2 s» (0,00 s), que en el editor pasa. Sin investigar.

## Pruebas

**Bloques:** `pruebas.bat cambios tutorial_inicio tutorial_carga reinicio t2_limites t3_limites @t4 @t5.mapa`, más
`pruebas.bat rendimiento` (ventana).

`prueba_horneado.gd` se valida rompiendo a propósito: cambiar una altura de un mapa sin hornear (CA2), no restaurar el
`rng` y saltarse un array al cargar (CA1), borrar y truncar un archivo (CA3).

## Riesgos

- Algo que hoy sale de recorrer la construcción y no está en la lista de lo guardado (un efecto lateral del bosque o del
  suelo). Lo cubren la huella y los guiones.
- La firma puede olvidar un fuente: en el juego se vería el terreno viejo; la prueba de identidad lo caza igualmente.
- La prueba de identidad recalcula todo: suma ≈ 6 s a las unitarias.
- El ahorro del bosque y de los límites no está probado por separado.

## Preguntas abiertas

- Ninguna.

## Historial

- 2026-12-22 — creada como borrador en `t5-greybox`.
- 2027-01-02 — refinada: medida nueva; descartados los hilos; Álvaro elige hornear suelo, relieve y bosque.
- 2027-01-02 — aprobada por Álvaro.
- 2027-01-02 — implementada.
