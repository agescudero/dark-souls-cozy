# Progreso — kit-drazgo-camara

## Pasos
- [x] 1–4. Fase 1 (muro 4 + G3 + círculo): aprobada por Álvaro el 2026-12-18
- [x] 5–6. Fase 2: `muro_monumental_2` y G1, G2, G4, G5, colocados en la muestra
- [x] 7. Fase 3: `contrafuerte_monumental`, `media_columna`, `pila_ritual`
- [x] 8. Hoja de vistas (`arte/previews/drazgo/hoja_kit.png`, filas nuevas) y fotos del rincón
- [x] 9. Pruebas rotas a propósito (`CARA_MURO`, nodo `Fuego`) y vistas fallar; `pruebas.bat cambios` en verde (677 s)
- [x] 10. Conocimiento actualizado

## Conocimiento
- Fichas leídas: arte_reglas, arte, escenario_objetos, pruebas, docs/drazgos.md
- Fichas actualizadas: escenario_objetos, arte, arte_reglas, pruebas, INDICE (estructura), `juego/pruebas/LEEME.md`, `docs/drazgos.md`

## Decisiones técnicas tomadas al implementar
- `.import` de los `.glb` nuevos con `import_script/path="res://arte/importar_personaje.gd"`.
- Salientes ×2 pasados al JSON (4–12 cm); `ESCALA_SALIENTE` = 1.
- `media_columna`: origen en el centro de su planta; muro oeste de la muestra de 4 + 2 + 4 m; rincón al este del santuario.

## Problemas abiertos
- Ninguno: Álvaro dio el visto bueno final (CA9).

## Última sesión
2026-12-18 — implementada y aprobada por Álvaro (CA9). Siguiente: /game-commit.
