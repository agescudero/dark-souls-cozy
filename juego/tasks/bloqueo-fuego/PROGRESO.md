# Progreso — bloqueo-fuego

## Pasos
- [x] 1. `Devolucion` y `prueba_devolucion.gd` — archivos: `scripts/combate/devolucion.gd`,
  `pruebas/unitarias/prueba_devolucion.gd` — 24 comprobaciones; rota (lado invertido, 30°, fijado ignorado) → fallan.
- [x] 2. `Golpe.rebotable` y `BolaFuego.rebotable` — `scripts/combate/golpe.gd`, `bola_fuego.gd`.
- [x] 3. Guion `bloqueo_fuego` — `pruebas/guiones/bloqueo_fuego.gd` (16 comprobaciones).
- [x] 4. `Jugador`: rama de devolución en `recibir_golpe`, `_devolver_proyectil`, señales `proyectil_devuelto` y
  `golpe_recibido`, `devolver_proyectil()`; componente nuevo `scripts/personajes/devolver_proyectil.gd`.
- [x] 5. `BolaFuego`: golpe por contacto (`_tocar_jugador`), `devolver()`, explosión hostil sin el caballero ya
  golpeado, aspecto «devuelta» (núcleo, halo, luz y estela blanco dorados).
- [x] 6. Sonido `fuego_devuelto` (`sonidos.gd`, `audio/LEEME.md`); `prueba_proyecto · sonidos` pasa (32).
- [x] 7. Roturas a propósito, todas detectadas: sin rama (10 fallos), solo defensa perfecta (2), devolver siempre (5),
  ignorar fijado (1), doble golpe (2), devuelta aún hostil (6), sin `rebotable` (10).
- [x] 8. Documentación: `juego/README.md`, `docs/esqueleto.md`, `CLAUDE.md`, `juego/pruebas/LEEME.md`.
- [x] 9. `pruebas.bat` completo: 0 fallos (182 s). Capturas en `arte/previews/bloqueo_fuego/`.

## Decisiones técnicas tomadas al implementar
- Componente `DevolverProyectil` para reunir candidatos (grupo `enemigos`, `esta_vivo()`, rayo contra el escenario
  desde la bola hasta `punto_fijado()`); `jugador.gd` ya pasaba de 1.000 líneas.
- `Jugador.golpe_recibido(resultado)` para contar golpes por bola (CA8).
- La bola devuelta se adelanta 5 cm en su nueva dirección antes del primer rayo.
- La estela vieja deja de emitir y se crea otra del color nuevo (las partículas ya emitidas se apagan solas).
- Guion: los enemigos quietos con `disable_mode = KEEP_ACTIVE` (desactivados, pierden la colisión).

## Problemas abiertos
- En las capturas, el mago sale blanco: el destello de los golpes anteriores se queda congelado porque el guion lo
  tiene desactivado. Es cosa de la prueba; en el juego el mago procesa y el destello se apaga.

## Última sesión
2026-12-10 — Implementada y validada: Álvaro probó CA10 jugando y funciona.
