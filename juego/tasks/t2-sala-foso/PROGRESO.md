# Progreso — t2-sala-foso

## Pasos
- [x] 1. Caída al vacío
- [x] 2. Magos y director
- [x] 3. Combate ⑱ sin cinemática
- [x] 4. Cierre ⑲–⑳
- [x] 5. Cinemática ⑯–⑰ y memorial de K
- [x] 6. Lo visual (capturas en `recursos/`)
- [x] 7. Actualizar el conocimiento
- [x] 8. Verificación final

## Evidencia por criterio
- CA1: `t2_foso_cinematica` (16/0). Roto sin marcar la escena como vista: se repite y falla.
- CA2: validado por Álvaro jugando (2026-12-16).
- Sorpresa (petición tras jugar): `t2_foso_sorpresa`; antes y después en `recursos/sorpresa_*.png`.
  Coste medido alternando con y sin `SombraFoso` en la misma sesión: arranque 3982–4015 ms sin ella y 4022–4121 ms con ella
  (el PC iba ≈ 1 s más lento que al medir CA14, también sin el cambio); 180 fps en el foso. Batería completa en verde (560 s).
- CA3, CA4, CA5, CA6, CA8, CA9, CA10: `t2_foso_devolver` (33/0; roto con bola de 2, alcance 8 m y puerta abierta de
  inicio). Unitarias `prueba_devolucion`, `prueba_plan_disparos`, `prueba_recordatorio_devolucion` (rotas con umbrales ±1).
- CA7: `t2_foso_devolver` (tras la columna 12,5 s sin daño y se cura). Validado por Álvaro jugando (2026-12-16).
- CA11: `t2_foso_muerte` (16/0; roto reviviendo a los magos caídos).
- CA12: `t2_foso_caida` (11/0), `foso` en la demo (5/0) y la calma de 1,5 s en `t2_foso_muerte` (rota con 0 s).
- CA13: `pruebas.bat cambios` cayó a la batería completa: TODO BIEN, 0 fallos (555 s). Después solo se amplió
  `t2_foso_muerte`, pasado suelto en verde.
- CA14: NivelTutorial construido en 2919 / 2968 ms (antes 2947); foso a 180 fps en 1600x900 y en 1920x1061.

## Conocimiento
- Mecánicas: tutorial (e índice), proyectiles, memorial, vida_muerte_reaparicion, enemigos, mundo_continuo.
- Estructura: escenario_tramos, escenario_objetos, personajes, combate, pruebas. `juego/pruebas/LEEME.md`.
- Docs: `tutorial_02_prompt.md` (⑰ destello, ⑱ sin franja), `tutorial_02_tareas.md` (posiciones de los magos).

## Decisiones técnicas tomadas al implementar
- Contrato de tirador en `Enemigo`: un mismo `DirectorDisparos` sirve a arqueros y magos.
- `DirectorDisparos.retrasar()` deshace el conjuro a medias: sin eso, el segundo de calma tras devolver no existía
  (lo cazó `t2_foso_devolver`).
- Zoom de la cinemática 1,38 (con 1,25 el caballero quedaba cortado por el borde).
- Tiempo de vuelo medido hasta 1 m del caballero: ≈ 1,0 s desde el borde, ≈ 1,7 s desde las columnas. Se deja la bola a 6 m/s.
- El retumbo de la puerta reutiliza `memorial_piedras` hasta que haya sonido propio.
- `tutorial_ruinas` y `tutorial_memorial` apagan la sala antes de ir a la puerta (prueban el final, no la sala).

## Problemas abiertos
- (ninguno)
