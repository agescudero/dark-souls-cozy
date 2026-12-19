# Rediseño de la realeza a 16.000 triángulos

- **Tarea:** `mejora-modelos-realeza`
- **Estado:** borrador
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

Hija de `mejora-modelos-triangulos` (directriz de presupuesto): «Personajes de la realeza diseñados al inicio (reyes y
sus variantes, caballero real, obispo y herbolario): 16.000, aplicable a otros personajes importantes».

## Resumen

Subir `rey`, `rey_oscuro`, `reina`, `reina_oscura`, `capitan` (caballero real), `sacerdote` (obispo) y `curandero`
(herbolario) de 6.300–7.500 triángulos a 13.600–16.000 (tope duro 16.000, suelo 85 %), con el método del piloto del caballero.

## Alcance

- **Incluye:** los 7 modelos, sus clips, holguras (`comprobar_choques.py` con comparación contra el modelo anterior),
  `.glb` reimportados, sacarlos de `PENDIENTES` en `juego/arte/presupuesto_triangulos.gd`, fichas de `docs/` de cada uno.
- **No incluye:** tronos, escenario, mecánicas.

## Diseño (plan de la tarea madre)

Gastar los triángulos extra en **silueta y volumen**, **accesorios y utensilios** y **suavidad de curvas** (`DETALLE`
solo durante la construcción, `try/finally`). **Mano «muñón»**, sin dedos. **Lamas antes que remaches.** Ideas: coronas,
mitra, báculo, cetros y joyas con más facetas; telas de varias capas (manto, sobrefalda, mangas anchas, ribetes); cuello,
cinturones, colgantes; herbolario: bolsas, manojos de hierbas, frascos; capitán: armadura de láminas como el caballero.
Cada adorno nuevo debe caber en la silueta vieja (lección 4 de `arte_reglas.md`).

## Conocimiento

- **Leer:** `arte_reglas.md` (lecciones del presupuesto), `arte.md`, `docs/realeza.md`, `docs/capitan.md`, `docs/sacerdote.md`,
  `docs/curandero.md`, `docs/biblia_arte.md` (tabla de presupuesto).
- **Actualizar:** esas fichas de `docs/` (triángulos), `PENDIENTES` de `PresupuestoTriangulos`.

## Plan de implementación

1. Medir por piezas (`kit.tri_count` + desglose) y repartir lo que falta. 2. Rediseñar de uno en uno y enseñar hoja de vistas a
Álvaro. 3. Regenerar clips, holguras contra el modelo anterior, copiar `.glb`, reimportar. 4. Quitar de `PENDIENTES`.
5. Fichas. 6. `pruebas.bat cambios` y, al fusionar, completa.

## Criterios de aceptación

- [ ] **CA1** — Los 7 modelos entre 13.600 y 16.000 triángulos. · *`prueba_presupuesto_triangulos`.*
- [ ] **CA2** — Sin exceso de holguras respecto al modelo anterior en ningún clip. · *`comprobar_choques.py`.*
- [ ] **CA3** — Se reconocen y se ven más ricos, con las telas con trama. · *Álvaro, hojas de vistas y jugando.*

## Preguntas abiertas

- Ninguna. Refinar con `/game-refine mejora-modelos-realeza` antes de implementar.

## Historial

- 2026-12-19 — borrador creado por `mejora-modelos-triangulos`.
