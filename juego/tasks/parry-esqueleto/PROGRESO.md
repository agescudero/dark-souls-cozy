# Progreso — parry-esqueleto

## Pasos
- [x] 1. Pruebas primero — `juego/pruebas/guiones/guardia_bajada.gd` (nuevo), `contraparry.gd` (CA9). Fallaban antes.
- [x] 2. Quitar el «tin» — `esqueleto.gd` (`_avisar_parry` solo brilla), `sonidos.gd` (fuera `aviso_parry`), `audio/LEEME.md`.
- [x] 3. Regla «sin renovar» — `jugador.gd`, `_leer_botones` (flanco con `_defendia` y `not guardia_alta`).
- [x] 4. Bajada lógica — `jugador.gd` (`bajada_guardia`, `_t_bajada`, `_estado_libre`, `_cambiar`, `_saltar`,
  `equipar`, `devolver_control`; parry solo con defender pulsado), `carrera.gd` (`pedida(dir)`).
- [x] 5. Bajada visual — `animador.gd` (`T_SUBIR_GUARDIA`, `t_bajar_guardia`), conexión en `Jugador._physics_process`.
  Capturas: `arte/previews/guardia_bajada/` (`hoja_bajada.png`).
- [x] 6. Roturas a propósito: renovar siempre (fallan CA1 y CA4), bajada 0 (CA1, CA3, CA6...), parry en la bajada (CA5
  atacar), correr no corta (CA5 correr), animación rápida (CA6), dejar el «tin» (contraparry CA9). Todo restaurado.
- [x] 7. Docs — `juego/README.md`, `juego/pruebas/LEEME.md`, `docs/esqueleto.md`, `CLAUDE.md`.
- [x] 8. `pruebas.bat` en verde (0 fallos, 228 s). Ajustada la espera de `funda` (0,2 → 0,4 s tras soltar defender).
- [ ] 9. Álvaro jugando (CA9).

## Decisiones técnicas tomadas al implementar
- `_t_bajada` es «tiempo de escudo que queda si se suelta»: se rellena cada fotograma con defender pulsado (y al entrar
  en `BLOQUEO`) y cuenta atrás en `LIBRE` sin pulsar. Sin detección de «soltar».
- Fin de `BLOQUEO` sin defender: baja despacio también (salida prevista en la regla 9 del SPEC): con la bajada rápida, el
  fotograma con el escudo abajo tras cada bloqueo dejaba que el machaque reabriera la defensa perfecta.
- La defensa perfecta arranca por flanco (`defender` pulsado ahora y no en el fotograma anterior, `_defendia`) con el
  escudo abajo. Con pulsaciones del piloto, «recién pulsado» llega un fotograma después de «pulsado» (el escudo ya está
  alzado), y la regla no se cumplía nunca; con el flanco vale igual para mando, teclado y piloto.
- Mientras se ignora la entrada (`ignorar_entrada`), `_defendia` sigue al botón: lo pulsado entonces no abre la
  defensa perfecta después.
- `guardia_obj` vale 0 durante la bajada y el `Animador` baja en `t_bajar_guardia` = `bajada_guardia`; si la bajada se
  corta, vuelve a 0,1 s.

## Problemas abiertos
- Ninguno.

## Última sesión
2026-12-11 — implementada; falta que Álvaro la pruebe jugando (CA9).
