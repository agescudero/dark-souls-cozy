# Rediseño del jefe, los enemigos comunes, los aldeanos y los Rumes

- **Tarea:** `mejora-modelos-comunes`
- **Estado:** borrador
- **Creada:** 2026-12-19 · **Última revisión:** 2026-12-19

## Petición original

Hija de `mejora-modelos-triangulos`: «Jefes: 18.000 (de momento solo el mago negro). Enemigos comunes y aldeanos: 12.000».

## Resumen

Subir `mago_negro` (7.200 → 15.300–18.000) y llevar a 10.200–12.000 los esqueletos (espada, arquero, sin escudo, mago: hoy
3.200–4.000), el hechicero oscuro (6.900), los 12 aldeanos (8.100–9.900) y los 3 Rumes (7.700–8.900).

## Alcance

- **Incluye:** los 20 modelos con sus clips, holguras, `.glb`, `PENDIENTES`, fichas de `docs/`.
- **Aldeanos: pierden los dedos** (vuelven al «muñón»; decidido por Álvaro); lo ahorrado se gasta en ropa y utensilios. **Rumes:
  mantienen manos con dedos.**
- Si resulta muy larga, se divide en `…-jefe`, `…-enemigos`, `…-aldeanos`.

## Diseño (plan de la tarea madre)

Silueta y volumen, accesorios y utensilios, suavidad de curvas. Mano «muñón» salvo los Rumes. Lamas antes que remaches.
Mago negro: sombrero y capa con más vuelo y capas de tela, túnica con ribetes y runas en relieve, bastón con engarces,
accesorios flotantes. Esqueletos: costillas y vértebras visibles, armadura de retales, escudo y espada con detalle.
Aldeanos: delantales, chalecos, bufandas, remiendos, utensilios de oficio, tocados. Rumes: raíces, hojas y tejidos con volumen.
Estándar de tejido (`arte_reglas.md`) en toda tela nueva. Los adornos deben caber en la silueta vieja.

## Conocimiento

- **Leer:** `arte_reglas.md`, `arte.md`, `docs/mago_negro.md`, `docs/esqueleto.md`, `docs/hechicero_oscuro.md`, `docs/aldeano.md`,
  `docs/rumes.md`, `docs/biblia_arte.md`.
- **Actualizar:** esas fichas, `PENDIENTES`, `arte.md` si cambian scripts.

## Criterios de aceptación

- [ ] **CA1** — Mago negro entre 15.300 y 18.000; el resto entre 10.200 y 12.000. · *`prueba_presupuesto_triangulos`.*
- [ ] **CA2** — Sin exceso de holguras frente a los modelos anteriores. · *`comprobar_choques.py`.*
- [ ] **CA3** — Aldeanos sin dedos; Rumes con dedos. · *Hojas de vistas.*
- [ ] **CA4** — El poblado con 12 aldeanos mantiene fps y arranque (+1 s máx.). · *Álvaro jugando / medida.*

## Preguntas abiertas

- Ninguna. Refinar con `/game-refine mejora-modelos-comunes` antes de implementar.

## Historial

- 2026-12-19 — borrador creado por `mejora-modelos-triangulos`.
