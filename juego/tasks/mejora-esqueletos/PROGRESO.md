# Progreso — mejora-esqueletos

## Pasos
- [x] 1. Caballero aturdido — archivos: `scripts/personajes/aturdimiento.gd` (nuevo), `jugador.gd` (estado
  `ATURDIDO`, `aturdir()`, `en_recuperacion`, `_aplicar_golpe` ante `PARRY`, corte del combo tras el parry),
  `nucleo/efectos.gd` (`Efectos.estrellas`, sacadas de `Enemigo`), `enemigo.gd` — pruebas: `contraparry` (CA2, CA10)
- [x] 2. Ventana y parry del esqueleto — `esqueleto.gd` (`en_ventana_parry`, `_parar_atacando`, `_hacer_parry`,
  señal `parry_hecho`, `@export parry_al_atacar`), `sonidos.gd` (`parry_esqueleto`, `aturdido`) — pruebas: `contraparry`
- [x] 3. Gesto y tajo de castigo — `esqueleto.gd` (`_gesto`, `fotograma_ataque`, `en_recuperacion` durante el gesto)
- [x] 4. Aviso — `Efectos.brillo` sobre `escudo_borde*`, sonido `aviso_parry`; `juego/audio/LEEME.md`
- [x] 5. Guiones existentes: ninguno ha necesitado cambios; batería completa en verde (y 3 tiradas extra de
  `estrategia`, `acoso`, `combate`, `tutorial_ruinas`, `contraparry`, sin fallos)
- [x] 6. Docs (`docs/esqueleto.md`, `docs/caballero.md`, `juego/README.md`, `juego/pruebas/LEEME.md`, `CLAUDE.md`) y
  capturas (`arte/previews/contraparry/`)

## Decisiones técnicas tomadas al implementar
- El parry del esqueleto llama a `Jugador.aturdir()` y devuelve `Golpe.PARRY`; el caballero no hace parada de acierto ni
  rebote ante `PARRY`, y `_estado_ataque` sale en cuanto deja de estar en `ATAQUE` tras golpear (si no, el final del clip
  lo devolvía a `LIBRE` y cancelaba el aturdimiento).
- Aturdido, solo se aplica el retroceso (`_aplicar_empuje`), sin frenada extra (con ella recorría 0,16 m en vez de 0,3).
- Las estrellas se encienden y apagan según el estado en `Aturdimiento.actualizar()`: un golpe, morir o reaparecer las
  apagan solas sin tocar cada salida. Altura 1,0 m (a 1,2 parecían del esqueleto de detrás en la vista isométrica).
- Durante el gesto de parry, `fotograma_ataque()` devuelve 0 y `en_recuperacion()` false (el clip `bloquear` avanza y
  sus fotogramas no son los del tajo).
- Validación rompiendo el código (7 roturas, cada una hace fallar `contraparry`): sin ventana, sin ángulo, aturdido a
  0,3 s, sin excepción de la estocada, parry también sin escudo, sin descartar la entrada, sin «tin».
- En las fotos con ventana, un fotograma cogido en plena parada de impacto (0,12 s a escala 0,05) enseña la pose del
  ataque congelada (el golpe final se inclina mucho y parece tumbado): es la parada de siempre, no un fallo.

## Problemas abiertos
- Ninguno. Falta CA12 (Álvaro jugando).

## Última sesión
2026-12-10 — implementada; batería en verde. Siguiente: `/game-commit mejora-esqueletos`.
