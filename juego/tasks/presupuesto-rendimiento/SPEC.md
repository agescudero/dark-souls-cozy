# Presupuesto de rendimiento: que el problema no vuelva

- **Tarea:** `presupuesto-rendimiento`
- **Estado:** implementada <!-- borrador | aprobada | en curso | implementada -->
- **Creada:** 2026-12-26 · **Última revisión:** 2026-12-26

## Petición original

> Que el problema no vuelva. Apunta los presupuestos en las fichas arte_reglas y pruebas.
>
> - Una prueba que falle si un modelo supera sus superficies.
> - Una prueba con ventana que falle si un punto de referencia supera sus draw calls (propuesta: 1.500).
> - Objetivo: percentil 99 por debajo de 16,7 ms a 1080p; se comprueba en los guiones manuales.
> - Toda tarea de arte o de nivel nueva declara su coste.
>
> Hecha cuando: rompo un presupuesto a propósito y la prueba falla.
> - Que las tareas de modelar o crear arte, tengan en cuenta las directrices de ahorro que se han usado en las últimas tareas

## Resumen

Topes de superficies por modelo y de órdenes de dibujo (draw calls) por punto de referencia, con pruebas que fallan al
superarlos; el percentil 99 se comprueba en una medición con ventana a mano; y las tareas de arte o de nivel siguen unas
directrices de ahorro escritas y declaran su coste.

## Experiencia de juego buscada

No aplica: el juego no cambia. Se abre una ventana del juego ≈ 1 min cuando `pruebas.bat cambios` toca arte o niveles.

## Alcance

- **Incluye:** tope de superficies para escenario y atrezo; topes de draw calls en los seis puntos de la medición base;
  modo con ventana en la batería; comprobación del p99; directrices y declaración de coste en fichas, plantilla y
  comandos.
- **No incluye:** optimizar nada ni tocar modelos, `.glb`, sombreadores, escenas o `juego/scripts/`; fundir los modelos
  que hoy se pasan (congelados); cambiar los presupuestos de triángulos ni los de superficies de personajes; presupuesto
  de triángulos dibujados, de luces o de tiempo de arranque como prueba; la gráfica integrada.

## Situación de partida (2026-12-26, `main` 2dfea70)

- **Personajes:** ya tienen tope y prueba (15; 25 el caballero): `PresupuestoTriangulos.tope_superficies()`,
  `prueba_salud.prueba_modelos_dentro_de_su_presupuesto` y `prueba_modelos`. No hay que rehacerlo.
- **Escenario y atrezo:** sin tope. Primitivas contadas en el `.glb` (la cifra importada puede diferir: medirla con
  `PresupuestoTriangulos.superficies()`): `trono_reina` 40, `trono_rey` 36, `memorial` 36, `atrezo_esqueleto` 34,
  `armas_rotas` 16, `sombrero_caido` 14, `drazgo_puerta_losa_grande` 10, el resto ≤ 9 (kit de poblado, 1).
- **Draw calls medidos:** cámara de la llama 867, campamento 799, aldea 660, ejército 357, poblado Rume 251
  (`solo-lo-que-se-ve` y `sombras-y-luces`, `recursos/`); panorámica 67.
- **p99 en la RTX 4060:** hasta ≈ 13,8 ms (cámara de la llama).
- **La batería nunca mide:** `ejecutar.gd` `_trabajador()` añade `--headless` a todos los guiones, manuales incluidos.

## Diseño

### 1. Superficies de escenario y atrezo

Todo `.glb` de `juego/arte/` que no sea de personaje (ni `caballero_v3.glb`) cumple **≤ 10 superficies** (sin contar
las de solo sombra). Los seis que hoy se pasan se anotan como pendientes con su cifra actual: no pueden crecer. Un
pendiente que ya cumpla 10, o cuyo archivo no exista, hace fallar la prueba (para sacarlo de la lista).
La recorre `prueba_salud` sobre la carpeta, así un modelo nuevo queda cubierto sin darlo de alta.

### 2. Draw calls por punto

| Punto | Guion | Hoy | Tope orientativo |
|---|---|---|---|
| `aldea` | `base_rendimiento` | 660 | 850 |
| `poblado_rume` | `base_rendimiento` | 251 | 350 |
| `campamento` | `tutorial_base_rendimiento` | 799 | 1.000 |
| `camara_llama` | `tutorial_base_rendimiento` | 867 | 1.100 |
| `ejercito` | `tutorial_base_rendimiento` | 357 | 450 |
| `panoramica` | `tutorial_base_rendimiento` | 67 | 100 |

Tope = cifra medida al implementar × 1,25, redondeada hacia arriba a 50, **nunca más de 1.500**. Se compara la media de
la ventana, variante `base`, 1920 × 1080. Subir un tope es una decisión que se escribe en el SPEC de la tarea que lo
necesite y se le dice a Álvaro. Un punto que no llega a medirse o no se monta es un fallo.

### 3. Dos formas de pasarlo

| Qué | Cómo | Comprueba |
|---|---|---|
| Rápida, automática | dentro de `pruebas.bat cambios` si lo cambiado toca `juego/arte/`, `juego/escenas/`, `juego/scripts/escenario/` o `project.godot` | draw calls (ventanas cortas, una pasada; ≈ 1 min en total) |
| Completa, a mano | `pruebas.bat rendimiento` | draw calls y p99 (ventanas completas, mediana de 3 pasadas) |

- Ambas con ventana, en tiempo real, **después** del resto de guiones y de uno en uno, con el turno de la batería cogido.
- Sin poder abrir ventana o con la pantalla por debajo de 1920 × 1080: fallo, nunca salto en silencio.
- **p99 < 16,7 ms:** falla solo en la GPU de referencia (RTX 4060; el nombre del adaptador, en la cabecera). En otra
  GPU, o con otro Godot abierto, se escribe la cifra con un aviso «⚠» y no cuenta como fallo.
- La batería completa (`pruebas.bat` a secas) incluye la rápida; `extra` sigue como está.
- `aldea_rendimiento` y `tutorial_rendimiento` siguen; `aldea_rendimiento` usa el mismo límite de p99 (16,7) y el tope
  de `aldea` en vez de sus 1.550.

| Parámetro | Valor inicial | ¿Ajustable? | Dónde vive |
|---|---|---|---|
| Superficies de escenario y atrezo | 10 | sí | `PresupuestoTriangulos` (junto a `tope_superficies`) |
| Pendientes de superficies | 40, 36, 36, 34, 16, 14 (o lo que dé la medida) | solo a la baja | ídem |
| Topes de draw calls | tabla de arriba | sí, por SPEC | `juego/pruebas/rendimiento/presupuesto.gd` (nuevo, clase pura) |
| Margen / techo | ×1,25 / 1.500 | sí | ídem |
| p99 máximo / GPU de referencia | 16,7 ms / «RTX 4060» | sí | ídem |

### 4. Directrices de ahorro (texto para `arte_reglas`, sección «Coste y ahorro»)

1. **Personajes:** muñeco por piezas en Blender, fundido al importar (`fundir_personaje.gd`) con
   `personaje_comun.tres`; ≤ 15 superficies (25 el caballero). Solo va en malla aparte lo que se oculta, se busca o
   brilla. Un sombreador propio nuevo es una superficie más: justificarlo.
2. **Escenario y atrezo:** ≤ 10 superficies; lo ideal, **1** (kit de poblado: un material y color por vértice).
   Las piezas de una composición se funden en una malla.
3. **Lo repetido** (árboles, piedras, matas): `MultiMesh` repartido por celdas con `Trozos`, malla y material de
   `Recursos.obtener()`.
4. **Sombras:** lo pequeño no proyecta (`cast_shadow` apagado); los personajes llevan una sombra unida. Como mucho una
   luz con sombra por zona nueva; las demás, sin sombra.
5. **Mundo continuo:** lo de un tramo cuelga de su nodo para que se pueda dormir; nada global sin devolver.
6. **Ya probado y sin ganancia, no repetir:** agrupar muros sueltos en `MultiMesh`; trocear la vegetación por tramo;
   bajar el filtro de sombra (granula y Álvaro no lo quiere).
7. Una malla fundida no tiene niveles de detalle: los triángulos dibujados suben; respetar el presupuesto de triángulos.

### 5. Declarar el coste

La plantilla del SPEC gana la sección **«Coste de rendimiento»**, obligatoria si la tarea añade o cambia arte o un
nivel («No aplica» en el resto):

- Al refinar: modelos nuevos con sus superficies y triángulos previstos, copias a la vista, luces (y cuáles con sombra),
  partículas; en qué punto de referencia se ve y cuántas órdenes de dibujo se esperan. Qué directrices de «Coste y
  ahorro» aplica.
- Al implementar: las cifras medidas (antes → después).
- Una zona nueva dice qué punto de referencia la cubre o **añade el suyo** (con su tope) al medidor.

Lo hacen cumplir `game-refine.md` y `game-implement.md`; no hay prueba que revise el texto de los SPEC. La skill
`diseno-niveles` está fuera del repo: se cubre porque su prompt se ejecuta aquí, con `CLAUDE.md`.

### Casos límite

- Editor de Godot abierto: los draw calls no cambian; el p99 se informa sin fallar.
- Puntos con pelea (cámara, ejército): la cifra varía ≈ 1 %; el margen del 25 % la cubre.
- Ventana recortada (`--segundos`): el medidor no hace hoy la comprobación final del montaje; la rápida debe hacerla
  igualmente.
- Escenario generado por código (no hay `.glb`): solo lo cubren los draw calls.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Tope de draw calls | uno por punto, techo 1.500 | 1.500 para todos: un punto casi podría duplicarse sin avisar | Álvaro |
| Cuándo se pasa la de ventana | sola al tocar arte o niveles, y a mano | solo a mano: un exceso llegaría a `main` | Álvaro |
| Modelos que hoy se pasan | congelados | fundirlos aquí: otra tarea | Álvaro |
| Tope de escenario y atrezo | 10 | 15, como los personajes: casi todo tiene ≤ 7 | Claude (vetable) |
| p99 | fuera de `cambios` | en la automática: depende de lo que haga el PC y daría fallos falsos | Claude |
| Coste en los SPEC | por procedimiento | una prueba que lea los SPEC: frágil | Claude |

## Impacto en lo existente

- `CLAUDE.md` dice que la batería ≤ 10 min: se suma ≈ 1 min. Gana una línea en «Arte» y otra en «Batería».
- `cobertura.txt` y `seleccion.gd` hoy excluyen los manuales: la rápida necesita su propia marca (p. ej. `ventana` en
  las filas), no un bloque de guiones normales.
- `prueba_salud` exige ficha y fila de `cobertura.txt` para cada archivo nuevo.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `juego/arte/presupuesto_triangulos.gd` | tope y pendientes de escenario y atrezo |
| `juego/pruebas/unitarias/prueba_salud.gd` | superficies de escenario y atrezo |
| `juego/pruebas/rendimiento/presupuesto.gd` (nuevo) | topes y veredicto |
| `juego/pruebas/unitarias/prueba_rendimiento.gd` | casos del veredicto |
| `juego/pruebas/piloto/medidor.gd`, `guiones/base_rendimiento.gd`, `guiones/tutorial_base_rendimiento.gd` | comprobar topes; ventana corta |
| `juego/pruebas/guiones/aldea_rendimiento.gd` | límites compartidos |
| `juego/pruebas/ejecutar.gd`, `seleccion.gd`, `cobertura.txt` | guiones con ventana; `rendimiento` |
| `ia/comandos/plantilla_spec.md`, `game-refine.md`, `game-implement.md`, `CLAUDE.md`, `juego/pruebas/LEEME.md` | coste y modo nuevo |

## Conocimiento

- **Leer para implementar:** `estructura/pruebas.md`, `estructura/arte_reglas.md`. Antecedentes, solo si hace falta:
  `tasks/rendimiento-base/SPEC.md`, `tasks/solo-lo-que-se-ve/PROGRESO.md`.
- **Actualizar al terminar:** `arte_reglas.md` (sección «Coste y ahorro» con los topes), `pruebas.md` (topes de draw
  calls y p99, modos con ventana, `presupuesto.gd`), palabras clave «presupuesto», «superficies», «draw calls», «coste»
  en `estructura/INDICE.md`.
- **Corregido durante el refinado:** `estructura/pruebas.md` (`pruebas.bat extra` lanza sin ventana y no mide).

## Arte y sonido

No aplica.

## Coste de rendimiento

No añade arte ni niveles. Medido (con ventana, RTX 4060): aldea 662, poblado Rume 251, campamento 800, cámara 874, ejército 368, panorámica 76; p99 ≤ 13,2 ms.

## Plan de implementación

1. Superficies de escenario y atrezo: medir las importadas, tope, pendientes y `prueba_salud`.
2. `presupuesto.gd` con sus casos en `prueba_rendimiento`.
3. Guiones del medidor: comprobar su tope (y el p99 en la completa); ventana corta con comprobación de montaje.
4. `ejecutar.gd` y `seleccion.gd`: lanzar con ventana, en serie; `pruebas.bat rendimiento`; marca en `cobertura.txt`.
5. Medir la base con ventana y fijar los topes. Alinear `aldea_rendimiento`.
6. Plantilla, comandos, `CLAUDE.md`, `LEEME.md` y conocimiento.
7. Romper los presupuestos a propósito y enseñar a Álvaro los fallos.

## Criterios de aceptación

- [x] **CA1** — Un modelo de escenario nuevo de 11 superficies, o un pendiente que crece, falla · *`prueba_salud`,
  bajando el tope a 9 y un pendiente en 1*
  - _Con tope 9 y el trono en 30: fallan `drazgo_puerta_losa_grande_v1` (10) y `trono_rey_v1` (36)._
- [x] **CA2** — Un punto por encima de su tope falla diciendo punto, cifra y tope · *`pruebas.bat rendimiento` con un
  cambio que sume órdenes de dibujo de verdad (mallas sueltas en la aldea) y el tope intacto*
  - _400 cubos sueltos: `aldea: 1460 órdenes de dibujo (tope 850)`._
- [x] **CA3** — `pruebas.bat cambios` pasa la rápida al tocar arte o niveles, y no al tocar solo otra cosa ·
  *unitaria de `Seleccion` y una tirada de cada*
  - _`prueba_pide_ventana`; `cambios demo t1` pasó la rápida. No se ha hecho una tirada de `cambios` sin arte._
- [x] **CA4** — Un p99 por encima del límite falla en la completa en la RTX 4060 · *unitaria del veredicto y una tirada
  con el límite en 1 ms*
  - _Con el máximo en 1 ms fallan los seis puntos._
- [x] **CA5** — La rápida tarda ≤ 90 s · *`resultado.txt`*
  - _62 s (18 demo + 44 tutorial)._
- [ ] **CA6** — `arte_reglas` y `pruebas` recogen los topes; plantilla y comandos piden el coste · *revisión de Álvaro*

## Pruebas

**Bloques:** `pruebas.bat cambios @demo @t1` más `pruebas.bat rendimiento`. Sin guiones nuevos. Se rompe a propósito lo
de CA1, CA2 y CA4.

## Riesgos

- La cifra de draw calls depende de la resolución y del encuadre: un cambio de cámara obliga a revisar los topes.
- Una ventana que se abre mientras Álvaro trabaja puede quedar tapada o minimizada y no dibujar: el guion debe fallar
  si las órdenes de dibujo salen a cero.

## Preguntas abiertas

- (Ninguna.)

## Historial

- 2026-12-26 — creada.
- 2026-12-26 — aprobada (al lanzar /game-implement) e implementada. `cambios demo t1`: 0 fallos (435 s). Queda CA6 (revisión de Álvaro).
