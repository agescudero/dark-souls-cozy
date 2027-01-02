# Progreso: carga-por-proximidad

## Hecho
- Montaje por pasos de los cinco tramos (`Tramo.pasos()` / `recursos()`), con la misma huella que antes
  (`recursos/huella.gd`: la única diferencia es el choque del suelo, ahora en trozos).
- `MontajeTramos`, `NivelPorTramos.iniciales()` / `asegurar()`, «Avanzar», F9 y la pantalla de carga.
- Partidos los pasos largos: nodos del suelo, choque del suelo, escalera de la rampa, decorado del descenso, muro de
  escudos y ejército.
- Pruebas: `prueba_planes`, `tutorial_carga` y `tutorial_rendimiento --solo_proximidad`, rotas a propósito y en verde.

## Estado
Implementada (2027-01-02). Tanda final en verde (60 guiones y pasada con ventana). Desviaciones y medidas, en el SPEC.
Jugada y validada por Álvaro (CA7). Falta: `/game-commit carga-por-proximidad`.
