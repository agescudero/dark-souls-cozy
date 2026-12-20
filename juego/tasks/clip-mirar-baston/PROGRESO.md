# Progreso — clip-mirar-baston

## Pasos
- [x] 1. Prototipo del clip, hoja y GIF, aprobados por Álvaro — `animaciones_v3.py`, `.glb`, `arte/previews/hechicero/`
- [x] 2. Holguras ≥ 0 (mín. 1,3 cm manga–cara) y CA4: `comprobar_choques.py` de lanzar, reposo, curar, rodar, recibir_dano y caer_bocabajo da el mismo resultado en `main` y en la rama
- [x] 3. `.glb` regenerado y copiado a `juego/arte/caballero/`, importado
- [x] 4. `pruebas.bat cambios` cayó a la completa: 2 fallos intermitentes (`t3_fase4` por tiempo, `tutorial_cuerpos_solidos` por cierre de Godot) que pasan al repetirlos solos: 0 fallos
- [x] 5. Conocimiento: `docs/caballero.md`, `docs/hechicero.md`, `ia/conocimiento/estructura/arte.md`

## Conocimiento
- Fichas leídas: arte_reglas, arte, docs/caballero, docs/hechicero, tutorial_04_prompt ③
- Fichas actualizadas: docs/caballero.md (fila), docs/hechicero.md (fotograma 8, holguras), estructura/arte.md (nº de líneas)

## Decisiones técnicas tomadas al implementar
- Sin Pillow: GIF con un codificador propio en Python de Blender (en el scratchpad, no versionado) y capturas de Godot con la cámara del juego.
- El código que reproduce el clip y enciende el cristal no es de esta tarea (tutorial 4).

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-20 — terminado; falta `/game-commit clip-mirar-baston`.
