# Progreso — t2-desvios-estatuas

## Pasos
- [x] 1. Textos y datos en MapaRuinas, con su unitaria — `prueba_mapa_ruinas · desvios` (vista fallar)
- [x] 2. DesviosRuinas: estatuas y arbustos — `desvios_ruinas.gd`, `estatua_diosa.gd`, `decorado_ruinas.gd`, `tramo_ruinas.gd`
- [x] 3. «Observar» y regla de enemigos vivos — `Memorial.vivos()`
- [x] 4. Vasijas y llamitas
- [x] 5. Guion `t2_exploracion` (roto a propósito: regla de enemigos, oro y señal); `t2_recorrido` espera 4 de esperanza
- [x] 6. Fotos — `arte/previews/tutorial_02/desvios/`
- [x] 7. Conocimiento, documento de diseño y JSON
- [x] Verificación final — `pruebas.bat` en verde

## Conocimiento
- Fichas leídas: objetos_y_oro, mundo_continuo, curacion_y_esperanza, escenario_tramos, escenario_objetos, pruebas.
- Actualizadas: objetos_y_oro, mundo_continuo, escenario_tramos, escenario_objetos, pruebas y los dos índices.

## Decisiones técnicas tomadas al implementar
- Claro del bosque: se filtra después del reparto (`estorba_arbol`), así el resto del bosque no cambia.
- Tono de la piedra 0,85: con 0,7 la estatua era una silueta negra; con 0,95 no se distinguía de la de la demo.

## Problemas abiertos
- (Ninguno. E3 se resolvió el 2026-12-15.)

## Última sesión
2026-12-15 — estatuas mirando hacia la llegada y E3 movida; falta que Álvaro la pruebe y `/game-commit`.
