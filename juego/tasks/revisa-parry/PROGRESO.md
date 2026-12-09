# Progreso — revisa-parry

## Pasos
- [x] 1. Prueba primero: guion `ajustes`, paso 5. Comprueba el aviso de fallo, que a los 0,6 s sigue desactivado,
  que pulsar reinicia la cuenta, que a los 0,9 s vuelve el parry y que el parry con éxito no avisa. Falló con el
  código de antes (no existía la señal).
- [x] 2. `jugador.gd`: `enfriamiento_parry := 0.75`, `signal parry_fallido` y `_fallar_parry()`, que desactiva el
  parry y, con `guardia_alta` y vivo, suena y emite la señal.
- [x] 3. `sonidos.gd`: evento `parry_fallido` (−8 dB) y su provisional; `juego/audio/LEEME.md`. No hace falta carpeta en
  `juego/audio/`: la prueba `sonidos` solo exige un sonido real o provisional.
- [x] 4. Roturas a propósito, todas detectadas:
  - enfriamiento 2,0: falla el parry a los 0,9 s;
  - enfriamiento 0,3: fallan «0,6 s aún desactivado» y «reinicia»;
  - sin reinicio al pulsar: falla «reinicia»;
  - señal al pulsar: 31 avisos al machacar;
  - sin señal: 0 avisos.
- [x] 5. `juego/README.md`, `juego/pruebas/LEEME.md` (tabla de guiones) y `CLAUDE.md` al día.
- [x] 6. `pruebas.bat` en verde (0 fallos, 167 s). En una pasada anterior, `acoso` cayó dos veces por el cierre
  brusco conocido del motor al salir (código −1073741819, ver `juego/pruebas/LEEME.md`), con sus comprobaciones en
  verde. Solo pasó 3 de 3, y la batería siguiente salió en verde.
- [ ] 7. Álvaro jugando (CA6).

## Decisiones técnicas tomadas al implementar
- El «tac» suena con `guardia_alta and esta_vivo()`. `guardia_alta` ya es falsa rodando, herido o atacando
  (`_cambiar`) y verdadera en `BLOQUEO`, así que cubre los dos casos del SPEC.
- Provisional: `_golpe_sordo(0.08, 230 Hz)` + ruido corto + un pellizco de metal (880 / 1760 Hz), distinto de `curar_no`.
- Prueba: función auxiliar `_toque_y_tajo()` en `ajustes.gd`, porque un tajo sin pulsar se bloquea siempre.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-10 — Implementada. Falta que Álvaro valide CA6 jugando, y después `/game-commit revisa-parry`.
