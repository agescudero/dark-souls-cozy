# Progreso — caidos-sin-luz

## Pasos
- [x] 1. Pruebas primero — `prueba_mapa_tutorial.gd` y `tutorial_atmosfera.gd`: cuatro haces y ninguno sobre un sentado.
  La unitaria falla con los seis de antes; las dos fallan al reponer un haz.
- [x] 2. Quitar los dos haces — `mapa_tutorial.gd` (`HACES` y su comentario).
- [x] 3. Documentación y conocimiento — `docs/niveles/tutorial_01.md` y las fichas de abajo.
- [x] 4. Verificación final — `pruebas.bat`: 0 fallos. Fotos antes y después en `arte/previews/tutorial/caidos_sin_luz/`.

## Conocimiento
- Fichas leídas: `mecanicas/tutorial`, `estructura/escenario_niveles`, `estructura/pruebas`.
- Fichas actualizadas: `mecanicas/tutorial`, `mecanicas/INDICE`, `estructura/escenario_niveles`.

## Decisiones técnicas tomadas al implementar
- Ninguna fuera del SPEC.

## Problemas abiertos
- CA2: lo valida Álvaro. `SentadoSalida` queda en la sombra de su árbol: apenas se ve, y sus armas rotas, nada.

## Última sesión
2026-12-12 — terminada; falta `/game-commit`.
