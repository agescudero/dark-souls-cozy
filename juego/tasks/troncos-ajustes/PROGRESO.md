# Progreso — troncos-ajustes

## Pasos
- [x] 1. Cadencia 2,5 s — `tramo_descenso_troncos.gd`, `t5_troncos`
- [x] 2. Primer tronco: `primer_turno` 0,15 + `ReglasTronco.conviene_esperar` — `prueba_combate`, `t5_troncos` (dos vestimentas)
- [x] 3. Encuadre del atropello — `tramo_descenso_troncos.gd`, `t5_terraplen`
- [x] 4. GIF (`recursos/atropello_a_medias.gif`)
- [x] 5. Documento de nivel y fichas
- [x] 6. `pruebas.bat cambios` (fallo suelto de `tutorial_ruinas`, verde al repetir)

## Conocimiento
- Fichas leídas: `mecanicas/troncos_rodantes`, `estructura/escenario_tramos`, `estructura/pruebas`.
- Fichas actualizadas: las tres.

## Decisiones técnicas tomadas al implementar
- El margen del encuadre se calcula a mano a 16:9 (no depende de la ventana); la prueba exige 0,5 m.
- El GIF se monta con Pillow instalado en el directorio temporal de la sesión, no en el equipo.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-22 — implementada. Pendiente de Álvaro: CA6 (jugarlo y ver el GIF).
