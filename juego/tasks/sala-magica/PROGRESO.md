# Progreso — sala-magica

## Pasos
- [x] 1. Capturas «antes» (guion `vista_arcana --capturas`, en el scratchpad de la sesión).
- [x] 2. Sombreador: losas, color y flujo.
- [x] 3. Distorsión y disolución de niebla.
- [x] 4. `RuinaArcana` + unitaria; mallas en `ArcanoCamara`.
- [x] 5. Niebla, motas y bordes.
- [x] 6. Comprobaciones en `vista_arcana`, romperlas, enseñar capturas y GIF.
- [x] 7. Actualizar el conocimiento.
- [x] 8. Verificación final (`pruebas.bat cambios`).

## Conocimiento
- Fichas leídas: mecanicas/vista_arcana, estructura/escenario_tramos (vista arcana), pruebas (LEEME).
- Fichas actualizadas: vista_arcana e índice de mecánicas, escenario_tramos, arte, pruebas, `pruebas/LEEME.md`, `cobertura.txt`.

## Decisiones técnicas tomadas al implementar
- Ruido de gradiente girado en el sombreador: el de valores dejaba manchas cuadradas alineadas con los ejes.
- La niebla bajo el suelo se dibuja dentro del sombreador (paralaje); la de ras de suelo son `CPUParticles3D` tumbadas.
- El suelo compone el fondo (`ALPHA` 1) con `render_priority` -1.
- Vetas más finas y violeta más escaso que en la primera pasada (parecía agua).
- El GIF se montó con un script temporal (no hay ffmpeg).

## Problemas abiertos

## Última sesión
2026-12-22 — implementada; falta que Álvaro la valide y `/game-commit sala-magica`.
