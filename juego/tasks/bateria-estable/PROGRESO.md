# Progreso — bateria-estable

## Pasos
- [x] 1. Sonda del motor y línea base en tiempo real: 1165 s, 74 guiones, 1 fallo
- [x] 2. Reloj de juego (`Recursos.ahora_ms()`) y sus usos, con unitarias
- [x] 3. Reloj simulado y semilla; margen de `Sonidos.salir` por reloj del PC y vigilante del piloto apagado al terminar
- [x] 4. Orden por duración y corte por reloj (900 s; probado bajándolo a 8 s)
- [x] 5. Cola entre sesiones (CA5 probado a mano)
- [x] 6. `equipo`, `esperanza_enemigos` y `tutorial_combate1`: 20/20 con carga, sin cambiar los guiones
- [x] 7. `EN_PARALELO` = 8 (simulado: 4 → 652 s, 6 → 456 s, 8 → 393 s)
- [x] 8. Caché de clases: reproducido con una clase nueva sin importar; `preparar.gd` la reimporta
- [x] 9. Conocimiento al día
- [x] 10. Tres completas seguidas en verde: 374, 385 y 379 s

## Conocimiento
- Fichas leídas: estructura/pruebas, nucleo, escenario_tramos.
- Fichas actualizadas: estructura/pruebas, nucleo, escenario_tramos e INDICE; `docs/arquitectura.md` §4;
  `juego/pruebas/LEEME.md`; `ia/comandos/game-implement.md` y `game-commit.md`.

## Decisiones técnicas tomadas al implementar
- El reloj de juego al jugar es el del PC; con `--reloj-fijo` (solo el piloto) cuenta fotogramas.
- Cierre al arrancar: con el relieve en hilos, 2 de 320 arranques; en un hilo, 0 de 960. Los hilos no ahorraban tiempo
  (1022 ms frente a 991 ms) y el resultado es idéntico byte a byte.
- Medido con el binario del editor; no se ha medido una exportación.

## Problemas abiertos
- Ninguno visto en las tres completas. Las ramas abiertas no hacen cola hasta traer `main` con este cambio.

## Última sesión
2026-12-24 — implementada. Siguiente: `/game-commit bateria-estable`.
