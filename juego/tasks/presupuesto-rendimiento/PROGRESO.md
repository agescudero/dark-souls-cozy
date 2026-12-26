# Progreso — presupuesto-rendimiento

## Pasos
- [x] 1. Superficies de escenario y atrezo — presupuesto_triangulos.gd, prueba_salud
- [x] 2. rendimiento/presupuesto.gd — prueba_rendimiento
- [x] 3 y 4. Pasada con ventana — ejecutar.gd, seleccion.gd, medidor.gd, prueba_salud (pide_ventana)
- [x] 5. Base medida y aldea_rendimiento alineado
- [x] 6. Plantilla, comandos, CLAUDE.md, LEEME y fichas
- [x] 7. Presupuestos rotos a propósito (18 fallos) y restaurados
- [x] Verificación: `pruebas.bat cambios demo t1`, 0 fallos

## Conocimiento
- Fichas actualizadas: estructura/{arte_reglas,pruebas,INDICE}.

## Decisiones técnicas tomadas al implementar
- El veredicto está en el ejecutor (lee las líneas «medicion» del medidor), no en los guiones.
- `pide_ventana` es una lista de prefijos en seleccion.gd, no una marca en cobertura.txt.
- La pasada con ventana va con `--audio-driver Dummy`.

## Problemas abiertos
- Las unitarias tardan ≈ 4–5 min (no 30 s): casi todo es `prueba_modelos.prueba_personajes_fundidos`, que ya existía y
  escribe miles de avisos de AnimationMixer. No se ha tocado.

## Última sesión
2026-12-26 — implementada; falta CA6 (revisión de Álvaro) y /game-commit.
