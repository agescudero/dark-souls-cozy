# Progreso — t5-greybox

## Pasos
- [x] 1 y 10. Arranque (22-12, 4 medidas alternadas, `tutorial.tscn` en headless): **7,1 s sin el tramo → 10,3 s con él
  (+3,2 s).** Álvaro eligió optimizar bosque y suelo.
  Tras optimizar (atajo del relieve, agua solo cerca, el bosque usa el relieve ya calculado): **9,4 s (+2,3 s)**;
  huellas de alturas y distancias idénticas en los cuatro campos. Queda sobre todo el suelo (1,1 s), relieve 0,5 s y
  esparcido 0,3 s.
- [x] 2–3. Entrada, claro, bancal A, `cede()`, costura y escalón de prueba.
- [x] 4. Álvaro aprobó el escalón («sí»), dejándolo en 0,8 m y sin tocar la IA de los esqueletos.
- [x] 5–9. Resto de la geometría, arroyo y rescate, bosque y orla, «Continuará…», avances, marcadores, guiones.
- [x] 11. Documento del nivel y fichas.
- [x] 12. `pruebas.bat cambios` cayó a completa (57 guiones): solo falló `tutorial_avance` (12, error de la propia
  prueba). Tras corregirlo y retocar dos rampas: unitarias y `t5_recorrido`, `t5_limites`, `tutorial_avance`,
  `t4_recorrido` en verde. No se repitió la completa entera.

## Conocimiento
- Fichas leídas: mundo_continuo, movimiento, escenario_tramos, pruebas.
- Fichas actualizadas: escenario_tramos, pruebas, mundo_continuo, vida_muerte_reaparicion, interfaz_y_controles.

## Decisiones técnicas tomadas al implementar
- Corte en diagonal: el terreno cambia de cota a 0,75 m de la línea y la roca mide 1,5 m; en un corte recto, 0,25 y 0,5.
- La malla de la roca sube 12 mm (no la colisión): a ras, el terreno asomaba a manchas.
- Geometría que cambia respecto al SPEC (anotada también en `tutorial_05_prompt.md` §2): rocas de la senda +2,8 y +3,6
  (la segunda de 2 × 2,4); paredes nuevas al pie de la senda y al norte de la cornisa; rampa de la cornisa con la
  altura por ángulo; rampa de servicio 0,5 m al norte; el último recodo baja por z.
- `Arranque.PREFIJOS_TUTORIAL` incluye `t5_`.

## Problemas abiertos
- Tras optimizar, batería completa: 1 fallo, `esperanza_enemigos` («la segunda llamita no repite el mensaje»), un guion
  de la demo. Es intermitente: repetido tres veces, pasa una; en las que falla, a veces el caballero muere. En la
  batería completa anterior pasó. No se ha comprobado si falla igual en `main`.
- **Arranque +2,3 s** tras optimizar; bajar más pide repartir la medida del suelo entre núcleos (toca todos los tramos).
- A través del escalón de 0,8 m el esqueleto de abajo hiere al caballero de arriba y este no le alcanza; la
  persecución queda en el límite (`mismo_nivel < 0,8`). Para cuando haya combates en el tramo.
- 11 de 2.159 puntos del camino quedan tapados por roca o por el árbol hueco (0,5 %): junto a las rocas del pie
  (39, 109–112), el árbol hueco (77, 40–41), las rocas de la senda (50–51, 24,5) y la pared de la senda (55–56, 11–12).

## Última sesión
2026-12-22 — implementada; falta que Álvaro la juegue y decida sobre el arranque. Sin commit.

## Cambio de diseño (22-12, Álvaro, tras la implementación)
Sin caminos paralelos a los desniveles: fuera la rampa de servicio y la de la cornisa; a la cornisa se vuelve por dos
pilares (+7,8 y +8,4). Ahora son 24 saltos. `t5_recorrido` y `t5_limites` en verde; la batería completa no se ha repetido
después de este cambio.
