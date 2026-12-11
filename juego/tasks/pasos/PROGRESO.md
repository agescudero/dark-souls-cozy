# Progreso — pasos

## Pasos
- [x] 1. Fase y señal `pisada` en el `Animador` — archivos: `scripts/personajes/animador.gd` (`pisada`,
  `APOYOS_FRENTE`, `APOYOS_LADO`, `fase_marcha()`, `de_lado()`, `apoyos_cruzados()` estática, `con_pisadas`).
- [x] 2. Prueba de sincronía — pruebas: guion `pruebas/guiones/pasos.gd` (37 comprobaciones) y unitaria
  `pruebas/unitarias/prueba_pasos.gd`. Roturas a propósito:
  - desfase de 0,25: falla CA2 (peor pisada al 0–3 %);
  - apoyos duplicados (simula «más pasos que pies»): falla CA1 y CA3;
  - vuelta 1 → 0 sin `fposmod`: falla la unitaria `vuelta` y CA1;
  - demo siempre en tierra: falla CA5;
  - sin umbral de 0,2 s: falla la caída de 0,4 m;
  - sin poner `_t_aire` a cero al reaparecer: falla «reaparecer no suena».
- [x] 3. `PasosJugador` y `suelo_en` de los dos niveles — archivos: `scripts/personajes/pasos_jugador.gd` (nuevo),
  `jugador.gd`, `escenario/nivel.gd`, `escenario/nivel_tutorial.gd`, `escenario/atmosfera_tutorial.gd`; borrado
  `escenario/pasos_tutorial.gd` y su `.uid`. Guion `tutorial_atmosfera`: lee `jugador.pasos` y anda unos 6 m de camino
  (trotando suena un paso por metro, ya no cada 0,62 m).
- [x] 4. Aterrizaje — archivos: `nucleo/sonidos.gd` (3 eventos con provisional), `audio/LEEME.md`,
  `PasosJugador.aterrizar`, `Jugador._aterrizar` y `_reaparecer`.
- [x] 5. Docs y batería — `CLAUDE.md`, `juego/README.md`, `juego/pruebas/LEEME.md`, `docs/caballero.md`,
  `docs/niveles/tutorial_01_audio.md`. `pruebas.bat`: TODO BIEN.

## Decisiones técnicas tomadas al implementar
- La fase se lee del árbol: Godot 4.7 expone `parameters/marcha/current_position` (y `marcha_libre/...`) en
  `AnimationTree`, con el ciclo estirado a 1 s. No hace falta el acumulador del plan B.
- `PasosJugador` es `RefCounted`, como los demás componentes del jugador. El jugador le llama `actualizar(delta)`.
- `Animador.con_pisadas` (falso por defecto): solo el caballero paga la consulta de la fase.
- Un salto de fase de más de medio ciclo entre dos lecturas no cuenta como avance (reinicios del árbol).
- CA4 lo garantiza el propio árbol: bajo una acción, el `Blend2` «mezcla» no procesa la marcha y la fase se congela.
  La condición de la capa de acción solo cubre los fundidos. Por eso quitarla no rompe el guion.
- En el guion, la estocada y el salto cuentan desde que la acción tapa la marcha o desde que despega: un paso en el
  fotograma de la pulsación o en el fundido de entrada es correcto (las piernas aún corren a la vista). Antes daba un
  fallo intermitente.

## Problemas abiertos
- (CA7 validado por Álvaro jugando el 2026-12-10.)
- Ajeno a esta tarea: tras fusionar `main` (con `mejora-esqueletos`), el guion `memoria` falla de vez en cuando con
  `ERROR: Parameter "material" is null` (`material_get_instance_shader_parameters`, renderizado ficticio). Se reproduce
  igual con `origin/main` solo: 4 de 16 tiradas (con esta tarea, 1 de 16). Sospecha: los destellos con
  `material_overlay` y la animación que los quita, al recargar la escena. Queda para una tarea aparte.

## Última sesión
2026-12-10 — implementada; batería en verde. Siguiente paso: `/game-commit pasos` (en `main` ha entrado
`mejora-esqueletos` mientras tanto: habrá que fusionarlo).
