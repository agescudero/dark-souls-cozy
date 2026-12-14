# Progreso — t2-mundo-continuo

## Pasos
- [x] 1–2. Constructores, `Tramo`, `NivelPorTramos`, `TramoCampamento`.
- [x] 3. `MapaRuinas`, `TramoRuinas`, costura y `prueba_tramos`.
- [x] 4. Rocas, `FinProvisional`, `SecuenciaRuinas`, guiones de salida y `tutorial_costura`.
- [x] 5. Orden de memoriales y «descansar manda».
- [x] 6. Medidas y capturas de la costura (falta el visto bueno de Álvaro: CA7).
- [x] 7. Norma, §5.2 del diseño y fichas.

## Conocimiento
Nuevas: `mecanicas/mundo_continuo`, `estructura/escenario_tramos`. Actualizadas: `tutorial`, `memorial`,
`vida_muerte_reaparicion`, `acabado_visual`, `escenario_niveles`, `pruebas` y los dos índices.

## Decisiones técnicas tomadas al implementar
- Fuera de `NivelPorTramos.vecindad()` los constructores no preguntan al compositor: sin eso el arranque subía 2 s.
- El derrumbe antiguo solo se usa para excluir árboles, y así el bosque del tramo 1 no cambia.

## Problemas abiertos
- El arranque pasa de 4,7 a 5,55 s. Con el santuario entero (`t2-greybox`) habrá que decidir cómo recortarlo.

## Última sesión
Implementada; pendiente `/game-commit`.
