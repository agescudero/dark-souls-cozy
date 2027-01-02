# Progreso — pulir-descenso

## Pasos
- [x] 1. Piedrecillas fuera — clase, nodo, constantes, cobertura — pruebas: `t5_recorrido` (vista fallar antes de borrar)
- [x] 2. Silueta fuera — `MarcaDelatora`, sombreador, `Enemigo.delatable` — pruebas: `t5_vigia`, `t5_zarzas` (ídem)
- [x] 3. Ceniza — `MallasDescenso.ceniza()`/`material_ceniza()`, `Zarza` (rescoldo) — pruebas: `t5_zarzas` (34/34; roto
  quitando el apagado de las brasas: falla). Capturas en `recursos/despues_*.png`
- [x] 4. Cuerno — variante C en `juego/audio/cuerno_vigia/cuerno.wav`; unitaria en `prueba_modelos`
- [x] 5. Conocimiento
- [x] 6. Verificación — `cambios t5.mapa t5.zarzal t5.vigia t5.explanada`: 0 fallos; `rendimiento`: todo bajo tope

## Conocimiento
- Fichas leídas: zarzas_y_tablones, sonido, vista_arcana, enemigos, mantener_conocimiento.
- Fichas actualizadas o creadas: zarzas_y_tablones, vista_arcana, enemigos, acabado_visual, sonido, escenario_tramos, personajes, arte, herramientas, pruebas y los dos índices.

## Decisiones técnicas tomadas al implementar
- La ceniza es una cuadrícula descolocada (radial dibujaba un molinillo de reflejos; montones sueltos parecían piedras),
  con borde por `ALPHA_HASH`, sin sombra y mate.
- No hay Python en el sistema: para editar en bloque se usa el de Blender.

## Problemas abiertos
- Ninguno.

## Última sesión
2027-01-02 — terminada; falta `/game-commit`.
