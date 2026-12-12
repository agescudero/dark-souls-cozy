# Progreso — estatua-diosa

## Pasos
- [x] 1. Volúmenes — hecho; validados por Álvaro — archivos: `arte/escenario/estatua_diosa/estatua_diosa_v1.py`,
  vistas en `arte/previews/estatua_diosa/` — medidas: las imprime el script (`medir()`)
- [x] 2. Detalle (desgaste y mellas, acabado de manos y hombreras, medir de nuevo, enseñar)
- [x] 3. Exportar el `.glb`, copiarlo, importar y `piedra_tallada.gdshader`
- [x] 4. Extraer la llama de `LlamaEsperanza`
- [x] 5. Unitaria, `EstatuaDiosa` y su escena
- [x] 6. Colocarla en la demo, `SIN_HIERBA`, guion `estatua` y capturas
- [x] 7. Actualizar `docs/` y el conocimiento
- [x] 8. Verificación final

## Conocimiento
- Fichas leídas: `arte`, `arte_reglas`, `escenario_objetos`, `escenas`, `pruebas`, `herramientas`, `acabado_visual`, `niveles_demo`.
- Fichas actualizadas o creadas: `arte`, `escenario_objetos`, `escenas`, `pruebas`, `documentacion`, `niveles_demo`, `acabado_visual` y los dos índices; `docs/estatua_diosa.md` (nueva), `docs/biblia_arte.md`, `juego/pruebas/LEEME.md`.

## Decisiones técnicas tomadas al implementar
- Sin la pincelada de la barbilla: con la frente tapada por el yelmo se lee como una boca (aviso de `kit.rostro`). El
  mentón se marca afinando la propia cara. Probado y descartado: un bulto en relieve (parecía un hocico).
- Medidas finales: en `docs/estatua_diosa.md`.
- Oclusión calculada en Blender y guardada en el color de los vértices: pliegues y plumas se leen sin más triángulos.
- El `.glb` sí lleva `importar_personaje.gd` (lo exige la batería); el material se sustituye al instanciar.
- Sombra del rostro a ×0,42 y yelmo echado 48° atrás: con ×0,7 y 36° los rasgos no se leían en el juego.
- Llama más alta que ancha (0,9 × 1,7) y 16 cm sobre el vacío: a ×1,8 parecía un huevo hundido en el cuenco.
- Roturas hechas a propósito y cazadas: no borrar llamas, meterlas en `llamas_esperanza`, sin colisión, caja baja.

## Problemas abiertos
- Desde azimut 315 el ala se ve de canto y la silueta pierde fuerza: al colocarla, mejor que la cámara la vea desde su derecha.
- CA9: falta la captura de la llamita antes y después.

## Última sesión
2026-12-12 — terminada, batería en verde (0 fallos). Falta que Álvaro la vea en el juego y `/game-commit estatua-diosa`.
