# Progreso — menu-inicio

## Pasos
- [x] 1. ReglasCarga y unitaria — `scripts/nucleo/reglas_carga.gd`, `pruebas/unitarias/prueba_carga.gd`
- [x] 2. Transicion y PantallaCarga, menú enganchado — `scripts/nucleo/transicion.gd`, `scripts/interfaz/pantalla_carga.gd`
- [x] 3. Parpadeo, desvanecido, bloqueo y sonido — `menu_inicio.gd`, `sonidos.gd`, `audio/LEEME.md`
- [x] 4. Carga por tramos — `nivel_por_tramos.gd`, `nivel_tutorial.gd`, `tutorial_inicio.gd`
- [x] 5. «Reiniciar» (pausa y R) — `interfaz.gd`, `controles.gd`
- [x] 6. Guion `tutorial_carga`, capturas y medida — `cobertura.txt`, `arranque.gd`
- [x] 7. Conocimiento
- [x] 8. Verificación final — `cambios mec.partida t1 demo` en verde

## Conocimiento
- Fichas leídas y actualizadas: interfaz_y_controles, sonido, mundo_continuo; estructura interfaz, nucleo, escenario_tramos, pruebas.

## Decisiones técnicas tomadas al implementar
- `TutorialInicio` espera a `NivelPorTramos.completado` (el jadeo sonaba durante la carga).
- No hace falta silenciar emisores 3D: con la escena desactivada no llegan a arrancar.
- Con `--piloto`, `Transicion.real` es falso; `tutorial_carga` lo activa y se cuelga de la raíz.
- Medida (headless, 2 tiradas): tutorial de golpe 6,7 s; por tramos 6,6 s sin el fundido de entrada.

## Problemas abiertos
- CA8: Álvaro valida jugando el sonido, el parpadeo y los fundidos.

## Última sesión
2026-12-27 — implementada y verificada; falta `/game-commit menu-inicio`.
