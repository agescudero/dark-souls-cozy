# Rediseño del jefe, los enemigos comunes, los aldeanos y los Rumes

- **Tarea:** `mejora-modelos-comunes`
- **Estado:** implementada
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

Hija de `mejora-modelos-triangulos`: «Jefes: 18.000 (de momento solo el mago negro). Enemigos comunes y aldeanos: 12.000».

## Resumen

Subir `mago_negro` (7.200 → 15.300–18.000) y llevar a 10.200–12.000 los esqueletos (espada, arquero, sin escudo, mago: hoy
3.200–4.000), el hechicero oscuro (6.900), los 12 aldeanos (8.100–9.900) y los 3 Rumes (7.700–8.900). Una sola tarea, con
fases internas que se validan una a una con Álvaro (decidido por él; se desaconsejó: ver «Decisiones»).

## Experiencia de juego buscada

Los personajes comunes dejan de verse «de relleno»: siluetas más ricas y reconocibles, utensilios y ropa propios de cada
oficio, esqueletos con costillas, vértebras y armadura de retales, un mago negro imponente. La jugabilidad no cambia.

## Alcance

- **Incluye:** los 20 modelos con sus clips, holguras, `.glb`, `PENDIENTES`, fichas de `docs/`. Si hace falta, un nivel de
  detalle (LOD) para los aldeanos lejanos (solo si CA4 falla).
- **No incluye:** mecánicas, IA, escenario, sonidos, rediseño de la cara (rostro estándar tal cual).
- **Aldeanos: pierden los dedos** (vuelven al «muñón»; confirmado por Álvaro; hoy `docs/aldeano.md` dice «manos con
  dedos»: corregir la ficha). Lo ahorrado se gasta en ropa y utensilios. **Rumes: mantienen las manazas con dedos.**

## Diseño

Silueta y volumen, accesorios y utensilios, suavidad de curvas (`kit.DETALLE` solo mientras se construye, `try/finally`).
Lamas antes que remaches. Estándar de tejido (`arte_reglas.md`) en toda tela nueva. Los adornos deben caber en la silueta vieja.

| Grupo | Hoy | Meta | Dónde se gasta (ideas) |
|---|---|---|---|
| Mago negro | 7.194 | 15.300–18.000 | Sombrero y capa con más vuelo y capas de tela, túnica con ribetes y runas en relieve, bastón con engarces, accesorios flotantes |
| Esqueletos ×4 | 3.200–4.000 | 10.200–12.000 | Costillas y vértebras visibles, armadura de retales, escudo y espada con detalle; el mago, capucha y huesos más finos |
| Hechicero oscuro | 6.848 | 10.200–12.000 | Capa y mangas con capas, ribetes dorados, bastón y adornos |
| Aldeanos ×12 | 8.100–9.900 | 10.200–12.000 | Delantales, chalecos, bufandas, remiendos, utensilios de oficio, tocados; manos muñón |
| Rumes ×3 | 7.692–8.894 | 10.200–12.000 | Raíces, hojas y tejidos con volumen; manazas con cuatro dedos se mantienen |

Reparto por oficio en los aldeanos: el gasto es **distinto en cada uno** (herrero con delantal de cuero y herramientas,
panadera con cesta, etc.) para que se distingan, no solo para que sean más suaves.

### Casos límite

- Los clips comparten esqueleto: cualquier adorno nuevo se mide en todos los clips (reposo, correr, `recibir_dano`,
  `caer_bocabajo`, los de oficio de cada aldeano y los de combate de los esqueletos).
- Los esqueletos son enemigos en grupo: ver CA4 con una emboscada completa, no solo el poblado.
- Rumes: casi sin margen hoy (`docs/rumes.md`: caras ocultas ya borradas); el aumento es detalle nuevo, no relleno.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Trocear la tarea | Una sola tarea, por fases internas | 3 tareas (jefe / enemigos / aldeanos+rumes): recomendado por Claude por ciclo de validación corto | Álvaro |
| Dedos de los aldeanos | Se quitan (muñón) | Conservarlos: obligaba a cambiar la directriz de `biblia_arte.md` | Álvaro |
| Rendimiento | Si CA4 falla, LOD que simplifica a los aldeanos lejanos | Recortar a 10.200 sin más | Álvaro |
| Fases y orden | 1 mago negro, 2 esqueletos, 3 hechicero, 4 aldeanos, 5 Rumes; cada fase se enseña y se aprueba antes de la siguiente | Todo a la vez | Claude |
| Medir antes de modelar | `kit.tri_count` por piezas y reparto objetivo por modelo antes de tocar el diseño | Ir añadiendo hasta llegar | Claude |

## Impacto en lo existente

- `docs/aldeano.md` dice «manos con dedos» y «7.400–9.200 triángulos»: corregir al terminar (ficha y número).
- `docs/rumes.md` fija límites 8.000–9.000: pasan a la categoría común.
- Pendiente de `PresupuestoTriangulos`: pasar los 20 modelos de `PENDIENTES` a tope + suelo (hecho por la prueba).
- Lección 5 de `arte_reglas.md`: `min_z()` de `animaciones_v3.py` fija la altura en `rodar`; no afecta aquí salvo que se
  cambie la altura de un modelo (no se cambia).
- Otras specs abiertas: solo `mejora-modelos-realeza` (borrador); toca modelos distintos, pero también `PENDIENTES` y
  `animaciones_v3.py`: conciliar al fusionar.

### Archivos que se tocarán

| Archivo | Qué cambia |
|---|---|
| `arte/personajes/mago_negro/mago_negro_v1.py` (+ `clips_mago_negro.py` si cambian pivotes) | Fase 1 |
| `arte/personajes/esqueleto/esqueleto_v1.py` | Fase 2: las 4 variantes |
| `arte/personajes/hechicero_oscuro/hechicero_oscuro_v1.py` | Fase 3 |
| `arte/personajes/aldeano/aldeano_v2.py` (+ `clips_aldeano.py` si cambian utensilios) | Fase 4: `VARIANTES`, `TOCADOS`, `UTENSILIOS`; manos muñón |
| `arte/personajes/rume/rume_v1.py` (+ `clips_rume.py`) | Fase 5: `VARIANTES`, `construir()` |
| `juego/arte/<personaje>/*.glb` y sus `.import` | Regenerados y reimportados |
| `juego/arte/presupuesto_triangulos.gd` | Quitar de `PENDIENTES` lo hecho |
| `docs/mago_negro.md`, `esqueleto.md`, `hechicero_oscuro.md`, `aldeano.md`, `rumes.md`, `biblia_arte.md` | Triángulos y descripciones |

## Conocimiento

- **Leer para implementar:** `ia/conocimiento/estructura/arte_reglas.md` (lecciones del presupuesto y estándar de tejido),
  `arte.md`, `docs/mago_negro.md`, `docs/esqueleto.md`, `docs/hechicero_oscuro.md`, `docs/aldeano.md`, `docs/rumes.md`,
  `docs/biblia_arte.md` (tabla de presupuesto), `ia/conocimiento/estructura/pruebas.md` si se añade una prueba.
- **Actualizar al terminar:** esas fichas de `docs/`, `PENDIENTES`, `arte.md` si cambian scripts.
- **Corregido durante el refinado:** nada (la ficha de aldeanos se corrige al implementar, porque cambia el modelo).

## Arte y sonido

Sin sonidos. Modelos: ver la tabla de Diseño. Holguras: `comprobar_choques.py` en todos los clips tocados, comparando el
**exceso** con el modelo anterior (worktree desprendido de `main`), no el valor suelto. Hojas de vistas en
`arte/previews/<personaje>/` para enseñar a Álvaro en cada fase; los materiales de tela se valoran en Godot (no en Blender).

## Plan de implementación

1. Medir por piezas cada modelo (`kit.tri_count`) y fijar el reparto objetivo; enseñarlo a Álvaro en una línea por grupo.
2. **Fase 1, mago negro:** rediseño, clips (16), holguras, `.glb` y reimportar; hoja de vistas y aprobación; sacar de `PENDIENTES`.
3. **Fase 2, esqueletos** (espada, arquero, sin escudo, mago): igual.
4. **Fase 3, hechicero oscuro:** igual.
5. **Fase 4, aldeanos:** manos muñón, 12 tipos con sus oficios; hoja del plantel; aprobación.
6. **Fase 5, Rumes:** igual.
7. Medir el poblado (fps y arranque, CA4). Si falla, LOD de aldeanos lejanos (con prueba).
8. Actualizar fichas, `PENDIENTES` vacío para estos modelos.
9. `pruebas.bat cambios` y, al fusionar, la completa.

## Criterios de aceptación

- [x] **CA1** — Mago negro entre 15.300 y 18.000; el resto entre 10.200 y 12.000. · *`prueba_presupuesto_triangulos`.*
- [x] **CA2** — Sin exceso de holguras frente a los modelos anteriores en ningún clip. · *`comprobar_choques.py`.*
- [x] **CA3** — Aldeanos sin dedos; Rumes con dedos. · *Hojas de vistas y validación de Álvaro.*
- [x] **CA4** — El poblado con 21 vecinos mantiene fps y el arranque no sube más de 1 s. · *Medida (guion del piloto) y Álvaro jugando.*
- [x] **CA5** — Toda tela nueva con trama (`TELAS`). · *Álvaro en Godot; `prueba_acabado_personajes` en verde.*
- [x] **CA6** — Se reconocen como los de antes pero más ricos; el oficio de cada aldeano se lee a primera vista. · *Álvaro.*

## Preguntas abiertas

- Ninguna que cambie lo construido. El presupuesto exacto por modelo (dentro de 10.200–12.000) se fija en el paso 1.

## Historial

- 2026-12-19 — borrador creado por `mejora-modelos-triangulos`.
- 2026-12-19 — refinado: una sola tarea por fases (decisión de Álvaro), aldeanos sin dedos, LOD si falla CA4, plan de 9 pasos.
- 2026-12-19 — aprobada por Álvaro.
- 2026-12-19 — implementada: 20 modelos en rango; CA4: 80 fps con los 21 vecinos y arranque sin cambio (sin LOD); aldeanos sin dedos, Rumes con dedos.
