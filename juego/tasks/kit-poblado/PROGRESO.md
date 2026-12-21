# Progreso — kit-poblado

## Pasos
- [x] 1. Línea base — guion manual `aldea_rendimiento`; `recursos/mediciones_antes.txt` y fotos `antes_*`. Draws y
  triángulos válidos; **los tiempos no** (otras sesiones pasaban baterías): repetir con el equipo libre.
- [x] 2. Kit — `arte/escenario/poblado/poblado_v1.py`, 21 `.glb`, `arte/previews/poblado/hoja_kit.png`.
- [x] 3. `poblado.gdshader`, `KitPoblado`, `ComposicionesPoblado` y unitarias (validadas rompiendo: tope a 30 y
  composición en el paso).
- [x] 4. Composición `lenador` en la aldea (sustituye `_lenera()`); fotos `muestra_lenador_*`.
- [x] 5. Visto bueno de Álvaro a la hoja y la muestra.
- [x] 6. Las otras cinco composiciones y sustituir `_corral`, `_taberna`, `_mercadillo`, `_banco`.
- [x] 7. Comprobaciones del guion `poblado` (CA6, CA8), medidas «después», fotos y tabla.
- [x] 8. Actualizar el conocimiento (ya hechas las filas de estructura; faltan las de mecánica).
- [x] Verificación final (batería completa; `esperanza_enemigos` intermitente, pasa sola).

## Conocimiento
- Fichas leídas: arte_reglas, arte, escenario_niveles, pruebas, acabado_visual, niveles_demo.
- Fichas actualizadas: estructura (arte, escenario_niveles, pruebas, INDICE), mecanicas (acabado_visual, niveles_demo, INDICE), pruebas/LEEME, CLAUDE.md (6 guiones manuales).

## Decisiones técnicas tomadas al implementar
- 21 `.glb` (el puesto, en dos colores). Geometría propia (clase `Pieza`), no las formas de `kit.py`, por los topes.
- El kit queda fuera de las dos pruebas de acabado de `.glb` (su material lo pone `KitPoblado`).
- MultiMesh de lo repetido: uno por pieza para toda la aldea, no por composición.
- `aldea_rendimiento`: el punto «centro» es (0, −21), no (0, −22) (ahí está el pozo).

## Problemas abiertos
- La aldea no llega a 60 fps (21 vecinos): tarea aparte (`aligerar-vecinos`), decidido por Álvaro. CA4 cambiado.

## Última sesión
2026-12-21 — implementada; aprobada por Álvaro; falta `/game-commit kit-poblado`.
