# El mago negro no estaba al llegar al jefe

- **Tarea:** `error-jefe`
- **Estado:** implementada
- **Creada:** 2026-12-27 · **Última revisión:** 2026-12-27

## Petición original

> AL llegar al jefe jugando desde el principio, sencillamente el mago negro no estaba. Es un error. Hay que arreglarlo.

Después, ya en marcha: «Cuando des con el problema, no esperes a mi feedback. Arregla el mago negro, confirma que funciona y
haz el commit para fusionar con main.»

## Resumen

Jugando desde el menú de inicio, el mago negro quedaba enterrado 10 m bajo el suelo de la cámara de la llama. Se arregla
y se añade la prueba que lo habría cazado.

## Causa

Desde `menu-inicio` el nivel se monta tramo a tramo con la escena parada (`Transicion`): sus cuerpos no están en la física.
`MagoNegro` buscaba su suelo con un rayo al montarse (`_ready` y `reiniciar_jefe`), no encontraba nada y se quedaba en
y = 0 (la cámara está a +10). El rayo salía además de donde estaba el mago, no de su puesto, así que morir no lo arreglaba.
La batería carga el tutorial de golpe y por eso no lo veía.

## Alcance

- **Incluye:** la altura del mago (`MagoNegro._apoyar_en()`), la comprobación en `tutorial_carga` (mago en su suelo y todos
  los personajes a la misma altura que cargando de golpe) y las fichas.
- **No incluye:** cambios en la pantalla de carga ni en el combate.

## Decisiones

| Decisión | Elegido | Descartado y por qué | Quién |
|---|---|---|---|
| Dónde arreglarlo | La altura la da el puesto; el rayo solo la afina | Recolocarlo al acabar la carga: dependería de acordarse en cada caso | Claude |

## Conocimiento

- `mecanicas/jefe_mago_negro.md`, `mecanicas/mundo_continuo.md`, `estructura/pruebas.md` (actualizadas).

## Arte y sonido

No aplica.

## Coste de rendimiento

No aplica.

## Criterios de aceptación

- [x] **CA1** — Cargando desde el menú, el mago está en el suelo de su cámara. · `tutorial_carga` (falla sin el arreglo:
  y = 0,0 frente a 10,0).
- [x] **CA2** — Desde el menú, al cruzar el umbral hay cinemática y fase 1. · Capturas con ventana (guion temporal).
- [ ] **CA3** — Álvaro lo juega desde «Tutorial» hasta el jefe.

## Pruebas

**Bloques:** `@t1 @t3`.

## Historial

- 2026-12-27 — creada, aprobada de antemano por Álvaro e implementada.
