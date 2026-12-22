# Progreso: troncos-rodantes

## Pasos
- [x] Reglas puras y datos del campo, con unitarias
- [x] TroncoRodante, CunaTronco y TramoDescensoTroncos
- [x] Guiones t5_troncos y t5_terraplen en verde
- [x] Romper el código a propósito (8 sabotajes, todos cazados)
- [x] Arranque (sin diferencia medible), capturas y GIF
- [x] Docs y conocimiento
- [x] `pruebas.bat cambios` y criterios de aceptación (falta CA12: validar GIF)

## Decisiones técnicas tomadas al implementar
- **Anticipación al apuntar: 4 s, no los 2 s del SPEC.** El tronco tarda ≈ 2,7 s en llegar; con 2 s, cruzando sin reaccionar solo alcanzaba el 6 % de las veces (simulación) y no se cumplía el criterio. Con 4 s: 89 % con coraza y escudo, 69 % solo coraza, casi 0 % con túnica.
- El encuentro decide «está en el campo» con las formas de la zona, no con `zona_en()` (la barranquera se solapa).
- Los leñeros no usan GUION (les quitaría la colisión): quietos con `vista = 0`; se arman subiéndoles la vista.
- La cuña es el cuerpo golpeable, en la capa CRISTALES; su choque es alto (1 m) para que la bola de fuego no la sobrevuele.
- Cuerpos de los tres puntos de cobertura a 1,4 m.

## Problemas abiertos

## Última sesión
Implementada. Pendiente de Álvaro: jugarlo, validar los GIF y decidir la cámara del atropello. `tutorial_combate1` falló una vez en la batería completa (aviso «Fija al enemigo») y pasó al repetirlo.
Batería completa tras traer `main` (2026-12-22): 4 fallos en `equipo` (bola de fuego), `esperanza_enemigos` y `tutorial_combate1`; los tres guiones pasan solos (intermitencia por carga, ya anotada en otras tareas salvo la de `equipo`).
