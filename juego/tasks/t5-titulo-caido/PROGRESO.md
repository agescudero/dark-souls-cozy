# Progreso — t5-titulo-caido

## Pasos
- [x] 0. `main` (9313be1, con t5-greybox) traída a la rama; nombres comprobados.
- [x] 1. RotuloZona y migración de «Ruinas Drazgas» — `rotulo_zona.gd`, `interfaz.gd`, `mensajes.gd`, `secuencia_ruinas.gd`
- [x] 2. titulo_descenso_visto, texto y disparador — `estado_juego.gd`, `textos.csv`, `entrada_descenso.gd`
- [x] 3. Tinte, caído, zona t5_caido y memorial — `cuerpo_caido.gd`, `mapa_descenso.gd`, `tramo_descenso.gd`
- [x] 4. Vasija
- [x] 5. Guion t5_memorial, cobertura, capturas
- [x] 6. Documento del nivel y conocimiento
- [x] 7. `pruebas.bat cambios` (cayó a la completa: 58 guiones; solo falló `tutorial_decorado`, ajustado y repetido en verde)

## Conocimiento
- Fichas leídas: memorial, vida_muerte_reaparicion, interfaz_y_controles; interfaz, escenario_objetos, escenario_tramos, nucleo, pruebas.
- Fichas actualizadas: memorial, interfaz_y_controles; interfaz, escenario_objetos, escenario_tramos, nucleo, pruebas.

## Decisiones técnicas tomadas al implementar
- El disparador mira posición y sentido en `_physics_process`, sin `Area3D`.
- `t5_recorrido` pasa por (10,5, 174,5) en vez de por el sitio del cuerpo, que es sólido.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-22 — implementada; pendiente de que Álvaro la pruebe y de `/game-commit`.
